// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
//! Ordinary managed bridges for shared module fields, methods and type identities.
package mlc.native_semantics
import std.string as s
import std.sort as sorting
import mlc.asm as a
import mlc.constants as c
import mlc.data as d
import mlc.tools as t
import mlc.minilang_parser as ml

/// Name prefix shared by all generated semantic bridge functions.
const PREFIX = "__ml_native_semantic_"
/// Synthetic source filename attributed to generated bridge AST nodes.
const SOURCE_NAME = "__ml_native_semantics__"

/// Use the same portable UTF-8 symbol spelling as the Python compiler.
/// @param key Symbol key to encode as lowercase hexadecimal.
function encoded_key(key)
  raw = bytes(key)
  digits = "0123456789abcdef"
  result = ""
  for each byte in raw
    result = result + digits[(byte >> 4) & 15] + digits[byte & 15]
  end for
  return result
end function

/// Build the generated bridge function name for one semantic key.
/// @param key Semantic key behind the bridge.
function function_name(key)
  return PREFIX + encoded_key(key)
end function

/// Bridges themselves use the complete local type plan and must not recurse.
/// @param state Compiler state inspected for module mode and the current function.
/// @param type_slot_only Restrict activation to type-slot emission without bridge recursion.
function active(state, type_slot_only = false)
  enabled = try(state.native_module_mode) == true
  if not enabled and typeof(try(state.heap_config)) == "array" then
    for each option in state.heap_config
      if typeof(option) == "array" and len(option) >= 2 and option[0] == "native_module_mode" and option[1] == true then enabled = true end if
    end for
  end if
  name = try(state._debug_current_function)
  if typeof(name) != "string" then name = "" end if
  return enabled and try(state.native_semantic_host) != true and not s.startsWith(name, "__ml_lib_") and (type_slot_only or not s.startsWith(name, PREFIX))
end function

/// Validate an identifier, optionally allowing dot-separated qualified segments.
/// @param name Candidate identifier text.
/// @param qualified Whether dots may separate identifier segments.
function _identifier(name, qualified)
  if typeof(name) != "string" or len(name) == 0 then return false end if
  raw = bytes(name)
  start = true
  for each ch in raw
    if qualified and ch == 46 then
      if start then return false end if
      start = true
    else
      letter = (ch >= 65 and ch <= 90) or (ch >= 97 and ch <= 122) or ch == 95
      if not letter and (start or ch < 48 or ch > 57) then return false end if
      start = false
    end if
  end for
  return not start
end function

/// Parse a decimal arity suffix, rejecting empty, non-digit, oversized, or non-canonical text.
/// @param text Digits to convert into an argument count.
function _arity(text)
  if typeof(text) != "string" or len(text) == 0 then return -1 end if
  value = 0
  for each ch in bytes(text)
    if ch < 48 or ch > 57 then return -1 end if
    value = value * 10 + ch - 48
    if value > 65535 then return -1 end if
  end for
  if "" + value != text then return -1 end if
  return value
end function

/// Accept plain identifiers and __ml_hidden qualified member spellings.
/// @param name Candidate member name.
function _member_name(name)
  if _identifier(name, false) then return true end if
  if typeof(name) != "string" then return false end if
  parts = s.split(name, "$")
  return len(parts) == 3 and parts[0] == "__ml_hidden" and _identifier(parts[1], true) and _identifier(parts[2], false)
end function

/// Keep compiler-generated overload slots out of the native module ABI.
/// @param name Lowered method name to check for an internal overload slot.
function _overload_internal(name)
  return s.startsWith(name, "__ml_method$") or s.startsWith(name, "__ml_super$") or s.startsWith(name, "__ml_overload$")
end function

/// Validate data-only metadata before generating a helper declaration.
/// @param operation Binary operation name to map onto a builtin.
function binary_builtin(operation)
  if operation == "is" then return "nativeIsBinaryStruct" end if
  if operation == "ptr" then return "nativeBinaryPtr" end if
  if operation == "size" then return "nativeBinarySize" end if
  if operation == "ref" then return "nativeBinaryRefOffset" end if
  return ""
end function

/// Split a semantic key into kind, member, and arity, or return error 1662.
/// @param key Semantic key such as get:field or call:2.
function describe_key(key)
  if typeof(key) != "string" then return error(1662, "Invalid native semantic key") end if
  parts = s.split(key, ":")
  if len(parts) == 2 then
    if (parts[0] == "get" or parts[0] == "set") and _member_name(parts[1]) then
      arity = 1
      if parts[0] == "set" then arity = 2 end if
      return [parts[0], parts[1], arity]
    end if
    if parts[0] == "is" and _identifier(parts[1], true) then return ["is", parts[1], 1] end if
    if parts[0] == "binary" and binary_builtin(parts[1]) != "" then
      arity = 1
      if parts[1] == "ref" then arity = 2 end if
      return ["binary", parts[1], arity]
    end if
    count = _arity(parts[1])
    if parts[0] == "call" and count >= 0 then return ["call", "", count + 1] end if
  end if
  if len(parts) == 3 and parts[0] == "binary" and parts[1] == "offset" and _member_name(parts[2]) then return ["binary-offset", parts[2], 1] end if
  if len(parts) == 3 and parts[0] == "method" and _member_name(parts[1]) then
    count = _arity(parts[2])
    if count >= 0 then return ["method", parts[1], count + 1] end if
  end if
  return error(1662, "Invalid native semantic key '" + key + "'")
end function

/// Register a semantic key for bridge generation and return its function label.
/// @param state Compiler state receiving the request map.
/// @param key Semantic key to register.
function request(state, key)
  descriptor = describe_key(key)
  if typeof(descriptor) != "array" then return descriptor end if
  label = "fn_user_" + function_name(key)
  if typeof(try(state.native_semantic_requests)) != "struct" then state.native_semantic_requests = t.fastmap_new(64) end if
  state.native_semantic_requests = t.fastmap_set(state.native_semantic_requests, key, [label, descriptor[2]])
  return label
end function

/// Insert a semantic key into the one-element fastmap container.
/// @param keys Container holding the key set.
/// @param key Semantic key to add.
function _add(keys, key)
  keys[0] = t.fastmap_set(keys[0], key, true)
end function

/// Collect replacement-compatible keys from every declaration in the type graph.
/// @param body Declaration nodes to walk.
/// @param prefix Namespace prefix inherited from enclosing scopes.
/// @param inherited_file Filename inherited across file switches.
/// @param packages Container mapping filenames to package prefixes.
/// @param keys Container collecting the discovered semantic keys.
function _declarations(body, prefix, inherited_file, packages, keys)
  current_file = inherited_file
  current_prefix = prefix
  for each node in body
    filename = t.ast_filename(node)
    if typeof(filename) != "string" or filename == "" then filename = current_file end if
    if filename != current_file then
      current_file = filename
      current_prefix = t.fastmap_get(packages[0], filename, "")
    end if
    kind = t.ast_kind(node)
    if kind == "NamespaceDecl" then
      current_prefix = node.name + "."
      packages[0] = t.fastmap_set(packages[0], filename, current_prefix)
    else if kind == "NamespaceDef" then
      _declarations(node.body, current_prefix + node.name + ".", current_file, packages, keys)
    else if kind == "StructDef" or kind == "InterfaceDef" or kind == "EnumDef" then
      name = try(node.qualified_name)
      if typeof(name) != "string" or name == "" then
        name = node.name
        if not s.contains(name, ".") then name = current_prefix + name end if
      end if
      _add(keys, "is:" + name)
      fields = try(node.fields)
      if typeof(fields) == "array" then
        for each field in fields
          _add(keys, "get:" + field)
          _add(keys, "set:" + field)
          _add(keys, "binary:offset:" + field)
        end for
        if kind == "StructDef" then
          if try(node.is_class) == true then
            minimum = try(node.constructor_min)
            maximum = try(node.constructor_max)
            if typeof(minimum) == "int" and typeof(maximum) == "int" and minimum >= 0 and maximum >= minimum then
              for arity = minimum to maximum
                _add(keys, "call:" + arity)
              end for
            end if
          else
            _add(keys, "call:" + len(fields))
          end if
        end if
      end if
      methods = try(node.methods)
      if typeof(methods) == "array" then
        for each method in methods
          if try(method.is_static) != true and not s.startsWith(method.name, "__ml_method$") and not s.startsWith(method.name, "__ml_super$") then
            maximum = len(method.params)
            minimum = maximum
            variadic = try(method.variadic_index)
            if typeof(variadic) == "int" and variadic >= 0 then minimum = variadic end if
            defaults = try(method.param_defaults)
            if typeof(defaults) == "array" then
              while minimum > 0 and minimum <= len(defaults) and t.ast_is_node(defaults[minimum - 1])
                minimum = minimum - 1
              end while
            end if
            name = method.name
            if s.startsWith(name, "__ml_overload$") then name = s.split(name, "$")[1] end if
            for arity = minimum to maximum
              _add(keys, "method:" + name + ":" + arity)
            end for
          end if
        end for
      end if
    end if
  end for
end function

/// Walk expressions and defaults without depending on compiler-internal fields.
/// @param node AST node whose subexpressions should be scanned.
/// @param keys Container collecting the semantic keys used by the node.
function _uses(node, keys)
  if typeof(node) == "array" then
    for each child in node
      _uses(child, keys)
    end for
    return
  end if
  kind = t.ast_kind(node)
  if kind == "Bin" then _uses(t.ast_left(node), keys); _uses(t.ast_right(node), keys); return end if
  if kind == "" or typeof(node) != "struct" then return end if
  if kind == "FunctionDef" or kind == "Lambda" then
    maximum = len(node.params)
    minimum = maximum
    variadic = try(node.variadic_index)
    if typeof(variadic) == "int" and variadic >= 0 then minimum = variadic end if
    defaults = try(node.param_defaults)
    if typeof(defaults) == "array" then
      while minimum > 0 and minimum <= len(defaults) and t.ast_is_node(defaults[minimum - 1])
        minimum = minimum - 1
      end while
    end if
    for arity = minimum to maximum
      _add(keys, "call:" + arity)
    end for
    _uses(node.param_defaults, keys)
    _uses(node.body, keys)
    return
  end if
  if kind == "TypeGuard" or kind == "IsType" or kind == "Assign" or kind == "Print" or kind == "SynchronizedDecl" or kind == "ConstDecl" or kind == "ExprStmt" or kind == "Return" or kind == "Yield" or kind == "Defer" or kind == "DeclaredDefault" then
    _uses(node.expr, keys)
    return
  end if
  if kind == "ArrayLit" then _uses(node.items, keys); return end if
  if kind == "Unary" then _uses(node.right, keys); return end if
  if kind == "AsmExpr" then _uses(node.args, keys); return end if
  if kind == "Coalesce" then _uses(node.left, keys); _uses(node.right, keys); return end if
  if kind == "Call" then
    _add(keys, "call:" + len(node.args))
    calkind = t.ast_kind(node.callee)
    if (calkind == "Member" or calkind == "SafeMember") and not _overload_internal(node.callee.name) then
      _add(keys, "method:" + node.callee.name + ":" + len(node.args))
    end if
    if calkind == "Var" and t.ast_name(node.callee) == "nativeBinaryOffset" and len(node.args) == 2 and t.ast_kind(node.args[1]) == "Str" then
      field = t.ast_value(node.args[1])
      if _member_name(field) then _add(keys, "binary:offset:" + field) end if
    end if
    _uses(node.callee, keys)
    _uses(node.args, keys)
    return
  end if
  if kind == "Index" then _uses(node.target, keys); _uses(node.index, keys); return end if
  if kind == "Member" or kind == "SafeMember" then
    if not _overload_internal(node.name) then _add(keys, "get:" + node.name) end if
    _uses(node.target, keys)
    return
  end if
  if kind == "NamespaceDef" then _uses(node.body, keys); return end if
  if kind == "SynchronizedBlock" then _uses(node.lock, keys); _uses(node.body, keys); _uses(node.cleanup, keys); return end if
  if kind == "SetMember" then _add(keys, "set:" + node.field); _uses(node.obj, keys); _uses(node.expr, keys); return end if
  if kind == "SetIndex" then _uses(node.target, keys); _uses(node.index, keys); _uses(node.expr, keys); return end if
  if kind == "If" then _uses(node.cond, keys); _uses(node.then_body, keys); _uses(node.elifs, keys); _uses(node.else_body, keys); return end if
  if kind == "While" or kind == "DoWhile" then _uses(node.cond, keys); _uses(node.body, keys); return end if
  if kind == "For" then _uses(node.start, keys); _uses(node.end_expr, keys); _uses(node.body, keys); return end if
  if kind == "ForEach" then _uses(node.iterable, keys); _uses(node.body, keys); return end if
  if kind == "SwitchCase" then _uses(node.values, keys); _uses(node.range_start, keys); _uses(node.range_end, keys); _uses(node.body, keys); return end if
  if kind == "Switch" then _uses(node.expr, keys); _uses(node.cases, keys); _uses(node.default_body, keys); return end if
  if kind == "StructDef" then _uses(node.methods, keys); _uses(node.field_defaults, keys); return end if
  if kind == "InterfaceDef" then _uses(node.methods, keys); return end if
  if kind == "EnumDef" then _uses(node.values, keys); return end if
end function

/// Semantic keys are ASCII; compare their bytes consistently across compilers.
/// @param left First key to compare.
/// @param right Second key to compare.
function _key_less(left, right)
  lhs = bytes(left)
  rhs = bytes(right)
  count = len(lhs)
  if len(rhs) < count then count = len(rhs) end if
  if count > 0 then
    for i = 0 to count - 1
      if lhs[i] < rhs[i] then return true end if
      if lhs[i] > rhs[i] then return false end if
    end for
  end if
  return len(lhs) < len(rhs)
end function

/// Append helpers after language lowering; catalog is [[key, functionName], ...].
/// @param program Lowered program to extend with bridge functions.
/// @param requested_keys Explicit keys to generate in addition to the discovered ones.
function prepare(program, requested_keys = [])
  keys = [t.fastmap_new(64)]
  for each key in requested_keys
    descriptor = try(describe_key(key))
    if typeof(descriptor) != "array" then return descriptor end if
    _add(keys, key)
  end for
  _add(keys, "is:error")
  for each name in ml.language_interface_names()
    _add(keys, "is:" + name)
  end for
  _add(keys, "call:2")
  for each operation in ["is", "ptr", "size", "ref"]
    _add(keys, "binary:" + operation)
  end for
  for each field in ["code", "message", "script", "func", "line"]
    _add(keys, "get:" + field)
    _add(keys, "set:" + field)
    _add(keys, "binary:offset:" + field)
  end for
  _declarations(program, "", "", [t.fastmap_new(64)], keys)
  _uses(program, keys)
  ordered = []
  for each pair in t.fastmap_items(keys[0])
    ordered = ordered + [pair[0]]
  end for
  sorting.sortBy(ordered, _key_less)
  catalog = t.arr_chunk_new(len(ordered))
  helpers = t.arr_chunk_new(len(ordered))
  for each key in ordered
    descriptor = try(describe_key(key))
    if typeof(descriptor) != "array" then return descriptor end if
    kind = descriptor[0]
    member = descriptor[1]
    arity = descriptor[2]
    name = function_name(key)
    params = ["receiver"]
    if arity > 1 then
      for i = 0 to arity - 2
        params = params + ["argument" + i]
      end for
    end if
    catalog = t.arr_chunk_push(catalog, [key, name])
    receiver = ml.Var("Var", "receiver", 0, SOURCE_NAME)
    body = []
    if kind == "get" then
      value = ml.Member("Member", receiver, member, 0, SOURCE_NAME)
      body = [ml.Return("Return", value, 0, SOURCE_NAME)]
    else if kind == "set" then
      argument = ml.Var("Var", "argument0", 0, SOURCE_NAME)
      body = [ml.SetMember("SetMember", receiver, member, argument, 0, SOURCE_NAME), ml.Return("Return", argument, 0, SOURCE_NAME)]
    else if kind == "is" then
      value = ml.IsType("IsType", receiver, member, false, 0, SOURCE_NAME)
      body = [ml.Return("Return", value, 0, SOURCE_NAME)]
    else if kind == "binary" or kind == "binary-offset" then
      builtin = binary_builtin(member)
      args = [receiver]
      if kind == "binary-offset" then
        builtin = "nativeBinaryOffset"
        args = args + [ml.Str("Str", member, 0, SOURCE_NAME)]
      else if arity == 2 then
        args = args + [ml.Var("Var", "argument0", 0, SOURCE_NAME)]
      end if
      value = ml.Call("Call", ml.Var("Var", builtin, 0, SOURCE_NAME), args, array(len(args), void), 0, SOURCE_NAME)
      body = [ml.Return("Return", value, 0, SOURCE_NAME)]
    else
      args = []
      if arity > 1 then
        for i = 1 to arity - 1
          args = args + [ml.Var("Var", params[i], 0, SOURCE_NAME)]
        end for
      end if
      target = receiver
      if kind == "method" then target = ml.Member("Member", receiver, member, 0, SOURCE_NAME) end if
      value = ml.Call("Call", target, args, array(len(args), void), 0, SOURCE_NAME)
      body = [ml.Return("Return", value, 0, SOURCE_NAME)]
    end if
    helper = ml._new_function_node(name, params, body, false, false, false, [], [], [], -1, void, false, false, false, 0, SOURCE_NAME)
    helpers = t.arr_chunk_push(helpers, helper)
  end for
  return [program + t.arr_chunk_finish(helpers), t.arr_chunk_finish(catalog)]
end function

/// Find the qualified name of a struct or enum by its local compiler id.
/// @param state Compiler state holding the type id tables.
/// @param kind Type kind selecting the struct or enum table.
/// @param local_id Local numeric type id to resolve.
function _type_name(state, kind, local_id)
  table = state.struct_ids
  if kind == "enum" then table = state.enum_ids end if
  for each pair in table
    if typeof(pair) == "array" and len(pair) >= 2 and pair[1] == local_id then return pair[0] end if
    if typeof(pair) == "struct" and pair.value == local_id then return pair.key end if
  end for
  return ""
end function

/// The binder writes the host ID directly into this module-owned uint64 slot.
/// @param state Compiler state receiving the data slot.
/// @param kind Type kind whose slot is emitted.
/// @param local_id Local numeric type id stored in the slot.
/// @param qname Qualified type name; resolved from state when empty.
function type_slot(state, kind, local_id, qname = "")
  if not active(state, true) or (kind == "struct" and local_id == c.ERROR_STRUCT_ID) then return "" end if
  if qname == "" then qname = _type_name(state, kind, local_id) end if
  if qname == "" then return "" end if
  label = "native_type_" + kind + "_" + encoded_key(qname)
  if typeof(try(state.native_type_slots)) != "struct" then state.native_type_slots = t.fastmap_new(64) end if
  if not t.fastmap_has(state.native_type_slots, label) then
    state.data = d.data_pad_align(state.data, 8)
    state.data = d.data_add_u64(state.data, label, local_id)
    state.native_type_slots = t.fastmap_set(state.native_type_slots, label, [kind, qname, local_id])
  end if
  return label
end function

/// Compare a register against a type id, routing through the shared slot when one exists.
/// @param state Compiler state receiving the compare instructions.
/// @param register Register holding the runtime type id.
/// @param kind Type kind of the compared id.
/// @param local_id Expected local type id.
/// @param qname Qualified type name passed to the slot lookup.
/// @param width Compare width in bits, either 32 or 64.
function type_cmp(state, register, kind, local_id, qname = "", width = 32)
  label = type_slot(state, kind, local_id, qname)
  if label == "" then
    if width == 64 then
      state.asm = a.cmp_r64_imm(state.asm, register, local_id)
    else
      state.asm = a.cmp_r32_imm(state.asm, register, local_id)
    end if
    return state
  end if
  scratch = "r11"
  scratch32 = "r11d"
  if register == "r11" or register == "r11d" then scratch = "rax"; scratch32 = "eax" end if
  state.asm = a.push_reg(state.asm, scratch)
  state.asm = a.lea_r64_rip(state.asm, scratch, label)
  state.asm = a.mov_r64_membase_disp(state.asm, scratch, scratch, 0)
  if width == 64 then
    state.asm = a.cmp_r64_r64(state.asm, register, scratch)
  else
    state.asm = a.cmp_r32_r32(state.asm, register, scratch32)
  end if
  state.asm = a.pop_reg(state.asm, scratch)
  return state
end function

/// Store a type id at a memory operand, using the shared slot when one exists.
/// @param state Compiler state receiving the store instructions.
/// @param base Base register of the destination operand.
/// @param offset Byte offset of the destination field.
/// @param kind Type kind of the stored id.
/// @param local_id Local numeric type id to store.
/// @param qname Qualified type name passed to the slot lookup.
function type_store(state, base, offset, kind, local_id, qname = "")
  label = type_slot(state, kind, local_id, qname)
  if label == "" then
    state.asm = a.mov_membase_disp_imm32(state.asm, base, offset, local_id, false)
    return state
  end if
  scratch = "r10"
  if base == "r10" then scratch = "r11" end if
  state.asm = a.push_reg(state.asm, scratch)
  state.asm = a.lea_r64_rip(state.asm, scratch, label)
  state.asm = a.mov_r64_membase_disp(state.asm, scratch, scratch, 0)
  state.asm = a.mov_membase_disp_r32(state.asm, base, offset, scratch + "d")
  state.asm = a.pop_reg(state.asm, scratch)
  return state
end function

/// Emit an enum value tag, combining the shared type slot with the variant payload when available.
/// @param state Compiler state receiving the enum encoding.
/// @param qname Qualified enum name for the type slot.
/// @param local_id Local numeric enum id.
/// @param variant Enum variant payload encoded into the tag.
function emit_enum(state, qname, local_id, variant)
  label = type_slot(state, "enum", local_id, qname)
  if label == "" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_enum(local_id, variant))
    return state
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, label)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.push_reg(state.asm, "r11")
  state.asm = a.mov_r64_imm64(state.asm, "r11", ((variant & 0xFFFF) << 19) | c.TAG_ENUM)
  state.asm = a.or_r64_r64(state.asm, "rax", "r11")
  state.asm = a.pop_reg(state.asm, "r11")
  return state
end function
