/* Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0. */
//! Direct ARM64 code generation for the experimental macOS scalar target.
//! Uses the shared MiniLang frontend, an in-process encoder and Mach-O writer.
package mlc.macos_arm64

import mlc.arm64 as arm
import mlc.macho as macho
import mlc.macos_scope as macscope
import mlc.tools as t
import std.string as s
import std.fs as fs

/// One statically represented scalar binding.
struct MacBinding
  name,
  kind,
  slot,
  constant,
end struct

/// User function and its frame planning metadata.
struct MacFunction
  name,
  prefix,
  node,
  types,
  result_kind,
  locals,
  globals,
  emitted,
end struct

/// A statement together with its declaration namespace.
struct MacStatement
  node,
  prefix,
end struct

/// All mutable state belongs to one compilation.
struct MacState
  code,
  rodata,
  strings,
  globals,
  functions,
  top,
  aliases,
  current,
  prefix,
  loops,
  queue,
  serial,
  return_label,
  error_message,
  imports,
  forplans,
  scope_aliases,
  runtime_errors,
  sources,
  entry_filename,
end struct

/// Record the first error; callers never publish partially compiled output.
function _fail(st, message, node = void)
  if st.error_message == "" then
    st.error_message = "macos-arm64: " + message
    filename = t.ast_filename(node)
    if filename != "" then st.error_message = st.error_message + " (" + filename + ":" + t.ast_pos(node) + ")" end if
  end if
  return st
end function

function _label(st, prefix)
  st.serial = st.serial + 1
  return "__mac_" + prefix + "_" + st.serial
end function

function _qualified(prefix, name)
  if prefix == "" then return name end if
  return prefix + "." + name
end function

function _parent(name)
  i = len(name) - 1
  while i >= 0
    if name[i] == "." then return s.substr(name, 0, i) end if
    i = i - 1
  end while
  return ""
end function

function _alias(st, name)
  parts = s.split(name, ".")
  if len(parts) < 2 then return name end if
  mapped = ""
  if typeof(st.aliases) == "struct" then
    mapped = t.fastmap_get(st.aliases, parts[0], "")
  else if typeof(st.aliases) == "array" then
    if 0 <= len(st.aliases) - 1 then
    for i = 0 to len(st.aliases) - 1
      if st.aliases[i].key == parts[0] then mapped = st.aliases[i].value end if
    end for
    end if
  end if
  if mapped == "" then return name end if
  return mapped + s.substr(name, len(parts[0]), len(name) - len(parts[0]))
end function

function _binding(bindings, name)
  if 0 <= len(bindings) - 1 then
  for i = 0 to len(bindings) - 1
    if bindings[i].name == name then return i end if
  end for
  end if
  return -1
end function

function _function_exact(st, name)
  if 0 <= len(st.functions) - 1 then
  for i = 0 to len(st.functions) - 1
    if st.functions[i].name == name then return i end if
  end for
  end if
  return -1
end function

function _resolve_function(st, name)
  mapped = _alias(st, name)
  prefix = st.prefix
  while prefix != ""
    found = _function_exact(st, _qualified(prefix, mapped))
    if found >= 0 then return found end if
    prefix = _parent(prefix)
  end while
  return _function_exact(st, mapped)
end function

function _resolve_global(st, name)
  name = _aliased_name(st, name)
  mapped = _alias(st, name)
  prefix = st.prefix
  while prefix != ""
    found = _binding(st.globals, _qualified(prefix, mapped))
    if found >= 0 then return found end if
    prefix = _parent(prefix)
  end while
  return _binding(st.globals, mapped)
end function

function _global_declared(st, name)
  if typeof(st.current) != "struct" then return true end if
  if 0 <= len(st.current.globals) - 1 then
  for i = 0 to len(st.current.globals) - 1
    if st.current.globals[i] == name then return true end if
  end for
  end if
  return false
end function

function _aliased_name(st, name)
  ai = len(st.scope_aliases) - 1
  while ai >= 0
    if st.scope_aliases[ai][0] == name then return st.scope_aliases[ai][1] end if
    ai = ai - 1
  end while
  return name
end function

function _local_index(st, name)
  name = _aliased_name(st, name)
  if typeof(st.current) != "struct" then return -1 end if
  if _global_declared(st, name) then return -1 end if
  return _binding(st.current.locals, name)
end function

function _name(node)
  kind = t.ast_kind(node)
  if kind == "Var" then return t.ast_name(node) end if
  if kind == "Member" then
    prefix = _name(node.target)
    if prefix != "" then return prefix + "." + node.name end if
  end if
  return ""
end function

function _annotation(value)
  if typeof(value) != "string" or value == "" or value == "any" then return "" end if
  if value == "int" or value == "bool" or value == "string" or value == "void" then return value end if
  return "unsupported:" + value
end function

function _variable_kind(st, name)
  local = _local_index(st, name)
  if local >= 0 then return st.current.locals[local].kind end if
  global_index = _resolve_global(st, name)
  if global_index >= 0 then return st.globals[global_index].kind end if
  return "unknown"
end function

function _expr_kind(st, node)
  kind = t.ast_kind(node)
  if kind == "Num" then
    if typeof(t.ast_value(node)) == "int" then return "int" end if
    return "float"
  end if
  if kind == "Bool" then return "bool" end if
  if kind == "Str" then return "string" end if
  if kind == "VoidLit" then return "void" end if
  if kind == "Var" or kind == "Member" then return _variable_kind(st, _name(node)) end if
  if kind == "TypeGuard" then return _annotation(node.type_name) end if
  if kind == "Unary" then
    if t.ast_op(node) == "not" then return "bool" end if
    if t.ast_op(node) == "+" then
      right_kind = _expr_kind(st, t.ast_right(node))
      if right_kind == "bool" or right_kind == "string" or right_kind == "void" then return "void" end if
    end if
    return "int"
  end if
  if kind == "Bin" then
    op = t.ast_op(node)
    if op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">=" or op == "and" or op == "or" then return "bool" end if
    if op == "/" then return "float" end if
    if op == "+" and (_expr_kind(st, t.ast_left(node)) == "string" or _expr_kind(st, t.ast_right(node)) == "string") then return "string" end if
    return "int"
  end if
  if kind == "Call" then
    name = _name(node.callee)
    if name == "len" then return "int" end if
    if name == "typeof" then return "string" end if
    fn = _resolve_function(st, name)
    if fn >= 0 then return st.functions[fn].result_kind end if
  end if
  if kind == "Coalesce" then
    lk = _expr_kind(st, node.left)
    if lk == "void" then return _expr_kind(st, node.right) end if
    return lk
  end if
  return "unknown"
end function

/// Collect declarations while retaining module and namespace ownership.
function _collect(st, body, prefix)
  active = prefix
  previous_file = ""
  if 0 <= len(body) - 1 then
  for i = 0 to len(body) - 1
    node = body[i]
    filename = t.ast_filename(node)
    if filename != "" and previous_file != "" and filename != previous_file then active = prefix end if
    if filename != "" then previous_file = filename end if
    kind = t.ast_kind(node)
    if kind == "NamespaceDecl" then
      active = _qualified(prefix, node.name)
    else if kind == "NamespaceDef" then
      _collect(st, node.body, _qualified(active, node.name))
    else if kind == "FunctionDef" then
      fullname = _qualified(active, node.name)
      if _function_exact(st, fullname) >= 0 then _fail(st, "duplicate function " + fullname, node); return st end if
      types = []
      if 0 <= len(node.params) - 1 then
      for pi = 0 to len(node.params) - 1
        pt = "int"
        declared = ""
        if pi < len(node.param_types) then
          declared = _annotation(node.param_types[pi])
          if declared != "" then pt = declared end if
        end if
        if fullname == "main" and len(node.params) == 1 and node.params[0] == "args" and declared == "" then pt = "args" end if
        types = types + [pt]
      end for
      end if
      result = _annotation(node.return_type)
      if result == "" then result = "int" end if
      st.functions = st.functions + [MacFunction(fullname, active, node, types, result, [], [], false)]
    else if kind != "Import" and kind != "StructDef" and kind != "InterfaceDef" and kind != "EnumDef" and kind != "ExternFunctionDef" then
      st.top = st.top + [MacStatement(node, active)]
    end if
  end for
  end if
  return st
end function

/// Locate each private range index/end/step frame plan by node identity.
function _for_plan(st, node)
  fi = 0
  while fi < len(st.forplans)
    if nativeRawValue(st.forplans[fi][0]) == nativeRawValue(node) then return st.forplans[fi][1] end if
    fi = fi + 1
  end while
  return void
end function

/// Global declarations apply throughout their containing function.
function _declared_globals(body)
  names = []
  i = 0
  while i < len(body)
    node = body[i]
    kind = t.ast_kind(node)
    if kind == "GlobalDecl" then names = names + node.names
    else if kind == "If" then
      names = names + _declared_globals(node.then_body) + _declared_globals(node.else_body)
      ei = 0
      while ei < len(node.elifs)
        names = names + _declared_globals(node.elifs[ei][1])
        ei = ei + 1
      end while
    else if kind == "While" or kind == "DoWhile" or kind == "For" then
      names = names + _declared_globals(node.body)
    end if
    i = i + 1
  end while
  return names
end function

function _plan_bindings(st, body, global_mode)
  if 0 <= len(body) - 1 then
  for i = 0 to len(body) - 1
    node = body[i]
    kind = t.ast_kind(node)
    if kind == "GlobalDecl" then
      if global_mode == false then st.current.globals = st.current.globals + node.names end if
    else if kind == "For" then
      base = _label(st, "for_state")
      names = [base, base + "_end", base + "_step"]
      st.forplans = st.forplans + [[node, names]]
      if 0 <= 2 then
      for ni = 0 to 2
        if global_mode then
          qname = _qualified(st.prefix, names[ni])
          st.globals = st.globals + [MacBinding(qname, "int", len(st.globals) * 8, false)]
        else
          st.current.locals = st.current.locals + [MacBinding(names[ni], "int", len(st.current.locals) * 8, false)]
        end if
      end for
      end if
      st.scope_aliases = st.scope_aliases + [[node.var, base]]
      _plan_bindings(st, node.body, global_mode)
      st.scope_aliases = t.arr_drop_last(st.scope_aliases)
    else if kind == "Assign" or kind == "ConstDecl" then
      name = _aliased_name(st, node.name)
      value_kind = _expr_kind(st, node.expr)
      if kind == "Assign" then
        annotated = _annotation(node.declared_type)
        if annotated != "" then value_kind = annotated end if
      end if
      if value_kind == "unknown" then value_kind = "int" end if
      if global_mode then
        qname = _qualified(st.prefix, name)
        idx = _binding(st.globals, qname)
        if idx < 0 then st.globals = st.globals + [MacBinding(qname, value_kind, len(st.globals) * 8, kind == "ConstDecl")] end if
      else if _global_declared(st, name) == false then
        idx = _binding(st.current.locals, name)
        if idx < 0 then st.current.locals = st.current.locals + [MacBinding(name, value_kind, len(st.current.locals) * 8, kind == "ConstDecl")] end if
      end if
    else if kind == "If" then
      _plan_bindings(st, node.then_body, global_mode)
      if 0 <= len(node.elifs) - 1 then
      for ei = 0 to len(node.elifs) - 1 _plan_bindings(st, node.elifs[ei][1], global_mode) end for
      end if
      _plan_bindings(st, node.else_body, global_mode)
    else if kind == "While" or kind == "DoWhile" then
      _plan_bindings(st, node.body, global_mode)
    end if
  end for
  end if
  return st
end function

function _infer_return(st, body, found)
  result = found
  if 0 <= len(body) - 1 then
  for i = 0 to len(body) - 1
    node = body[i]
    kind = t.ast_kind(node)
    if kind == "Return" then
      current = "void"
      if t.ast_is_node(node.expr) then current = _expr_kind(st, node.expr) end if
      if current != "void" and current != "unknown" then
        if result == "" then result = current
        else if result != current then result = "mixed" end if
      end if
    else if kind == "If" then
      result = _infer_return(st, node.then_body, result)
      if 0 <= len(node.elifs) - 1 then
      for ei = 0 to len(node.elifs) - 1 result = _infer_return(st, node.elifs[ei][1], result) end for
      end if
      result = _infer_return(st, node.else_body, result)
    else if kind == "For" then
      plan = _for_plan(st, node)
      if typeof(plan) == "array" then st.scope_aliases = st.scope_aliases + [[node.var, plan[0]]] end if
      result = _infer_return(st, node.body, result)
      if typeof(plan) == "array" then st.scope_aliases = t.arr_drop_last(st.scope_aliases) end if
    else if kind == "While" or kind == "DoWhile" then
      result = _infer_return(st, node.body, result)
    end if
  end for
  end if
  return result
end function

function _void(st, reg = 0)
  arm.mov_imm(st.code, reg, 1)
  arm.lsl_imm(st.code, reg, reg, 63)
  return st
end function

function _normalise(st)
  arm.lsl_imm(st.code, 0, 0, 3)
  arm.asr_imm(st.code, 0, 0, 3)
  return st
end function

function _push(st, reg = 0)
  arm.sub_imm(st.code, 31, 31, 16)
  arm.str(st.code, reg, 31, 0)
  return st
end function

function _pop(st, reg = 1)
  arm.ldr(st.code, reg, 31, 0)
  arm.add_imm(st.code, 31, 31, 16)
  return st
end function

function _import_call(st, name)
  arm.load_address(st.code, 16, "__mac_import_" + name)
  arm.blr(st.code, 16)
  return st
end function

function _string(st, value)
  if 0 <= len(st.strings) - 1 then
  for i = 0 to len(st.strings) - 1
    if st.strings[i][0] == value then return st.strings[i][1] end if
  end for
  end if
  while (len(st.rodata) % 8) != 0 st.rodata = st.rodata + bytes(1, 0) end while
  label = "__mac_string_" + len(st.strings)
  offset = len(st.rodata)
  payload = bytes(value)
  st.rodata = st.rodata + t.u64(len(payload)) + payload
  st.strings = st.strings + [[value, label, offset]]
  return label
end function

function _load_binding(st, name, node)
  local = _local_index(st, name)
  if local >= 0 then
    binding = st.current.locals[local]
    if binding.kind == "args" then return _fail(st, "reading main(args) requires the pending array runtime", node) end if
    // FP addresses saved FP/LR. Locals occupy negative offsets below it.
    arm.sub_imm(st.code, 9, 29, binding.slot + 8)
    arm.ldr(st.code, 0, 9)
    return st
  end if
  gi = _resolve_global(st, name)
  if gi < 0 then return _fail(st, "unknown variable " + name, node) end if
  arm.address(st.code, 9, "__mac_global_" + gi)
  arm.ldr(st.code, 0, 9)
  return st
end function

function _store_binding(st, name, value_kind, node)
  local = _local_index(st, name)
  binding = void
  gi = -1
  if local >= 0 then binding = st.current.locals[local]
  else
    gi = _resolve_global(st, name)
    if gi < 0 then return _fail(st, "unknown assignment target " + name, node) end if
    binding = st.globals[gi]
  end if
  if binding.constant and t.ast_kind(node) != "ConstDecl" then return _fail(st, "cannot assign constant " + name, node) end if
  if value_kind != "void" and binding.kind != value_kind then return _fail(st, "assignment changes type of " + name + " from " + binding.kind + " to " + value_kind, node) end if
  if local >= 0 then arm.sub_imm(st.code, 9, 29, binding.slot + 8)
  else arm.address(st.code, 9, "__mac_global_" + gi) end if
  arm.str(st.code, 0, 9)
  return st
end function

/// Cache source text only in the compiler host; generated programs need no files.
function _node_line(st, node)
  filename = t.ast_filename(node)
  position = t.ast_pos(node)
  if filename == "" or typeof(position) != "int" or position < 0 then return 0 end if
  source = void
  si = 0
  while si < len(st.sources)
    if st.sources[si][0] == filename then source = st.sources[si][1] end if
    si = si + 1
  end while
  if typeof(source) != "string" then
    source = try(fs.readAllText(filename))
    if typeof(source) != "string" then return 0 end if
    st.sources = st.sources + [[filename, source]]
  end if
  line = 1
  pi = 0
  while pi < position and pi < len(source)
    if source[pi] == "\n" then line = line + 1 end if
    pi = pi + 1
  end while
  return line
end function

function _script_name(st, filename)
  path = s.replaceAll(filename, "\\", "/")
  entry = s.replaceAll(st.entry_filename, "\\", "/")
  i = len(entry) - 1
  while i >= 0 and entry[i] != "/" i = i - 1 end while
  if i >= 0 then
    directory = s.substr(entry, 0, i + 1)
    if s.startsWith(path, directory) then path = s.substr(path, len(directory), len(path) - len(directory)) end if
  end if
  last_std = -1
  i = 0
  while i + 5 <= len(path)
    if s.substr(path, i, 5) == "/std/" then last_std = i end if
    i = i + 1
  end while
  if last_std >= 0 then return s.substr(path, last_std + 1, len(path) - last_std - 1) end if
  if st.entry_filename == "" then
    i = len(path) - 1
    while i >= 0
      if path[i] == "/" then return s.substr(path, i + 1, len(path) - i - 1) end if
      i = i - 1
    end while
  end if
  return path
end function

/// Call-entry origin line is inherited by a callee until an operation fails.
function _set_line(st, node)
  line = _node_line(st, node)
  if line > 0 then
    arm.address(st.code, 9, "__mac_context")
    arm.mov_imm(st.code, 10, line)
    arm.str(st.code, 10, 9, 16)
  end if
  return st
end function

/// Convert any supported scalar to canonical bool without losing void handling.
function _error_target(st, code, message, node = void)
  line = _node_line(st, node)
  if len(st.runtime_errors) > 0 then
  for ei = 0 to len(st.runtime_errors) - 1
    if st.runtime_errors[ei][1] == code and st.runtime_errors[ei][2] == message and st.runtime_errors[ei][3] == line then return st.runtime_errors[ei][0] end if
  end for
  end if
  label = _label(st, "error")
  st.runtime_errors = st.runtime_errors + [[label, code, message, line]]
  return label
end function

function _truth(st, kind, message = "Cannot use void as condition", node = void)
  _void(st, 9)
  arm.cmp_reg(st.code, 0, 9)
  arm.b_cond(st.code, "eq", _error_target(st, 1200, message, node))
  if kind == "string" then arm.ldr(st.code, 0, 0) end if
  arm.cmp_imm(st.code, 0, 0)
  arm.cset(st.code, 0, "ne")
  return st
end function

/// Fold literal concatenation without adding an allocating string runtime.
function _constant_string(node)
  kind = t.ast_kind(node)
  if kind == "Str" then return t.ast_value(node) end if
  if kind == "Bin" and t.ast_op(node) == "+" then
    left = _constant_string(t.ast_left(node))
    right = _constant_string(t.ast_right(node))
    if typeof(left) == "string" and typeof(right) == "string" then return left + right end if
  end if
  return void
end function

function _literal_default(node)
  kind = t.ast_kind(node)
  if kind == "Num" or kind == "Str" or kind == "Bool" or kind == "VoidLit" then return true end if
  if kind == "TypeGuard" then return _literal_default(node.expr) end if
  if kind == "Unary" then return _literal_default(t.ast_right(node)) end if
  return false
end function

function _call(st, node)
  _set_line(st, node)
  name = _name(node.callee)
  if name == "len" then
    if len(node.args) != 1 then return _fail(st, "len requires one argument", node) end if
    argkind = _expr_kind(st, node.args[0])
    if argkind != "string" and argkind != "void" then return _fail(st, "len currently requires a string", node) end if
    _expr(st, node.args[0])
    done = _label(st, "len_done")
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply 'len' to void"))
    arm.ldr(st.code, 0, 0)
    arm.mark(st.code, done)
    return st
  end if
  if name == "typeof" then
    if len(node.args) != 1 then return _fail(st, "typeof requires one argument", node) end if
    _expr(st, node.args[0])
    zero = _label(st, "typeof_void")
    done = _label(st, "typeof_done")
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "eq", zero)
    arm.address(st.code, 0, _string(st, _expr_kind(st, node.args[0])))
    arm.b(st.code, done)
    arm.mark(st.code, zero)
    arm.address(st.code, 0, _string(st, "void"))
    arm.mark(st.code, done)
    return st
  end if
  fi = _resolve_function(st, name)
  if fi < 0 then return _fail(st, "unsupported or unknown call " + name, node) end if
  fn = st.functions[fi]
  argc = len(node.args)
  parameter_count = len(fn.types)
  if node._modern_new then return _fail(st, "constructors require the pending object runtime", node) end if
  if argc > parameter_count then return _fail(st, "too many arguments for " + fn.name, node) end if
  stack_count = parameter_count - 8
  if stack_count < 0 then stack_count = 0 end if
  staging_size = ((parameter_count * 8 + 15) div 16) * 16
  if staging_size > 4095 then return _fail(st, "call argument frame exceeds the initial 4095-byte limit", node) end if
  assigned = array(parameter_count, false)
  arguments = array(parameter_count, void)
  next_position = 0
  ai = 0
  while ai < argc
    argument_name = void
    if ai < len(node.arg_names) then argument_name = node.arg_names[ai] end if
    parameter = next_position
    if typeof(argument_name) == "string" and argument_name != "" then
      parameter = -1
      pi = 0
      while pi < parameter_count
        if fn.node.params[pi] == argument_name then parameter = pi end if
        pi = pi + 1
      end while
      if parameter < 0 then return _fail(st, "unknown named argument " + argument_name + " for " + fn.name, node) end if
    else
      next_position = next_position + 1
    end if
    if parameter >= parameter_count then return _fail(st, "too many positional arguments for " + fn.name, node) end if
    if assigned[parameter] then return _fail(st, "duplicate argument " + fn.node.params[parameter] + " for " + fn.name, node) end if
    assigned[parameter] = true
    arguments[parameter] = node.args[ai]
    ai = ai + 1
  end while
  if staging_size > 0 then arm.sub_imm(st.code, 31, 31, staging_size) end if
  // Existing MiniLang binds named arguments before evaluation, so effects run
  // in parameter declaration order. Keep the same rule across both targets.
  pi = 0
  while pi < parameter_count
    argument_expr = arguments[pi]
    if assigned[pi] == false then
      if pi < len(fn.node.param_defaults) then argument_expr = fn.node.param_defaults[pi] end if
      if t.ast_is_node(argument_expr) == false then return _fail(st, "missing argument " + fn.node.params[pi] + " for " + fn.name, node) end if
      if _literal_default(argument_expr) == false then return _fail(st, "only scalar literal defaults are supported for " + fn.name, argument_expr) end if
    end if
    value_kind = _expr_kind(st, argument_expr)
    optional = false
    if pi < len(fn.node.param_optional) then optional = fn.node.param_optional[pi] end if
    if value_kind != fn.types[pi] and (value_kind != "void" or optional == false) then return _fail(st, "argument " + fn.node.params[pi] + " of " + fn.name + " requires " + fn.types[pi] + ", got " + value_kind, node) end if
    _expr(st, argument_expr)
    offset = (stack_count + pi) * 8
    if pi >= 8 then offset = (pi - 8) * 8 end if
    arm.str(st.code, 0, 31, offset)
    pi = pi + 1
  end while
  pi = 0
  while pi < parameter_count and pi < 8
    arm.ldr(st.code, pi, 31, (stack_count + pi) * 8)
    pi = pi + 1
  end while
  arm.bl(st.code, "__mac_function_" + fi)
  if staging_size > 0 then arm.add_imm(st.code, 31, 31, staging_size) end if
  st.queue = st.queue + [fi]
  return st
end function

function _expr(st, node)
  if st.error_message != "" then return st end if
  kind = t.ast_kind(node)
  if kind == "Num" then
    value = t.ast_value(node)
    if typeof(value) != "int" then return _fail(st, "floating-point expressions are not implemented yet", node) end if
    arm.mov_imm(st.code, 0, value)
    return _normalise(st)
  end if
  if kind == "Str" then arm.address(st.code, 0, _string(st, t.ast_value(node))); return st end if
  if kind == "Bool" then
    bit = 0
    if t.ast_value(node) then bit = 1 end if
    arm.mov_imm(st.code, 0, bit)
    return st
  end if
  if kind == "VoidLit" then return _void(st) end if
  if kind == "Var" or kind == "Member" then return _load_binding(st, _name(node), node) end if
  if kind == "TypeGuard" then
    expected = _annotation(node.type_name)
    actual = _expr_kind(st, node.expr)
    if expected != actual and actual != "void" then return _fail(st, "type guard requires " + expected + ", got " + actual, node) end if
    _expr(st, node.expr)
    if node.optional == false and expected != "void" then
      _void(st, 9)
      arm.cmp_reg(st.code, 0, 9)
      arm.b_cond(st.code, "eq", _error_target(st, 1308, "Expected value of type " + expected))
    end if
    return st
  end if
  if kind == "Unary" then
    op = t.ast_op(node)
    right = t.ast_right(node)
    right_kind = _expr_kind(st, right)
    _expr(st, right)
    if op == "not" then
      _truth(st, right_kind, "Cannot apply unary 'not' to void", node)
      arm.cmp_imm(st.code, 0, 0)
      arm.cset(st.code, 0, "eq")
      return st
    end if
    if op == "+" then
      if right_kind == "int" then return st end if
      if right_kind == "bool" or right_kind == "string" or right_kind == "void" then return _void(st) end if
    end if
    if right_kind != "int" and right_kind != "void" then return _fail(st, "numeric unary operator currently requires int", node) end if
    done = _label(st, "unary_done")
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply unary '" + op + "' to void", node))
    if op == "-" then arm.sub_reg(st.code, 0, 31, 0)
    else if op == "~" then
      arm.mov_imm(st.code, 9, -1)
      arm.eor_reg(st.code, 0, 0, 9)
    else if op != "+" then return _fail(st, "unsupported unary operator " + op, node) end if
    _normalise(st)
    arm.mark(st.code, done)
    return st
  end if
  if kind == "Call" then return _call(st, node) end if
  if kind == "Coalesce" then
    lk = _expr_kind(st, node.left)
    rk = _expr_kind(st, node.right)
    if lk != rk and lk != "void" and rk != "void" then return _fail(st, "coalesce operands require the same scalar representation", node) end if
    done = _label(st, "coalesce_done")
    _expr(st, node.left)
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "ne", done)
    _expr(st, node.right)
    arm.mark(st.code, done)
    return st
  end if
  if kind != "Bin" then return _fail(st, "unsupported expression " + kind, node) end if
  folded_string = _constant_string(node)
  if typeof(folded_string) == "string" then arm.address(st.code, 0, _string(st, folded_string)); return st end if
  op = t.ast_op(node)
  left = t.ast_left(node)
  right = t.ast_right(node)
  lk = _expr_kind(st, left)
  rk = _expr_kind(st, right)
  if op == "and" or op == "or" then
    done = _label(st, "logical_done")
    _expr(st, left)
    _truth(st, lk, "Cannot apply '" + op + "' to void", node)
    arm.cmp_imm(st.code, 0, 0)
    condition = "eq"
    if op == "or" then condition = "ne" end if
    arm.b_cond(st.code, condition, done)
    _expr(st, right)
    _truth(st, rk, "Cannot apply '" + op + "' to void", node)
    arm.mark(st.code, done)
    return st
  end if
  comparison = op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">="
  if comparison == false and (lk == "bool" or rk == "bool") then return _fail(st, "boolean arithmetic is outside the current integer scalar profile", node) end if
  if op == "/" then return _fail(st, "/ produces a float; floating-point code generation is not implemented yet", node) end if
  if comparison and (op == "==" or op == "!=") and (lk == "string" or rk == "string") and lk != rk then
    _expr(st, left)
    _push(st)
    _expr(st, right)
    _pop(st, 1)
    // Distinct scalar representations can only be equal if both are void.
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.cset(st.code, 0, "eq")
    arm.cmp_reg(st.code, 1, 9)
    arm.cset(st.code, 1, "eq")
    arm.and_reg(st.code, 0, 0, 1)
    if op == "!=" then
      arm.cmp_imm(st.code, 0, 0)
      arm.cset(st.code, 0, "eq")
    end if
    return st
  end if
  if comparison and op != "==" and op != "!=" and (lk == "string" or rk == "string" or lk == "bool" or rk == "bool") then
    _expr(st, left)
    _push(st)
    _expr(st, right)
    _pop(st, 1)
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply '" + op + "' to void", node))
    arm.cmp_reg(st.code, 1, 9)
    arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply '" + op + "' to void", node))
    arm.b(st.code, _error_target(st, 1200, "Cannot apply '" + op + "' to non-numeric values", node))
    return st
  end if
  if lk == "string" and rk == "string" and comparison then
    _expr(st, left)
    _push(st)
    _expr(st, right)
    arm.mov_reg(st.code, 1, 0)
    _pop(st, 0)
    arm.bl(st.code, "__mac_string_compare")
    arm.cmp_imm(st.code, 0, 0)
  else
    if (lk != "int" and lk != "bool" and lk != "void") or (rk != "int" and rk != "bool" and rk != "void") then return _fail(st, "operator " + op + " is not implemented for " + lk + " and " + rk, node) end if
    _expr(st, left)
    _push(st)
    _expr(st, right)
    _pop(st, 1)
    if comparison then
      if op != "==" and op != "!=" then
        _void(st, 9)
        arm.cmp_reg(st.code, 0, 9)
        arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply '" + op + "' to void", node))
        arm.cmp_reg(st.code, 1, 9)
        arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply '" + op + "' to void", node))
      end if
      arm.cmp_reg(st.code, 1, 0)
    else
      void_label = _label(st, "binary_void")
      done = _label(st, "binary_done")
      _void(st, 9)
      arm.cmp_reg(st.code, 0, 9)
      arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply '" + op + "' to void", node))
      arm.cmp_reg(st.code, 1, 9)
      arm.b_cond(st.code, "eq", _error_target(st, 1200, "Cannot apply '" + op + "' to void", node))
      if op == "+" then arm.add_reg(st.code, 0, 1, 0)
      else if op == "-" then arm.sub_reg(st.code, 0, 1, 0)
      else if op == "*" then arm.mul(st.code, 0, 1, 0)
      else if op == "&" then arm.and_reg(st.code, 0, 1, 0)
      else if op == "|" then arm.orr_reg(st.code, 0, 1, 0)
      else if op == "^" then arm.eor_reg(st.code, 0, 1, 0)
      else if op == "<<" or op == ">>" then
        arm.cmp_imm(st.code, 0, 0)
        arm.b_cond(st.code, "lt", void_label)
        // MiniLang x64 masks nonnegative shift counts to six bits.
        if op == "<<" then arm.lslv(st.code, 0, 1, 0)
        else arm.asrv(st.code, 0, 1, 0) end if
      else if op == "div" or op == "%" then
        arm.cmp_imm(st.code, 0, 0)
        arm.b_cond(st.code, "eq", void_label)
        arm.sdiv(st.code, 2, 1, 0)
        arm.msub(st.code, 3, 2, 0, 1)
        corrected = _label(st, "division_corrected")
        arm.cmp_imm(st.code, 3, 0)
        arm.b_cond(st.code, "eq", corrected)
        arm.eor_reg(st.code, 9, 3, 0)
        arm.cmp_imm(st.code, 9, 0)
        arm.b_cond(st.code, "ge", corrected)
        arm.sub_imm(st.code, 2, 2, 1)
        arm.add_reg(st.code, 3, 3, 0)
        arm.mark(st.code, corrected)
        if op == "div" then arm.mov_reg(st.code, 0, 2)
        else arm.mov_reg(st.code, 0, 3) end if
      else return _fail(st, "unsupported binary operator " + op, node) end if
      _normalise(st)
      arm.b(st.code, done)
      arm.mark(st.code, void_label)
      _void(st)
      arm.mark(st.code, done)
      return st
    end if
  end if
  condition = "eq"
  if op == "!=" then condition = "ne" end if
  if op == "<" then condition = "lt" end if
  if op == "<=" then condition = "le" end if
  if op == ">" then condition = "gt" end if
  if op == ">=" then condition = "ge" end if
  arm.cset(st.code, 0, condition)
  return st
end function

function _body(st, body)
  if 0 <= len(body) - 1 then
  for i = 0 to len(body) - 1
    _statement(st, body[i])
    if st.error_message != "" then return st end if
  end for
  end if
  return st
end function

function _statement(st, node)
  kind = t.ast_kind(node)
  if kind == "Assign" or kind == "ConstDecl" then
    _expr(st, node.expr)
    if kind == "Assign" then
      declared = _annotation(node.declared_type)
      actual = _expr_kind(st, node.expr)
      if declared != "" and actual != declared and (actual != "void" or node.declared_optional == false) then return _fail(st, "declared binding requires " + declared + ", got " + actual, node) end if
      if declared != "" and declared != "void" and node.declared_optional == false then
        _void(st, 9)
        arm.cmp_reg(st.code, 0, 9)
        arm.b_cond(st.code, "eq", _error_target(st, 1308, "Expected value of type " + declared))
      end if
    end if
    return _store_binding(st, node.name, _expr_kind(st, node.expr), node)
  end if
  if kind == "Print" then
    value_kind = _expr_kind(st, node.expr)
    _expr(st, node.expr)
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "eq", _error_target(st, 1304, "Cannot print void", node))
    if value_kind == "string" then arm.bl(st.code, "__mac_print_string")
    else if value_kind == "bool" then arm.bl(st.code, "__mac_print_bool")
    else if value_kind == "int" or value_kind == "void" then arm.bl(st.code, "__mac_print_int")
    else return _fail(st, "unsupported print type " + value_kind, node) end if
    return st
  end if
  if kind == "ExprStmt" then return _expr(st, node.expr) end if
  if kind == "Return" then
    if typeof(st.current) != "struct" then return _fail(st, "return outside function", node) end if
    if t.ast_is_node(node.expr) then
      actual = _expr_kind(st, node.expr)
      if actual != "void" and actual != st.current.result_kind then return _fail(st, "inconsistent function return representation", node) end if
      _expr(st, node.expr)
    else _void(st) end if
    arm.b(st.code, st.return_label)
    return st
  end if
  if kind == "If" then
    done = _label(st, "if_done")
    clauses = [[node.cond, node.then_body]] + node.elifs
    if 0 <= len(clauses) - 1 then
    for ci = 0 to len(clauses) - 1
      next_clause = _label(st, "if_next")
      _expr(st, clauses[ci][0])
      _truth(st, _expr_kind(st, clauses[ci][0]))
      arm.cmp_imm(st.code, 0, 0)
      arm.b_cond(st.code, "eq", next_clause)
      _body(st, clauses[ci][1])
      arm.b(st.code, done)
      arm.mark(st.code, next_clause)
    end for
    end if
    _body(st, node.else_body)
    arm.mark(st.code, done)
    return st
  end if
  if kind == "While" or kind == "DoWhile" then
    head = _label(st, "loop_head")
    check = _label(st, "loop_check")
    done = _label(st, "loop_done")
    st.loops = st.loops + [[done, check]]
    if kind == "While" then arm.b(st.code, check) end if
    arm.mark(st.code, head)
    _body(st, node.body)
    arm.mark(st.code, check)
    _expr(st, node.cond)
    _truth(st, _expr_kind(st, node.cond))
    arm.cmp_imm(st.code, 0, 0)
    arm.b_cond(st.code, "ne", head)
    arm.mark(st.code, done)
    st.loops = t.arr_drop_last(st.loops)
    return st
  end if
  if kind == "For" then
    if _expr_kind(st, node.start) != "int" or _expr_kind(st, node.end_expr) != "int" then return _fail(st, "range bounds must be int", node) end if
    plan = _for_plan(st, node)
    if typeof(plan) != "array" then return _fail(st, "missing range frame plan", node) end if
    _expr(st, node.start)
    _store_binding(st, plan[0], "int", node)
    _expr(st, node.end_expr)
    _store_binding(st, plan[1], "int", node)
    _push(st)
    _load_binding(st, plan[0], node)
    _pop(st, 1)
    arm.cmp_reg(st.code, 0, 1)
    ascending = _label(st, "for_ascending")
    ready = _label(st, "for_ready")
    arm.b_cond(st.code, "le", ascending)
    arm.mov_imm(st.code, 0, -1)
    arm.b(st.code, ready)
    arm.mark(st.code, ascending)
    arm.mov_imm(st.code, 0, 1)
    arm.mark(st.code, ready)
    _store_binding(st, plan[2], "int", node)
    head = _label(st, "for_head")
    step = _label(st, "for_step")
    done = _label(st, "for_done")
    st.loops = st.loops + [[done, step]]
    st.scope_aliases = st.scope_aliases + [[node.var, plan[0]]]
    arm.mark(st.code, head)
    _body(st, node.body)
    arm.mark(st.code, step)
    _load_binding(st, plan[0], node)
    _push(st)
    _load_binding(st, plan[1], node)
    _pop(st, 1)
    arm.cmp_reg(st.code, 1, 0)
    arm.b_cond(st.code, "eq", done)
    // Increment by the entry-time direction and keep the range state local.
    arm.mov_reg(st.code, 0, 1)
    _push(st)
    _load_binding(st, plan[2], node)
    _pop(st, 1)
    arm.add_reg(st.code, 0, 1, 0)
    _normalise(st)
    _store_binding(st, plan[0], "int", node)
    arm.b(st.code, head)
    arm.mark(st.code, done)
    st.scope_aliases = t.arr_drop_last(st.scope_aliases)
    st.loops = t.arr_drop_last(st.loops)
    return st
  end if
  if kind == "Break" or kind == "Continue" then
    if len(st.loops) == 0 then return _fail(st, "loop control outside loop", node) end if
    count = 1
    if kind == "Break" then count = node.count end if
    if typeof(count) != "int" or count < 1 or count > len(st.loops) then return _fail(st, "invalid break count", node) end if
    index = 0
    if kind == "Continue" then index = 1 end if
    arm.b(st.code, st.loops[len(st.loops) - count][index])
    return st
  end if
  if kind == "GlobalDecl" or kind == "Import" or kind == "NamespaceDecl" then return st end if
  return _fail(st, "unsupported statement " + kind, node)
end function

function _prologue(st, locals)
  arm.stp_pre(st.code, 29, 30, 31, -16)
  arm.add_imm(st.code, 29, 31, 0)
  size = ((locals * 8 + 15) div 16) * 16
  if size > 4095 then return _fail(st, "function frame exceeds the initial 4095-byte limit") end if
  if size > 0 then arm.sub_imm(st.code, 31, 31, size) end if
  return st
end function

function _epilogue(st)
  arm.add_imm(st.code, 31, 29, 0)
  arm.ldp_post(st.code, 29, 30, 31, 16)
  arm.ret(st.code)
  return st
end function

function _emit_function(st, index)
  fn = st.functions[index]
  if fn.emitted then return st end if
  fn.emitted = true
  st.current = fn
  st.prefix = fn.prefix
  st.return_label = "__mac_return_" + index
  st.loops = []
  node = fn.node
  if node.variadic_index >= 0 or node.is_async or node.is_iterator or node.is_synchronized then return _fail(st, "function requires an unsupported calling convention: " + fn.name, node) end if
  if 0 <= len(fn.types) - 1 then
  for ti = 0 to len(fn.types) - 1
    if fn.types[ti] != "int" and fn.types[ti] != "bool" and fn.types[ti] != "string" and fn.types[ti] != "args" and fn.types[ti] != "void" then return _fail(st, "unsupported parameter type " + fn.types[ti], node) end if
  end for
  end if
  if fn.result_kind != "int" and fn.result_kind != "bool" and fn.result_kind != "string" and fn.result_kind != "void" then return _fail(st, "unsupported return type " + fn.result_kind, node) end if
  arm.mark(st.code, "__mac_function_" + index)
  _prologue(st, len(fn.locals) + 4)
  if 0 <= len(fn.types) - 1 then
  for pi = 0 to len(fn.types) - 1
    arm.sub_imm(st.code, 9, 29, pi * 8 + 8)
    if pi < 8 then arm.str(st.code, pi, 9)
    else
      arm.ldr(st.code, 10, 29, 16 + (pi - 8) * 8)
      arm.str(st.code, 10, 9)
    end if
  end for
  end if
  // Save the error origin in this recursive frame, then enter this function.
  arm.address(st.code, 9, "__mac_context")
  ci = 0
  while ci < 3
    arm.ldr(st.code, 10, 9, ci * 8)
    arm.sub_imm(st.code, 11, 29, (len(fn.locals) + ci + 1) * 8)
    arm.str(st.code, 10, 11)
    ci = ci + 1
  end while
  arm.address(st.code, 10, _string(st, _script_name(st, t.ast_filename(node))))
  arm.str(st.code, 10, 9, 0)
  arm.address(st.code, 10, _string(st, fn.name))
  arm.str(st.code, 10, 9, 8)
  _void(st)
  if len(fn.types) <= len(fn.locals) - 1 then
  for li = len(fn.types) to len(fn.locals) - 1
    arm.sub_imm(st.code, 9, 29, li * 8 + 8)
    arm.str(st.code, 0, 9)
  end for
  end if
  _body(st, node.body)
  _void(st)
  arm.mark(st.code, st.return_label)
  arm.address(st.code, 9, "__mac_context")
  ci = 0
  while ci < 3
    arm.sub_imm(st.code, 11, 29, (len(fn.locals) + ci + 1) * 8)
    arm.ldr(st.code, 10, 11)
    arm.str(st.code, 10, 9, ci * 8)
    ci = ci + 1
  end while
  _epilogue(st)
  return st
end function

/// System write wrapper with partial-write handling and explicit failure exit.
function _runtime_write(st)
  arm.mark(st.code, "__mac_write_all")
  arm.stp_pre(st.code, 29, 30, 31, -16)
  arm.add_imm(st.code, 29, 31, 0)
  arm.stp_pre(st.code, 19, 20, 31, -16)
  arm.mov_reg(st.code, 19, 0)
  arm.mov_reg(st.code, 20, 1)
  arm.mark(st.code, "__mac_write_loop")
  arm.cmp_imm(st.code, 20, 0)
  arm.b_cond(st.code, "eq", "__mac_write_done")
  arm.mov_imm(st.code, 0, 1)
  arm.mov_reg(st.code, 1, 19)
  arm.mov_reg(st.code, 2, 20)
  _import_call(st, "write")
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "le", "__mac_io_error")
  arm.add_reg(st.code, 19, 19, 0)
  arm.sub_reg(st.code, 20, 20, 0)
  arm.b(st.code, "__mac_write_loop")
  arm.mark(st.code, "__mac_write_done")
  arm.ldp_post(st.code, 19, 20, 31, 16)
  _epilogue(st)
  arm.mark(st.code, "__mac_io_error")
  arm.mov_imm(st.code, 0, 74)
  _import_call(st, "exit")
  arm.b(st.code, "__mac_io_error")
  return st
end function

function _runtime_print(st)
  true_label = _string(st, "true")
  false_label = _string(st, "false")
  void_label = _string(st, "void")
  newline = _string(st, "\n")
  arm.mark(st.code, "__mac_write_string")
  _prologue(st, 0)
  arm.ldr(st.code, 1, 0)
  arm.add_imm(st.code, 0, 0, 8)
  arm.bl(st.code, "__mac_write_all")
  _epilogue(st)
  arm.mark(st.code, "__mac_print_bool")
  _void(st, 9)
  arm.cmp_reg(st.code, 0, 9)
  arm.b_cond(st.code, "eq", "__mac_print_void")
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "eq", "__mac_print_false")
  arm.address(st.code, 0, true_label)
  arm.b(st.code, "__mac_print_string")
  arm.mark(st.code, "__mac_print_false")
  arm.address(st.code, 0, false_label)
  arm.b(st.code, "__mac_print_string")
  arm.mark(st.code, "__mac_print_void")
  arm.b(st.code, _error_target(st, 1304, "Cannot print void"))
  arm.mark(st.code, "__mac_print_string")
  _void(st, 9)
  arm.cmp_reg(st.code, 0, 9)
  arm.b_cond(st.code, "eq", "__mac_print_void")
  _prologue(st, 0)
  arm.ldr(st.code, 1, 0)
  arm.add_imm(st.code, 0, 0, 8)
  arm.bl(st.code, "__mac_write_all")
  arm.address(st.code, 0, newline, 8)
  arm.mov_imm(st.code, 1, 1)
  arm.bl(st.code, "__mac_write_all")
  _epilogue(st)
  arm.mark(st.code, "__mac_print_int")
  _void(st, 9)
  arm.cmp_reg(st.code, 0, 9)
  arm.b_cond(st.code, "eq", "__mac_print_void")
  _prologue(st, 8)
  arm.add_imm(st.code, 1, 31, 63)
  arm.mov_imm(st.code, 2, 10)
  arm.str(st.code, 2, 1, 0, 1)
  arm.mov_imm(st.code, 3, 1)
  arm.cmp_imm(st.code, 0, 0)
  arm.cset(st.code, 4, "lt")
  arm.b_cond(st.code, "ge", "__mac_digits")
  arm.sub_reg(st.code, 0, 31, 0)
  arm.mark(st.code, "__mac_digits")
  arm.udiv(st.code, 5, 0, 2)
  arm.msub(st.code, 6, 5, 2, 0)
  arm.add_imm(st.code, 6, 6, 48)
  arm.sub_imm(st.code, 1, 1, 1)
  arm.str(st.code, 6, 1, 0, 1)
  arm.add_imm(st.code, 3, 3, 1)
  arm.mov_reg(st.code, 0, 5)
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "ne", "__mac_digits")
  arm.cmp_imm(st.code, 4, 0)
  arm.b_cond(st.code, "eq", "__mac_digits_done")
  arm.sub_imm(st.code, 1, 1, 1)
  arm.mov_imm(st.code, 6, 45)
  arm.str(st.code, 6, 1, 0, 1)
  arm.add_imm(st.code, 3, 3, 1)
  arm.mark(st.code, "__mac_digits_done")
  arm.mov_reg(st.code, 0, 1)
  arm.mov_reg(st.code, 1, 3)
  arm.bl(st.code, "__mac_write_all")
  _epilogue(st)
  return st
end function

function _runtime_compare(st)
  arm.mark(st.code, "__mac_string_compare")
  _prologue(st, 4)
  // Void compares before real strings; equality remains well defined.
  arm.cmp_reg(st.code, 0, 1)
  arm.b_cond(st.code, "eq", "__mac_compare_equal")
  _void(st, 9)
  arm.cmp_reg(st.code, 0, 9)
  arm.b_cond(st.code, "eq", "__mac_compare_less")
  arm.cmp_reg(st.code, 1, 9)
  arm.b_cond(st.code, "eq", "__mac_compare_greater")
  arm.ldr(st.code, 2, 0)
  arm.ldr(st.code, 3, 1)
  arm.str(st.code, 2, 31, 0)
  arm.str(st.code, 3, 31, 8)
  arm.cmp_reg(st.code, 2, 3)
  arm.b_cond(st.code, "le", "__mac_compare_length")
  arm.mov_reg(st.code, 2, 3)
  arm.mark(st.code, "__mac_compare_length")
  arm.add_imm(st.code, 0, 0, 8)
  arm.add_imm(st.code, 1, 1, 8)
  _import_call(st, "memcmp")
  // memcmp returns signed i32 in w0. Sign-extend explicitly.
  arm.lsl_imm(st.code, 0, 0, 32)
  arm.asr_imm(st.code, 0, 0, 32)
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "lt", "__mac_compare_less")
  arm.b_cond(st.code, "gt", "__mac_compare_greater")
  arm.ldr(st.code, 2, 31, 0)
  arm.ldr(st.code, 3, 31, 8)
  arm.cmp_reg(st.code, 2, 3)
  arm.b_cond(st.code, "lt", "__mac_compare_less")
  arm.b_cond(st.code, "gt", "__mac_compare_greater")
  arm.mark(st.code, "__mac_compare_equal")
  arm.mov_imm(st.code, 0, 0)
  arm.b(st.code, "__mac_compare_done")
  arm.mark(st.code, "__mac_compare_less")
  arm.mov_imm(st.code, 0, -1)
  arm.b(st.code, "__mac_compare_done")
  arm.mark(st.code, "__mac_compare_greater")
  arm.mov_imm(st.code, 0, 1)
  arm.mark(st.code, "__mac_compare_done")
  _epilogue(st)
  return st
end function

/// Render positive source line numbers without a trailing line break.
function _runtime_line(st)
  arm.mark(st.code, "__mac_print_line")
  _prologue(st, 8)
  arm.add_imm(st.code, 1, 31, 64)
  arm.mov_imm(st.code, 2, 10)
  arm.mov_imm(st.code, 3, 0)
  arm.mark(st.code, "__mac_line_digits")
  arm.udiv(st.code, 5, 0, 2)
  arm.msub(st.code, 6, 5, 2, 0)
  arm.add_imm(st.code, 6, 6, 48)
  arm.sub_imm(st.code, 1, 1, 1)
  arm.str(st.code, 6, 1, 0, 1)
  arm.add_imm(st.code, 3, 3, 1)
  arm.mov_reg(st.code, 0, 5)
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "ne", "__mac_line_digits")
  arm.mov_reg(st.code, 0, 1)
  arm.mov_reg(st.code, 1, 3)
  arm.bl(st.code, "__mac_write_all")
  _epilogue(st)
  return st
end function

function _runtime_origin(st)
  arm.mark(st.code, "__mac_print_origin")
  _prologue(st, 0)
  arm.address(st.code, 9, "__mac_context")
  arm.ldr(st.code, 0, 9, 0)
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "eq", "__mac_origin_done")
  arm.ldr(st.code, 0, 9, 16)
  arm.cmp_imm(st.code, 0, 0)
  arm.b_cond(st.code, "le", "__mac_origin_done")
  arm.address(st.code, 0, _string(st, "  at "))
  arm.bl(st.code, "__mac_write_string")
  arm.address(st.code, 9, "__mac_context")
  arm.ldr(st.code, 0, 9, 0)
  arm.bl(st.code, "__mac_write_string")
  arm.address(st.code, 0, _string(st, ":"))
  arm.bl(st.code, "__mac_write_string")
  arm.address(st.code, 9, "__mac_context")
  arm.ldr(st.code, 0, 9, 16)
  arm.bl(st.code, "__mac_print_line")
  arm.address(st.code, 0, _string(st, " in "))
  arm.bl(st.code, "__mac_write_string")
  arm.address(st.code, 9, "__mac_context")
  arm.ldr(st.code, 0, 9, 8)
  arm.bl(st.code, "__mac_print_string")
  arm.mark(st.code, "__mac_origin_done")
  _epilogue(st)
  return st
end function

/// Emit fatal errors for the scalar profile (structured error propagation follows later).
function _runtime_errors(st)
  ei = 0
  while ei < len(st.runtime_errors)
    item = st.runtime_errors[ei]
    text = "Error occured: no=" + item[1] + " message=" + item[2] + "\n"
    label = _string(st, text)
    arm.mark(st.code, item[0])
    if item[3] > 0 then
      arm.address(st.code, 9, "__mac_context")
      arm.mov_imm(st.code, 10, item[3])
      arm.str(st.code, 10, 9, 16)
    end if
    arm.address(st.code, 0, label, 8)
    arm.mov_imm(st.code, 1, len(bytes(text)))
    arm.bl(st.code, "__mac_write_all")
    arm.bl(st.code, "__mac_print_origin")
    arm.mov_imm(st.code, 0, 1)
    _import_call(st, "exit")
    arm.b(st.code, item[0])
    ei = ei + 1
  end while
  return st
end function

/// Compile already-loaded frontend nodes. Return a complete Mach-O byte image.
function compile_program(program, aliases, filename = "")
  prepared = try(macscope.prepare(program))
  if typeof(prepared) == "error" then return prepared end if
  program = prepared
  st = MacState(arm.new(), bytes(0), [], [], [], [], aliases, void, "", [], [], 0, "", "", ["write", "exit", "memcmp"], [], [], [], [], filename)
  _collect(st, program, "")
  // Replan after return inference so globals/local slots use the final scalar
  // representation of forward and mutually recursive calls.
  pass_index = 0
  changed = true
  while changed and pass_index <= len(st.functions) + 1
    changed = false
    st.globals = []
    st.forplans = []
    st.scope_aliases = []
    st.current = void
    ti = 0
    while ti < len(st.top)
      st.prefix = st.top[ti].prefix
      _plan_bindings(st, [st.top[ti].node], true)
      ti = ti + 1
    end while
    fi = 0
    while fi < len(st.functions)
      fn = st.functions[fi]
      st.current = fn
      st.prefix = fn.prefix
      fn.locals = []
      fn.globals = _declared_globals(fn.node.body)
      pi = 0
      while pi < len(fn.node.params)
        fn.locals = fn.locals + [MacBinding(fn.node.params[pi], fn.types[pi], pi * 8, false)]
        pi = pi + 1
      end while
      _plan_bindings(st, fn.node.body, false)
      if _annotation(fn.node.return_type) == "" then
        inferred = _infer_return(st, fn.node.body, "")
        if inferred == "" then inferred = "void" end if
        if inferred != fn.result_kind then changed = true; fn.result_kind = inferred end if
      end if
      fi = fi + 1
    end while
    pass_index = pass_index + 1
  end while
  if changed then return error(1, "macos-arm64: cyclic scalar return inference did not converge") end if
  st.current = void
  st.prefix = ""
  arm.mark(st.code, "__mac_entry")
  _prologue(st, 0)
  _void(st)
  if 0 <= len(st.globals) - 1 then
  for gi = 0 to len(st.globals) - 1
    arm.address(st.code, 9, "__mac_global_" + gi)
    arm.str(st.code, 0, 9)
  end for
  end if
  if 0 <= len(st.top) - 1 then
  for ti = 0 to len(st.top) - 1
    st.prefix = st.top[ti].prefix
    _statement(st, st.top[ti].node)
  end for
  end if
  st.prefix = ""
  main_index = _function_exact(st, "main")
  if main_index >= 0 then
    main_fn = st.functions[main_index]
    if len(main_fn.types) != 1 then _fail(st, "main requires one unused untyped args parameter", main_fn.node)
    else if main_fn.types[0] != "args" then _fail(st, "main requires one unused untyped args parameter", main_fn.node) end if
    _void(st)
    arm.bl(st.code, "__mac_function_" + main_index)
    st.queue = st.queue + [main_index]
    if main_fn.result_kind != "int" then arm.mov_imm(st.code, 0, 0) end if
    _void(st, 9)
    arm.cmp_reg(st.code, 0, 9)
    arm.b_cond(st.code, "ne", "__mac_exit")
  end if
  arm.mov_imm(st.code, 0, 0)
  arm.mark(st.code, "__mac_exit")
  _import_call(st, "exit")
  arm.b(st.code, "__mac_exit")
  qi = 0
  while qi < len(st.queue)
    _emit_function(st, st.queue[qi])
    qi = qi + 1
    if st.error_message != "" then return error(1, st.error_message) end if
  end while
  _runtime_write(st)
  _runtime_print(st)
  _runtime_compare(st)
  _runtime_line(st)
  _runtime_origin(st)
  _runtime_errors(st)
  if st.error_message != "" then return error(1, st.error_message) end if
  if st.code.error_message != "" then return error(1, st.code.error_message) end if
  data = bytes(len(st.globals) * 8 + 24, 0)
  layout = macho.plan_macho_arm64(st.code.size, len(st.rodata), len(data), len(st.imports))
  names = ["__mac_context"]
  values = [layout.data_va + len(st.globals) * 8]
  if 0 <= len(st.strings) - 1 then
  for si = 0 to len(st.strings) - 1
    names = names + [st.strings[si][1]]
    values = values + [layout.rodata_va + st.strings[si][2]]
  end for
  end if
  if 0 <= len(st.globals) - 1 then
  for gi = 0 to len(st.globals) - 1
    names = names + ["__mac_global_" + gi]
    values = values + [layout.data_va + st.globals[gi].slot]
  end for
  end if
  if 0 <= len(st.imports) - 1 then
  for ii = 0 to len(st.imports) - 1
    names = names + ["__mac_import_" + st.imports[ii]]
    values = values + [layout.got_va + ii * 8]
  end for
  end if
  text = try(arm.finish(st.code, layout.text_va, names, values))
  if st.code.error_message != "" then return error(1, st.code.error_message) end if
  if typeof(text) == "error" then return text end if
  return macho.build_macho_arm64(text, st.rodata, data, 0, st.imports)
end function
