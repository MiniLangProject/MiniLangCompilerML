/*
Copyright 2026 Nils Kopal

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

// Lowers MiniLang expressions, calls, constants and native interop to x64.
//! Provides the mlc codegen codegen_expr package.

package mlc.codegen.codegen_expr
import std.string as s
import mlc.asm as a
import mlc.constants as c
import mlc.tools as t
import mlc.data as d
import mlc.minilang_parser as ml
import mlc.native_semantics as native_semantics
import mlc.shared_runtime as shared_runtime
import mlc.codegen.codegen_scope as scope
import mlc.codegen.codegen_opt as opt
import mlc.codegen.codegen_core as core
import mlc.codegen.codegen_runtime as rt
import mlc.codegen.codegen_memory as mem
import mlc.codegen.codegen_threads as th
import mlc.darwin_callbacks as darwincb
import mlc.darwin_abi as darwinabi
import mlc.darwin_aggregate as darwinagg

/// Report whether native semantic bridges apply to this compilation.
/// @param state Code generation state.
function native_semantics_active(state)
  return native_semantics.active(state)
end function

/// Emit a regular managed call with left-to-right GC-rooted arguments.
/// @param state Code generation state threaded through expression lowering.
/// @param key Native semantic key identifying the bridge function.
/// @param arguments Lowered argument expression nodes.
/// @param node Call-site AST node, currently unused by this emitter.
function emit_native_semantic_call(state, key, arguments, node)
  name = native_semantics.function_name(key)
  if typeof(_user_function_get(state, name)) != "struct" then
    state.diagnostics = state.diagnostics + ["Missing native semantic bridge '" + key + "'"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  label = native_semantics.request(state, key)
  count = len(arguments)
  base = core.alloc_expr_temps(state, count * 8)
  if typeof(base) != "int" or base <= 0 then
    state.diagnostics = state.diagnostics + ["Expression temp overflow in native semantic call"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  for i = 0 to count - 1
    state = cg_emit_expr(state, arguments[i])
    state.asm = a.mov_rsp_disp32_rax(state.asm, base + i * 8)
  end for
  if count >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base) end if
  if count >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base + 8) end if
  if count >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", base + 16) end if
  if count >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", base + 24) end if
  if count > 4 then
    for i = 4 to count - 1
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + i * 8)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (i - 4) * 8, "r11")
    end for
  end if
  state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
  state.asm = a.call(state.asm, label)
  state = _emit_auto_errprop(state)
  state = core.free_expr_temps(state, count * 8)
  if count > 4 then
    for i = 4 to count - 1
      state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20 + (i - 4) * 8, t.enc_void(), true)
    end for
  end if
  return state
end function

/// Explicit success/value envelope for compile-time expression evaluation.
struct ConstEvalResult
  /// Whether `ConstEvalResult` represents a successful result.
  ok,
  /// Value associated with `ConstEvalResult`.
  value,
end struct

/// Cost and control-flow summary used by the bounded inliner.
struct InlineStats
  /// Cost associated with `InlineStats`.
  cost,
  /// Stmt count associated with `InlineStats`.
  stmt_count,
  /// Call count associated with `InlineStats`.
  call_count,
  /// Branch count associated with `InlineStats`.
  branch_count,
  /// Max call args associated with `InlineStats`.
  max_call_args,
  /// Whether `InlineStats.has_loop` contains loop.
  has_loop,
  /// Whether `InlineStats.has_switch` contains switch.
  has_switch,
  /// Whether `InlineStats.has_nested_fn` contains nested fn.
  has_nested_fn,
end struct

/// Represents arg normalize result.
struct ArgNormalizeResult
  /// Whether `ArgNormalizeResult` represents a successful result.
  ok,
  /// Args associated with `ArgNormalizeResult`.
  args,
  /// Diagnostic message carried by `ArgNormalizeResult`.
  message,
end struct

/// Compiler-only expression evaluated in the namespace declaring its default.
struct DeclaredDefault
  node_kind,
  expr,
  name,
  _pos,
  _filename,
end struct

/// Keep inserted defaults independent of the caller's lexical bindings.
/// @internal
function _declared_default_expr(expr, qname, filename = "")
  kind = t.ast_kind(expr)
  if kind == "Num" or kind == "Bool" or kind == "Str" or kind == "VoidLit" then return expr end if
  source_file = filename
  if typeof(source_file) != "string" or source_file == "" then source_file = t.ast_filename(expr) end if
  return DeclaredDefault("DeclaredDefault", expr, qname, t.ast_pos(expr), source_file)
end function

/// Borrow the caller's frame and error boundary without its name/type scope.
/// @internal
function _emit_declared_default(state, expr)
  saved_stack = state.scope_stack
  saved_declared = state.scope_declared
  saved_indexes = state.scope_index_stack
  saved_declared_indexes = state.scope_declared_index_stack
  saved_globals = state.func_globals
  saved_global_map = state.func_global_map
  saved_global_index = state.func_global_map_index
  saved_value_types = state.known_value_types
  saved_numeric_types = state.known_numeric_value_types
  saved_int_names = state.known_int_names
  saved_loops = state.loop_index_fast_stack
  saved_scalars = state.scalar_structs
  saved_qprefix = state.current_qname_prefix
  saved_fprefix = state.current_file_prefix
  saved_alias_file = state.current_alias_file
  saved_qualify = state.qualify_cache
  saved_param_names = try(state.current_fn_param_names)

  globals = []
  global_index = t.fastmap_new(16)
  if typeof(saved_stack) == "array" and len(saved_stack) > 0 then globals = saved_stack[0] end if
  if typeof(saved_indexes) == "array" and len(saved_indexes) > 0 then global_index = saved_indexes[0] end if
  state.scope_stack = [globals, []]
  state.scope_declared = [[], []]
  state.scope_index_stack = [global_index, t.fastmap_new(16)]
  state.scope_declared_index_stack = [t.fastmap_new(16), t.fastmap_new(16)]
  state.func_globals = []
  state.func_global_map = []
  state.func_global_map_index = t.fastmap_new(16)
  state.known_value_types = t.fastmap_new(16)
  state.known_numeric_value_types = []
  state.known_int_names = t.fastmap_new(16)
  state.loop_index_fast_stack = []
  state.scalar_structs = []
  if typeof(saved_param_names) == "array" then state.current_fn_param_names = [] end if
  qname = _coerce_name(expr.name)
  dot = s.lastIndexOf(qname, ".")
  state.current_qname_prefix = ""
  if dot >= 0 then state.current_qname_prefix = s.substr(qname, 0, dot + 1) end if
  state.current_file_prefix = _strpair_get(state.file_prefix_map, expr._filename)
  dfn = try(expr._filename)
  if typeof(dfn) == "string" and dfn != "" then state.current_alias_file = dfn end if
  state.qualify_cache = t.fastmap_new(64)

  // Native inline emission stores its callback in _inline_param_stack; its
  // parameter bindings are in the isolated scopes above, so retain the callback.
  state = cg_emit_expr(state, expr.expr)

  state.scope_stack = saved_stack
  state.scope_declared = saved_declared
  state.scope_index_stack = saved_indexes
  state.scope_declared_index_stack = saved_declared_indexes
  state.func_globals = saved_globals
  state.func_global_map = saved_global_map
  state.func_global_map_index = saved_global_index
  state.known_value_types = saved_value_types
  state.known_numeric_value_types = saved_numeric_types
  state.known_int_names = saved_int_names
  state.loop_index_fast_stack = saved_loops
  state.scalar_structs = saved_scalars
  if typeof(saved_param_names) == "array" then state.current_fn_param_names = saved_param_names end if
  state.current_qname_prefix = saved_qprefix
  state.current_file_prefix = saved_fprefix
  state.current_alias_file = saved_alias_file
  state.qualify_cache = saved_qualify
  return state
end function

/// Lower variadic is direct var expression behavior to native x64.
/// @internal
function _variadic_is_direct_var(ex, name)
  return t.ast_is_node(ex) and t.ast_kind(ex) == "Var" and _coerce_name(t.ast_name(ex)) == name
end function

/// Lower variadic expr safe expression behavior to native x64.
/// @internal
function _variadic_expr_safe(ex, name, allow_direct)
  if typeof(ex) == "void" or ex == 0 then return true end if
  if t.ast_is_node(ex) == false then return true end if
  kind = _coerce_name(t.ast_kind(ex))
  if kind == "Var" then
    if _coerce_name(t.ast_name(ex)) == name then return allow_direct end if
    return true
  end if
  if kind == "Index" then
    return _variadic_expr_safe(try(ex.target), name, true) and _variadic_expr_safe(try(ex.index), name, false)
  end if
  if kind == "Call" then
    callee = try(ex.callee)
    args = try(ex.args)
    if typeof(args) != "array" then args = [] end if
    callee_name = ""
    if t.ast_is_node(callee) and t.ast_kind(callee) == "Var" then callee_name = _coerce_name(t.ast_name(callee)) end if
    if (callee_name == "len" or callee_name == "typeof" or callee_name == "typeName") and len(args) == 1 and _variadic_is_direct_var(args[0], name) then return true end if
    if _variadic_expr_safe(callee, name, false) == false then return false end if
    if len(args) > 0 then
      for i = 0 to len(args) - 1
        if _variadic_expr_safe(args[i], name, false) == false then return false end if
      end for
    end if
    return true
  end if
  if kind == "Bin" then return _variadic_expr_safe(t.ast_left(ex), name, false) and _variadic_expr_safe(t.ast_right(ex), name, false) end if
  if kind == "Unary" then return _variadic_expr_safe(t.ast_right(ex), name, false) end if
  if kind == "IsType" or kind == "TypeGuard" then return _variadic_expr_safe(try(ex.expr), name, false) end if
  if kind == "Member" or kind == "SafeMember" then return _variadic_expr_safe(try(ex.target), name, false) end if
  if kind == "ArrayLit" then
    items = try(ex.items)
    if typeof(items) == "array" and len(items) > 0 then
      for i = 0 to len(items) - 1
        if _variadic_expr_safe(items[i], name, false) == false then return false end if
      end for
    end if
    return true
  end if
  // Unknown expression shapes are safe only if their common child slots do
  // not contain the variadic parameter directly or transitively.
  if _variadic_expr_safe(try(ex.expr), name, false) == false then return false end if
  if _variadic_expr_safe(try(ex.target), name, false) == false then return false end if
  if _variadic_expr_safe(try(ex.index), name, false) == false then return false end if
  return true
end function

/// Lower variadic stmts safe expression behavior to native x64.
/// @internal
function _variadic_stmts_safe(body, name)
  if typeof(body) != "array" or len(body) <= 0 then return true end if
  for i = 0 to len(body) - 1
    st = body[i]
    if typeof(st) != "struct" then continue end if
    kind = _coerce_name(t.ast_kind(st))
    if kind == "Assign" or kind == "ConstDecl" or kind == "SynchronizedDecl" then
      if _coerce_name(try(st.name)) == name or _variadic_expr_safe(try(st.expr), name, false) == false then return false end if
    else if kind == "Return" or kind == "Yield" or kind == "Defer" or kind == "ExprStmt" or kind == "Print" then
      if _variadic_expr_safe(try(st.expr), name, false) == false then return false end if
    else if kind == "SetIndex" then
      if _variadic_is_direct_var(try(st.target), name) then return false end if
      if _variadic_expr_safe(try(st.target), name, false) == false or _variadic_expr_safe(try(st.index), name, false) == false or _variadic_expr_safe(try(st.expr), name, false) == false then return false end if
    else if kind == "SetMember" then
      if _variadic_expr_safe(try(st.obj), name, false) == false or _variadic_expr_safe(try(st.expr), name, false) == false then return false end if
    else if kind == "ForEach" then
      if _variadic_expr_safe(try(st.iterable), name, true) == false or _variadic_stmts_safe(try(st.body), name) == false then return false end if
      continue
    else
      if _variadic_expr_safe(try(st.expr), name, false) == false or _variadic_expr_safe(try(st.cond), name, false) == false or _variadic_expr_safe(try(st.start), name, false) == false or _variadic_expr_safe(try(st.end_expr), name, false) == false or _variadic_expr_safe(try(st.iterable), name, false) == false or _variadic_expr_safe(try(st.lock), name, false) == false then return false end if
    end if
    if kind == "If" then
      if _variadic_stmts_safe(try(st.then_body), name) == false or _variadic_stmts_safe(try(st.else_body), name) == false then return false end if
      elifs = try(st.elifs)
      if typeof(elifs) == "array" and len(elifs) > 0 then
        for j = 0 to len(elifs) - 1
          if _variadic_expr_safe(elifs[j][0], name, false) == false or _variadic_stmts_safe(elifs[j][1], name) == false then return false end if
        end for
      end if
    else if kind == "Switch" then
      cases = try(st.cases)
      if typeof(cases) == "array" and len(cases) > 0 then
        for j = 0 to len(cases) - 1
          if _variadic_stmts_safe(try(cases[j].body), name) == false then return false end if
        end for
      end if
      if _variadic_stmts_safe(try(st.default_body), name) == false then return false end if
    else if kind != "ForEach" then
      nested = try(st.body)
      if typeof(nested) == "array" and _variadic_stmts_safe(nested, name) == false then return false end if
    end if
  end for
  return true
end function

/// Lower variadic param stack safe expression behavior to native x64.
/// @internal
function _variadic_param_stack_safe(fn)
  if typeof(fn) != "struct" then return false end if
  if typeof(try(fn._ml_native_key)) == "string" and fn._ml_native_key != "" then return false end if
  // Object emission releases non-inline bodies before later callers are
  // lowered. A cached escape proof must outlive that body, just as in Python.
  cached = try(fn._ml_stack_variadic_safe)
  if typeof(cached) == "bool" then return cached end if
  index = try(fn.variadic_index)
  params = try(fn.params)
  if typeof(index) != "int" or index < 0 or typeof(params) != "array" or index >= len(params) then return false end if
  safe = _variadic_stmts_safe(try(fn.body), _coerce_name(params[index]))
  fn._ml_stack_variadic_safe = safe
  return safe
end function

/// Lower normalize declared call args expression behavior to native x64.
/// @internal
function _normalize_declared_call_args(expr, fn, implicit)
  supplied = try(expr.args)
  if typeof(supplied) != "array" then supplied = [] end if
  names = try(expr.arg_names)
  if typeof(names) != "array" then names = [] end if
  params_all = try(fn.params)
  if typeof(params_all) != "array" then params_all = [] end if
  defaults_all = try(fn.param_defaults)
  if typeof(defaults_all) != "array" then defaults_all = [] end if
  params = []
  defaults = []
  if implicit < len(params_all) then
    for i = implicit to len(params_all) - 1
      params = params + [params_all[i]]
      dv = void
      if i < len(defaults_all) then dv = defaults_all[i] end if
      defaults = defaults + [dv]
    end for
  end if
  raw_variadic = try(fn.variadic_index)
  if typeof(raw_variadic) != "int" then raw_variadic = -1 end if
  variadic = -1
  if raw_variadic >= implicit then variadic = raw_variadic - implicit end if
  fixed_count = len(params)
  if variadic >= 0 then fixed_count = variadic end if
  slots = array(fixed_count, void)
  extras = []
  next_pos = 0
  used_names = []
  if len(supplied) > 0 then
    for i = 0 to len(supplied) - 1
      arg_name = void
      if i < len(names) then arg_name = names[i] end if
      if typeof(arg_name) != "string" then
        while next_pos < fixed_count and typeof(slots[next_pos]) != "void"
          next_pos = next_pos + 1
        end while
        if next_pos < fixed_count then
          slots[next_pos] = supplied[i]
          next_pos = next_pos + 1
        else if variadic >= 0 then
          extras = extras + [supplied[i]]
        else
          return ArgNormalizeResult(false, [], "Function " + fn.name + " expects " + len(params) + " args, got " + len(supplied))
        end if
        continue
      end if
      duplicate_name = false
      if len(used_names) > 0 then
        for ui = 0 to len(used_names) - 1
          if used_names[ui] == arg_name then duplicate_name = true break end if
        end for
      end if
      if duplicate_name then return ArgNormalizeResult(false, [], "Argument '" + arg_name + "' was supplied more than once") end if
      used_names = used_names + [arg_name]
      index = -1
      if len(params) > 0 then
        for j = 0 to len(params) - 1
          if params[j] == arg_name then index = j break end if
        end for
      end if
      if index < 0 then return ArgNormalizeResult(false, [], "Unknown named argument '" + arg_name + "' for " + fn.name) end if
      if index == variadic then return ArgNormalizeResult(false, [], "Variadic parameter '" + arg_name + "' cannot be supplied by name") end if
      if index >= fixed_count or typeof(slots[index]) != "void" then return ArgNormalizeResult(false, [], "Argument '" + arg_name + "' was supplied more than once") end if
      slots[index] = supplied[i]
    end for
  end if
  if fixed_count > 0 then
    for i = 0 to fixed_count - 1
      if typeof(slots[i]) == "void" then
        default_value = void
        if i < len(defaults) then default_value = defaults[i] end if
        if typeof(default_value) == "void" then return ArgNormalizeResult(false, [], "Missing required argument '" + params[i] + "' for " + fn.name) end if
        slots[i] = _declared_default_expr(default_value, _coerce_name(try(fn.name)), t.ast_filename(fn))
      end if
    end for
  end if
  if variadic >= 0 then
    tail = ml.ArrayLit("ArrayLit", extras, false, try(expr._pos), try(expr._filename))
    if implicit == 0 and _variadic_param_stack_safe(fn) then tail.stack_variadic = true end if
    slots = slots + [tail]
  end if
  return ArgNormalizeResult(true, slots, "")
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _opt_truthy(v)
  tv = typeof(v)
  if tv == "void" then return false end if
  if tv == "bool" then return v end if
  if tv == "int" or tv == "float" then return v != 0 end if
  if tv == "string" then return v != "" end if
  if tv == "array" then return len(v) != 0 end if
  if tv == "bytes" then return len(v) != 0 end if
  return true
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _is_number_no_bool(v)
  tv = typeof(v)
  if tv == "int" or tv == "float" then return true end if
  return false
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _is_int_no_bool(v)
  return typeof(v) == "int"
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _coerce_name(v)
  tv = typeof(v)
  if tv == "string" then return v end if
  if tv == "struct" then
    nm = try(v.name)
    if typeof(nm) == "string" then return nm end if
    vv = try(v.value)
    if typeof(vv) == "string" then return vv end if
    return ""
  end if
  if tv == "int" or tv == "bool" or tv == "float" then return "" + v end if
  return ""
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _named_array_get(arr, key)
  if typeof(arr) != "array" or len(arr) <= 0 then return 0 end if
  for i = 0 to len(arr) - 1
    it = arr[i]
    if typeof(it) == "struct" and it.key == key then
      return it.values
    end if
    if typeof(it) == "array" and len(it) >= 2 and it[0] == key then
      return it[1]
    end if
  end for
  return 0
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _named_int_get(arr, key, defaultv)
  if typeof(arr) != "array" or len(arr) <= 0 then return defaultv end if
  for i = 0 to len(arr) - 1
    it = arr[i]
    if typeof(it) == "struct" and it.key == key then
      if typeof(it.value) == "int" then return it.value end if
      return defaultv
    end if
    if typeof(it) == "array" and len(it) >= 2 and it[0] == key then
      if typeof(it[1]) == "int" then return it[1] end if
      return defaultv
    end if
  end for
  return defaultv
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_struct_id_get(state, key, defaultv)
  if typeof(state.struct_ids_index) == "struct" then
    v0 = t.fastmap_get(state.struct_ids_index, key, defaultv)
    if typeof(v0) == "int" then return v0 end if
  end if
  return _named_int_get(state.struct_ids, key, defaultv)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_enum_id_get(state, key, defaultv)
  if typeof(state.enum_ids_index) == "struct" then
    v0 = t.fastmap_get(state.enum_ids_index, key, defaultv)
    if typeof(v0) == "int" then return v0 end if
  end if
  return _named_int_get(state.enum_ids, key, defaultv)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_named_array_get(index_map, arr, key)
  if typeof(index_map) == "struct" then
    return t.fastmap_get(index_map, key, 0)
  end if
  return _named_array_get(arr, key)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_struct_fields_get(state, key)
  return _state_named_array_get(state.struct_fields_index, state.struct_fields, key)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_struct_field_types_get(state, key)
  return _state_named_array_get(0, state.struct_field_types, key)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_struct_methods_get(state, key)
  return _state_named_array_get(state.struct_methods_index, state.struct_methods, key)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_enum_variants_get(state, key)
  return _state_named_array_get(state.enum_variants_index, state.enum_variants, key)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _state_struct_static_methods_get(state, key)
  return _state_named_array_get(state.struct_static_methods_index, state.struct_static_methods, key)
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _strpair_get(arr, key)
  if typeof(arr) == "struct" then
    v0 = t.fastmap_get(arr, key, "")
    if typeof(v0) == "string" then return v0 end if
    return ""
  end if
  if typeof(arr) != "array" or len(arr) <= 0 then return "" end if
  for i = 0 to len(arr) - 1
    it = arr[i]
    if typeof(it) == "struct" and it.key == key then
      if typeof(it.value) == "string" then return it.value end if
      return ""
    end if
    if typeof(it) == "array" and len(it) >= 2 and it[0] == key then
      if typeof(it[1]) == "string" then return it[1] end if
      return ""
    end if
  end for
  return ""
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _method_map_get(map_arr, method_name)
  if typeof(map_arr) == "struct" then
    mv = t.fastmap_get(map_arr, method_name, "")
    if typeof(mv) == "string" then return mv end if
    return ""
  end if
  if typeof(map_arr) != "array" or len(map_arr) <= 0 then return "" end if
  for i = 0 to len(map_arr) - 1
    it = map_arr[i]
    if typeof(it) == "array" and len(it) >= 2 and _coerce_name(it[0]) == method_name then
      return _coerce_name(it[1])
    end if
    if typeof(it) == "struct" and _coerce_name(it.key) == method_name then
      return _coerce_name(it.value)
    end if
  end for
  return ""
end function

/// Lower user function get expression behavior to native x64.
/// @internal
function _user_function_get(state, qname)
  arr = state.user_functions
  idx_map = state.user_function_index
  if typeof(idx_map) == "struct" and typeof(arr) == "array" then
    idx = t.fastmap_get(idx_map, qname, -1)
    if typeof(idx) == "int" and idx >= 0 and idx < len(arr) then
      it0 = arr[idx]
      if typeof(it0) == "array" and len(it0) == 2 and it0[0] == qname then return it0[1] end if
    end if
  end if
  if typeof(arr) != "array" or len(arr) <= 0 then return 0 end if
  for i = 0 to len(arr) - 1
    it = arr[i]
    if typeof(it) == "array" and len(it) == 2 and it[0] == qname then return it[1] end if
    if typeof(it) == "struct" and it.key == qname then return it.value end if
  end for
  return 0
end function

/// Report whether shared-library dynamic dispatch must be linked into the image.
/// @param state Code generation state with native imports and known functions.
function dynamic_dispatch_enabled(state)
  return not state.library_mode and len(state.native_imports) > 0 and
    typeof(_user_function_get(state, "std.reflect.shared.SharedLibrary.init")) == "struct"
end function


/// Reports whether has any global prefix.
/// @internal
function _has_any_global_prefix(state, base)
  if typeof(base) != "string" or base == "" then return false end if
  if typeof(state.qualify_cache) == "struct" then
    hit_cached = t.fastmap_get(state.qualify_cache, "@pref|" + base, -1)
    if typeof(hit_cached) == "int" then
      if hit_cached != 0 then return true end if
      return false
    end if
  end if
  pref = base + "."
  found = false

  uf = state.user_functions
  if typeof(uf) == "array" and len(uf) > 0 then
    for i = 0 to len(uf) - 1
      it = uf[i]
      if typeof(it) == "array" and len(it) >= 1 and typeof(it[0]) == "string" then
        if s.startsWith(it[0], pref) then
          found = true
          break
        end if
      end if
      if typeof(it) == "struct" and typeof(it.key) == "string" then
        if s.startsWith(it.key, pref) then
          found = true
          break
        end if
      end if
    end for
  end if

  if found == false then
    eids = state.enum_ids
    if typeof(eids) == "array" and len(eids) > 0 then
      for i = 0 to len(eids) - 1
        it2 = eids[i]
        if typeof(it2) == "struct" and typeof(it2.key) == "string" then
          if s.startsWith(it2.key, pref) then
            found = true
            break
          end if
        end if
      end for
    end if
  end if

  if found == false then
    sids = state.struct_ids
    if typeof(sids) == "array" and len(sids) > 0 then
      for i = 0 to len(sids) - 1
        it3 = sids[i]
        if typeof(it3) == "struct" and typeof(it3.key) == "string" then
          if s.startsWith(it3.key, pref) then
            found = true
            break
          end if
        end if
      end for
    end if
  end if

  if found == false then
    gls = state.globals
    gl_count = 0
    if t.arr_vec_is(gls) then
      gl_count = t.arr_vec_count(gls)
    else if typeof(gls) == "array" then
      gl_count = len(gls)
    end if
    if gl_count > 0 then
      for i = 0 to gl_count - 1
        g = void
        if t.arr_vec_is(gls) then g = t.arr_vec_get(gls, i, void) else g = gls[i] end if
        if typeof(g) == "struct" and typeof(g.name) == "string" then
          if s.startsWith(g.name, pref) then
            found = true
            break
          end if
        end if
      end for
    end if
  end if

  if typeof(state.qualify_cache) == "struct" then
    if found then
      state.qualify_cache = t.fastmap_set(state.qualify_cache, "@pref|" + base, 1)
    else
      state.qualify_cache = t.fastmap_set(state.qualify_cache, "@pref|" + base, 0)
    end if
  end if
  return found
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _compile_symbol_has(state, key)
  if typeof(key) != "string" or key == "" then return false end if
  if typeof(_user_function_get(state, key)) == "struct" then return true end if
  if typeof(_extern_sig_get(state, key)) == "struct" then return true end if
  if typeof(_state_struct_fields_get(state, key)) == "array" then return true end if
  if _state_enum_id_get(state, key, -1) >= 0 then return true end if
  return false
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _builtin_label(name)
  nm = name
  if typeof(nm) != "string" then return "" end if
  if nm == "len" then return "fn_builtin_len" end if
  if nm == "toNumber" then return "fn_toNumber" end if
  if nm == "toFloat" then return "fn_toFloat" end if
  if nm == "typeof" then return "fn_typeof" end if
  if nm == "typeName" then return "fn_typeName" end if
  if nm == "input" then return "fn_builtin_input" end if
  if nm == "gc_collect" then return "fn_builtin_gc_collect" end if
  if nm == "gc_collect_async" then return "fn_builtin_gc_collect_async" end if
  if nm == "gc_frame_step" then return "fn_builtin_gc_frame_step" end if
  if nm == "gc_set_limit" then return "fn_builtin_gc_set_limit" end if
  if nm == "gc_stat" then return "fn_gc_stat" end if
  if nm == "gc_lock_stat" then return "fn_gc_lock_stat" end if
  if nm == "decode" then return "fn_decode" end if
  if nm == "decodeZ" then return "fn_decodeZ" end if
  if nm == "decode16Z" then return "fn_decode16Z" end if
  if nm == "hex" then return "fn_hex" end if
  if nm == "fromHex" then return "fn_fromHex" end if
  if nm == "slice" then return "fn_slice" end if
  if nm == "bytesHash" then return "fn_bytes_hash" end if
  if nm == "stringHash" then return "fn_string_hash" end if
  if nm == "bytesStartsWith" then return "fn_bytes_startswith" end if
  if nm == "bytesEndsWith" then return "fn_bytes_endswith" end if
  if nm == "bytesIndexOf" then return "fn_bytes_indexof" end if
  if nm == "bytesLastIndexOf" then return "fn_bytes_lastindexof" end if
  if nm == "bytesCompare" then return "fn_bytes_compare" end if
  if nm == "str" then return "fn_value_to_string" end if
  if nm == "stringSlice" then return "fn_string_slice" end if
  if nm == "stringIndexOf" then return "fn_string_indexof" end if
  if nm == "stringLastIndexOf" then return "fn_string_lastindexof" end if
  if nm == "stringStartsWith" then return "fn_string_startswith" end if
  if nm == "stringEndsWith" then return "fn_string_endswith" end if
  if nm == "stringRepeat" then return "fn_string_repeat" end if
  if nm == "stringTrimLeftAscii" then return "fn_string_ltrim_ascii" end if
  if nm == "stringTrimRightAscii" then return "fn_string_rtrim_ascii" end if
  if nm == "stringTrimAscii" then return "fn_string_trim_ascii" end if
  if nm == "stringIsBlankAscii" then return "fn_string_is_blank_ascii" end if
  if nm == "stringReverse" then return "fn_string_reverse" end if
  if nm == "stringToLowerAscii" then return "fn_string_to_lower_ascii" end if
  if nm == "stringToUpperAscii" then return "fn_string_to_upper_ascii" end if
  if nm == "stringEqualsIgnoreCaseAscii" then return "fn_string_eq_ignore_case_ascii" end if
  if nm == "stringJoin" then return "fn_string_join" end if
  if nm == "copyBytes" then return "fn_builtin_copyBytes" end if
  if nm == "copyArray" then return "fn_builtin_copyArray" end if
  if nm == "copyStringBytes" then return "fn_builtin_copyStringBytes" end if
  if nm == "fillBytes" then return "fn_builtin_fillBytes" end if
  if nm == "callStats" then return "fn_callStats" end if
  if nm == "heap_count" then return "fn_heap_count" end if
  if nm == "heap_bytes_used" then return "fn_heap_bytes_used" end if
  if nm == "heap_bytes_committed" then return "fn_heap_bytes_committed" end if
  if nm == "heap_bytes_reserved" then return "fn_heap_bytes_reserved" end if
  if nm == "heap_free_bytes" then return "fn_heap_free_bytes" end if
  if nm == "heap_free_blocks" then return "fn_heap_free_blocks" end if
  return ""
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _next_lid(state)
  lid = state.label_id
  state.label_id = state.label_id + 1
  return lid
end function

/// Resolve return contracts only for an unshadowed, immutable callable. A function declaration does not constrain later values stored in its global slot.
/// @internal
function _opt_static_user_fn(state, ex)
  raw = _expr_to_qualname(state, ex)
  if raw == "" then return "" end if
  dot = s.indexOf(raw, ".", 0)
  root = raw
  if dot >= 0 then root = s.substr(raw, 0, dot) end if
  owner = state.typeflow_function
  if typeof(owner) == "struct" then
    if _arr_has_str(try(owner._ml_locals), root) or _arr_has_str(try(owner._ml_captures), root) or _arr_has_str(try(owner.params), root) then return "" end if
  else
    binding = scope.resolve_binding(state, root)
    if typeof(binding) == "struct" and binding.kind != "global" then return "" end if
  end if
  qn = _native_callback_resolve_user_fn(state, ex)
  if t.fastmap_get(state.mutable_user_functions, qn, 0) != 0 then return "" end if
  return qn
end function

/// Lower native callback resolve user fn expression behavior to native x64.
/// @internal
/// Parse an integer-register C signature written as a source string.
function _native_signature(expr, callback)
  if t.ast_kind(expr) != "Str" then return void end if
  spelling = t.ast_value(expr)
  open_at = s.indexOf(spelling, "(", 0)
  if open_at < 0 or not s.endsWith(spelling, ")") then return void end if
  result = s.trim(s.substr(spelling, 0, open_at))
  body = s.trim(s.substr(spelling, open_at + 1, len(spelling) - open_at - 2))
  scalars = ["ptr", "i32", "u32", "i64", "u64", "size_t"]
  if result != "void" and not _arr_has_str(scalars, result) then return void end if
  params = []
  if body != "" then
    for each part in s.split(body, ",")
      ty = s.trim(part)
      if not _arr_has_str(scalars, ty) and (callback or (ty != "bytes" and ty != "cstr")) then return void end if
      params = params + [ty]
    end for
  end if
  return [result, params]
end function

/// Validate that a native scalar fits the declared ABI and MiniLang representation.
/// @param state Code-generation state with the converted scalar in RAX.
/// @param ty Scalar ABI type declared by the native signature.
/// @param invalid Label reached when the scalar is outside the supported range.
function _emit_native_scalar_check(state, ty, invalid)
  if ty == "u32" then
    state.asm = a.mov_r32_r32(state.asm, "r11d", "eax")
  else if ty == "i32" then
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 32)
    state.asm = a.sar_r64_imm8(state.asm, "r11", 32)
  else
    if ty == "u64" or ty == "size_t" then
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "s", invalid)
    end if
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
  end if
  state.asm = a.cmp_r64_r64(state.asm, "r11", "rax")
  state.asm = a.jcc(state.asm, "ne", invalid)
  return state
end function

/// Emit an indirect call while retaining the original managed argument roots.
/// @param state Code-generation state for the call site.
/// @param args AST arguments containing the address, signature and native arguments.
/// @param pos Source offset used when reporting argument conversion failures.
function _emit_native_call(state, args, pos)
  sig = void
  if len(args) >= 2 then sig = _native_signature(args[1], false) end if
  if typeof(sig) != "array" or (state.target != "windows-x64" and state.target != "linux-x64") then
    state.diagnostics = state.diagnostics + ["nativeCall requires a literal C signature on Windows or Linux x64"]
    return state
  end if
  result = sig[0]
  params = sig[1]
  count = len(params)
  if len(args) != count + 2 or count > 32 then
    state.diagnostics = state.diagnostics + ["nativeCall argument count must match the signature (maximum 32)"]
    return state
  end if
  size = (1 + 2 * count) * 8
  root = core.alloc_expr_temps(state, size)
  lid = _next_lid(state)
  invalid = "native_call_invalid_" + lid
  done = "native_call_done_" + lid
  state = cg_emit_expr(state, args[0])
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.and_r64_imm(state.asm, "r11", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", invalid)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
  state.asm = a.jcc(state.asm, "le", invalid)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", root, "rax")
  i = 0
  while i < count
    state = cg_emit_expr(state, args[i + 2])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", root + (1 + i) * 8, "rax")
    i = i + 1
  end while
  slots = root + (1 + count) * 8
  i = 0
  for each ty in params
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", root + (1 + i) * 8)
    if ty == "ptr" then
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.and_r64_imm(state.asm, "r11", 7)
      integer_or_null = "native_call_ptr_" + lid + "_" + i
      state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
      state.asm = a.jcc(state.asm, "e", integer_or_null)
      state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_VOID)
      state.asm = a.jcc(state.asm, "ne", invalid)
      state.asm = a.mark(state.asm, integer_or_null)
    end if
    abi = ty
    if ty == "size_t" then abi = "u64" end if
    if ty == "u32" then abi = "i64" end if
    state = _emit_extern_arg_to_native(state, abi, invalid, pos, 0, 0)
    if ty != "bytes" and ty != "cstr" then state = _emit_native_scalar_check(state, ty, invalid) end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", slots + i * 8, "rax")
    i = i + 1
  end for
  threaded = state.native_threads_possible
  if threaded then
    state.used_helpers = state.used_helpers + ["fn_gc_native_enter", "fn_gc_native_leave"]
    state = mem.emit_gc_release_handoffs(state)
    state.asm = a.call(state.asm, "fn_gc_native_enter")
  end if
  linux = state.is_elf_target
  regs = ["rcx", "rdx", "r8", "r9"]
  shadow = 32
  if linux then
    regs = ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
    shadow = 0
  end if
  stack_count = count - len(regs)
  if stack_count < 0 then stack_count = 0 end if
  save = t.align_up(shadow + stack_count * 8, 16)
  frame = save
  if linux then frame = frame + 176 end if
  state.asm = a.sub_rsp_imm32(state.asm, frame)
  if linux then
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", save, "rdi")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", save + 8, "rsi")
    for j = 0 to 9
      state.asm = a.movdqu_membase_disp_xmm(state.asm, "rsp", save + 16 + j * 16, "xmm" + (j + 6))
    end for
  end if
  i = 0
  while i < count
    reg = "rax"
    if i < len(regs) then reg = regs[i] end if
    state.asm = a.mov_r64_membase_disp(state.asm, reg, "rsp", frame + slots + i * 8)
    state.asm = a.sar_r64_imm8(state.asm, reg, 3)
    if i >= len(regs) then
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", shadow + (i - len(regs)) * 8, reg)
    end if
    i = i + 1
  end while
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", frame + root)
  state.asm = a.sar_rax_imm8(state.asm, 3)
  state.asm = a.call_rax(state.asm)
  if linux then
    state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rsp", save)
    state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "rsp", save + 8)
    for j = 0 to 9
      state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm" + (j + 6), "rsp", save + 16 + j * 16)
    end for
  end if
  state.asm = a.add_rsp_imm32(state.asm, frame)
  if threaded then
    state.asm = a.call(state.asm, "fn_gc_native_leave")
  end if
  if result == "i64" or result == "u64" or result == "size_t" or result == "ptr" then
    state = _emit_native_scalar_check(state, result, invalid)
  end if
  if result == "u32" then
    state.asm = a.mov_r32_r32(state.asm, "eax", "eax")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  else
    if result == "size_t" then result = "u64" end if
    state = _emit_extern_ret_from_native(state, result, invalid, pos)
  end if
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, invalid)
  state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Invalid nativeCall address, argument or result")
  state.asm = a.mark(state.asm, done)
  state = core.free_expr_temps(state, size)
  return _emit_auto_errprop(state)
end function

/// Resolve a callback expression to a qualified user-function name.
/// @param state Code-generation state with the current namespace and import aliases.
/// @param ex AST expression naming the callback function.
function _native_callback_resolve_user_fn(state, ex)
  qn = _expr_to_qualname(state, ex)
  if qn == "" then return "" end if
  qn = _apply_import_alias(state, qn)
  if typeof(_user_function_get(state, qn)) == "struct" then return qn end if
  cands = _qname_with_prefixes(state, qn)
  if typeof(cands) == "array" and len(cands) > 0 then
    for i = 0 to len(cands) - 1
      cand = _coerce_name(cands[i])
      if cand == "" then continue end if
      if typeof(_user_function_get(state, cand)) == "struct" then return cand end if
    end for
  end if
  return ""
end function

/// Lower emit native callback ret lresult expression behavior to native x64.
/// @internal
function _emit_native_callback_ret_lresult(state, l_zero, l_done)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.and_r64_imm(state.asm, "r11", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_zero + "_int")
  state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_BOOL)
  state.asm = a.jcc(state.asm, "e", l_zero + "_bool")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_zero + "_int")
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_zero + "_bool")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 3)
  state.asm = a.jmp(state.asm, l_done)
  return state
end function

/// Lower emit native callback wndproc expression behavior to native x64.
/// @internal
/// Adapt a native integer-register callback to MiniLang's managed ABI.
function _emit_typed_native_callback(state, fn_qn, sig)
  result = sig[0]
  params = sig[1]
  fn = _user_function_get(state, fn_qn)
  if (state.target != "windows-x64" and state.target != "linux-x64") or len(params) != len(fn.params) or len(params) > 6 or fn.variadic_index >= 0 or _is_instance_method_qname(state, fn_qn) then
    state.diagnostics = state.diagnostics + ["nativeCallback requires a fixed-arity function matching the signature (maximum 6)"]
    return state
  end if
  lid = _next_lid(state)
  entry = "native_typed_cb_" + lid
  after = entry + "_after"
  failed = entry + "_failed"
  result_ready = entry + "_result"
  restore = entry + "_restore"
  running = entry + "_running"
  linux = state.is_elf_target
  library = state.library_mode
  threaded = state.native_threads_possible
  incoming = ["rcx", "rdx", "r8", "r9"]
  if linux then incoming = ["rdi", "rsi", "rdx", "rcx", "r8", "r9"] end if
  managed = ["rcx", "rdx", "r8", "r9"]
  saved = ["rbx", "rbp", "rsi", "rdi", "r12", "r13", "r14", "r15"]
  // Outgoing arguments, incoming arguments, state, result, library context
  // and the Win64 nonvolatile XMM registers.
  frame = 344
  state.asm = a.lea_rax_rip(state.asm, entry)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jmp(state.asm, after)
  state.asm = a.mark(state.asm, entry)
  for each reg in saved
    state.asm = a.push_reg(state.asm, reg)
  end for
  state.asm = a.sub_rsp_imm32(state.asm, frame)
  i = 0
  while i < len(params)
    reg = "rax"
    if i < len(incoming) then
      reg = incoming[i]
    else
      state.asm = a.mov_r64_membase_disp(state.asm, reg, "rsp", frame + 64 + 40 + (i - 4) * 8)
    end if
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 48 + i * 8, reg)
    i = i + 1
  end while
  if not linux then
    for j = 0 to 9
      state.asm = a.movdqu_membase_disp_xmm(state.asm, "rsp", 176 + j * 16, "xmm" + (j + 6))
    end for
  end if
  if library then
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 112)
    state.asm = a.call(state.asm, "ml_library_enter")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", failed)
  else if th.uses_win_host_tls(state) then
    state = th.emit_win_host_callback_enter(state, 112, failed, running)
  else if threaded then
    state.used_helpers = state.used_helpers + ["fn_gc_native_enter", "fn_gc_native_leave"]
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 96, 0, false)
    state.asm = a.mov_r11_gs_qword_28(state.asm)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", th.THREAD_GC_STATE)
    state.asm = a.cmp_r32_imm(state.asm, "eax", th.GC_THREAD_NATIVE)
    state.asm = a.jcc(state.asm, "ne", running)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 96, 1, false)
    state.asm = a.call(state.asm, "fn_gc_native_leave")
    state.asm = a.mark(state.asm, running)
  end if
  i = 0
  for each ty in params
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 48 + i * 8)
    if ty == "u32" then
      state.asm = a.mov_r32_r32(state.asm, "eax", "eax")
    else if ty == "i32" then
      state.asm = a.shl_rax_imm8(state.asm, 32)
      state.asm = a.sar_rax_imm8(state.asm, 32)
    else
      state = _emit_native_scalar_check(state, ty, entry + "_zero")
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    if i < 4 then
      state.asm = a.mov_r64_r64(state.asm, managed[i], "rax")
    else
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32 + (i - 4) * 8, "rax")
    end if
    i = i + 1
  end for
  state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
  state.asm = a.call(state.asm, "fn_user_" + fn_qn)
  if result != "void" then
    converted = entry + "_converted"
    state = _emit_native_callback_ret_lresult(state, entry + "_tag", converted)
    state.asm = a.mark(state.asm, converted)
    state = _emit_native_scalar_check(state, result, entry + "_zero")
    state.asm = a.jmp(state.asm, result_ready)
  end if
  state.asm = a.mark(state.asm, entry + "_zero")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mark(state.asm, result_ready)
  if library then
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 112)
    state.asm = a.call(state.asm, "ml_library_leave")
  else if th.uses_win_host_tls(state) then
    state = th.emit_win_host_callback_leave(state, 112, entry + "_resume")
  else if threaded then
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 104, "rax")
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 96)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", entry + "_resume")
    state.asm = a.call(state.asm, "fn_gc_native_enter")
    state.asm = a.mark(state.asm, entry + "_resume")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 104)
  end if
  state.asm = a.jmp(state.asm, restore)
  state.asm = a.mark(state.asm, failed)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mark(state.asm, restore)
  if not linux then
    for j = 0 to 9
      state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm" + (j + 6), "rsp", 176 + j * 16)
    end for
  end if
  state.asm = a.add_rsp_imm32(state.asm, frame)
  for j = 7 to 0
    state.asm = a.pop_reg(state.asm, saved[j])
  end for
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, after)
  return state
end function

/// Emit a Windows window-procedure bridge for a managed callback.
/// @param state Code-generation state for the bridge.
/// @param fn_qn Qualified name of the managed callback.
function _emit_native_callback_wndproc(state, fn_qn)
  fn = _user_function_get(state, fn_qn)
  if typeof(fn) != "struct" then
    state.diagnostics = state.diagnostics + ["nativeCallback: unknown function '" + fn_qn + "'"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  ar = 0
  if typeof(fn.params) == "array" then ar = len(fn.params) end if
  if ar != 4 then
    state.diagnostics = state.diagnostics + ["nativeCallback: wndproc callback '" + fn_qn + "' must accept exactly 4 parameters"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  lid = _next_lid(state)
  cb_lbl = "native_cb_wndproc_" + lid
  after_lbl = "native_cb_after_" + lid
  ret_zero_lbl = "native_cb_ret_" + lid
  ret_done_lbl = "native_cb_ret_done_" + lid

  state.asm = a.lea_rax_rip(state.asm, cb_lbl)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jmp(state.asm, after_lbl)

  state.asm = a.mark(state.asm, cb_lbl)
  state.asm = a.push_reg(state.asm, "rbx")
  state.asm = a.push_reg(state.asm, "rbp")
  state.asm = a.push_reg(state.asm, "rsi")
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.push_reg(state.asm, "r12")
  state.asm = a.push_reg(state.asm, "r13")
  state.asm = a.push_reg(state.asm, "r14")
  state.asm = a.push_reg(state.asm, "r15")
  host_callback = th.uses_win_host_tls(state)
  if state.library_mode or host_callback then
    state.asm = a.sub_rsp_imm32(state.asm, 296)
    callback_args = ["rcx", "rdx", "r8", "r9"]
    for callback_i = 0 to 3
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32 + callback_i * 8, callback_args[callback_i])
    end for
    for callback_xmm = 6 to 15
      state.asm = a.movdqu_membase_disp_xmm(state.asm, "rsp", 128 + (callback_xmm - 6) * 16, "xmm" + callback_xmm)
    end for
    if state.library_mode then
      state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 64)
      state.asm = a.call(state.asm, "ml_library_enter")
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "ne", cb_lbl + "_enter_failed")
    else
      state = th.emit_win_host_callback_enter(state, 64, cb_lbl + "_enter_failed", cb_lbl + "_running")
    end if
    for callback_i = 0 to 3
      state.asm = a.mov_r64_membase_disp(state.asm, callback_args[callback_i], "rsp", 32 + callback_i * 8)
    end for
  else
    state.asm = a.sub_rsp_imm8(state.asm, 40)
  end if

  // Convert WNDPROC(HWND, UINT, WPARAM, LPARAM) to MiniLang int values.
  state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.or_r64_imm8(state.asm, "rcx", c.TAG_INT)
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.or_r64_imm8(state.asm, "rdx", c.TAG_INT)
  state.asm = a.shl_r64_imm8(state.asm, "r8", 3)
  state.asm = a.or_r64_imm8(state.asm, "r8", c.TAG_INT)
  state.asm = a.shl_r64_imm8(state.asm, "r9", 3)
  state.asm = a.or_r64_imm8(state.asm, "r9", c.TAG_INT)
  state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
  state.asm = a.call(state.asm, "fn_user_" + fn_qn)

  state = _emit_native_callback_ret_lresult(state, ret_zero_lbl, ret_done_lbl)

  state.asm = a.mark(state.asm, ret_done_lbl)
  if state.library_mode or host_callback then
    if state.library_mode then
      state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 64)
      state.asm = a.call(state.asm, "ml_library_leave")
    else
      state = th.emit_win_host_callback_leave(state, 64, cb_lbl + "_resume")
    end if
    state.asm = a.jmp(state.asm, cb_lbl + "_restore")
    state.asm = a.mark(state.asm, cb_lbl + "_enter_failed")
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mark(state.asm, cb_lbl + "_restore")
    for callback_xmm = 6 to 15
      state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm" + callback_xmm, "rsp", 128 + (callback_xmm - 6) * 16)
    end for
    state.asm = a.add_rsp_imm32(state.asm, 296)
  else
    state.asm = a.add_rsp_imm8(state.asm, 40)
  end if
  state.asm = a.pop_reg(state.asm, "r15")
  state.asm = a.pop_reg(state.asm, "r14")
  state.asm = a.pop_reg(state.asm, "r13")
  state.asm = a.pop_reg(state.asm, "r12")
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.pop_reg(state.asm, "rsi")
  state.asm = a.pop_reg(state.asm, "rbp")
  state.asm = a.pop_reg(state.asm, "rbx")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, after_lbl)
  return state
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _alias_lookup(alias_map, key)
  if typeof(alias_map) == "struct" then
    v0 = t.fastmap_get(alias_map, key, "")
    if typeof(v0) == "string" then return v0 end if
    return ""
  end if
  if typeof(alias_map) != "array" or len(alias_map) <= 0 then return "" end if
  for i = 0 to len(alias_map) - 1
    p = alias_map[i]
    if typeof(p) == "struct" and p.key == key then
      if typeof(p.value) == "string" then return p.value end if
    end if
  end for
  return ""
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _alias_lookup_array_exact(alias_map, key)
  if typeof(alias_map) != "array" or len(alias_map) <= 0 then return "" end if
  for i = 0 to len(alias_map) - 1
    p = alias_map[i]
    if typeof(p) == "struct" and p.key == key then
      if typeof(p.value) == "string" then return p.value end if
    end if
  end for
  return ""
end function

/// Lower apply import alias expression behavior to native x64.
/// @internal
function _apply_import_alias(state, qname)
  if typeof(qname) != "string" then return "" end if
  qn_len = len(qname)
  if qn_len <= 0 then return qname end if
  dot = -1
  for i = 0 to qn_len - 1
    if qname[i] == "." then
      dot = i
      break
    end if
  end for
  if dot < 0 then return qname end if
  alias = s.substr(qname, 0, dot)
  target = core._alias_scope_lookup(state, alias)
  if target == "" then
    if typeof(state.import_aliases) == "array" then
      target = _alias_lookup_array_exact(state.import_aliases, alias)
    else
      if typeof(state.import_alias_index) == "struct" then
        t0 = t.fastmap_get(state.import_alias_index, alias, "")
        if typeof(t0) == "string" then target = t0 end if
      end if
      if target == "" then
        target = _alias_lookup(state.import_aliases, alias)
      end if
    end if
  end if
  if target == "" then return qname end if
  if dot + 1 >= qn_len then return target end if
  tail = s.substr(qname, dot + 1, qn_len - dot - 1)
  if tail == "" then return target end if
  return target + "." + tail
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _arr_has_str(arr, value)
  if typeof(arr) != "array" or len(arr) <= 0 then return false end if
  for i = 0 to len(arr) - 1
    if arr[i] == value then return true end if
  end for
  return false
end function

/// Reports whether is current localish name.
/// @internal
function _is_current_localish_name(state, name)
  if typeof(name) != "string" or name == "" then return false end if

  params = try(state.current_fn_param_names)
  if _arr_has_str(params, name) then return true end if

  return false
end function

/// Lower alias target for base expression behavior to native x64.
/// @internal
function _alias_target_for_base(state, base)
  if typeof(base) != "string" or base == "" then return "" end if
  scoped = core._alias_scope_lookup(state, base)
  if scoped != "" then return scoped end if
  if typeof(state.import_aliases) == "array" then
    return _alias_lookup_array_exact(state.import_aliases, base)
  end if
  target = ""
  if typeof(state.import_alias_index) == "struct" then
    t0 = t.fastmap_get(state.import_alias_index, base, "")
    if typeof(t0) == "string" then target = t0 end if
  end if
  if target == "" then target = _alias_lookup(state.import_aliases, base) end if
  return target
end function

/// Keep member reads dynamic when a local or parameter shadows a declaration.
/// @internal
function _member_base_shadowed(state, expr)
  cur = expr
  while t.ast_kind(cur) == "Member"
    nxt = try(cur.target)
    obj = try(cur.obj)
    if typeof(nxt) != "struct" and typeof(obj) == "struct" then nxt = obj end if
    cur = nxt
  end while
  if t.ast_kind(cur) != "Var" then return false end if
  base = _coerce_name(t.ast_name(cur))
  if base == "" then return false end if
  b = scope.cg_resolve_binding(state, base)
  if typeof(b) == "struct" then
    k = _coerce_name(try(b.kind))
    if k != "" and k != "global" then return true end if
  end if

  return _is_current_localish_name(state, base)
end function

/// Lower pool has key expression behavior to native x64.
/// @internal
function _pool_has_key(pool, key)
  if typeof(pool) != "array" or len(pool) <= 0 then return false end if
  for i = 0 to len(pool) - 1
    it = pool[i]
    if typeof(it) == "array" and len(it) >= 1 then
      if _coerce_name(it[0]) == key then return true end if
    end if
  end for
  return false
end function

/// Append unique qualified names whose package prefix and final component match.
/// @param pool Static symbol pool containing `[qualifiedName, value]` entries.
/// @param prefix Required package prefix.
/// @param suffix Required dotted final component.
/// @param matches Matches already collected from preceding pools.
/// @internal
function _pool_collect_suffix(pool, prefix, suffix, matches)
  vals_out_b = t.arr_chunk_new(32)
  if typeof(matches) == "array" and len(matches) > 0 then
    vals_out_b = t.arr_chunk_push_all(vals_out_b, matches)
  end if
  vals_out = t.arr_chunk_finish(vals_out_b)
  if typeof(pool) != "array" or len(pool) <= 0 then return vals_out end if
  for i = 0 to len(pool) - 1
    it = pool[i]
    key = ""
    if typeof(it) == "array" and len(it) >= 1 then
      key = _coerce_name(it[0])
    end if
    if key == "" then continue end if
    if s.startsWith(key, prefix) and s.endsWith(key, suffix) then
      if _arr_has_str(vals_out, key) == false then
        vals_out_b = t.arr_chunk_push(vals_out_b, key)
        vals_out = t.arr_chunk_finish(vals_out_b)
      end if
    end if
  end for
  return vals_out
end function

/// Resolve a source identifier against lexical bindings, aliases and static symbol pools.
/// @param state Current code-generation state and qualification caches.
/// @param name Source identifier to qualify.
/// @internal
function _qualify_identifier(state, name)
  if typeof(name) != "string" then return "" end if
  if name == "" then return "" end if

  qpref0 = ""
  if typeof(state.current_qname_prefix) == "string" then qpref0 = state.current_qname_prefix end if
  if s.startsWith(qpref0, "__ml_ctor$") then qpref0 = s.substr(qpref0, 10, len(qpref0) - 10) end if
  fpref0 = ""
  if typeof(state.current_file_prefix) == "string" then fpref0 = state.current_file_prefix end if
  bid0 = 0
  if typeof(state.binding_id) == "int" then bid0 = state.binding_id end if
  qkey = bid0 + "|" + qpref0 + "|" + fpref0 + "|" + name
  if typeof(state.qualify_cache) == "struct" then
    hitq = t.fastmap_get(state.qualify_cache, qkey, 0)
    if typeof(hitq) == "string" then
      // A previous unresolved lookup may have fallen back to the raw name.
      // Function analysis installs explicit global bindings incrementally, so
      // only reuse cache entries that still resolve to a binding or symbol.
      hitb = scope.cg_resolve_binding(state, hitq)
      if typeof(hitb) == "struct" or _compile_symbol_has(state, hitq) then return hitq end if
    end if
  else
    state.qualify_cache = t.fastmap_new(1024)
  end if

  n1 = _apply_import_alias(state, name)

  // A source-local binding keeps its lexical meaning. Unrelated root globals
  // and declarations must not hide a declaration in the defining namespace.
  bare_name = s.contains(n1, ".") == false
  if bare_name then
    local_binding = scope.cg_resolve_binding(state, n1)
    if typeof(local_binding) == "struct" and local_binding.kind != "global" then
      state.qualify_cache = t.fastmap_set(state.qualify_cache, qkey, n1)
      return n1
    end if
  end if

  fn_pref = qpref0
  pkg_pref = ""
  if typeof(state.current_file_prefix) == "string" then pkg_pref = state.current_file_prefix end if

  cands_b = t.arr_chunk_new(8)
  // Already-qualified names keep their explicit target. Bare names search
  // the function namespace, then the source package, then the root scope.
  if bare_name == false then cands_b = t.arr_chunk_push(cands_b, n1) end if
  method_candidate = ""
  if fn_pref != "" then
    if fn_pref[len(fn_pref) - 1] != "." then fn_pref = fn_pref + "." end if
    c1 = fn_pref + n1
    // A method's owner is not a namespace for ordinary bare names. Preserve
    // builtin/package lookups such as len(text) even when the owner has len().
    if bare_name then
      owner = s.substr(fn_pref, 0, len(fn_pref) - 1)
      if s.endsWith(owner, ".__static__") then owner = s.substr(owner, 0, len(owner) - 11) end if
      if typeof(_state_struct_fields_get(state, owner)) == "array" then
        method_candidate = c1
        owner_dot = s.lastIndexOf(owner, ".")
        owner_candidate = n1
        if owner_dot >= 0 then owner_candidate = s.substr(owner, 0, owner_dot + 1) + n1 end if
        owner_cands = t.arr_chunk_finish(cands_b)
        if _arr_has_str(owner_cands, owner_candidate) == false then cands_b = t.arr_chunk_push(cands_b, owner_candidate) end if
      end if
    end if
    if method_candidate == "" then
      cands = t.arr_chunk_finish(cands_b)
      if _arr_has_str(cands, c1) == false then cands_b = t.arr_chunk_push(cands_b, c1) end if
    end if
  end if
  if pkg_pref != "" then
    if pkg_pref[len(pkg_pref) - 1] != "." then pkg_pref = pkg_pref + "." end if
    c2 = pkg_pref + n1
    cands2 = t.arr_chunk_finish(cands_b)
    if _arr_has_str(cands2, c2) == false then cands_b = t.arr_chunk_push(cands_b, c2) end if
  end if
  if bare_name then
    root_cands = t.arr_chunk_finish(cands_b)
    if _arr_has_str(root_cands, n1) == false then cands_b = t.arr_chunk_push(cands_b, n1) end if
  end if
  if method_candidate != "" then
    method_cands = t.arr_chunk_finish(cands_b)
    if _arr_has_str(method_cands, method_candidate) == false then cands_b = t.arr_chunk_push(cands_b, method_candidate) end if
  end if
  cands = t.arr_chunk_finish(cands_b)

  if len(cands) > 0 then
    for i = 0 to len(cands) - 1
      cand = cands[i]
      b = scope.cg_resolve_binding(state, cand)
      if typeof(b) == "struct" or _compile_symbol_has(state, cand) then
        state.qualify_cache = t.fastmap_set(state.qualify_cache, qkey, cand)
        return cand
      end if
    end for
  end if

  pools = [state.user_functions, state.extern_sigs, state.struct_fields, state.enum_ids]
  // A namespace-only file uses the function prefix for the suffix search
  // after root and sibling resolution, so a method cannot jump ahead of root.
  if pkg_pref == "" then pkg_pref = fn_pref end if
  if pkg_pref != "" then
    suffix = "." + n1
    // The ordinary qualification key contains binding_id because lexical
    // resolution changes while declarations are installed. Suffix discovery
    // depends only on the four static symbol pools, so cache it separately by
    // their sizes. Without this stable cache, every new binding invalidated the
    // outer key and repeatedly rescanned hundreds of symbols.
    suffix_cache_key = "@suffix|" + len(pools[0]) + "|" + len(pools[1]) + "|" + len(pools[2]) + "|" + len(pools[3]) + "|" + pkg_pref + "|" + suffix
    suffix_cached = t.fastmap_get(state.qualify_cache, suffix_cache_key, void)
    if typeof(suffix_cached) == "string" then
      state.qualify_cache = t.fastmap_set(state.qualify_cache, qkey, suffix_cached)
      return suffix_cached
    end if
    if typeof(suffix_cached) != "bool" then
      hits = []
      for pi2 = 0 to len(pools) - 1
        hits = _pool_collect_suffix(pools[pi2], pkg_pref, suffix, hits)
      end for
      if typeof(hits) == "array" and len(hits) == 1 then
        out1 = hits[0]
        state.qualify_cache = t.fastmap_set(state.qualify_cache, suffix_cache_key, out1)
        state.qualify_cache = t.fastmap_set(state.qualify_cache, qkey, out1)
        return out1
      end if
      // Boolean false distinguishes a cached ambiguous/empty result from the
      // void cache-miss sentinel. A changed pool size naturally uses a new key.
      state.qualify_cache = t.fastmap_set(state.qualify_cache, suffix_cache_key, false)
    end if
  end if

  // Do not cache an unresolved raw fallback: a later `global` declaration in
  // the same analysis scope can make the package-qualified candidate valid.
  return n1
end function

/// Lower expr to qualname expression behavior to native x64.
/// @internal
function _expr_to_qualname(state, expr)
  if t.ast_is_node(expr) == false then return "" end if
  qn0 = _qname_of(state, expr)
  if typeof(qn0) == "string" and qn0 != "" then return qn0 end if
  k0 = _coerce_name(t.ast_kind(expr))
  if k0 == "Var" and typeof(t.ast_name(expr)) == "string" then
    nm = t.ast_name(expr)
    if s.contains(nm, ".") then return _qualify_identifier(state, _apply_import_alias(state, nm)) end if
    b = scope.cg_resolve_binding(state, nm)
    if typeof(b) == "struct" then return nm end if
    if _has_any_global_prefix(state, nm) then return nm end if
    return _qualify_identifier(state, nm)
  end if
  if k0 == "Member" then
    mt = try(expr.target)
    if t.ast_is_node(mt) == false then mt = try(expr.obj) end if
    b = _expr_to_qualname(state, mt)
    if b == "" then return "" end if
    mn0 = _coerce_name(try(expr.name))
    if mn0 == "" then mn0 = _coerce_name(try(expr.field)) end if
    if mn0 == "" then return "" end if
    return _qualify_identifier(state, _apply_import_alias(state, b + "." + mn0))
  end if
  return ""
end function

/// Lower extern sig get expression behavior to native x64.
/// @internal
function _extern_sig_get(state, qname)
  if typeof(qname) != "string" or qname == "" then return 0 end if
  if typeof(state.extern_sig_index) == "struct" then
    hit = t.fastmap_get(state.extern_sig_index, qname, 0)
    if typeof(hit) == "struct" then return hit end if
  end if
  xs = state.extern_sigs
  if typeof(xs) != "array" or len(xs) <= 0 then return 0 end if
  for i = 0 to len(xs) - 1
    it = xs[i]
    if typeof(it) != "struct" then continue end if
    qn = _coerce_name(it.qname)
    if qn == "" then qn = _coerce_name(it.name) end if
    if qn == qname then return it end if
  end for
  return 0
end function

/// Lower emit struct field index dispatch expression behavior to native x64.
/// @internal
function _emit_struct_field_index_dispatch(state, field, struct_id_reg, out_reg, ok_label, fail_label, tag)
  pairs_b = t.arr_chunk_new(64)
  arr = state.struct_fields
  if typeof(arr) == "array" and len(arr) > 0 then
    for i = 0 to len(arr) - 1
      it = arr[i]
      sname = ""
      flds = 0
      if typeof(it) == "struct" then
        sname = _coerce_name(it.key)
        flds = it.values
      else
        if typeof(it) == "array" and len(it) >= 2 then
          sname = _coerce_name(it[0])
          flds = it[1]
        end if
      end if
      if sname == "" then continue end if
      if typeof(flds) != "array" or len(flds) <= 0 then continue end if

      fidx = -1
      for fi = 0 to len(flds) - 1
        if _coerce_name(flds[fi]) == field then
          fidx = fi
          break
        end if
      end for
      if fidx < 0 then continue end if

      sid = _state_struct_id_get(state, sname, 0)
      if sid != 0 then
        pairs_b = t.arr_chunk_push(pairs_b, [sid, fidx])
      end if
    end for
  end if
  pairs = t.arr_chunk_finish(pairs_b)

  if typeof(pairs) != "array" or len(pairs) <= 0 then
    state.asm = a.jmp(state.asm, fail_label)
    return state
  end if

  if typeof(tag) != "string" or tag == "" then tag = "sfid" end if
  lid = _next_lid(state)
  hits_b = t.arr_chunk_new(64)

  for j = 0 to len(pairs) - 1
    sid2 = pairs[j][0]
    fidx2 = pairs[j][1]
    l_hit = tag + "_hit_" + lid + "_" + j
    hits_b = t.arr_chunk_push(hits_b, [l_hit, fidx2])
    state = native_semantics.type_cmp(state, struct_id_reg, "struct", sid2)
    state.asm = a.jcc(state.asm, "e", l_hit)
  end for

  hits = t.arr_chunk_finish(hits_b)
  state.asm = a.jmp(state.asm, fail_label)

  for h = 0 to len(hits) - 1
    l_hit2 = hits[h][0]
    fidx3 = hits[h][1]
    state.asm = a.mark(state.asm, l_hit2)
    state.asm = a.mov_r32_imm32(state.asm, out_reg, fidx3)
    state.asm = a.jmp(state.asm, ok_label)
  end for
  return state
end function

/// Lower resolve const value expression behavior to native x64.
/// @internal
function _resolve_const_value(state, name)
  b = scope.cg_resolve_binding(state, name)
  if typeof(b) != "struct" then
    return ConstEvalResult(false, 0)
  end if
  if b.is_const == false then
    return ConstEvalResult(false, 0)
  end if
  if b.const_initialized == false then
    return ConstEvalResult(false, 0)
  end if
  return ConstEvalResult(true, b.const_value_py)
end function

/// Lower try const bin expression behavior to native x64.
/// @internal
function _try_const_bin(op, lv, rv)
  if op == "and" then return ConstEvalResult(true, _opt_truthy(lv) and _opt_truthy(rv)) end if
  if op == "or" then return ConstEvalResult(true, _opt_truthy(lv) or _opt_truthy(rv)) end if
  if op == "==" then return ConstEvalResult(true, lv == rv) end if
  if op == "!=" then return ConstEvalResult(true, lv != rv) end if

  if op == "<" or op == ">" or op == "<=" or op == ">=" then
    if _is_number_no_bool(lv) == false or _is_number_no_bool(rv) == false then
      return ConstEvalResult(false, 0)
    end if
    if op == "<" then return ConstEvalResult(true, lv < rv) end if
    if op == ">" then return ConstEvalResult(true, lv > rv) end if
    if op == "<=" then return ConstEvalResult(true, lv <= rv) end if
    return ConstEvalResult(true, lv >= rv)
  end if

  if op == "+" then
    if _is_number_no_bool(lv) and _is_number_no_bool(rv) then
      return ConstEvalResult(true, lv + rv)
    end if
    if typeof(lv) == "string" and typeof(rv) == "string" then
      return ConstEvalResult(true, lv + rv)
    end if
    return ConstEvalResult(false, 0)
  end if

  if op == "-" then
    if _is_number_no_bool(lv) and _is_number_no_bool(rv) then
      return ConstEvalResult(true, lv - rv)
    end if
    return ConstEvalResult(false, 0)
  end if

  if op == "*" then
    if _is_number_no_bool(lv) and _is_number_no_bool(rv) then
      return ConstEvalResult(true, lv * rv)
    end if
    return ConstEvalResult(false, 0)
  end if

  if op == "/" then
    if _is_number_no_bool(lv) and _is_number_no_bool(rv) then
      // Zero and unordered divisors keep the runtime void-producing path.
      if rv == 0 or rv != rv then return ConstEvalResult(false, 0) end if
      return ConstEvalResult(true, lv / rv)
    end if
    return ConstEvalResult(false, 0)
  end if

  if op == "div" then
    if _is_int_no_bool(lv) and _is_int_no_bool(rv) then
      if rv == 0 then return ConstEvalResult(false, 0) end if
      return ConstEvalResult(true, (lv - (lv % rv)) / rv)
    end if
    return ConstEvalResult(false, 0)
  end if

  if op == "%" then
    if _is_int_no_bool(lv) and _is_int_no_bool(rv) then
      if rv == 0 then return ConstEvalResult(false, 0) end if
      return ConstEvalResult(true, lv % rv)
    end if
    return ConstEvalResult(false, 0)
  end if

  if op == "&" or op == "|" or op == "^" then
    if _is_int_no_bool(lv) == false or _is_int_no_bool(rv) == false then
      return ConstEvalResult(false, 0)
    end if
    if op == "&" then return ConstEvalResult(true, lv & rv) end if
    if op == "|" then return ConstEvalResult(true, lv | rv) end if
    return ConstEvalResult(true, lv ^ rv)
  end if

  if op == "<<" or op == ">>" then
    if _is_int_no_bool(lv) == false or _is_int_no_bool(rv) == false then
      return ConstEvalResult(false, 0)
    end if
    if rv < 0 then return ConstEvalResult(false, 0) end if
    if op == "<<" then return ConstEvalResult(true, lv << rv) end if
    return ConstEvalResult(true, lv >> rv)
  end if

  return ConstEvalResult(false, 0)
end function

/// Lower cg expr try const value expression behavior to native x64.
/// @internal
function _cg_expr_try_const_value(state, expr, preserve_unary_float)
  if t.ast_is_node(expr) == false then return ConstEvalResult(false, 0) end if

  k = _coerce_name(t.ast_kind(expr))

  if k == "Num" or k == "Str" or k == "Bool" then
    return ConstEvalResult(true, t.ast_value(expr))
  end if

  if k == "Var" then
    raw_nm = _coerce_name(t.ast_name(expr))
    if raw_nm == "" then return ConstEvalResult(false, 0) end if
    nm = _qualify_identifier(state, raw_nm)
    v = _resolve_const_value(state, nm)
    if v.ok then return v end if
    if nm != raw_nm then
      return _resolve_const_value(state, raw_nm)
    end if
    return ConstEvalResult(false, 0)
  end if

  if k == "Member" then
    qn = _expr_to_qualname(state, expr)
    if qn == "" then return ConstEvalResult(false, 0) end if
    return _resolve_const_value(state, qn)
  end if

  if k == "Unary" then
    rv = _cg_expr_try_const_value(state, t.ast_right(expr), preserve_unary_float)
    if rv.ok == false then return ConstEvalResult(false, 0) end if
    opu = _coerce_name(t.ast_op(expr))
    if opu == "not" then return ConstEvalResult(true, not _opt_truthy(rv.value)) end if
    if opu == "-" then
      if _is_number_no_bool(rv.value) == false then return ConstEvalResult(false, 0) end if
      if preserve_unary_float and typeof(rv.value) == "float" then
        // MiniLang arithmetic normalizes exact integral float results to int.
        // Const evaluation must preserve Python's unary-minus float type so
        // both compilers encode values such as `-16.0` identically.
        encf = t.try_enc_float_immediate(rv.value)
        if typeof(encf) == "int" then
          return ConstEvalResult(true, nativeValueFromRaw(encf ^ (1 << 34)))
        end if
        return ConstEvalResult(true, toFloat(0 - rv.value))
      end if
      return ConstEvalResult(true, 0 - rv.value)
    end if
    if opu == "~" then
      if _is_int_no_bool(rv.value) == false then return ConstEvalResult(false, 0) end if
      return ConstEvalResult(true, ~rv.value)
    end if
    return ConstEvalResult(false, 0)
  end if

  if k == "Bin" then
    lv = _cg_expr_try_const_value(state, t.ast_left(expr), preserve_unary_float)
    if lv.ok == false then return ConstEvalResult(false, 0) end if

    opb = _coerce_name(t.ast_op(expr))
    if opb == "and" and _opt_truthy(lv.value) == false then
      return ConstEvalResult(true, false)
    end if
    if opb == "or" and _opt_truthy(lv.value) then
      return ConstEvalResult(true, true)
    end if

    rv = _cg_expr_try_const_value(state, t.ast_right(expr), preserve_unary_float)
    if rv.ok == false then return ConstEvalResult(false, 0) end if
    return _try_const_bin(opb, lv.value, rv.value)
  end if

  return ConstEvalResult(false, 0)
end function

/// Lower opt try const immediate encoded expression behavior to native x64.
/// @internal
function _opt_try_const_immediate_encoded(state, expr)
  cv = cg_expr_try_const_value(state, expr)
  if cv.ok == false then return 0 end if
  if typeof(cv.value) == "bool" then return t.enc_bool(cv.value) end if
  if typeof(cv.value) == "int" then
    if cv.value < -144115188075855872 or cv.value > 144115188075855871 then return 0 end if
    return t.enc_int(cv.value)
  end if
  if typeof(cv.value) == "float" then
    enc = t.try_enc_float_immediate(cv.value)
    if typeof(enc) == "int" then return enc end if
  end if
  return 0
end function

/// Lower opt try pure const array len expression behavior to native x64.
/// @internal
function _opt_try_pure_const_array_len(state, expr)
  if typeof(expr) != "struct" then return -1 end if
  if _coerce_name(try(expr.node_kind)) != "ArrayLit" then return -1 end if
  items = try(expr.items)
  if typeof(items) != "array" then return 0 end if
  for i = 0 to len(items) - 1
    if cg_expr_try_const_value(state, items[i]).ok == false then
      return -1
    end if
  end for
  return len(items)
end function

/// Lower opt try known type label expression behavior to native x64.
/// @internal
function _opt_try_known_type_label(state, expr, detailed)
  cv = cg_expr_try_const_value(state, expr)
  if cv.ok then
    if typeof(cv.value) == "bool" then return "obj_type_bool" end if
    if typeof(cv.value) == "int" then return "obj_type_int" end if
    if typeof(cv.value) == "float" then return "obj_type_float" end if
    if typeof(cv.value) == "string" then return "obj_type_string" end if
  end if

  if _opt_try_pure_const_array_len(state, expr) >= 0 then
    return "obj_type_array"
  end if

  if t.ast_kind(expr) == "VoidLit" then
    return "obj_type_void"
  end if
  fact = _opt_expr_known_type(state, expr)
  base = _opt_type_base(fact)
  if base == "int" then return "obj_type_int" end if
  if base == "float" then return "obj_type_float" end if
  if base == "bool" then return "obj_type_bool" end if
  if base == "string" then return "obj_type_string" end if
  if base == "array" then return "obj_type_array" end if
  if base == "bytes" then return "obj_type_bytes" end if
  if base == "struct" then
    if detailed then
      colon = -1
      for i = 0 to len(fact) - 1 if fact[i] == ":" then colon = i; break end if end for
      if colon >= 0 then
        qname = s.substr(fact, colon + 1, len(fact) - colon - 1)
        label = _strpair_get(state.typename_struct_by_qname, qname)
        if label != "" then return label end if
      end if
    end if
    return "obj_type_struct"
  end if
  return ""
end function

/// Lower qname parts any expression behavior to native x64.
/// @internal
function _qname_parts_any(expr)
  if t.ast_is_node(expr) == false then return 0 end if
  k = _coerce_name(t.ast_kind(expr))
  if k == "Var" then
    nm = _coerce_name(t.ast_name(expr))
    if nm == "" then return 0 end if
    return s.split(nm, ".")
  end if
  if k == "Member" then
    // The self-hosted parser's Member AST has `target`/`name`. `obj` belongs
    // to SetMember and cannot be probed safely on a Member struct at runtime.
    tgt2 = try(expr.target)
    base2 = _qname_parts_any(tgt2)
    if typeof(base2) != "array" or len(base2) <= 0 then return 0 end if
    nm2 = _coerce_name(try(expr.name))
    if nm2 == "" then nm2 = _coerce_name(try(expr.field)) end if
    if nm2 == "" then return 0 end if
    return base2 +[nm2]
  end if
  return 0
end function

/// Lower emit std math roundlike intrinsic expression behavior to native x64.
/// @internal
function _emit_std_math_roundlike_intrinsic(state, callee_name, arg)
  if callee_name != "std.math.floor" and callee_name != "std.math.ceil" and callee_name != "std.math.trunc" and callee_name != "std.math.round" then
    return [state, false]
  end if

  lid = _next_lid(state)
  l_float = "math_float_" + lid
  l_fail = "math_fail_" + lid
  l_done = "math_done_" + lid

  state = cg_emit_expr(state, arg)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_done)
  state = core.emit_to_double_xmm(state, 0, l_fail)
  state.asm = a.jmp(state.asm, l_float)

  state.asm = a.mark(state.asm, l_float)
  if callee_name == "std.math.floor" then
    l_exact_floor = "math_floor_exact_" + lid
    state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm1", "xmm0", 1)
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state.asm = a.jcc(state.asm, "e", l_exact_floor)
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_exact_floor)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jmp(state.asm, l_done)
  end if

  if callee_name == "std.math.ceil" then
    l_exact_ceil = "math_ceil_exact_" + lid
    state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm1", "xmm0", 2)
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state.asm = a.jcc(state.asm, "e", l_exact_ceil)
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_exact_ceil)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jmp(state.asm, l_done)
  end if

  if callee_name == "std.math.trunc" then
    state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm0", "xmm0", 3)
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
  end if

  if callee_name == "std.math.round" then
    l_nonneg = "math_round_nonneg_" + lid
    state.asm = a.xorpd_xmm_xmm(state.asm, "xmm2", "xmm2")
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm2")
    // The +0.5 bit pattern exceeds MiniLang's tagged-int range. Emit its two
    // 32-bit halves directly so self-hosting preserves every immediate bit.
    state.asm = a.mov_rax_u64_hi_lo_exact(state.asm, 0x3FE00000, 0)
    state.asm = a.movq_xmm_r64(state.asm, "xmm1", "rax")
    state.asm = a.jcc(state.asm, "ae", l_nonneg)
    state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm0", "xmm0", 2)
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_nonneg)
    state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm0", "xmm0", 1)
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
  end if

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  return [state, true]
end function

/// Lower cg expr try const value expression behavior to native x64.
/// @param state Value supplied for `state`.
/// @param expr Value supplied for `expr`.
function cg_expr_try_const_value(state, expr)
  // Optimizer folding follows runtime arithmetic normalization.
  return _cg_expr_try_const_value(state, expr, false)
end function

/// Lower cg expr try const decl value expression behavior to native x64.
/// @param state Value supplied for `state`.
/// @param expr Value supplied for `expr`.
function cg_expr_try_const_decl_value(state, expr)
  // Declaration constexpr evaluation matches Python's source-value typing.
  return _cg_expr_try_const_value(state, expr, true)
end function

/// Lower extern struct get expression behavior to native x64.
/// @internal
function _extern_struct_get(state, qname)
  xs = state.extern_abi_structs
  if typeof(xs) != "array" or len(xs) <= 0 then return 0 end if
  for esi = 0 to len(xs) - 1
    it = xs[esi]
    if typeof(it) == "struct" and _coerce_name(try(it.qname)) == qname then return it end if
  end for
  return 0
end function

/// Look up a binary field's storage type and object-relative byte offset.
///
/// Returns [type, offset], including the eight-byte object header, or zero when absent.
/// @param state Backend state containing the registered binary layouts.
/// @param qname Qualified name of the binary struct or class.
/// @param field Field name to find in that layout.
function binary_field_layout(state, qname, field)
  layout = _extern_struct_get(state, qname)
  if typeof(layout) != "struct" or try(layout.is_binary) != true then return 0 end if
  for i = 0 to len(layout.fields) - 1
    if layout.fields[i] == field then return [s.toLowerAscii(layout.types[i]), 8 + layout.offsets[i]] end if
  end for
  return 0
end function

/// Map fixed-width integer storage names to their bit width, defaulting to 64.
/// @internal
function _binary_field_bits(typ)
  if typ == "i8" or typ == "u8" then return 8 end if
  if typ == "i16" or typ == "u16" then return 16 end if
  if typ == "i32" or typ == "u32" then return 32 end if
  return 64
end function

/// Emit eight-byte zero stores into a binary object's payload after its header.
/// @param state Backend state receiving the initialization instructions.
/// @param base Register containing the binary object's header address.
/// @param size Payload byte count to initialize in eight-byte chunks.
function emit_binary_zero_payload(state, base, size)
  offset = 0
  while offset < size
    state.asm = a.mov_membase_disp_imm32(state.asm, base, 8 + offset, 0, true)
    offset = offset + 8
  end while
  return state
end function

/// Emit a binary field load and convert its storage representation to a MiniLang value.
/// @param state Backend state receiving the load and value-conversion instructions.
/// @param typ Lowercase field storage type, including managed reference types.
/// @param base Register containing the field's base address.
/// @param disp Byte displacement from the base register to the field.
function emit_binary_field_load(state, typ, base, disp)
  if typ == "bytes" or typ == "string" or typ == "array" or s.startsWith(typ, "array<") then
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", base, disp)
    return state
  end if
  if typ == "f32" then
    state.asm = a.movss_xmm_membase_disp(state.asm, "xmm0", base, disp)
    state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm0", "xmm0")
    return core.emit_force_xmm0_to_float_value(state)
  end if
  if typ == "f64" then
    state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", base, disp)
    return core.emit_force_xmm0_to_float_value(state)
  end if
  bits = _binary_field_bits(typ)
  if bits == 8 then
    state.asm = a.mov_r8_membase_disp(state.asm, "al", base, disp)
    state.asm = a.movzx_eax_al(state.asm)
  else if bits == 16 then
    state.asm = a.mov_r16_membase_disp(state.asm, "eax", base, disp)
    state.asm = a.and_r64_imm(state.asm, "rax", 65535)
  else if bits == 32 then
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", base, disp)
  else
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", base, disp)
  end if
  if s.startsWith(typ, "i") and bits < 64 then
    state.asm = a.shl_rax_imm8(state.asm, 64 - bits)
    state.asm = a.sar_rax_imm8(state.asm, 64 - bits)
  end if
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  return state
end function

/// Emit conversion and storage of the MiniLang value in RAX into a binary field.
/// @param state Backend state receiving conversion checks and store instructions.
/// @param typ Lowercase destination storage type or managed reference contract.
/// @param base Register containing the field's base address.
/// @param disp Byte displacement from the base register to the destination field.
/// @param failure Optional branch label for failed conversion; empty uses the local error path.
function emit_binary_field_store(state, typ, base, disp, failure = "")
  fail = "binary_store_fail_" + _next_lid(state)
  done = "binary_store_done_" + _next_lid(state)
  failure_message = "Value does not fit binary " + typ + " field"
  if typ == "bytes" or typ == "string" or typ == "array" or s.startsWith(typ, "array<") then
    failure_message = "Binary field requires " + typ
    good = "binary_store_ref_good_" + _next_lid(state)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", fail)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rax", 0)
    typed_code = ml.typed_array_code(typ)
    if typed_code == 0 then state.asm = a.and_r64_imm(state.asm, "r10", 255) end if
    if typ == "bytes" then
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_BYTES)
      state.asm = a.jcc(state.asm, "e", good)
    else if typ == "string" then
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_STRING)
      state.asm = a.jcc(state.asm, "e", good)
    else if typed_code != 0 then
      typed_kind = c.OBJ_ARRAY
      if (typed_code & 127) == 1 or (typed_code & 127) == 3 then typed_kind = c.OBJ_ARRAY_IMM end if
      state.asm = a.cmp_r32_imm(state.asm, "r10d", typed_kind + typed_code * 256)
      state.asm = a.jcc(state.asm, "e", good)
    else
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_ARRAY)
      state.asm = a.jcc(state.asm, "e", good)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_ARRAY_IMM)
      state.asm = a.jcc(state.asm, "e", good)
    end if
    state.asm = a.jmp(state.asm, fail)
    state.asm = a.mark(state.asm, good)
    state.asm = a.mov_membase_disp_r64(state.asm, base, disp, "rax")
  else if typ == "f32" or typ == "f64" then
    failure_message = "Binary field requires a number"
    state = core.emit_to_double_xmm(state, 0, fail)
    if typ == "f32" then
      state.asm = a.cvtsd2ss_xmm_xmm(state.asm, "xmm0", "xmm0")
      state.asm = a.movss_membase_disp_xmm(state.asm, base, disp, "xmm0")
    else
      state.asm = a.movsd_membase_disp_xmm(state.asm, base, disp, "xmm0")
    end if
  else
    bits = _binary_field_bits(typ)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", fail)
    state.asm = a.sar_rax_imm8(state.asm, 3)
    if bits < 64 then
      if s.startsWith(typ, "u") then
        state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
        state.asm = a.jcc(state.asm, "l", fail)
        state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
        state.asm = a.shr_r64_imm8(state.asm, "r10", bits)
        state.asm = a.cmp_r64_imm(state.asm, "r10", 0)
        state.asm = a.jcc(state.asm, "ne", fail)
      else
        state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
        state.asm = a.shl_r64_imm8(state.asm, "r10", 64 - bits)
        state.asm = a.sar_r64_imm8(state.asm, "r10", 64 - bits)
        state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
        state.asm = a.jcc(state.asm, "ne", fail)
      end if
    else if s.startsWith(typ, "u") then
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", fail)
    end if
    if bits == 8 then
      state.asm = a.mov_membase_disp_r8(state.asm, base, disp, "al")
    else if bits == 16 then
      state.asm = a.mov_membase_disp_r16(state.asm, base, disp, "eax")
    else if bits == 32 then
      state.asm = a.mov_membase_disp_r32(state.asm, base, disp, "eax")
    else
      state.asm = a.mov_membase_disp_r64(state.asm, base, disp, "rax")
    end if
  end if
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, fail)
  state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, failure_message)
  if failure != "" then
    state.asm = a.jmp(state.asm, failure)
  else
    state = _emit_auto_errprop(state)
  end if
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Reports whether is expr list separator artifact.
/// @internal
function _is_expr_list_separator_artifact(ex)
  if typeof(ex) != "struct" then return false end if
  nk = _coerce_name(try(ex.node_kind))
  kk = _coerce_name(try(ex.kind))
  vv = _coerce_name(try(ex.value))
  if nk == "COMMA" then return true end if
  if kk == "COMMA" and (vv == "" or vv == ",") then return true end if
  return false
end function

/// Lower filter expr list separator artifacts expression behavior to native x64.
/// @internal
function _filter_expr_list_separator_artifacts(items)
  if typeof(items) != "array" then return [] end if
  if len(items) <= 0 then return items end if
  out_b = t.arr_chunk_new(len(items))
  changed = false
  for i = 0 to len(items) - 1
    it = items[i]
    if _is_expr_list_separator_artifact(it) then
      changed = true
      continue
    end if
    out_b = t.arr_chunk_push(out_b, it)
  end for
  if changed == false then return items end if
  return t.arr_chunk_finish(out_b)
end function

/// Lower cg emit expr expression behavior to native x64.
/// @param state Value supplied for `state`.
/// @param expr Value supplied for `expr`.
function cg_emit_expr(state, expr)
  if t.ast_is_node(expr) == false then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  k = _coerce_name(t.ast_kind(expr))
  if k == "" and typeof(expr) == "struct" then k = _coerce_name(try(expr.kind)) end if

  if k == "DeclaredDefault" then return _emit_declared_default(state, expr) end if

  if k == "COMMA" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  // Compiler-internal operand used by the defer epilogue.  The captured
  // MiniLang value lives in the current function's published root range.
  if k == "DeferredCapture" then
    state.asm = a.mov_rax_rsp_disp32(state.asm, try(expr.offset))
    return state
  end if

  if k == "Coalesce" then return _emit_expr_coalesce(state, expr) end if
  if k == "SafeMember" then return _emit_expr_safe_member(state, expr) end if
  if k == "TypeGuard" then return _emit_expr_type_guard(state, expr) end if
  if k == "AsmExpr" then return _emit_expr_inline_asm(state, expr) end if

  // Constant folding must precede the node-kind dispatch. Keeping it after the
  // known expression cases made it unreachable for every foldable AST node
  // (notably unary literals and constant arithmetic), unlike the Python backend.
  cv = cg_expr_try_const_value(state, expr)
  if cv.ok then
    return _opt_emit_const_value(state, cv.value)
  end if

  if k == "Num" then
    return _emit_expr_num(state, expr)
  end if

  if k == "Bool" then
    return _emit_expr_bool(state, expr)
  end if

  if k == "Str" then
    return _emit_expr_str(state, expr)
  end if

  if k == "VoidLit" then
    return _emit_expr_voidlit(state, expr)
  end if

  if k == "IsType" then
    return _emit_expr_is_type(state, expr)
  end if

  if k == "Var" then
    return _emit_expr_var(state, expr)
  end if

  if k == "Member" then
    return _emit_expr_member(state, expr)
  end if

  if k == "Index" then
    return _emit_expr_index(state, expr)
  end if

  if k == "Unary" then
    return _emit_expr_unary(state, expr)
  end if

  if k == "Bin" then
    return _emit_expr_bin(state, expr, true, true)
  end if

  if k == "Call" then
    if t.ast_kind(expr.callee) == "SafeMember" then return _emit_expr_safe_call(state, expr) end if
    return _emit_expr_call(state, expr)
  end if

  if k == "ArrayLit" then
    return _emit_expr_array_lit(state, expr)
  end if

  return _emit_expr_unsupported(state, expr, k)
end function

/// Report an inline-asm contract error without leaving a partial result.
/// @internal
function _ia_error(state, message)
  state.diagnostics = state.diagnostics + [message]
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Classify the machine representation of a typed operand.
/// @internal
function _ia_kind(ty, optional)
  if optional then return "value" end if
  low = s.toLowerAscii(ty)
  if low == "int" or low == "bool" or low == "float" then return low end if
  return "value"
end function

/// Return [index, type, optional, mode] for a symbolic asm operand.
/// @internal
function _ia_sym(expr, name)
  if name == "result" and s.toLowerAscii(expr.result_type) != "void" then
    return [len(expr.names), expr.result_type, expr.result_optional, "out"]
  end if
  if typeof(expr.names) == "array" and len(expr.names) > 0 then
    for i = 0 to len(expr.names) - 1
      if expr.names[i] == name then return [i, expr.types[i], expr.optional[i], expr.modes[i]] end if
    end for
  end if
  return [-1, "", false, ""]
end function

/// Parse an immediate only when the entire operand is an integer literal.
/// @internal
function _ia_imm(text)
  if typeof(text) != "string" or text == "" then return [false, 0] end if
  sign = 1
  raw = text
  if s.startsWith(raw, "-") then sign = -1 raw = s.substr(raw, 1, len(raw) - 1) end if
  if raw == "" or s.contains(raw, ".") then return [false, 0] end if
  value = ml._parse_int_literal(raw)
  if typeof(value) != "int" then return [false, 0] end if
  return [true, sign * value]
end function

/// Decode byte[buffer.data+index] in unsafe assembly.
/// @internal
function _ia_byte_store(text)
  if s.startsWith(text, "byte[") == false or s.endsWith(text, "]") == false then return [] end if
  inner = s.substr(text, 5, len(text) - 6)
  parts = s.split(inner, ".data+")
  if len(parts) != 2 or parts[0] == "" or parts[1] == "" then return [] end if
  return parts
end function

/// Parse a typed inline-assembly dword memory operand.
/// @internal
function _ia_dword_memory(text)
  if s.startsWith(text, "dword[") == false or s.endsWith(text, "]") == false then return [] end if
  inner = s.substr(text, 6, len(text) - 7)
  parts = s.split(inner, ".data+")
  if len(parts) != 2 or parts[0] == "" or parts[1] == "" then return [] end if
  return parts
end function

/// Find the register pinned to an inline-assembly operand.
/// @internal
function _ia_pinned_reg(pinned, name)
  for each item in pinned
    if item[0] == name then return item[1] end if
  end for
  return ""
end function

/// Load a symbolic integer/value operand into a scratch GPR.
/// @internal
function _ia_load_gpr(state, expr, base, name, reg, pinned)
  imm = _ia_imm(name)
  if imm[0] then
    state.asm = a.mov_r64_imm64(state.asm, reg, imm[1])
  else
    cached = _ia_pinned_reg(pinned, name)
    if cached != "" then
      if cached != reg then state.asm = a.mov_r64_r64(state.asm, reg, cached) end if
    else
      sym = _ia_sym(expr, name)
      state.asm = a.mov_r64_membase_disp(state.asm, reg, "rsp", base + (len(expr.names) + sym[0]) * 8)
    end if
  end if
  return state
end function

/// Store a symbolic output from a scratch GPR.
/// @internal
function _ia_store_gpr(state, expr, base, name, reg, pinned)
  sym = _ia_sym(expr, name)
  cached = _ia_pinned_reg(pinned, name)
  if cached != "" and cached != reg then state.asm = a.mov_r64_r64(state.asm, cached, reg) end if
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base + (len(expr.names) + sym[0]) * 8, reg)
  return state
end function

/// Reload pinned registers after a cooperative safepoint.
/// @internal
function _ia_reload_pinned(state, expr, base, pinned)
  for each item in pinned
    sym = _ia_sym(expr, item[0])
    state.asm = a.mov_r64_membase_disp(state.asm, item[1], "rsp", base + (len(expr.names) + sym[0]) * 8)
  end for
  return state
end function

/// Convert a scratch slot back into a MiniLang value in RAX.
/// @internal
function _ia_emit_value(state, ty, optional, off)
  kind = _ia_kind(ty, optional)
  if kind == "float" then
    state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", off)
    state = core.emit_force_xmm0_to_float_value(state)
    return state
  end if
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", off)
  if kind == "int" then
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  else if kind == "bool" then
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.setcc_al(state.asm, "ne")
    state.asm = a.movzx_r32_r8(state.asm, "eax", "al")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
  end if
  return state
end function

/// Test membership in the small inline-assembly label lists.
/// @internal
function _ia_has_text(items, value)
  for each item in items
    if item == value then return true end if
  end for
  return false
end function

/// Return the instruction position of a block-local label.
/// @internal
function _ia_label_index(expr, name)
  pos = 0
  for each instruction in expr.instructions
    if instruction[0] == "label" and len(instruction[1]) == 1 and instruction[1][0] == name then return pos end if
    pos = pos + 1
  end for
  return -1
end function

/// Recognize supported block-local jumps.
/// @internal
function _ia_is_jump(op)
  return op == "jmp" or op == "jz" or op == "je" or op == "jnz" or op == "jne" or op == "jl" or op == "jle" or op == "jg" or op == "jge" or op == "jb" or op == "jbe" or op == "ja" or op == "jae"
end function

/// Translate a conditional source jump to an assembler condition code.
/// @internal
function _ia_jump_cc(op)
  if op == "jz" or op == "je" then return "e" end if
  if op == "jnz" or op == "jne" then return "ne" end if
  return s.substr(op, 1, len(op) - 1)
end function

/// Recognize inline-assembly conditional set instructions.
/// @internal
function _ia_is_setcc(op)
  if s.startsWith(op, "set") == false then return false end if
  return _ia_is_jump("j" + s.substr(op, 3, len(op) - 3))
end function

/// Check whether assembly control-flow analysis has visited this state.
/// @internal
function _ia_has_flow_state(states, pos, written)
  for each item in states
    if item[0] == pos and item[1] == written then return true end if
  end for
  return false
end function

/// Check that result is initialized on every reachable path through the block.
/// @internal
function _ia_result_flow_error(expr)
  if s.toLowerAscii(expr.result_type) == "void" then return "" end if
  pending = [[0, false]]
  seen = []
  cursor = 0
  reached_exit = false
  while cursor < len(pending)
    item = pending[cursor]
    cursor = cursor + 1
    pos = item[0]
    written = item[1]
    if _ia_has_flow_state(seen, pos, written) then continue end if
    seen = seen + [item]
    if pos == len(expr.instructions) then
      reached_exit = true
      if written == false then return "asm must assign 'result' on every exit" end if
      continue
    end if
    instruction = expr.instructions[pos]
    op = instruction[0]
    operands = instruction[1]
    reads = false
    writes = false
    if _ia_is_setcc(op) then
      writes = operands[0] == "result"
    else if len(operands) == 2 then
      dst = operands[0]
      src = operands[1]
      reads = src == "result"
      mem = []
      if op == "mov" then
        mem = _ia_byte_store(dst)
        if len(mem) == 0 then mem = _ia_dword_memory(dst) end if
      end if
      if len(mem) == 2 then
        if mem[0] == "result" or mem[1] == "result" then reads = true end if
      else
        mem = []
        if op == "movzx" then mem = _ia_byte_store(src) end if
        if op == "mov" then mem = _ia_dword_memory(src) end if
        if len(mem) == 2 then
          if mem[0] == "result" or mem[1] == "result" then reads = true end if
        else
          if dst == "result" and op != "mov" and op != "movsd" and op != "bsf" and op != "popcnt" then reads = true end if
        end if
        if dst == "result" and op != "cmp" and op != "test" then writes = true end if
      end if
    end if
    if reads and written == false then return "asm reads 'result' before assigning it" end if
    if writes then written = true end if
    if _ia_is_jump(op) then
      pending = pending + [[_ia_label_index(expr, operands[0]), written]]
      if op != "jmp" then pending = pending + [[pos + 1, written]] end if
    else
      pending = pending + [[pos + 1, written]]
    end if
  end while
  if reached_exit == false then return "asm result has no reachable exit" end if
  return ""
end function

/// Lower a typed symbolic x64 block into the shared native instruction emitter.
/// @internal
function _emit_expr_inline_asm(state, expr)
  if state.target == "macos-arm64" then return _ia_error(state, "macos-arm64 cannot execute an asm x64 block; select a portable TARGET_ARCH branch") end if
  names = expr.names
  n = len(names)
  if n > 24 or n != len(expr.types) or n != len(expr.modes) or n != len(expr.optional) or n != len(expr.args) then
    return _ia_error(state, "invalid asm operand declarations")
  end if
  if s.toLowerAscii(expr.result_type) == "void" and expr.result_optional then return _ia_error(state, "asm cannot return void?") end if
  labels = []
  for each instruction in expr.instructions
    if instruction[0] == "label" then
      if len(instruction[1]) != 1 or instruction[1][0] == "" then return _ia_error(state, "asm label expects one identifier") end if
      if _ia_has_text(labels, instruction[1][0]) then return _ia_error(state, "duplicate asm label") end if
      labels = labels + [instruction[1][0]]
    end if
  end for
  backward_targets = []
  pos = 0
  for each instruction in expr.instructions
    pos = pos + 1
    if typeof(instruction) != "array" or len(instruction) != 2 then return _ia_error(state, "invalid asm instruction") end if
    op = instruction[0]
    operands = instruction[1]
    if op == "label" or _ia_is_jump(op) then
      if op != "label" then
        if len(operands) != 1 or _ia_has_text(labels, operands[0]) == false then return _ia_error(state, "asm jump requires a local label") end if
        if op != "jmp" and (pos <= 1 or (expr.instructions[pos - 2][0] != "cmp" and expr.instructions[pos - 2][0] != "test")) then
          return _ia_error(state, "conditional asm jump must immediately follow cmp or test")
        end if
        if _ia_label_index(expr, operands[0]) < pos and _ia_has_text(backward_targets, operands[0]) == false then
          backward_targets = backward_targets + [operands[0]]
        end if
      end if
      continue
    end if
    if _ia_is_setcc(op) then
      if len(operands) != 1 then return _ia_error(state, "asm setcc requires one bool destination") end if
      d = _ia_sym(expr, operands[0])
      if _ia_kind(d[1], d[2]) != "bool" or (d[3] != "out" and d[3] != "inout" and d[3] != "scratch") then
        return _ia_error(state, "asm setcc requires one bool destination")
      end if
      if pos <= 1 or (expr.instructions[pos - 2][0] != "cmp" and expr.instructions[pos - 2][0] != "test") then
        return _ia_error(state, "asm setcc must immediately follow cmp or test")
      end if
      continue
    end if
    if typeof(operands) != "array" or len(operands) != 2 then return _ia_error(state, "asm instructions require two operands") end if
    dst = operands[0]
    src = operands[1]
    memparts = []
    if op == "mov" then memparts = _ia_byte_store(dst) end if
    if len(memparts) == 2 then
      buf = _ia_sym(expr, memparts[0])
      idx = _ia_sym(expr, memparts[1])
      val = _ia_sym(expr, src)
      if expr.unsafe == false then return _ia_error(state, "byte memory stores require 'asm unsafe x64'") end if
      if buf[1] != "bytes" or buf[3] != "inout" or _ia_kind(idx[1], idx[2]) != "int" or _ia_kind(val[1], val[2]) != "int" then
        return _ia_error(state, "byte store requires inout bytes, int index and int value")
      end if
      continue
    end if
    dword_store = []
    dword_load = []
    if op == "mov" then
      dword_store = _ia_dword_memory(dst)
      dword_load = _ia_dword_memory(src)
    end if
    if len(dword_store) == 2 or len(dword_load) == 2 then
      parts = dword_load
      if len(dword_store) == 2 then parts = dword_store end if
      buf = _ia_sym(expr, parts[0])
      idx = _ia_sym(expr, parts[1])
      if expr.unsafe == false then return _ia_error(state, "dword memory access requires 'asm unsafe x64'") end if
      if buf[1] != "bytes" or buf[2] or _ia_kind(idx[1], idx[2]) != "int" then
        return _ia_error(state, "dword access requires bytes buffer and int index")
      end if
      if len(dword_store) == 2 then
        value = _ia_sym(expr, src)
        if buf[3] != "inout" or _ia_kind(value[1], value[2]) != "int" then return _ia_error(state, "dword store requires inout bytes and int value") end if
      else
        d = _ia_sym(expr, dst)
        if (d[3] != "out" and d[3] != "inout" and d[3] != "scratch") or _ia_kind(d[1], d[2]) != "int" then
          return _ia_error(state, "dword load requires an int destination")
        end if
      end if
      continue
    end if
    loadparts = []
    if op == "movzx" then loadparts = _ia_byte_store(src) end if
    if len(loadparts) == 2 then
      d = _ia_sym(expr, dst)
      buf = _ia_sym(expr, loadparts[0])
      idx = _ia_sym(expr, loadparts[1])
      if expr.unsafe == false then return _ia_error(state, "byte memory loads require 'asm unsafe x64'") end if
      if d[3] != "out" and d[3] != "inout" and d[3] != "scratch" then return _ia_error(state, "asm destination is read-only") end if
      if _ia_kind(d[1], d[2]) != "int" or buf[1] != "bytes" or buf[2] or _ia_kind(idx[1], idx[2]) != "int" then
        return _ia_error(state, "byte load requires an int destination, bytes buffer and int index")
      end if
      continue
    end if
    if op != "mov" and op != "test" and op != "cmp" and op != "cmovz" and op != "cmovnz" and op != "bsf" and op != "popcnt" and op != "add" and op != "sub" and op != "xor" and op != "and" and op != "or" and op != "imul" and op != "shl" and op != "shr" and op != "sar" and op != "rol" and op != "ror" and op != "movsd" and op != "addsd" and op != "subsd" and op != "mulsd" and op != "divsd" then
      return _ia_error(state, "unsupported inline asm instruction '" + op + "'")
    end if
    d = _ia_sym(expr, dst)
    imm = _ia_imm(src)
    sr = _ia_sym(expr, src)
    if d[0] < 0 or sr[0] < 0 and imm[0] == false then return _ia_error(state, "unknown asm operand") end if
    dk = _ia_kind(d[1], d[2])
    sk = "int"
    if imm[0] == false then sk = _ia_kind(sr[1], sr[2]) end if
    if op != "test" and op != "cmp" then
      if d[3] != "out" and d[3] != "inout" and d[3] != "scratch" then return _ia_error(state, "asm destination is read-only") end if
    end if
    if op == "movsd" or op == "addsd" or op == "subsd" or op == "mulsd" or op == "divsd" then
      if dk != "float" or sk != "float" or imm[0] then return _ia_error(state, "asm float instruction requires float operands") end if
    else if op == "mov" or op == "cmovz" or op == "cmovnz" then
      if dk != sk or dk == "value" and (d[1] != sr[1] or d[2] != sr[2]) or imm[0] and dk != "int" then
        return _ia_error(state, "asm move requires matching operand types")
      end if
    else if op == "shl" or op == "shr" or op == "sar" or op == "rol" or op == "ror" then
      if dk != "int" or imm[0] == false or imm[1] < 0 or imm[1] > 63 then return _ia_error(state, "asm shift requires int and count 0..63") end if
    else if (op == "test" or op == "cmp") and dk == "bool" and sk == "bool" then
      // Boolean comparisons use normalized 0/1 machine values.
    else if dk != "int" or sk != "int" then
      return _ia_error(state, "asm integer instruction requires int operands")
    end if
  end for
  flow_error = _ia_result_flow_error(expr)
  if flow_error != "" then return _ia_error(state, flow_error) end if

  frame_size = (2 * n + 1) * 8
  base = core.alloc_expr_temps(state, frame_size)
  pinned = []
  if _ia_kind(expr.result_type, expr.result_optional) == "int" then pinned = [["result", "r8"]] end if
  for each wanted in ["scratch", "inout", "in"]
    if n > 0 then
      for i = 0 to n - 1
        if len(pinned) < 2 and expr.modes[i] == wanted and _ia_kind(expr.types[i], expr.optional[i]) == "int" then
          reg = "r8"
          if len(pinned) == 1 then reg = "r9" end if
          pinned = pinned + [[expr.names[i], reg]]
        end if
      end for
    end if
  end for
  if n > 0 then
    for i = 0 to n - 1
    if expr.modes[i] == "scratch" then
      if (expr.types[i] != "int" and expr.types[i] != "bool" and expr.types[i] != "float") or expr.optional[i] then return _ia_error(state, "asm scratch operands require int, bool or float") end if
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base + i * 8, "rax")
      state.asm = a.mov_rax_imm64(state.asm, 0)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base + (n + i) * 8, "rax")
      continue
    end if
    arg = expr.args[i]
    ty = expr.types[i]
    if s.toLowerAscii(ty) != "unknown" then arg = ml.TypeGuard("TypeGuard", arg, ty, expr.optional[i], t.ast_pos(expr), t.ast_filename(expr)) end if
    state = cg_emit_expr(state, arg)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base + i * 8, "rax")
    kind = _ia_kind(ty, expr.optional[i])
    if kind == "int" then
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    else if kind == "bool" then
      state.asm = a.shr_r64_imm8(state.asm, "rax", 3)
    else if kind == "float" then
      fail = "inline_asm_float_fail_" + _next_lid(state)
      state = core.emit_to_double_xmm(state, 0, fail)
      state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", base + (n + i) * 8, "xmm0")
      state.asm = a.mark(state.asm, fail)
      continue
    end if
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base + (n + i) * 8, "rax")
    end for
  end if

  if _ia_pinned_reg(pinned, "result") != "" then
    state.asm = a.mov_r64_imm64(state.asm, "rax", 0)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base + (2 * n) * 8, "rax")
  end if
  state = _ia_reload_pinned(state, expr, base, pinned)

  label_prefix = ""
  if len(labels) > 0 then label_prefix = "inline_asm_" + _next_lid(state) + "_" end if
  for each instruction in expr.instructions
    op = instruction[0]
    if op == "label" then
      state.asm = a.mark(state.asm, label_prefix + instruction[1][0])
      if _ia_has_text(backward_targets, instruction[1][0]) and state.native_threads_possible then
        state = th.emit_gc_safepoint_poll(state)
        state = _ia_reload_pinned(state, expr, base, pinned)
      end if
      continue
    end if
    if _ia_is_jump(op) then
      if op == "jmp" then
        state.asm = a.jmp(state.asm, label_prefix + instruction[1][0])
      else
        state.asm = a.jcc(state.asm, _ia_jump_cc(op), label_prefix + instruction[1][0])
      end if
      continue
    end if
    if _ia_is_setcc(op) then
      cc = _ia_jump_cc("j" + s.substr(op, 3, len(op) - 3))
      state.asm = a.mov_r64_imm64(state.asm, "r10", 0)
      state.asm = a.setcc_r8(state.asm, cc, "r10b")
      state = _ia_store_gpr(state, expr, base, instruction[1][0], "r10", pinned)
      continue
    end if
    dst = instruction[1][0]
    src = instruction[1][1]
    memparts = []
    if op == "mov" then memparts = _ia_byte_store(dst) end if
    if len(memparts) == 2 then
      buf = _ia_sym(expr, memparts[0])
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base + buf[0] * 8)
      state = _ia_load_gpr(state, expr, base, memparts[1], "r11", pinned)
      state.asm = a.lea_r64_mem_bis(state.asm, "r10", "r10", "r11", 1, 8)
      state = _ia_load_gpr(state, expr, base, src, "rax", pinned)
      state.asm = a.mov_membase_disp_r8(state.asm, "r10", 0, "al")
      continue
    end if
    dword_store = []
    dword_load = []
    if op == "mov" then
      dword_store = _ia_dword_memory(dst)
      dword_load = _ia_dword_memory(src)
    end if
    if len(dword_store) == 2 or len(dword_load) == 2 then
      parts = dword_load
      if len(dword_store) == 2 then parts = dword_store end if
      buf = _ia_sym(expr, parts[0])
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base + buf[0] * 8)
      state = _ia_load_gpr(state, expr, base, parts[1], "r11", pinned)
      state.asm = a.lea_r64_mem_bis(state.asm, "r10", "r10", "r11", 1, 8)
      if len(dword_store) == 2 then
        state = _ia_load_gpr(state, expr, base, src, "rax", pinned)
        state.asm = a.mov_membase_disp_r32(state.asm, "r10", 0, "eax")
      else
        state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r10", 0)
        state = _ia_store_gpr(state, expr, base, dst, "r10", pinned)
      end if
      continue
    end if
    loadparts = []
    if op == "movzx" then loadparts = _ia_byte_store(src) end if
    if len(loadparts) == 2 then
      buf = _ia_sym(expr, loadparts[0])
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base + buf[0] * 8)
      state = _ia_load_gpr(state, expr, base, loadparts[1], "r11", pinned)
      state.asm = a.lea_r64_mem_bis(state.asm, "r10", "r10", "r11", 1, 8)
      state.asm = a.movzx_r32_membase_disp(state.asm, "r10d", "r10", 0)
      state = _ia_store_gpr(state, expr, base, dst, "r10", pinned)
      continue
    end if
    if op == "popcnt" then
      state = _ia_load_gpr(state, expr, base, src, "r11", pinned)
      state.asm = a.mov_r64_imm64(state.asm, "r10", 0)
      lid = _next_lid(state)
      loop_label = "inline_asm_popcnt_" + lid
      done_label = "inline_asm_popcnt_done_" + lid
      state.asm = a.mark(state.asm, loop_label)
      state.asm = a.test_r64_r64(state.asm, "r11", "r11")
      state.asm = a.jcc(state.asm, "e", done_label)
      state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
      state.asm = a.sub_r64_imm8(state.asm, "rax", 1)
      state.asm = a.and_r64_r64(state.asm, "r11", "rax")
      state.asm = a.add_r64_imm8(state.asm, "r10", 1)
      state.asm = a.jmp(state.asm, loop_label)
      state.asm = a.mark(state.asm, done_label)
      state = _ia_store_gpr(state, expr, base, dst, "r10", pinned)
      continue
    end if
    d = _ia_sym(expr, dst)
    sr = _ia_sym(expr, src)
    if op == "movsd" or op == "addsd" or op == "subsd" or op == "mulsd" or op == "divsd" then
      state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", base + (n + d[0]) * 8)
      state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm1", "rsp", base + (n + sr[0]) * 8)
      if op == "movsd" then state.asm = a.movsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
      if op == "addsd" then state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
      if op == "subsd" then state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
      if op == "mulsd" then state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
      if op == "divsd" then state.asm = a.divsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
      state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", base + (n + d[0]) * 8, "xmm0")
      continue
    end if
    state = _ia_load_gpr(state, expr, base, dst, "r10", pinned)
    if op == "shl" or op == "shr" or op == "sar" or op == "rol" or op == "ror" then
      imm = _ia_imm(src)
      if op == "shl" then state.asm = a.shl_r64_imm8(state.asm, "r10", imm[1]) end if
      if op == "shr" then state.asm = a.shr_r64_imm8(state.asm, "r10", imm[1]) end if
      if op == "sar" then state.asm = a.sar_r64_imm8(state.asm, "r10", imm[1]) end if
      if op == "rol" then state.asm = a.rol_r64_imm8(state.asm, "r10", imm[1]) end if
      if op == "ror" then state.asm = a.ror_r64_imm8(state.asm, "r10", imm[1]) end if
      state = _ia_store_gpr(state, expr, base, dst, "r10", pinned)
      continue
    end if
    state = _ia_load_gpr(state, expr, base, src, "r11", pinned)
    if op == "mov" then state.asm = a.mov_r64_r64(state.asm, "r10", "r11") end if
    if op == "test" then state.asm = a.test_r64_r64(state.asm, "r10", "r11") end if
    if op == "cmp" then state.asm = a.cmp_r64_r64(state.asm, "r10", "r11") end if
    if op == "cmovz" then state.asm = a.cmovcc_r64_r64(state.asm, "e", "r10", "r11") end if
    if op == "cmovnz" then state.asm = a.cmovcc_r64_r64(state.asm, "ne", "r10", "r11") end if
    if op == "bsf" then state.asm = a.bsf_r64_r64(state.asm, "r10", "r11") end if
    if op == "imul" then state.asm = a.imul_r64_r64(state.asm, "r10", "r11") end if
    if op == "add" then state.asm = a.add_r64_r64(state.asm, "r10", "r11") end if
    if op == "sub" then state.asm = a.sub_r64_r64(state.asm, "r10", "r11") end if
    if op == "xor" then state.asm = a.xor_r64_r64(state.asm, "r10", "r11") end if
    if op == "and" then state.asm = a.and_r64_r64(state.asm, "r10", "r11") end if
    if op == "or" then state.asm = a.or_r64_r64(state.asm, "r10", "r11") end if
    if op != "test" and op != "cmp" then state = _ia_store_gpr(state, expr, base, dst, "r10", pinned) end if
  end for

  if n > 0 then
    for i = 0 to n - 1
    if expr.modes[i] == "inout" then
      state = _ia_emit_value(state, expr.types[i], expr.optional[i], base + (n + i) * 8)
      state = core.emit_store_var(state, expr.names[i], expr)
    end if
    end for
  end if
  if s.toLowerAscii(expr.result_type) == "void" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  else
    state = _ia_emit_value(state, expr.result_type, expr.result_optional, base + (2 * n) * 8)
  end if
  state = core.free_expr_temps(state, frame_size)
  return state
end function

/// Lower emit expr coalesce expression behavior to native x64.
/// @internal
function _emit_expr_coalesce(state, expr)
  lid = _next_lid(state)
  l_done = "coalesce_done_" + lid
  state = cg_emit_expr(state, expr.left)
  state.asm = a.cmp_rax_imm8(state.asm, t.enc_void())
  state.asm = a.jcc(state.asm, "ne", l_done)
  state = cg_emit_expr(state, expr.right)
  state.asm = a.mark(state.asm, l_done)
  return state
end function

/// Lower emit expr safe member expression behavior to native x64.
/// @internal
function _emit_expr_safe_member(state, expr)
  lid = _next_lid(state)
  l_void = "safe_member_void_" + lid
  l_done = "safe_member_done_" + lid
  off = core.alloc_expr_temps(state, 8)
  state = cg_emit_expr(state, expr.target)
  state.asm = a.mov_rsp_disp32_rax(state.asm, off)
  state.asm = a.cmp_rax_imm8(state.asm, t.enc_void())
  state.asm = a.jcc(state.asm, "e", l_void)
  target = ml.DeferredCapture("DeferredCapture", off, -1, "")
  member = ml.Member("Member", target, expr.name, t.ast_pos(expr), t.ast_filename(expr))
  state = cg_emit_expr(state, member)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  state = core.free_expr_temps(state, 8)
  return state
end function

/// Lower emit expr safe call expression behavior to native x64.
/// @internal
function _emit_expr_safe_call(state, expr)
  safe = expr.callee
  lid = _next_lid(state)
  l_void = "safe_call_void_" + lid
  l_done = "safe_call_done_" + lid
  off = core.alloc_expr_temps(state, 8)
  state = cg_emit_expr(state, safe.target)
  state.asm = a.mov_rsp_disp32_rax(state.asm, off)
  state.asm = a.cmp_rax_imm8(state.asm, t.enc_void())
  state.asm = a.jcc(state.asm, "e", l_void)
  target = ml.DeferredCapture("DeferredCapture", off, -1, "")
  member = ml.Member("Member", target, safe.name, -1, "")
  nested = ml.Call("Call", member, expr.args, try(expr.arg_names), t.ast_pos(expr), t.ast_filename(expr))
  state = cg_emit_expr(state, nested)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  state = core.free_expr_temps(state, 8)
  return state
end function

/// Lower emit expr type guard expression behavior to native x64.
/// @internal
function _proved_contract_type(state, value, follow_call = true)
  kind = t.ast_kind(value)
  if kind == "Num" then return typeof(t.ast_value(value)) end if
  if kind == "Bool" then return "bool" end if
  if kind == "Str" then return "string" end if
  if kind == "VoidLit" then return "void" end if
  if kind == "ArrayLit" then return "array" end if
  if kind == "TypeGuard" and value.binding_write == 3 then return value.type_name end if
  if kind == "Var" then
    binding = scope.cg_resolve_binding(state, t.ast_name(value))
    if typeof(binding) != "struct" or binding.kind != "local" or binding.boxed then return "" end if
    decl = binding.decl_node
    if ml.declares_binding_type(decl) and not decl.declared_optional then return ml.binding_type_key(decl.declared_type) end if
  end if
  if follow_call and kind == "Call" then
    name = _opt_static_user_fn(state, value.callee)
    return _proved_direct_leaf_type(state, _user_function_get(state, name))
  end if
  return ""
end function

/// Summarize the successful return of a literal leaf function.
/// @internal
function _proved_direct_leaf_type(state, fn)
  if typeof(fn) != "struct" or len(fn.body) == 0 then return "" end if
  if typeof(try(fn._ml_native_key)) == "string" and fn._ml_native_key != "" then return "" end if
  last = len(fn.body) - 1
  if t.ast_kind(fn.body[last]) != "Return" then return "" end if
  // Parameter guards can abort, but branches and calls can change the result.
  if last > 0 then
    for i = 0 to last - 1
      stmt = fn.body[i]
      if t.ast_kind(stmt) != "Assign" or _intflow_name_has(fn.params, stmt.name) == false or t.ast_kind(stmt.expr) != "TypeGuard" then return "" end if
    end for
  end if
  result = fn.body[last].expr
  if t.ast_kind(result) == "TypeGuard" and result.binding_write != 3 then result = result.expr end if
  result_kind = t.ast_kind(result)
  if result_kind == "Num" or result_kind == "Bool" or result_kind == "Str" or result_kind == "VoidLit" or result_kind == "ArrayLit" then
    return _proved_contract_type(state, result, false)
  end if
  return ""
end function

/// Only diagnose concrete primitive contracts with disjoint results.
/// @internal
function _strict_primitive_or_array(typ)
  return typ == "int" or typ == "float" or typ == "bool" or typ == "string" or typ == "array" or typ == "bytes" or typ == "void" or ml.typed_array_code(typ) != 0
end function

/// Diagnose a provable mismatch while retaining dynamic checks for unknown values.
/// @internal
function _strict_contract_check(state, value, expected, optional, description, node)
  if _expr_heap_cfg_bool(state, "strict_types", false) == false then return state end if
  expected_key = ml.binding_type_key(expected)
  actual = _proved_contract_type(state, value)
  if _strict_primitive_or_array(actual) == false or _strict_primitive_or_array(expected_key) == false then return state end if
  if actual == expected_key or (actual == "void" and optional) or (expected_key == "array" and ml.typed_array_code(actual) != 0) then return state end if
  suffix = ""
  if optional then suffix = "?" end if
  message = description + " expects " + expected + suffix + ", got " + actual
  file = t.ast_filename(node)
  if file != "" then message = message + " at " + file + ":" + t.ast_pos(node) end if
  state.diagnostics = state.diagnostics + [message]
  return state
end function

/// Check a statically resolved argument list after named/default normalization.
/// @internal
function _strict_check_call(state, call, fn, args, implicit)
  if _expr_heap_cfg_bool(state, "strict_types", false) == false or len(args) == 0 then return state end if
  for index = 0 to len(args) - 1
    param = index + implicit
    if param >= len(fn.param_types) then break end if
    typ = fn.param_types[param]
    if typeof(typ) != "string" or typ == "" then continue end if
    optional = param < len(fn.param_optional) and fn.param_optional[param]
    state = _strict_contract_check(state, args[index], typ, optional, "Argument '" + fn.params[param] + "' of " + fn.name, call)
  end for
  return state
end function

/// Return whether to check an element and whether the store is immediate-only.
/// @internal
function _typed_store_check_plan(state, stmt)
  if ml.has_typed_arrays() == false then return [state, false, false] end if
  typ = _proved_contract_type(state, stmt.target, false)
  code = ml.typed_array_code(typ)
  if code == 0 then return [state, true, false] end if
  optional = (code & 128) != 0
  width = len(typ) - 7
  if optional then width = width - 1 end if
  element = s.substr(typ, 6, width)
  state = _strict_contract_check(state, stmt.expr, element, optional, "Array element", stmt)
  actual = _proved_contract_type(state, stmt.expr, false)
  proven = actual == element or (optional and actual == "void")
  return [state, not proven, proven and (element == "int" or element == "bool")]
end function

/// Compute the fixed-size object header used by a typed array.
/// @internal
function _typed_array_header(code)
  kind = c.OBJ_ARRAY
  if (code & 127) == 1 or (code & 127) == 3 then kind = c.OBJ_ARRAY_IMM end if
  return kind | (code << 8)
end function

/// Test the invariant element contract stored in the object's header.
/// @internal
function _emit_typed_array_test(state, value, code, negated = false)
  lid = _next_lid(state)
  miss = "typed_array_miss_" + lid
  done = "typed_array_test_done_" + lid
  state = cg_emit_expr(state, value)
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", miss)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", miss)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", _typed_array_header(code))
  state.asm = a.jcc(state.asm, "ne", miss)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(not negated))
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, miss)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(negated))
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Copy a source array into an independently checked typed array.
/// @internal
function _emit_typed_array_copy(state, value, code, typ)
  lid = _next_lid(state)
  bad = "typed_copy_bad_" + lid
  valid = "typed_copy_ok_" + lid
  repeat_copy = "typed_copy_loop_" + lid
  finish = "typed_copy_finish_" + lid
  done = "typed_copy_done_" + lid
  state = cg_emit_expr(state, value)
  source = core.alloc_expr_temps(state, 8)
  state.asm = a.mov_rsp_disp32_rax(state.asm, source)
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", bad)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", bad)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", valid)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "ne", bad)
  state.asm = a.mark(state.asm, valid)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
  state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.add_r64_imm(state.asm, "rcx", 8)
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_r64_r64(state.asm, "r12", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", source)
  header = _typed_array_header(code)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 0, header, false)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  state.asm = a.mov_membase_disp_r32(state.asm, "r12", 4, "edx")
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mark(state.asm, repeat_copy)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "ecx", "edx")
  state.asm = a.jcc(state.asm, "ge", finish)
  state.asm = a.mov_r64_mem_bis(state.asm, "r10", "r11", "rcx", 8, 8)
  state.asm = a.mov_r32_imm32(state.asm, "edx", header)
  state.asm = a.call(state.asm, "fn_typed_array_element")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", bad)
  state.asm = a.mov_mem_bis_r64(state.asm, "r12", "rcx", 8, 8, "r10")
  state.asm = a.inc_r32(state.asm, "ecx")
  state.asm = a.jmp(state.asm, repeat_copy)
  state.asm = a.mark(state.asm, finish)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r12")
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, bad)
  state = _emit_make_error_const(state, c.ERR_TYPE_GUARD, "Cannot construct " + typ + " from the supplied value")
  state.asm = a.mark(state.asm, done)
  state = core.free_expr_temps(state, 8)
  return _emit_auto_errprop(state)
end function

/// Validate the arguments of a first-class struct constructor.
/// @internal
function _emit_indirect_struct_guards(state, nargs, base, failure, node)
  contracts = t.fastmap_get(state.indirect_struct_contracts, nargs, [])
  if len(contracts) == 0 then return state end if
  lid = _next_lid(state)
  done = "icall_field_guards_done_" + lid
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 8)
  for each record in contracts
    skip_binary = false
    if typeof(state.extern_abi_structs) == "array" then
      for each layout in state.extern_abi_structs
        if try(layout.is_binary) == true and _state_struct_id_get(state, layout.qname, -1) == record[0] then skip_binary = true break end if
      end for
    end if
    if skip_binary then continue end if
    state = native_semantics.type_cmp(state, "r10d", "struct", record[0])
    state.asm = a.jcc(state.asm, "e", "icall_field_guards_" + lid + "_" + record[0])
  end for
  state.asm = a.jmp(state.asm, done)
  for each record in contracts
    skip_binary = false
    if typeof(state.extern_abi_structs) == "array" then
      for each layout in state.extern_abi_structs
        if try(layout.is_binary) == true and _state_struct_id_get(state, layout.qname, -1) == record[0] then skip_binary = true break end if
      end for
    end if
    if skip_binary then continue end if
    state.asm = a.mark(state.asm, "icall_field_guards_" + lid + "_" + record[0])
    for each entry in record[1]
      value = ml.DeferredCapture("DeferredCapture", base + (entry[0] + 1) * 8, -1, "")
      guard = ml.TypeGuard("TypeGuard", value, entry[1], entry[2], t.ast_pos(node), t.ast_filename(node), 2)
      state = _emit_expr_type_guard(state, guard, failure)
    end for
    state.asm = a.jmp(state.asm, done)
  end for
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Emit a type contract, optionally skipping a pending store on mismatch.
/// @internal
function _emit_expr_type_guard(state, expr, failure = "")
  array_code = ml.typed_array_code(expr.type_name)
  if expr.binding_write == 3 then return _emit_typed_array_copy(state, expr.expr, array_code, expr.type_name) end if
  if failure == "" and array_code != 0 and t.ast_kind(expr.expr) == "TypeGuard" and expr.expr.binding_write == 3 and expr.expr.type_name == expr.type_name and state.errprop_suppression == 0 then
    return cg_emit_expr(state, expr.expr)
  end if
  state = _strict_contract_check(state, expr.expr, expr.type_name, expr.optional, "Type contract", expr)
  literal_call = false
  if (expr.binding_write == 1 or expr.binding_write == 2) and t.ast_kind(expr.expr) == "Call" and state.errprop_suppression == 0 then
    expected_key = ml.binding_type_key(expr.type_name)
    if expected_key == "int" or expected_key == "float" or expected_key == "bool" or expected_key == "string" then
      literal_call = _proved_contract_type(state, expr.expr) == expected_key
    end if
  end if
  if literal_call or _opt_literal_guard_is_redundant(state, expr) or _opt_fixed_binding_copy_is_redundant(state, expr) or _opt_proven_int_bin_guard_is_redundant(state, expr) then
    // Ordinary emission retains numeric normalization. The proof excludes
    // effects, allocation and errors, so no guard root is needed.
    return cg_emit_expr(state, expr.expr)
  end if
  lid = _next_lid(state)
  l_valid = "type_guard_valid_" + lid
  l_done = "type_guard_done_" + lid
  off = core.alloc_expr_temps(state, 8)
  state = cg_emit_expr(state, expr.expr)
  state.asm = a.mov_rsp_disp32_rax(state.asm, off)
  optional = false
  if typeof(expr.optional) == "bool" and expr.optional then optional = true end if
  if optional then
    state.asm = a.cmp_rax_imm8(state.asm, t.enc_void())
    state.asm = a.jcc(state.asm, "e", l_valid)
  end if
  raw_type = _coerce_name(expr.type_name)
  canonical = raw_type
  if s.contains(raw_type, ".") == false then
    canonical = s.toLowerAscii(raw_type)
    if canonical == "integer" then canonical = "int" end if
    if canonical == "boolean" then canonical = "bool" end if
    if canonical == "str" then canonical = "string" end if
  end if
  loaded = ml.DeferredCapture("DeferredCapture", off, -1, "")
  primitive = canonical == "int" or canonical == "float" or canonical == "bool" or canonical == "string" or canonical == "array" or canonical == "bytes" or canonical == "function" or canonical == "struct" or canonical == "enum" or canonical == "error" or canonical == "thread" or canonical == "void" or canonical == "unknown"
  if array_code != 0 then
    state = _emit_typed_array_test(state, loaded, array_code)
  else if canonical == "__ml_native_number" and state.library_mode then
    numeric_done = "library_numeric_guard_" + lid
    state = _emit_typeof_literal_check(state, loaded, "int")
    state.asm = a.cmp_rax_imm8(state.asm, t.enc_bool(true))
    state.asm = a.jcc(state.asm, "e", numeric_done)
    state = _emit_typeof_literal_check(state, loaded, "float")
    state.asm = a.mark(state.asm, numeric_done)
  else if expr.binding_write != 0 and primitive then
    if canonical == "error" or canonical == "unknown" then
      state = cg_emit_expr(state, loaded)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.call(state.asm, "fn_typeof")
      state.asm = a.lea_rdx_rip(state.asm, "obj_type_" + canonical)
      state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    else
      state = _emit_typeof_literal_check(state, loaded, canonical)
    end if
  else if primitive then
    typeof_call = ml.Call("Call", ml.Var("Var", "typeof", -1, ""), [loaded], [], -1, "")
    check = ml.Bin("Bin", typeof_call, "==", ml.Str("Str", canonical, -1, ""), -1, "")
    if _qname_of(state, typeof_call.callee) != "typeof" then
      // An explicit call may resolve in its namespace. An inserted guard
      // uses the root validator and retains its caller's frame.
      check = _declared_default_expr(check, "")
    end if
    state = cg_emit_expr(state, check)
  else
    check = ml.IsType("IsType", loaded, raw_type, false, -1, "")
    state = cg_emit_expr(state, check)
  end if
  state.asm = a.cmp_rax_imm8(state.asm, t.enc_bool(true))
  state.asm = a.jcc(state.asm, "e", l_valid)
  suffix = ""
  if optional then suffix = "?" end if
  state = _emit_make_error_const(state, c.ERR_TYPE_GUARD, "Expected value of type " + raw_type + suffix)
  stores_error = expr.binding_write != 0 and canonical == "error"
  if failure != "" then
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", off, t.enc_void(), true)
    state.asm = a.jmp(state.asm, failure)
  else if stores_error then
    // A caught Error is a valid payload. Only the mismatch propagates.
    state = _emit_auto_errprop(state)
  end if
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_valid)
  state.asm = a.mov_rax_rsp_disp32(state.asm, off)
  state.asm = a.mark(state.asm, l_done)
  state = core.free_expr_temps(state, 8)
  // Type contracts propagate like other fallible expressions, while try()
  // suppresses this branch through the shared errprop_suppression counter.
  if stores_error == false and failure == "" then state = _emit_auto_errprop(state) end if
  return state
end function

/// Lower emit expr num expression behavior to native x64.
/// @internal
function _emit_expr_num(state, expr)
  val_num = t.ast_value(expr)
  if typeof(val_num) == "int" then
    state.asm = a.mov_rax_tagged_int(state.asm, val_num)
    return state
  end if
  if typeof(val_num) == "float" then
    enc_num = t.try_enc_float_immediate(val_num)
    if typeof(enc_num) == "int" then
      state.asm = a.mov_rax_imm64(state.asm, enc_num)
    else
      lbl_num = "flt_" + _next_lid(state)
      state.rdata = d.rdata_add_obj_float(state.rdata, lbl_num, val_num)
      state.asm = a.lea_rax_rip(state.asm, lbl_num)
    end if
    return state
  end if
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Lower emit expr bool expression behavior to native x64.
/// @internal
function _emit_expr_bool(state, expr)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(t.ast_value(expr)))
  return state
end function

/// Lower emit expr str expression behavior to native x64.
/// @internal
function _emit_expr_str(state, expr)
  lbl_str = "objstr_" + _next_lid(state)
  state.rdata = d.rdata_add_obj_string(state.rdata, lbl_str, t.ast_value(expr))
  state.asm = a.lea_rax_rip(state.asm, lbl_str)
  return state
end function

/// Lower emit expr voidlit expression behavior to native x64.
/// @internal
function _emit_expr_voidlit(state, expr)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Lower emit expr is type expression behavior to native x64.
/// @internal
function _oop_arr_has(items, wanted)
  if typeof(items) != "array" or len(items) <= 0 then return false end if
  for i = 0 to len(items) - 1
    if items[i] == wanted then return true end if
  end for
  return false
end function
/// @internal
function _emit_expr_is_type(state, expr)
  ty_raw = _coerce_name(expr.type_name)
  neg = false
  if typeof(expr.negated) == "bool" and expr.negated then neg = true end if
  array_code = ml.typed_array_code(ty_raw)
  if array_code != 0 then return _emit_typed_array_test(state, expr.expr, array_code, neg) end if
  if state.library_mode and (ty_raw == "int" or ty_raw == "float" or ty_raw == "__ml_native_number") then
    off = core.alloc_expr_temps(state, 8)
    state = cg_emit_expr(state, expr.expr)
    state.asm = a.mov_rsp_disp32_rax(state.asm, off)
    loaded = ml.DeferredCapture("DeferredCapture", off, -1, "")
    if ty_raw == "__ml_native_number" then
      numeric_done = "library_is_number_" + _next_lid(state)
      state = _emit_typeof_literal_check(state, loaded, "int")
      state.asm = a.cmp_rax_imm8(state.asm, t.enc_bool(true))
      state.asm = a.jcc(state.asm, "e", numeric_done)
      state = _emit_typeof_literal_check(state, loaded, "float")
      state.asm = a.mark(state.asm, numeric_done)
    else
      state = _emit_typeof_literal_check(state, loaded, ty_raw)
    end if
    state = core.free_expr_temps(state, 8)
    if neg then state.asm = a.xor_r64_imm8(state.asm, "rax", 8) end if
    return state
  end if

  ty_q = ty_raw
  if s.contains(ty_q, ".") then
    ty_q = _apply_import_alias(state, ty_q)
  else
    cand_s = _qualify_identifier(state, ty_q)
    sid_c = _state_struct_id_get(state, cand_s, 0)
    if sid_c != 0 then
      ty_q = cand_s
    else
      cand_e = _qualify_identifier(state, ty_q)
      eid_c = _state_enum_id_get(state, cand_e, -1)
      if eid_c >= 0 then
        ty_q = cand_e
      else
        ty_q = _apply_import_alias(state, ty_q)
      end if
    end if
  end if

  // If user wrote Enum.Variant, treat as Enum.
  if s.contains(ty_q, ".") then
    parts_ty = s.split(ty_q, ".")
    if typeof(parts_ty) == "array" and len(parts_ty) >= 2 then
      vname_ty = _coerce_name(parts_ty[len(parts_ty) - 1])
      base_parts_ty = t.arr_drop_last(parts_ty)
      if typeof(base_parts_ty) != "array" then base_parts_ty = [] end if
      base_ty = s.join(base_parts_ty, ".")
      vars_ty = _state_enum_variants_get(state, base_ty)
      if typeof(vars_ty) == "array" and len(vars_ty) > 0 then
        hit_var = false
        for vi_ty = 0 to len(vars_ty) - 1
          if _coerce_name(vars_ty[vi_ty]) == vname_ty then
            hit_var = true
            break
          end if
        end for
        if hit_var and _state_enum_id_get(state, base_ty, -1) >= 0 then
          ty_q = base_ty
        end if
      end if
    end if
  end if

  is_interface = false
  if typeof(state.interface_names) == "array" then
    if _oop_arr_has(state.interface_names, ty_q) then is_interface = true end if
    if is_interface == false and _oop_arr_has(state.interface_names, ty_raw) then ty_q = ty_raw is_interface = true end if
    if is_interface == false and len(state.interface_names) > 0 and not s.contains(ty_raw, ".") then
      unique_iface = ""
      for ii = 0 to len(state.interface_names) - 1
        iface_name = state.interface_names[ii]
        last_dot_iface = s.lastIndexOf(iface_name, ".")
        simple_iface = iface_name
        if typeof(last_dot_iface) == "int" and last_dot_iface >= 0 then simple_iface = s.substr(iface_name, last_dot_iface + 1, len(iface_name) - last_dot_iface - 1) end if
        if simple_iface == ty_raw then
          if unique_iface != "" then unique_iface = "" break end if
          unique_iface = iface_name
        end if
      end for
      if unique_iface != "" then ty_q = unique_iface is_interface = true end if
    end if
  end if
  sid = _state_struct_id_get(state, ty_q, 0)
  if native_semantics.active(state) and (sid != 0 or is_interface or _state_enum_id_get(state, ty_q, -1) >= 0) then
    state = emit_native_semantic_call(state, "is:" + ty_q, [expr.expr], expr)
    if neg then state.asm = a.xor_r64_imm8(state.asm, "rax", 8) end if
    return state
  end if
  if sid != 0 or is_interface then
    accepted_ids = []
    if is_interface then
      implementers = _named_array_get(state.interface_implementers, ty_q)
      if typeof(implementers) == "array" and len(implementers) > 0 then
        for ii = 0 to len(implementers) - 1
          impl_id = _state_struct_id_get(state, implementers[ii], 0)
          if impl_id != 0 then accepted_ids = accepted_ids + [impl_id] end if
        end for
      end if
    else
      accepted_ids = [sid]
      if typeof(state.class_ancestors) == "array" and len(state.class_ancestors) > 0 then
        for ci = 0 to len(state.class_ancestors) - 1
          class_entry = state.class_ancestors[ci]
          if typeof(class_entry) == "array" and len(class_entry) >= 2 and _oop_arr_has(class_entry[1], ty_q) then
            child_id = _state_struct_id_get(state, class_entry[0], 0)
            if child_id != 0 then accepted_ids = accepted_ids + [child_id] end if
          end if
        end for
      end if
    end if
    state = cg_emit_expr(state, expr.expr)
    fid_s = _next_lid(state)
    l_false_s = "is_s_false_" + fid_s
    l_true_s = "is_s_true_" + fid_s
    l_done_s = "is_s_done_" + fid_s
    l_typeok_s = "is_s_typeok_" + fid_s

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_false_s)

    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    l_struct_inst_s = "is_type_struct_inst_" + fid_s
    l_struct_sid_s = "is_type_struct_sid_" + fid_s
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCT)
    state.asm = a.jcc(state.asm, "e", l_struct_inst_s)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCTTYPE)
    state.asm = a.jcc(state.asm, "ne", l_false_s)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 8)
    state.asm = a.jmp(state.asm, l_struct_sid_s)

    state.asm = a.mark(state.asm, l_struct_inst_s)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)

    state.asm = a.mark(state.asm, l_struct_sid_s)
    if len(accepted_ids) > 0 then
      for ai = 0 to len(accepted_ids) - 1
        state = native_semantics.type_cmp(state, "edx", "struct", accepted_ids[ai])
        state.asm = a.jcc(state.asm, "e", l_true_s)
      end for
    end if
    dynamic_dispatch = dynamic_dispatch_enabled(state)
    if dynamic_dispatch then
      state.asm = a.cmp_r32_imm(state.asm, "edx", shared_runtime.DYNAMIC_TYPE_FIRST)
      state.asm = a.jcc(state.asm, "b", l_false_s)
      state.asm = a.cmp_r32_imm(state.asm, "edx", shared_runtime.DYNAMIC_TYPE_LIMIT)
      state.asm = a.jcc(state.asm, "ae", l_false_s)
      receiver_slot = core.alloc_expr_temps(state, 8)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", receiver_slot, "rax")
      state = shared_runtime.emit_dynamic_lookup(state, "s:is:" + ty_q, "rdx")
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "e", l_false_s)
      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", receiver_slot)
      state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
      state.asm = a.call_rax(state.asm)
      state.asm = a.jmp(state.asm, l_done_s)
    else
      state.asm = a.jmp(state.asm, l_false_s)
    end if

    state.asm = a.mark(state.asm, l_true_s)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.jmp(state.asm, l_done_s)

    state.asm = a.mark(state.asm, l_false_s)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.mark(state.asm, l_done_s)
    if dynamic_dispatch then state = core.free_expr_temps(state, 8) end if

    if neg then
      state.asm = a.xor_r64_imm8(state.asm, "rax", 8)
    end if
    return state
  end if

  eid = _state_enum_id_get(state, ty_q, -1)
  if eid >= 0 then
    state = cg_emit_expr(state, expr.expr)
    fid_e = _next_lid(state)
    l_false_e = "is_e_false_" + fid_e
    l_true_e = "is_e_true_" + fid_e
    l_done_e = "is_e_done_" + fid_e

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_ENUM)
    state.asm = a.jcc(state.asm, "ne", l_false_e)

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.shr_r64_imm8(state.asm, "r10", 3)
    state.asm = a.and_r64_imm(state.asm, "r10", 0xFFFF)
    state = native_semantics.type_cmp(state, "r10", "enum", eid, ty_q, 64)
    state.asm = a.jcc(state.asm, "e", l_true_e)
    state.asm = a.jmp(state.asm, l_false_e)

    state.asm = a.mark(state.asm, l_true_e)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.jmp(state.asm, l_done_e)

    state.asm = a.mark(state.asm, l_false_e)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.mark(state.asm, l_done_e)

    if neg then
      state.asm = a.xor_r64_imm8(state.asm, "rax", 8)
    end if
    return state
  end if

  // Value-enum check: `x is VEnum` means x equals one of VEnum.<member> values.
  vem = _named_array_get(state.value_enum_values, ty_q)
  if typeof(vem) == "array" and len(vem) > 0 then
    state = cg_emit_expr(state, expr.expr)
    off_v = core.alloc_expr_temps(state, 8)
    state.asm = a.mov_rsp_disp32_rax(state.asm, off_v)
    fid_v = _next_lid(state)
    l_true_v = "is_ve_true_" + fid_v
    l_false_v = "is_ve_false_" + fid_v
    l_done_v = "is_ve_done_" + fid_v

    for vi_v = 0 to len(vem) - 1
      it_v = vem[vi_v]
      vn_v = ""
      if typeof(it_v) == "struct" then
        vn_v = _coerce_name(it_v.key)
      else
        if typeof(it_v) == "array" and len(it_v) >= 1 then
          vn_v = _coerce_name(it_v[0])
        end if
      end if
      if vn_v == "" then continue end if
      qmem_v = ty_q + "." + vn_v
      cv_v = _resolve_const_value(state, qmem_v)

      if cv_v.ok and typeof(cv_v.value) == "bool" then
        state.asm = a.mov_r64_imm64(state.asm, "rdx", t.enc_bool(cv_v.value))
      else
        if cv_v.ok and typeof(cv_v.value) == "int" then
          state.asm = a.mov_r64_tagged_int(state.asm, "rdx", cv_v.value)
        else
          if cv_v.ok and typeof(cv_v.value) == "string" then
            lbl_ve = "cstr_ve_" + d.rdata_label_count(state.rdata)
            state.rdata = d.rdata_add_obj_string(state.rdata, lbl_ve, cv_v.value)
            state.asm = a.lea_rdx_rip(state.asm, lbl_ve)
          else
            state = scope.emit_load_var_scoped(state, qmem_v)
            state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
          end if
        end if
      end if

      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", off_v)
      state.asm = a.call(state.asm, "fn_val_eq")
      state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_bool(true))
      state.asm = a.jcc(state.asm, "e", l_true_v)
    end for

    state.asm = a.jmp(state.asm, l_false_v)
    state.asm = a.mark(state.asm, l_true_v)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.jmp(state.asm, l_done_v)
    state.asm = a.mark(state.asm, l_false_v)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.mark(state.asm, l_done_v)
    state = core.free_expr_temps(state, 8)
    if neg then
      state.asm = a.xor_r64_imm8(state.asm, "rax", 8)
    end if
    return state
  end if

  state.diagnostics = state.diagnostics +["Unknown type '" + ty_raw + "' in 'is' expression"]
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Lower emit expr var expression behavior to native x64.
/// @internal
function _emit_expr_var(state, expr)
  nm_raw = ""
  nm_try = t.ast_name(expr)
  if typeof(nm_try) == "string" then nm_raw = nm_try end if
  if nm_raw == "" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  // First-class constructor/function values follow the same namespace lookup
  // as calls. The qualifier preserves lexical locals and parameters itself.
  nm = _qualify_identifier(state, nm_raw)
  return scope.emit_load_var_scoped(state, nm)
end function

/// Lower emit expr member expression behavior to native x64.
/// @internal
function _emit_expr_member(state, expr)
  scalar_offset = opt.scalar_slot(state, expr.target, expr.name)
  if scalar_offset >= 0 then
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", scalar_offset)
    return state
  end if
  projected = _opt_project_temporary_struct(state, expr)
  if typeof(projected) != "void" then return cg_emit_expr(state, projected) end if
  mname = _coerce_name(try(expr.name))
  if mname == "" then mname = _coerce_name(try(expr.field)) end if
  tgt_m = try(expr.target)
  obj_m = try(expr.obj)
  if typeof(tgt_m) != "struct" and typeof(obj_m) == "struct" then tgt_m = obj_m end if

  base_alias_shadowed = _member_base_shadowed(state, expr)
  qmem0 = ""
  if base_alias_shadowed == false then
    qmem0 = _qname_of(state, expr)
  end if

  base_q = _expr_to_qualname(state, tgt_m)
  if base_alias_shadowed == false and base_q != "" and mname != "" then
    base_q_m = _qualify_identifier(state, base_q)
    if base_q_m == "" then base_q_m = base_q end if

    // Static struct method reference: StructName.method -> StructName.__static__.method
    smap = _state_struct_static_methods_get(state, base_q_m)
    if (typeof(smap) != "array" and typeof(smap) != "struct") or (typeof(smap) == "array" and len(smap) <= 0) then
      smap = _state_struct_static_methods_get(state, base_q)
    end if
    if (typeof(smap) == "array" and len(smap) > 0) or typeof(smap) == "struct" then
      sqfn = _method_map_get(smap, mname)
      if sqfn != "" then
        return scope.emit_load_var_scoped(state, sqfn)
      end if
    end if

    // Enum variant literal: Color.Red
    vars = _state_enum_variants_get(state, base_q_m)
    enum_base = base_q_m
    if typeof(vars) != "array" or len(vars) <= 0 then
      vars = _state_enum_variants_get(state, base_q)
      enum_base = base_q
    end if
    if typeof(vars) == "array" and len(vars) > 0 then
      for vi = 0 to len(vars) - 1
        if _coerce_name(vars[vi]) == mname then
          eid = _state_enum_id_get(state, enum_base, -1)
          if eid >= 0 then
            state = native_semantics.emit_enum(state, enum_base, eid, vi)
            return state
          end if
        end if
      end for
    end if

    // Enum variants are immediates, not global slots. Resolve them above
    // before loading any other qualified declaration through its binding.
    if qmem0 != "" then return scope.emit_load_var_scoped(state, qmem0) end if

    // Namespace-qualified function/extern/struct/enum references.
    qmem = _apply_import_alias(state, base_q + "." + mname)
    qmem_q = _qualify_identifier(state, qmem)
    cands_b = t.arr_chunk_new(4)
    cands_b = t.arr_chunk_push(cands_b, qmem)
    cands = t.arr_chunk_finish(cands_b)
    if qmem_q != "" and _arr_has_str(cands, qmem_q) == false then
      cands_b = t.arr_chunk_push(cands_b, qmem_q)
      cands = t.arr_chunk_finish(cands_b)
    end if

    for ci = 0 to len(cands) - 1
      qc = cands[ci]
      bmem = scope.cg_resolve_binding(state, qc)
      if typeof(bmem) == "struct" then
        return scope.emit_load_var_scoped(state, qc)
      end if
      if typeof(_user_function_get(state, qc)) == "struct" then
        return scope.emit_load_var_scoped(state, qc)
      end if
      if _state_struct_id_get(state, qc, 0) != 0 then
        return scope.emit_load_var_scoped(state, qc)
      end if
      if _state_enum_id_get(state, qc, -1) >= 0 then
        return scope.emit_load_var_scoped(state, qc)
      end if
      if typeof(_extern_sig_get(state, qc)) == "struct" then
        return scope.emit_load_var_scoped(state, qc)
      end if
    end for
  end if

  // Runtime member read on struct instance.
  tgt = tgt_m
  if t.ast_is_node(tgt) == false then
    tgt = try(expr.target)
    obj_rt = try(expr.obj)
    if t.ast_is_node(tgt) == false and t.ast_is_node(obj_rt) then tgt = obj_rt end if
  end if
  if native_semantics.active(state) then
    return emit_native_semantic_call(state, "get:" + mname, [tgt], expr)
  end if
  known_struct = _opt_expr_known_type(state, tgt)
  if s.startsWith(known_struct, "struct:") then
    struct_qname = s.substr(known_struct, 7, len(known_struct) - 7)
    fields_fast = _state_struct_fields_get(state, struct_qname)
    if typeof(fields_fast) == "array" and len(fields_fast) > 0 then
      for fi_fast = 0 to len(fields_fast) - 1
        if _coerce_name(fields_fast[fi_fast]) == mname then
          state.asm = a.mark(state.asm, "struct_member_fast_" + _next_lid(state))
          state = cg_emit_expr(state, tgt)
          binary_field = binary_field_layout(state, struct_qname, mname)
          if typeof(binary_field) == "array" then
            state = emit_binary_field_load(state, binary_field[0], "rax", binary_field[1])
          else
            state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 8 + fi_fast * 8)
          end if
          return state
        end if
      end for
    end if
    known_method_fast = _method_map_get(_state_struct_methods_get(state, struct_qname), mname)
    if typeof(fields_fast) == "array" and known_method_fast == "" then
      state.diagnostics = state.diagnostics + ["Struct '" + struct_qname + "' has no member '" + mname + "'"]
    end if
  end if

  state = cg_emit_expr(state, tgt)

  fid_m = _next_lid(state)
  l_ok_m = "memb_ok_" + fid_m
  l_fail_m = "memb_fail_" + fid_m
  l_done_m = "memb_done_" + fid_m

  // TAG_PTR required
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail_m)

  // OBJ_STRUCT required
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "ne", l_fail_m)

  // edx = struct_id, dispatch -> ecx field index
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  dynamic_dispatch = dynamic_dispatch_enabled(state)
  if dynamic_dispatch then
    static_member = "memb_static_" + fid_m
    missing = "memb_dynamic_missing_" + fid_m
    state.asm = a.cmp_r32_imm(state.asm, "edx", shared_runtime.DYNAMIC_TYPE_FIRST)
    state.asm = a.jcc(state.asm, "b", static_member)
    state.asm = a.cmp_r32_imm(state.asm, "edx", shared_runtime.DYNAMIC_TYPE_LIMIT)
    state.asm = a.jcc(state.asm, "ae", static_member)
    receiver_slot = core.alloc_expr_temps(state, 8)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", receiver_slot, "rax")
    state = shared_runtime.emit_dynamic_lookup(state, "s:get:" + mname, "rdx")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", missing)
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", receiver_slot)
    state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
    state.asm = a.call_rax(state.asm)
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done_m)
    state.asm = a.mark(state.asm, missing)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", receiver_slot)
    state.asm = a.jmp(state.asm, l_fail_m)
    state.asm = a.mark(state.asm, static_member)
  end if
  state = _emit_struct_field_index_dispatch(state, mname, "edx", "ecx", l_ok_m, l_fail_m, "memb_" + fid_m)

  state.asm = a.mark(state.asm, l_ok_m)
  if typeof(state.extern_abi_structs) == "array" then
    normal_binary = "memb_normal_" + fid_m
    binary_count = 0
    for each layout in state.extern_abi_structs
      binary_field = binary_field_layout(state, layout.qname, mname)
      if typeof(binary_field) == "array" then
        binary_count = binary_count + 1
        sid_binary = _state_struct_id_get(state, layout.qname, -1)
        state = native_semantics.type_cmp(state, "edx", "struct", sid_binary)
        state.asm = a.jcc(state.asm, "e", "memb_binary_" + fid_m + "_" + sid_binary)
      end if
    end for
    if binary_count > 0 then
      state.asm = a.jmp(state.asm, normal_binary)
      for each layout in state.extern_abi_structs
        binary_field = binary_field_layout(state, layout.qname, mname)
        if typeof(binary_field) == "array" then
          sid_binary = _state_struct_id_get(state, layout.qname, -1)
          state.asm = a.mark(state.asm, "memb_binary_" + fid_m + "_" + sid_binary)
          state = emit_binary_field_load(state, binary_field[0], "r11", binary_field[1])
          state.asm = a.jmp(state.asm, l_done_m)
        end if
      end for
      state.asm = a.mark(state.asm, normal_binary)
    end if
  end if
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "rcx", 8, 8)
  state.asm = a.jmp(state.asm, l_done_m)

  state.asm = a.mark(state.asm, l_fail_m)
  lid_v = _next_lid(state)
  l_not_void = "memb_not_void_" + lid_v
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "ne", l_not_void)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot access member '" + mname + "' on void")
  state = _emit_auto_errprop(state)
  state.asm = a.jmp(state.asm, l_done_m)

  state.asm = a.mark(state.asm, l_not_void)
  lid_t = _next_lid(state)
  l_is_ptr = "memb_isptr_" + lid_t
  l_is_struct = "memb_isstruct_" + lid_t

  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "e", l_is_ptr)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_MEMBER_TARGET_TYPE, "Cannot access member '" + mname + "' on non-struct value")
  state = _emit_auto_errprop(state)
  state.asm = a.jmp(state.asm, l_done_m)

  state.asm = a.mark(state.asm, l_is_ptr)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "e", l_is_struct)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_MEMBER_TARGET_TYPE, "Cannot access member '" + mname + "' on non-struct value")
  state = _emit_auto_errprop(state)
  state.asm = a.jmp(state.asm, l_done_m)

  state.asm = a.mark(state.asm, l_is_struct)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_MEMBER_NOT_FOUND, "Struct has no member '" + mname + "'")
  state = _emit_auto_errprop(state)

  state.asm = a.mark(state.asm, l_done_m)
  if dynamic_dispatch then state = core.free_expr_temps(state, 8) end if
  return state
end function

/// Lower emit expr index expression behavior to native x64.
/// @internal
function _emit_expr_index(state, expr)
  state = _validate_statically_known_index(state, expr)
  fast_plan = _opt_known_index_plan(state, expr)
  if typeof(fast_plan) == "array" and len(fast_plan) >= 3 then
    return _opt_emit_known_index(state, expr, fast_plan)
  end if

  lid_ix = _next_lid(state)
  l_arr = "idx_arr_" + lid_ix
  l_bytes = "idx_bytes_" + lid_ix
  l_str = "idx_str_" + lid_ix
  l_bad_target = "idx_bad_target_" + lid_ix
  l_oob = "idx_oob_" + lid_ix
  l_done = "idx_done_" + lid_ix

  state = cg_emit_expr(state, try(expr.target))

  vid = _next_lid(state)
  l_nvoid = "idx_nvoid_" + vid
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "ne", l_nvoid)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot index void")
  state = _emit_auto_errprop(state)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_nvoid)

  base_off = core.alloc_expr_temps(state, 8)
  need_top = 0
  if typeof(base_off) == "int" and base_off > 0 then
    if typeof(state.expr_temp_base) == "int" then
      need_top = base_off - state.expr_temp_base + 8
    else
      need_top = base_off + 8
    end if
    if typeof(state.expr_temp_top) != "int" or state.expr_temp_top < need_top then
      state.expr_temp_top = need_top
      state = core._sync_expr_temp_root_count(state)
    end if
  end if
  state.asm = a.mov_rsp_disp32_rax(state.asm, base_off)

  state = cg_emit_expr(state, try(expr.index))

  if typeof(need_top) == "int" and need_top > 0 then
    if typeof(state.expr_temp_top) != "int" or state.expr_temp_top < need_top then
      state.expr_temp_top = need_top
      state = core._sync_expr_temp_root_count(state)
    end if
  end if

  vid2 = _next_lid(state)
  l_iok = "idx_iok_" + vid2
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "ne", l_iok)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot use void as index")
  state = _emit_auto_errprop(state)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", base_off, t.enc_void(), true)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_iok)

  vid3 = _next_lid(state)
  l_int_idx = "idx_intidx_" + vid3
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_int_idx)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_INDEX_TYPE, "Index must be an int")
  state = _emit_auto_errprop(state)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", base_off, t.enc_void(), true)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_int_idx)

  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)

  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_off)

  state = core.free_expr_temps(state, 8)

  state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_bad_target)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "e", l_bad_target)

  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_arr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "e", l_arr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "e", l_str)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "e", l_bytes)
  state.asm = a.jmp(state.asm, l_bad_target)

  state.asm = a.mark(state.asm, l_arr)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  l_a_ok = "idx_a_ok_" + lid_ix
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
  state.asm = a.jcc(state.asm, "ge", l_a_ok)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.mark(state.asm, l_a_ok)
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  // A still-negative index is unsigned-above every valid length.
  state.asm = a.jcc(state.asm, "ae", l_oob)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "rcx", 8, 8)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_bytes)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  l_b_ok = "idx_b_ok_" + lid_ix
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
  state.asm = a.jcc(state.asm, "ge", l_b_ok)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.mark(state.asm, l_b_ok)
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "ae", l_oob)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.add_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.add_rax_imm8(state.asm, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_str)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  l_s_ok = "idx_s_ok_" + lid_ix
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
  state.asm = a.jcc(state.asm, "ge", l_s_ok)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.mark(state.asm, l_s_ok)
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "ae", l_oob)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.add_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.add_rax_imm8(state.asm, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
  state.asm = a.lea_r11_rip(state.asm, "obj_char_table")
  state.asm = a.shl_rax_imm8(state.asm, 4)
  state.asm = a.add_r64_r64(state.asm, "rax", "r11")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_bad_target)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_INDEX_TARGET_TYPE, "Indexing requires array, string, or bytes")
  state = _emit_auto_errprop(state)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_oob)
  state = core.emit_dbg_line(state, expr)
  state = _emit_make_error_const(state, c.ERR_INDEX_OOB, "Array index out of bounds")
  state = _emit_auto_errprop(state)

  state.asm = a.mark(state.asm, l_done)
  return state
end function

/// Lower emit expr unary expression behavior to native x64.
/// @internal
function _emit_expr_unary(state, expr)
  overloaded_u = _emit_operator_overload(state, _coerce_name(t.ast_op(expr)), [t.ast_right(expr)], expr)
  state = overloaded_u[0]
  if overloaded_u[1] then return state end if
  state = cg_emit_expr(state, t.ast_right(expr))
  if t.ast_op(expr) == "+" then
    lid_p = _next_lid(state)
    l_ok_p = "uplus_ok_" + lid_p
    l_fail_p = "uplus_fail_" + lid_p
    l_end_p = "uplus_end_" + lid_p
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_ok_p)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_ok_p)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_fail_p)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_ok_p)
    state.asm = a.mark(state.asm, l_fail_p)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_end_p)
    state.asm = a.mark(state.asm, l_ok_p)
    state.asm = a.mark(state.asm, l_end_p)
    return state
  end if
  if t.ast_op(expr) == "-" then
    lid_u = _next_lid(state)
    lid_uv = _next_lid(state)
    l_int_u = "uminus_int_" + lid_u
    l_fail_u = "uminus_fail_" + lid_u
    l_done_u = "uminus_end_" + lid_u
    l_nvoid_u = "uminus_nvoid_" + lid_uv
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_int_u)
    state = core.emit_to_double_xmm(state, 0, l_fail_u)
    state.asm = a.xorpd_xmm_xmm(state.asm, "xmm1", "xmm1")
    state.asm = a.subsd_xmm_xmm(state.asm, "xmm1", "xmm0")
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done_u)

    state.asm = a.mark(state.asm, l_int_u)
    state.asm = a.neg_rax(state.asm)
    state.asm = a.add_rax_imm8(state.asm, 2)
    state.asm = a.jmp(state.asm, l_done_u)

    state.asm = a.mark(state.asm, l_fail_u)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_nvoid_u)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply unary '-' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done_u)
    state.asm = a.mark(state.asm, l_nvoid_u)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_done_u)
    return state
  end if
  if t.ast_op(expr) == "not" then
    lid_n = _next_lid(state)
    lid_nv = _next_lid(state)
    l_false = "not_false_" + lid_n
    l_end = "not_end_" + lid_n
    l_nvoid = "not_nvoid_" + lid_nv
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_nvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply unary 'not' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_end)
    state.asm = a.mark(state.asm, l_nvoid)
    state = core.emit_jmp_if_false_rax(state, l_false)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.jmp(state.asm, l_end)
    state.asm = a.mark(state.asm, l_false)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.mark(state.asm, l_end)
    return state
  end if
  if t.ast_op(expr) == "~" then
    lid_b = _next_lid(state)
    lid_v = _next_lid(state)
    l_ok_b = "bnot_ok_" + lid_b
    l_fail_b = "bnot_fail_" + lid_b
    l_end_b = "bnot_end_" + lid_b
    l_nvoid_b = "bnot_nvoid_" + lid_v
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_ok_b)
    state.asm = a.jmp(state.asm, l_fail_b)
    state.asm = a.mark(state.asm, l_ok_b)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.xor_r64_imm(state.asm, "rax", -1)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_end_b)
    state.asm = a.mark(state.asm, l_fail_b)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_nvoid_b)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply unary '~' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_end_b)
    state.asm = a.mark(state.asm, l_nvoid_b)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_end_b)
    return state
  end if
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Lower intflow name has expression behavior to native x64.
/// @internal
function _intflow_name_has(arr, name)
  if typeof(arr) == "struct" then return t.fastmap_get(arr, name, 0) != 0 end if
  if typeof(arr) != "array" or len(arr) <= 0 then return false end if
  for i = 0 to len(arr) - 1
    if arr[i] == name then return true end if
  end for
  return false
end function

/// Lower opt const nonzero number expression behavior to native x64.
/// @internal
function _opt_const_nonzero_number(state, ex, ordered = false)
  cv = cg_expr_try_const_value(state, ex)
  if typeof(cv) != "struct" or cv.ok == false then return false end if
  tv = typeof(cv.value)
  return (tv == "int" or tv == "float") and cv.value != 0 and (ordered == false or cv.value == cv.value)
end function

/// Lower opt const nonnegative int expression behavior to native x64.
/// @internal
function _opt_const_nonnegative_int(state, ex)
  cv = cg_expr_try_const_value(state, ex)
  return typeof(cv) == "struct" and cv.ok and typeof(cv.value) == "int" and cv.value >= 0
end function

/// Lower opt expr known int expression behavior to native x64.
/// @internal
function _opt_expr_known_int(state, ex)
  if t.ast_is_node(ex) == false then return false end if
  cv = cg_expr_try_const_value(state, ex)
  if typeof(cv) == "struct" and cv.ok and typeof(cv.value) == "int" then return true end if
  k = _coerce_name(t.ast_kind(ex))
  if k == "Var" then
    nm = _coerce_name(t.ast_name(ex))
    known_by_flow = _intflow_name_has(state.known_int_names, nm)
    known_by_contract = _opt_type_base(_opt_type_fact_get(state.known_value_types, nm)) == "int"
    if known_by_flow == false and known_by_contract == false then return false end if
    b = scope.cg_resolve_binding(state, nm)
    if typeof(b) != "struct" then return false end if
    if b.kind != "local" and b.kind != "param" then return false end if
    if typeof(b.boxed) == "bool" and b.boxed then return false end if
    return true
  end if
  if k == "Unary" then
    op_u = _coerce_name(t.ast_op(ex))
    if op_u != "-" and op_u != "~" then return false end if
    return _opt_expr_known_int(state, t.ast_right(ex))
  end if
  if k == "Bin" then
    op_b = _coerce_name(t.ast_op(ex))
    left_b = t.ast_left(ex)
    right_b = t.ast_right(ex)
    operands_int = _opt_expr_known_int(state, left_b) and _opt_expr_known_int(state, right_b)
    if op_b == "+" or op_b == "-" or op_b == "*" or op_b == "&" or op_b == "|" or op_b == "^" then return operands_int end if
    if op_b == "%" then return operands_int and _opt_const_nonzero_number(state, right_b) end if
    if op_b == "<<" or op_b == ">>" then return operands_int and _opt_const_nonnegative_int(state, right_b) end if
  end if
  return false
end function

/// Lower inline expression behavior to native x64.
/// @internal
function inline _opt_type_base(type_name)
  if typeof(type_name) != "string" or type_name == "" then return "" end if
  for i = 0 to len(type_name) - 1
    if type_name[i] == ":" then return s.substr(type_name, 0, i) end if
  end for
  return type_name
end function

/// Lower opt type exact length expression behavior to native x64.
/// @internal
function _opt_type_exact_length(type_name)
  if typeof(type_name) != "string" or type_name == "" then return -1 end if
  colon = -1
  for i = 0 to len(type_name) - 1
    if type_name[i] == ":" then colon = i; break end if
  end for
  if colon < 0 then return -1 end if
  base = s.substr(type_name, 0, colon)
  if base != "array" and base != "bytes" then return -1 end if
  raw = s.substr(type_name, colon + 1, len(type_name) - colon - 1)
  value = toNumber(raw)
  if typeof(value) != "int" or value < 0 then return -1 end if
  return value
end function

/// Lower opt type fact get expression behavior to native x64.
/// @internal
function _opt_type_fact_get(items, name)
  if typeof(items) == "struct" then
    fact = t.fastmap_get(items, name, "")
    if typeof(fact) == "string" then return fact end if
    return ""
  end if
  if typeof(items) != "array" or len(items) <= 0 then return "" end if
  for i = 0 to len(items) - 1
    rec = items[i]
    if typeof(rec) == "array" and len(rec) >= 2 and rec[0] == name and typeof(rec[1]) == "string" then return rec[1] end if
  end for
  return ""
end function

/// Elide an immediately projected temporary struct with only total integer arguments. Full positional arity and absent/int contracts preserve observable evaluations and guard failures; all other constructors retain allocation.
/// @internal
function _opt_project_temporary_struct(state, member)
  call = try(member.target)
  if t.ast_kind(call) != "Call" then return void end if
  callee = try(call.callee)
  if t.ast_kind(callee) != "Var" then return void end if
  raw = _coerce_name(t.ast_name(callee))
  name = _qualify_identifier(state, raw)
  if typeof(_named_array_get(state.class_ancestors, name)) == "array" then return void end if
  binding = scope.cg_resolve_binding(state, raw)
  if typeof(binding) == "struct" and binding.kind != "global" then return void end if
  fields = _state_struct_fields_get(state, name)
  args = call.args
  if name == "error" or typeof(fields) != "array" then return void end if
  if len(fields) < 1 or len(fields) > 8 or len(args) != len(fields) then return void end if
  arg_names = try(call.arg_names)
  if typeof(arg_names) == "array" and len(arg_names) > 0 then
    for i = 0 to len(arg_names) - 1
      if typeof(arg_names[i]) == "string" and arg_names[i] != "" then return void end if
    end for
  end if
  index = -1
  for i = 0 to len(fields) - 1
    if fields[i] == member.name then index = i end if
  end for
  if index < 0 then return void end if
  contracts = _state_struct_field_types_get(state, name)
  for i = 0 to len(args) - 1
    if _opt_same_local_int_expr(state, args[i], args[i], 0) == false then return void end if
    if typeof(contracts) == "array" and i < len(contracts) then
      contract = contracts[i]
      if typeof(contract) == "array" and len(contract) >= 1 then
        ty = contract[0]
        if typeof(ty) == "string" and ty != "" and ty != "int" then return void end if
      end if
    end if
  end for
  return args[index]
end function

/// Compare bounded, pure local integer trees without allocating analysis maps.
/// Calls, heap reads, captures and potentially failing operations are excluded.
/// @internal
function _opt_same_local_int_expr(state, left, right, depth)
  if depth > 3 then return false end if
  kind = t.ast_kind(left)
  if kind != t.ast_kind(right) then return false end if
  if kind == "Var" then return t.ast_name(left) == t.ast_name(right) and _opt_expr_known_int(state, left) end if
  if kind == "Num" then
    left_value = t.ast_value(left)
    right_value = t.ast_value(right)
    return typeof(left_value) == "int" and typeof(right_value) == "int" and left_value == right_value
  end if
  if kind == "Bin" then
    op = t.ast_op(left)
    if op != "+" and op != "-" and op != "*" and op != "&" and op != "|" and op != "^" then return false end if
    return op == t.ast_op(right) and _opt_same_local_int_expr(state, t.ast_left(left), t.ast_left(right), depth + 1) and _opt_same_local_int_expr(state, t.ast_right(left), t.ast_right(right), depth + 1)
  end if
  return false
end function

/// Resolve a signature type in its declaration's namespace, including calls
/// and inline expansions emitted in a different package.
/// @internal
function _operator_declared_type_fact(state, raw_type, owner_qname, node)
  if typeof(raw_type) != "string" or raw_type == "" then return "" end if
  raw = s.trim(raw_type)
  lowered = s.toLowerAscii(raw)
  if lowered == "integer" then lowered = "int" end if
  if lowered == "boolean" then lowered = "bool" end if
  if lowered == "str" then lowered = "string" end if
  if lowered == "int" or lowered == "float" or lowered == "bool" or lowered == "string" or lowered == "array" or lowered == "bytes" or lowered == "function" or lowered == "thread" or lowered == "error" or lowered == "void" then
    return lowered
  end if
  aliased = _apply_import_alias(state, raw)
  candidates = []
  if s.contains(aliased, ".") == false then
    owner_leaf = owner_qname
    owner_dot = s.lastIndexOf(owner_qname, ".")
    if owner_dot >= 0 then owner_leaf = s.substr(owner_qname, owner_dot + 1, len(owner_qname) - owner_dot - 1) end if
    if owner_qname != "" and owner_leaf == aliased then candidates = candidates + [owner_qname] end if
    if owner_dot >= 0 then candidates = candidates + [s.substr(owner_qname, 0, owner_dot + 1) + aliased] end if

    // Caller bindings cannot change the identity of a callee's declared type.
    fn_name = _coerce_name(try(node.name))
    fn_dot = s.lastIndexOf(fn_name, ".")
    if fn_dot >= 0 then
      prefix = s.substr(fn_name, 0, fn_dot)
      if s.endsWith(prefix, ".__static__") then prefix = s.substr(prefix, 0, len(prefix) - 11) end if
      if typeof(_state_struct_fields_get(state, prefix)) == "array" then
        prefix_dot = s.lastIndexOf(prefix, ".")
        if prefix_dot >= 0 then prefix = s.substr(prefix, 0, prefix_dot) else prefix = "" end if
      end if
      if prefix != "" then candidates = candidates + [prefix + "." + aliased] end if
    end if
    fn_file = _coerce_name(try(node._filename))
    file_prefix = _strpair_get(state.file_prefix_map, fn_file)
    if file_prefix != "" then candidates = candidates + [file_prefix + aliased] end if
    if fn_name == "" then candidates = candidates + [_qualify_identifier(state, aliased)] end if
  end if
  candidates = candidates + [aliased]
  for each candidate in candidates
    if typeof(_state_struct_fields_get(state, candidate)) == "array" then return "struct:" + candidate end if
  end for
  suffix_hits = _pool_collect_suffix(state.struct_fields, "", "." + aliased, [])
  if typeof(suffix_hits) == "array" and len(suffix_hits) == 1 then return "struct:" + suffix_hits[0] end if
  return ""
end function

/// Resolve a statically typed struct operator from precomputed flow facts.
/// @internal
function _resolve_operator_overload_facts(state, op_symbol, facts, node, strict)
  if state.operator_overloads_present == false then return [false, "", ""] end if
  method_base = ml.operator_method_name(op_symbol, len(facts))
  if method_base == "" or len(facts) <= 0 then return [false, "", ""] end if
  left_fact = facts[0]
  if s.startsWith(left_fact, "struct:") == false then return [false, "", ""] end if
  owner_qname = s.substr(left_fact, 7, len(left_fact) - 7)
  method_map = _state_struct_static_methods_get(state, owner_qname)
  candidate_names = []
  direct_qfn = _method_map_get(method_map, method_base)
  if direct_qfn != "" then candidate_names = candidate_names + [direct_qfn] end if
  overload_index = 0
  while true
    candidate_qfn = _method_map_get(method_map, method_base + "__overload_" + overload_index)
    if candidate_qfn == "" then break end if
    candidate_names = candidate_names + [candidate_qfn]
    overload_index = overload_index + 1
  end while
  if len(candidate_names) <= 0 then return [false, "", ""] end if

  selected_qfn = ""
  selected_result = ""
  match_count = 0
  for candidate_i = 0 to len(candidate_names) - 1
    candidate_qfn2 = candidate_names[candidate_i]
    candidate_fn = _user_function_get(state, candidate_qfn2)
    if typeof(candidate_fn) != "struct" or typeof(candidate_fn.param_types) != "array" or len(candidate_fn.param_types) != len(facts) then continue end if
    compatible = true
    for operand_i = 0 to len(facts) - 1
      expected_fact = _operator_declared_type_fact(state, candidate_fn.param_types[operand_i], owner_qname, candidate_fn)
      actual_fact = facts[operand_i]
      if actual_fact == "" or expected_fact == "" or _opt_type_base(actual_fact) != _opt_type_base(expected_fact) or (s.startsWith(expected_fact, "struct:") and actual_fact != expected_fact) then
        compatible = false
        break
      end if
    end for
    if compatible then
      match_count = match_count + 1
      selected_qfn = candidate_qfn2
      selected_result = _operator_declared_type_fact(state, candidate_fn.return_type, owner_qname, candidate_fn)
    end if
  end for
  if match_count == 1 then return [true, selected_qfn, selected_result] end if
  if strict then
    fact_text = s.join(facts, ", ")
    if match_count > 1 then
      state.diagnostics = state.diagnostics + ["Operator '" + op_symbol + "' is ambiguous for operand types (" + fact_text + ")"]
    else
      state.diagnostics = state.diagnostics + ["No operator '" + op_symbol + "' overload matches operand types (" + fact_text + ")"]
    end if
  end if
  return [true, "", ""]
end function

/// Resolve an operator using the emission-time facts for its operand ASTs.
/// @internal
function _resolve_operator_overload(state, op_symbol, operands, node, strict)
  if state.operator_overloads_present == false then return [false, "", ""] end if
  facts = array(len(operands), "")
  if len(operands) > 0 then
    for fact_i = 0 to len(operands) - 1 facts[fact_i] = _opt_expr_known_type(state, operands[fact_i]) end for
  end if
  return _resolve_operator_overload_facts(state, op_symbol, facts, node, strict)
end function

/// Emit a resolved operator through the ordinary direct-call/inlining path.
/// @internal
function _emit_operator_overload(state, op_symbol, operands, node)
  resolution = _resolve_operator_overload(state, op_symbol, operands, node, true)
  if resolution[0] == false then return [state, false] end if
  if resolution[1] == "" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if
  operator_call = ml.Call("Call", ml.Var("Var", resolution[1], t.ast_pos(node), t.ast_filename(node)), operands, [], t.ast_pos(node), t.ast_filename(node))
  state = cg_emit_expr(state, operator_call)
  return [state, true]
end function

/// Identify a builtin without callable/name rebinding. Function-wide analysis
/// runs before local bindings exist, so consult its owning function as well.
/// @internal
function _opt_builtin_name_is_direct(state, name)
  owner = state.typeflow_function
  if typeof(owner) == "struct" then
    if _arr_has_str(try(owner._ml_locals), name) or _arr_has_str(try(owner._ml_captures), name) or _arr_has_str(try(owner.params), name) then return false end if
  end if
  binding = scope.resolve_binding(state, name)
  if typeof(binding) == "struct" and binding.kind != "global" then return false end if
  if _qualify_identifier(state, name) != name then return false end if
  if typeof(state.user_function_index) == "struct" then
    if t.fastmap_has(state.user_function_index, name) then return false end if
  else if typeof(_user_function_get(state, name)) == "struct" then
    return false
  end if
  if typeof(_extern_sig_get(state, name)) == "struct" then return false end if
  if typeof(_state_struct_fields_get(state, name)) == "array" then return false end if
  if _state_enum_id_get(state, name, -1) >= 0 then return false end if
  return true
end function

/// Return a direct toFloat operand without treating captured errors as numbers.
/// @internal
function _opt_builtin_tofloat_arg(state, ex)
  if typeof(state.errprop_suppression) == "int" and state.errprop_suppression != 0 then return 0 end if
  if t.ast_kind(ex) != "Call" then return 0 end if
  callee = try(ex.callee)
  if t.ast_kind(callee) != "Var" or _coerce_name(t.ast_name(callee)) != "toFloat" then return 0 end if
  args = try(ex.args)
  if typeof(args) != "array" or len(args) != 1 then return 0 end if
  names = try(ex.arg_names)
  if typeof(names) == "array" then
    for each name in names if typeof(name) == "string" then return 0 end if end for
  end if
  if _opt_builtin_name_is_direct(state, "toFloat") == false then return 0 end if
  return args[0]
end function

/// Limit new builtin facts to numeric leaves and primitive arithmetic.
/// @internal
function _opt_numeric_arg_is_pure(state, ex, known = void)
  kind = t.ast_kind(ex)
  if kind == "Num" then
    value_type = typeof(t.ast_value(ex))
    return value_type == "int" or value_type == "float"
  end if
  if kind == "Var" then
    fact = ""
    if typeof(known) == "void" then fact = _opt_expr_known_type(state, ex, true) else fact = _opt_type_fact_get(known, _coerce_name(t.ast_name(ex))) end if
    base = _opt_type_base(fact)
    return base == "int" or base == "float" or base == "number"
  end if
  op = _coerce_name(t.ast_op(ex))
  if kind == "Unary" and (op == "-" or op == "~") then return _opt_numeric_arg_is_pure(state, t.ast_right(ex), known) end if
  // Fallible division/modulo needs a separate non-zero, ordered proof.
  // Keep this new builtin fact limited to total primitive arithmetic.
  if kind == "Bin" and (op == "+" or op == "-" or op == "*" or op == "&" or op == "|" or op == "^" or op == "<<" or op == ">>") then
    return _opt_numeric_arg_is_pure(state, t.ast_left(ex), known) and _opt_numeric_arg_is_pure(state, t.ast_right(ex), known)
  end if
  return false
end function

/// Lower opt expr known type expression behavior to native x64.
/// @internal
function _opt_expr_known_type(state, ex, extended = false)
  if t.ast_is_node(ex) == false then return "" end if
  k = _coerce_name(t.ast_kind(ex))
  if k == "Num" then
    if typeof(t.ast_value(ex)) == "int" then return "int" end if
    if typeof(t.ast_value(ex)) == "float" then return "float" end if
    return ""
  end if
  if k == "Bool" then return "bool" end if
  if k == "Str" then return "string" end if
  if k == "ArrayLit" then
    items = try(ex.items)
    if typeof(items) != "array" then items = [] end if
    return "array:" + len(items)
  end if
  if k == "Var" then
    nm = _coerce_name(t.ast_name(ex))
    facts = state.known_value_types
    if extended then facts = state.known_numeric_value_types end if
    fact = _opt_type_fact_get(facts, nm)
    if fact == "" then return "" end if
    b = scope.cg_resolve_binding(state, nm)
    if typeof(b) != "struct" then return "" end if
    if b.kind != "local" and b.kind != "param" then return "" end if
    if typeof(b.boxed) == "bool" and b.boxed then return "" end if
    return fact
  end if
  if k == "IsType" then return "bool" end if
  if k == "Unary" then
    op_u = _coerce_name(t.ast_op(ex))
    // Reuse full operand facts for overload resolution and builtin inference.
    // Walking both paths recursively doubles work at every nesting level
    // whenever any imported module declares an operator.
    right_fact_u = _opt_expr_known_type(state, t.ast_right(ex), extended)
    overload_u = _resolve_operator_overload_facts(state, op_u, [right_fact_u], ex, false)
    if overload_u[0] and overload_u[1] != "" then
      overload_base_u = _opt_type_base(overload_u[2])
      if extended and (overload_base_u == "int" or overload_base_u == "float" or overload_base_u == "number") then return "" end if
      return overload_u[2]
    end if
    rb = _opt_type_base(right_fact_u)
    if op_u == "not" and rb != "" then return "bool" end if
    if op_u == "~" and rb == "int" then return "int" end if
    if op_u == "-" and rb == "int" then return "int" end if
    if op_u == "-" and (rb == "float" or rb == "number") then return "number" end if
    return ""
  end if
  if k == "Bin" then
    op_b = _coerce_name(t.ast_op(ex))
    // Preserve qualified struct facts for exact overload selection; reduce
    // them to representation base types only for builtin inference below.
    left_fact_b = _opt_expr_known_type(state, t.ast_left(ex), extended)
    right_fact_b = _opt_expr_known_type(state, t.ast_right(ex), extended)
    overload_b = _resolve_operator_overload_facts(state, op_b, [left_fact_b, right_fact_b], ex, false)
    if overload_b[0] and overload_b[1] != "" then
      overload_base_b = _opt_type_base(overload_b[2])
      if extended and (overload_base_b == "int" or overload_base_b == "float" or overload_base_b == "number") then return "" end if
      return overload_b[2]
    end if
    lb = _opt_type_base(left_fact_b)
    rb2 = _opt_type_base(right_fact_b)
    if op_b == "==" or op_b == "!=" then return "bool" end if
    numeric_l_cmp = lb == "int" or lb == "float" or lb == "number"
    numeric_r_cmp = rb2 == "int" or rb2 == "float" or rb2 == "number"
    if (op_b == "<" or op_b == "<=" or op_b == ">" or op_b == ">=") and numeric_l_cmp and numeric_r_cmp then return "bool" end if
    if (op_b == "and" or op_b == "or") and lb != "" and rb2 != "" then return "bool" end if
    right_b = t.ast_right(ex)
    if (op_b == "&" or op_b == "|" or op_b == "^") and lb == "int" and rb2 == "int" then return "int" end if
    if (op_b == "<<" or op_b == ">>") and lb == "int" and rb2 == "int" and _opt_const_nonnegative_int(state, right_b) then return "int" end if
    if (op_b == "+" or op_b == "-" or op_b == "*") and lb == "int" and rb2 == "int" then return "int" end if
    if op_b == "%" and lb == "int" and rb2 == "int" and _opt_const_nonzero_number(state, right_b, extended) then return "int" end if
    if op_b == "div" and lb == "int" and rb2 == "int" and _opt_const_nonzero_number(state, right_b, extended) then return "int" end if
    numeric_l = lb == "int" or lb == "float" or lb == "number"
    numeric_r = rb2 == "int" or rb2 == "float" or rb2 == "number"
    if (op_b == "+" or op_b == "-" or op_b == "*") and numeric_l and numeric_r then return "number" end if
    if (op_b == "/" or op_b == "%") and numeric_l and numeric_r and _opt_const_nonzero_number(state, right_b, extended) then return "number" end if
    if extended then
      // Candidate only: direct numeric lowering must still reject number?.
      // Only complete runtime tag guards may admit its actual numeric value.
      if op_b == "/" and numeric_l and numeric_r then return "number?" end if
      if (op_b == "+" or op_b == "-" or op_b == "*") and (lb == "number?" or rb2 == "number?") and (numeric_l or lb == "number?") and (numeric_r or rb2 == "number?") then return "number?" end if
    end if
    return ""
  end if
  if k == "Index" then
    target_type = _opt_expr_known_type(state, try(ex.target), extended)
    tb = _opt_type_base(target_type)
    exact_len = _opt_type_exact_length(target_type)
    index_cv = cg_expr_try_const_value(state, try(ex.index))
    if tb == "bytes" and exact_len >= 0 and typeof(index_cv) == "struct" and index_cv.ok and typeof(index_cv.value) == "int" and index_cv.value >= 0 - exact_len and index_cv.value < exact_len then return "int" end if
    index_base = _opt_type_base(_opt_expr_known_type(state, try(ex.index), extended))
    // Specialized indexing propagates target and bounds errors. Its normal
    // continuation has a stable result type even when bytes(...) still needs
    // a runtime target guard.
    if (tb == "bytes" or tb == "bytes?") and index_base == "int" then return "int" end if
    if tb == "string" and index_base == "int" then return "string" end if
  end if
  if k == "Call" then
    callee = try(ex.callee)
    float_arg = 0
    if extended then float_arg = _opt_builtin_tofloat_arg(state, ex) end if
    if t.ast_is_node(float_arg) and _opt_numeric_arg_is_pure(state, float_arg) then
      arg_type = _opt_type_base(_opt_expr_known_type(state, float_arg, extended))
      if arg_type == "int" or arg_type == "float" or arg_type == "number" then return "float" end if
    end if
    fn_qname = _opt_static_user_fn(state, callee)
    if fn_qname != "" then
      declared_fn = _user_function_get(state, fn_qname)
      if typeof(declared_fn) == "struct" and (typeof(try(declared_fn.return_optional)) != "bool" or declared_fn.return_optional == false) then
        declared_result = _operator_declared_type_fact(state, try(declared_fn.return_type), "", declared_fn)
        if declared_result != "" then
          // An annotation does not cover implicit void fallthrough or a
          // callee whose typeof resolves in another namespace.
          declared_base = _opt_type_base(declared_result)
          if extended and (declared_base == "int" or declared_base == "float" or declared_base == "number") then return "" end if
          return declared_result
        end if
      end if
    end if
    // A callable local/parameter may return any struct, even when its source
    // name matches a constructor. Do not infer that constructor's field layout.
    if _member_base_shadowed(state, callee) then return "" end if
    constructor_qname = _expr_to_qualname(state, callee)
    if _state_struct_id_get(state, constructor_qname, 0) != 0 then return "struct:" + constructor_qname end if
  end if
  return ""
end function

/// Lower opt type query can elide evaluation expression behavior to native x64.
/// @internal
function _opt_type_query_can_elide_evaluation(ex)
  if t.ast_is_node(ex) == false then return false end if
  k = _coerce_name(t.ast_kind(ex))
  return k == "Num" or k == "Bool" or k == "Str" or k == "Var"
end function

/// Lower opt known index plan expression behavior to native x64.
/// @internal
function _opt_known_index_plan(state, ex)
  if typeof(ex) != "struct" then return [] end if
  target = try(ex.target)
  index = try(ex.index)
  if t.ast_kind(target) != "Var" then return [] end if
  fact = _opt_expr_known_type(state, target)
  kind = _opt_type_base(fact)
  if kind == "bytes?" then kind = "bytes_checked" end if
  if kind != "array" and kind != "bytes" and kind != "bytes_checked" and kind != "string" then return [] end if
  if _opt_type_base(_opt_expr_known_type(state, index)) != "int" then return [] end if
  target_binding = scope.cg_resolve_binding(state, _coerce_name(t.ast_name(target)))
  if typeof(target_binding) != "struct" then return [] end if
  base_slot = -1
  bounds_proven = false
  if t.ast_kind(index) == "Var" then
    index_binding = scope.cg_resolve_binding(state, _coerce_name(t.ast_name(index)))
    if typeof(index_binding) == "struct" and typeof(state.loop_index_fast_stack) == "array" and len(state.loop_index_fast_stack) > 0 then
      li = len(state.loop_index_fast_stack) - 1
      while li >= 0
        loop_rec = state.loop_index_fast_stack[li]
        if typeof(loop_rec) == "array" and len(loop_rec) >= 2 and loop_rec[0] == index_binding.id then
          targets = loop_rec[1]
          if typeof(targets) == "array" and len(targets) > 0 then
            for ti = 0 to len(targets) - 1
              spec = targets[ti]
              if typeof(spec) == "array" and len(spec) >= 4 and spec[0] == target_binding.id and spec[1] == kind then
                base_slot = spec[2]
                bounds_proven = spec[3]
                return [kind, base_slot, bounds_proven]
              end if
            end for
          end if
        end if
        li = li - 1
      end while
    end if
  end if
  exact_len = _opt_type_exact_length(fact)
  cv = cg_expr_try_const_value(state, index)
  if exact_len >= 0 and cv.ok and typeof(cv.value) == "int" then
    // Negative indices still require runtime length-based normalization.
    if cv.value >= 0 and cv.value < exact_len then bounds_proven = true end if
  end if
  return [kind, base_slot, bounds_proven]
end function

/// Diagnose index failures that local type and length facts prove in advance.
/// Unknown values retain the normal catchable runtime checks.
/// @internal
function _validate_statically_known_index(state, ex)
  if typeof(ex) != "struct" then return state end if
  target = try(ex.target)
  index = try(ex.index)
  target_fact = _opt_expr_known_type(state, target, false)
  target_kind = _opt_type_base(target_fact)
  indexable = target_kind == "array" or target_kind == "bytes" or target_kind == "bytes?" or target_kind == "string"
  if not indexable then return state end if
  index_kind = _opt_type_base(_opt_expr_known_type(state, index, false))
  if index_kind != "" and index_kind != "int" then
    state.diagnostics = state.diagnostics + ["Index must be an int; statically known type is '" + index_kind + "'"]
    return state
  end if
  exact_len = _opt_type_exact_length(target_fact)
  cv = cg_expr_try_const_value(state, index)
  if exact_len >= 0 and typeof(cv) == "struct" and cv.ok and typeof(cv.value) == "int" then
    if cv.value < 0 - exact_len or cv.value >= exact_len then
      state.diagnostics = state.diagnostics + ["Index " + cv.value + " is out of bounds for statically known length " + exact_len]
    end if
  end if
  return state
end function

/// Lower opt emit known index expression behavior to native x64.
/// @internal
function _opt_emit_known_index(state, expr, plan)
  kind = plan[0]
  base_slot = plan[1]
  bounds_proven = plan[2]
  lid = _next_lid(state)
  l_oob = "idx_fast_oob_" + lid
  l_bad_target = "idx_fast_bad_target_" + lid
  l_done = "idx_fast_done_" + lid
  state.asm = a.mark(state.asm, "idx_fast_" + kind + "_" + lid)
  if bounds_proven then
    state.asm = a.mark(state.asm, "idx_fast_bounds_elided_" + lid)
  end if
  spill = -1
  if typeof(base_slot) == "int" and base_slot >= 0 then
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_slot)
  else
    state = cg_emit_expr(state, try(expr.target))
    spill = core.alloc_expr_temps(state, 8)
    state.asm = a.mov_rsp_disp32_rax(state.asm, spill)
  end if
  state = cg_emit_expr(state, try(expr.index))
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  if spill >= 0 then
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", spill)
    state = core.free_expr_temps(state, 8)
  end if
  if kind == "bytes_checked" then
    // The constructor fact is conditional on normal completion. Validate the
    // tagged object before selecting the compact byte-buffer layout.
    state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_bad_target)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_bad_target)
  end if
  if bounds_proven == false then
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
    l_nonnegative = "idx_fast_nonnegative_" + lid
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
    state.asm = a.jcc(state.asm, "ge", l_nonnegative)
    state.asm = a.add_r64_r64(state.asm, "rcx", "rdx")
    state.asm = a.mark(state.asm, l_nonnegative)
    state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
    // A remaining negative index compares above every valid length.
    state.asm = a.jcc(state.asm, "ae", l_oob)
  end if
  if kind == "array" then
    state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "rcx", 8, 8)
  else
    if kind == "bytes" or kind == "bytes_checked" then
      state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r11", "rcx", 1, 8)
      state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    else
      state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r11", "rcx", 1, 8)
      state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
      state.asm = a.lea_r11_rip(state.asm, "obj_char_table")
      state.asm = a.shl_rax_imm8(state.asm, 4)
      state.asm = a.add_r64_r64(state.asm, "rax", "r11")
    end if
  end if
  if bounds_proven == false or kind == "bytes_checked" then
    state.asm = a.jmp(state.asm, l_done)
  end if
  if kind == "bytes_checked" then
    state.asm = a.mark(state.asm, l_bad_target)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_INDEX_TARGET_TYPE, "Indexing requires array, string, or bytes")
    state = _emit_auto_errprop(state)
  end if
  if bounds_proven == false then
    state.asm = a.mark(state.asm, l_oob)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_INDEX_OOB, "Array index out of bounds")
    state = _emit_auto_errprop(state)
  end if
  if bounds_proven == false or kind == "bytes_checked" then state.asm = a.mark(state.asm, l_done) end if
  return state
end function

/// Return log2(value), or -1 when value is not a positive power of two.
/// @internal
function _positive_power_of_two_shift(value)
  if typeof(value) != "int" or value <= 0 then return -1 end if
  shift = 0
  probe = value
  while probe > 1
    if (probe & 1) != 0 then return -1 end if
    probe = probe >> 1
    shift = shift + 1
  end while
  return shift
end function

/// Lower emit known int binop expression behavior to native x64.
/// @internal
function _emit_known_int_binop(state, op, lhs_ok, lhs_const, rhs_ok, rhs_const)
  // Operands in r10/r11 are proven tagged integers. Every specialization must
  // preserve the generic path's wraparound and void/error behavior.
  // Tagged add/sub immediates must fit the sign-extended x64 imm32 encoding.
  if op == "+" then
    if rhs_ok and rhs_const >= -268435456 and rhs_const < 268435456 then
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      tagged_delta = rhs_const * 8
      if tagged_delta != 0 then state.asm = a.add_r64_imm(state.asm, "rax", tagged_delta) end if
    else
      if lhs_ok and lhs_const >= -268435456 and lhs_const < 268435456 then
        state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
        tagged_delta = lhs_const * 8
        if tagged_delta != 0 then state.asm = a.add_r64_imm(state.asm, "rax", tagged_delta) end if
      else
        // Each encoded operand contains TAG_INT; remove one duplicate tag.
        state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
        state.asm = a.add_r64_r64(state.asm, "rax", "r11")
        state.asm = a.sub_rax_imm8(state.asm, 1)
      end if
    end if
    return state
  end if
  if op == "-" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    if rhs_ok and rhs_const >= -268435456 and rhs_const < 268435456 then
      tagged_delta = rhs_const * 8
      if tagged_delta != 0 then state.asm = a.sub_r64_imm(state.asm, "rax", tagged_delta) end if
    else
      state.asm = a.sub_r64_r64(state.asm, "rax", "r11")
      state.asm = a.add_rax_imm8(state.asm, 1)
    end if
    return state
  end if
  if op == "*" then
    const_ok = rhs_ok or lhs_ok
    const_value = 0
    value_reg = "r11"
    if rhs_ok then
      const_value = rhs_const
      value_reg = "r10"
    else
      if lhs_ok then const_value = lhs_const end if
    end if
    if const_ok and const_value == 0 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(0))
      return state
    end if
    if const_ok and const_value == 1 then
      state.asm = a.mov_r64_r64(state.asm, "rax", value_reg)
      return state
    end if
    state.asm = a.mov_r64_r64(state.asm, "rax", value_reg)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    if const_ok and const_value >= -2147483648 and const_value < 2147483648 then
      factor_shift = _positive_power_of_two_shift(const_value)
      if const_value == -1 then
        state.asm = a.neg_r64(state.asm, "rax")
      else
        if factor_shift >= 0 then
          state.asm = a.shl_rax_imm8(state.asm, factor_shift)
        else
          state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", const_value)
        end if
      end if
    else
      other_reg = "r10"
      if value_reg == "r10" then other_reg = "r11" end if
      state.asm = a.sar_r64_imm8(state.asm, other_reg, 3)
      state.asm = a.imul_r64_r64(state.asm, "rax", other_reg)
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    return state
  end if
  if op == "div" then
    // The caller proves a positive signed-61-bit constant divisor.
    if _positive_power_of_two_shift(rhs_const) < 0 then
      // Complement negative dividends before unsigned reciprocal division.
      // ceil(2^60/d) needs at most one quotient correction for n < 2^60.
      done_div = "known_div_recip_" + _next_lid(state)
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.sar_r64_imm8(state.asm, "rcx", 63)
      state.asm = a.xor_r64_r64(state.asm, "rax", "rcx")
      state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
      state.asm = a.mov_r64_imm64(state.asm, "r11", (1152921504606846975 div rhs_const) + 1)
      state.asm = a.mul_r64(state.asm, "r11")
      state.asm = a.shr_r64_imm8(state.asm, "rax", 60)
      state.asm = a.shl_r64_imm8(state.asm, "rdx", 4)
      state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
      state.asm = a.mov_r64_imm64(state.asm, "r11", rhs_const)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.imul_r64_r64(state.asm, "rdx", "r11")
      state.asm = a.cmp_r64_r64(state.asm, "rdx", "r8")
      state.asm = a.jcc(state.asm, "be", done_div)
      state.asm = a.dec_r64(state.asm, "rax")
      state.asm = a.mark(state.asm, done_div)
      state.asm = a.xor_r64_r64(state.asm, "rax", "rcx")
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      return state
    end if
    // Arithmetic shift rounds negative dividends down, matching floor div.
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    if rhs_const != 1 then
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3 + _positive_power_of_two_shift(rhs_const))
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    end if
    return state
  end if
  if op == "%" then
    if rhs_ok then
      divisor = rhs_const
      if divisor == 0 then
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
      if divisor == -1 or divisor == 1 then
        state.asm = a.mov_rax_imm64(state.asm, t.enc_int(0))
        return state
      end if
      divisor_shift = _positive_power_of_two_shift(divisor)
      if divisor <= 2147483648 and divisor_shift >= 0 then
        // For a positive power-of-two divisor this mask also implements
        // Python-style modulo for negative dividends.
        state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
        state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
        state.asm = a.and_r64_imm(state.asm, "rax", divisor - 1)
        state.asm = a.shl_rax_imm8(state.asm, 3)
        state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
        return state
      end if
    end if
    lid_m = _next_lid(state)
    l_ok_m = "known_mod_ok_" + lid_m
    dynamic_divisor_m = rhs_ok == false
    l_fail_m = ""
    l_done_m = ""
    if dynamic_divisor_m then
      l_fail_m = "known_mod_fail_" + lid_m
      l_done_m = "known_mod_done_" + lid_m
    end if
    l_divide_m = "known_mod_divide_" + lid_m
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    if rhs_ok and rhs_const >= -2147483648 and rhs_const < 2147483648 then
      state.asm = a.mov_r64_imm64(state.asm, "r11", rhs_const)
    else
      state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
      if dynamic_divisor_m then
        state.asm = a.test_r64_r64(state.asm, "r11", "r11")
        state.asm = a.jcc(state.asm, "e", l_fail_m)
        // Avoid the sole signed-idiv overflow case. Modulo by -1 is zero
        // for every MiniLang integer, including the minimum tagged value.
        state.asm = a.cmp_r64_imm(state.asm, "r11", -1)
        state.asm = a.jcc(state.asm, "ne", l_divide_m)
        state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
        state.asm = a.jmp(state.asm, l_ok_m)
        state.asm = a.mark(state.asm, l_divide_m)
      end if
    end if
    state.asm = a.cqo(state.asm)
    state.asm = a.idiv_r64(state.asm, "r11")
    state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
    state.asm = a.jcc(state.asm, "e", l_ok_m)
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.xor_r64_r64(state.asm, "rax", "r11")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ge", l_ok_m)
    state.asm = a.add_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.mark(state.asm, l_ok_m)
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    if dynamic_divisor_m then
      state.asm = a.jmp(state.asm, l_done_m)
      state.asm = a.mark(state.asm, l_fail_m)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mark(state.asm, l_done_m)
    end if
    return state
  end if
  if op == "&" or op == "|" or op == "^" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    if op == "&" then
      state.asm = a.and_r64_r64(state.asm, "rax", "r11")
    else
      if op == "|" then
        state.asm = a.or_r64_r64(state.asm, "rax", "r11")
      else
        state.asm = a.xor_r64_r64(state.asm, "rax", "r11")
        state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      end if
    end if
    return state
  end if
  if op == "<<" or op == ">>" then
    if rhs_ok then
      if rhs_const < 0 then
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      // x64 masks variable shift counts to six bits; do the same at compile time.
      shift_const = rhs_const & 63
      if shift_const != 0 then
        if op == "<<" then
          state.asm = a.shl_rax_imm8(state.asm, shift_const)
        else
          state.asm = a.sar_r64_imm8(state.asm, "rax", shift_const)
        end if
      end if
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      return state
    end if
    lid_s = _next_lid(state)
    l_fail_s = "known_shift_fail_" + lid_s
    l_done_s = "known_shift_done_" + lid_s
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
    state.asm = a.jcc(state.asm, "l", l_fail_s)
    state.asm = a.and_r64_imm(state.asm, "rcx", 63)
    if op == "<<" then
      state.asm = a.shl_r64_cl(state.asm, "rax")
    else
      state.asm = a.sar_r64_cl(state.asm, "rax")
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done_s)
    state.asm = a.mark(state.asm, l_fail_s)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_done_s)
    return state
  end if
  if op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">=" then
    cc = "e"
    if op == "!=" then cc = "ne" end if
    if op == "<" then cc = "l" end if
    if op == "<=" then cc = "le" end if
    if op == ">" then cc = "g" end if
    if op == ">=" then cc = "ge" end if
    state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
    state.asm = a.setcc_al(state.asm, cc)
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    return state
  end if
  return state
end function

/// Lower emit known float binop expression behavior to native x64.
/// @internal
function _emit_known_float_binop(state, expr)
  op = _coerce_name(t.ast_op(expr))
  supported = op == "+" or op == "-" or op == "*" or op == "/" or op == "%" or op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">="
  if supported == false then return [state, false] end if
  lhs = _opt_type_base(_opt_expr_known_type(state, t.ast_left(expr)))
  rhs = _opt_type_base(_opt_expr_known_type(state, t.ast_right(expr)))
  lhs_numeric = lhs == "int" or lhs == "float" or lhs == "number"
  rhs_numeric = rhs == "int" or rhs == "float" or rhs == "number"
  if lhs_numeric == false or rhs_numeric == false or (lhs != "float" and rhs != "float") then
    // Preserve the complete legacy pair before considering stronger facts.
    // Never combine a new peer with an opaque legacy call-return fact.
    if typeof(state.errprop_suppression) == "int" and state.errprop_suppression != 0 then return [state, false] end if
    lhs = _opt_type_base(_opt_expr_known_type(state, t.ast_left(expr), true))
    rhs = _opt_type_base(_opt_expr_known_type(state, t.ast_right(expr), true))
    lhs_numeric = lhs == "int" or lhs == "float" or lhs == "number"
    rhs_numeric = rhs == "int" or rhs == "float" or rhs == "number"
    if lhs_numeric == false or rhs_numeric == false or (lhs != "float" and rhs != "float") then return [state, false] end if
  end if

  lid = _next_lid(state)
  l_fail = "numeric_float_fail_" + lid
  l_done = "numeric_float_done_" + lid
  state.asm = a.mark(state.asm, "numeric_float_fast_" + lid)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state = core.emit_to_double_xmm(state, 0, l_fail)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state = core.emit_to_double_xmm(state, 1, l_fail)

  if op == "/" or op == "%" then
    state.asm = a.xorpd_xmm_xmm(state.asm, "xmm2", "xmm2")
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm1", "xmm2")
    state.asm = a.jcc(state.asm, "e", l_fail)
  end if

  if op == "+" then state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if op == "-" then state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if op == "*" then state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if op == "/" then state.asm = a.divsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if op == "%" then
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm3", "xmm0")
    state.asm = a.divsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm2", "xmm0", 1)
    state.asm = a.mulsd_xmm_xmm(state.asm, "xmm2", "xmm1")
    state.asm = a.subsd_xmm_xmm(state.asm, "xmm3", "xmm2")
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", "xmm3")
  end if

  is_compare = op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">="
  if is_compare then
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
    if op == "==" then
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.setcc_r8(state.asm, "p", "dl")
      state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
      state.asm = a.and_r8_r8(state.asm, "al", "dl")
    else
      if op == "!=" then
        state.asm = a.setcc_al(state.asm, "ne")
        state.asm = a.setcc_r8(state.asm, "p", "dl")
        state.asm = a.or_r8_r8(state.asm, "al", "dl")
      else
        cc = "b"
        if op == "<=" then cc = "be" end if
        if op == ">" then cc = "a" end if
        if op == ">=" then cc = "ae" end if
        state.asm = a.setcc_al(state.asm, cc)
        state.asm = a.setcc_r8(state.asm, "p", "dl")
        state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
        state.asm = a.and_r8_r8(state.asm, "al", "dl")
      end if
    end if
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done)
  else
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
  end if

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  return [state, true]
end function

/// Plan a bounded float-only tree without changing the ordinary type facts.
/// Returns [unique locals, arithmetic node count, pending right-subtree saves],
/// or 0 when the tree cannot use the guarded, call-free expression path.
/// @internal
function _float_tree_plan(state, expr, depth)
  kind = t.ast_kind(expr)
  if kind == "Num" then
    if typeof(t.ast_value(expr)) == "float" then return [[], 0, 0] end if
    return 0
  end if
  if kind == "Var" then
    if state.in_function == false then return 0 end if
    fact = _opt_type_base(_opt_expr_known_type(state, expr, true))
    if fact != "float" and fact != "number" and fact != "number?" then return 0 end if
    b = scope.cg_resolve_binding(state, _coerce_name(t.ast_name(expr)))
    if typeof(b) != "struct" then return 0 end if
    if b.kind != "local" and b.kind != "param" then return 0 end if
    if b.boxed then return 0 end if
    if typeof(b.capture_index) == "int" and b.capture_index >= 0 then return 0 end if
    return [[expr], 0, 0]
  end if
  if kind != "Bin" or depth >= 3 then return 0 end if
  op = t.ast_op(expr)
  if op != "+" and op != "-" and op != "*" then return 0 end if
  // Preserve the normal constant-folding behavior at every subtree boundary.
  folded = _opt_try_const_value(state, expr)
  if folded.ok then return 0 end if
  left = _float_tree_plan(state, t.ast_left(expr), depth + 1)
  if typeof(left) != "array" then return 0 end if
  right = _float_tree_plan(state, t.ast_right(expr), depth + 1)
  if typeof(right) != "array" then return 0 end if
  leaves = left[0]
  for each leaf in right[0]
    present = false
    for each earlier in leaves
      if t.ast_name(earlier) == t.ast_name(leaf) then present = true; break end if
    end for
    if present == false then leaves = leaves + [leaf] end if
  end for
  count = 1 + left[1] + right[1]
  if count > 7 then return 0 end if
  pending = left[2]
  right_pending = 0
  if t.ast_kind(t.ast_right(expr)) == "Bin" then right_pending = right[2] + 1 end if
  if right_pending > pending then pending = right_pending end if
  if pending > 2 then return 0 end if
  return [leaves, count, pending]
end function

/// Keep an intermediate raw only if normal materialization would remain float.
/// Exact integers restart the original pure expression before bits are lost.
/// Unordered results remain floats, just as they do in the scalar normalizer.
/// @internal
function _emit_float_tree_normalize(state, l_slow)
  lid = _next_lid(state)
  l_float = "float_tree_float_" + lid
  state.asm = a.mark(state.asm, "float_tree_normalize_" + lid)
  state.asm = a.cvttsd2si_r64_xmm(state.asm, "rax", "xmm0")
  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm1", "rax")
  state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.jcc(state.asm, "p", l_float)
  state.asm = a.jcc(state.asm, "ne", l_float)
  state = rt._emit_float_integer_range_guard(state, l_float)
  state.asm = a.jmp(state.asm, l_slow)
  state.asm = a.mark(state.asm, l_float)
  // Retain both f32 conversions and their floating-point status effects.
  // The final comparison only produced dead EFLAGS. The first comparison
  // already reports NaN and any denormal XMM0; widening f32 to f64 cannot
  // introduce a double denormal or another floating-point exception flag.
  state.asm = a.cvtsd2ss_xmm_xmm(state.asm, "xmm2", "xmm0")
  state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm3", "xmm2")
  return state
end function

/// Evaluate an accepted tree in XMM0, preserving source order and parentheses.
/// Only XMM4/5 hold pending left results. No raw value enters a stack root or
/// survives a call; ordinary leaf loads and conversions cannot allocate.
/// @internal
function _emit_float_tree_raw(state, expr, save_depth, l_slow, normalize)
  if t.ast_kind(expr) != "Bin" then
    state = cg_emit_expr(state, expr)
    return core.emit_to_double_xmm(state, 0, l_slow)
  end if
  state = _emit_float_tree_raw(state, t.ast_left(expr), save_depth, l_slow, true)
  right = t.ast_right(expr)
  if t.ast_kind(right) == "Bin" then
    saved = "xmm" + (4 + save_depth)
    state.asm = a.movapd_xmm_xmm(state.asm, saved, "xmm0")
    state = _emit_float_tree_raw(state, right, save_depth + 1, l_slow, true)
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm1", "xmm0")
    state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", saved)
  else
    state = cg_emit_expr(state, right)
    state = core.emit_to_double_xmm(state, 1, l_slow)
  end if
  op = t.ast_op(expr)
  if op == "+" then state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if op == "-" then state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if op == "*" then state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if normalize then state = _emit_float_tree_normalize(state, l_slow) end if
  return state
end function

/// Materialize once at a bounded arithmetic root, or compare its raw operands.
/// Every local leaf must be an actual float. Any leaf or intermediate miss uses
/// the existing expression path, including its integer, Error and GC behavior.
/// @internal
function _emit_float_tree(state, expr)
  op = t.ast_op(expr)
  is_compare = op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">="
  if op != "+" and op != "-" and op != "*" and is_compare == false then return [state, false] end if
  leaves = []
  if is_compare then
    left = _float_tree_plan(state, t.ast_left(expr), 0)
    if typeof(left) != "array" then return [state, false] end if
    right = _float_tree_plan(state, t.ast_right(expr), 0)
    if typeof(right) != "array" then return [state, false] end if
    count = left[1] + right[1]
    if count < 1 or count > 7 then return [state, false] end if
    pending = left[2]
    right_pending = 0
    if t.ast_kind(t.ast_right(expr)) == "Bin" then right_pending = right[2] + 1 end if
    if right_pending > pending then pending = right_pending end if
    if pending > 2 then return [state, false] end if
    leaves = left[0]
    for each leaf in right[0]
      present = false
      for each earlier in leaves
        if t.ast_name(earlier) == t.ast_name(leaf) then present = true; break end if
      end for
      if present == false then leaves = leaves + [leaf] end if
    end for
  else
    plan = _float_tree_plan(state, expr, 0)
    if typeof(plan) != "array" then return [state, false] end if
    if plan[1] < 2 then return [state, false] end if
    leaves = plan[0]
  end if
  if len(leaves) == 0 then return [state, false] end if
  lid = _next_lid(state)
  l_slow = "float_tree_slow_" + lid
  l_done = "float_tree_done_" + lid
  state.asm = a.mark(state.asm, "float_tree_guard_" + lid)
  for i = 0 to len(leaves) - 1
    l_ok = "float_tree_leaf_" + lid + "_" + i
    state = cg_emit_expr(state, leaves[i])
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_ok)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_slow)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
    state.asm = a.jcc(state.asm, "ne", l_slow)
    state.asm = a.mark(state.asm, l_ok)
  end for
  state.asm = a.mark(state.asm, "float_tree_fast_" + lid)
  state = _emit_float_tree_raw(state, expr, 0, l_slow, false)
  if is_compare then
    state.asm = a.mark(state.asm, "float_tree_compare_" + lid)
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
    if op == "==" then
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.setcc_r8(state.asm, "p", "dl")
      state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
      state.asm = a.and_r8_r8(state.asm, "al", "dl")
    else if op == "!=" then
      state.asm = a.setcc_al(state.asm, "ne")
      state.asm = a.setcc_r8(state.asm, "p", "dl")
      state.asm = a.or_r8_r8(state.asm, "al", "dl")
    else
      cc = "b"
      if op == "<=" then cc = "be" end if
      if op == ">" then cc = "a" end if
      if op == ">=" then cc = "ae" end if
      state.asm = a.setcc_al(state.asm, cc)
      state.asm = a.setcc_r8(state.asm, "p", "dl")
      state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
      state.asm = a.and_r8_r8(state.asm, "al", "dl")
    end if
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
  else
    state.asm = a.mark(state.asm, "float_tree_materialize_" + lid)
    state = core.emit_normalize_xmm0_to_value(state)
  end if
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_slow)
  // Preserve the Phase 3 optimization on a miss without re-entering this root.
  state = _emit_expr_bin(state, expr, true, false)
  state.asm = a.mark(state.asm, l_done)
  return [state, true]
end function

/// Collect bounded, call-free numeric candidates for runtime guards.
/// A number? fact permits void and is not a numeric guarantee. Every collected
/// local is checked before evaluating the guarded expression.
/// @internal
function _float_child_local_leaves(state, expr, depth)
  if depth > 2 then return 0 end if
  kind = t.ast_kind(expr)
  if kind == "Num" then
    value_type = typeof(t.ast_value(expr))
    if value_type == "int" or value_type == "float" then return [] end if
    return 0
  end if
  if kind == "Var" then
    if state.in_function == false then return 0 end if
    fact = _opt_type_base(_opt_expr_known_type(state, expr, true))
    b = scope.cg_resolve_binding(state, _coerce_name(t.ast_name(expr)))
    if fact != "int" and fact != "float" and fact != "number" and fact != "number?" then return 0 end if
    if typeof(b) != "struct" then return 0 end if
    if b.kind != "local" and b.kind != "param" then return 0 end if
    if b.boxed then return 0 end if
    if typeof(b.capture_index) == "int" and b.capture_index >= 0 then return 0 end if
    return [expr]
  end if
  if kind == "Bin" then
    op = t.ast_op(expr)
    if op != "+" and op != "-" and op != "*" then return 0 end if
    left = _float_child_local_leaves(state, t.ast_left(expr), depth + 1)
    if typeof(left) != "array" then return 0 end if
    right = _float_child_local_leaves(state, t.ast_right(expr), depth + 1)
    if typeof(right) != "array" then return 0 end if
    for each leaf in right
      present = false
      for each earlier in left
        if t.ast_name(earlier) == t.ast_name(leaf) then present = true; break end if
      end for
      if present == false then left = left + [leaf] end if
    end for
    return left
  end if
  return 0
end function

/// Elide one numeric child's box for an actual-float parent operand.
/// Deeper operands keep ordinary rooted evaluation. Raw XMM0 exists only after
/// that boundary and until parent materialization; it never crosses a call.
/// @internal
function _emit_float_parent_without_child_box(state, expr)
  parent_op = t.ast_op(expr)
  if parent_op != "+" and parent_op != "-" and parent_op != "*" then return [state, false] end if
  right_expr = t.ast_right(expr)
  rhs_is_local = false
  if t.ast_kind(right_expr) == "Num" and typeof(t.ast_value(right_expr)) == "float" then
    rhs_is_local = false
  else if t.ast_kind(right_expr) == "Var" then
    right_fact = _opt_type_base(_opt_expr_known_type(state, right_expr, true))
    if right_fact != "float" and right_fact != "number" and right_fact != "number?" then return [state, false] end if
    right_leaves = _float_child_local_leaves(state, right_expr, 0)
    if typeof(right_leaves) != "array" then return [state, false] end if
    if len(right_leaves) == 0 then return [state, false] end if
    rhs_is_local = true
  else
    return [state, false]
  end if
  child = t.ast_left(expr)
  if t.ast_kind(child) != "Bin" then return [state, false] end if
  child_op = t.ast_op(child)
  if child_op != "+" and child_op != "-" and child_op != "*" then return [state, false] end if
  leaves = _float_child_local_leaves(state, child, 0)
  if typeof(leaves) != "array" then return [state, false] end if
  if len(leaves) == 0 then return [state, false] end if
  lhs = _opt_type_base(_opt_expr_known_type(state, t.ast_left(child), true))
  rhs = _opt_type_base(_opt_expr_known_type(state, t.ast_right(child), true))
  if lhs != "int" and lhs != "float" and lhs != "number" and lhs != "number?" then return [state, false] end if
  if rhs != "int" and rhs != "float" and rhs != "number" and rhs != "number?" then return [state, false] end if
  // Integer-only and folded children have no runtime float box to remove.
  if lhs == "int" and rhs == "int" then return [state, false] end if
  folded = _opt_try_const_value(state, child)
  if folded.ok then return [state, false] end if
  lid = _next_lid(state)
  l_slow = "float_parent_nobox_slow_" + lid
  l_float = "float_parent_nobox_float_" + lid
  l_parent = "float_parent_nobox_parent_" + lid
  l_done = "float_parent_nobox_done_" + lid
  state.asm = a.mark(state.asm, "float_parent_nobox_guard_" + lid)
  if rhs_is_local then
    state.asm = a.mark(state.asm, "float_parent_nobox_rhs_guard_" + lid)
    l_rhs_ok = "float_parent_nobox_rhs_ok_" + lid
    state = cg_emit_expr(state, right_expr)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_rhs_ok)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_slow)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
    state.asm = a.jcc(state.asm, "ne", l_slow)
    state.asm = a.mark(state.asm, l_rhs_ok)
    // An actual int RHS retains the original int/int parent path. Converting
    // the child to double first could lose integer precision above 2^53.
  end if
  // Check leaf facts before either subtree is evaluated. A miss runs the
  // original expression once, retaining its exact error behavior. Calls,
  // captures and globals are excluded, so these local values cannot change.
  // This also holds under try: guards leave only total numeric +,-,* operations,
  // and every miss retains the original error-suppression scope.
  for i = 0 to len(leaves) - 1
    leaf = leaves[i]
    fact = _opt_type_base(_opt_expr_known_type(state, leaf, true))
    l_ok = "float_parent_nobox_leaf_" + lid + "_" + i
    state = cg_emit_expr(state, leaf)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    if fact == "int" then
      state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_slow)
    else
      if fact == "number" or fact == "number?" then
        state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
        state.asm = a.jcc(state.asm, "e", l_ok)
      end if
      state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
      state.asm = a.jcc(state.asm, "e", l_ok)
      state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_slow)
      state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
      state.asm = a.jcc(state.asm, "ne", l_slow)
    end if
    state.asm = a.mark(state.asm, l_ok)
  end for

  state.asm = a.mark(state.asm, "float_parent_nobox_fast_" + lid)
  if rhs_is_local then state.asm = a.mark(state.asm, "float_parent_nobox_rhs_fast_" + lid) end if
  left_tmp = core.alloc_expr_temps(state, 8)
  state = cg_emit_expr(state, t.ast_left(child))
  state.asm = a.mov_rsp_disp32_rax(state.asm, left_tmp)
  state = cg_emit_expr(state, t.ast_right(child))
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", left_tmp)
  state = core.free_expr_temps(state, 8)
  state.asm = a.mark(state.asm, "float_parent_nobox_child_" + lid)

  // A number fact admits actual int/int operands. Compute the tagged result
  // first: converting operands early would lose integer precision above 2^53.
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.and_rax_imm8(state.asm, 7)
  state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_float)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.and_rax_imm8(state.asm, 7)
  state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_float)
  state = _emit_known_int_binop(state, child_op, false, 0, false, 0)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.jmp(state.asm, l_parent)

  state.asm = a.mark(state.asm, l_float)
  // Guarded leaves and total primitive +,-,* operations prove these conversions
  // succeed. The defensive slow edges cannot repeat evaluated language effects.
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state = core.emit_to_double_xmm(state, 0, l_slow)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state = core.emit_to_double_xmm(state, 1, l_slow)
  if child_op == "+" then state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if child_op == "-" then state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if child_op == "*" then state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  state = core.emit_normalize_xmm0_for_double_consumer(state)

  state.asm = a.mark(state.asm, l_parent)
  // The local remains rooted during deeper operands. Reload after possible
  // collections; neither permitted RHS load calls or overwrites raw XMM0.
  if rhs_is_local then
    state = cg_emit_expr(state, right_expr)
  else
    state = _opt_emit_const_value(state, t.ast_value(right_expr))
  end if
  state = core.emit_to_double_xmm(state, 1, l_slow)
  if parent_op == "+" then state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if parent_op == "-" then state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  if parent_op == "*" then state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1") end if
  state.asm = a.mark(state.asm, "float_parent_nobox_materialize_" + lid)
  state = core.emit_normalize_xmm0_to_value(state)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_slow)
  state = _emit_expr_bin(state, expr, false, false)
  state.asm = a.mark(state.asm, l_done)
  return [state, true]
end function

/// Keep a fused concat limited to side-effect-free leaves. A guard miss uses
/// the ordinary two calls, including their exact conversion/error behavior.
/// @internal
function _concat_leaf_is_pure(state, expr)
  if t.ast_kind(expr) == "Str" then return true end if
  if t.ast_kind(expr) != "Var" or state.in_function == false then return false end if
  b = scope.cg_resolve_binding(state, _coerce_name(t.ast_name(expr)))
  if typeof(b) != "struct" then return false end if
  if b.kind != "local" and b.kind != "param" then return false end if
  if b.boxed then return false end if
  if typeof(b.capture_index) == "int" and b.capture_index >= 0 then return false end if
  return true
end function

/// @internal
function _pgo_inline_budget(state, name)
  cfg = state.heap_config
  if typeof(cfg) != "array" then return 4096 end if
  for each entry in cfg
    if typeof(entry) != "array" or len(entry) < 2 or entry[0] != "pgo_calls" then continue end if
    counts = entry[1]
    if typeof(counts) != "array" then return 4096 end if
    for each rec in counts
      if typeof(rec) == "array" and len(rec) >= 2 and rec[0] == name and typeof(rec[1]) == "int" and rec[1] >= 1000 then return 32768 end if
    end for
    return 1024
  end for
  return 4096
end function

/// @internal
function _emit_concat_strings(state, operands)
  // Keep every input and the result in GC-visible stack slots. The bounded
  // operand count limits code growth; a guard miss uses sequential additions.
  count = len(operands)
  temp_bytes = (count + 1) * 8
  base = core.alloc_expr_temps(state, temp_bytes)
  lid = _next_lid(state)
  slow = "concat_three_slow_" + lid
  done = "concat_three_done_" + lid
  for i = 0 to count - 1
    state = cg_emit_expr(state, operands[i])
    state.asm = a.mov_rsp_disp32_rax(state.asm, base + i * 8)
  end for

  state.asm = a.xor_r32_r32(state.asm, "r10d", "r10d")
  for i = 0 to count - 1
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + i * 8)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_r64_imm(state.asm, "rax", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", slow)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_STRING)
    state.asm = a.jcc(state.asm, "ne", slow)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 4)
    state.asm = a.test_r32_r32(state.asm, "eax", "eax")
    state.asm = a.jcc(state.asm, "e", slow)
    state.asm = a.add_r32_r32(state.asm, "r10d", "eax")
    state.asm = a.cmp_r32_imm(state.asm, "r10d", 1073741823)
    state.asm = a.jcc(state.asm, "a", slow)
  end for

  state.asm = a.mov_r32_r32(state.asm, "ecx", "r10d")
  state.asm = a.add_r32_imm(state.asm, "ecx", 9)
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_rsp_disp32_rax(state.asm, base + count * 8)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", 0, c.OBJ_STRING, false)
  state.asm = a.xor_r32_r32(state.asm, "r10d", "r10d")
  for i = 0 to count - 1
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + i * 8)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
    state.asm = a.add_r32_r32(state.asm, "r10d", "edx")
  end for
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", base + count * 8)
  state.asm = a.mov_membase_disp_r32(state.asm, "rax", 4, "r10d")

  for i = 0 to count - 1
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + count * 8)
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    if i > 0 then
      for earlier = 0 to i - 1
        state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + earlier * 8)
        state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 4)
        state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
      end for
    end if
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + i * 8)
    state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r11", 8)
    state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
    state.asm = a.call(state.asm, "fn_copy_bytes")
  end for

  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base + count * 8)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "r11", 8)
  state.asm = a.add_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)
  state.asm = a.mov_rax_r11(state.asm)
  state.asm = a.jmp(state.asm, done)

  state.asm = a.mark(state.asm, slow)
  for i = 1 to count - 1
    left_slot = base
    if i > 1 then left_slot = base + count * 8 end if
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", left_slot)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base + i * 8)
    state.asm = a.call(state.asm, "fn_add_string")
    state = _emit_auto_errprop(state)
    if i < count - 1 then
      state.asm = a.mov_rsp_disp32_rax(state.asm, base + count * 8)
    end if
  end for
  state.asm = a.mark(state.asm, done)
  state = core.free_expr_temps(state, temp_bytes)
  return state
end function

/// Lower a statically string-starting left `+` spine iteratively.
/// This preserves left-to-right semantics while avoiding deep compiler
/// recursion and repeated dynamic add dispatch for serializer-style chains.
/// @internal
function _try_emit_left_string_concat_chain(state, expr)
  if t.ast_kind(expr) != "Bin" or t.ast_op(expr) != "+" then return [state, false] end if
  count = 0
  current = expr
  while t.ast_kind(current) == "Bin" and t.ast_op(current) == "+"
    count = count + 1
    current = t.ast_left(current)
  end while
  if count < 2 or _opt_type_base(_opt_expr_known_type(state, current)) != "string" then return [state, false] end if

  rights = array(count)
  current2 = expr
  ri = count - 1
  while t.ast_kind(current2) == "Bin" and t.ast_op(current2) == "+"
    rights[ri] = t.ast_right(current2)
    ri = ri - 1
    current2 = t.ast_left(current2)
  end while

  // Preserve the cheap, short-circuiting analysis of the common three-leaf case.
  if count == 2 then
    operands = [current2, rights[0], rights[1]]
    if _concat_leaf_is_pure(state, operands[0]) and _concat_leaf_is_pure(state, operands[1]) and _concat_leaf_is_pure(state, operands[2]) then
      state = _emit_concat_strings(state, operands)
      return [state, true]
    end if
  else if count <= 7 and _concat_leaf_is_pure(state, current2) then
    // Most rejected chains contain a call or field read. Stop at the first
    // effect and do not allocate a second operand array on that path.
    pure = true
    for i = 0 to count - 1
      if not _concat_leaf_is_pure(state, rights[i]) then pure = false; break end if
    end for
    if pure then
      operands = array(count + 1)
      operands[0] = current2
      for i = 0 to count - 1 operands[i + 1] = rights[i] end for
      state = _emit_concat_strings(state, operands)
      return [state, true]
    end if
  end if

  accumulator = core.alloc_expr_temps(state, 8)
  state = cg_emit_expr(state, current2)
  state.asm = a.mov_rsp_disp32_rax(state.asm, accumulator)
  for i = 0 to count - 1
    state = cg_emit_expr(state, rights[i])
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", accumulator)
    state.asm = a.call(state.asm, "fn_add_string")
    state = _emit_auto_errprop(state)
    state.asm = a.mov_rsp_disp32_rax(state.asm, accumulator)
  end for
  state.asm = a.mov_rax_rsp_disp32(state.asm, accumulator)
  state = core.free_expr_temps(state, 8)
  return [state, true]
end function

/// Resolve type identifiers through the call resolver, preserving runtime shadowing.
/// @param state Current code-generation and lexical-scope state.
/// @param expr Argument of typeof/typeName or its direct comparison optimization.
/// @internal
function _type_query_qname(state, expr)
  if t.ast_is_node(expr) == false then return "" end if
  if t.ast_kind(expr) == "Var" then
    name = _qualify_identifier(state, _coerce_name(t.ast_name(expr)))
    binding = scope.cg_resolve_binding(state, name)
    if typeof(binding) == "struct" and binding.kind != "global" then return "" end if
    if _is_current_localish_name(state, name) then return "" end if
  end if
  return _qname_of(state, expr)
end function

/// Report the argument of a direct one-argument builtin typeof call whose lowering takes the generic runtime path. Calls whose argument has a compile-time known type, or names a struct/enum type identifier, keep the builtin fast paths and must not be folded into value tag checks.
/// @internal
function _typeof_fold_arg(state, expr)
  if t.ast_is_node(expr) == false then return 0 end if
  if _coerce_name(t.ast_kind(expr)) != "Call" then return 0 end if
  callee = try(expr.callee)
  if t.ast_is_node(callee) == false then return 0 end if
  if _coerce_name(t.ast_kind(callee)) != "Var" then return 0 end if
  if _coerce_name(t.ast_name(callee)) != "typeof" then return 0 end if
  args = try(expr.args)
  if typeof(args) != "array" or len(args) != 1 then return 0 end if
  // Folding must not bypass the builtin's named-argument diagnostic.
  names = try(expr.arg_names)
  if typeof(names) == "array" and len(names) > 0 then
    for i = 0 to len(names) - 1
      if typeof(names[i]) == "string" then return 0 end if
    end for
  end if
  // Declared functions may normalize defaults or resolve in a namespace.
  call_name = _qname_of(state, callee)
  if call_name != "typeof" then return 0 end if
  if typeof(state.user_function_index) == "struct" then
    if t.fastmap_has(state.user_function_index, call_name) then return 0 end if
  else if typeof(_user_function_get(state, call_name)) == "struct" then
    return 0
  end if
  arg0 = args[0]
  if t.ast_is_node(arg0) == false then return 0 end if
  if _opt_try_known_type_label(state, arg0, false) != "" then return 0 end if
  arg_name = _type_query_qname(state, arg0)
  if arg_name != "" then arg_name = _apply_import_alias(state, arg_name) end if
  if arg_name != "" then
    if typeof(_state_struct_fields_get(state, arg_name)) == "array" then return 0 end if
    if _state_enum_id_get(state, arg_name, -1) >= 0 then return 0 end if
    if s.contains(arg_name, ".") then
      ps_t = s.split(arg_name, ".")
      if typeof(ps_t) == "array" and len(ps_t) >= 2 then
        v_t = _coerce_name(ps_t[len(ps_t) - 1])
        bp_t = t.arr_drop_last(ps_t)
        if typeof(bp_t) != "array" then bp_t = [] end if
        b_t = _apply_import_alias(state, s.join(bp_t, "."))
        vars_t = _state_enum_variants_get(state, b_t)
        if _state_enum_id_get(state, b_t, -1) >= 0 and typeof(vars_t) == "array" and _arr_has_str(vars_t, v_t) then return 0 end if
      end if
    end if
  end if
  return arg0
end function

/// Report the primitive type name when an expression is a string literal that runtime typeof can return through tag or object-type checks.
/// @internal
function _typeof_fold_literal(expr)
  if t.ast_is_node(expr) == false then return "" end if
  if t.ast_kind(expr) != "Str" then return "" end if
  lit = t.ast_value(expr)
  if typeof(lit) != "string" then return "" end if
  if lit == "int" or lit == "bool" or lit == "float" or lit == "string" or lit == "array" or lit == "bytes" or lit == "function" or lit == "thread" or lit == "pointer" or lit == "struct" or lit == "enum" or lit == "void" then return lit end if
  return ""
end function

/// Recognize primitive literal trees without consulting any type-flow facts.
/// Names, calls and nested guards are excluded so a declaration cannot prove
/// its own initializer guard; parameter entry contracts remain effective.
/// @internal
function _opt_literal_expr(expr)
  k = t.ast_kind(expr)
  if k == "Num" or k == "Bool" or k == "Str" then return true end if
  if k == "Unary" then return _opt_literal_expr(t.ast_right(expr)) end if
  if k == "Bin" then
    return _opt_literal_expr(t.ast_left(expr)) and _opt_literal_expr(t.ast_right(expr))
  end if
  return false
end function

/// Prove a primitive guard from the same constant value its RHS will emit.
/// @internal
function _opt_literal_guard_is_redundant(state, expr)
  if _opt_literal_expr(expr.expr) == false then return false end if
  cv = cg_expr_try_const_value(state, expr.expr)
  if cv.ok == false then return false end if
  value_type = typeof(cv.value)
  if value_type != "bool" and value_type != "int" and value_type != "float" and value_type != "string" then return false end if
  raw_type = _coerce_name(expr.type_name)
  canonical = raw_type
  if s.contains(raw_type, ".") == false then
    canonical = s.toLowerAscii(raw_type)
    if canonical == "integer" then canonical = "int" end if
    if canonical == "boolean" then canonical = "bool" end if
    if canonical == "str" then canonical = "string" end if
  end if
  if canonical != value_type then return false end if
  if expr.binding_write != 0 then return true end if
  // Use the existing direct typeof/tag-check resolver. User declarations of
  // typeof may have observable effects and must retain the ordinary guard.
  probe_arg = ml.DeferredCapture("DeferredCapture", 0, -1, "")
  probe = ml.Call("Call", ml.Var("Var", "typeof", -1, ""), [probe_arg], [], -1, "")
  return t.ast_kind(_typeof_fold_arg(state, probe)) == "DeferredCapture"
end function

/// Prove a pure integer result from checked parameters or locals.
/// Entry guards are bare variables and remain mandatory for dynamic calls.
/// @internal
function _opt_proven_int_bin_guard_is_redundant(state, guard)
  if state.in_function == false or state.operator_overloads_present then return false end if
  if _coerce_name(try(guard.type_name)) != "int" then return false end if
  if typeof(try(guard.optional)) == "bool" and guard.optional then return false end if
  expr = try(guard.expr)
  if t.ast_kind(expr) != "Bin" then return false end if
  op = t.ast_op(expr)
  if op != "+" and op != "-" and op != "*" then return false end if
  for each leaf in [t.ast_left(expr), t.ast_right(expr)]
    kind = t.ast_kind(leaf)
    if kind == "Num" and typeof(t.ast_value(leaf)) == "int" then continue end if
    if kind != "Var" then return false end if
    binding = scope.cg_resolve_binding(state, t.ast_name(leaf))
    if typeof(binding) != "struct" then return false end if
    parameter = binding.kind == "param"
    if parameter == false and (binding.kind != "local" or guard.binding_write == 0) then return false end if
    if _opt_type_base(_opt_expr_known_type(state, leaf, parameter == false)) != "int" then return false end if
  end for
  probe_arg = ml.DeferredCapture("DeferredCapture", 0, -1, "")
  probe = ml.Call("Call", ml.Var("Var", "typeof", -1, ""), [probe_arg], [], -1, "")
  return t.ast_kind(_typeof_fold_arg(state, probe)) == "DeferredCapture"
end function

/// Reuse the checked declaration of an already visible local.
/// @internal
function _opt_fixed_binding_copy_is_redundant(state, guard)
  if guard.binding_write == 0 or t.ast_kind(guard.expr) != "Var" then return false end if
  expected = ml.binding_type_key(guard.type_name)
  if expected != "int" and expected != "float" and expected != "bool" and expected != "string" and expected != "array" and expected != "bytes" and expected != "function" and expected != "thread" and ml.typed_array_code(expected) == 0 then return false end if
  binding = scope.cg_resolve_binding(state, t.ast_name(guard.expr))
  if typeof(binding) != "struct" or binding.kind != "local" or binding.boxed then return false end if
  decl = binding.decl_node
  return ml.declares_binding_type(decl) and (decl.declared_optional == false or guard.optional) and ml.binding_type_key(decl.declared_type) == expected
end function

/// Emit a direct `typeof(<arg>) == "<lit>"` check: value tag and, for pointer types, object-type checks replace the fn_typeof call and the generic equality cascade.
/// @param state Value supplied for `state`.
/// @param arg Value supplied for `arg`.
/// @param lit Value supplied for `lit`.
/// @internal
function _emit_typeof_literal_check(state, arg, lit)
  eid = _next_lid(state)
  l_false = "tolf_false_" + eid
  l_true = "tolf_true_" + eid
  l_done = "tolf_done_" + eid

  state = cg_emit_expr(state, arg)
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)

  if lit == "int" or lit == "bool" or lit == "void" or lit == "enum" then
    tag = c.TAG_INT
    if lit == "bool" then tag = c.TAG_BOOL end if
    if lit == "void" then tag = c.TAG_VOID end if
    if lit == "enum" then tag = c.TAG_ENUM end if
    state.asm = a.cmp_r64_imm(state.asm, "r10", tag)
    state.asm = a.setcc_al(state.asm, "e")
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    return state
  end if

  if lit == "float" then
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_true)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_false)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_true)
  else
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_false)
    state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
    if lit == "string" then
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    else if lit == "bytes" then
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    else if lit == "pointer" then
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_NATIVE_PTR)
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    else if lit == "thread" then
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_THREAD)
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    else if lit == "array" then
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
      state.asm = a.jcc(state.asm, "e", l_true)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    else if lit == "function" then
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FUNCTION)
      state.asm = a.jcc(state.asm, "e", l_true)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_CLOSURE)
      state.asm = a.jcc(state.asm, "e", l_true)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BUILTIN)
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    else
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCTTYPE)
      state.asm = a.jcc(state.asm, "e", l_true)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCT)
      state.asm = a.jcc(state.asm, "ne", l_false)
      state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.ERROR_STRUCT_ID)
      state.asm = a.setcc_al(state.asm, "ne")
      state.asm = a.movzx_eax_al(state.asm)
      state.asm = a.jmp(state.asm, l_done)
    end if
  end if

  state.asm = a.mark(state.asm, l_false)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  if lit == "float" or lit == "array" or lit == "function" or lit == "struct" then
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_true)
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.inc_r32(state.asm, "eax")
  end if
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
  return state
end function

/// Emit binary operators, preserving left-to-right effects and routing dynamic type/error cases through the same helpers used by the reference compiler.
/// @internal
function _emit_expr_bin(state, expr, allow_float_box_elision, allow_float_tree_elision)
  overloaded_b = _emit_operator_overload(state, _coerce_name(t.ast_op(expr)), [t.ast_left(expr), t.ast_right(expr)], expr)
  state = overloaded_b[0]
  if overloaded_b[1] then return state end if
  concat_chain = _try_emit_left_string_concat_chain(state, expr)
  state = concat_chain[0]
  if concat_chain[1] then return state end if
  if t.ast_op(expr) == "and" then
    lid_and = _next_lid(state)
    lid_and_v = _next_lid(state)
    lid_and_rv = _next_lid(state)
    l_and_false = "and_false_" + lid_and
    l_and_end = "and_end_" + lid_and
    l_and_nvoid = "and_nvoid_" + lid_and_v
    l_and_rnvoid = "and_rnvoid_" + lid_and_rv
    l_and_rfalse = "and_rfalse_" + lid_and
    state = cg_emit_expr(state, t.ast_left(expr))
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_and_nvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply 'and' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_and_end)
    state.asm = a.mark(state.asm, l_and_nvoid)
    state = core.emit_jmp_if_false_rax(state, l_and_false)
    state = cg_emit_expr(state, t.ast_right(expr))
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_and_rnvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply 'and' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_and_end)
    state.asm = a.mark(state.asm, l_and_rnvoid)
    state = core.emit_jmp_if_false_rax(state, l_and_rfalse)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.jmp(state.asm, l_and_end)
    state.asm = a.mark(state.asm, l_and_rfalse)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.jmp(state.asm, l_and_end)
    state.asm = a.mark(state.asm, l_and_false)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.mark(state.asm, l_and_end)
    return state
  end if

  if t.ast_op(expr) == "or" then
    lid_or = _next_lid(state)
    lid_or_v = _next_lid(state)
    lid_or_rv = _next_lid(state)
    l_or_eval = "or_eval_" + lid_or
    l_or_false = "or_rfalse_" + lid_or
    l_or_end = "or_end_" + lid_or
    l_or_nvoid = "or_nvoid_" + lid_or_v
    l_or_rnvoid = "or_rnvoid_" + lid_or_rv
    state = cg_emit_expr(state, t.ast_left(expr))
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_or_nvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply 'or' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_or_end)
    state.asm = a.mark(state.asm, l_or_nvoid)
    state = core.emit_jmp_if_false_rax(state, l_or_eval)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.jmp(state.asm, l_or_end)
    state.asm = a.mark(state.asm, l_or_eval)
    state = cg_emit_expr(state, t.ast_right(expr))
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_or_rnvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply 'or' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_or_end)
    state.asm = a.mark(state.asm, l_or_rnvoid)
    state = core.emit_jmp_if_false_rax(state, l_or_false)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
    state.asm = a.jmp(state.asm, l_or_end)
    state.asm = a.mark(state.asm, l_or_false)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.mark(state.asm, l_or_end)
    return state
  end if

  // Fold `typeof(<expr>) == "<primitive>"` (either side) into direct tag and
  // object-type checks, skipping the fn_typeof call and the generic cascade.
  binop_ty = _coerce_name(t.ast_op(expr))
  if binop_ty == "==" or binop_ty == "!=" then
    ty_arg = _typeof_fold_arg(state, t.ast_left(expr))
    ty_lit = ""
    if ty_arg != 0 then
      ty_lit = _typeof_fold_literal(t.ast_right(expr))
    else
      ty_arg = _typeof_fold_arg(state, t.ast_right(expr))
      if ty_arg != 0 then ty_lit = _typeof_fold_literal(t.ast_left(expr)) end if
    end if
    if ty_arg != 0 and ty_lit != "" then
      state = _emit_typeof_literal_check(state, ty_arg, ty_lit)
      if binop_ty == "!=" then
        state.asm = a.xor_r64_imm8(state.asm, "rax", 8)
      end if
      return state
    end if
  end if

  if allow_float_tree_elision then
    float_tree = _emit_float_tree(state, expr)
    state = float_tree[0]
    if float_tree[1] then return state end if
  end if

  if allow_float_box_elision then
    float_parent = _emit_float_parent_without_child_box(state, expr)
    state = float_parent[0]
    if float_parent[1] then return state end if
  end if

  left_expr = t.ast_left(expr)
  right_expr = t.ast_right(expr)
  // Most trees cannot match: bypass recursive analysis for literal/heap RHSs.
  right_kind = t.ast_kind(right_expr)
  if right_kind == "Num" and typeof(t.ast_value(right_expr)) == "int" then
    // An immediate cannot call, collect or clobber R10.
    state = cg_emit_expr(state, left_expr)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.mov_r64_tagged_int(state.asm, "r11", t.ast_value(right_expr))
  else if right_kind == "Var" and _opt_expr_known_int(state, right_expr) and _opt_expr_known_int(state, left_expr) then
    // Unboxed integer local/parameter or constexpr: the load uses RAX only,
    // cannot collect and preserves the completed left value in R10.
    state = cg_emit_expr(state, left_expr)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state = cg_emit_expr(state, right_expr)
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  else
    // A lone repeated variable saves just one load, not enough to justify
    // probing every variable/variable operator in large compiler functions.
    if right_kind == "Bin" and t.ast_kind(left_expr) == "Bin" and _opt_same_local_int_expr(state, left_expr, right_expr, 0) then
      state = cg_emit_expr(state, left_expr)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    else
      left_tmp = core.alloc_expr_temps(state, 8)
      state = cg_emit_expr(state, left_expr)
      state.asm = a.mov_rsp_disp32_rax(state.asm, left_tmp)
      state = cg_emit_expr(state, right_expr)
      // No call or safepoint intervenes: the right stack store/load is dead.
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", left_tmp)
      state = core.free_expr_temps(state, 8)
    end if
  end if
  tmp_bin_ok = false

  lhs_const = _opt_try_const_value(state, t.ast_left(expr))
  rhs_const = _opt_try_const_value(state, t.ast_right(expr))
  lhs_const_type = typeof(lhs_const.value)
  rhs_const_type = typeof(rhs_const.value)
  lhs_const_int_ok = lhs_const.ok and (lhs_const_type == "int" or (lhs_const_type == "float" and (lhs_const.value % 1) == 0))
  rhs_const_int_ok = rhs_const.ok and (rhs_const_type == "int" or (rhs_const_type == "float" and (rhs_const.value % 1) == 0))
  lhs_const_int = 0
  rhs_const_int = 0
  if lhs_const_int_ok then lhs_const_int = lhs_const.value end if
  if rhs_const_int_ok then rhs_const_int = rhs_const.value end if

  op = t.ast_op(expr)
  known_int_op = op == "+" or op == "-" or op == "*" or op == "%" or op == "&" or op == "|" or op == "^" or op == "<<" or op == ">>" or op == "==" or op == "!=" or op == "<" or op == "<=" or op == ">" or op == ">="
  if op == "div" and rhs_const_int_ok and rhs_const_int > 0 and rhs_const_int <= 1152921504606846975 then known_int_op = true end if
  if known_int_op and _opt_expr_known_int(state, t.ast_left(expr)) and _opt_expr_known_int(state, t.ast_right(expr)) then
    state = _emit_known_int_binop(state, op, lhs_const_int_ok, lhs_const_int, rhs_const_int_ok, rhs_const_int)
    return state
  end if
  known_float_result = _emit_known_float_binop(state, expr)
  state = known_float_result[0]
  if known_float_result[1] then return state end if

  lid = _next_lid(state)
  l_int = "bin_int_" + lid
  l_float = "bin_float_" + lid
  l_str = "bin_str_" + lid
  l_cmp = "bin_cmp_" + lid
  l_fail = "bin_fail_" + lid
  l_done = "bin_done_" + lid

  if op == "==" or op == "!=" then
    l_cmp_float = "cmp_float_" + lid
    l_cmp_fail = "cmp_fail_" + lid
    l_cmp_done = "cmp_done_" + lid
    int_cc = "e"
    if op == "!=" then int_cc = "ne" end if

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cmp_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cmp_float)

    state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
    state.asm = a.setcc_al(state.asm, int_cc)
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_cmp_done)

    state.asm = a.mark(state.asm, l_cmp_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_cmp_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_cmp_fail)
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
    if op == "==" then
      state.asm = a.setcc_al(state.asm, "e")
      state.asm = a.setcc_r8(state.asm, "p", "dl")
      state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
      state.asm = a.and_r8_r8(state.asm, "al", "dl")
    else
      state.asm = a.setcc_al(state.asm, "ne")
      state.asm = a.setcc_r8(state.asm, "p", "dl")
      state.asm = a.or_r8_r8(state.asm, "al", "dl")
    end if
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_cmp_done)

    state.asm = a.mark(state.asm, l_cmp_fail)
    eid = _next_lid(state)
    l_lhs_not_bytes = "eq_lhs_not_bytes_" + eid
    l_bytes_only = "eq_bytes_only_" + eid
    l_call_val = "eq_call_val_" + eid
    l_done_eq = "eq_done_" + eid
    cc_enum = "e"
    if op == "!=" then cc_enum = "ne" end if
    eeid = _next_lid(state)
    l_no_enum = "eq_no_enum_" + eeid
    l_lhs_enum = "eq_lhs_enum_" + eeid
    l_rhs_enum = "eq_rhs_enum_" + eeid
    l_enum_enum = "eq_enum_enum_" + eeid
    l_enum_int = "eq_enum_int_" + eeid
    l_int_enum = "eq_int_enum_" + eeid

    // Enum equality extensions:
    // - enum == enum => compare ordinals only (cross-enum allowed)
    // - enum == int  => compare ordinal to int
    // - enum == other => false (or true for !=)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_ENUM)
    state.asm = a.jcc(state.asm, "e", l_lhs_enum)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_ENUM)
    state.asm = a.jcc(state.asm, "e", l_rhs_enum)
    state.asm = a.jmp(state.asm, l_no_enum)

    state.asm = a.mark(state.asm, l_lhs_enum)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_ENUM)
    state.asm = a.jcc(state.asm, "e", l_enum_enum)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_enum_int)
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    if op == "!=" then
      state.asm = a.inc_r32(state.asm, "eax")
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_rhs_enum)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_int_enum)
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    if op == "!=" then
      state.asm = a.inc_r32(state.asm, "eax")
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_enum_enum)
    state.asm = a.mov_r64_r64(state.asm, "r8", "r10")
    state.asm = a.shr_r64_imm8(state.asm, "r8", 19)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r11")
    state.asm = a.shr_r64_imm8(state.asm, "r9", 19)
    state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
    state.asm = a.setcc_al(state.asm, cc_enum)
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_enum_int)
    state.asm = a.mov_r64_r64(state.asm, "r8", "r10")
    state.asm = a.shr_r64_imm8(state.asm, "r8", 19)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
    state.asm = a.setcc_al(state.asm, cc_enum)
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_int_enum)
    state.asm = a.mov_r64_r64(state.asm, "r8", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r11")
    state.asm = a.shr_r64_imm8(state.asm, "r9", 19)
    state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
    state.asm = a.setcc_al(state.asm, cc_enum)
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_no_enum)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_lhs_not_bytes)
    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r9d", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_lhs_not_bytes)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_bytes_only)
    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r9d", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_bytes_only)

    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_bytes_eq")
    if op == "!=" then
      state.asm = a.xor_r64_imm8(state.asm, "rax", 8)
    end if
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_lhs_not_bytes)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_call_val)
    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r9d", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "e", l_bytes_only)

    state.asm = a.mark(state.asm, l_call_val)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_val_eq")
    if op == "!=" then
      state.asm = a.xor_r64_imm8(state.asm, "rax", 8)
    end if
    state.asm = a.jmp(state.asm, l_done_eq)

    state.asm = a.mark(state.asm, l_bytes_only)
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    if op == "!=" then
      state.asm = a.inc_r32(state.asm, "eax")
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)

    state.asm = a.mark(state.asm, l_done_eq)
    state.asm = a.mark(state.asm, l_cmp_done)
    if tmp_bin_ok then state = core.free_expr_temps(state, 16) end if
    return state
  end if

  if op == "/" then
    lid_divf = _next_lid(state)
    l_div_fail = "div_fail_" + lid_divf
    l_div_done = "div_done_" + lid_divf

    // Match the reference compiler's strict-void semantics. Numeric conversion
    // still returns void for ordinary type/divide-by-zero failures, but applying
    // division to an actual void value is a propagated runtime error.
    vidv = _next_lid(state)
    l_nvoid = "div_nvoid_" + vidv
    l_isvoid = "div_isvoid_" + vidv
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_nvoid)
    state.asm = a.mark(state.asm, l_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '/' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_div_done)
    state.asm = a.mark(state.asm, l_nvoid)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_div_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_div_fail)

    state.asm = a.xorpd_xmm_xmm(state.asm, "xmm2", "xmm2")
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm1", "xmm2")
    state.asm = a.jcc(state.asm, "e", l_div_fail)

    state.asm = a.divsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_div_done)

    state.asm = a.mark(state.asm, l_div_fail)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_div_done)
    if tmp_bin_ok then state = core.free_expr_temps(state, 16) end if
    return state
  end if

  // Explicit floor division accepts only integers and therefore remains safe
  // for array indices without an implicit float conversion.
  if op == "div" then
    lid_idiv = _next_lid(state)
    l_idiv_fail = "intdiv_fail_" + lid_idiv
    l_idiv_retag = "intdiv_retag_" + lid_idiv
    l_idiv_done = "intdiv_done_" + lid_idiv

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_idiv_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_idiv_fail)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_rax_imm8(state.asm, 3)
    state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
    state.asm = a.test_r64_r64(state.asm, "r11", "r11")
    state.asm = a.jcc(state.asm, "e", l_idiv_fail)
    state.asm = a.cqo(state.asm)
    state.asm = a.idiv_r64(state.asm, "r11")
    state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
    state.asm = a.jcc(state.asm, "e", l_idiv_retag)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rdx")
    state.asm = a.xor_r64_r64(state.asm, "rcx", "r11")
    state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
    state.asm = a.jcc(state.asm, "ge", l_idiv_retag)
    state.asm = a.dec_r64(state.asm, "rax")
    state.asm = a.mark(state.asm, l_idiv_retag)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_idiv_done)
    state.asm = a.mark(state.asm, l_idiv_fail)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_idiv_done)
    if tmp_bin_ok then state = core.free_expr_temps(state, 16) end if
    return state
  end if

  if op == "+" then
    lid_add = _next_lid(state)
    l_check_numeric = "add_checknum_" + lid_add
    l_num2_check = "add_checknum2_" + lid_add
    l_float_add = "add_float_" + lid_add
    l_bytes = "add_bytes_" + lid_add
    l_bytes_fail = "add_bytes_fail_" + lid_add
    l_bytes_check2 = "add_bytes_check2_" + lid_add
    l_bytes_after = "add_bytes_after_" + lid_add
    l_add_str = "add_str_" + lid_add
    l_add_done = "add_done_" + lid_add
    l_arrcheck = "add_arrcheck_" + lid_add

    vidv = _next_lid(state)
    l_nvoid = "add_nvoid_" + vidv
    l_isvoid = "add_isvoid_" + vidv
    l_void_lhs = "add_voidlhs_" + vidv
    l_void_rhs = "add_voidrhs_" + vidv

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_void_lhs)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_void_rhs)
    state.asm = a.jmp(state.asm, l_nvoid)

    state.asm = a.mark(state.asm, l_void_lhs)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_isvoid)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
    state.asm = a.jcc(state.asm, "e", l_nvoid)
    state.asm = a.jmp(state.asm, l_isvoid)

    state.asm = a.mark(state.asm, l_void_rhs)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_isvoid)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
    state.asm = a.jcc(state.asm, "e", l_nvoid)
    state.asm = a.jmp(state.asm, l_isvoid)

    state.asm = a.mark(state.asm, l_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '+' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_add_done)
    state.asm = a.mark(state.asm, l_nvoid)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_check_numeric)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_check_numeric)

    if rhs_const_int_ok and rhs_const_int == 1 then
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.add_rax_imm8(state.asm, 8)
    else
      if rhs_const_int_ok and rhs_const_int == -1 then
        state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
        state.asm = a.sub_rax_imm8(state.asm, 8)
      else
        if lhs_const_int_ok and lhs_const_int == 1 then
          state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
          state.asm = a.add_rax_imm8(state.asm, 8)
        else
          if lhs_const_int_ok and lhs_const_int == -1 then
            state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
            state.asm = a.sub_rax_imm8(state.asm, 8)
          else
            state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
            state.asm = a.add_r64_r64(state.asm, "rax", "r11")
            state.asm = a.sub_rax_imm8(state.asm, 1)
          end if
        end if
      end if
    end if
    state.asm = a.jmp(state.asm, l_add_done)

    state.asm = a.mark(state.asm, l_check_numeric)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_num2_check)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_num2_check)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_arrcheck)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
    state.asm = a.jcc(state.asm, "ne", l_arrcheck)

    state.asm = a.mark(state.asm, l_num2_check)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rdx", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_float_add)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
    state.asm = a.jcc(state.asm, "e", l_float_add)
    state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_arrcheck)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
    state.asm = a.jcc(state.asm, "ne", l_arrcheck)

    state.asm = a.mark(state.asm, l_float_add)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_add_str)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_add_str)
    state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_add_done)

    state.asm = a.mark(state.asm, l_arrcheck)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_bytes_check2)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "e", l_bytes)

    state.asm = a.mark(state.asm, l_bytes_check2)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_bytes_after)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "e", l_bytes_fail)

    state.asm = a.mark(state.asm, l_bytes_after)
    l_arr_ok1 = "arr_add_ok1_" + lid_add
    l_arr_ok2 = "arr_add_ok2_" + lid_add
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_str)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
    state.asm = a.jcc(state.asm, "e", l_arr_ok1)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
    state.asm = a.jcc(state.asm, "ne", l_add_str)

    state.asm = a.mark(state.asm, l_arr_ok1)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_str)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
    state.asm = a.jcc(state.asm, "e", l_arr_ok2)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
    state.asm = a.jcc(state.asm, "ne", l_add_str)

    state.asm = a.mark(state.asm, l_arr_ok2)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_add_array")
    state.asm = a.jmp(state.asm, l_add_done)

    state.asm = a.mark(state.asm, l_bytes)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_bytes_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_bytes_fail)

    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_add_bytes")
    state.asm = a.jmp(state.asm, l_add_done)

    state.asm = a.mark(state.asm, l_bytes_fail)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot add bytes with non-bytes")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_add_done)

    state.asm = a.mark(state.asm, l_add_str)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_add_string")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_add_done)

    state.asm = a.mark(state.asm, l_add_done)
    return state
  end if

  if op == "-" or op == "*" or op == "%" then
    lid_arith = _next_lid(state)
    l_arith_float = "arith_float_" + lid_arith
    l_arith_fail = "arith_fail_" + lid_arith
    l_arith_done = "arith_done_" + lid_arith

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_arith_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_arith_float)

    if op == "-" then
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      if rhs_const_int_ok and rhs_const_int == 1 then
        state.asm = a.sub_rax_imm8(state.asm, 8)
      else
        if rhs_const_int_ok and rhs_const_int == -1 then
          state.asm = a.add_rax_imm8(state.asm, 8)
        else
          state.asm = a.sub_r64_r64(state.asm, "rax", "r11")
          state.asm = a.add_rax_imm8(state.asm, 1)
        end if
      end if
      state.asm = a.jmp(state.asm, l_arith_done)
    end if

    if op == "*" then
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
      state.asm = a.imul_r64_r64(state.asm, "rax", "r11")
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      state.asm = a.jmp(state.asm, l_arith_done)
    end if

    if op == "%" then
      l_mod_ok = "mod_ok_" + lid_arith
      l_mod_divide = "mod_divide_" + lid_arith
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
      state.asm = a.test_r64_r64(state.asm, "r11", "r11")
      state.asm = a.jcc(state.asm, "e", l_arith_fail)
      state.asm = a.cmp_r64_imm(state.asm, "r11", -1)
      state.asm = a.jcc(state.asm, "ne", l_mod_divide)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.jmp(state.asm, l_mod_ok)
      state.asm = a.mark(state.asm, l_mod_divide)
      state.asm = a.cqo(state.asm)
      state.asm = a.idiv_r64(state.asm, "r11")
      state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
      state.asm = a.jcc(state.asm, "e", l_mod_ok)
      state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
      state.asm = a.xor_r64_r64(state.asm, "rax", "r11")
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "ge", l_mod_ok)
      state.asm = a.add_r64_r64(state.asm, "rdx", "r11")
      state.asm = a.mark(state.asm, l_mod_ok)
      state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      state.asm = a.jmp(state.asm, l_arith_done)
    end if

    state.asm = a.mark(state.asm, l_arith_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_arith_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_arith_fail)

    if op == "-" then
      state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    else
      if op == "*" then
        state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1")
      else
        state.asm = a.xorpd_xmm_xmm(state.asm, "xmm2", "xmm2")
        state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm1", "xmm2")
        state.asm = a.jcc(state.asm, "e", l_arith_fail)
        state.asm = a.movapd_xmm_xmm(state.asm, "xmm3", "xmm0")
        state.asm = a.divsd_xmm_xmm(state.asm, "xmm0", "xmm1")
        state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm2", "xmm0", 1)
        state.asm = a.mulsd_xmm_xmm(state.asm, "xmm2", "xmm1")
        state.asm = a.subsd_xmm_xmm(state.asm, "xmm3", "xmm2")
        state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", "xmm3")
      end if
    end if

    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_arith_done)

    state.asm = a.mark(state.asm, l_arith_fail)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_arith_done)
    return state
  end if

  if op == "<" or op == ">" or op == "<=" or op == ">=" then
    l_cmp_float = "bin_cmp_float_" + lid
    l_cmp_fail = "bin_cmp_fail_" + lid

    // int fast-path
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_r64_imm(state.asm, "rax", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cmp_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_r64_imm(state.asm, "rax", 7)
    state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cmp_float)

    state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
    cc = "e"
    if op == "<" then cc = "l" end if
    if op == ">" then cc = "g" end if
    if op == "<=" then cc = "le" end if
    if op == ">=" then cc = "ge" end if
    state.asm = a.setcc_r8(state.asm, cc, "al")
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done)

    // float numeric path
    state.asm = a.mark(state.asm, l_cmp_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_cmp_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_cmp_fail)
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")

    ccf = "a"
    if op == "<" then ccf = "b" end if
    if op == "<=" then ccf = "be" end if
    if op == ">=" then ccf = "ae" end if
    state.asm = a.setcc_al(state.asm, ccf)
    state.asm = a.setcc_r8(state.asm, "p", "dl")
    state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
    state.asm = a.and_r8_r8(state.asm, "al", "dl")
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done)

    state.asm = a.mark(state.asm, l_cmp_fail)
    lid_cmpv = _next_lid(state)
    l_cmp_nvoid = "cmp_nvoid_" + lid_cmpv
    l_cmp_isvoid = "cmp_isvoid_" + lid_cmpv

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_cmp_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_cmp_nvoid)

    state.asm = a.mark(state.asm, l_cmp_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)

    state.asm = a.mark(state.asm, l_cmp_nvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to non-numeric values")
    state = _emit_auto_errprop(state)

    // Match the reference fallthrough. A redundant JMP here replaces the
    // earlier void-error skip as the assembler's sole forward candidate;
    // removing that redundant tail later cannot recover the earlier candidate.
    state.asm = a.mark(state.asm, l_done)
    if tmp_bin_ok then state = core.free_expr_temps(state, 16) end if
    return state
  end if

  if op == "&" or op == "|" or op == "^" then
    lid_bit = _next_lid(state)
    l_bit_fail = "bit_fail_" + lid_bit
    l_bit_done = "bit_done_" + lid_bit

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_bit_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_bit_fail)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    if op == "&" then
      state.asm = a.and_r64_r64(state.asm, "rax", "r11")
    else
      if op == "|" then
        state.asm = a.or_r64_r64(state.asm, "rax", "r11")
      else
        state.asm = a.xor_r64_r64(state.asm, "rax", "r11")
        state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      end if
    end if
    state.asm = a.jmp(state.asm, l_bit_done)

    state.asm = a.mark(state.asm, l_bit_fail)
    lid_void = _next_lid(state)
    l_bit_nvoid = "bit_nvoid_" + lid_void
    l_bit_isvoid = "bit_isvoid_" + lid_void
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_bit_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_bit_nvoid)
    state.asm = a.mark(state.asm, l_bit_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_bit_done)
    state.asm = a.mark(state.asm, l_bit_nvoid)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_bit_done)
    return state
  end if

  if op == "<<" or op == ">>" then
    lid_sh = _next_lid(state)
    l_sh_fail = "sh_fail_" + lid_sh
    l_sh_done = "sh_done_" + lid_sh

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_sh_fail)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_sh_fail)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
    state.asm = a.jcc(state.asm, "l", l_sh_fail)
    state.asm = a.and_r64_imm(state.asm, "rcx", 63)

    if op == "<<" then
      state.asm = a.shl_r64_cl(state.asm, "rax")
    else
      state.asm = a.sar_r64_cl(state.asm, "rax")
    end if

    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_sh_done)

    state.asm = a.mark(state.asm, l_sh_fail)
    lid_sh_void = _next_lid(state)
    l_sh_nvoid = "sh_nvoid_" + lid_sh_void
    l_sh_isvoid = "sh_isvoid_" + lid_sh_void
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_sh_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_sh_nvoid)
    state.asm = a.mark(state.asm, l_sh_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_sh_done)
    state.asm = a.mark(state.asm, l_sh_nvoid)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_sh_done)
    return state
  end if

  want_float_arith = op == "+" or op == "-" or op == "*" or op == "%"

  // integer tag checks (for -,*,% we also allow numeric float fallback)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.and_rax_imm8(state.asm, 7)
  state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
  if want_float_arith then
    state.asm = a.jcc(state.asm, "ne", l_float)
  else
    state.asm = a.jcc(state.asm, "ne", l_fail)
  end if
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.and_rax_imm8(state.asm, 7)
  state.asm = a.cmp_rax_imm8(state.asm, c.TAG_INT)
  if want_float_arith then
    state.asm = a.jcc(state.asm, "ne", l_float)
  else
    state.asm = a.jcc(state.asm, "ne", l_fail)
  end if
  state.asm = a.jmp(state.asm, l_int)

  state.asm = a.mark(state.asm, l_int)
  if op == "+" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.add_r64_r64(state.asm, "rax", "r11")
    state.asm = a.sub_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "-" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sub_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "*" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "r11", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
    state.asm = a.imul_r64_r64(state.asm, "rax", "r11")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "/" then
    lid_div = _next_lid(state)
    l_divz = "bin_divz_" + lid_div
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "e", l_divz)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "r11", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
    state.asm = a.cqo(state.asm)
    state.asm = a.idiv_r64(state.asm, "r11")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_divz)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "%" then
    lid_mod = _next_lid(state)
    l_modz = "bin_modz_" + lid_mod
    l_modok = "bin_modok_" + lid_mod
    l_moddivide = "bin_moddivide_" + lid_mod
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "e", l_modz)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "r11", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
    state.asm = a.cmp_r64_imm(state.asm, "r11", -1)
    state.asm = a.jcc(state.asm, "ne", l_moddivide)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.jmp(state.asm, l_modok)
    state.asm = a.mark(state.asm, l_moddivide)
    state.asm = a.cqo(state.asm)
    state.asm = a.idiv_r64(state.asm, "r11")
    state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
    state.asm = a.jcc(state.asm, "e", l_modok)
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.xor_r64_r64(state.asm, "rax", "r11")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ge", l_modok)
    state.asm = a.add_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.mark(state.asm, l_modok)
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_modz)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "&" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "|" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.or_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "^" then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.xor_r64_r64(state.asm, "rax", "r11")
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "<<" or op == ">>" then
    lid_sh = _next_lid(state)
    l_sh_bad = "bin_sh_bad_" + lid_sh
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_sh_bad)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.and_r64_imm(state.asm, "rcx", 63)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    if op == "<<" then
      state.asm = a.shl_r64_cl(state.asm, "rax")
    else
      state.asm = a.sar_r64_cl(state.asm, "rax")
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_sh_bad)
    state.asm = a.jmp(state.asm, l_fail)
  end if

  if want_float_arith then
    state.asm = a.mark(state.asm, l_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_fail)

    if op == "+" then
      state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    end if
    if op == "-" then
      state.asm = a.subsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    end if
    if op == "*" then
      state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm1")
    end if
    if op == "%" then
      // float modulo with Python semantics: r = a - floor(a/b)*b
      state.asm = a.xorpd_xmm_xmm(state.asm, "xmm2", "xmm2")
      state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm1", "xmm2")
      state.asm = a.jcc(state.asm, "e", l_fail)
      state.asm = a.movapd_xmm_xmm(state.asm, "xmm3", "xmm0")
      state.asm = a.divsd_xmm_xmm(state.asm, "xmm0", "xmm1")
      state.asm = a.roundsd_xmm_xmm_imm8(state.asm, "xmm2", "xmm0", 1)
      state.asm = a.mulsd_xmm_xmm(state.asm, "xmm2", "xmm1")
      state.asm = a.subsd_xmm_xmm(state.asm, "xmm3", "xmm2")
      state.asm = a.movapd_xmm_xmm(state.asm, "xmm0", "xmm3")
    end if

    state = core.emit_normalize_xmm0_to_value(state)
    state.asm = a.jmp(state.asm, l_done)
  end if

  if op == "<" or op == ">" or op == "<=" or op == ">=" then
    l_cmp_float = "bin_cmp_float_" + lid
    l_cmp_fail = "bin_cmp_fail_" + lid

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r10")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cmp_float)

    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.sar_r64_imm8(state.asm, "rdx", 3)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r11")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cmp_float)

    state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
    cc = "e"
    if op == "<" then cc = "l" end if
    if op == ">" then cc = "g" end if
    if op == "<=" then cc = "le" end if
    if op == ">=" then cc = "ge" end if
    state.asm = a.setcc_r8(state.asm, cc, "al")
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done)

    state.asm = a.mark(state.asm, l_cmp_float)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state = core.emit_to_double_xmm(state, 0, l_cmp_fail)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state = core.emit_to_double_xmm(state, 1, l_cmp_fail)
    state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")

    ccf = "a"
    if op == "<" then ccf = "b" end if
    if op == "<=" then ccf = "be" end if
    if op == ">=" then ccf = "ae" end if
    state.asm = a.setcc_al(state.asm, ccf)
    state.asm = a.setcc_r8(state.asm, "p", "dl")
    state.asm = a.xor_r8_imm8(state.asm, "dl", 1)
    state.asm = a.and_r8_r8(state.asm, "al", "dl")
    state.asm = a.movzx_eax_al(state.asm)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    state.asm = a.jmp(state.asm, l_done)

    state.asm = a.mark(state.asm, l_cmp_fail)
    lid_cmpv = _next_lid(state)
    l_cmp_nvoid = "cmp_nvoid_" + lid_cmpv
    l_cmp_isvoid = "cmp_isvoid_" + lid_cmpv

    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_cmp_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_cmp_nvoid)

    state.asm = a.mark(state.asm, l_cmp_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)

    state.asm = a.mark(state.asm, l_cmp_nvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to non-numeric values")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)
  end if

  state.asm = a.jmp(state.asm, l_fail)

  state.asm = a.mark(state.asm, l_fail)
  if op == "&" or op == "|" or op == "^" then
    lid_bit = _next_lid(state)
    l_bit_nvoid = "bit_nvoid_" + lid_bit
    l_bit_isvoid = "bit_isvoid_" + lid_bit
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_bit_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_bit_nvoid)
    state.asm = a.mark(state.asm, l_bit_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_bit_nvoid)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "<<" or op == ">>" then
    lid_shf = _next_lid(state)
    l_sh_nvoid = "sh_nvoid_" + lid_shf
    l_sh_isvoid = "sh_isvoid_" + lid_shf
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_sh_isvoid)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_sh_nvoid)
    state.asm = a.mark(state.asm, l_sh_isvoid)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply '" + op + "' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)
    state.asm = a.mark(state.asm, l_sh_nvoid)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_done)
  end if
  if op == "+" then
    l_add_arr = "bin_add_arr_" + lid
    l_add_bytes = "bin_add_bytes_" + lid
    l_add_bytes_check2 = "bin_add_bytes_check2_" + lid
    l_add_bytes_after = "bin_add_bytes_after_" + lid
    l_add_bytes_fail = "bin_add_bytes_fail_" + lid
    l_add_str = "bin_add_str_" + lid

    // lhs bytes?
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_bytes_check2)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r10", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "e", l_add_bytes)

    // lhs not bytes: if rhs is bytes, mixed add is an error.
    state.asm = a.mark(state.asm, l_add_bytes_check2)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_bytes_after)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "e", l_add_bytes_fail)
    state.asm = a.mark(state.asm, l_add_bytes_after)

    // array + array -> fn_add_array
    state.asm = a.mark(state.asm, l_add_arr)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_str)
    state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r10", 0)
    l_arr_ok1 = "arr_add_ok1_" + lid
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
    state.asm = a.jcc(state.asm, "e", l_arr_ok1)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
    state.asm = a.jcc(state.asm, "ne", l_add_str)
    state.asm = a.mark(state.asm, l_arr_ok1)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_str)
    state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r11", 0)
    l_arr_ok2 = "arr_add_ok2_" + lid
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
    state.asm = a.jcc(state.asm, "e", l_arr_ok2)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
    state.asm = a.jcc(state.asm, "ne", l_add_str)
    state.asm = a.mark(state.asm, l_arr_ok2)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_add_array")
    state.asm = a.jmp(state.asm, l_done)

    // bytes + bytes
    state.asm = a.mark(state.asm, l_add_bytes)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.and_rax_imm8(state.asm, 7)
    state.asm = a.cmp_rax_imm8(state.asm, c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_add_bytes_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_add_bytes_fail)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_add_bytes")
    state.asm = a.jmp(state.asm, l_done)

    // bytes mixed types => error
    state.asm = a.mark(state.asm, l_add_bytes_fail)
    state = core.emit_dbg_line(state, expr)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot add bytes with non-bytes")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)

    // fallback: string-style concatenation via value_to_string conversion.
    state.asm = a.mark(state.asm, l_add_str)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.call(state.asm, "fn_add_string")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done)
  end if

  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  if tmp_bin_ok then state = core.free_expr_temps(state, 16) end if
  return state
end function

/// Lower emit expr call expression behavior to native x64.
/// @internal
/// Emit a balanced receiver-ID search after the two-entry inline cache misses.
/// @internal
function _emit_method_candidate_search(state, candidates, first, last, fid, fail_label)
  if first > last then
    state.asm = a.jmp(state.asm, fail_label)
    return state
  end if
  // Python's recursive slice search chooses the upper middle for even
  // buckets. Match its branch layout so generated images remain identical.
  middle = (first + last + 1) >> 1
  sid = candidates[middle][0]
  case_label = "mcall_case_" + fid + "_" + sid
  state = native_semantics.type_cmp(state, "r10d", "struct", sid)
  state.asm = a.jcc(state.asm, "e", case_label)
  left_label = fail_label
  if first < middle then left_label = "mcall_left_" + fid + "_" + sid end if
  state.asm = a.jcc(state.asm, "l", left_label)
  state = _emit_method_candidate_search(state, candidates, middle + 1, last, fid, fail_label)
  if first < middle then
    state.asm = a.mark(state.asm, left_label)
    state = _emit_method_candidate_search(state, candidates, first, middle - 1, fid, fail_label)
  end if
  return state
end function
/// @internal
function _emit_expr_call(state, expr, skip_thread_method = false)
  // Keep callsite line current so runtime-created errors carry correct origin.
  state = core.emit_dbg_line(state, expr)
  if not skip_thread_method then state.call_total_count = state.call_total_count + 1 end if
  cal = try(expr.callee)
  if t.ast_is_node(cal) == false then cal = try(expr.func) end if
  args = try(expr.args)
  if typeof(args) != "array" then args = [] end if
  call_args = _filter_expr_list_separator_artifacts(args)
  nargs = len(call_args)
  member_runtime = false
  compiletime_callee_qn = ""

  pre_raw = ""
  cal_kind = _coerce_name(t.ast_kind(cal))
  if cal_kind == "Var" and typeof(t.ast_name(cal)) == "string" then
    pre_raw = t.ast_name(cal)
  end if
  // Constructor-only Modern sugar is checked against the exact shared
  // resolver, including imported aliases and shadowing. Keep Classic calls
  // unchanged and consume the provenance before ordinary call lowering.
  if try(expr._modern_new) == true then
    new_qname = _qname_of(state, cal)
    if new_qname == "" and cal_kind == "Var" then new_qname = _qualify_identifier(state, pre_raw) end if
    if new_qname == "" or _state_struct_id_get(state, new_qname, 0) == 0 or _member_base_shadowed(state, cal) then
      state.diagnostics = state.diagnostics + ["'new' requires a statically resolved struct or class constructor at " + t.ast_filename(expr) + ":" + t.ast_pos(expr)]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    expr._modern_new = false
  end if
  if pre_raw == "try" and nargs == 1 then
    old_sup = 0
    if typeof(state.errprop_suppression) == "int" then old_sup = state.errprop_suppression end if
    state.errprop_suppression = old_sup + 1
    state = cg_emit_expr(state, args[0])
    state.errprop_suppression = old_sup
    return state
  end if

  callee = ""
  raw_name = ""
  if t.ast_is_node(cal) then
    compiletime_callee_qn = _qname_of(state, cal, nargs)
    cal_kind = _coerce_name(t.ast_kind(cal))
    if cal_kind == "Member" then
      member_runtime = compiletime_callee_qn == ""
      if not member_runtime then
        dot = s.lastIndexOf(compiletime_callee_qn, ".")
        if typeof(dot) == "int" and dot >= 0 then
          method_name = s.substr(compiletime_callee_qn, dot + 1, len(compiletime_callee_qn))
          if s.startsWith(method_name, "__ml_overload$") then cal.name = method_name end if
        end if
      end if
      callee = compiletime_callee_qn
    end if
    if cal_kind == "Var" then
      cal_name_try = t.ast_name(cal)
      if typeof(cal_name_try) == "string" then raw_name = cal_name_try end if
      if raw_name == "try" or raw_name == "error" or raw_name == "bytes" or raw_name == "byteBuffer" then
        callee = raw_name
      else
        if compiletime_callee_qn != "" then
          callee = compiletime_callee_qn
        else
          callee = _qualify_identifier(state, raw_name)
        end if
      end if
    end if
  end if
  if callee == "" and raw_name != "" then callee = raw_name end if
  // All call paths must use the resolved declaration. A bare spelling such
  // as slice must not reactivate a builtin after resolving to package.slice.
  if callee != "" and raw_name != "" and callee != raw_name then raw_name = callee end if
  if typeof(_state_struct_fields_get(state, callee)) == "array" or callee == "toFloat" then
    binding = scope.cg_resolve_binding(state, callee)
    if typeof(binding) == "struct" and binding.kind != "global" then
      // The lexical value selects the call, even when it shares a spelling
      // with a builtin or constructor.
      callee = ""
      raw_name = ""
    end if
  end if

  // Normalize named/default/variadic syntax before direct-call and inline
  // paths. The native ABI remains fixed; a variadic tail is one array value.
  has_named = false
  arg_names = try(expr.arg_names)
  raw_class_constructor = false
  if typeof(arg_names) == "array" and len(arg_names) > 0 and arg_names[0] == "__ml_raw_ctor$" then
    raw_class_constructor = true
    arg_names = array(nargs, void)
    expr.arg_names = arg_names
  end if
  if typeof(arg_names) == "array" and len(arg_names) > 0 then
    for ni = 0 to len(arg_names) - 1
      if typeof(arg_names[ni]) == "string" then has_named = true break end if
    end for
  end if
  ctor_arity = _named_array_get(state.class_constructor_arities, callee)
  if typeof(ctor_arity) == "array" and raw_class_constructor == false then
    full_name = "__ml_ctor$" + callee + "$" + ctor_arity[1]
    if len(ctor_arity[2]) > 0 then
      owner = _coerce_name(state.current_qname_prefix)
      if s.endsWith(owner, ".") then owner = s.substr(owner, 0, len(owner) - 1) end if
      if s.endsWith(owner, ".__static__") then owner = s.substr(owner, 0, len(owner) - len(".__static__")) end if
      access = 0
      if owner == callee then
        access = 2
      else if _oop_arr_has(_named_array_get(state.class_ancestors, owner), callee) then
        access = 1
      end if
      selected = ml.resolve_constructor(ctor_arity[2], expr, access)
      if selected[1] != "" then
        state.diagnostics = state.diagnostics + [selected[1] + " for " + callee]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
      if typeof(selected[0]) == "struct" then
        full_name = "__ml_ctor$" + callee + "$" + selected[0].name
      else
        level = 0
        for each method in ctor_arity[2]
          required = ml.constructor_access(method)
          if required <= access and required > level then level = required end if
        end for
        suffix = ""
        if level > 0 then suffix = "access" + level + "$" end if
        full_name = "__ml_ctor$" + callee + "$" + suffix + nargs
      end if
    end if
    full_fn = _user_function_get(state, full_name)
    if typeof(full_fn) != "struct" then
      state.diagnostics = state.diagnostics + ["Missing constructor for class '" + callee + "'"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    normalized_ctor = _normalize_declared_call_args(expr, full_fn, 0)
    if normalized_ctor.ok == false then
      state.diagnostics = state.diagnostics + [normalized_ctor.message]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    return _emit_direct_user_call(state, full_name, normalized_ctor.args, len(normalized_ctor.args))
  end if
  direct_decl = _user_function_get(state, callee)
  if typeof(direct_decl) == "struct" and _is_instance_method_qname(state, callee) == false then
    normalized = _normalize_declared_call_args(expr, direct_decl, 0)
    if normalized.ok == false then
      state.diagnostics = state.diagnostics + [normalized.message]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    call_args = normalized.args
    if t.fastmap_get(state.mutable_user_functions, callee, 0) == 0 then
      state = _strict_check_call(state, expr, direct_decl, call_args, 0)
    end if
    expr.args = call_args
    expr.arg_names = array(len(call_args), void)
    nargs = len(call_args)
  else
    if has_named and not (member_runtime and cal_kind == "Member") then
      ctor_fields = _state_struct_fields_get(state, callee)
      if typeof(ctor_fields) != "array" then
        state.diagnostics = state.diagnostics + ["Named arguments require a directly resolved MiniLang function or struct"]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
      values = array(len(ctor_fields), void)
      next_pos = 0
      for ni = 0 to len(call_args) - 1
        arg_name = void
        if ni < len(arg_names) then arg_name = arg_names[ni] end if
        if typeof(arg_name) != "string" then
          while next_pos < len(values) and typeof(values[next_pos]) != "void"
            next_pos = next_pos + 1
          end while
          if next_pos >= len(values) then
            state.diagnostics = state.diagnostics + ["Struct " + callee + " received too many arguments"]
            state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
            return state
          end if
          values[next_pos] = call_args[ni]
          next_pos = next_pos + 1
        else
          field_index = -1
          for fi = 0 to len(ctor_fields) - 1
            if ctor_fields[fi] == arg_name then field_index = fi break end if
          end for
          if field_index < 0 then
            state.diagnostics = state.diagnostics + ["Unknown field argument '" + arg_name + "' for struct " + callee]
            state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
            return state
          end if
          if typeof(values[field_index]) != "void" then
            state.diagnostics = state.diagnostics + ["Field argument '" + arg_name + "' was supplied more than once"]
            state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
            return state
          end if
          values[field_index] = call_args[ni]
        end if
      end for
      ctor_contracts = _state_struct_field_types_get(state, callee)
      for fi = 0 to len(values) - 1
        if typeof(values[fi]) == "void" and typeof(ctor_contracts) == "array" and fi < len(ctor_contracts) then
          contract = ctor_contracts[fi]
          if typeof(contract) == "array" and len(contract) >= 3 and typeof(contract[2]) != "void" then
            values[fi] = _declared_default_expr(contract[2], callee + ".__default__")
          end if
        end if
      end for
      for fi = 0 to len(values) - 1
        if typeof(values[fi]) == "void" then
          state.diagnostics = state.diagnostics + ["Missing field argument '" + ctor_fields[fi] + "' for struct " + callee]
          state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
          return state
        end if
      end for
      call_args = values
      expr.args = values
      expr.arg_names = array(len(values), void)
      nargs = len(values)
    end if
  end if

  // Positional struct calls may omit a trailing field only when that field
  // declares a default initializer.
  ctor_fields_defaults = _state_struct_fields_get(state, callee)
  if callee != "error" and not has_named and typeof(ctor_fields_defaults) == "array" and nargs < len(ctor_fields_defaults) then
    ctor_contracts_defaults = _state_struct_field_types_get(state, callee)
    while len(call_args) < len(ctor_fields_defaults)
      default_index = len(call_args)
      default_expr = void
      if typeof(ctor_contracts_defaults) == "array" and default_index < len(ctor_contracts_defaults) then
        default_contract = ctor_contracts_defaults[default_index]
        if typeof(default_contract) == "array" and len(default_contract) >= 3 then default_expr = default_contract[2] end if
      end if
      if typeof(default_expr) == "void" then
        state.diagnostics = state.diagnostics + ["Missing field argument '" + ctor_fields_defaults[default_index] + "' for struct " + callee]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
      call_args = call_args + [_declared_default_expr(default_expr, callee + ".__default__")]
    end while
    expr.args = call_args
    expr.arg_names = array(len(call_args), void)
    nargs = len(call_args)
  end if

  math_callee = callee
  if math_callee == "" then math_callee = raw_name end if
  if nargs == 1 and (math_callee == "std.math.floor" or math_callee == "std.math.ceil" or math_callee == "std.math.trunc" or math_callee == "std.math.round") then
    rr_math = _emit_std_math_roundlike_intrinsic(state, math_callee, call_args[0])
    if typeof(rr_math) == "array" and len(rr_math) >= 2 and rr_math[1] == true then
      return rr_math[0]
    end if
    if typeof(rr_math) == "array" and len(rr_math) >= 1 then
      state = rr_math[0]
    end if
  end if

  // Native Thread object methods. They intentionally share member-call syntax
  // with user structs, but dispatch through the reserved OBJ_THREAD header.
  if t.ast_kind(cal) == "Member" and member_runtime and not skip_thread_method then
    mname_th = _coerce_name(try(cal.name))
    if mname_th == "" then mname_th = _coerce_name(try(cal.field)) end if
    helper_th = ""
    min_args_th = 0
    max_args_th = 0
    if mname_th == "Start" then
      helper_th = "fn_thread_start"
      max_args_th = 1
    end if
    if mname_th == "Stop" then helper_th = "fn_thread_stop" end if
    if mname_th == "Join" then
      helper_th = "fn_thread_join"
      max_args_th = 1
    end if
    if mname_th == "Status" then helper_th = "fn_thread_status" end if
    if mname_th == "IsAlive" then helper_th = "fn_thread_alive" end if
    if mname_th == "Id" then helper_th = "fn_thread_id" end if
    if mname_th == "LogicalId" then helper_th = "fn_thread_logical_id" end if
    if mname_th == "SetLogicalId" then
      helper_th = "fn_thread_set_logical_id"
      min_args_th = 1
      max_args_th = 1
    end if
    if mname_th == "Result" then helper_th = "fn_thread_result" end if
    if mname_th == "Close" then helper_th = "fn_thread_close" end if
    tgt_th = try(cal.target)
    if t.ast_is_node(tgt_th) == false then tgt_th = try(cal.obj) end if
    known_type_th = _opt_expr_known_type(state, tgt_th)
    // Concrete user types retain normal named/default argument normalization.
    if helper_th != "" and not s.startsWith(known_type_th, "struct:") then
      arg_names_th = try(expr.arg_names)
      named_th = false
      if typeof(arg_names_th) == "array" and len(arg_names_th) > 0 then
        for ani_th = 0 to len(arg_names_th) - 1
          if typeof(arg_names_th[ani_th]) == "string" then named_th = true end if
        end for
      end if
      total_th = nargs + 1
      base_th = core.alloc_expr_temps(state, total_th * 8)
      state = cg_emit_expr(state, tgt_th)
      state.asm = a.mov_rsp_disp32_rax(state.asm, base_th)
      if nargs > 0 then
        for ai_th = 0 to nargs - 1
          state = cg_emit_expr(state, call_args[ai_th])
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_th + (ai_th + 1) * 8, "rax")
        end for
      end if

      fid_th = _next_lid(state)
      l_fallback_th = "thread_method_fallback_" + fid_th
      l_bad_timeout_th = "thread_method_bad_timeout_" + fid_th
      l_done_th = "thread_method_done_" + fid_th
      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base_th)
      state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
      state.asm = a.and_r64_imm(state.asm, "r11", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_fallback_th)
      state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
      state.asm = a.jcc(state.asm, "e", l_fallback_th)
      state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rcx", 0)
      state.asm = a.cmp_r32_imm(state.asm, "r11d", c.OBJ_THREAD)
      state.asm = a.jcc(state.asm, "ne", l_fallback_th)

      // A member's spelling does not establish its receiver type. Enforce
      // Thread's signature only after the runtime header proves OBJ_THREAD.
      valid_arity_th = nargs >= min_args_th and nargs <= max_args_th
      if named_th then
        state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "Thread." + mname_th + " does not accept named arguments")
      else if not valid_arity_th then
        allowed_th = "" + min_args_th
        if max_args_th != min_args_th then allowed_th = allowed_th + " or " + max_args_th end if
        state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "Thread." + mname_th + " expects " + allowed_th + " arguments, got " + nargs)
      else
        if mname_th == "Start" then
          if nargs == 1 then
            state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base_th + 8)
            state.asm = a.mov_r32_imm32(state.asm, "r8d", 1)
          else
            state.asm = a.mov_r64_imm64(state.asm, "rdx", t.enc_void())
            state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")
          end if
        end if
        if mname_th == "SetLogicalId" then
          state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base_th + 8)
        end if
        if mname_th == "Join" then
          if nargs == 1 then
            state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base_th + 8)
            state.asm = a.mov_r64_r64(state.asm, "r11", "rdx")
            state.asm = a.and_r64_imm(state.asm, "r11", 7)
            state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
            state.asm = a.jcc(state.asm, "ne", l_bad_timeout_th)
            state.asm = a.sar_r64_imm8(state.asm, "rdx", 3)
            state.asm = a.cmp_r64_imm(state.asm, "rdx", 0)
            state.asm = a.jcc(state.asm, "l", l_bad_timeout_th)
            state.asm = a.cmp_r64_imm(state.asm, "rdx", 0x7FFFFFFF)
            state.asm = a.jcc(state.asm, "g", l_bad_timeout_th)
          else
            state.asm = a.mov_r32_imm32(state.asm, "edx", 0xFFFFFFFF)
          end if
        end if
        state.asm = a.call(state.asm, helper_th)
      end if
      state.asm = a.jmp(state.asm, l_done_th)
      state.asm = a.mark(state.asm, l_bad_timeout_th)
      state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "Thread.Join timeout must be an integer in range 0..2147483647")
      state.asm = a.jmp(state.asm, l_done_th)
      state.asm = a.mark(state.asm, l_fallback_th)
      // Reuse ordinary user/native-member dispatch without evaluating the
      // receiver or arguments twice. These slots remain published GC roots.
      receiver_th = ml.DeferredCapture("DeferredCapture", base_th, t.ast_pos(cal), t.ast_filename(cal))
      fallback_args_th = []
      if nargs > 0 then
        for ai_th = 0 to nargs - 1
          fallback_args_th = fallback_args_th + [ml.DeferredCapture("DeferredCapture", base_th + (ai_th + 1) * 8, t.ast_pos(expr), t.ast_filename(expr))]
        end for
      end if
      fallback_member_th = ml.Member("Member", receiver_th, mname_th, t.ast_pos(cal), t.ast_filename(cal))
      fallback_call_th = ml.Call("Call", fallback_member_th, fallback_args_th, arg_names_th, t.ast_pos(expr), t.ast_filename(expr))
      state = _emit_expr_call(state, fallback_call_th, true)
      state.asm = a.mark(state.asm, l_done_th)
      state = _emit_auto_errprop(state)
      state = core.free_expr_temps(state, total_th * 8)
      return state
    end if
  end if

  // OOP-style struct instance call: obj.method(args...)
  // Compile as dynamic dispatch on receiver.struct_id -> direct call of hoisted method body.
  if t.ast_kind(cal) == "Member" and member_runtime then
    mname_dyn = _coerce_name(try(cal.name))
    if mname_dyn == "" then mname_dyn = _coerce_name(try(cal.field)) end if
    tgt_dyn = try(cal.target)
    obj_dyn = try(cal.obj)
    if t.ast_is_node(tgt_dyn) == false then tgt_dyn = obj_dyn end if

    dynamic_dispatch = dynamic_dispatch_enabled(state)
    if mname_dyn != "" and ((typeof(state.struct_methods) == "array" and len(state.struct_methods) > 0) or native_semantics.active(state) or dynamic_dispatch) then
      // A concrete receiver fact makes runtime tag/type checks, struct-id
      // dispatch and the polymorphic cache redundant. It also gives a small
      // inline method to the existing source-level inliner.
      known_type_dyn = _opt_expr_known_type(state, tgt_dyn)
      known_qname_dyn = ""
      if s.startsWith(known_type_dyn, "struct:") then
        known_qname_dyn = s.substr(known_type_dyn, 7, len(known_type_dyn) - 7)
      end if
      known_method_dyn = ""
      overload_dyn = ""
      if known_qname_dyn != "" then
        methods_dyn = _state_struct_methods_get(state, known_qname_dyn)
        overload_prefix_dyn = "__ml_overload$" + mname_dyn + "$"
        overload_dyn = _method_map_get(methods_dyn, overload_prefix_dyn + len(call_args))
        known_method_dyn = overload_dyn
        if known_method_dyn == "" then known_method_dyn = _method_map_get(methods_dyn, mname_dyn) end if
      end if
      known_def_dyn = 0
      if known_method_dyn != "" then known_def_dyn = _user_function_get(state, known_method_dyn) end if
      if typeof(known_def_dyn) == "struct" then
        normalized_dyn = _normalize_declared_call_args(expr, known_def_dyn, 1)
        if normalized_dyn.ok == false then
          state.diagnostics = state.diagnostics + [normalized_dyn.message]
          state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
          return state
        end if
        call_args = normalized_dyn.args
        state = _strict_check_call(state, expr, known_def_dyn, call_args, 1)
        expr.args = call_args
        expr.arg_names = array(len(call_args), void)
        nargs = len(call_args)
      else if has_named then
        state.diagnostics = state.diagnostics + ["Named method arguments require a statically known struct receiver"]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
      total_dyn = nargs + 1
      if native_semantics.active(state) and not s.startsWith(mname_dyn, "__ml_method$") then
        return emit_native_semantic_call(state, "method:" + mname_dyn + ":" + nargs, [tgt_dyn] + call_args, expr)
      end if
      known_arity_dyn = -1
      if typeof(known_def_dyn) == "struct" and typeof(try(known_def_dyn.params)) == "array" then
        known_arity_dyn = len(known_def_dyn.params)
      end if
      polymorphic_known_dyn = t.fastmap_get(state.polymorphic_classes, known_qname_dyn, false) == true
      if known_arity_dyn == total_dyn and (overload_dyn != "" or not polymorphic_known_dyn) and not dynamic_dispatch then
        known_inline_used = 0
        if typeof(state._inline_emitted_bytes) == "struct" then
          known_inline_used = t.fastmap_get(state._inline_emitted_bytes, known_method_dyn, 0)
          if typeof(known_inline_used) != "int" then known_inline_used = 0 end if
        end if
        if state.asm.debug_enabled == false and known_inline_used < _pgo_inline_budget(state, known_method_dyn) and _function_wants_inline(known_def_dyn, state.operator_overloads_present) and _call_args_have_stack_variadic(call_args) == false and _inline_call_eligible(known_def_dyn) then
          // Only the inliner needs a synthetic receiver-plus-arguments array;
          // the common direct-call path emits from the original AST arrays.
          known_args_b = t.arr_chunk_new(total_dyn)
          known_args_b = t.arr_chunk_push(known_args_b, tgt_dyn)
          if nargs > 0 then known_args_b = t.arr_chunk_push_all(known_args_b, call_args) end if
          known_args_dyn = t.arr_chunk_finish(known_args_b)
          state = _emit_inline_call(state, known_method_dyn, known_args_dyn)
          state = _emit_auto_errprop(state)
          return state
        end if

        known_base_dyn = core.alloc_expr_temps(state, total_dyn * 8)
        if typeof(known_base_dyn) != "int" or known_base_dyn <= 0 then known_base_dyn = 0x300 end if
        state = cg_emit_expr(state, tgt_dyn)
        state.asm = a.mov_rsp_disp32_rax(state.asm, known_base_dyn)
        if nargs > 0 then
          for kai_dyn = 0 to nargs - 1
            state = cg_emit_expr(state, call_args[kai_dyn])
            state.asm = a.mov_rsp_disp32_rax(state.asm, known_base_dyn + (kai_dyn + 1) * 8)
          end for
        end if
        if total_dyn >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", known_base_dyn) end if
        if total_dyn >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", known_base_dyn + 8) end if
        if total_dyn >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", known_base_dyn + 16) end if
        if total_dyn >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", known_base_dyn + 24) end if
        if total_dyn > 4 then
          for ksi_dyn = 4 to total_dyn - 1
            state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", known_base_dyn + ksi_dyn * 8)
            state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (ksi_dyn - 4) * 8, "r11")
          end for
        end if
        state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
        state.asm = a.call(state.asm, "fn_user_" + known_method_dyn)
        state = _emit_auto_errprop(state)
        state = core.free_expr_temps(state, total_dyn * 8)
        if total_dyn > 4 then
          for kci_dyn = 4 to total_dyn - 1
            state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20 + (kci_dyn - 4) * 8, t.enc_void(), true)
          end for
        end if
        return state
      end if

      // Reuse the whole-program method/arity index at each dynamic callsite.
      cands_dyn = t.fastmap_get(state.method_candidates, mname_dyn + "$" + total_dyn, [])
      if len(cands_dyn) > 0 or (dynamic_dispatch and ml.is_interface_method(mname_dyn, nargs)) then
        fid_dyn = _next_lid(state)
        l_fail_dyn = "mcall_fail_" + fid_dyn
        l_done_dyn = "mcall_done_" + fid_dyn
        l_ic_try1_dyn = "mcall_ic_try1_" + fid_dyn
        l_ic_miss_dyn = "mcall_ic_miss_" + fid_dyn
        cache_sid0_lbl_dyn = "mcall_ic_sid0_" + fid_dyn
        cache_pad0_lbl_dyn = "mcall_ic_sid0pad_" + fid_dyn
        cache_code0_lbl_dyn = "mcall_ic_code0_" + fid_dyn
        cache_sid1_lbl_dyn = "mcall_ic_sid1_" + fid_dyn
        cache_pad1_lbl_dyn = "mcall_ic_sid1pad_" + fid_dyn
        cache_code1_lbl_dyn = "mcall_ic_code1_" + fid_dyn
        // Small closed method sets use direct calls without a writable cache;
        // larger sets retain the two-entry polymorphic inline cache.
        if len(cands_dyn) > 2 then
          state.data = d.data_pad_align(state.data, 8)
          state.data = d.data_add_u32(state.data, cache_sid0_lbl_dyn, 0xFFFFFFFF)
          state.data = d.data_add_u32(state.data, cache_pad0_lbl_dyn, 0)
          state.data = d.data_add_u64(state.data, cache_code0_lbl_dyn, 0)
          state.data = d.data_add_u32(state.data, cache_sid1_lbl_dyn, 0xFFFFFFFF)
          state.data = d.data_add_u32(state.data, cache_pad1_lbl_dyn, 0)
          state.data = d.data_add_u64(state.data, cache_code1_lbl_dyn, 0)
        end if

        base_dyn = core.alloc_expr_temps(state, total_dyn * 8)
        if typeof(base_dyn) != "int" or base_dyn <= 0 then
          base_dyn = 0x300
        end if

        // Evaluate receiver + args into temp slots (left-to-right).
        state = cg_emit_expr(state, tgt_dyn)
        state.asm = a.mov_rsp_disp32_rax(state.asm, base_dyn)
        if nargs > 0 then
          for ai_dyn = 0 to nargs - 1
            state = cg_emit_expr(state, call_args[ai_dyn])
            state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_dyn + (ai_dyn + 1) * 8, "rax")
          end for
        end if

        // Marshal args (rcx, rdx, r8, r9, then stack at rsp+0x20).
        if total_dyn >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base_dyn + 0 * 8) end if
        if total_dyn >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base_dyn + 1 * 8) end if
        if total_dyn >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", base_dyn + 2 * 8) end if
        if total_dyn >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", base_dyn + 3 * 8) end if
        dyn_stack_save_off = 0
        dyn_stack_save_count = 0
        dyn_stack_save_alloc = false
        if total_dyn > 8 then
          dyn_stack_save_count = total_dyn - 8
          dyn_stack_save_bytes = dyn_stack_save_count * 8
          dyn_stack_save_off = core.alloc_expr_temps(state, dyn_stack_save_bytes)
          if typeof(dyn_stack_save_off) == "int" and dyn_stack_save_off > 0 then
            dyn_stack_save_alloc = true
            for ssi_dyn = 0 to dyn_stack_save_count - 1
              state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x40 + ssi_dyn * 8)
              state.asm = a.mov_membase_disp_r64(state.asm, "rsp", dyn_stack_save_off + ssi_dyn * 8, "r10")
            end for
          else
            dyn_stack_save_count = 0
          end if
        end if
        if total_dyn > 4 then
          for si_dyn = 4 to total_dyn - 1
            state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base_dyn + si_dyn * 8)
            disp_dyn = 0x20 + (si_dyn - 4) * 8
            state.asm = a.mov_membase_disp_r64(state.asm, "rsp", disp_dyn, "r10")
          end for
        end if

        // Receiver must be struct ptr.
        state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_dyn)
        state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
        state.asm = a.and_r64_imm(state.asm, "r10", 7)
        state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
        state.asm = a.jcc(state.asm, "ne", l_fail_dyn)
        state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 0)
        state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_STRUCT)
        state.asm = a.jcc(state.asm, "ne", l_fail_dyn)
        // Keep argument registers intact (rdx carries arg1); use r10d for dispatch id.
        state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)

        if dynamic_dispatch then
          l_static_dyn = "mcall_static_" + fid_dyn
          state.asm = a.cmp_r32_imm(state.asm, "r10d", shared_runtime.DYNAMIC_TYPE_FIRST)
          state.asm = a.jcc(state.asm, "b", l_static_dyn)
          state.asm = a.cmp_r32_imm(state.asm, "r10d", shared_runtime.DYNAMIC_TYPE_LIMIT)
          state.asm = a.jcc(state.asm, "ae", l_static_dyn)
          state = shared_runtime.emit_dynamic_lookup(state, "s:method:" + mname_dyn + ":" + nargs, "r10")
          state.asm = a.test_r64_r64(state.asm, "rax", "rax")
          state.asm = a.jcc(state.asm, "e", l_fail_dyn)
          call_registers = ["rcx", "rdx", "r8", "r9"]
          register_count = total_dyn
          if register_count > 4 then register_count = 4 end if
          for arg_index = 0 to register_count - 1
            state.asm = a.mov_r64_membase_disp(state.asm, call_registers[arg_index], "rsp", base_dyn + arg_index * 8)
          end for
          state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
          state.asm = a.call_rax(state.asm)
          state.asm = a.jmp(state.asm, l_done_dyn)
          state.asm = a.mark(state.asm, l_static_dyn)
        end if

        // Native module type IDs are relocated at attach time, so their
        // runtime order need not match the balanced search's local ordering.
        if len(cands_dyn) >= 1 and (len(cands_dyn) <= 2 or state.native_module_mode) then
          for small_i_dyn = 0 to len(cands_dyn) - 1
            small_candidate_dyn = cands_dyn[small_i_dyn]
            small_sid_dyn = small_candidate_dyn[0]
            small_fn_dyn = _coerce_name(small_candidate_dyn[1])
            small_last_dyn = small_i_dyn == len(cands_dyn) - 1
            small_next_dyn = l_fail_dyn
            if not small_last_dyn then small_next_dyn = "mcall_small_next_" + fid_dyn + "_" + small_i_dyn end if
            state = native_semantics.type_cmp(state, "r10d", "struct", small_sid_dyn)
            state.asm = a.jcc(state.asm, "ne", small_next_dyn)
            state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
            state.asm = a.call(state.asm, "fn_user_" + small_fn_dyn)
            state.asm = a.jmp(state.asm, l_done_dyn)
            if not small_last_dyn then state.asm = a.mark(state.asm, small_next_dyn) end if
          end for
        else if len(cands_dyn) > 2 then
          // Small polymorphic inline cache: primary + secondary struct_id/code pair.
          state.asm = a.mov_eax_rip_dword(state.asm, cache_sid0_lbl_dyn)
          state.asm = a.cmp_r32_r32(state.asm, "r10d", "eax")
          state.asm = a.jcc(state.asm, "ne", l_ic_try1_dyn)
          state.asm = a.mov_rax_rip_qword(state.asm, cache_code0_lbl_dyn)
          state.asm = a.test_r64_r64(state.asm, "rax", "rax")
          state.asm = a.jcc(state.asm, "e", l_ic_try1_dyn)
          state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
          state.asm = a.call_rax(state.asm)
          state.asm = a.jmp(state.asm, l_done_dyn)

          state.asm = a.mark(state.asm, l_ic_try1_dyn)
          state.asm = a.mov_eax_rip_dword(state.asm, cache_sid1_lbl_dyn)
          state.asm = a.cmp_r32_r32(state.asm, "r10d", "eax")
          state.asm = a.jcc(state.asm, "ne", l_ic_miss_dyn)
          state.asm = a.mov_rax_rip_qword(state.asm, cache_code1_lbl_dyn)
          state.asm = a.test_r64_r64(state.asm, "rax", "rax")
          state.asm = a.jcc(state.asm, "e", l_ic_miss_dyn)
          state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
          state.asm = a.call_rax(state.asm)
          state.asm = a.jmp(state.asm, l_done_dyn)

          state.asm = a.mark(state.asm, l_ic_miss_dyn)
          state = _emit_method_candidate_search(state, cands_dyn, 0, len(cands_dyn) - 1, fid_dyn, l_fail_dyn)

          for ci_dyn2 = 0 to len(cands_dyn) - 1
            c_dyn2 = cands_dyn[ci_dyn2]
            sid_dyn3 = -1
            fnq_dyn3 = ""
            if typeof(c_dyn2) == "array" and len(c_dyn2) >= 2 then
              if typeof(c_dyn2[0]) == "int" then sid_dyn3 = c_dyn2[0] end if
              fnq_dyn3 = _coerce_name(c_dyn2[1])
            end if
            if sid_dyn3 < 0 or fnq_dyn3 == "" then continue end if
            l_case_dyn2 = "mcall_case_" + fid_dyn + "_" + sid_dyn3
            state.asm = a.mark(state.asm, l_case_dyn2)
            state.asm = a.mov_eax_rip_dword(state.asm, cache_sid0_lbl_dyn)
            state.asm = a.mov_rip_dword_eax(state.asm, cache_sid1_lbl_dyn)
            state.asm = a.mov_rax_rip_qword(state.asm, cache_code0_lbl_dyn)
            state.asm = a.mov_rip_qword_rax(state.asm, cache_code1_lbl_dyn)
            state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
            state.asm = a.mov_rip_dword_eax(state.asm, cache_sid0_lbl_dyn)
            state.asm = a.lea_rax_rip(state.asm, "fn_user_" + fnq_dyn3)
            state.asm = a.mov_rip_qword_rax(state.asm, cache_code0_lbl_dyn)
            state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
            state.asm = a.call(state.asm, "fn_user_" + fnq_dyn3)
            state.asm = a.jmp(state.asm, l_done_dyn)
          end for

        end if

        state.asm = a.mark(state.asm, l_fail_dyn)
        state = _emit_make_error_const(state, c.ERR_METHOD_NOT_FOUND, "No matching method '" + mname_dyn + "' for receiver")
        state.asm = a.mark(state.asm, l_done_dyn)
        state = _emit_auto_errprop(state)
        if dyn_stack_save_count > 0 then
          for ssi_dyn2 = 0 to dyn_stack_save_count - 1
            state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", dyn_stack_save_off + ssi_dyn2 * 8)
            state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40 + ssi_dyn2 * 8, "r10")
          end for
          if dyn_stack_save_alloc then
            state = core.release_expr_temps(state, dyn_stack_save_count * 8)
          end if
        end if
        state = core.free_expr_temps(state, total_dyn * 8)
        if total_dyn > 4 then
          for clear_dyn = 4 to total_dyn - 1
            state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20 + (clear_dyn - 4) * 8, t.enc_void(), true)
          end for
        end if
        return state
      end if
    end if
  end if

  // Thread(function[, logicalId]): create a real OS thread over the shared heap.
  // Entry points are capture-free, top-level functions with zero or one parameter.
  if callee == "Thread" or raw_name == "Thread" then
    if nargs < 1 or nargs > 2 then
      state.diagnostics = state.diagnostics + ["Thread expects 1 function and an optional logical id, got " + nargs + " arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    fn_qn_th = _qname_of(state, call_args[0])
    if fn_qn_th != "" then fn_qn_th = _apply_import_alias(state, fn_qn_th) end if
    fn_def_th = 0
    if fn_qn_th != "" then fn_def_th = _user_function_get(state, fn_qn_th) end if
    if typeof(fn_def_th) != "struct" then
      state.diagnostics = state.diagnostics + ["Thread expects a top-level function name"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    params_th = try(fn_def_th.params)
    entry_arity_th = 0
    if typeof(params_th) == "array" then entry_arity_th = len(params_th) end if
    if entry_arity_th > 1 then
      state.diagnostics = state.diagnostics + ["Thread entry function '" + fn_qn_th + "' must have zero or one parameter"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    captures_th = try(fn_def_th._ml_captures)
    if typeof(captures_th) == "array" and len(captures_th) > 0 then
      state.diagnostics = state.diagnostics + ["Thread entry function '" + fn_qn_th + "' must not capture local variables"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    if nargs == 2 then
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
    else
      state.asm = a.mov_r64_imm64(state.asm, "r8", t.enc_void())
    end if
    state.asm = a.lea_rax_rip(state.asm, "fn_user_" + fn_qn_th)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r32_imm32(state.asm, "edx", entry_arity_th)
    state.asm = a.call(state.asm, "fn_thread_new")
    return state
  end if

  if callee == "threadStopRequested" or raw_name == "threadStopRequested" then
    if nargs != 0 then
      state.diagnostics = state.diagnostics + ["threadStopRequested expects no arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    state.asm = a.call(state.asm, "fn_thread_stop_requested")
    return state
  end if

  if callee == "threadLogicalId" or raw_name == "threadLogicalId" then
    if nargs != 0 then
      state.diagnostics = state.diagnostics + ["threadLogicalId expects no arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    state.asm = a.call(state.asm, "fn_thread_current_logical_id")
    return state
  end if

  if callee == "threadSleep" or raw_name == "threadSleep" then
    if nargs != 1 then
      state.diagnostics = state.diagnostics + ["threadSleep expects 1 argument, got " + nargs]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    state = cg_emit_expr(state, call_args[0])
    lid_sleep = _next_lid(state)
    l_type_ok_sleep = "thsleep_type_ok_" + lid_sleep
    l_bad_range_sleep = "thsleep_bad_range_" + lid_sleep
    l_done_sleep = "thsleep_done_" + lid_sleep
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.and_r64_imm(state.asm, "r11", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_type_ok_sleep)
    state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "threadSleep expects an integer millisecond value")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_done_sleep)
    state.asm = a.mark(state.asm, l_type_ok_sleep)
    state.asm = a.sar_rax_imm8(state.asm, 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_bad_range_sleep)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_bad_range_sleep)
    state.asm = a.mov_r32_r32(state.asm, "r12d", "eax")
    state = mem.emit_gc_release_handoffs(state)
    threaded_native_sleep = state.native_threads_possible
    if threaded_native_sleep then state.asm = a.call(state.asm, "fn_gc_native_enter") end if
    state.asm = a.mov_r32_r32(state.asm, "ecx", "r12d")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
    state.asm = a.call_rax(state.asm)
    if threaded_native_sleep then state.asm = a.call(state.asm, "fn_gc_native_leave") end if
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_done_sleep)
    state.asm = a.mark(state.asm, l_bad_range_sleep)
    state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "threadSleep milliseconds must be in range 0..2147483647")
    state = _emit_auto_errprop(state)
    state.asm = a.mark(state.asm, l_done_sleep)
    return state
  end if

  // Type-qualified helper instance method call without receiver:
  // allow `S.helper(x)` if helper does not use `this`.
  if callee != "" and _is_instance_method_qname(state, callee) then
    fnh = _user_function_get(state, callee)
    if typeof(fnh) == "struct" then
      expected_h = 0
      if typeof(fnh.params) == "array" then expected_h = len(fnh.params) end if
      if nargs == expected_h - 1 then
        if _fn_uses_this(fnh) == false then
          call_args = [0] + call_args
          nargs = len(call_args)
        else
          state.diagnostics = state.diagnostics + [
            "Cannot call instance method '" + callee + "' without receiver because it uses 'this'."
          ]
          state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
          return state
        end if
      else
        if nargs != expected_h then
          exp_implicit = expected_h - 1
          if exp_implicit < 0 then exp_implicit = 0 end if
          state.diagnostics = state.diagnostics + [
            "Method " + callee + " expects either " + exp_implicit + " args (implicit receiver) or " + expected_h + " args (explicit receiver), got " + nargs
          ]
          state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
          return state
        end if
      end if
    end if
  end if

  early_call = _emit_expr_call_early_builtins(state, callee, raw_name, call_args, nargs)
  if typeof(early_call) == "array" and len(early_call) >= 2 then
    state = early_call[0]
    if early_call[1] == true then return state end if
  end if

  return _emit_expr_call_generic(state, cal, callee, raw_name, call_args, nargs, member_runtime, raw_class_constructor)
end function

/// Lower emit expr call early builtins expression behavior to native x64.
/// @internal
function _emit_packed_i32_access(state, args, store)
  lid = _next_lid(state)
  bad_type = "packed_i32_type_" + lid
  bad_index = "packed_i32_index_" + lid
  bad_value = "packed_i32_value_" + lid
  done = "packed_i32_done_" + lid
  bytes_needed = len(args) * 8
  base = core.alloc_expr_temps(state, bytes_needed)
  for i = 0 to len(args) - 1
    state = cg_emit_expr(state, args[i])
    state.asm = a.mov_rsp_disp32_rax(state.asm, base + i * 8)
  end for

  // Reload the rooted buffer after all argument expressions have run.
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "e", bad_type)
  state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", bad_type)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", bad_type)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base + 8)
  state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", bad_type)
  if store then
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", base + 16)
    state.asm = a.mov_r64_r64(state.asm, "r10", "r8")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", bad_type)
  end if
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 2)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  nonnegative = "packed_i32_nonnegative_" + lid
  state.asm = a.jcc(state.asm, "ge", nonnegative)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.mark(state.asm, nonnegative)
  // The full-width unsigned comparison rejects both sides of the bounds.
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "ae", bad_index)
  if store then
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.cmp_r64_imm(state.asm, "r8", -2147483648)
    state.asm = a.jcc(state.asm, "l", bad_value)
    state.asm = a.cmp_r64_imm(state.asm, "r8", 2147483647)
    state.asm = a.jcc(state.asm, "g", bad_value)
    state.asm = a.mov_mem_bis_r32(state.asm, "r11", "rcx", 4, 8, "r8d")
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  else
    state.asm = a.mov_r32_mem_bis(state.asm, "eax", "r11", "rcx", 4, 8)
    // Sign-extend the dword and shift it into tagged-int position.
    state.asm = a.shl_rax_imm8(state.asm, 32)
    state.asm = a.sar_rax_imm8(state.asm, 29)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  end if
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, bad_type)
  state = _emit_make_error_const(state, c.ERR_TYPE_GUARD, "Int32Array access requires bytes and integer arguments")
  state = _emit_auto_errprop(state)
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, bad_index)
  state = _emit_make_error_const(state, c.ERR_INDEX_OOB, "Int32Array index out of bounds")
  state = _emit_auto_errprop(state)
  if store then
    state.asm = a.jmp(state.asm, done)
    state.asm = a.mark(state.asm, bad_value)
    state = _emit_make_error_const(state, c.ERR_TYPE_GUARD, "Int32Array element requires a signed 32-bit integer")
    state = _emit_auto_errprop(state)
  end if
  state.asm = a.mark(state.asm, done)
  return core.free_expr_temps(state, bytes_needed)
end function

/// Emit direct native builtin calls before trying generic dispatch.
/// @internal
function _emit_expr_call_early_builtins(state, callee, raw_name, call_args, nargs)
  if raw_name == "__ml_packed_i32_get" or raw_name == "__ml_packed_i32_set" then
    store = raw_name == "__ml_packed_i32_set"
    expected = 2
    if store then expected = 3 end if
    if nargs != expected then
      state.diagnostics = state.diagnostics + [raw_name + " received the wrong number of arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    return [_emit_packed_i32_access(state, call_args, store), true]
  end if
  // Native string/bytes helpers use the same compact ABI path as the Python
  // compiler.  Keeping this ahead of generic value-call dispatch is important:
  // these names are compiler intrinsics, not rebindable MiniLang functions.
  native_helper = _emit_native_value_helper_call(state, callee, raw_name, call_args, nargs)
  if typeof(native_helper) == "array" and len(native_helper) >= 2 then
    state = native_helper[0]
    if native_helper[1] == true then return [state, true] end if
  end if

  // Checksum, constant-time comparison, and CPU dispatch intrinsics remain
  // special forms so unused programs do not pull in tables or helper code.
  if callee == "nativeCrc32c" or raw_name == "nativeCrc32c" or callee == "nativeCrc32" or raw_name == "nativeCrc32" then
    if nargs != 4 then
      state.diagnostics = state.diagnostics +["native CRC functions expect exactly 4 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    tmp_crc = core.alloc_expr_temps(state, 32)
    tmp_crc_ok = typeof(tmp_crc) == "int" and tmp_crc > 0
    if not tmp_crc_ok then tmp_crc = 0x300 end if
    for crci = 0 to 3
      state = cg_emit_expr(state, call_args[crci])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_crc + crci * 8, "rax")
    end for
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", tmp_crc)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_crc + 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_crc + 16)
    state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", tmp_crc + 24)
    if callee == "nativeCrc32c" or raw_name == "nativeCrc32c" then
      state.asm = a.call(state.asm, "fn_native_crc32c")
    else
      state.asm = a.call(state.asm, "fn_native_crc32")
    end if
    if tmp_crc_ok then state = core.free_expr_temps(state, 32) end if
    return [state, true]
  end if

  if callee == "bytesConstantTimeEquals" or raw_name == "bytesConstantTimeEquals" then
    if nargs != 2 then
      state.diagnostics = state.diagnostics +["bytesConstantTimeEquals() expects exactly 2 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    tmp_ct = core.alloc_expr_temps(state, 16)
    tmp_ct_ok = typeof(tmp_ct) == "int" and tmp_ct > 0
    if not tmp_ct_ok then tmp_ct = 0x300 end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_ct, "rax")
    state = cg_emit_expr(state, call_args[1])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_ct + 8, "rax")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", tmp_ct)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_ct + 8)
    state.asm = a.call(state.asm, "fn_bytes_constant_time_eq")
    if tmp_ct_ok then state = core.free_expr_temps(state, 16) end if
    return [state, true]
  end if

  if callee == "runtimeCpuFeatures" or raw_name == "runtimeCpuFeatures" then
    if nargs != 0 then state.diagnostics = state.diagnostics +["runtimeCpuFeatures() expects no arguments"] end if
    if nargs == 0 then state.asm = a.call(state.asm, "fn_runtime_cpu_features") else state.asm = a.mov_rax_imm64(state.asm, t.enc_void()) end if
    return [state, true]
  end if
  if callee == "runtimeCpuActiveFeatures" or raw_name == "runtimeCpuActiveFeatures" then
    if nargs != 0 then state.diagnostics = state.diagnostics +["runtimeCpuActiveFeatures() expects no arguments"] end if
    if nargs == 0 then state.asm = a.call(state.asm, "fn_runtime_cpu_active_features") else state.asm = a.mov_rax_imm64(state.asm, t.enc_void()) end if
    return [state, true]
  end if
  if callee == "runtimeCpuSetMask" or raw_name == "runtimeCpuSetMask" then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["runtimeCpuSetMask() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_runtime_cpu_set_mask")
    return [state, true]
  end if

  if callee == "nativeIsBinaryStruct" or callee == "nativeBinaryPtr" or callee == "nativeBinarySize" or callee == "nativeBinaryOffset" or callee == "nativeBinaryRefOffset" or raw_name == "nativeIsBinaryStruct" or raw_name == "nativeBinaryPtr" or raw_name == "nativeBinarySize" or raw_name == "nativeBinaryOffset" or raw_name == "nativeBinaryRefOffset" then
    native_name = raw_name
    if native_name == "" then native_name = callee end if
    is_offset = native_name == "nativeBinaryOffset"
    is_ref_offset = native_name == "nativeBinaryRefOffset"
    expected_native = 1
    if is_offset or is_ref_offset then expected_native = 2 end if
    if nargs != expected_native then
      state.diagnostics = state.diagnostics + [native_name + "() expects " + expected_native + " argument(s)"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(0))
      return [state, true]
    end if
    field_native = ""
    if is_offset then
      if t.ast_kind(call_args[1]) != "Str" then
        state.diagnostics = state.diagnostics + ["nativeBinaryOffset() requires a literal field name"]
      else
        field_native = t.ast_value(call_args[1])
      end if
    end if
    if native_semantics.active(state) then
      if is_offset then
        if native_semantics._member_name(field_native) then
          return [emit_native_semantic_call(state, "binary:offset:" + field_native, [call_args[0]], call_args[0]), true]
        end if
      else
        operation = ""
        for each candidate in ["is", "ptr", "size", "ref"]
          if native_semantics.binary_builtin(candidate) == native_name then operation = candidate end if
        end for
        return [emit_native_semantic_call(state, "binary:" + operation, call_args, call_args[0]), true]
      end if
    end if
    state = cg_emit_expr(state, call_args[0])
    if is_ref_offset then
      object_off_native = core.alloc_expr_temps(state, 8)
      state.asm = a.mov_rsp_disp32_rax(state.asm, object_off_native)
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_r64_r64(state.asm, "r13", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", object_off_native)
      state = core.free_expr_temps(state, 8)
    end if
    lid_native = _next_lid(state)
    miss_native = "binary_native_miss_" + lid_native
    done_native = "binary_native_done_" + lid_native
    if is_ref_offset then
      state.asm = a.mov_r64_r64(state.asm, "r10", "r13")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", miss_native)
      state.asm = a.sar_r64_imm8(state.asm, "r13", 3)
    end if
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.and_r64_imm(state.asm, "r11", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", miss_native)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", miss_native)
    state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r11d", c.OBJ_STRUCT)
    state.asm = a.jcc(state.asm, "ne", miss_native)
    state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 4)
    if typeof(state.extern_abi_structs) == "array" then
      for each layout in state.extern_abi_structs
        if try(layout.is_binary) != true then continue end if
        binary_field = 0
        if is_offset then binary_field = binary_field_layout(state, layout.qname, field_native) end if
        if is_offset and typeof(binary_field) != "array" then continue end if
        sid_native = _state_struct_id_get(state, layout.qname, -1)
        if sid_native < 0 then continue end if
        arm_native = "binary_native_arm_" + lid_native + "_" + sid_native
        next_native = "binary_native_next_" + lid_native + "_" + sid_native
        state = native_semantics.type_cmp(state, "r11d", "struct", sid_native)
        state.asm = a.jcc(state.asm, "e", arm_native)
        state.asm = a.jmp(state.asm, next_native)
        state.asm = a.mark(state.asm, arm_native)
        if native_name == "nativeIsBinaryStruct" then
          state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
        else if native_name == "nativeBinaryPtr" then
          state.asm = a.add_rax_imm8(state.asm, 8)
          state.asm = a.shl_rax_imm8(state.asm, 3)
          state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
        else if is_offset then
          state.asm = a.mov_rax_imm64(state.asm, t.enc_int(binary_field[1] - 8))
        else if is_ref_offset then
          ref_index_native = 0
          if len(layout.types) > 0 then
            for ref_field_native = 0 to len(layout.types) - 1
              ref_type_native = s.toLowerAscii(layout.types[ref_field_native])
              if ref_type_native == "bytes" or ref_type_native == "string" or ref_type_native == "array" or s.startsWith(ref_type_native, "array<") then
                ref_next_native = "binary_native_ref_next_" + lid_native + "_" + sid_native + "_" + ref_index_native
                state.asm = a.cmp_r64_imm(state.asm, "r13", ref_index_native)
                state.asm = a.jcc(state.asm, "ne", ref_next_native)
                state.asm = a.mov_rax_imm64(state.asm, t.enc_int(layout.offsets[ref_field_native]))
                state.asm = a.jmp(state.asm, done_native)
                state.asm = a.mark(state.asm, ref_next_native)
                ref_index_native = ref_index_native + 1
              end if
            end for
          end if
          state.asm = a.jmp(state.asm, miss_native)
        else
          state.asm = a.mov_rax_imm64(state.asm, t.enc_int(layout.size))
        end if
        state.asm = a.jmp(state.asm, done_native)
        state.asm = a.mark(state.asm, next_native)
      end for
    end if
    state.asm = a.mark(state.asm, miss_native)
    miss_value = t.enc_int(0)
    if is_offset or is_ref_offset then miss_value = t.enc_int(-1) end if
    if native_name == "nativeIsBinaryStruct" then miss_value = t.enc_bool(false) end if
    state.asm = a.mov_rax_imm64(state.asm, miss_value)
    state.asm = a.mark(state.asm, done_native)
    return [state, true]
  end if

  if callee == "nativePointerRead" or callee == "nativePointerWrite" or raw_name == "nativePointerRead" or raw_name == "nativePointerWrite" then
    native_name = raw_name
    if native_name == "" then native_name = callee end if
    write = native_name == "nativePointerWrite"
    expected = 1
    temp_size = 8
    if write then
      expected = 2
      temp_size = 16
    end if
    if state.target != "macos-arm64" then
      state.diagnostics = state.diagnostics + [native_name + "() requires the macos-arm64 target"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    if nargs != expected then
      state.diagnostics = state.diagnostics + [native_name + "() expects " + expected + " arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    lid = _next_lid(state)
    fail = "ptr_access_fail_" + lid
    done = "ptr_access_done_" + lid
    slots = core.alloc_expr_temps(state, temp_size)
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", slots, "rax")
    if write then
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", slots + 8, "rax")
    end if
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", slots)
    state = _emit_native_pointer_value(state, fail)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", fail)
    if write then
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", slots + 8)
      state = _emit_native_pointer_value(state, fail)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 0, "rax")
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 0)
      state.asm = a.call(state.asm, "fn_box_native_pointer")
    end if
    state.asm = a.jmp(state.asm, done)
    state.asm = a.mark(state.asm, fail)
    state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, native_name + ": expected native pointers and a non-null address")
    state.asm = a.mark(state.asm, done)
    state = core.free_expr_temps(state, temp_size)
    return [state, true]
  end if

  if callee == "__ml_native_shared" or raw_name == "__ml_native_shared" then
    operation = void
    if nargs > 0 then
      constant = _opt_try_const_value(state, call_args[0])
      if typeof(constant) == "struct" and constant.ok then operation = constant.value end if
    end if
    if nargs != 4 or (operation != "dependency" and operation != "bind" and operation != "initialize" and operation != "factory" and operation != "type" and operation != "method") then
      state.diagnostics = state.diagnostics + ["__ml_native_shared requires a literal operation and three operands"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    if state.library_mode or len(state.native_imports) == 0 then
      state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Shared plugin loading requires a host with compiled native imports")
      state = _emit_auto_errprop(state)
      return [state, true]
    end if
    if not d.data_has_label(state.data, "ml_dynamic_managed_seen") then
      state.data = d.data_add_u64(state.data, "ml_dynamic_managed_seen", 0)
    end if
    offset = core.alloc_expr_temps(state, 24)
    for index = 0 to 2
      state = cg_emit_expr(state, call_args[index + 1])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", offset + index * 8, "rax")
    end for
    lid = _next_lid(state)
    invalid = "native_shared_invalid_" + lid
    finished = "native_shared_done_" + lid
    registers = ["rcx", "rdx", "r9"]
    if operation == "method" then registers = ["rcx", "rdx"] end if
    for index = 0 to len(registers) - 1
      reg = registers[index]
      state.asm = a.mov_r64_membase_disp(state.asm, reg, "rsp", offset + index * 8)
      state.asm = a.mov_r64_r64(state.asm, "r11", reg)
      state.asm = a.and_r64_imm(state.asm, "r11", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", invalid)
      state.asm = a.sar_r64_imm8(state.asm, reg, 3)
    end for
    state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
    state.asm = a.jcc(state.asm, "le", invalid)
    if operation == "dependency" then
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rcx")
      state.asm = a.lea_r64_rip(state.asm, "rcx", "ml_native_host_symbols")
      state.asm = a.call(state.asm, "ml_native_lookup_symbol")
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    else if operation == "bind" then
      state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
      state.asm = a.lea_r64_rip(state.asm, "rdx", "ml_native_host_symbols")
      state.asm = a.call(state.asm, "ml_native_bind_dynamic_descriptor")
    else if operation == "initialize" then
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rcx", 64)
      state.asm = a.call_rax(state.asm)
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rcx", 48)
      state.asm = a.call(state.asm, "ml_native_lookup_symbol")
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "e", invalid)
      if operation == "type" then
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 0)
        state.asm = a.shl_rax_imm8(state.asm, 3)
        state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      else
        if operation == "method" then
          state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", offset + 16)
        end if
        state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
        state.asm = a.call_rax(state.asm)
      end if
    end if
    state.asm = a.jmp(state.asm, finished)
    state.asm = a.mark(state.asm, invalid)
    state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Invalid shared native plugin operation or missing entry point")
    state.asm = a.mark(state.asm, finished)
    state = core.free_expr_temps(state, 24)
    state = _emit_auto_errprop(state)
    return [state, true]
  end if

  if (callee == "nativeCall" or raw_name == "nativeCall") and state.target != "macos-arm64" then
    state = _emit_native_call(state, call_args, 0)
    return [state, true]
  end if

  if callee == "__ml_native_call0" or raw_name == "__ml_native_call0" then
    if nargs != 1 or (state.target != "windows-x64" and state.target != "linux-x64") then
      state.diagnostics = state.diagnostics + ["__ml_native_call0 requires one address on Windows or Linux x64"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    slot = core.alloc_expr_temps(state, 8)
    state = cg_emit_expr(state, call_args[0])
    lid = _next_lid(state)
    invalid = "native_call0_invalid_" + lid
    finished = "native_call0_done_" + lid
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.and_r64_imm(state.asm, "r11", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", invalid)
    state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
    state.asm = a.jcc(state.asm, "le", invalid)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", slot, "rax")
    threaded = state.native_threads_possible
    if threaded then
      state.used_helpers = state.used_helpers + ["fn_gc_native_enter", "fn_gc_native_leave"]
      state = mem.emit_gc_release_handoffs(state)
      state.asm = a.call(state.asm, "fn_gc_native_enter")
    end if
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", slot)
    state.asm = a.sar_rax_imm8(state.asm, 3)
    // SysV callees may overwrite these Win64 nonvolatile registers.
    if state.is_elf_target then
      state.asm = a.sub_rsp_imm32(state.asm, 176)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0, "rdi")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 8, "rsi")
      for index = 0 to 9
        state.asm = a.movdqu_membase_disp_xmm(state.asm, "rsp", 16 + index * 16, "xmm" + (index + 6))
      end for
    end if
    state.asm = a.call_rax(state.asm)
    if state.is_elf_target then
      state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rsp", 0)
      state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "rsp", 8)
      for index = 0 to 9
        state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm" + (index + 6), "rsp", 16 + index * 16)
      end for
      state.asm = a.add_rsp_imm32(state.asm, 176)
    end if
    if threaded then state.asm = a.call(state.asm, "fn_gc_native_leave") end if
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
    state.asm = a.jcc(state.asm, "ne", invalid)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.jmp(state.asm, finished)
    state.asm = a.mark(state.asm, invalid)
    state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Invalid native call address or result")
    state.asm = a.mark(state.asm, finished)
    state = core.free_expr_temps(state, 8)
    state = _emit_auto_errprop(state)
    return [state, true]
  end if

  // Builtin nativeBytesPtr(bytes) -> native pointer to the bytes payload.
  if (callee == "nativeBytesPtr" or raw_name == "nativeBytesPtr") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["nativeBytesPtr() expects 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(0))
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    lid_nb = _next_lid(state)
    l_ok_nb = "native_bytes_ptr_ok_" + lid_nb
    l_null_nb = "native_bytes_ptr_null_" + lid_nb
    l_done_nb = "native_bytes_ptr_done_" + lid_nb
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.and_r64_imm(state.asm, "r11", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_null_nb)
    state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r11d", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_null_nb)
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rax", 8)
    state.asm = a.jmp(state.asm, l_ok_nb)
    state.asm = a.mark(state.asm, l_null_nb)
    state.asm = a.xor_eax_eax(state.asm)
    state.asm = a.mark(state.asm, l_ok_nb)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    state.asm = a.mark(state.asm, l_done_nb)
    return [state, true]
  end if

  // Builtin nativeRawValue(value) -> MiniLang int containing the raw tagged value.
  if (callee == "nativeRawValue" or raw_name == "nativeRawValue") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["nativeRawValue() expects 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    return [state, true]
  end if

  // Builtin nativeValueFromRaw(int) -> MiniLang value represented by that raw word.
  if (callee == "nativeValueFromRaw" or raw_name == "nativeValueFromRaw") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["nativeValueFromRaw() expects 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    lid_nv = _next_lid(state)
    l_ok_nv = "native_value_from_raw_ok_" + lid_nv
    l_done_nv = "native_value_from_raw_done_" + lid_nv
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.and_r64_imm(state.asm, "r11", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_ok_nv)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.jmp(state.asm, l_done_nv)
    state.asm = a.mark(state.asm, l_ok_nv)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mark(state.asm, l_done_nv)
    return [state, true]
  end if

  if callee == "nativeCallbackWithContext" or raw_name == "nativeCallbackWithContext" then
    if state.target != "macos-arm64" or (nargs != 2 and nargs != 3) then
      state.diagnostics = state.diagnostics + ["nativeCallbackWithContext expects a callable, C signature and optional context index on macos-arm64"]
      a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    mode = ""
    mode_cv = _opt_try_const_value(state, call_args[1])
    if typeof(mode_cv) == "struct" and mode_cv.ok and typeof(mode_cv.value) == "string" then mode = s.toLowerAscii(mode_cv.value) end if
    context_index = 0
    if nargs == 3 then
      context_cv = _opt_try_const_value(state, call_args[2])
      if typeof(context_cv) == "struct" and context_cv.ok and typeof(context_cv.value) == "int" then
        context_index = context_cv.value
      else
        context_index = -1
      end if
    end if
    state = darwincb.emit_context_callback(state, call_args[0], mode, context_index, cg_emit_expr, _emit_extern_arg_to_native, _emit_extern_ret_from_native, _emit_make_error_const)
    return [state, true]
  end if

  if callee == "nativeCall" or raw_name == "nativeCall" then
    if state.target != "macos-arm64" then
      state.diagnostics = state.diagnostics + ["nativeCall currently requires macos-arm64"]
      a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    mode = ""
    if nargs >= 2 then
      mode_cv = _opt_try_const_value(state, call_args[1])
      if typeof(mode_cv) == "struct" and mode_cv.ok and typeof(mode_cv.value) == "string" then mode = s.toLowerAscii(mode_cv.value) end if
    end if
    state = darwincb.emit_indirect_call(state, call_args, mode, cg_emit_expr, _emit_extern_arg_to_native, _emit_extern_ret_from_native, _emit_make_error_const)
    return [state, true]
  end if

  // Builtin nativeCallback(fn, "wndproc") -> native function pointer.
  if (callee == "nativeCallback" or raw_name == "nativeCallback") then
    if nargs != 2 then
      state.diagnostics = state.diagnostics +["nativeCallback() expects 2 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    fn_qn = _native_callback_resolve_user_fn(state, call_args[0])
    if fn_qn == "" then
      state.diagnostics = state.diagnostics +["nativeCallback: first argument must be a top-level MiniLang function"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    mode_cv = _opt_try_const_value(state, call_args[1])
    mode = ""
    if typeof(mode_cv) == "struct" and mode_cv.ok and typeof(mode_cv.value) == "string" then
      mode = s.toLowerAscii(mode_cv.value)
    end if
    if state.target == "macos-arm64" and s.startsWith(mode, "c:") then
      callback_fn = _user_function_get(state, fn_qn)
      state = darwincb.emit_callback(state, fn_qn, mode, call_args[0], callback_fn, _emit_extern_ret_from_native, _emit_extern_arg_to_native)
      return [state, true]
    end if
    if state.target == "windows-x64" and (mode == "wndproc" or mode == "wndProc") then
      state = _emit_native_callback_wndproc(state, fn_qn)
      return [state, true]
    end if
    sig = _native_signature(call_args[1], true)
    if typeof(sig) == "array" then
      state = _emit_typed_native_callback(state, fn_qn, sig)
      return [state, true]
    end if
    state.diagnostics = state.diagnostics +["nativeCallback: unsupported callback ABI '" + mode + "'"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  // Builtin toNumber(x)
  if (callee == "toNumber" or raw_name == "toNumber") and nargs == 1 then
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_toNumber")
    return [state, true]
  end if

  // Builtin toFloat(x): parse/coerce numerics but preserve exact
  // integer-valued floats as floats instead of normalizing them to TAG_INT.
  if (callee == "toFloat" or raw_name == "toFloat") and nargs == 1 then
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_toFloat")
    return [state, true]
  end if

  // Builtin typeof/typeName must handle type identifiers without evaluating them as variables.
  if (callee == "typeof" or raw_name == "typeof") and nargs == 1 then
    arg0 = call_args[0]
    known_ty = _opt_try_known_type_label(state, arg0, false)
    if known_ty != "" then
      if _opt_type_query_can_elide_evaluation(arg0) == false then state = cg_emit_expr(state, arg0) end if
      state.asm = a.mark(state.asm, "known_type_label_fast_" + _next_lid(state))
      state.asm = a.lea_rax_rip(state.asm, known_ty)
      return [state, true]
    end if
    arg_name = _type_query_qname(state, arg0)
    if arg_name != "" then arg_name = _apply_import_alias(state, arg_name) end if
    if arg_name != "" then
      flds0 = _state_struct_fields_get(state, arg_name)
      if typeof(flds0) == "array" then
        state.asm = a.lea_rax_rip(state.asm, "obj_type_struct")
        return [state, true]
      end if
      if _state_enum_id_get(state, arg_name, -1) >= 0 then
        state.asm = a.lea_rax_rip(state.asm, "obj_type_enum")
        return [state, true]
      end if
      if s.contains(arg_name, ".") then
        ps_t = s.split(arg_name, ".")
        if typeof(ps_t) == "array" and len(ps_t) >= 2 then
          v_t = _coerce_name(ps_t[len(ps_t) - 1])
          bp_t = t.arr_drop_last(ps_t)
          if typeof(bp_t) != "array" then bp_t = [] end if
          b_t = _apply_import_alias(state, s.join(bp_t, "."))
          vars_t = _state_enum_variants_get(state, b_t)
          if _state_enum_id_get(state, b_t, -1) >= 0 and typeof(vars_t) == "array" and _arr_has_str(vars_t, v_t) then
            state.asm = a.lea_rax_rip(state.asm, "obj_type_enum")
            return [state, true]
          end if
        end if
      end if
    end if
    state = cg_emit_expr(state, arg0)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_typeof")
    return [state, true]
  end if

  if (callee == "typeName" or raw_name == "typeName") and nargs == 1 then
    arg1 = call_args[0]
    known_tn = _opt_try_known_type_label(state, arg1, true)
    if known_tn != "" then
      if _opt_type_query_can_elide_evaluation(arg1) == false then state = cg_emit_expr(state, arg1) end if
      state.asm = a.mark(state.asm, "known_type_label_fast_" + _next_lid(state))
      state.asm = a.lea_rax_rip(state.asm, known_tn)
      return [state, true]
    end if
    argn = _type_query_qname(state, arg1)
    if argn != "" then argn = _apply_import_alias(state, argn) end if

    if argn != "" then
      flds1 = _state_struct_fields_get(state, argn)
      if typeof(flds1) == "array" then
        lbl_s = _strpair_get(state.typename_struct_by_qname, argn)
        if lbl_s != "" then
          state.asm = a.lea_rax_rip(state.asm, lbl_s)
        else
          state.asm = a.lea_rax_rip(state.asm, "obj_type_struct")
        end if
        return [state, true]
      end if

      if _state_enum_id_get(state, argn, -1) >= 0 then
        lbl_e = _strpair_get(state.typename_enum_by_qname, argn)
        if lbl_e != "" then
          state.asm = a.lea_rax_rip(state.asm, lbl_e)
        else
          state.asm = a.lea_rax_rip(state.asm, "obj_type_enum")
        end if
        return [state, true]
      end if

      if s.contains(argn, ".") then
        ps_n = s.split(argn, ".")
        if typeof(ps_n) == "array" and len(ps_n) >= 2 then
          vn_n = _coerce_name(ps_n[len(ps_n) - 1])
          bp_n = t.arr_drop_last(ps_n)
          if typeof(bp_n) != "array" then bp_n = [] end if
          b_n = _apply_import_alias(state, s.join(bp_n, "."))
          vars_n = _state_enum_variants_get(state, b_n)
          if _state_enum_id_get(state, b_n, -1) >= 0 and typeof(vars_n) == "array" and _arr_has_str(vars_n, vn_n) then
            lbl_be = _strpair_get(state.typename_enum_by_qname, b_n)
            if lbl_be != "" then
              state.asm = a.lea_rax_rip(state.asm, lbl_be)
            else
              state.asm = a.lea_rax_rip(state.asm, "obj_type_enum")
            end if
            return [state, true]
          end if
        end if
      end if
    end if

    state = cg_emit_expr(state, arg1)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_typeName")
    return [state, true]
  end if

  if (callee == "input" or raw_name == "input") then
    if nargs == 1 then
      state = cg_emit_expr(state, call_args[0])
      lid_inp = _next_lid(state)
      l_inp_done = "in_prompt_done_" + lid_inp
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_inp_done)
      state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
      state.asm = a.jcc(state.asm, "ne", l_inp_done)
      state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rax", 4)
      state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "rax", 8)
      state = core.emit_writefile_ptr_len(state)
      state.asm = a.mark(state.asm, l_inp_done)
      state.asm = a.call(state.asm, "fn_input")
      return [state, true]
    end if
    if nargs == 0 then
      state.asm = a.call(state.asm, "fn_input")
      return [state, true]
    end if
    state.diagnostics = state.diagnostics +["input() expects 0 or 1 arguments"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  // Builtin len(x)
  if (callee == "len" or raw_name == "len") and nargs == 1 then
    arg_len = call_args[0]
    const_len = -1
    cv_len = _opt_try_const_value(state, arg_len)
    if typeof(cv_len) == "struct" and cv_len.ok then
      if typeof(cv_len.value) == "string" then
        // Native strings use UTF-8 byte lengths, including embedded NULs.
        // Keep constexpr lengths identical to fn_builtin_len and Python codegen.
        const_len = len(cv_len.value)
      else
        const_len = _opt_try_pure_const_array_len(state, arg_len)
      end if
    else
      const_len = _opt_try_pure_const_array_len(state, arg_len)
    end if
    if const_len >= 0 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(const_len))
      return [state, true]
    end if

    state = cg_emit_expr(state, arg_len)

    lid_len_early = _next_lid(state)
    l_len_ok_early = "len_ok_" + lid_len_early
    l_len_done_early = "len_done_" + lid_len_early
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_len_ok_early)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply 'len' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_len_done_early)

    state.asm = a.mark(state.asm, l_len_ok_early)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_builtin_len")
    state.asm = a.mark(state.asm, l_len_done_early)
    return [state, true]
  end if

  // Builtin decode(bytes[, encoding]) -> string
  if (callee == "decode" or raw_name == "decode") then
    inner = void
    if nargs == 1 then inner = call_args[0] end if
    if t.ast_kind(inner) == "Call" and t.ast_kind(inner.callee) == "Var" and t.ast_name(inner.callee) == "slice" and len(inner.args) == 3 then
      named = false
      names = try(inner.arg_names)
      if typeof(names) == "array" then
        for each name in names
          if typeof(name) == "string" and name != "" then named = true end if
        end for
      end if
      slice_binding = scope.cg_resolve_binding(state, "slice")
      builtin_slice = typeof(slice_binding) != "struct"
      if typeof(slice_binding) == "struct" then
        builtin_slice = slice_binding.kind == "global" and slice_binding.label == _strpair_get(state.builtin_global_labels, "slice")
      end if
      if named == false and builtin_slice and typeof(_user_function_get(state, "slice")) != "struct" then
        tmp_fused = core.alloc_expr_temps(state, 24)
        for i_fused = 0 to 2
          state = cg_emit_expr(state, inner.args[i_fused])
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_fused + i_fused * 8, "rax")
        end for
        state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", tmp_fused)
        state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_fused + 8)
        state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_fused + 16)
        state.asm = a.call(state.asm, "fn_decode_slice")
        state = core.free_expr_temps(state, 24)
        return [state, true]
      end if
    end if
    if nargs != 1 and nargs != 2 then
      state.diagnostics = state.diagnostics +["decode() expects 1 or 2 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    tmp_dec = core.alloc_expr_temps(state, 8 + ((nargs - 1) * 8))
    tmp_dec_ok = typeof(tmp_dec) == "int" and tmp_dec > 0
    if not tmp_dec_ok then tmp_dec = 0x2F0 end if

    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dec, "rax")
    if nargs == 2 then
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dec + 8, "rax")
    end if

    lid_dec = _next_lid(state)
    l_dec_fail = "decode_fail_" + lid_dec
    l_dec_done = "decode_done_" + lid_dec

    if nargs == 2 then
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_dec + 8)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_dec_fail)
      state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
      state.asm = a.jcc(state.asm, "ne", l_dec_fail)
    end if

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_dec)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_decode")
    state.asm = a.jmp(state.asm, l_dec_done)

    state.asm = a.mark(state.asm, l_dec_fail)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_dec_done)
    if tmp_dec_ok then state = core.free_expr_temps(state, 8 + ((nargs - 1) * 8)) end if
    return [state, true]
  end if

  if (callee == "hex" or raw_name == "hex") and nargs == 1 then
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_hex")
    return [state, true]
  end if

  if (callee == "fromHex" or raw_name == "fromHex") and nargs == 1 then
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_fromHex")
    return [state, true]
  end if

  if (callee == "slice" or raw_name == "slice") then
    if nargs != 3 then
      state.diagnostics = state.diagnostics +["slice() expects exactly 3 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    tmp_slice = core.alloc_expr_temps(state, 24)
    tmp_slice_ok = typeof(tmp_slice) == "int" and tmp_slice > 0
    if not tmp_slice_ok then tmp_slice = 0x2F0 end if

    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_slice, "rax")
    state = cg_emit_expr(state, call_args[1])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_slice + 8, "rax")
    state = cg_emit_expr(state, call_args[2])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_slice + 16, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", tmp_slice)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_slice + 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_slice + 16)
    state.asm = a.call(state.asm, "fn_slice")

    if tmp_slice_ok then state = core.free_expr_temps(state, 24) end if
    return [state, true]
  end if

  if callee == "array" then
    if nargs != 1 and nargs != 2 then
      state.diagnostics = state.diagnostics +["array() expects 1 or 2 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    tmp_arr_bytes = 8
    if nargs == 2 then tmp_arr_bytes = 16 end if
    tmp_arr = core.alloc_expr_temps(state, tmp_arr_bytes)
    tmp_arr_ok = typeof(tmp_arr) == "int" and tmp_arr > 0
    if not tmp_arr_ok then tmp_arr = 0x300 end if

    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_arr, "rax")

    if nargs == 2 then
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_arr + 8, "rax")
    end if

    state = mem.ensure_gc_data(state)

    lid_arr = _next_lid(state)
    l_fail_arr = "array_init_fail_" + lid_arr
    l_done_arr = "array_init_done_" + lid_arr

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_arr)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fail_arr)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_fail_arr)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_fail_arr)

    if nargs == 2 then
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_arr + 8)
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    end if

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_arr)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.add_r64_imm(state.asm, "rcx", 8)
    state.asm = a.call(state.asm, "fn_alloc")

    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    if nargs == 2 then
      lidt_arr = _next_lid(state)
      l_arr_imm = "array_init_imm_" + lidt_arr
      l_arr_type_done = "array_init_type_done_" + lidt_arr
      state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp0")
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_arr_imm)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
      state.asm = a.jmp(state.asm, l_arr_type_done)
      state.asm = a.mark(state.asm, l_arr_imm)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY_IMM, false)
      state.asm = a.mark(state.asm, l_arr_type_done)
    else
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY_IMM, false)
    end if

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_arr)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "edx")

    if nargs == 2 then
      state.asm = a.mov_rdx_rip_qword(state.asm, "gc_tmp0")
    else
      state.asm = a.mov_r64_imm64(state.asm, "rdx", t.enc_void())
    end if

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_arr, "r11")
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
    state.asm = a.call(state.asm, "fn_fill_qwords")
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_arr)

    if nargs == 2 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    end if

    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jmp(state.asm, l_done_arr)

    state.asm = a.mark(state.asm, l_fail_arr)
    if nargs == 2 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    end if
    state = _emit_make_error_const(state, c.ERR_ARRAY_INIT_SIZE, "array() size must be an int in range 0..2147483647")
    state = _emit_auto_errprop(state)

    state.asm = a.mark(state.asm, l_done_arr)
    if tmp_arr_ok then
      state = core.free_expr_temps(state, tmp_arr_bytes)
    end if
    return [state, true]
  end if

  if (callee == "copyBytes" or raw_name == "copyBytes") then
    if nargs != 5 then
      state.diagnostics = state.diagnostics +["copyBytes() expects exactly 5 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    tmp_cb = core.alloc_expr_temps(state, 40)
    tmp_cb_ok = typeof(tmp_cb) == "int" and tmp_cb > 0
    if not tmp_cb_ok then tmp_cb = 0x300 end if

    for cbi = 0 to nargs - 1
      state = cg_emit_expr(state, call_args[cbi])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_cb + cbi * 8, "rax")
    end for

    lid_cb = _next_lid(state)
    l_cb_done = "copybytes_done_" + lid_cb
    l_cb_fail = "copybytes_fail_" + lid_cb
    l_cb_min_dst = "copybytes_min_dst_" + lid_cb
    l_cb_min_src = "copybytes_min_src_" + lid_cb

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_cb)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_cb + 8)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_cb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_cb_fail)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_cb + 8, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_cb + 16)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r10", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_cb + 24)
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_cb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_cb_fail)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_cb + 24, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_cb + 32)
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.and_r64_imm(state.asm, "r9", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_cb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_cb_fail)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_cb + 32, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_cb)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_cb + 16)

    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "r11", 4)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", tmp_cb + 8)
    state.asm = a.cmp_r32_r32(state.asm, "eax", "r9d")
    state.asm = a.jcc(state.asm, "ge", l_cb_done)
    state.asm = a.sub_r32_r32(state.asm, "r9d", "eax")

    state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r10", 4)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", tmp_cb + 24)
    state.asm = a.cmp_r32_r32(state.asm, "edx", "r8d")
    state.asm = a.jcc(state.asm, "ge", l_cb_done)
    state.asm = a.sub_r32_r32(state.asm, "r8d", "edx")

    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", tmp_cb + 32)
    state.asm = a.cmp_r32_r32(state.asm, "ecx", "r9d")
    state.asm = a.jcc(state.asm, "le", l_cb_min_dst)
    state.asm = a.mov_r32_r32(state.asm, "ecx", "r9d")
    state.asm = a.mark(state.asm, l_cb_min_dst)
    state.asm = a.cmp_r32_r32(state.asm, "ecx", "r8d")
    state.asm = a.jcc(state.asm, "le", l_cb_min_src)
    state.asm = a.mov_r32_r32(state.asm, "ecx", "r8d")
    state.asm = a.mark(state.asm, l_cb_min_src)
    state.asm = a.test_r32_r32(state.asm, "ecx", "ecx")
    state.asm = a.jcc(state.asm, "le", l_cb_done)

    state.asm = a.mov_r32_r32(state.asm, "r9d", "ecx")
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", tmp_cb + 8)
    state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r10", 8)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", tmp_cb + 24)
    state.asm = a.add_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "r9d")
    state.asm = a.call(state.asm, "fn_move_bytes")
    state.asm = a.jmp(state.asm, l_cb_done)

    state.asm = a.mark(state.asm, l_cb_fail)
    state.asm = a.mark(state.asm, l_cb_done)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    if tmp_cb_ok then state = core.free_expr_temps(state, 40) end if
    return [state, true]
  end if

  if (callee == "fillBytes" or raw_name == "fillBytes") then
    if nargs != 4 then
      state.diagnostics = state.diagnostics +["fillBytes() expects exactly 4 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    tmp_fb = core.alloc_expr_temps(state, 32)
    tmp_fb_ok = typeof(tmp_fb) == "int" and tmp_fb > 0
    if not tmp_fb_ok then tmp_fb = 0x300 end if

    for fbi = 0 to nargs - 1
      state = cg_emit_expr(state, call_args[fbi])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_fb + fbi * 8, "rax")
    end for

    lid_fb = _next_lid(state)
    l_fb_done = "fillbytes_done_" + lid_fb
    l_fb_fail = "fillbytes_fail_" + lid_fb
    l_fb_len_ok = "fillbytes_len_ok_" + lid_fb

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_fb)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_fb + 8)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_fb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_fb_fail)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_fb + 8, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_fb + 16)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_fb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_fb_fail)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_fb + 16, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_fb + 24)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_fb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 255)
    state.asm = a.jcc(state.asm, "g", l_fb_fail)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_fb + 24, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_fb)
    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "r11", 4)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", tmp_fb + 8)
    state.asm = a.cmp_r32_r32(state.asm, "eax", "r9d")
    state.asm = a.jcc(state.asm, "ge", l_fb_done)
    state.asm = a.sub_r32_r32(state.asm, "r9d", "eax")

    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", tmp_fb + 16)
    state.asm = a.cmp_r32_r32(state.asm, "edx", "r9d")
    state.asm = a.jcc(state.asm, "le", l_fb_len_ok)
    state.asm = a.mov_r32_r32(state.asm, "edx", "r9d")
    state.asm = a.mark(state.asm, l_fb_len_ok)
    state.asm = a.test_r32_r32(state.asm, "edx", "edx")
    state.asm = a.jcc(state.asm, "le", l_fb_done)

    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", tmp_fb + 8)
    state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", tmp_fb + 24)
    state.asm = a.call(state.asm, "fn_fill_bytes")
    state.asm = a.jmp(state.asm, l_fb_done)

    state.asm = a.mark(state.asm, l_fb_fail)
    state.asm = a.mark(state.asm, l_fb_done)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    if tmp_fb_ok then state = core.free_expr_temps(state, 32) end if
    return [state, true]
  end if

  if callee == "bytes" or callee == "byteBuffer" then
    if nargs == 0 then
      state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      return [state, true]
    end if

    if nargs == 2 then
      tmp_b2 = core.alloc_expr_temps(state, 16)
      tmp_b2_ok = typeof(tmp_b2) == "int" and tmp_b2 > 0
      if not tmp_b2_ok then tmp_b2 = 0x300 end if

      state = cg_emit_expr(state, call_args[0])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_b2, "rax")
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_b2 + 8, "rax")

      lid_b2 = _next_lid(state)
      l_fail_b2 = "bytes_fail_" + lid_b2
      l_done_b2 = "bytes_done_" + lid_b2

      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_b2)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_fail_b2)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_b2)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
      state.asm = a.jcc(state.asm, "g", l_fail_b2)
      state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")

      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_b2 + 8)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_fail_b2)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_b2)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 255)
      state.asm = a.jcc(state.asm, "g", l_fail_b2)
      state.asm = a.mov_r32_r32(state.asm, "edx", "eax")

      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.jmp(state.asm, l_done_b2)
      state.asm = a.mark(state.asm, l_fail_b2)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mark(state.asm, l_done_b2)
      if tmp_b2_ok then state = core.free_expr_temps(state, 16) end if
      return [state, true]
    end if

    if nargs == 1 then
      tmp_b1 = core.alloc_expr_temps(state, 16)
      tmp_b1_ok = typeof(tmp_b1) == "int" and tmp_b1 > 0
      if not tmp_b1_ok then tmp_b1 = 0x300 end if

      state = cg_emit_expr(state, call_args[0])
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_b1, "rax")

      lid_b1 = _next_lid(state)
      l_fail_b1 = "bytes1_fail_" + lid_b1
      l_done_b1 = "bytes1_done_" + lid_b1
      l_int_b1 = "bytes1_int_" + lid_b1
      l_ptr_b1 = "bytes1_ptr_" + lid_b1
      l_str_b1 = "bytes1_str_" + lid_b1
      l_bcopy_b1 = "bytes1_bcopy_" + lid_b1
      l_arr_b1 = "bytes1_arr_" + lid_b1

      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_b1)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "e", l_int_b1)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "e", l_ptr_b1)
      state.asm = a.jmp(state.asm, l_fail_b1)

      state.asm = a.mark(state.asm, l_int_b1)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_b1)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
      state.asm = a.jcc(state.asm, "g", l_fail_b1)
      state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_ptr_b1)
      state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
      state.asm = a.jcc(state.asm, "e", l_str_b1)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
      state.asm = a.jcc(state.asm, "e", l_bcopy_b1)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
      state.asm = a.jcc(state.asm, "e", l_arr_b1)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
      state.asm = a.jcc(state.asm, "e", l_arr_b1)
      state.asm = a.jmp(state.asm, l_fail_b1)

      state.asm = a.mark(state.asm, l_str_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_b1 + 8, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r11", 4)
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_b1 + 8)
      state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r10", 8)
      state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r11", 8)
      state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
      state.asm = a.call(state.asm, "fn_copy_bytes")
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_b1 + 8)
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_arr_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_b1 + 8, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_b1)
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_b1 + 8)
      state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
      state.asm = a.xor_r32_r32(state.asm, "r9d", "r9d")

      l_loop_arr_b1 = "bytes1_arr_loop_" + lid_b1
      l_done_arr_b1 = "bytes1_arr_done_" + lid_b1
      l_fail_arr_b1 = "bytes1_arr_fail_" + lid_b1

      state.asm = a.mark(state.asm, l_loop_arr_b1)
      state.asm = a.cmp_r32_r32(state.asm, "r9d", "r8d")
      state.asm = a.jcc(state.asm, "ge", l_done_arr_b1)
      state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "r9", 8, 8)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.and_r64_imm(state.asm, "rdx", 7)
      state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_fail_arr_b1)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_arr_b1)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 255)
      state.asm = a.jcc(state.asm, "g", l_fail_arr_b1)
      state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "r10", "r9", 1, 8)
      state.asm = a.mov_membase_disp_r8(state.asm, "rdx", 0, "al")
      state.asm = a.inc_r32(state.asm, "r9d")
      state.asm = a.jmp(state.asm, l_loop_arr_b1)

      state.asm = a.mark(state.asm, l_fail_arr_b1)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_done_arr_b1)
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_b1 + 8)
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_bcopy_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_b1 + 8, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r11", 4)
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_b1 + 8)
      state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r10", 8)
      state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r11", 8)
      state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
      state.asm = a.call(state.asm, "fn_copy_bytes")
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_b1 + 8)
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_fail_b1)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mark(state.asm, l_done_b1)
      if tmp_b1_ok then state = core.free_expr_temps(state, 16) end if
      return [state, true]
    end if

    state.diagnostics = state.diagnostics +["bytes()/byteBuffer() expects 0, 1 or 2 arguments"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  if (callee == "gc_stat" or raw_name == "gc_stat") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics + ["gc_stat() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_gc_stat")
    return [state, true]
  end if

  if (callee == "gc_lock_stat" or raw_name == "gc_lock_stat") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics + ["gc_lock_stat() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_gc_lock_stat")
    return [state, true]
  end if

  if (callee == "gc_set_limit" or raw_name == "gc_set_limit") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["gc_set_limit() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
    state.asm = a.call(state.asm, "fn_builtin_gc_set_limit")
    return [state, true]
  end if

  if (callee == "gc_frame_step" or raw_name == "gc_frame_step") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics + ["gc_frame_step() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
      return [state, true]
    end if
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
    state.asm = a.call(state.asm, "fn_builtin_gc_frame_step")
    return [state, true]
  end if

  if callee == "error" then
    if nargs != 2 then
      state.diagnostics = state.diagnostics +["Struct error expects 2 args, got " + nargs]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    state.asm = a.mov_rcx_imm32(state.asm, 48)
    state.asm = a.call(state.asm, "fn_alloc")

    base_err = core.alloc_expr_temps(state, 8)
    base_err_ok = typeof(base_err) == "int" and base_err > 0
    if not base_err_ok then base_err = 0x2F8 end if

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_err, "rax")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)

    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_err)
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "rax")

    state = cg_emit_expr(state, call_args[1])
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_err)
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_err)
    state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", base_err)
    if base_err_ok then state = core.free_expr_temps(state, 8) end if
    return [state, true]
  end if

  if callee == "decodeZ" and nargs == 1 then
    tmp_dz_direct = core.alloc_expr_temps(state, 16)
    tmp_dz_direct_ok = typeof(tmp_dz_direct) == "int" and tmp_dz_direct > 0
    if not tmp_dz_direct_ok then tmp_dz_direct = 0x2F0 end if

    state = cg_emit_expr(state, call_args[0])

    lid_dz_direct = _next_lid(state)
    l_dz_fail_direct = "decodeZ_fail_" + lid_dz_direct
    l_dz_done_direct = "decodeZ_done_" + lid_dz_direct
    l_dz_after_direct = "decodeZ_after_" + lid_dz_direct

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_dz_fail_direct)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_dz_fail_direct)

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dz_direct, "rax")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rax", 8)
    state.asm = a.call(state.asm, "fn_scan_nul_bytes")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")

    state.asm = a.mark(state.asm, l_dz_done_direct)

    state.asm = a.mov_r64_r64(state.asm, "r11", "r8")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.or_r64_imm8(state.asm, "r11", c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dz_direct + 8, "r11")

    state.asm = a.mov_r32_r32(state.asm, "ecx", "r8d")
    state.asm = a.add_r32_imm(state.asm, "ecx", 9)
    state.asm = a.call(state.asm, "fn_alloc")

    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)

    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_dz_direct + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r32_r32(state.asm, "r8d", "r8d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "r8d")

    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_dz_direct)

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dz_direct, "r11")
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r10", 8)
    state.asm = a.mov_r32_r32(state.asm, "r8d", "r8d")
    state.asm = a.call(state.asm, "fn_copy_bytes")
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_dz_direct)

    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_r64_r64(state.asm, "rax", "r8")
    state.asm = a.add_rax_imm8(state.asm, 8)
    state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)

    state.asm = a.mov_rax_r11(state.asm)
    state.asm = a.jmp(state.asm, l_dz_after_direct)

    state.asm = a.mark(state.asm, l_dz_fail_direct)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

    state.asm = a.mark(state.asm, l_dz_after_direct)
    if tmp_dz_direct_ok then state = core.free_expr_temps(state, 16) end if
    return [state, true]
  end if

  if callee == "decode16Z" and nargs == 1 then
    tmp_d16_direct = core.alloc_expr_temps(state, 32)
    tmp_d16_direct_ok = typeof(tmp_d16_direct) == "int" and tmp_d16_direct > 0
    if not tmp_d16_direct_ok then tmp_d16_direct = 0x2D0 end if

    state = cg_emit_expr(state, call_args[0])

    lid_d16_direct = _next_lid(state)
    l_d16_fail_direct = "decode16Z_fail_" + lid_d16_direct
    l_d16_done_direct = "decode16Z_done_" + lid_d16_direct
    l_d16_after_direct = "decode16Z_after_" + lid_d16_direct

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_d16_fail_direct)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_d16_fail_direct)

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16_direct, "rax")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
    state.asm = a.shr_r32_imm8(state.asm, "edx", 1)
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rax", 8)
    state.asm = a.call(state.asm, "fn_scan_nul_wchars")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")

    state.asm = a.mark(state.asm, l_d16_done_direct)

    state.asm = a.mov_r64_r64(state.asm, "r11", "r8")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.or_r64_imm8(state.asm, "r11", c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16_direct + 8, "r11")

    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_d16_direct)
    state.asm = a.lea_r64_membase_disp(state.asm, "r8", "r8", 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", tmp_d16_direct + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.mov_r32_r32(state.asm, "r9d", "r9d")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x28, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
    state.asm = a.call_rip_qword(state.asm, "iat_WideCharToMultiByte")

    state.asm = a.cmp_rax_imm8(state.asm, 0)
    state.asm = a.jcc(state.asm, "e", l_d16_fail_direct)

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
    state.asm = a.or_r64_imm8(state.asm, "r10", c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16_direct + 16, "r10")

    state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.add_r32_imm(state.asm, "ecx", 9)
    state.asm = a.call(state.asm, "fn_alloc")

    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)

    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_d16_direct + 16)
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.mov_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "r10d")

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16_direct + 24, "r11")

    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_d16_direct)
    state.asm = a.lea_r64_membase_disp(state.asm, "r8", "r8", 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", tmp_d16_direct + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.mov_r32_r32(state.asm, "r9d", "r9d")

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_d16_direct + 24)
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "r11", 8)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_d16_direct + 16)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
    state.asm = a.call_rip_qword(state.asm, "iat_WideCharToMultiByte")

    state.asm = a.cmp_rax_imm8(state.asm, 0)
    state.asm = a.jcc(state.asm, "e", l_d16_fail_direct)

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_d16_direct + 24)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_d16_direct + 16)
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_r64_r64(state.asm, "rax", "r10")
    state.asm = a.add_rax_imm8(state.asm, 8)
    state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)

    state.asm = a.mov_rax_r11(state.asm)
    state.asm = a.jmp(state.asm, l_d16_after_direct)

    state.asm = a.mark(state.asm, l_d16_fail_direct)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

    state.asm = a.mark(state.asm, l_d16_after_direct)
    if tmp_d16_direct_ok then state = core.free_expr_temps(state, 32) end if
    return [state, true]
  end if
  return [state, false]
end function

/// Lower emit generic call builtin cases expression behavior to native x64.
/// @internal
function _emit_generic_call_builtin_cases(state, callee, raw_name, call_args, nargs, call_args_base)
  if callee == "array" then
    if nargs != 1 and nargs != 2 then
      state.diagnostics = state.diagnostics +["array() expects 1 or 2 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    if nargs == 2 then
      state = mem.ensure_gc_data(state)
    end if

    lid_arr = _next_lid(state)
    l_fail_arr = "array_init_fail_" + lid_arr
    l_arr_imm = "array_init_imm_" + lid_arr
    l_arr_type_done = "array_init_type_done_" + lid_arr
    l_done_arr = "array_init_done_" + lid_arr

    // validate + decode size (tagged int >= 0 and <= 0x7fffffff)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fail_arr)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_fail_arr)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_fail_arr)

    // optional fill root across fn_alloc (allocator can trigger GC)
    if nargs == 2 then
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x28)
      state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp0")
    end if

    // allocate payload bytes = 8 + len*8
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.add_r64_imm(state.asm, "rcx", 8)
    state.asm = a.call(state.asm, "fn_alloc")

    // r11 = array base
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    if nargs == 2 then
      state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp0")
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_arr_imm)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
      state.asm = a.jmp(state.asm, l_arr_type_done)
      state.asm = a.mark(state.asm, l_arr_imm)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY_IMM, false)
      state.asm = a.mark(state.asm, l_arr_type_done)
    else
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY_IMM, false)
    end if

    // header len (u32)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "edx")

    // fill value in rdx
    if nargs == 2 then
      state.asm = a.mov_rdx_rip_qword(state.asm, "gc_tmp0")
    else
      state.asm = a.mov_r64_imm64(state.asm, "rdx", t.enc_void())
    end if

    // fill payload with rdx
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
    state.asm = a.call(state.asm, "fn_fill_qwords")

    if nargs == 2 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    end if

    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jmp(state.asm, l_done_arr)

    state.asm = a.mark(state.asm, l_fail_arr)
    if nargs == 2 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    end if
    state = _emit_make_error_const(state, c.ERR_ARRAY_INIT_SIZE, "array() size must be an int in range 0..2147483647")
    state = _emit_auto_errprop(state)

    state.asm = a.mark(state.asm, l_done_arr)
    return [state, true]
  end if

  if callee == "bytes" or callee == "byteBuffer" then
    if nargs == 0 then
      state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      return [state, true]
    end if

    if nargs == 2 then
      lid_b2 = _next_lid(state)
      l_fail_b2 = "bytes_fail_" + lid_b2
      l_done_b2 = "bytes_done_" + lid_b2

      // size: tagged int >= 0 and <= 0x7fffffff
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_fail_b2)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_b2)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
      state.asm = a.jcc(state.asm, "g", l_fail_b2)
      state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")

      // fill: tagged int 0..255
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x28)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_fail_b2)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_b2)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 255)
      state.asm = a.jcc(state.asm, "g", l_fail_b2)
      state.asm = a.mov_r32_r32(state.asm, "edx", "eax")

      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.jmp(state.asm, l_done_b2)
      state.asm = a.mark(state.asm, l_fail_b2)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mark(state.asm, l_done_b2)
      return [state, true]
    end if

    if nargs == 1 then
      lid_b1 = _next_lid(state)
      l_fail_b1 = "bytes1_fail_" + lid_b1
      l_done_b1 = "bytes1_done_" + lid_b1
      l_int_b1 = "bytes1_int_" + lid_b1
      l_ptr_b1 = "bytes1_ptr_" + lid_b1
      l_str_b1 = "bytes1_str_" + lid_b1
      l_bcopy_b1 = "bytes1_bcopy_" + lid_b1
      l_arr_b1 = "bytes1_arr_" + lid_b1

      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.jcc(state.asm, "e", l_int_b1)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "e", l_ptr_b1)
      state.asm = a.jmp(state.asm, l_fail_b1)

      state.asm = a.mark(state.asm, l_int_b1)
      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_b1)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
      state.asm = a.jcc(state.asm, "g", l_fail_b1)
      state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_ptr_b1)
      state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
      state.asm = a.jcc(state.asm, "e", l_str_b1)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
      state.asm = a.jcc(state.asm, "e", l_bcopy_b1)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
      state.asm = a.jcc(state.asm, "e", l_arr_b1)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
      state.asm = a.jcc(state.asm, "e", l_arr_b1)
      state.asm = a.jmp(state.asm, l_fail_b1)

      state.asm = a.mark(state.asm, l_str_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x20)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r11", 4)
      state.asm = a.push_reg(state.asm, "rsi")
      state.asm = a.push_reg(state.asm, "rdi")
      state.asm = a.lea_r64_membase_disp(state.asm, "rsi", "r11", 8)
      state.asm = a.lea_r64_membase_disp(state.asm, "rdi", "r10", 8)
      state.asm = a.rep_movsb(state.asm)
      state.asm = a.pop_reg(state.asm, "rdi")
      state.asm = a.pop_reg(state.asm, "rsi")
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_bcopy_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x20)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r11", 4)
      state.asm = a.push_reg(state.asm, "rsi")
      state.asm = a.push_reg(state.asm, "rdi")
      state.asm = a.lea_r64_membase_disp(state.asm, "rsi", "r11", 8)
      state.asm = a.lea_r64_membase_disp(state.asm, "rdi", "r10", 8)
      state.asm = a.rep_movsb(state.asm)
      state.asm = a.pop_reg(state.asm, "rdi")
      state.asm = a.pop_reg(state.asm, "rsi")
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_arr_b1)
      state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.call(state.asm, "fn_bytes_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")

      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x20)
      state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
      state.asm = a.xor_r32_r32(state.asm, "r9d", "r9d")

      l_loop_arr_b1 = "bytes1_arr_loop_" + lid_b1
      l_done_arr_b1 = "bytes1_arr_done_" + lid_b1
      l_fail_arr_b1 = "bytes1_arr_fail_" + lid_b1

      state.asm = a.mark(state.asm, l_loop_arr_b1)
      state.asm = a.cmp_r32_r32(state.asm, "r9d", "r8d")
      state.asm = a.jcc(state.asm, "ge", l_done_arr_b1)

      state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "r9", 8, 8)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.and_r64_imm(state.asm, "rdx", 7)
      state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
      state.asm = a.jcc(state.asm, "ne", l_fail_arr_b1)

      state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
      state.asm = a.jcc(state.asm, "l", l_fail_arr_b1)
      state.asm = a.cmp_r64_imm(state.asm, "rax", 255)
      state.asm = a.jcc(state.asm, "g", l_fail_arr_b1)

      state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "r10", "r9", 1, 8)
      state.asm = a.mov_membase_disp_r8(state.asm, "rdx", 0, "al")

      state.asm = a.inc_r32(state.asm, "r9d")
      state.asm = a.jmp(state.asm, l_loop_arr_b1)

      state.asm = a.mark(state.asm, l_fail_arr_b1)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_done_arr_b1)
      state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
      state.asm = a.jmp(state.asm, l_done_b1)

      state.asm = a.mark(state.asm, l_fail_b1)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      state.asm = a.mark(state.asm, l_done_b1)
      return [state, true]
    end if

    state.diagnostics = state.diagnostics +["bytes()/byteBuffer() expects 0, 1 or 2 arguments"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  if callee == "decode" then
    if nargs != 1 and nargs != 2 then
      state.diagnostics = state.diagnostics + ["decode() expects 1 or 2 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    lid_dec = _next_lid(state)
    l_fail_dec = "decode_fail_" + lid_dec
    l_done_dec = "decode_done_" + lid_dec

    // Optional encoding arg must be a string.
    if nargs == 2 then
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x28)
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_fail_dec)
      state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
      state.asm = a.jcc(state.asm, "ne", l_fail_dec)
    end if

    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_decode")
    state.asm = a.jmp(state.asm, l_done_dec)

    state.asm = a.mark(state.asm, l_fail_dec)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mark(state.asm, l_done_dec)
    return [state, true]
  end if

  // Strict-void parity with Python: len(void) must raise an error.
  if (callee == "len" or raw_name == "len") and nargs == 1 then
    arg0 = call_args[0]
    const_len = -1
    cv0 = _opt_try_const_value(state, arg0)
    if typeof(cv0) == "struct" and cv0.ok then
      if typeof(cv0.value) == "string" then
        // Native strings use UTF-8 byte lengths, including embedded NULs.
        // Keep constexpr lengths identical to fn_builtin_len and Python codegen.
        const_len = len(cv0.value)
      else
        const_len = _opt_try_pure_const_array_len(state, arg0)
      end if
    else
      const_len = _opt_try_pure_const_array_len(state, arg0)
    end if
    if const_len >= 0 then
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(const_len))
      return [state, true]
    end if

    lid_len = _next_lid(state)
    l_len_ok = "len_ok_" + lid_len
    l_len_done = "len_done_" + lid_len
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_len_ok)
    state = _emit_make_error_const(state, c.ERR_VOID_OP, "Cannot apply 'len' to void")
    state = _emit_auto_errprop(state)
    state.asm = a.jmp(state.asm, l_len_done)

    state.asm = a.mark(state.asm, l_len_ok)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_builtin_len")

    state.asm = a.mark(state.asm, l_len_done)
    return [state, true]
  end if

  if (callee == "hex" or raw_name == "hex") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["hex() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_hex")
    return [state, true]
  end if

  if (callee == "fromHex" or raw_name == "fromHex") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["fromHex() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_fromHex")
    return [state, true]
  end if

  if (callee == "slice" or raw_name == "slice") then
    if nargs != 3 then
      state.diagnostics = state.diagnostics +["slice() expects exactly 3 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_slice")
    return [state, true]
  end if

  if (callee == "gc_collect_async" or raw_name == "gc_collect_async") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics + ["gc_collect_async() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    collector = "fn_gc_collect"
    if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then collector = "fn_gc_concurrent_request" end if
    state = mem.emit_gc_release_handoffs(state)
    state.asm = a.call(state.asm, collector)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  if (callee == "gc_frame_step" or raw_name == "gc_frame_step") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics + ["gc_frame_step() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
      return [state, true]
    end if
    state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
    state.asm = a.call(state.asm, "fn_builtin_gc_frame_step")
    return [state, true]
  end if

  if (callee == "gc_collect" or raw_name == "gc_collect") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["gc_collect() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state = mem.emit_gc_release_handoffs(state)
    state.asm = a.call(state.asm, "fn_gc_collect")
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  if (callee == "gc_set_limit" or raw_name == "gc_set_limit") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["gc_set_limit() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
    state.asm = a.call(state.asm, "fn_builtin_gc_set_limit")
    return [state, true]
  end if

  if (callee == "callStats" or raw_name == "callStats") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["callStats() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_callStats")
    return [state, true]
  end if

  if (callee == "heap_count" or raw_name == "heap_count") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["heap_count() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_heap_count")
    return [state, true]
  end if

  if (callee == "heap_bytes_used" or raw_name == "heap_bytes_used") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["heap_bytes_used() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_heap_bytes_used")
    return [state, true]
  end if

  if (callee == "nativeHeapBase" or raw_name == "nativeHeapBase" or callee == "nativeHeapFrontier" or raw_name == "nativeHeapFrontier") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics + ["nativeHeapBase/nativeHeapFrontier expect 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    label = "heap_base"
    if callee == "nativeHeapFrontier" or raw_name == "nativeHeapFrontier" then label = "heap_ptr" end if
    state.asm = a.mov_rax_rip_qword(state.asm, label)
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    return [state, true]
  end if

  if (callee == "heap_free_bytes" or raw_name == "heap_free_bytes") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["heap_free_bytes() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_heap_free_bytes")
    return [state, true]
  end if

  if (callee == "heap_free_blocks" or raw_name == "heap_free_blocks") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["heap_free_blocks() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_heap_free_blocks")
    return [state, true]
  end if

  if (callee == "heap_bytes_committed" or raw_name == "heap_bytes_committed") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["heap_bytes_committed() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_heap_bytes_committed")
    return [state, true]
  end if

  if (callee == "heap_bytes_reserved" or raw_name == "heap_bytes_reserved") then
    if nargs != 0 then
      state.diagnostics = state.diagnostics +["heap_bytes_reserved() expects 0 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    state.asm = a.call(state.asm, "fn_heap_bytes_reserved")
    return [state, true]
  end if

  if (callee == "copyBytes" or raw_name == "copyBytes") then
    if nargs != 5 then
      state.diagnostics = state.diagnostics +["copyBytes() expects exactly 5 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    lid_cb = _next_lid(state)
    l_cb_done = "copybytes_done_" + lid_cb
    l_cb_fail = "copybytes_fail_" + lid_cb
    l_cb_min_dst = "copybytes_min_dst_" + lid_cb
    l_cb_min_src = "copybytes_min_src_" + lid_cb

    state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
    state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)

    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_cb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_cb_fail)

    state.asm = a.mov_r64_r64(state.asm, "r8", "r8")
    state.asm = a.mov_r64_r64(state.asm, "r10", "r8")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r8", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)

    state.asm = a.mov_r64_r64(state.asm, "r10", "r9")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.cmp_r64_imm(state.asm, "r9", 0)
    state.asm = a.jcc(state.asm, "l", l_cb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "r9", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_cb_fail)

    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", call_args_base + 32)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_cb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
    state.asm = a.jcc(state.asm, "l", l_cb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_cb_fail)

    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
    state.asm = a.cmp_r32_r32(state.asm, "eax", "r10d")
    state.asm = a.jcc(state.asm, "ge", l_cb_done)
    state.asm = a.sub_r32_r32(state.asm, "r10d", "eax")

    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r8", 4)
    state.asm = a.cmp_r32_r32(state.asm, "r9d", "edx")
    state.asm = a.jcc(state.asm, "ge", l_cb_done)
    state.asm = a.sub_r32_r32(state.asm, "edx", "r9d")

    state.asm = a.cmp_r32_r32(state.asm, "ecx", "r10d")
    state.asm = a.jcc(state.asm, "le", l_cb_min_dst)
    state.asm = a.mov_r32_r32(state.asm, "ecx", "r10d")
    state.asm = a.mark(state.asm, l_cb_min_dst)
    state.asm = a.cmp_r32_r32(state.asm, "ecx", "edx")
    state.asm = a.jcc(state.asm, "le", l_cb_min_src)
    state.asm = a.mov_r32_r32(state.asm, "ecx", "edx")
    state.asm = a.mark(state.asm, l_cb_min_src)
    state.asm = a.test_r32_r32(state.asm, "ecx", "ecx")
    state.asm = a.jcc(state.asm, "le", l_cb_done)

    state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r8", 8)
    state.asm = a.add_r64_r64(state.asm, "rdx", "r9")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "ecx")
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_move_bytes")
    state.asm = a.jmp(state.asm, l_cb_done)

    state.asm = a.mark(state.asm, l_cb_fail)
    state.asm = a.mark(state.asm, l_cb_done)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  if (callee == "fillBytes" or raw_name == "fillBytes") then
    if nargs != 4 then
      state.diagnostics = state.diagnostics +["fillBytes() expects exactly 4 arguments"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if

    lid_fb = _next_lid(state)
    l_fb_done = "fillbytes_done_" + lid_fb
    l_fb_fail = "fillbytes_fail_" + lid_fb
    l_fb_len_ok = "fillbytes_len_ok_" + lid_fb

    state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
    state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)

    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
    state.asm = a.jcc(state.asm, "l", l_fb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_fb_fail)

    state.asm = a.mov_r64_r64(state.asm, "rcx", "r8")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
    state.asm = a.jcc(state.asm, "l", l_fb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 0x7FFFFFFF)
    state.asm = a.jcc(state.asm, "g", l_fb_fail)

    state.asm = a.mov_r64_r64(state.asm, "r9", "r9")
    state.asm = a.mov_r64_r64(state.asm, "r10", "r9")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", l_fb_fail)
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.cmp_r64_imm(state.asm, "r9", 0)
    state.asm = a.jcc(state.asm, "l", l_fb_fail)
    state.asm = a.cmp_r64_imm(state.asm, "r9", 255)
    state.asm = a.jcc(state.asm, "g", l_fb_fail)

    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
    state.asm = a.cmp_r32_r32(state.asm, "eax", "r10d")
    state.asm = a.jcc(state.asm, "ge", l_fb_done)
    state.asm = a.sub_r32_r32(state.asm, "r10d", "eax")

    state.asm = a.mov_r32_r32(state.asm, "edx", "ecx")
    state.asm = a.cmp_r32_r32(state.asm, "edx", "r10d")
    state.asm = a.jcc(state.asm, "le", l_fb_len_ok)
    state.asm = a.mov_r32_r32(state.asm, "edx", "r10d")
    state.asm = a.mark(state.asm, l_fb_len_ok)
    state.asm = a.test_r32_r32(state.asm, "edx", "edx")
    state.asm = a.jcc(state.asm, "le", l_fb_done)

    state.asm = a.mov_r32_r32(state.asm, "r8d", "r9d")
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_fill_bytes")
    state.asm = a.jmp(state.asm, l_fb_done)

    state.asm = a.mark(state.asm, l_fb_fail)
    state.asm = a.mark(state.asm, l_fb_done)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return [state, true]
  end if

  if (callee == "decodeZ" or raw_name == "decodeZ") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["decodeZ() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    lid_dz = _next_lid(state)
    l_dz_fail = "decodeZ_fail_" + lid_dz
    l_dz_after = "decodeZ_after_" + lid_dz
    tmp_dz = core.alloc_expr_temps(state, 16)
    tmp_dz_ok = typeof(tmp_dz) == "int" and tmp_dz > 0
    if not tmp_dz_ok then tmp_dz = 0x2F0 end if

    state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_dz_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rcx", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_dz_fail)

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dz, "rcx")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rcx", 4)
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rcx", 8)
    state.asm = a.call(state.asm, "fn_scan_nul_bytes")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")

    state.asm = a.mov_r64_r64(state.asm, "r11", "r8")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.or_r64_imm8(state.asm, "r11", c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dz + 8, "r11")

    state.asm = a.mov_r32_r32(state.asm, "ecx", "r8d")
    state.asm = a.add_r32_imm(state.asm, "ecx", 9)
    state.asm = a.call(state.asm, "fn_alloc")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_dz + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r32_r32(state.asm, "r8d", "r8d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "r8d")
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_dz)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_dz, "r11")
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r10", 8)
    state.asm = a.mov_r32_r32(state.asm, "r8d", "r8d")
    state.asm = a.call(state.asm, "fn_copy_bytes")
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_dz)
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_dz + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_r64_r64(state.asm, "rax", "r8")
    state.asm = a.add_rax_imm8(state.asm, 8)
    state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)
    state.asm = a.mov_rax_r11(state.asm)
    state.asm = a.jmp(state.asm, l_dz_after)

    state.asm = a.mark(state.asm, l_dz_fail)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

    state.asm = a.mark(state.asm, l_dz_after)
    if tmp_dz_ok then state = core.release_expr_temps(state, 16) end if
    return [state, true]
  end if

  if (callee == "decode16Z" or raw_name == "decode16Z") then
    if nargs != 1 then
      state.diagnostics = state.diagnostics +["decode16Z() expects exactly 1 argument"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return [state, true]
    end if
    lid_d16 = _next_lid(state)
    l_d16_fail = "decode16Z_fail_" + lid_d16
    l_d16_after = "decode16Z_after_" + lid_d16
    tmp_d16 = core.alloc_expr_temps(state, 32)
    tmp_d16_ok = typeof(tmp_d16) == "int" and tmp_d16 > 0
    if not tmp_d16_ok then tmp_d16 = 0x2D0 end if

    state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_d16_fail)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rcx", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", l_d16_fail)

    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16, "rcx")
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rcx", 4)
    state.asm = a.sar_r64_imm8(state.asm, "rdx", 1)
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rcx", 8)
    state.asm = a.call(state.asm, "fn_scan_nul_wchars")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")

    state.asm = a.mov_r64_r64(state.asm, "r11", "r8")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.or_r64_imm8(state.asm, "r11", c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16 + 8, "r11")

    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_d16)
    state.asm = a.lea_r64_membase_disp(state.asm, "r8", "r8", 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", tmp_d16 + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.mov_r32_r32(state.asm, "r9d", "r9d")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x28, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_WideCharToMultiByte")
    state.asm = a.call_rax(state.asm)
    state.asm = a.cmp_rax_imm8(state.asm, 0)
    state.asm = a.jcc(state.asm, "e", l_d16_fail)

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
    state.asm = a.or_r64_imm8(state.asm, "r10", c.TAG_INT)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16 + 16, "r10")

    state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.add_r32_imm(state.asm, "ecx", 9)
    state.asm = a.call(state.asm, "fn_alloc")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_d16 + 16)
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.mov_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "r10d")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_d16 + 24, "r11")

    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_d16)
    state.asm = a.lea_r64_membase_disp(state.asm, "r8", "r8", 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", tmp_d16 + 8)
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.mov_r32_r32(state.asm, "r9d", "r9d")
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_d16 + 24)
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "r11", 8)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", tmp_d16 + 16)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_WideCharToMultiByte")
    state.asm = a.call_rax(state.asm)
    state.asm = a.cmp_rax_imm8(state.asm, 0)
    state.asm = a.jcc(state.asm, "e", l_d16_fail)

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", tmp_d16 + 24)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_d16 + 16)
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_r64_r64(state.asm, "rax", "r10")
    state.asm = a.add_rax_imm8(state.asm, 8)
    state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)
    state.asm = a.mov_rax_r11(state.asm)
    state.asm = a.jmp(state.asm, l_d16_after)

    state.asm = a.mark(state.asm, l_d16_fail)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

    state.asm = a.mark(state.asm, l_d16_after)
    if tmp_d16_ok then state = core.release_expr_temps(state, 32) end if
    return [state, true]
  end if

  return [state, false]
end function

/// Lower emit native value helper call expression behavior to native x64.
/// @internal
function _emit_native_value_helper_call(state, callee, raw_name, call_args, nargs)
  nm = callee
  if raw_name != "" then nm = raw_name end if
  lbl = ""
  arity = 0

  if nm == "stringSlice" then
    lbl = "fn_string_slice"
    arity = 3
  end if
  if nm == "bytesStartsWith" then
    lbl = "fn_bytes_startswith"
    arity = 2
  end if
  if nm == "bytesHash" then
    lbl = "fn_bytes_hash"
    arity = 1
  end if
  if nm == "stringHash" then
    lbl = "fn_string_hash"
    arity = 1
  end if
  if nm == "str" then
    lbl = "fn_value_to_string"
    arity = 1
  end if
  if nm == "bytesEndsWith" then
    lbl = "fn_bytes_endswith"
    arity = 2
  end if
  if nm == "bytesIndexOf" then
    lbl = "fn_bytes_indexof"
    arity = 3
  end if
  if nm == "bytesLastIndexOf" then
    lbl = "fn_bytes_lastindexof"
    arity = 2
  end if
  if nm == "bytesCompare" then
    lbl = "fn_bytes_compare"
    arity = 2
  end if
  if nm == "stringIndexOf" then
    lbl = "fn_string_indexof"
    arity = 3
  end if
  if nm == "stringLastIndexOf" then
    lbl = "fn_string_lastindexof"
    arity = 2
  end if
  if nm == "stringStartsWith" then
    lbl = "fn_string_startswith"
    arity = 2
  end if
  if nm == "stringEndsWith" then
    lbl = "fn_string_endswith"
    arity = 2
  end if
  if nm == "stringRepeat" then
    lbl = "fn_string_repeat"
    arity = 2
  end if
  if nm == "stringTrimLeftAscii" then
    lbl = "fn_string_ltrim_ascii"
    arity = 1
  end if
  if nm == "stringTrimRightAscii" then
    lbl = "fn_string_rtrim_ascii"
    arity = 1
  end if
  if nm == "stringTrimAscii" then
    lbl = "fn_string_trim_ascii"
    arity = 1
  end if
  if nm == "stringIsBlankAscii" then
    lbl = "fn_string_is_blank_ascii"
    arity = 1
  end if
  if nm == "stringReverse" then
    lbl = "fn_string_reverse"
    arity = 1
  end if
  if nm == "stringToLowerAscii" then
    lbl = "fn_string_to_lower_ascii"
    arity = 1
  end if
  if nm == "stringToUpperAscii" then
    lbl = "fn_string_to_upper_ascii"
    arity = 1
  end if
  if nm == "stringEqualsIgnoreCaseAscii" then
    lbl = "fn_string_eq_ignore_case_ascii"
    arity = 2
  end if
  if nm == "stringJoin" then
    lbl = "fn_string_join"
    arity = 2
  end if

  if lbl == "" or nargs != arity then return [state, false] end if

  if arity == 1 then
    state = cg_emit_expr(state, call_args[0])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, lbl)
    return [state, true]
  end if

  tmp_off = core.alloc_expr_temps(state, arity * 8)
  for i = 0 to arity - 1
    state = cg_emit_expr(state, call_args[i])
    state.asm = a.mov_rsp_disp32_rax(state.asm, tmp_off + i * 8)
  end for
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", tmp_off)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_off + 8)
  if arity == 3 then
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", tmp_off + 16)
  end if
  state.asm = a.call(state.asm, lbl)
  state = core.free_expr_temps(state, arity * 8)
  return [state, true]
end function

/// Lower expr heap cfg bool expression behavior to native x64.
/// @internal
function _expr_heap_cfg_bool(state, key, defaultv)
  if typeof(state) != "struct" or typeof(state.heap_config) != "array" or len(state.heap_config) <= 0 then return defaultv end if
  for ci = 0 to len(state.heap_config) - 1
    it = state.heap_config[ci]
    if typeof(it) == "array" and len(it) >= 2 and typeof(it[0]) == "string" and it[0] == key then
      if typeof(it[1]) == "bool" then return it[1] end if
      return defaultv
    end if
  end for
  return defaultv
end function

/// Lower direct user call enabled expression behavior to native x64.
/// @internal
function _direct_user_call_enabled(state, qname)
  // Keep the old unguarded fast path available for controlled experiments,
  // but do not use it by default: a top-level function binding can legally be
  // rebound at runtime.  The guarded path below preserves that behaviour.
  return _expr_heap_cfg_bool(state, "cg_unguarded_direct_user_calls", false)
end function

/// Select constructor, direct-call, extern, or indirect-call lowering for a generic call.
/// @internal
function _emit_expr_call_generic(state, cal, callee, raw_name, call_args, nargs, member_runtime, raw_class_constructor)
  skip_call_args_eval = false
  direct_struct_constructor = false
  constructor_shadowed = _member_base_shadowed(state, cal)
  direct_user_global = false
  direct_user_name = ""
  generic_nonmember_candidate = false
  compiletime_member_callable = false
  cal_kind_skip = _coerce_name(t.ast_kind(cal))
  if constructor_shadowed and cal_kind_skip != "Member" then generic_nonmember_candidate = true end if
  if cal_kind_skip == "Member" and member_runtime == false then
    compiletime_member_callable = true
  end if
  if t.ast_is_node(cal) and cal_kind_skip != "Member" then
    skip_qn = callee
    if skip_qn == "" then skip_qn = raw_name end if
    if skip_qn != "" then
      skip_fn = _user_function_get(state, skip_qn)
      if typeof(skip_fn) == "struct" then
        // A user function with a builtin spelling still needs rooted indirect
        // arguments. Otherwise callee evaluation reuses released argument slots.
        generic_nonmember_candidate = true
        skip_bind = scope.cg_resolve_binding(state, skip_qn)
        if (typeof(skip_bind) != "struct" or skip_bind.kind == "global") and _direct_user_call_enabled(state, skip_qn) then
          direct_user_global = true
          direct_user_name = skip_qn
        end if
      end if
    end if

    if direct_user_global == false then
      special_qn = skip_qn
      if special_qn == "" then
        generic_nonmember_candidate = true
      else
        is_special = false
        if special_qn == "array" then is_special = true end if
        if special_qn == "bytes" or special_qn == "byteBuffer" then is_special = true end if
        if special_qn == "len" or special_qn == "typeof" or special_qn == "typeName" then is_special = true end if
        if special_qn == "input" or special_qn == "decode" or special_qn == "decodeZ" or special_qn == "decode16Z" then is_special = true end if
        if special_qn == "slice" or special_qn == "copyBytes" or special_qn == "fillBytes" then is_special = true end if
        if special_qn == "hex" or special_qn == "fromHex" or special_qn == "error" then is_special = true end if
        if special_qn == "nativeBytesPtr" or special_qn == "__ml_native_call0" or special_qn == "__ml_native_shared" then is_special = true end if
        if special_qn == "nativeIsBinaryStruct" or special_qn == "nativeBinaryPtr" or special_qn == "nativeBinarySize" or special_qn == "nativeBinaryOffset" or special_qn == "nativeBinaryRefOffset" then is_special = true end if
        if special_qn == "nativeRawValue" then is_special = true end if
        if special_qn == "nativeValueFromRaw" then is_special = true end if
        if special_qn == "nativeHeapBase" or special_qn == "nativeHeapFrontier" then is_special = true end if
        if special_qn == "nativeCallback" or special_qn == "nativeCallbackWithContext" or special_qn == "nativeCall" or special_qn == "nativePointerRead" or special_qn == "nativePointerWrite" then is_special = true end if
        if special_qn == "gc_collect" or special_qn == "gc_collect_async" or special_qn == "gc_frame_step" or special_qn == "gc_set_limit" or special_qn == "gc_stat" or special_qn == "gc_lock_stat" or special_qn == "callStats" then is_special = true end if
        if special_qn == "heap_count" or special_qn == "heap_bytes_used" or special_qn == "heap_free_bytes" or special_qn == "heap_free_blocks" then is_special = true end if
        if special_qn == "heap_bytes_committed" or special_qn == "heap_bytes_reserved" then is_special = true end if
        if is_special == false and _state_struct_id_get(state, special_qn, 0) == 0 then
          generic_nonmember_candidate = true
        end if
      end if
    end if
  end if
  skip_scallee = callee
  skip_sid = _state_struct_id_get(state, skip_scallee, 0)
  if skip_sid == 0 and raw_name != "" and raw_name != skip_scallee then
    skip_sid2 = _state_struct_id_get(state, raw_name, 0)
    if skip_sid2 != 0 then
      skip_sid = skip_sid2
    end if
  end if
  if skip_sid != 0 and constructor_shadowed == false then direct_struct_constructor = true end if
  // Generic indirect calls materialize [callee, arg0, ...] in one dedicated temp area later.
  // Runtime member function values like state.action.acp2 must also use that path,
  // otherwise the later callee temp can reuse and overwrite the pre-evaluated args.
  // If we pre-evaluate args into a temporary buffer here and release it before callee eval,
  // the callee expression can reuse the same expr-temp slots and corrupt the saved args.
  if compiletime_member_callable or member_runtime or direct_struct_constructor or generic_nonmember_candidate or direct_user_global then skip_call_args_eval = true end if

  // Evaluate args left-to-right into a nested-safe temp area first.
  // Nested calls inside argument expressions can use rsp+0x20 too, so we
  // must not build the outer call argument vector there directly.
  call_args_base = 0
  call_args_alloc = false
  if nargs > 0 then
    if skip_call_args_eval then
      // Generic indirect-call lowering evaluates arguments directly into rooted temp slots later.
    else
      call_args_base = core.alloc_expr_temps(state, nargs * 8)
      if typeof(call_args_base) == "int" and call_args_base > 0 then
        call_args_alloc = true
      else
        call_args_base = 0x300
      end if

      state = _emit_call_args_eval_recursive(state, call_args, 0, nargs, call_args_base)

      // Materialize canonical outgoing arg slots after all arg expressions ran.
      for cpi = 0 to nargs - 1
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", call_args_base + cpi * 8)
        if cpi < 4 then
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + cpi * 8, "rax")
        end if
      end for

      if call_args_alloc then
        state = core.release_expr_temps(state, nargs * 8)
      end if
    end if
  end if

  if skip_call_args_eval then
    // Indirect/devirtualized call paths reload directly from rooted temp slots.
  else
    if nargs >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20) end if
    if nargs >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x28) end if
    if nargs >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 0x30) end if
    if nargs >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", 0x38) end if
  end if

  if raw_name == "" and t.ast_kind(cal) == "Member" then
    raw_name = _expr_to_qualname(state, cal)
  end if

  handled_generic_builtin = _emit_generic_call_builtin_cases(state, callee, raw_name, call_args, nargs, call_args_base)
  if typeof(handled_generic_builtin) == "array" and len(handled_generic_builtin) >= 2 then
    state = handled_generic_builtin[0]
    if handled_generic_builtin[1] then return state end if
  end if

  inline_name = callee
  if inline_name == "" then inline_name = raw_name end if
  inline_fn = _user_function_get(state, inline_name)
  inline_used_bytes = 0
  if typeof(state._inline_emitted_bytes) == "struct" then
    inline_used_bytes = t.fastmap_get(state._inline_emitted_bytes, inline_name, 0)
    if typeof(inline_used_bytes) != "int" then inline_used_bytes = 0 end if
  end if
  if state.asm.debug_enabled == false and inline_used_bytes < _pgo_inline_budget(state, inline_name) and t.fastmap_get(state.mutable_user_functions, inline_name, 0) == 0 and typeof(inline_fn) == "struct" and _function_wants_inline(inline_fn, state.operator_overloads_present) and _call_args_have_stack_variadic(call_args) == false and _inline_call_eligible(inline_fn) then
    inline_binding = scope.cg_resolve_binding(state, inline_name)
    if typeof(inline_binding) != "struct" or inline_binding.kind == "global" then
      state = _emit_inline_call(state, inline_name, call_args)
      state = _emit_auto_errprop(state)
      return state
    end if
  end if

  scallee = callee
  sid = _state_struct_id_get(state, scallee, 0)
  if sid == 0 and raw_name != "" and raw_name != scallee then
    sid2 = _state_struct_id_get(state, raw_name, 0)
    if sid2 != 0 then
      sid = sid2
      scallee = raw_name
    end if
  end if
  if sid != 0 and constructor_shadowed == false then return _emit_direct_struct_constructor(state, scallee, sid, call_args, nargs, raw_class_constructor) end if
  if direct_user_global and direct_user_name != "" then
    return _emit_direct_user_call(state, direct_user_name, call_args, nargs)
  end if
  extern_result = _try_emit_direct_extern_call(state, cal, callee, raw_name, call_args, nargs)
  state = extern_result[0]
  if extern_result[1] then return state end if
  return _emit_indirect_callable_call(state, cal, callee, raw_name, call_args, nargs, call_args_base, skip_call_args_eval)
end function

/// Emit a statically resolved struct construction while preserving field guards.
/// @internal
function _emit_direct_struct_constructor(state, scallee, sid, call_args, nargs, raw_class_constructor)
    if _oop_arr_has(state.abstract_classes, scallee) and not raw_class_constructor then
      state.diagnostics = state.diagnostics + ["Cannot instantiate abstract class '" + scallee + "'"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    expected = 0
    flds = _state_struct_fields_get(state, scallee)
    if typeof(flds) == "array" then expected = len(flds) end if

    if sid == c.ERROR_STRUCT_ID then
      if nargs != 2 and nargs != 5 then
        state.diagnostics = state.diagnostics +["Struct " + scallee + " expects 2 args, got " + nargs]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
    else
      if expected != nargs then
        state.diagnostics = state.diagnostics +["Struct " + scallee + " expects " + expected + " args, got " + nargs]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
    end if

    if sid == c.ERROR_STRUCT_ID and nargs == 2 then
      state.asm = a.mov_rcx_imm32(state.asm, 48)
      state.asm = a.call(state.asm, "fn_alloc")
      base_err = core.alloc_expr_temps(state, 8)
      base_err_ok = typeof(base_err) == "int" and base_err > 0
      if not base_err_ok then base_err = 0x2F8 end if
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_err, "rax")
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)
      state = cg_emit_expr(state, call_args[0])
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_err)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "rax")
      state = cg_emit_expr(state, call_args[1])
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_err)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_err)
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", base_err)
      if base_err_ok then state = core.release_expr_temps(state, 8) end if
      return state
    end if

    binary_layout = _extern_struct_get(state, scallee)
    is_binary = typeof(binary_layout) == "struct" and try(binary_layout.is_binary) == true
    alloc_size = 8 + nargs * 8
    if is_binary then alloc_size = 8 + binary_layout.size end if
    state.asm = a.mov_rcx_imm32(state.asm, alloc_size)
    state.asm = a.call(state.asm, "fn_alloc")
    base_struct = core.alloc_expr_temps(state, 8)
    base_struct_ok = typeof(base_struct) == "int" and base_struct > 0
    if not base_struct_ok then base_struct = 0x2F8 end if
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_struct, "rax")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
    state = native_semantics.type_store(state, "r11", 4, "struct", sid)
    if is_binary then state = emit_binary_zero_payload(state, "r11", binary_layout.size) end if
    field_contracts = _state_struct_field_types_get(state, scallee)
    field_failure = ""
    if is_binary then field_failure = "struct_fields_done_" + _next_lid(state) end if
    if typeof(field_contracts) == "array" and not is_binary then
      for each contract in field_contracts
        if typeof(contract[0]) == "string" and contract[0] != "" then
          field_failure = "struct_fields_done_" + _next_lid(state)
          break
        end if
      end for
    end if
    if nargs > 0 then
      for fi = 0 to nargs - 1
        if is_binary then
          state = cg_emit_expr(state, call_args[fi])
          state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_struct)
          state = emit_binary_field_store(state, s.toLowerAscii(binary_layout.types[fi]), "r11", 8 + binary_layout.offsets[fi], field_failure)
        else
        guarded_arg = call_args[fi]
        guarded = false
        if raw_class_constructor and t.ast_kind(guarded_arg) == "TypeGuard" and guarded_arg.binding_write == 4 then
          guarded_arg = guarded_arg.expr
        else if typeof(field_contracts) == "array" and fi < len(field_contracts) then
          contract = field_contracts[fi]
          if typeof(contract) == "array" and len(contract) >= 2 and typeof(contract[0]) == "string" then
            guarded_arg = ml.TypeGuard("TypeGuard", guarded_arg, contract[0], contract[1], t.ast_pos(call_args[fi]), t.ast_filename(call_args[fi]), 2)
            guarded = true
          end if
        end if
        if guarded then
          state = _emit_expr_type_guard(state, guarded_arg, field_failure)
        else
          state = cg_emit_expr(state, guarded_arg)
        end if
        state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_struct)
        state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8 + fi * 8, "rax")
        end if
      end for
    end if
    init_method = ""
    if typeof(_named_array_get(state.class_ancestors, scallee)) == "array" and not raw_class_constructor then
      init_method = _method_map_get(_state_struct_methods_get(state, scallee), "init")
    end if
    if init_method != "" then
      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base_struct)
      state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
      state.asm = a.call(state.asm, "fn_user_" + init_method)
      state = _emit_auto_errprop(state)
    end if
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", base_struct)
    if field_failure != "" then state.asm = a.mark(state.asm, field_failure) end if
    if base_struct_ok then state = core.free_expr_temps(state, 8) end if
    if field_failure != "" then state = _emit_auto_errprop(state) end if
    return state
end function

/// Emit an unguarded direct call selected by the explicit compiler fast-path option.
/// @internal
function _emit_direct_user_call(state, direct_user_name, call_args, nargs)
    direct_fn = _user_function_get(state, direct_user_name)
    if typeof(direct_fn) == "struct" then
      direct_expected = 0
      if typeof(direct_fn.params) == "array" then direct_expected = len(direct_fn.params) end if
      if nargs != direct_expected then
        state.diagnostics = state.diagnostics + ["Function " + direct_user_name + " expects " + direct_expected + " args, got " + nargs]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if

      direct_base = 0
      direct_base_ok = false
      if nargs > 0 then
        direct_base = core.alloc_expr_temps(state, nargs * 8)
        if typeof(direct_base) == "int" and direct_base > 0 then
          direct_base_ok = true
        else
          direct_base = 0x300
        end if

        for direct_ai = 0 to nargs - 1
          state = cg_emit_expr(state, call_args[direct_ai])
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", direct_base + direct_ai * 8, "rax")
        end for

        if nargs >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", direct_base + 0) end if
        if nargs >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", direct_base + 8) end if
        if nargs >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", direct_base + 16) end if
        if nargs >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", direct_base + 24) end if
        if nargs > 4 then
          for direct_si = 4 to nargs - 1
            state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", direct_base + direct_si * 8)
            state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (direct_si - 4) * 8, "r10")
          end for
        end if
      end if

      state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
      state.asm = a.call(state.asm, "fn_user_" + direct_user_name)
      state = _emit_auto_errprop(state)
      if direct_base_ok then state = core.free_expr_temps(state, nargs * 8) end if
      return state
    end if
    return state
end function

/// Try the shortened extern-call form that supplies omitted trailing `out` arguments.
/// @internal
function _try_emit_direct_extern_call(state, cal, callee, raw_name, call_args, nargs)
  // Direct extern calls may omit trailing `out` parameters. Full-arity calls
  // keep using the first-class OBJ_BUILTIN stub for backward compatibility.
  ext_name = callee
  ext_sig = _extern_sig_get(state, ext_name)
  if typeof(ext_sig) != "struct" and raw_name != "" then
    ext_name = raw_name
    ext_sig = _extern_sig_get(state, ext_name)
  end if
  if typeof(ext_sig) == "struct" then
    ext_binding = scope.cg_resolve_binding(state, ext_name)
    if typeof(ext_binding) != "struct" or ext_binding.kind == "global" then
      ext_params = try(ext_sig.params)
      if typeof(ext_params) != "array" then ext_params = [] end if
      ext_total = len(ext_params)
      ext_required = ext_total
      while ext_required > 0
        ep = ext_params[ext_required - 1]
        if typeof(ep) != "struct" or typeof(try(ep.is_out)) != "bool" or ep.is_out == false then break end if
        ext_required = ext_required - 1
      end while
      if nargs < ext_required or nargs > ext_total then
        want = "" + ext_total
        if ext_required != ext_total then want = "" + ext_required + ".." + ext_total end if
        state.diagnostics = state.diagnostics + ["Extern " + ext_name + " expects " + want + " args, got " + nargs]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return [state, true]
      end if
      if nargs < ext_total then
        state = _emit_extern_call(state, cal, call_args, "", ext_name, t.ast_pos(cal))
        state = _emit_auto_errprop(state)
        return [state, true]
      end if
    end if
  end if
  return [state, false]
end function

/// Emit the runtime-tag dispatch shared by first-class and member callables.
/// @internal
function _emit_indirect_callable_call(state, cal, callee, raw_name, call_args, nargs, call_args_base, skip_call_args_eval)
  // Indirect callable dispatch (first-class function values).
  state.call_indirect_count = state.call_indirect_count + 1
  callee_is_member = false
  direct_guard_obj_lbl = ""
  direct_guard_call_lbl = ""
  direct_guard_builtin_nargs = false
  callee_desc = ""
  recv_desc = "receiver"
  meth_desc = "member"
  if t.ast_kind(cal) == "Member" then
    callee_is_member = true
    ppq = _qname_parts_any(cal)
    if typeof(ppq) == "array" and len(ppq) > 0 then
      callee_desc = s.join(ppq, ".")
    end if
    if callee_desc == "" then
      mnx0 = _coerce_name(try(cal.name))
      if mnx0 == "" then mnx0 = _coerce_name(try(cal.field)) end if
      callee_desc = mnx0
    end if
    if callee_desc != "" then
      last_dot = -1
      for di = 0 to len(callee_desc) - 1
        if callee_desc[di] == "." then last_dot = di end if
      end for
      if last_dot >= 0 then
        recv_desc = s.substr(callee_desc, 0, last_dot)
        meth_desc = s.substr(callee_desc, last_dot + 1, len(callee_desc) - last_dot - 1)
      else
        meth_desc = callee_desc
      end if
    end if
    if recv_desc == "" then recv_desc = "receiver" end if
    if meth_desc == "" then meth_desc = "member" end if
  end if
  if callee_desc == "" then
    if callee != "" then
      callee_desc = callee
    else
      callee_desc = raw_name
    end if
  end if
  if callee_desc == "" then callee_desc = "<value>" end if

  if callee_is_member == false then
    dg_name = callee
    if dg_name == "" then dg_name = raw_name end if
    if dg_name != "" then
      b_dg = scope.cg_resolve_binding(state, dg_name)
      if typeof(b_dg) != "struct" or b_dg.kind == "global" then
        fn = _user_function_get(state, dg_name)
        if typeof(fn) == "struct" then
          expected_args_dg = 0
          if typeof(fn.params) == "array" then expected_args_dg = len(fn.params) end if
          if nargs != expected_args_dg then
            state.diagnostics = state.diagnostics + ["Function " + dg_name + " expects " + expected_args_dg + " args, got " + nargs]
            state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
            return state
          end if
          // Guarded devirtualization preserves runtime rebinding semantics.
          // Canonical .mlo fragments support the same cross-fragment rel32
          // relocations, so both pipelines make the same lowering choice.
          obj_lbl_dg = _strpair_get(state.function_static_obj_labels, dg_name)
          if obj_lbl_dg != "" then
            direct_guard_obj_lbl = obj_lbl_dg
            direct_guard_call_lbl = "fn_user_" + dg_name
            direct_guard_builtin_nargs = false
          end if
        else
          sp_code = ""
          sp_min = 0
          sp_max = -1
          if typeof(state.builtin_specs) == "array" then
            for bi_dg = 0 to len(state.builtin_specs) - 1
              sp = state.builtin_specs[bi_dg]
              if typeof(sp) != "array" or len(sp) < 4 then continue end if
              if _coerce_name(sp[0]) != dg_name then continue end if
              if typeof(sp[1]) == "int" then sp_min = sp[1] end if
              if typeof(sp[2]) == "int" then sp_max = sp[2] end if
              sp_code = _coerce_name(sp[3])
              break
            end for
          end if
          if sp_code != "" then
            obj_lbl_dg = _strpair_get(state.builtin_static_obj_labels, dg_name)
            if obj_lbl_dg != "" and nargs >= sp_min and nargs <= sp_max then
              direct_guard_obj_lbl = obj_lbl_dg
              direct_guard_call_lbl = sp_code
              direct_guard_builtin_nargs = true
            end if
          else
            obj_lbl_dg = _strpair_get(state.extern_static_obj_labels, dg_name)
            stub_lbl_dg = _strpair_get(state.extern_stub_labels, dg_name)
            if obj_lbl_dg != "" and stub_lbl_dg != "" then
              direct_guard_obj_lbl = obj_lbl_dg
              direct_guard_call_lbl = stub_lbl_dg
              direct_guard_builtin_nargs = true
            end if
          end if
        end if
      end if
    end if
  end if
  // Unified indirect-call lowering for member and non-member calls.
  if true then
    diag_extra_nm = 0
    if callee_is_member then diag_extra_nm = 24 end if
    stack_varargs_nm = []
    stack_vararg_bytes_nm = 0
    if typeof(call_args) == "array" and len(call_args) > 0 then
      for sva_i = 0 to len(call_args) - 1
        sva_arg = call_args[sva_i]
        if typeof(sva_arg) == "struct" and t.ast_kind(sva_arg) == "ArrayLit" and typeof(try(sva_arg.stack_variadic)) == "bool" and sva_arg.stack_variadic then
          stack_varargs_nm = stack_varargs_nm + [[sva_i, sva_arg, stack_vararg_bytes_nm]]
          sva_items = try(sva_arg.items)
          if typeof(sva_items) != "array" then sva_items = [] end if
          stack_vararg_bytes_nm = stack_vararg_bytes_nm + 8 + len(sva_items) * 8
        end if
      end for
    end if
    temp_bytes_nm = (nargs + 1) * 8 + diag_extra_nm + stack_vararg_bytes_nm
    base_nm = core.alloc_expr_temps(state, temp_bytes_nm)
    if typeof(base_nm) != "int" or base_nm <= 0 then
      state.diagnostics = state.diagnostics + ["Expression temp overflow in indirect call lowering"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    if callee_is_member then
      void_imm_diag = t.enc_void()
      state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", base_nm + (nargs + 1) * 8 + 0, void_imm_diag, true)
      state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", base_nm + (nargs + 1) * 8 + 8, void_imm_diag, true)
      state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", base_nm + (nargs + 1) * 8 + 16, void_imm_diag, true)
    end if

    state = cg_emit_expr(state, cal)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_nm, "rax")

    // Match the Python frontend's evaluation order: preserve the callee first,
    // then initialize the call-scoped variadic views before evaluating args.
    stack_region_nm = base_nm + (nargs + 1) * 8 + diag_extra_nm
    if len(stack_varargs_nm) > 0 then
      for sva_i = 0 to len(stack_varargs_nm) - 1
        sva_rec = stack_varargs_nm[sva_i]
        sva_items = try(sva_rec[1].items)
        if typeof(sva_items) != "array" then sva_items = [] end if
        sva_base = stack_region_nm + sva_rec[2]
        state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", sva_base, c.OBJ_ARRAY_IMM, false)
        state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", sva_base + 4, len(sva_items), false)
        if len(sva_items) > 0 then
          for svi = 0 to len(sva_items) - 1
            state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", sva_base + 8 + svi * 8, t.enc_void(), true)
          end for
        end if
      end for
    end if

    if nargs > 0 then
      for argi_nm = 0 to nargs - 1
        if skip_call_args_eval then
          arg_nm = call_args[argi_nm]
          if typeof(arg_nm) == "int" and arg_nm == 0 then
            state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
          else
            stack_match_nm = -1
            if len(stack_varargs_nm) > 0 then
              for sva_i = 0 to len(stack_varargs_nm) - 1
                if stack_varargs_nm[sva_i][0] == argi_nm then stack_match_nm = sva_i; break end if
              end for
            end if
            if stack_match_nm >= 0 then
              sva_rec = stack_varargs_nm[stack_match_nm]
              sva_items = try(sva_rec[1].items)
              if typeof(sva_items) != "array" then sva_items = [] end if
              sva_base = stack_region_nm + sva_rec[2]
              if len(sva_items) > 0 then
                for svi = 0 to len(sva_items) - 1
                  state = cg_emit_expr(state, sva_items[svi])
                  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", sva_base + 8 + svi * 8, "rax")
                end for
              end if
              state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rsp", sva_base)
            else
              state = cg_emit_expr(state, arg_nm)
            end if
          end if
        else
          state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", call_args_base + argi_nm * 8)
        end if
        state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_nm + (argi_nm + 1) * 8, "rax")
      end for
    end if

    devirt_done_lbl_nm = ""
    if direct_guard_obj_lbl != "" and direct_guard_call_lbl != "" then
      l_devirt_indirect_nm = "icall_devirt_indirect_" + _next_lid(state)
      devirt_done_lbl_nm = "icall_devirt_done_" + _next_lid(state)

      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_nm)
      state.asm = a.lea_rax_rip(state.asm, direct_guard_obj_lbl)
      state.asm = a.cmp_r64_r64(state.asm, "r11", "rax")
      state.asm = a.jcc(state.asm, "ne", l_devirt_indirect_nm)

      if nargs >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base_nm + 8) end if
      if nargs >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base_nm + 16) end if
      if nargs >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", base_nm + 24) end if
      if nargs >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", base_nm + 32) end if
      if nargs > 4 then
        for si_nm = 4 to nargs - 1
          state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base_nm + (si_nm + 1) * 8)
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (si_nm - 4) * 8, "r10")
        end for
      end if

      if direct_guard_builtin_nargs then
        state.asm = a.mov_r32_imm32(state.asm, "r10d", nargs)
      else
        state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
      end if
      state.asm = a.call(state.asm, direct_guard_call_lbl)
      state = _emit_auto_errprop(state)
      state.asm = a.jmp(state.asm, devirt_done_lbl_nm)
      state.asm = a.mark(state.asm, l_devirt_indirect_nm)
    end if

    if nargs >= 1 then state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", base_nm + 8) end if
    if nargs >= 2 then state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", base_nm + 16) end if
    if nargs >= 3 then state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", base_nm + 24) end if
    if nargs >= 4 then state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", base_nm + 32) end if
    if nargs > 4 then
      for so_nm = 4 to nargs - 1
        state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base_nm + (so_nm + 1) * 8)
        state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (so_nm - 4) * 8, "r10")
      end for
    end if

    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_nm)

    fid_nm = _next_lid(state)
    l_fail_nm = "icall_fail_" + fid_nm
    l_done_nm = "icall_done_" + fid_nm
    l_fun_nm = "icall_fun_" + fid_nm
    l_clo_nm = "icall_clo_" + fid_nm
    l_stt_nm = "icall_stt_" + fid_nm
    l_blt_nm = "icall_blt_" + fid_nm

    state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "ne", l_fail_nm)

    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 0)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_FUNCTION)
    state.asm = a.jcc(state.asm, "e", l_fun_nm)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_CLOSURE)
    state.asm = a.jcc(state.asm, "e", l_clo_nm)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_STRUCTTYPE)
    state.asm = a.jcc(state.asm, "e", l_stt_nm)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_BUILTIN)
    state.asm = a.jcc(state.asm, "e", l_blt_nm)
    state.asm = a.jmp(state.asm, l_fail_nm)

    state.asm = a.mark(state.asm, l_fun_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "ne", l_fail_nm)
    state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
    state.asm = a.call_membase_disp(state.asm, "r11", 8)
    state.asm = a.jmp(state.asm, l_done_nm)

    state.asm = a.mark(state.asm, l_clo_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "ne", l_fail_nm)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r11", 16)
    state.asm = a.call_membase_disp(state.asm, "r11", 8)
    state.asm = a.jmp(state.asm, l_done_nm)

    state.asm = a.mark(state.asm, l_blt_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "g", l_fail_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 8)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "l", l_fail_nm)
    state.asm = a.mov_r32_imm32(state.asm, "r10d", nargs)
    state.asm = a.call_membase_disp(state.asm, "r11", 16)
    state.asm = a.jmp(state.asm, l_done_nm)

    state.asm = a.mark(state.asm, l_stt_nm)
    if native_semantics.active(state) then
      // The host knows field contracts and binary layouts of its own types.
      captures = []
      for ni = 0 to nargs
        captures = captures + [ml.DeferredCapture("DeferredCapture", base_nm + ni * 8, t.ast_pos(cal), t.ast_filename(cal))]
      end for
      state = emit_native_semantic_call(state, "call:" + nargs, captures, cal)
      state.asm = a.jmp(state.asm, l_done_nm)
    end if
    lid_class_nm = _next_lid(state)
    l_stt_concrete_nm = "icall_stt_concrete_" + lid_class_nm
    l_stt_fields_nm = "icall_stt_fields_" + lid_class_nm
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 12)
    state.asm = a.and_r32_imm(state.asm, "r10d", 1)
    state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.jcc(state.asm, "e", l_stt_concrete_nm)
    state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "Cannot instantiate abstract class")
    state.asm = a.jmp(state.asm, l_done_nm)
    state.asm = a.mark(state.asm, l_stt_concrete_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 12)
    state.asm = a.and_r32_imm(state.asm, "r10d", 4)
    state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.jcc(state.asm, "e", l_stt_fields_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 24)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "g", l_fail_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 28)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "l", l_fail_nm)
    state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
    state.asm = a.call_membase_disp(state.asm, "r11", 32 + nargs * 8)
    state.asm = a.jmp(state.asm, l_done_nm)
    state.asm = a.mark(state.asm, l_stt_fields_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
    state.asm = a.cmp_r32_imm(state.asm, "r10d", nargs)
    state.asm = a.jcc(state.asm, "ne", l_fail_nm)

    if nargs == 2 then
      lid_err_nm = _next_lid(state)
      l_stt_norm_nm = "icall_stt_normal_" + lid_err_nm

      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 8)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.ERROR_STRUCT_ID)
      state.asm = a.jcc(state.asm, "ne", l_stt_norm_nm)

      state.asm = a.mov_rcx_imm32(state.asm, 48)
      state.asm = a.call(state.asm, "fn_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base_nm + 8)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "r10")
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base_nm + 16)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "r10")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")
      state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
      state.asm = a.jmp(state.asm, l_done_nm)

      state.asm = a.mark(state.asm, l_stt_norm_nm)
    end if

    state = _emit_indirect_struct_guards(state, nargs, base_nm, l_done_nm, cal)
    binary_indirect = []
    if typeof(state.extern_abi_structs) == "array" then
      for each layout in state.extern_abi_structs
        if try(layout.is_binary) == true and len(layout.fields) == nargs then
          sid_binary = _state_struct_id_get(state, layout.qname, -1)
          if sid_binary >= 0 then binary_indirect = binary_indirect + [[sid_binary, layout]] end if
        end if
      end for
    end if
    if len(binary_indirect) > 0 then
      regular_indirect = "icall_stt_regular_" + _next_lid(state)
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_nm)
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 8)
      for each arm in binary_indirect
        state = native_semantics.type_cmp(state, "r10d", "struct", arm[0])
        state.asm = a.jcc(state.asm, "e", "icall_binary_" + arm[0] + "_" + regular_indirect)
      end for
      state.asm = a.jmp(state.asm, regular_indirect)
      for each arm in binary_indirect
        layout = arm[1]
        state.asm = a.mark(state.asm, "icall_binary_" + arm[0] + "_" + regular_indirect)
        state.asm = a.mov_rcx_imm32(state.asm, 8 + layout.size)
        state.asm = a.call(state.asm, "fn_alloc")
        state.asm = a.mov_r64_r64(state.asm, "r12", "rax")
        state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 0, c.OBJ_STRUCT, false)
        state = native_semantics.type_store(state, "r12", 4, "struct", arm[0])
        state = emit_binary_zero_payload(state, "r12", layout.size)
        if nargs > 0 then
          for fi_binary = 0 to nargs - 1
            state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", base_nm + (fi_binary + 1) * 8)
            state = emit_binary_field_store(state, s.toLowerAscii(layout.types[fi_binary]), "r12", 8 + layout.offsets[fi_binary], l_done_nm)
          end for
        end if
        state.asm = a.mov_r64_r64(state.asm, "rax", "r12")
        state.asm = a.jmp(state.asm, l_done_nm)
      end for
      state.asm = a.mark(state.asm, regular_indirect)
    end if
    state.asm = a.mov_rcx_imm32(state.asm, 8 + nargs * 8)
    state.asm = a.call(state.asm, "fn_alloc")
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_nm)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rax", 0, c.OBJ_STRUCT, false)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 8)
    state.asm = a.mov_membase_disp_r32(state.asm, "rax", 4, "r10d")
    if nargs > 0 then
      for fi_nm = 0 to nargs - 1
        state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", base_nm + (fi_nm + 1) * 8)
        state.asm = a.mov_membase_disp_r64(state.asm, "rax", 8 + fi_nm * 8, "r10")
      end for
    end if
    l_stt_no_init_nm = "icall_stt_no_init_" + lid_class_nm
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_nm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 12)
    state.asm = a.and_r32_imm(state.asm, "r10d", 2)
    state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.jcc(state.asm, "e", l_stt_no_init_nm)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", base_nm, "rax")
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
    state.asm = a.call_membase_disp(state.asm, "r11", 16)
    state = _emit_auto_errprop(state)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", base_nm)
    state.asm = a.mark(state.asm, l_stt_no_init_nm)
    state.asm = a.jmp(state.asm, l_done_nm)

    state.asm = a.mark(state.asm, l_fail_nm)
    lid_void_nm = _next_lid(state)
    l_not_void_nm = "icall_not_void_" + lid_void_nm
    state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
    state.asm = a.and_r64_imm(state.asm, "r10", 7)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "ne", l_not_void_nm)
    if callee_is_member then
      state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "'" + recv_desc + "' has no function '" + meth_desc + "'")
    else
      state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, "Cannot call void")
    end if
    state.asm = a.jmp(state.asm, l_done_nm)

    state.asm = a.mark(state.asm, l_not_void_nm)
    if callee_is_member then
      if callee_desc == "" then callee_desc = "member" end if
      lbl_pref_nm = "objstr_" + _next_lid(state)
      state.rdata = d.rdata_add_obj_string(state.rdata, lbl_pref_nm, "Cannot call '" + callee_desc + "' with " + nargs + " args (expected ")
      lbl_p3_nm = "objstr_" + _next_lid(state)
      state.rdata = d.rdata_add_obj_string(state.rdata, lbl_p3_nm, "..")
      lbl_p4_nm = "objstr_" + _next_lid(state)
      state.rdata = d.rdata_add_obj_string(state.rdata, lbl_p4_nm, ")")

      tmp_nm = base_nm + (nargs + 1) * 8
      lid_mdiag_nm = _next_lid(state)
      l_msimple_nm = "icall_mdiag_simple_" + lid_mdiag_nm
      l_mfun_nm = "icall_mdiag_fun_" + lid_mdiag_nm
      l_mblt_nm = "icall_mdiag_blt_" + lid_mdiag_nm
      l_mstt_nm = "icall_mdiag_stt_" + lid_mdiag_nm
      l_mdone_nm = "icall_mdiag_done_" + lid_mdiag_nm

      state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
      state.asm = a.and_r64_imm(state.asm, "r10", 7)
      state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
      state.asm = a.jcc(state.asm, "ne", l_msimple_nm)
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 0)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_FUNCTION)
      state.asm = a.jcc(state.asm, "e", l_mfun_nm)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_CLOSURE)
      state.asm = a.jcc(state.asm, "e", l_mfun_nm)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_BUILTIN)
      state.asm = a.jcc(state.asm, "e", l_mblt_nm)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_STRUCTTYPE)
      state.asm = a.jcc(state.asm, "e", l_mstt_nm)
      state.asm = a.jmp(state.asm, l_msimple_nm)

      state.asm = a.mark(state.asm, l_mfun_nm)
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
      state.asm = a.mov_r64_r64(state.asm, "r10", "r10")
      state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
      state.asm = a.or_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm + 8, "r10")

      state.asm = a.lea_rax_rip(state.asm, lbl_pref_nm)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_nm + 8)
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.lea_rax_rip(state.asm, lbl_p4_nm)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm, "rax")

      state.asm = a.mov_rcx_imm32(state.asm, 48)
      state.asm = a.call(state.asm, "fn_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(c.ERR_CALL_NOT_CALLABLE))
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_nm)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "r10")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")
      state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
      state.asm = a.jmp(state.asm, l_mdone_nm)

      state.asm = a.mark(state.asm, l_mblt_nm)
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
      state.asm = a.mov_r64_r64(state.asm, "r10", "r10")
      state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
      state.asm = a.or_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm + 8, "r10")
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 8)
      state.asm = a.mov_r64_r64(state.asm, "r10", "r10")
      state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
      state.asm = a.or_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm + 16, "r10")

      state.asm = a.lea_rax_rip(state.asm, lbl_pref_nm)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_nm + 8)
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.lea_rax_rip(state.asm, lbl_p3_nm)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_nm + 16)
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.lea_rax_rip(state.asm, lbl_p4_nm)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm, "rax")

      state.asm = a.mov_rcx_imm32(state.asm, 48)
      state.asm = a.call(state.asm, "fn_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(c.ERR_CALL_NOT_CALLABLE))
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_nm)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "r10")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")
      state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
      state.asm = a.jmp(state.asm, l_mdone_nm)

      state.asm = a.mark(state.asm, l_mstt_nm)
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", 4)
      state.asm = a.mov_r64_r64(state.asm, "r10", "r10")
      state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
      state.asm = a.or_r64_imm(state.asm, "r10", c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm + 8, "r10")

      state.asm = a.lea_rax_rip(state.asm, lbl_pref_nm)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", tmp_nm + 8)
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.lea_rax_rip(state.asm, lbl_p4_nm)
      state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
      state.asm = a.call(state.asm, "fn_add_string")
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tmp_nm, "rax")

      state.asm = a.mov_rcx_imm32(state.asm, 48)
      state.asm = a.call(state.asm, "fn_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)
      state.asm = a.mov_rax_imm64(state.asm, t.enc_int(c.ERR_CALL_NOT_CALLABLE))
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "rax")
      state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", tmp_nm)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "r10")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")
      state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
      state.asm = a.jmp(state.asm, l_mdone_nm)

      state.asm = a.mark(state.asm, l_msimple_nm)
      msg_simple_nm = "Cannot call '" + callee_desc + "' with " + nargs + " args"
      state = _emit_make_error_const(state, c.ERR_CALL_NOT_CALLABLE, msg_simple_nm)
      state.asm = a.mark(state.asm, l_mdone_nm)
    else
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    end if

    state.asm = a.mark(state.asm, l_done_nm)
    state = _emit_auto_errprop(state)
    if devirt_done_lbl_nm != "" then
      state.asm = a.mark(state.asm, devirt_done_lbl_nm)
    end if

    state = core.free_expr_temps(state, temp_bytes_nm)
    void_imm_nm = t.enc_void()
    if nargs > 4 then
      for clr_nm = 4 to nargs - 1
        state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20 + (clr_nm - 4) * 8, void_imm_nm, true)
      end for
    end if
    return state
  end if

end function


/// Lower emit expr array lit expression behavior to native x64.
/// @internal
function _emit_expr_array_lit(state, expr)
  n = 0
  items_lit = try(expr.items)
  if typeof(items_lit) == "array" then
    items_lit = _filter_expr_list_separator_artifacts(items_lit)
    n = len(items_lit)
  end if

  imm_items = []
  all_imm = true
  all_scalar = true
  if n > 0 then
    for i = 0 to n - 1
      enc = _opt_try_const_immediate_encoded(state, items_lit[i])
      if enc == 0 then
        all_imm = false
        // A tagged 61-bit integer may need all 64 bits when encoded. The
        // compiler cannot store that encoding in its own int, but the array
        // still contains no managed pointers. Emit its elements normally and
        // retain the scalar-array header, matching the Python backend.
        scalar = cg_expr_try_const_value(state, items_lit[i])
        if scalar.ok == false or typeof(scalar.value) != "int" then
          all_scalar = false
          break
        end if
      else
        imm_items = imm_items + [enc]
      end if
    end for
  end if

  state.asm = a.mov_rcx_imm32(state.asm, 8 + n * 8)
  state.asm = a.call(state.asm, "fn_alloc")
  // Arbitrary array elements may inline statement bodies that use the normal
  // non-volatile scratch registers without crossing an ABI call boundary.
  // Keep the managed base in its published stack-root slot throughout element
  // evaluation so a clobbered cached register can never override that root.
  base_tmp = core.alloc_expr_value_temp(state, false)
  state = core.expr_value_temp_store_rax(state, base_tmp)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  if all_scalar then
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY_IMM, false)
  else
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
  end if
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, n, false)

  if n > 0 then
    if all_imm then
      for i = 0 to n - 1
        state.asm = a.mov_rax_imm64(state.asm, imm_items[i])
        state = core.expr_value_temp_load(state, "r11", base_tmp)
        state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8 + i * 8, "rax")
      end for
    else
      i = 0
      while i < n
        if i < 0 or i >= len(items_lit) then break end if
        state = cg_emit_expr(state, items_lit[i])
        state = core.expr_value_temp_load(state, "r11", base_tmp)
        state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8 + i * 8, "rax")
        i = i + 1
      end while
    end if
  end if
  state = core.expr_value_temp_load(state, "rax", base_tmp)
  state = core.free_expr_value_temp(state, base_tmp)
  return state
end function

/// Lower emit expr unsupported expression behavior to native x64.
/// @internal
function _emit_expr_unsupported(state, expr, k)
  loc = ""
  fn_dbg = _coerce_name(t.ast_filename(expr))
  pos_dbg = t.ast_pos(expr)
  if fn_dbg != "" and typeof(pos_dbg) == "int" then loc = " at " + fn_dbg + ":" + pos_dbg end if
  if fn_dbg != "" and loc == "" then loc = " at " + fn_dbg end if
  ctx_dbg = _coerce_name(try(state._debug_current_function))
  if ctx_dbg == "" then ctx_dbg = _coerce_name(try(state.current_qname_prefix)) end if
  if ctx_dbg != "" then loc = loc + " in " + ctx_dbg end if
  extra = ""
  if k == "" then
    type_dbg = typeName(expr)
    kind_dbg = _coerce_name(try(expr.kind))
    name_dbg = _coerce_name(t.ast_name(expr))
    value_dbg = _coerce_name(t.ast_value(expr))
    value_ty_dbg = typeof(t.ast_value(expr))
    extra = "<missing node_kind> type=" + type_dbg + " kind=" + kind_dbg + " name=" + name_dbg + " value_type=" + value_ty_dbg + " value=" + value_dbg
  else
    value_dbg2 = _coerce_name(t.ast_value(expr))
    kind_dbg2 = _coerce_name(try(expr.kind))
    extra = k
    if kind_dbg2 != "" or value_dbg2 != "" then
      extra = extra + " kind=" + kind_dbg2 + " value=" + value_dbg2
    end if
  end if
  state.diagnostics = state.diagnostics +["Unsupported expression type: " + extra + loc]
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function


/// Compatibility wrappers (Python CodegenExpr parity).
/// @internal
function _abi_ty_to_str(abi_ty)
  if typeof(abi_ty) == "string" then return abi_ty end if
  if typeof(abi_ty) == "struct" then
    if typeof(abi_ty.ty) == "string" then return abi_ty.ty end if
    if typeof(abi_ty.type) == "string" then return abi_ty.type end if
    if typeof(abi_ty.name) == "string" then return abi_ty.name end if
  end if
  return ""
end function

/// Lower qname parts expression behavior to native x64.
/// @internal
function _qname_parts(state, ex)
  qn = _expr_to_qualname(state, ex)
  if qn == "" then return [] end if
  return s.split(qn, ".")
end function

/// Lower qname of expression behavior to native x64.
/// @internal
function _qname_of(state, ex, call_arity = -1)
  if t.ast_is_node(ex) == false then return "" end if

  ex_kind = _coerce_name(t.ast_kind(ex))
  if ex_kind == "Var" then
    return _qualify_identifier(state, _coerce_name(t.ast_name(ex)))
  end if

  if ex_kind != "Member" then return "" end if

  parts2 = _qname_parts_any(ex)
  if typeof(parts2) != "array" or len(parts2) <= 0 then return "" end if

  full = s.join(parts2, ".")
  full_m = _apply_import_alias(state, full)

  base0 = _coerce_name(parts2[0])
  b0 = scope.cg_resolve_binding(state, base0)
  kind0 = ""
  if typeof(b0) == "struct" then kind0 = _coerce_name(b0.kind) end if
  base_localish = typeof(b0) == "struct" and kind0 != "" and kind0 != "global"
  if base_localish == false and _is_current_localish_name(state, base0) then base_localish = true end if
  if base_localish then return "" end if

  meth = _coerce_name(parts2[len(parts2) - 1])
  struct_qn = ""
  if len(parts2) >= 2 then
    for pi = 0 to len(parts2) - 2
      if struct_qn != "" then struct_qn = struct_qn + "." end if
      struct_qn = struct_qn + _coerce_name(parts2[pi])
    end for
  end if
  struct_qn_m = _apply_import_alias(state, struct_qn)

  sqs = _qname_with_prefixes(state, struct_qn_m)
  if typeof(sqs) == "array" and len(sqs) > 0 then
    for sqi = 0 to len(sqs) - 1
      md = _state_struct_static_methods_get(state, sqs[sqi])
      if (typeof(md) == "array" and len(md) > 0) or typeof(md) == "struct" then
        if call_arity >= 0 then
          overload = _method_map_get(md, "__ml_overload$" + meth + "$" + call_arity)
          if overload != "" then return overload end if
        end if
        fn_qn = _method_map_get(md, meth)
        if fn_qn != "" then return fn_qn end if
      end if
    end for
  end if

  is_struct_type_ref = false
  if typeof(sqs) == "array" and len(sqs) > 0 then
    for sqi2 = 0 to len(sqs) - 1
      if typeof(_state_struct_fields_get(state, sqs[sqi2])) == "array" then
        if base_localish == false then is_struct_type_ref = true end if
        break
      end if
    end for
  end if

  alias_target0 = core._alias_scope_lookup(state, base0)
  if alias_target0 == "" then
    if typeof(state.import_aliases) == "array" then
      alias_target0 = _alias_lookup_array_exact(state.import_aliases, base0)
    else
      if typeof(state.import_alias_index) == "struct" then
        at0 = t.fastmap_get(state.import_alias_index, base0, "")
        if typeof(at0) == "string" then alias_target0 = at0 end if
      end if
      if alias_target0 == "" then
        alias_target0 = _alias_lookup(state.import_aliases, base0)
      end if
    end if
  end if

  if base_localish == false and alias_target0 == "" and _has_any_global_prefix(state, base0) == false then
    base_known_static = false
    base_cands0 = _qname_with_prefixes(state, base0)
    if typeof(base_cands0) == "array" and len(base_cands0) > 0 then
      for bci0 = 0 to len(base_cands0) - 1
        bq0 = _coerce_name(base_cands0[bci0])
        if bq0 == "" then continue end if
        if typeof(_state_struct_fields_get(state, bq0)) == "array" then
          base_known_static = true
          break
        end if
        if _state_enum_id_get(state, bq0, -1) >= 0 then
          base_known_static = true
          break
        end if
        bmd0 = _state_struct_static_methods_get(state, bq0)
        if typeof(bmd0) == "struct" then
          base_known_static = true
          break
        end if
        if typeof(bmd0) == "array" and len(bmd0) > 0 then
          base_known_static = true
          break
        end if
      end for
    end if
    if base_known_static == false then return "" end if
  end if

  full_cands = _qname_with_prefixes(state, full_m)
  if alias_target0 != "" and base_localish == false then
    if typeof(full_cands) == "array" and len(full_cands) > 0 then
      for fci = 0 to len(full_cands) - 1
        if _qname_exists(state, full_cands[fci]) then return full_cands[fci] end if
      end for
    end if
    return ""
  end if

  if is_struct_type_ref then
    if typeof(full_cands) == "array" and len(full_cands) > 0 then
      for fci2 = 0 to len(full_cands) - 1
        if _qname_exists(state, full_cands[fci2]) then return full_cands[fci2] end if
      end for
    end if
    return ""
  end if

  if typeof(b0) == "struct" then return "" end if

  if typeof(full_cands) == "array" and len(full_cands) > 0 then
    for fci3 = 0 to len(full_cands) - 1
      if _qname_exists(state, full_cands[fci3]) then return full_cands[fci3] end if
    end for
  end if

  return ""
end function

/// Lower qname with prefixes expression behavior to native x64.
/// @internal
function _qname_with_prefixes(state, qname)
  if typeof(qname) != "string" or qname == "" then return [] end if
  vals_b = t.arr_chunk_new(4)
  vals_b = t.arr_chunk_push(vals_b, qname)
  vals = t.arr_chunk_finish(vals_b)

  p1 = state.current_qname_prefix
  if typeof(p1) == "string" and s.startsWith(p1, "__ml_ctor$") then p1 = s.substr(p1, 10, len(p1) - 10) end if
  if typeof(p1) == "string" and p1 != "" then
    if p1[len(p1) - 1] != "." then p1 = p1 + "." end if
    cand = p1 + qname
    if cand != qname then
      vals_b = t.arr_chunk_push(vals_b, cand)
      vals = t.arr_chunk_finish(vals_b)
    end if
  end if

  p2 = state.current_file_prefix
  if typeof(p2) == "string" and p2 != "" then
    if p2[len(p2) - 1] != "." then p2 = p2 + "." end if
    cand2 = p2 + qname
    hit = false
    for i = 0 to len(vals) - 1
      if vals[i] == cand2 then hit = true break end if
    end for
    if hit == false then
      vals_b = t.arr_chunk_push(vals_b, cand2)
      vals = t.arr_chunk_finish(vals_b)
    end if
  end if
  return vals
end function

/// Lower qualify dotted expression behavior to native x64.
/// @internal
function _qualify_dotted(state, name)
  return _qualify_identifier(state, name)
end function

/// Lower qname exists expression behavior to native x64.
/// @internal
function _qname_exists(state, qname)
  if typeof(qname) != "string" or qname == "" then return false end if
  if typeof(_user_function_get(state, qname)) == "struct" then return true end if
  if typeof(_extern_sig_get(state, qname)) == "struct" then return true end if
  if typeof(_state_struct_fields_get(state, qname)) == "array" then return true end if
  if _state_enum_id_get(state, qname, -1) >= 0 then return true end if
  // Enum variants are compile-time values even without runtime bindings.
  if s.contains(qname, ".") then
    parts = s.split(qname, ".")
    variant = parts[len(parts) - 1]
    base = _apply_import_alias(state, s.join(t.arr_drop_last(parts), "."))
    if _state_enum_id_get(state, base, -1) >= 0 then
      variants = _state_enum_variants_get(state, base)
      if typeof(variants) == "array" and _arr_has_str(variants, variant) then return true end if
    end if
  end if
  b = scope.cg_resolve_binding(state, qname)
  return typeof(b) == "struct"
end function

/// Reports whether has global prefix.
/// @internal
function _has_global_prefix(state, name)
  if typeof(name) != "string" then return false end if
  pref = state.current_file_prefix
  if typeof(pref) != "string" or pref == "" then return false end if
  if pref[len(pref) - 1] != "." then pref = pref + "." end if
  return s.startsWith(name, pref)
end function

/// Reports whether is instance method qname.
/// @internal
function _is_instance_method_qname(state, qname)
  if typeof(qname) != "string" then return false end if
  sm = state.struct_methods
  if typeof(sm) != "array" or len(sm) <= 0 then return false end if
  for i = 0 to len(sm) - 1
    it = sm[i]
    md = 0
    if typeof(it) == "struct" then
      md = it.values
    else
      if typeof(it) == "array" and len(it) >= 2 then md = it[1] end if
    end if
    if typeof(md) == "struct" then
      md_items = t.fastmap_items(md)
      if typeof(md_items) == "array" and len(md_items) > 0 then
        for j = 0 to len(md_items) - 1
          entm = md_items[j]
          fnq2 = ""
          if typeof(entm) == "array" and len(entm) >= 2 then fnq2 = _coerce_name(entm[1]) end if
          if fnq2 == qname then return true end if
        end for
      end if
      continue
    end if
    if typeof(md) != "array" or len(md) <= 0 then continue end if
    for j = 0 to len(md) - 1
      ent = md[j]
      fnq = ""
      if typeof(ent) == "struct" then
        fnq = _coerce_name(ent.value)
      else
        if typeof(ent) == "array" and len(ent) >= 2 then fnq = _coerce_name(ent[1]) end if
      end if
      if fnq == qname then return true end if
    end for
  end for
  return false
end function

/// Lower expr has this expression behavior to native x64.
/// @internal
function _expr_has_this(ex)
  if t.ast_is_node(ex) == false then return false end if
  k = _coerce_name(t.ast_kind(ex))
  if k == "Var" and typeof(t.ast_name(ex)) == "string" and t.ast_name(ex) == "this" then
    return true
  end if
  if k == "IsType" then
    return _expr_has_this(try(ex.expr))
  end if
  if k == "Member" then
    mt = try(ex.target)
    if t.ast_is_node(mt) == false then mt = try(ex.obj) end if
    if _expr_has_this(mt) then return true end if
  end if
  if k == "Unary" then
    return _expr_has_this(t.ast_right(ex))
  end if
  if k == "Bin" then
    return _expr_has_this(t.ast_left(ex)) or _expr_has_this(t.ast_right(ex))
  end if
  if k == "Call" then
    cal = try(ex.callee)
    if t.ast_is_node(cal) == false then cal = try(ex.func) end if
    if _expr_has_this(cal) then return true end if
    args = try(ex.args)
    if typeof(args) == "array" and len(args) > 0 then
      for i = 0 to len(args) - 1
        if _expr_has_this(args[i]) then return true end if
      end for
    end if
  end if
  if k == "Index" then
    return _expr_has_this(try(ex.target)) or _expr_has_this(try(ex.index))
  end if
  if k == "ArrayLit" then
    items = try(ex.items)
    if typeof(items) == "array" and len(items) > 0 then
      for ai = 0 to len(items) - 1
        if _expr_has_this(items[ai]) then return true end if
      end for
    end if
    return false
  end if
  if k == "StructInit" then
    values = try(ex.values)
    if typeof(values) == "array" and len(values) > 0 then
      for si = 0 to len(values) - 1
        if _expr_has_this(values[si]) then return true end if
      end for
    end if
    return false
  end if
  return false
end function

/// Lower stmt has this expression behavior to native x64.
/// @internal
function _stmt_has_this(st)
  if typeof(st) != "struct" then return false end if
  k = _coerce_name(try(st.node_kind))

  if k == "Print" or k == "ExprStmt" or k == "ConstDecl" or k == "Return" then
    if _expr_has_this(st.expr) then return true end if
    return false
  end if

  if k == "Assign" then
    if _coerce_name(st.name) == "this" then return true end if
    if _expr_has_this(st.expr) then return true end if
    return false
  end if

  if k == "SetMember" then
    if _expr_has_this(st.obj) then return true end if
    if _expr_has_this(st.expr) then return true end if
    return false
  end if

  if k == "SetIndex" then
    if _expr_has_this(st.target) then return true end if
    if _expr_has_this(st.index) then return true end if
    if _expr_has_this(st.expr) then return true end if
    return false
  end if

  if k == "If" then
    if _expr_has_this(st.cond) then return true end if
    if typeof(st.then_body) == "array" and len(st.then_body) > 0 then
      for i = 0 to len(st.then_body) - 1
        if _stmt_has_this(st.then_body[i]) then return true end if
      end for
    end if
    if typeof(st.elifs) == "array" and len(st.elifs) > 0 then
      for ei = 0 to len(st.elifs) - 1
        el = st.elifs[ei]
        if typeof(el) == "array" and len(el) >= 2 then
          if _expr_has_this(el[0]) then return true end if
          if typeof(el[1]) == "array" and len(el[1]) > 0 then
            for bi = 0 to len(el[1]) - 1
              if _stmt_has_this(el[1][bi]) then return true end if
            end for
          end if
        end if
      end for
    end if
    if typeof(st.else_body) == "array" and len(st.else_body) > 0 then
      for i2 = 0 to len(st.else_body) - 1
        if _stmt_has_this(st.else_body[i2]) then return true end if
      end for
    end if
    return false
  end if

  if k == "While" then
    if _expr_has_this(st.cond) then return true end if
    if typeof(st.body) == "array" and len(st.body) > 0 then
      for wi = 0 to len(st.body) - 1
        if _stmt_has_this(st.body[wi]) then return true end if
      end for
    end if
    return false
  end if

  if k == "DoWhile" then
    if typeof(st.body) == "array" and len(st.body) > 0 then
      for dwi = 0 to len(st.body) - 1
        if _stmt_has_this(st.body[dwi]) then return true end if
      end for
    end if
    if _expr_has_this(st.cond) then return true end if
    return false
  end if

  if k == "For" then
    if _expr_has_this(st.start) then return true end if
    if _expr_has_this(st.end_expr) then return true end if
    if typeof(st.body) == "array" and len(st.body) > 0 then
      for fi = 0 to len(st.body) - 1
        if _stmt_has_this(st.body[fi]) then return true end if
      end for
    end if
    return false
  end if

  if k == "ForEach" then
    if _expr_has_this(st.iterable) then return true end if
    if typeof(st.body) == "array" and len(st.body) > 0 then
      for fei = 0 to len(st.body) - 1
        if _stmt_has_this(st.body[fei]) then return true end if
      end for
    end if
    return false
  end if

  if k == "Switch" then
    if _expr_has_this(st.expr) then return true end if
    if typeof(st.cases) == "array" and len(st.cases) > 0 then
      for ci = 0 to len(st.cases) - 1
        cs = st.cases[ci]
        if typeof(cs) != "struct" then continue end if
        if _coerce_name(cs.kind) == "values" then
          if typeof(cs.values) == "array" and len(cs.values) > 0 then
            for vi = 0 to len(cs.values) - 1
              if _expr_has_this(cs.values[vi]) then return true end if
            end for
          end if
        else
          if _expr_has_this(cs.range_start) then return true end if
          if _expr_has_this(cs.range_end) then return true end if
        end if
        if typeof(cs.body) == "array" and len(cs.body) > 0 then
          for sbi = 0 to len(cs.body) - 1
            if _stmt_has_this(cs.body[sbi]) then return true end if
          end for
        end if
      end for
    end if
    if typeof(st.default_body) == "array" and len(st.default_body) > 0 then
      for dbi = 0 to len(st.default_body) - 1
        if _stmt_has_this(st.default_body[dbi]) then return true end if
      end for
    end if
    return false
  end if

  if k == "FunctionDef" then
    if typeof(st.body) == "array" and len(st.body) > 0 then
      for nfi = 0 to len(st.body) - 1
        if _stmt_has_this(st.body[nfi]) then return true end if
      end for
    end if
    return false
  end if

  return false
end function

/// Lower fn uses this expression behavior to native x64.
/// @internal
function _fn_uses_this(fn_node)
  if typeof(fn_node) != "struct" then return false end if
  cached_uses_this = try(fn_node._ml_uses_this)
  if typeof(cached_uses_this) == "bool" then return cached_uses_this end if
  uses = false
  if typeof(fn_node.body) == "array" and len(fn_node.body) > 0 then
    for i = 0 to len(fn_node.body) - 1
      if _stmt_has_this(fn_node.body[i]) then
        uses = true
        break
      end if
    end for
  end if
  return uses
end function

/// Reports whether contains nested fn.
/// @internal
function _contains_nested_fn(node)
  if typeof(node) != "struct" then return false end if
  if _coerce_name(try(node.node_kind)) == "FunctionDef" then return true end if

  if typeof(node.body) == "array" then
    for i = 0 to len(node.body) - 1
      if _contains_nested_fn(node.body[i]) then return true end if
    end for
  end if
  if typeof(node.then_body) == "array" then
    for i = 0 to len(node.then_body) - 1
      if _contains_nested_fn(node.then_body[i]) then return true end if
    end for
  end if
  if typeof(node.else_body) == "array" then
    for i = 0 to len(node.else_body) - 1
      if _contains_nested_fn(node.else_body[i]) then return true end if
    end for
  end if
  if t.ast_is_node(try(node.expr)) then
    if _contains_nested_fn(node.expr) then return true end if
  end if
  if t.ast_is_node(t.ast_left(node)) then
    if _contains_nested_fn(t.ast_left(node)) then return true end if
  end if
  if t.ast_is_node(t.ast_right(node)) then
    if _contains_nested_fn(t.ast_right(node)) then return true end if
  end if
  target = try(node.target)
  if typeof(target) == "struct" then
    if _contains_nested_fn(target) then return true end if
  end if
  if typeof(node.args) == "array" then
    for i = 0 to len(node.args) - 1
      if _contains_nested_fn(node.args[i]) then return true end if
    end for
  end if

  return false
end function

/// Lower extern dll base expression behavior to native x64.
/// @internal
function _extern_dll_base(dll, is_linux)
  identity = "" + dll
  if is_linux == false then identity = s.toLowerAscii(s.trim(identity)) end if
  return t.extern_library_label_token(identity)
end function

/// Out parameters always carry an address, even when their pointee is double. Keep that pointer in the integer ABI class on every target.
/// @internal
function _abi_param_is_double(abi_ty)
  if typeof(abi_ty) == "struct" and typeof(try(abi_ty.is_out)) == "bool" and abi_ty.is_out then
    return false
  end if
  ty = s.toLowerAscii(s.trim(_abi_ty_to_str(abi_ty)))
  return ty == "double" or ty == "f32"
end function

/// Lower extern iat label expression behavior to native x64.
/// @internal
function _extern_iat_label(dll, sym, is_linux, signature = void, target = "")
  if target == "macos-arm64" and typeof(signature) == "struct" then return darwinabi.iat_label(dll, sym, signature) end if
  return "iat_" + _extern_dll_base(dll, is_linux) + "_" + sym
end function

/// Lower emit make error const expression behavior to native x64.
/// @internal
function _emit_make_error_const(state, code, message)
  err_code = 0
  if typeof(code) == "int" then err_code = code end if
  msg = "" + message

  lbl = "objstr_" + _next_lid(state)
  state.rdata = d.rdata_add_obj_string(state.rdata, lbl, msg)

  // The message is an immortal rdata string; only immediates cross allocation.
  state.asm = a.mov_r64_tagged_int(state.asm, "rcx", err_code)
  state.asm = a.lea_rdx_rip(state.asm, lbl)
  state.asm = a.call(state.asm, "fn_make_error_const")
  return state
end function

/// Lower emit auto errprop expression behavior to native x64.
/// @internal
function _emit_auto_errprop(state)
  sup = 0
  if typeof(state.errprop_suppression) == "int" then sup = state.errprop_suppression end if
  if sup > 0 then return state end if

  lid = _next_lid(state)
  l_noerr = "errprop_noerr_" + lid
  l_cold = "errprop_cold_" + lid
  sync_cleanup_depth = 0
  if typeof(state.errprop_sync_depth) == "int" then sync_cleanup_depth = state.errprop_sync_depth end if

  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_noerr)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "ne", l_noerr)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rax", 4)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", c.ERROR_STRUCT_ID)
  state.asm = a.jcc(state.asm, "ne", l_noerr)

  // Library initialization returns the error to its caller directly, after
  // releasing any synchronized acquisitions held by the current expression.
  if state.library_mode and not state.in_function and typeof(state.func_ret_label) == "string" and state.func_ret_label != "" then
    if sync_cleanup_depth > 0 then
      for cleanup_i = 1 to sync_cleanup_depth
        state.asm = a.call(state.asm, "fn_sync_leave")
      end for
    end if
    state.asm = a.jmp(state.asm, state.func_ret_label)
    state.asm = a.mark(state.asm, l_noerr)
    return state
  end if

  if sync_cleanup_depth > 0 then
    for cleanup_i = 1 to sync_cleanup_depth
      state.asm = a.call(state.asm, "fn_sync_leave")
    end for
    if (state.in_function or state.library_mode) and typeof(state.func_ret_label) == "string" and state.func_ret_label != "" then
      state.asm = a.jmp(state.asm, state.func_ret_label)
    else
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.call(state.asm, "fn_unhandled_error_exit")
    end if
  else if core.defer_cold_block(state, l_cold, _emit_auto_errprop_cold_block) then
    state.asm = a.jmp(state.asm, l_cold)
  else
    if (state.in_function or state.library_mode) and typeof(state.func_ret_label) == "string" and state.func_ret_label != "" then
      state.asm = a.jmp(state.asm, state.func_ret_label)
    else
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.call(state.asm, "fn_unhandled_error_exit")
    end if
  end if

  state.asm = a.mark(state.asm, l_noerr)
  return state
end function

/// Lower emit auto errprop cold block expression behavior to native x64.
/// @internal
function _emit_auto_errprop_cold_block(state)
  if (state.in_function or state.library_mode) and typeof(state.func_ret_label) == "string" and state.func_ret_label != "" then
    state.asm = a.jmp(state.asm, state.func_ret_label)
  else
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.call(state.asm, "fn_unhandled_error_exit")
  end if
  return state
end function

/// Lower emit extern arg to native expression behavior to native x64.
/// @internal
function _emit_extern_arg_to_native(state, abi_ty, fail_label, pos, source_off, buffer_off)
  raw_ty = s.trim(_abi_ty_to_str(abi_ty))
  ty = s.toLowerAscii(raw_ty)
  if typeof(_extern_struct_get(state, raw_ty)) == "struct" then ty = "ptr" end if

  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)

  if ty == "int" or ty == "i64" or ty == "u64" or ty == "i32" or ty == "u32" or ty == "i16" or ty == "u16" or ty == "i8" or ty == "u8" then
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", fail_label)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    if ty == "i8" or ty == "u8" or ty == "i16" or ty == "u16" or ty == "i32" or ty == "u32" then
      shift = 32
      if ty == "i16" or ty == "u16" then shift = 48 end if
      if ty == "i8" or ty == "u8" then shift = 56 end if
      state.asm = a.shl_rax_imm8(state.asm, shift)
      if s.startsWith(ty, "i") then
        state.asm = a.sar_r64_imm8(state.asm, "rax", shift)
      else
        state.asm = a.shr_r64_imm8(state.asm, "rax", shift)
      end if
    end if
    return state
  end if

  if ty == "bool" then
    lid_b = _next_lid(state)
    l_is_bool = "extarg_bool_bool_" + lid_b
    l_done_bool = "extarg_bool_done_" + lid_b
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_BOOL)
    state.asm = a.jcc(state.asm, "e", l_is_bool)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "ne", fail_label)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.jmp(state.asm, l_done_bool)
    state.asm = a.mark(state.asm, l_is_bool)
    state.asm = a.shr_r64_imm8(state.asm, "rax", 3)
    state.asm = a.mark(state.asm, l_done_bool)
    return state
  end if

  if ty == "ptr" or ty == "pointer" then
    lid_p = _next_lid(state)
    l_int = "extarg_ptr_int_" + lid_p
    l_ptr = "extarg_ptr_ptr_" + lid_p
    l_void = "extarg_ptr_void_" + lid_p
    l_ok = "extarg_ptr_ok_" + lid_p
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
    state.asm = a.jcc(state.asm, "e", l_int)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "e", l_ptr)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_void)
    state.asm = a.jmp(state.asm, fail_label)
    state.asm = a.mark(state.asm, l_int)
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.jmp(state.asm, l_ok)
    state.asm = a.mark(state.asm, l_ptr)
    if state.target == "macos-arm64" then
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "e", l_ok)
      state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rax", 0)
      state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_NATIVE_PTR)
      state.asm = a.jcc(state.asm, "ne", l_ok)
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 8)
    end if
    state.asm = a.jmp(state.asm, l_ok)
    state.asm = a.mark(state.asm, l_void)
    state.asm = a.xor_eax_eax(state.asm)
    state.asm = a.jmp(state.asm, l_ok)
    state.asm = a.mark(state.asm, l_ok)
    return state
  end if

  if ty == "bytes" or ty == "buffer" or ty == "bytebuffer" then
    lid_bs = _next_lid(state)
    l_ptr_bs = "extarg_bytes_ptr_" + lid_bs
    l_void_bs = "extarg_bytes_void_" + lid_bs
    l_ok_bs = "extarg_bytes_ok_" + lid_bs
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "e", l_ptr_bs)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_void_bs)
    state.asm = a.jmp(state.asm, fail_label)
    state.asm = a.mark(state.asm, l_void_bs)
    state.asm = a.xor_eax_eax(state.asm)
    state.asm = a.jmp(state.asm, l_ok_bs)
    state.asm = a.mark(state.asm, l_ptr_bs)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
    state.asm = a.jcc(state.asm, "ne", fail_label)
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rax", 8)
    state.asm = a.jmp(state.asm, l_ok_bs)
    state.asm = a.mark(state.asm, l_ok_bs)
    return state
  end if

  if ty == "cstr" or ty == "cstring" then
    lid_cs = _next_lid(state)
    l_ptr_cs = "extarg_cstr_ptr_" + lid_cs
    l_void_cs = "extarg_cstr_void_" + lid_cs
    l_ok_cs = "extarg_cstr_ok_" + lid_cs
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "e", l_ptr_cs)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_void_cs)
    state.asm = a.jmp(state.asm, fail_label)
    state.asm = a.mark(state.asm, l_void_cs)
    state.asm = a.xor_eax_eax(state.asm)
    state.asm = a.jmp(state.asm, l_ok_cs)
    state.asm = a.mark(state.asm, l_ptr_cs)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
    state.asm = a.jcc(state.asm, "ne", fail_label)
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rax", 8)
    state.asm = a.jmp(state.asm, l_ok_cs)
    state.asm = a.mark(state.asm, l_ok_cs)
    return state
  end if

  if ty == "wstr" or ty == "wstring" then
    lid_ws = _next_lid(state)
    l_ptr_ws = "extarg_wstr_ptr_" + lid_ws
    l_void_ws = "extarg_wstr_void_" + lid_ws
    l_ok_ws = "extarg_wstr_ok_" + lid_ws
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
    state.asm = a.jcc(state.asm, "e", l_ptr_ws)
    state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
    state.asm = a.jcc(state.asm, "e", l_void_ws)
    state.asm = a.jmp(state.asm, fail_label)

    state.asm = a.mark(state.asm, l_void_ws)
    state.asm = a.xor_eax_eax(state.asm)
    state.asm = a.jmp(state.asm, l_ok_ws)

    state.asm = a.mark(state.asm, l_ptr_ws)
    state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
    state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
    state.asm = a.jcc(state.asm, "ne", fail_label)
    // UTF-16 needs at most one unit per UTF-8 byte, plus the NUL.
    // Leave space for the managed bytes header in the 32-bit size.
    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
    state.asm = a.cmp_r32_imm(state.asm, "ecx", 0x7FFFFFFA)
    state.asm = a.jcc(state.asm, "a", fail_label)
    state.asm = a.inc_r32(state.asm, "ecx")
    state.asm = a.shl_r64_imm8(state.asm, "rcx", 1)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.call(state.asm, "fn_bytes_alloc")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", buffer_off, "rax")

    // The input and destination remain rooted through the native call.
    state.asm = a.lea_r64_membase_disp(state.asm, "r10", "rax", 8)
    state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 4)
    state.asm = a.shr_r64_imm8(state.asm, "r11", 1)
    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", source_off)
    state.asm = a.add_r64_imm(state.asm, "r8", 8)
    state.asm = a.mov_r32_imm32(state.asm, "r9d", 0xFFFFFFFF)
    // Reserve shadow space and both stack arguments independently.
    state.asm = a.sub_rsp_imm8(state.asm, 0x30)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "r10")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "r11")
    state.asm = a.call_rip_qword(state.asm, "iat_MultiByteToWideChar")
    state.asm = a.add_rsp_imm8(state.asm, 0x30)
    state.asm = a.test_r32_r32(state.asm, "eax", "eax")
    state.asm = a.jcc(state.asm, "e", fail_label)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", buffer_off)
    state.asm = a.add_rax_imm8(state.asm, 8)

    state.asm = a.mark(state.asm, l_ok_ws)
    return state
  end if

  state.diagnostics = state.diagnostics + ["Unsupported extern ABI type '" + ty + "'"]
  state.asm = a.jmp(state.asm, fail_label)
  return state
end function

/// Lower emit extern ret from native expression behavior to native x64.
/// @internal
function _emit_extern_pointer_register(state, reg)
  lid = _next_lid(state)
  integer = "ptr_reg_int_" + lid
  done = "ptr_reg_done_" + lid
  nonvoid = "ptr_reg_nonvoid_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r10", reg)
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", integer)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "ne", nonvoid)
  state.asm = a.mov_r64_imm64(state.asm, reg, 0)
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, nonvoid)
  state.asm = a.test_r64_r64(state.asm, reg, reg)
  state.asm = a.jcc(state.asm, "e", done)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", reg, 0)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_NATIVE_PTR)
  state.asm = a.jcc(state.asm, "ne", done)
  state.asm = a.mov_r64_membase_disp(state.asm, reg, reg, 8)
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, integer)
  state.asm = a.sar_r64_imm8(state.asm, reg, 3)
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Decode a pointer/int/void without calls or touching another ABI register.
function _emit_native_pointer_value(state, fail)
  lid = _next_lid(state)
  integer = "ptr_value_int_" + lid
  done = "ptr_value_done_" + lid
  null = "ptr_value_null_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", integer)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "e", null)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", fail)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_NATIVE_PTR)
  state.asm = a.jcc(state.asm, "ne", fail)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 8)
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, integer)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, null)
  state.asm = a.mov_r64_imm64(state.asm, "rax", 0)
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Convert private native return values into tagged MiniLang values.
function _emit_extern_ret_from_native(state, abi_ty, fail_label, pos)
  ty = s.toLowerAscii(s.trim(_abi_ty_to_str(abi_ty)))
  if ty == "" or ty == "void" or ty == "none" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  if ty == "double" or ty == "f32" then
    state = core.emit_force_xmm0_to_float_value(state)
    return state
  end if

  if ty == "bool" then
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.setcc_r8(state.asm, "ne", "al")
    state.asm = a.movzx_r32_r8(state.asm, "eax", "al")
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
    return state
  end if

  if ty == "i8" or ty == "u8" or ty == "i16" or ty == "u16" or ty == "i32" or ty == "u32" then
    shift = 32
    if ty == "i16" or ty == "u16" then shift = 48 end if
    if ty == "i8" or ty == "u8" then shift = 56 end if
    state.asm = a.shl_rax_imm8(state.asm, shift)
    if s.startsWith(ty, "i") then
      state.asm = a.sar_r64_imm8(state.asm, "rax", shift)
    else
      state.asm = a.shr_r64_imm8(state.asm, "rax", shift)
    end if
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    return state
  end if

  if (ty == "ptr" or ty == "pointer") and state.target == "macos-arm64" then
    state.asm = a.call(state.asm, "fn_box_native_pointer")
    return state
  end if

  if ty == "int" or ty == "i64" or ty == "u64" or ty == "ptr" or ty == "pointer" then
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
    return state
  end if

  if ty == "cstr" or ty == "cstring" then
    state = mem.ensure_gc_data(state)
    lid = _next_lid(state)
    l_null = "extret_cstr_null_" + lid
    l_after = "extret_cstr_after_" + lid

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
    state.asm = a.or_r64_imm8(state.asm, "r10", c.TAG_INT)
    state.asm = a.mov_r64_r64(state.asm, "r11", "r10")
    state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp0")

    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", l_null)

    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp0")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    // Keep the conversion identical to the Python emitter and share the
    // native string/copy helpers instead of a separate inline implementation.
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.call(state.asm, "fn_strlen")
    state.asm = a.mov_r32_r32(state.asm, "r9d", "edx")
    state.asm = a.mov_r64_r64(state.asm, "r11", "r9")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.or_r64_imm8(state.asm, "r11", c.TAG_INT)
    state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp1")

    state.asm = a.mov_r32_r32(state.asm, "ecx", "r9d")
    state.asm = a.add_r32_imm(state.asm, "ecx", 9)
    state.asm = a.call(state.asm, "fn_alloc")

    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp2")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp1")
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
    state.asm = a.mov_r32_r32(state.asm, "r9d", "r9d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "r9d")

    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp0")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r10")
    state.asm = a.mov_r32_r32(state.asm, "r8d", "r9d")
    state.asm = a.call(state.asm, "fn_copy_bytes")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp2")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    // Volatile R9 is not preserved by the ELF copy helper. Reload the
    // authoritative header length before writing the terminating NUL.
    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "r11", 4)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_r64_r64(state.asm, "rax", "r9")
    state.asm = a.add_rax_imm8(state.asm, 8)
    state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)
    state.asm = a.mov_rax_r11(state.asm)
    state.asm = a.jmp(state.asm, l_after)

    state.asm = a.mark(state.asm, l_null)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

    state.asm = a.mark(state.asm, l_after)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp1")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp2")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    return state
  end if

  if ty == "wstr" or ty == "wstring" then
    state = mem.ensure_gc_data(state)
    lidw = _next_lid(state)
    l_null_w = "extret_wstr_null_" + lidw
    l_fail_w = "extret_wstr_fail_" + lidw
    l_after_w = "extret_wstr_after_" + lidw

    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r10", 3)
    state.asm = a.or_r64_imm8(state.asm, "r10", c.TAG_INT)
    state.asm = a.mov_r64_r64(state.asm, "r11", "r10")
    state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp0")

    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", l_null_w)

    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp0")
    state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r32_imm32(state.asm, "r9d", 0xFFFFFFFF)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x28, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_WideCharToMultiByte")
    state.asm = a.call_rax(state.asm)

    state.asm = a.cmp_rax_imm8(state.asm, 0)
    state.asm = a.jcc(state.asm, "e", l_fail_w)

    state.asm = a.dec_r32(state.asm, "eax")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
    state.asm = a.or_r64_imm8(state.asm, "r11", c.TAG_INT)
    state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp1")

    state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.add_r32_imm(state.asm, "ecx", 9)
    state.asm = a.call(state.asm, "fn_alloc")

    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp2")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp1")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.mov_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "r10d")

    state.asm = a.mov_rcx_imm32(state.asm, 65001)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp0")
    state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r32_imm32(state.asm, "r9d", 0xFFFFFFFF)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp2")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "r11", 8)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp1")
    state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
    state.asm = a.inc_r32(state.asm, "eax")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_WideCharToMultiByte")
    state.asm = a.call_rax(state.asm)

    state.asm = a.cmp_rax_imm8(state.asm, 0)
    state.asm = a.jcc(state.asm, "e", l_fail_w)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp2")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp1")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.sar_r64_imm8(state.asm, "r10", 3)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
    state.asm = a.add_r64_r64(state.asm, "rax", "r10")
    state.asm = a.add_rax_imm8(state.asm, 8)
    state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)
    state.asm = a.mov_rax_r11(state.asm)
    state.asm = a.jmp(state.asm, l_after_w)

    state.asm = a.mark(state.asm, l_fail_w)
    state = _emit_make_error_const(state, c.ERR_EXTERN_RET_WSTR_CONVERSION, "Extern return conversion failed: wstr (WideCharToMultiByte returned 0)")
    state.asm = a.jmp(state.asm, l_after_w)

    state.asm = a.mark(state.asm, l_null_w)
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

    state.asm = a.mark(state.asm, l_after_w)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp1")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp2")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    return state
  end if

  state.diagnostics = state.diagnostics + ["Unsupported extern return type '" + ty + "'"]
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Lower emit extern out from stack expression behavior to native x64.
/// @internal
function _emit_extern_out_from_stack(state, abi_ty, stack_off, pos)
  ty_raw = s.trim(_abi_ty_to_str(abi_ty))
  ty = s.toLowerAscii(ty_raw)
  ext = _extern_struct_get(state, ty_raw)
  if typeof(ext) == "struct" then
    fields = try(ext.fields)
    types = try(ext.types)
    offsets = try(ext.offsets)
    if typeof(fields) != "array" or typeof(types) != "array" or typeof(offsets) != "array" or len(fields) != len(types) or len(fields) != len(offsets) then
      state.diagnostics = state.diagnostics + ["Invalid extern struct layout for '" + ty_raw + "'"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    sid = _state_struct_id_get(state, ty_raw, 0)
    if sid == 0 then
      state.diagnostics = state.diagnostics + ["Invalid extern struct layout for '" + ty_raw + "'"]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    base_off = core.alloc_expr_temps(state, 8)
    state.asm = a.mov_rcx_imm32(state.asm, 8 + len(fields) * 8)
    state.asm = a.call(state.asm, "fn_alloc")
    state.asm = a.mov_rsp_disp32_rax(state.asm, base_off)
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
    state = native_semantics.type_store(state, "r11", 4, "struct", sid)
    if len(fields) > 0 then
      for efi = 0 to len(fields) - 1 a.mov_membase_disp_imm32(state.asm, "r11", 8 + efi * 8, 3, true) end for
      for efi = 0 to len(fields) - 1
        state = _emit_extern_out_from_stack(state, types[efi], stack_off + offsets[efi], pos)
        state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", base_off)
        state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8 + efi * 8, "rax")
      end for
    end if
    state.asm = a.mov_rax_rsp_disp32(state.asm, base_off)
    state = core.release_expr_temps(state, 8)
    return state
  end if

  if ty == "f32" then
    state.asm = a.movss_xmm_membase_disp(state.asm, "xmm0", "rsp", stack_off)
    state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm0", "xmm0")
    return core.emit_force_xmm0_to_float_value(state)
  end if
  if ty == "double" or ty == "f64" then
    state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", stack_off)
    return core.emit_force_xmm0_to_float_value(state)
  end if
  if state.target == "macos-arm64" and (ty == "i8" or ty == "u8" or ty == "i16" or ty == "u16" or ty == "i32" or ty == "u32" or ty == "bool") then
    width = 4
    if ty == "i8" or ty == "u8" or ty == "bool" then width = 1 end if
    if ty == "i16" or ty == "u16" then width = 2 end if
    darwinagg.load_native_scalar(state, stack_off, width)
  else if ty == "i8" or ty == "u8" or ty == "i16" or ty == "u16" or ty == "i32" or ty == "u32" or ty == "bool" then
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", stack_off)
  else
    state.asm = a.mov_rax_rsp_disp32(state.asm, stack_off)
  end if
  if ty == "bytes" or ty == "buffer" or ty == "bytebuffer" then ty = "ptr" end if
  return _emit_extern_ret_from_native(state, ty, "", pos)
end function

/// Whether an input parameter needs a converted UTF-16 buffer.
/// @internal
function _abi_param_is_wide(param)
  if typeof(param) == "struct" and typeof(try(param.is_out)) == "bool" and param.is_out then return false end if
  name = s.toLowerAscii(s.trim(_abi_ty_to_str(param)))
  return name == "wstr" or name == "wstring"
end function

/// Marshal one MiniLang call frame to the declared native ABI. Managed roots remain published across the call and out-values are normalized on return.
/// @internal
function _emit_extern_call(state, call_node, args, out_kind, out_name, pos)
  threaded_native = state.native_threads_possible
  qn = ""
  if typeof(out_name) == "string" then qn = out_name end if
  if qn == "" and typeof(call_node) == "struct" then
    cal = try(call_node.callee)
    if t.ast_is_node(cal) == false then cal = try(call_node.func) end if
    qn = _expr_to_qualname(state, cal)
  end if
  qn = _apply_import_alias(state, qn)
  sig = _extern_sig_get(state, qn)
  if typeof(sig) != "struct" then
    state.diagnostics = state.diagnostics + ["Unknown extern function '" + qn + "'"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  if state.target == "macos-arm64" and darwinagg.has_aggregate(state, sig) then
    stub_label = _strpair_get(state.extern_stub_labels, qn)
    return darwinagg.emit_direct_call(state, args, sig, stub_label, cg_emit_expr)
  end if

  ps = []
  if typeof(sig.params) == "array" then ps = sig.params end if
  if typeof(args) != "array" then args = [] end if
  nargs = len(args)
  native_nargs = len(ps)
  if nargs > native_nargs then
    state.diagnostics = state.diagnostics + ["Extern call arity mismatch: " + qn + " expects " + len(ps) + " args, got " + nargs]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  omitted = native_nargs - nargs
  if omitted > 0 then
    for ovi = nargs to native_nargs - 1
      op = ps[ovi]
      if typeof(op) != "struct" or typeof(try(op.is_out)) != "bool" or op.is_out == false then
        state.diagnostics = state.diagnostics + ["Extern call arity mismatch: " + qn + " expects " + len(ps) + " args, got " + nargs]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
    end for
  end if

  dll = _coerce_name(sig.dll)
  sym = _coerce_name(sig.symbol_name)
  if sym == "" then
    qps = s.split(qn, ".")
    if typeof(qps) == "array" and len(qps) > 0 then
      sym = qps[len(qps) - 1]
    end if
  end if
  if sym == "" then sym = _coerce_name(sig.name) end if

  l_fail = "L_extern_fail_" + _next_lid(state)
  l_cleanup = "L_extern_cleanup_" + _next_lid(state)
  l_done = "L_extern_done_" + _next_lid(state)
  wide_count = 0
  if nargs > 0 then
    for wi = 0 to nargs - 1
      if _abi_param_is_wide(ps[wi]) then wide_count = wide_count + 1 end if
    end for
  end if
  // Root the arguments and UTF-16 allocations. Wide calls also reserve
  // private native slots so nested argument evaluation cannot reuse them.
  local_size = (nargs + wide_count) * 8
  if wide_count > 0 then local_size = local_size + native_nargs * 8 end if
  root_base = 0
  if local_size > 0 then
    root_base = core.alloc_expr_temps(state, local_size)
    if typeof(root_base) != "int" or root_base <= 0 then return state end if
  end if
  wide_off = root_base + nargs * 8
  native_base = state.call_temp_base
  if wide_count > 0 then native_base = wide_off + wide_count * 8 end if

  out_offsets = array(native_nargs, 0)
  out_bytes = 0
  if omitted > 0 then
    for obi = nargs to native_nargs - 1
      oty = s.trim(_abi_ty_to_str(ps[obi]))
      olayout = _extern_struct_get(state, oty)
      osize = 8
      oalign = 8
      if typeof(olayout) == "struct" then
        if typeof(olayout.size) == "int" and olayout.size > 0 then osize = olayout.size end if
        if typeof(olayout.align) == "int" and olayout.align > 0 then oalign = olayout.align end if
      end if
      out_bytes = t.align_up(out_bytes, oalign)
      out_offsets[obi] = out_bytes
      padded = t.align_up(osize, 8)
      if padded < 8 then padded = 8 end if
      out_bytes = out_bytes + padded
    end for
  end if
  out_base = 0
  out_alloc = false
  if out_bytes > 0 then
    out_base = core.alloc_expr_temps(state, out_bytes)
    if typeof(out_base) == "int" and out_base > 0 then out_alloc = true end if
    for oz = 0 to (out_bytes / 8) - 1
      state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", out_base + oz * 8, 0, true)
    end for
  end if

  ext_stack_save_off = 0
  ext_stack_save_count = 0
  ext_stack_save_alloc = false
  if native_nargs > 8 then
    ext_stack_save_count = native_nargs - 8
    ext_stack_save_bytes = ext_stack_save_count * 8
    ext_stack_save_off = core.alloc_expr_temps(state, ext_stack_save_bytes)
    if typeof(ext_stack_save_off) == "int" and ext_stack_save_off > 0 then
      ext_stack_save_alloc = true
      si_save = 0
      while si_save < ext_stack_save_count
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x40 + si_save * 8)
        state.asm = a.mov_membase_disp_r64(state.asm, "rsp", ext_stack_save_off + si_save * 8, "rax")
        si_save = si_save + 1
      end while
    else
      ext_stack_save_count = 0
    end if
  end if

  i = 0
  while i < nargs
    if i < 0 or i >= len(args) then break end if
    state = cg_emit_expr(state, args[i])
    if i < 0 or i >= len(ps) then
      state.diagnostics = state.diagnostics + ["Extern signature mismatch while emitting call: " + qn]
      state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    pp = ps[i]
    param_is_out = typeof(pp) == "struct" and typeof(try(pp.is_out)) == "bool" and pp.is_out
    source_off = root_base + i * 8
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", source_off, "rax")
    aty_l = s.toLowerAscii(s.trim(_abi_ty_to_str(pp)))
    buffer_off = 0
    if _abi_param_is_wide(pp) then
      buffer_off = wide_off
      wide_off = wide_off + 8
    end if
    preserve_pointer = state.target == "macos-arm64" and (param_is_out or aty_l == "ptr" or aty_l == "pointer")
    if preserve_pointer then
      state = _emit_extern_arg_to_native(state, "ptr", l_fail, pos, source_off, 0)
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", source_off)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", native_base + i * 8, "rax")
    else if param_is_out then
      // Explicit out arguments are tagged native addresses; omitted calls
      // synthesize the same representation below.
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", native_base + i * 8, "rax")
    else if _abi_param_is_double(pp) then
      state = core.emit_to_double_xmm(state, 0, l_fail)
      state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", native_base + i * 8, "xmm0")
    else
      state = _emit_extern_arg_to_native(state, pp, l_fail, pos, source_off, buffer_off)
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", native_base + i * 8, "rax")
    end if
    i = i + 1
  end while

  if omitted > 0 then
    for opi = nargs to native_nargs - 1
      state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rsp", out_base + out_offsets[opi])
      state.asm = a.shl_rax_imm8(state.asm, 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", native_base + opi * 8, "rax")
    end for
  end if

  // Native code may block indefinitely. Publish a stable stack-root chain
  // before entering it so stop-the-world GC need not wait for the OS call.
  if threaded_native then
    state = mem.emit_gc_release_handoffs(state)
    state.asm = a.call(state.asm, "fn_gc_native_enter")
  end if

  if native_nargs >= 1 then
    aty0 = _coerce_name(ps[0])
    if typeof(ps[0]) == "struct" then
      aty0 = _coerce_name(ps[0].ty)
      if aty0 == "" then aty0 = _coerce_name(ps[0].type) end if
      if aty0 == "" then aty0 = _coerce_name(ps[0].abi_ty) end if
    end if
    if _abi_param_is_double(ps[0]) then
      state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", native_base + 0 * 8)
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", native_base + 0 * 8)
      marshal_out = typeof(ps[0]) == "struct" and typeof(try(ps[0].is_out)) == "bool" and ps[0].is_out
      marshal_ty = s.toLowerAscii(s.trim(aty0))
      if state.target == "macos-arm64" and (marshal_out or marshal_ty == "ptr" or marshal_ty == "pointer") then
        state = _emit_extern_pointer_register(state, "rcx")
      else
        state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
      end if
    end if
  end if
  if native_nargs >= 2 then
    aty1 = _coerce_name(ps[1])
    if typeof(ps[1]) == "struct" then
      aty1 = _coerce_name(ps[1].ty)
      if aty1 == "" then aty1 = _coerce_name(ps[1].type) end if
      if aty1 == "" then aty1 = _coerce_name(ps[1].abi_ty) end if
    end if
    if _abi_param_is_double(ps[1]) then
      state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm1", "rsp", native_base + 1 * 8)
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", native_base + 1 * 8)
      marshal_out = typeof(ps[1]) == "struct" and typeof(try(ps[1].is_out)) == "bool" and ps[1].is_out
      marshal_ty = s.toLowerAscii(s.trim(aty1))
      if state.target == "macos-arm64" and (marshal_out or marshal_ty == "ptr" or marshal_ty == "pointer") then
        state = _emit_extern_pointer_register(state, "rdx")
      else
        state.asm = a.sar_r64_imm8(state.asm, "rdx", 3)
      end if
    end if
  end if
  if native_nargs >= 3 then
    aty2 = _coerce_name(ps[2])
    if typeof(ps[2]) == "struct" then
      aty2 = _coerce_name(ps[2].ty)
      if aty2 == "" then aty2 = _coerce_name(ps[2].type) end if
      if aty2 == "" then aty2 = _coerce_name(ps[2].abi_ty) end if
    end if
    if _abi_param_is_double(ps[2]) then
      state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm2", "rsp", native_base + 2 * 8)
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", native_base + 2 * 8)
      marshal_out = typeof(ps[2]) == "struct" and typeof(try(ps[2].is_out)) == "bool" and ps[2].is_out
      marshal_ty = s.toLowerAscii(s.trim(aty2))
      if state.target == "macos-arm64" and (marshal_out or marshal_ty == "ptr" or marshal_ty == "pointer") then
        state = _emit_extern_pointer_register(state, "r8")
      else
        state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
      end if
    end if
  end if
  if native_nargs >= 4 then
    aty3 = _coerce_name(ps[3])
    if typeof(ps[3]) == "struct" then
      aty3 = _coerce_name(ps[3].ty)
      if aty3 == "" then aty3 = _coerce_name(ps[3].type) end if
      if aty3 == "" then aty3 = _coerce_name(ps[3].abi_ty) end if
    end if
    if _abi_param_is_double(ps[3]) then
      state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm3", "rsp", native_base + 3 * 8)
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", native_base + 3 * 8)
      marshal_out = typeof(ps[3]) == "struct" and typeof(try(ps[3].is_out)) == "bool" and ps[3].is_out
      marshal_ty = s.toLowerAscii(s.trim(aty3))
      if state.target == "macos-arm64" and (marshal_out or marshal_ty == "ptr" or marshal_ty == "pointer") then
        state = _emit_extern_pointer_register(state, "r9")
      else
        state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
      end if
    end if
  end if
  if native_nargs > 4 then
    si = 4
    while si < native_nargs
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", native_base + si * 8)
      sty = _coerce_name(ps[si])
      if typeof(ps[si]) == "struct" then
        sty = _coerce_name(ps[si].ty)
        if sty == "" then sty = _coerce_name(ps[si].type) end if
        if sty == "" then sty = _coerce_name(ps[si].abi_ty) end if
      end if
      marshal_out = typeof(ps[si]) == "struct" and typeof(try(ps[si].is_out)) == "bool" and ps[si].is_out
      marshal_ty = s.toLowerAscii(s.trim(sty))
      if state.target == "macos-arm64" and (marshal_out or marshal_ty == "ptr" or marshal_ty == "pointer") then
        state = _emit_extern_pointer_register(state, "rax")
      else if _abi_param_is_double(ps[si]) == false then
        state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
      end if
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (si - 4) * 8, "rax")
      si = si + 1
    end while
  end if

  state.asm = a.call_rip_qword(state.asm, _extern_iat_label(dll, sym, state.is_elf_target, sig, state.target))
  if state.is_elf_target then
    extern_resolved = "L_extern_resolved_" + _next_lid(state)
    state.asm = a.jcc(state.asm, "ae", extern_resolved)
    if threaded_native then state.asm = a.call(state.asm, "fn_gc_native_leave") end if
    state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Extern resolution failed: " + qn + " from " + dll + " symbol " + sym)
    state.asm = a.jmp(state.asm, l_cleanup)
    state.asm = a.mark(state.asm, extern_resolved)
  end if
  if threaded_native then state.asm = a.call(state.asm, "fn_gc_native_leave") end if
  if omitted > 0 then
    out_ok = "L_extern_out_ok_" + _next_lid(state)
    if s.toLowerAscii(s.trim(_abi_ty_to_str(sig.ret_ty))) == "bool" then
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "ne", out_ok)
      state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Extern out call failed: " + qn + " returned false")
      state.asm = a.jmp(state.asm, l_cleanup)
      state.asm = a.mark(state.asm, out_ok)
    end if
    if omitted == 1 then
      oi = nargs
      state = _emit_extern_out_from_stack(state, ps[oi], out_base + out_offsets[oi], pos)
    else
      arr_root = core.alloc_expr_temps(state, 8)
      state.asm = a.mov_rcx_imm32(state.asm, 8 + omitted * 8)
      state.asm = a.call(state.asm, "fn_alloc")
      state.asm = a.mov_rsp_disp32_rax(state.asm, arr_root)
      state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, omitted, false)
      for omi = 0 to omitted - 1
        oi2 = nargs + omi
        state = _emit_extern_out_from_stack(state, ps[oi2], out_base + out_offsets[oi2], pos)
        state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", arr_root)
        state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8 + omi * 8, "rax")
      end for
      state.asm = a.mov_rax_rsp_disp32(state.asm, arr_root)
      state = core.release_expr_temps(state, 8)
    end if
  else
    state = _emit_extern_ret_from_native(state, sig.ret_ty, l_fail, pos)
  end if
  state.asm = a.jmp(state.asm, l_cleanup)

  state.asm = a.mark(state.asm, l_fail)
  state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Extern call failed: " + qn + " (argument type mismatch or conversion failure)")

  state.asm = a.mark(state.asm, l_cleanup)
  if ext_stack_save_count > 0 then
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    si_restore = 0
    while si_restore < ext_stack_save_count
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", ext_stack_save_off + si_restore * 8)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40 + si_restore * 8, "r11")
      si_restore = si_restore + 1
    end while
    if ext_stack_save_alloc then
      state = core.release_expr_temps(state, ext_stack_save_count * 8)
    end if
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  end if
  if out_alloc then
    state = core.release_expr_temps(state, out_bytes)
  end if
  if local_size > 0 then
    state = core.release_expr_temps(state, local_size)
  end if
  state.asm = a.mark(state.asm, l_done)
  return state
end function

/// Lower inline collect expr stats expression behavior to native x64.
/// @internal
function _inline_collect_expr_stats(ex, stats)
  if t.ast_is_node(ex) == false then return 0 end if
  k = _coerce_name(t.ast_kind(ex))
  if k == "Num" or k == "Str" or k == "Bool" or k == "VoidLit" or k == "Var" then return 1 end if
  if k == "AsmExpr" then
    cost_asm = 8 + len(ex.instructions) * 4
    if len(ex.args) > 0 then
      for ai = 0 to len(ex.args) - 1 cost_asm = cost_asm + _inline_collect_expr_stats(ex.args[ai], stats) end for
    end if
    return cost_asm
  end if
  if k == "ArrayLit" then
    cost = 4
    items = try(ex.items)
    if typeof(items) == "array" and len(items) > 0 then
      for i = 0 to len(items) - 1
        cost = cost + _inline_collect_expr_stats(items[i], stats)
      end for
    end if
    return cost
  end if
  if k == "Unary" then return 2 + _inline_collect_expr_stats(t.ast_right(ex), stats) end if
  if k == "Bin" then return 3 + _inline_collect_expr_stats(t.ast_left(ex), stats) + _inline_collect_expr_stats(t.ast_right(ex), stats) end if
  if k == "IsType" then return 3 + _inline_collect_expr_stats(try(ex.expr), stats) end if
  if k == "Call" then
    stats.call_count = stats.call_count + 1
    args = try(ex.args)
    if typeof(args) != "array" then args = [] end if
    if len(args) > stats.max_call_args then stats.max_call_args = len(args) end if
    cost2 = 12 + _inline_collect_expr_stats(try(ex.callee), stats)
    if len(args) > 0 then
      for i2 = 0 to len(args) - 1
        cost2 = cost2 + _inline_collect_expr_stats(args[i2], stats)
      end for
    end if
    return cost2
  end if
  if k == "Index" then return 5 + _inline_collect_expr_stats(try(ex.target), stats) + _inline_collect_expr_stats(try(ex.index), stats) end if
  if k == "Member" then return 4 + _inline_collect_expr_stats(try(ex.target), stats) end if
  return 8
end function

/// Lower inline collect stmt list stats expression behavior to native x64.
/// @internal
function _inline_collect_stmt_list_stats(stmts, stats)
  cost = 0
  if typeof(stmts) != "array" or len(stmts) <= 0 then return cost end if
  for si = 0 to len(stmts) - 1
    cost = cost + _inline_collect_stmt_stats(stmts[si], stats)
  end for
  return cost
end function

/// Lower inline collect stmt stats expression behavior to native x64.
/// @internal
function _inline_collect_stmt_stats(st, stats)
  if typeof(st) != "struct" then return 0 end if
  k = _coerce_name(try(st.node_kind))
  if k == "GlobalDecl" then return 0 end if
  stats.stmt_count = stats.stmt_count + 1
  if k == "Assign" or k == "ConstDecl" or k == "ExprStmt" then return 2 + _inline_collect_expr_stats(try(st.expr), stats) end if
  if k == "Print" then return 4 + _inline_collect_expr_stats(try(st.expr), stats) end if
  if k == "Return" then return 1 + _inline_collect_expr_stats(try(st.expr), stats) end if
  if k == "Defer" then
    stats.has_nested_fn = true
    return 24 + _inline_collect_expr_stats(try(st.expr), stats)
  end if
  if k == "SetMember" then return 6 + _inline_collect_expr_stats(try(st.obj), stats) + _inline_collect_expr_stats(try(st.expr), stats) end if
  if k == "SetIndex" then return 7 + _inline_collect_expr_stats(try(st.target), stats) + _inline_collect_expr_stats(try(st.index), stats) + _inline_collect_expr_stats(try(st.expr), stats) end if
  if k == "If" then
    elifs = try(st.elifs)
    if typeof(elifs) != "array" then elifs = [] end if
    else_body = try(st.else_body)
    if typeof(else_body) != "array" then else_body = [] end if
    stats.branch_count = stats.branch_count + 1 + len(elifs)
    if len(else_body) > 0 then stats.branch_count = stats.branch_count + 1 end if
    cost3 = 8 + _inline_collect_expr_stats(try(st.cond), stats)
    cost3 = cost3 + _inline_collect_stmt_list_stats(try(st.then_body), stats)
    if len(elifs) > 0 then
      for ei = 0 to len(elifs) - 1
        el = elifs[ei]
        if typeof(el) == "array" and len(el) >= 2 then
          cost3 = cost3 + 4 + _inline_collect_expr_stats(el[0], stats)
          cost3 = cost3 + _inline_collect_stmt_list_stats(el[1], stats)
        end if
      end for
    end if
    cost3 = cost3 + _inline_collect_stmt_list_stats(else_body, stats)
    return cost3
  end if
  if k == "While" or k == "DoWhile" or k == "For" then
    stats.has_loop = true
    cost4 = 48
    if k == "While" or k == "DoWhile" then cost4 = cost4 + _inline_collect_expr_stats(try(st.cond), stats) end if
    if k == "For" then
      cost4 = cost4 + _inline_collect_expr_stats(try(st.start), stats)
      cost4 = cost4 + _inline_collect_expr_stats(try(st.end_expr), stats)
    end if
    return cost4 + _inline_collect_stmt_list_stats(try(st.body), stats)
  end if
  if k == "ForEach" or k == "ForEachArray" or k == "ForEachString" then
    stats.has_loop = true
    return 48 + _inline_collect_expr_stats(try(st.iterable), stats) + _inline_collect_stmt_list_stats(try(st.body), stats)
  end if
  if k == "Switch" then
    stats.has_switch = true
    cost5 = 56 + _inline_collect_expr_stats(try(st.expr), stats)
    cases = try(st.cases)
    if typeof(cases) == "array" and len(cases) > 0 then
      for ci = 0 to len(cases) - 1
        cs = cases[ci]
        if typeof(cs) != "struct" then continue end if
        vals = try(cs.values)
        if typeof(vals) == "array" and len(vals) > 0 then
          for vi = 0 to len(vals) - 1
            cost5 = cost5 + _inline_collect_expr_stats(vals[vi], stats)
          end for
        else
          cost5 = cost5 + _inline_collect_expr_stats(try(cs.range_start), stats)
          cost5 = cost5 + _inline_collect_expr_stats(try(cs.range_end), stats)
        end if
        cost5 = cost5 + _inline_collect_stmt_list_stats(try(cs.body), stats)
      end for
    end if
    cost5 = cost5 + _inline_collect_stmt_list_stats(try(st.default_body), stats)
    return cost5
  end if
  if k == "FunctionDef" then
    stats.has_nested_fn = true
    return 64
  end if
  if k == "Break" or k == "Continue" then return 1 end if
  return 6
end function

/// Recognize a pure two-leaf integer expression in a typed inline helper.
/// @internal
function _inline_numeric_bin(expr, names)
  if t.ast_kind(expr) == "TypeGuard" then
    if _coerce_name(try(expr.type_name)) != "int" then return false end if
    if typeof(try(expr.optional)) == "bool" and expr.optional then return false end if
    expr = try(expr.expr)
  end if
  if t.ast_kind(expr) != "Bin" then return false end if
  op = _coerce_name(t.ast_op(expr))
  if op != "+" and op != "-" and op != "*" then return false end if
  left = t.ast_left(expr)
  right = t.ast_right(expr)
  for each leaf in [left, right]
    kind = t.ast_kind(leaf)
    if kind == "Num" then
      value = t.ast_value(leaf)
      if typeof(value) != "int" then return false end if
    else
      if kind != "Var" or _intflow_name_has(names, t.ast_name(leaf)) == false then return false end if
    end if
  end for
  return true
end function

/// Report whether a leaf is a float literal or a declared float parameter.
/// @internal
function _inline_float_leaf(leaf, params)
  kind = t.ast_kind(leaf)
  if kind == "Num" then return typeof(t.ast_value(leaf)) == "float" end if
  return kind == "Var" and _intflow_name_has(params, t.ast_name(leaf))
end function

/// Fuse one private float temporary into a guarded two-operation return tree.
/// The shared float-tree emitter validates tags and replays Value operations
/// when an intermediate result normalizes to an integer.
/// @internal
function _inline_float_temporary_return(fn, operator_overloads_present)
  if operator_overloads_present then return void end if
  if _coerce_name(try(fn.return_type)) != "float" then return void end if
  if typeof(try(fn.return_optional)) == "bool" and fn.return_optional then return void end if
  params = try(fn.params)
  types = try(fn.param_types)
  optional = try(fn.param_optional)
  body = try(fn.body)
  if typeof(params) != "array" or len(params) <= 0 or typeof(types) != "array" or typeof(body) != "array" then return void end if
  if len(types) < len(params) or len(body) != len(params) + 2 then return void end if
  for pi = 0 to len(params) - 1
    if types[pi] != "float" then return void end if
    if typeof(optional) == "array" and pi < len(optional) and optional[pi] then return void end if
    guard = body[pi]
    if t.ast_kind(guard) != "Assign" or _coerce_name(try(guard.name)) != _coerce_name(params[pi]) or t.ast_kind(try(guard.expr)) != "TypeGuard" then return void end if
  end for
  temporary = body[len(params)]
  returned = body[len(body) - 1]
  if t.ast_kind(temporary) != "Assign" or t.ast_kind(returned) != "Return" then return void end if
  temp_name = _coerce_name(try(temporary.name))
  if _intflow_name_has(params, temp_name) or _intflow_name_has(try(fn._ml_globals_declared), temp_name) then return void end if
  return_guard = try(returned.expr)
  if t.ast_kind(return_guard) != "TypeGuard" or _coerce_name(try(return_guard.type_name)) != "float" then return void end if
  if typeof(try(return_guard.optional)) == "bool" and return_guard.optional then return void end if
  first = try(temporary.expr)
  second = try(return_guard.expr)
  if t.ast_kind(first) != "Bin" or t.ast_kind(second) != "Bin" then return void end if
  first_op = t.ast_op(first)
  second_op = t.ast_op(second)
  if (first_op != "+" and first_op != "-" and first_op != "*") or (second_op != "+" and second_op != "-" and second_op != "*") then return void end if
  if _inline_float_leaf(t.ast_left(first), params) == false or _inline_float_leaf(t.ast_right(first), params) == false then return void end if
  left = t.ast_left(second)
  right = t.ast_right(second)
  left_is_temp = t.ast_kind(left) == "Var" and t.ast_name(left) == temp_name
  right_is_temp = t.ast_kind(right) == "Var" and t.ast_name(right) == temp_name
  if left_is_temp == right_is_temp then return void end if
  other = left
  if left_is_temp then other = right end if
  if _inline_float_leaf(other, params) == false then return void end if
  fused_left = other
  fused_right = first
  if left_is_temp then fused_left = first; fused_right = other end if
  fused = ml.Bin("Bin", fused_left, second_op, fused_right, t.ast_pos(second), t.ast_filename(second))
  guarded = ml.TypeGuard("TypeGuard", fused, "float", false, t.ast_pos(return_guard), t.ast_filename(return_guard))
  return ml.Return("Return", guarded, t.ast_pos(returned), t.ast_filename(returned))
end function

/// Lower function wants inline expression behavior to native x64.
/// @internal
function _function_wants_inline(fn, operator_overloads_present = false)
  if typeof(fn) != "struct" then return false end if
  if typeof(try(fn._ml_native_key)) == "string" and fn._ml_native_key != "" then return false end if
  if s.startsWith(_coerce_name(try(fn.name)), "__ml_native_semantic_") then return false end if
  if typeof(try(fn.is_inline)) == "bool" and fn.is_inline then return true end if
  if typeof(try(fn.is_synchronized)) == "bool" and fn.is_synchronized then return false end if
  name = _coerce_name(try(fn.name))
  generated_lambda = s.startsWith(name, "__ml_lambda_")
  variadic = try(fn.variadic_index)
  if typeof(variadic) == "int" and variadic >= 0 then return false end if
  params = try(fn.params)
  types = try(fn.param_types)
  if typeof(params) != "array" then return false end if
  if typeof(types) != "array" then types = [] end if
  if generated_lambda == false and len(params) != len(types) then return false end if
  if generated_lambda == false and len(types) > 0 then
    for i = 0 to len(types) - 1
      if typeof(types[i]) != "string" or types[i] == "" then return false end if
    end for
  end if
  fully_typed = typeof(try(fn.return_type)) == "string" and fn.return_type != ""
  if fully_typed == false and generated_lambda == false then return false end if
  body = try(fn.body)
  if typeof(body) != "array" or len(body) <= 0 or t.ast_kind(body[len(body) - 1]) != "Return" then return false end if
  simple_expression_body = true
  if len(body) > 1 then
    for bi = 0 to len(body) - 2
      guard = body[bi]
      if t.ast_kind(guard) != "Assign" or _intflow_name_has(params, _coerce_name(try(guard.name))) == false or t.ast_kind(try(guard.expr)) != "TypeGuard" then
        simple_expression_body = false
        break
      end if
    end for
  end if
  if simple_expression_body then return true end if
  if typeof(_inline_float_temporary_return(fn, operator_overloads_present)) == "struct" then return true end if
  if operator_overloads_present then return false end if

  // A single integer temporary can share the existing bounded inline path.
  // Parameter and return contract behavior remains unchanged.
  return_type = try(fn.return_type)
  if return_type != "int" then return false end if
  if len(params) <= 0 or len(types) < len(params) or len(body) != len(params) + 2 then return false end if
  if typeof(try(fn.return_optional)) == "bool" and fn.return_optional then return false end if
  optional = try(fn.param_optional)
  for pi = 0 to len(params) - 1
    if types[pi] != "int" then return false end if
    if typeof(optional) == "array" and pi < len(optional) and optional[pi] then return false end if
    guard = body[pi]
    if t.ast_kind(guard) != "Assign" or _coerce_name(try(guard.name)) != _coerce_name(params[pi]) or t.ast_kind(try(guard.expr)) != "TypeGuard" then return false end if
  end for
  temp = body[len(params)]
  if t.ast_kind(temp) != "Assign" then return false end if
  temp_name = _coerce_name(try(temp.name))
  if _intflow_name_has(params, temp_name) or _intflow_name_has(try(fn._ml_globals_declared), temp_name) then return false end if
  if _inline_numeric_bin(try(temp.expr), params) == false then return false end if
  result_expr = try(body[len(body) - 1].expr)
  if t.ast_kind(result_expr) == "TypeGuard" then result_expr = try(result_expr.expr) end if
  if _inline_numeric_bin(result_expr, params + [temp_name]) == false then return false end if
  return true
end function

/// Lower call args have stack variadic expression behavior to native x64.
/// @internal
function _call_args_have_stack_variadic(args)
  if typeof(args) != "array" or len(args) <= 0 then return false end if
  for i = 0 to len(args) - 1
    arg = args[i]
    if typeof(arg) == "struct" and t.ast_kind(arg) == "ArrayLit" and typeof(try(arg.stack_variadic)) == "bool" and arg.stack_variadic then return true end if
  end for
  return false
end function

/// Lower inline declared type fact expression behavior to native x64.
/// @internal
function _inline_declared_type_fact(state, raw_type, fn)
  if typeof(raw_type) != "string" or raw_type == "" then return "" end if
  lower = s.toLowerAscii(raw_type)
  if lower == "integer" then lower = "int" end if
  if lower == "boolean" then lower = "bool" end if
  if lower == "str" then lower = "string" end if
  if lower == "int" or lower == "float" or lower == "bool" or lower == "string" or lower == "array" or lower == "bytes" or lower == "function" or lower == "thread" or lower == "error" or lower == "void" then return lower end if
  declared = _operator_declared_type_fact(state, raw_type, "", fn)
  if declared != "" then return declared end if
  qualified = _qualify_identifier(state, raw_type)
  if qualified == "" then qualified = raw_type end if
  return "struct:" + qualified
end function

/// Lower inline call eligible expression behavior to native x64.
/// @internal
function _inline_call_eligible(fn)
  if typeof(fn) != "struct" then return false end if
  if typeof(try(fn._ml_native_key)) == "string" and fn._ml_native_key != "" then return false end if
  if s.startsWith(_coerce_name(try(fn.name)), "__ml_native_semantic_") then return false end if
  stats = InlineStats(0, 0, 0, 0, 0, false, false, false)
  body = try(fn.body)
  if typeof(body) != "array" then body = [] end if
  stats.cost = _inline_collect_stmt_list_stats(body, stats)
  params = try(fn.params)
  if typeof(params) == "array" then stats.cost = stats.cost + len(params) end if
  if stats.has_loop or stats.has_switch or stats.has_nested_fn then return false end if
  if stats.stmt_count > 8 or stats.call_count > 2 or stats.branch_count > 2 or stats.cost > 64 then return false end if
  return true
end function

/// Lower emit inline call expression behavior to native x64.
/// @internal
function _emit_inline_call(state, callee, args)
  // Inline expansion evaluates arguments left-to-right into persistent root
  // slots, then emits the callee in an isolated scope so caller bindings cannot
  // leak into it. Return statements target one local join label. Every saved
  // scope, root cursor and inline-recursion record is restored before returning
  // to the caller, including diagnostic exits.
  fn = _user_function_get(state, callee)
  if typeof(fn) != "struct" then
    state.diagnostics = state.diagnostics + ["Unknown inline function '" + callee + "'"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  if typeof(state._inline_call_stack) != "array" then state._inline_call_stack = [] end if
  if len(state._inline_call_stack) > 0 then
    for ri = 0 to len(state._inline_call_stack) - 1
      if state._inline_call_stack[ri] == callee then
        state.diagnostics = state.diagnostics + ["inline recursion is not supported: " + callee]
        state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
        return state
      end if
    end for
  end if

  env_slots = try(fn._ml_env_slots)
  captures = try(fn._ml_captures)
  boxed = try(fn._ml_boxed)
  if (typeof(try(fn._ml_env_hop)) == "bool" and fn._ml_env_hop) or (typeof(env_slots) == "array" and len(env_slots) > 0) or (typeof(captures) == "array" and len(captures) > 0) or (typeof(boxed) == "array" and len(boxed) > 0) then
    state.diagnostics = state.diagnostics + ["inline function '" + callee + "' cannot use closures or boxed variables"]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  params = try(fn.params)
  if typeof(params) != "array" then params = [] end if
  if typeof(args) != "array" then args = [] end if
  if len(args) != len(params) then
    state.diagnostics = state.diagnostics + ["Function " + callee + " expects " + len(params) + " args, got " + len(args)]
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if

  base_top = state.expr_temp_top
  if typeof(base_top) != "int" then base_top = 0 end if
  param_base = 0
  if len(params) > 0 then param_base = core.alloc_expr_temps(state, len(params) * 8) end if
  if len(args) > 0 then
    for ai = 0 to len(args) - 1
      state = cg_emit_expr(state, args[ai])
      state.asm = a.mov_rsp_disp32_rax(state.asm, param_base + ai * 8)
    end for
  end if
  if state.call_profile then
    profile_name = _coerce_name(try(fn._ml_codegen_name))
    if profile_name == "" then profile_name = callee end if
    profile_idx = _named_int_get(state.callprof_index, profile_name, -1)
    if profile_idx >= 0 then
      state.asm = a.lea_r11_rip(state.asm, "callprof_counts")
      state.asm = a.inc_membase_disp_qword(state.asm, "r11", profile_idx * 8)
    end if
  end if
  inline_body_start = a.pos(state.asm)

  l_end = "inline_end_" + _next_lid(state)

  saved_errprop = state.errprop_suppression
  saved_sync_depth = state.errprop_sync_depth
  saved_in_fn = state.in_function
  saved_ret = state.func_ret_label
  saved_scope_stack = state.scope_stack
  saved_scope_declared = state.scope_declared
  saved_scope_index_stack = state.scope_index_stack
  saved_scope_declared_index_stack = state.scope_declared_index_stack
  saved_decl_site = state.decl_site_bindings
  saved_fn_locals = state.function_locals
  saved_fn_local_ids = state.function_local_ids
  saved_func_globals = state.func_globals
  saved_func_global_map = state.func_global_map
  saved_func_global_map_index = state.func_global_map_index
  saved_qpref = state.current_qname_prefix
  saved_filepref = state.current_file_prefix
  saved_alias_file = state.current_alias_file
  saved_debug_current_function = state._debug_current_function
  saved_boxed = state.current_fn_boxed_names
  saved_env_index = state.current_fn_env_index
  saved_param_names = try(state.current_fn_param_names)
  saved_known_value_types = state.known_value_types
  saved_known_numeric_value_types = state.known_numeric_value_types
  saved_known_int_names = state.known_int_names
  saved_loop_index_fast_stack = state.loop_index_fast_stack

  base_globals = []
  if typeof(saved_scope_stack) == "array" and len(saved_scope_stack) > 0 then base_globals = saved_scope_stack[0] end if
  base_scope_index = t.fastmap_new(128)
  if typeof(saved_scope_index_stack) == "array" and len(saved_scope_index_stack) > 0 then base_scope_index = saved_scope_index_stack[0] end if
  base_decl_index = t.fastmap_new(128)
  if typeof(saved_scope_declared_index_stack) == "array" and len(saved_scope_declared_index_stack) > 0 then base_decl_index = saved_scope_declared_index_stack[0] end if

  // The callee has its own error boundary. A caller's try/monitor applies
  // to argument evaluation and the result, not to operations in this body.
  state.errprop_suppression = 0
  state.errprop_sync_depth = 0
  state = core.push_cold_block_scope(state)
  state.scope_stack = [base_globals, []]
  state.scope_declared = [[], []]
  state.scope_index_stack = [base_scope_index, t.fastmap_new(128)]
  state.scope_declared_index_stack = [base_decl_index, t.fastmap_new(128)]
  state.decl_site_bindings = t.fastmap_new(128)
  state.function_locals = []
  state.function_local_ids = t.fastmap_new(64)
  state.func_globals = []
  state.func_global_map = []
  state.func_global_map_index = t.fastmap_new(64)
  state.current_fn_boxed_names = []
  state.current_fn_env_index = []
  state.current_fn_param_names = params
  state.in_function = true
  state.func_ret_label = l_end
  state.known_value_types = t.fastmap_new(64)
  state.known_int_names = t.fastmap_new(64)
  param_types = try(fn.param_types)
  param_optional = try(fn.param_optional)
  literal_body = try(fn.body)
  literal_leaf = false
  if typeof(literal_body) == "array" and len(literal_body) == 1 then literal_leaf = t.ast_kind(literal_body[0]) == "Return" end if
  if typeof(param_types) != "array" then param_types = [] end if
  if typeof(param_optional) != "array" then param_optional = [] end if
  if len(params) > 0 then
    for pti = 0 to len(params) - 1
      optional = false
      if pti < len(param_optional) and typeof(param_optional[pti]) == "bool" then optional = param_optional[pti] end if
      // Specialize only existing inline expansions, within their byte budget.
      // Literal ints need no caller flow assumptions; guards remain unchanged.
      raw_type = void
      if pti < len(param_types) then raw_type = param_types[pti] end if
      if literal_leaf and (typeof(raw_type) != "string" or raw_type == "") and t.ast_kind(args[pti]) == "Num" and typeof(t.ast_value(args[pti])) == "int" then
        literal_name = _coerce_name(params[pti])
        state.known_value_types = t.fastmap_set(state.known_value_types, literal_name, "int")
        state.known_int_names = t.fastmap_set(state.known_int_names, literal_name, 1)
        continue
      end if
      if optional or pti >= len(param_types) then continue end if
      fact = _inline_declared_type_fact(state, param_types[pti], fn)
      if fact == "" then continue end if
      pname = _coerce_name(params[pti])
      state.known_value_types = t.fastmap_set(state.known_value_types, pname, fact)
      if _opt_type_base(fact) == "int" then state.known_int_names = t.fastmap_set(state.known_int_names, pname, 1) end if
    end for
  end if
  // Preserve the native body's proven integer-local fact in this isolated
  // inline scope. It also keeps return-contract effects identical when a
  // user-defined typeof is visible at the call site.
  if state.operator_overloads_present == false and _coerce_name(try(fn.return_type)) == "int" and len(params) > 0 then
    body_fact = try(fn.body)
    if typeof(body_fact) == "array" and len(body_fact) == len(params) + 2 then
      all_int_params = true
      for ti = 0 to len(params) - 1
        if ti >= len(param_types) or param_types[ti] != "int" then all_int_params = false; break end if
        if ti < len(param_optional) and param_optional[ti] then all_int_params = false; break end if
      end for
      if all_int_params then
        temporary = body_fact[len(params)]
        guarded_temp = try(temporary.expr)
        if t.ast_kind(temporary) == "Assign" and _intflow_name_has(params, _coerce_name(try(temporary.name))) == false and t.ast_kind(guarded_temp) == "TypeGuard" and _coerce_name(try(guarded_temp.type_name)) == "int" and (typeof(try(guarded_temp.optional)) != "bool" or guarded_temp.optional == false) and _inline_numeric_bin(guarded_temp, params) then
          temp_name = _coerce_name(try(temporary.name))
          state.known_value_types = t.fastmap_set(state.known_value_types, temp_name, "int")
          state.known_int_names = t.fastmap_set(state.known_int_names, temp_name, 1)
        end if
      end if
    end if
  end if
  // Inline scopes keep legacy facts; new facts require the whole-function
  // proof and must not inherit assumptions from the caller.
  state.known_numeric_value_types = []
  state.loop_index_fast_stack = []

  dot = -1
  for qi = len(callee) - 1 to 0
    if callee[qi] == "." then
      dot = qi
      break
    end if
  end for
  if dot >= 0 then
    state.current_qname_prefix = s.substr(callee, 0, dot + 1)
  else
    state.current_qname_prefix = ""
  end if
  state._debug_current_function = callee
  fn_file = try(fn._filename)
  if typeof(fn_file) == "string" and fn_file != "" then
    fp = _strpair_get(state.file_prefix_map, fn_file)
    if fp != "" then state.current_file_prefix = fp end if
    state.current_alias_file = fn_file
  end if

  if len(params) > 0 then
    for pi = 0 to len(params) - 1
      state = scope.bind_param(state, _coerce_name(params[pi]), param_base + pi * 8, fn)
    end for
  end if

  // Keep the caller's stack in a local root and restore it unconditionally.
  // Statement emission may return a copied codegen state; relying on its field
  // to pop the active callee can therefore observe `void` in large programs.
  saved_inline_call_stack = state._inline_call_stack
  state._inline_call_stack = saved_inline_call_stack + [callee]
  emitter = state._inline_param_stack
  body = try(fn.body)
  if typeof(body) != "array" then body = [] end if
  if typeof(emitter) != "function" then
    state.diagnostics = state.diagnostics + ["Internal error: inline statement emitter is unavailable"]
  else
    fused_return = _inline_float_temporary_return(fn, state.operator_overloads_present)
    if typeof(fused_return) == "struct" then
      for bi = 0 to len(params) - 1
        state = emitter(state, body[bi])
      end for
      // Candidate facts are used only after entry guards. The float-tree
      // emitter checks actual tags and replays normal Value operations.
      state.known_numeric_value_types = t.fastmap_new(32)
      for pi = 0 to len(params) - 1
        state.known_numeric_value_types = t.fastmap_set(state.known_numeric_value_types, _coerce_name(params[pi]), "float")
      end for
      state = emitter(state, fused_return)
    else
      if len(body) > 0 then
        for bi = 0 to len(body) - 1
          state = emitter(state, body[bi])
        end for
      end if
    end if
  end if
  state._inline_call_stack = saved_inline_call_stack

  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.jmp(state.asm, l_end)
  state = core.emit_deferred_cold_blocks(state)
  core.pop_cold_block_scope(state)
  state.asm = a.mark(state.asm, l_end)
  emitted_inline_bytes = a.pos(state.asm) - inline_body_start
  if emitted_inline_bytes < 0 then emitted_inline_bytes = 0 end if
  if typeof(state._inline_emitted_bytes) != "struct" then state._inline_emitted_bytes = t.fastmap_new(128) end if
  old_inline_bytes = t.fastmap_get(state._inline_emitted_bytes, callee, 0)
  if typeof(old_inline_bytes) != "int" then old_inline_bytes = 0 end if
  state._inline_emitted_bytes = t.fastmap_set(state._inline_emitted_bytes, callee, old_inline_bytes + emitted_inline_bytes)

  state.errprop_suppression = saved_errprop
  state.errprop_sync_depth = saved_sync_depth
  state.in_function = saved_in_fn
  state.func_ret_label = saved_ret
  state.scope_stack = saved_scope_stack
  state.scope_declared = saved_scope_declared
  state.scope_index_stack = saved_scope_index_stack
  state.scope_declared_index_stack = saved_scope_declared_index_stack
  state.decl_site_bindings = saved_decl_site
  state.function_locals = saved_fn_locals
  state.function_local_ids = saved_fn_local_ids
  state.func_globals = saved_func_globals
  state.func_global_map = saved_func_global_map
  state.func_global_map_index = saved_func_global_map_index
  state.current_qname_prefix = saved_qpref
  state.current_file_prefix = saved_filepref
  state.current_alias_file = saved_alias_file
  state._debug_current_function = saved_debug_current_function
  state.current_fn_boxed_names = saved_boxed
  state.current_fn_env_index = saved_env_index
  state.current_fn_param_names = saved_param_names
  state.known_value_types = saved_known_value_types
  state.known_numeric_value_types = saved_known_numeric_value_types
  state.known_int_names = saved_known_int_names
  state.loop_index_fast_stack = saved_loop_index_fast_stack

  delta = state.expr_temp_top - base_top
  if delta > 0 then state = core.free_expr_temps(state, delta) end if
  return state
end function

/// Lower opt try const value expression behavior to native x64.
/// @internal
function _opt_try_const_value(state, ex)
  return cg_expr_try_const_value(state, ex)
end function

/// Lower opt emit const value expression behavior to native x64.
/// @internal
function _opt_emit_const_value(state, value)
  tv = typeof(value)
  if tv == "bool" then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(value))
    return state
  end if
  if tv == "int" then
    state.asm = a.mov_rax_tagged_int(state.asm, value)
    return state
  end if
  if tv == "float" then
    enc = t.try_enc_float_immediate(value)
    if typeof(enc) == "int" then
      state.asm = a.mov_rax_imm64(state.asm, enc)
    else
      lbl = "cflt_" + _next_lid(state)
      state.rdata = d.rdata_add_obj_float(state.rdata, lbl, value)
      state.asm = a.lea_rax_rip(state.asm, lbl)
    end if
    return state
  end if
  if tv == "string" then
    lbl2 = "cstr_" + _next_lid(state)
    state.rdata = d.rdata_add_obj_string(state.rdata, lbl2, value)
    state.asm = a.lea_rax_rip(state.asm, lbl2)
    return state
  end if
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  return state
end function

/// Lower emit call args eval recursive expression behavior to native x64.
/// @internal
function _emit_call_args_eval_recursive(state, call_args, idx, nargs, base_off)
  if typeof(nargs) != "int" then return state end if
  if idx < 0 or idx >= nargs then return state end if
  if typeof(call_args) != "array" or idx >= len(call_args) then return state end if
  if typeof(base_off) != "int" then return state end if

  argi = call_args[idx]

  if typeof(argi) == "struct" then
    state = cg_emit_expr(state, argi)
  else
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  end if
  state.asm = a.mov_rsp_disp32_rax(state.asm, base_off + idx * 8)
  return _emit_call_args_eval_recursive(state, call_args, idx + 1, nargs, base_off)
end function

/// Lower emit expr expression behavior to native x64.
/// @param state Value supplied for `state`.
/// @param ex Value supplied for `ex`.
function emit_expr(state, ex)
  return cg_emit_expr(state, ex)
end function

/// Lower emit extern stubs expression behavior to native x64.
/// @param state Value supplied for `state`.
function emit_extern_stubs(state)
  threaded_native = state.native_threads_possible
  if threaded_native then
    state.used_helpers = state.used_helpers + ["fn_gc_native_enter", "fn_gc_native_leave"]
  end if
  xs = state.extern_sigs
  if typeof(xs) != "array" or len(xs) <= 0 then return state end if

  for xi = 0 to len(xs) - 1
    sig = xs[xi]
    if typeof(sig) != "struct" then continue end if

    qn = _coerce_name(sig.qname)
    if qn == "" then qn = _coerce_name(sig.name) end if
    if qn == "" then continue end if

    dll = _coerce_name(sig.dll)
    sym = _coerce_name(sig.symbol_name)
    if sym == "" then
      psq = s.split(qn, ".")
      if typeof(psq) == "array" and len(psq) > 0 then
        sym = psq[len(psq) - 1]
      end if
    end if
    if sym == "" then sym = _coerce_name(sig.name) end if

    params = []
    if typeof(sig.params) == "array" then params = sig.params end if
    ret_ty = _coerce_name(sig.ret_ty)
    pos = 0

    nargs = len(params)
    out_args = nargs - 4
    if out_args < 0 then out_args = 0 end if

    stub_lbl = ""
    stub_lbl = _strpair_get(state.extern_stub_labels, qn)
    if stub_lbl == "" then
      safe = s.replaceAll(qn, ".", "_")
      safe = s.replaceAll(safe, "-", "_")
      safe = s.replaceAll(safe, " ", "_")
      safe = s.replaceAll(safe, ":", "_")
      safe = s.replaceAll(safe, "\\", "_")
      safe = s.replaceAll(safe, "/", "_")
      while s.contains(safe, "__")
        safe = s.replaceAll(safe, "__", "_")
      end while
      if safe == "" then safe = "anon" end if
      stub_lbl = "fn_extern_" + safe
    end if

    if state.target == "macos-arm64" and darwinagg.has_aggregate(state, sig) then
      iat = _extern_iat_label(dll, sym, state.is_elf_target, sig, state.target)
      state = darwinagg.emit_stubs(state, sig, stub_lbl, _emit_extern_arg_to_native, _emit_extern_ret_from_native, _emit_make_error_const, _state_struct_id_get, iat)
      continue
    end if

    lid = _next_lid(state)
    l_fail = "lbl_extern_stub_fail_" + lid
    l_done = "lbl_extern_stub_done_" + lid

    wide_count = 0
    if nargs > 0 then
      for wi = 0 to nargs - 1
        if _abi_param_is_wide(params[wi]) then wide_count = wide_count + 1 end if
      end for
    end if
    tag_off = t.align_up(0x40 + out_args * 8, 16)
    wide_off = tag_off + nargs * 8
    native_off = wide_off + wide_count * 8
    root_rec_off = native_off + nargs * 8
    required = root_rec_off
    if wide_count > 0 then required = required + 24 end if
    if required < 0x40 then required = 0x40 end if
    min_req = 0x20 + out_args * 8 + 0x20
    if required < min_req then required = min_req end if
    frame = t.align_to_mod(required, 16, 8)

    state = mem.emit_runtime_alignment(state)
    state.asm = a.mark(state.asm, stub_lbl)
    if frame <= 0x7F then
      state.asm = a.sub_rsp_imm8(state.asm, frame)
    else
      state.asm = a.sub_rsp_imm32(state.asm, frame)
    end if

    if nargs >= 1 then state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tag_off + 0 * 8, "rcx") end if
    if nargs >= 2 then state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tag_off + 1 * 8, "rdx") end if
    if nargs >= 3 then state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tag_off + 2 * 8, "r8") end if
    if nargs >= 4 then state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tag_off + 3 * 8, "r9") end if
    if nargs > 4 then
      for ai = 4 to nargs - 1
        src_disp = frame + 0x28 + (ai - 4) * 8
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", src_disp)
        state.asm = a.mov_membase_disp_r64(state.asm, "rsp", tag_off + ai * 8, "rax")
      end for
    end if

    if wide_count > 0 then
      state = mem.emit_gc_clear_root_slots(state, wide_off, native_off)
      state = mem.emit_gc_push_root_frame(state, root_rec_off, tag_off, native_off)
    end if
    if nargs > 0 then
      for ai2 = 0 to nargs - 1
        source_off = tag_off + ai2 * 8
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", source_off)
        pp = params[ai2]
        param_is_out = typeof(pp) == "struct" and typeof(try(pp.is_out)) == "bool" and pp.is_out
        aty = ""
        if typeof(pp) == "struct" then
          aty = _coerce_name(pp.ty)
          if aty == "" then aty = _coerce_name(pp.type) end if
          if aty == "" then aty = _coerce_name(pp.abi_ty) end if
        else
          aty = _coerce_name(pp)
        end if
        aty_l = s.toLowerAscii(s.trim(aty))
        buffer_off = 0
        if _abi_param_is_wide(pp) then
          buffer_off = wide_off
          wide_off = wide_off + 8
        end if
        if param_is_out then
          if state.target == "macos-arm64" then
            state = _emit_extern_arg_to_native(state, "ptr", l_fail, pos, source_off, 0)
          else
            state.asm = a.sar_rax_imm8(state.asm, 3)
          end if
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", native_off + ai2 * 8, "rax")
        else if aty_l == "double" or aty_l == "f32" then
          state = core.emit_to_double_xmm(state, 0, l_fail)
          state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", native_off + ai2 * 8, "xmm0")
        else
          state = _emit_extern_arg_to_native(state, pp, l_fail, pos, source_off, buffer_off)
          state.asm = a.mov_membase_disp_r64(state.asm, "rsp", native_off + ai2 * 8, "rax")
        end if
      end for
    end if

    if threaded_native then
      state = mem.emit_gc_release_handoffs(state)
      state.asm = a.call(state.asm, "fn_gc_native_enter")
    end if

    regs = ["rcx", "rdx", "r8", "r9"]
    xregs = ["xmm0", "xmm1", "xmm2", "xmm3"]
    lim = nargs
    if lim > 4 then lim = 4 end if
    if lim > 0 then
      for ri = 0 to lim - 1
        rty = _coerce_name(params[ri])
        if typeof(params[ri]) == "struct" then
          rty = _coerce_name(params[ri].ty)
          if rty == "" then rty = _coerce_name(params[ri].type) end if
          if rty == "" then rty = _coerce_name(params[ri].abi_ty) end if
        end if
        if _abi_param_is_double(params[ri]) then
          state.asm = a.movsd_xmm_membase_disp(state.asm, xregs[ri], "rsp", native_off + ri * 8)
        else
          state.asm = a.mov_r64_membase_disp(state.asm, regs[ri], "rsp", native_off + ri * 8)
        end if
      end for
    end if
    if nargs > 4 then
      for si = 4 to nargs - 1
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", native_off + si * 8)
        state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20 + (si - 4) * 8, "rax")
      end for
    end if

    state.asm = a.call_rip_qword(state.asm, _extern_iat_label(dll, sym, state.is_elf_target, sig, state.target))
    if state.is_elf_target then
      extern_resolved = "lbl_extern_stub_resolved_" + _next_lid(state)
      state.asm = a.jcc(state.asm, "ae", extern_resolved)
      if threaded_native then state.asm = a.call(state.asm, "fn_gc_native_leave") end if
      state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Extern resolution failed: " + qn + " from " + dll + " symbol " + sym)
      state.asm = a.jmp(state.asm, l_done)
      state.asm = a.mark(state.asm, extern_resolved)
    end if
    if threaded_native then state.asm = a.call(state.asm, "fn_gc_native_leave") end if
    state = _emit_extern_ret_from_native(state, ret_ty, l_fail, pos)
    state.asm = a.jmp(state.asm, l_done)

    state.asm = a.mark(state.asm, l_fail)
    state = _emit_make_error_const(state, c.ERR_EXTERN_CONVERSION, "Extern call failed: " + qn + " (argument type mismatch or conversion failure)")

    state.asm = a.mark(state.asm, l_done)
    if wide_count > 0 then state = mem.emit_gc_pop_root_frame(state, root_rec_off) end if
    if frame <= 0x7F then
      state.asm = a.add_rsp_imm8(state.asm, frame)
    else
      state.asm = a.add_rsp_imm32(state.asm, frame)
    end if
    state.asm = a.ret(state.asm)
  end for
  return state
end function

/// The Modern constructor marker must be checked before dead branches and
/// short-circuit operands are discarded. The traversal only tracks lexical
/// name shadowing; the established resolver still chooses the actual type.
/// @internal
function _modern_constructor_children(node)
  if typeof(node) == "array" then return node end if
  kind = t.ast_kind(node)
  if kind == "Call" then return [node.callee, node.args] end if
  if kind == "Bin" then return [t.ast_left(node), t.ast_right(node)] end if
  if kind == "Unary" then return [t.ast_right(node)] end if
  if kind == "Coalesce" then return [node.left, node.right] end if
  if kind == "Member" or kind == "SafeMember" then return [node.target] end if
  if kind == "Index" then return [node.target, node.index] end if
  if kind == "TypeGuard" or kind == "IsType" or kind == "DeclaredDefault" then return [node.expr] end if
  if kind == "ArrayLit" then return node.items end if
  if kind == "AsmExpr" then return node.args end if
  if kind == "Print" or kind == "ExprStmt" or kind == "Return" or kind == "Yield" or kind == "Defer" or kind == "Assign" or kind == "SynchronizedDecl" or kind == "ConstDecl" then return [node.expr] end if
  if kind == "SetMember" then return [node.obj, node.expr] end if
  if kind == "SetIndex" then return [node.target, node.index, node.expr] end if
  if kind == "EnumDef" then return node.values end if
  return []
end function

/// Validate and clear Modern constructor markers while walking an expression tree.
/// @internal
function _modern_constructor_expression(state, node, shadows)
  if t.ast_kind(node) == "Call" and try(node._modern_new) == true then
    root = node.callee
    while t.ast_kind(root) == "Member"
      root = root.target
    end while
    shadowed = t.ast_kind(root) == "Var" and _arr_has_str(shadows, t.ast_name(root))
    qname = _qname_of(state, node.callee)
    if shadowed or qname == "" or _state_struct_id_get(state, qname, 0) == 0 then
      state.diagnostics = state.diagnostics + ["'new' requires a statically resolved struct or class constructor at " + t.ast_filename(node) + ":" + t.ast_pos(node)]
    end if
    node._modern_new = false
  end if
  for each child in _modern_constructor_children(node)
    state = _modern_constructor_expression(state, child, shadows)
  end for
  return state
end function

/// Collect explicit global declarations through a callable's nested control-flow blocks.
/// @internal
function _modern_constructor_globals(body, names)
  if typeof(body) != "array" then return names end if
  for each stmt in body
    kind = t.ast_kind(stmt)
    if kind == "GlobalDecl" then names = names + stmt.names end if
    if kind == "If" then
      names = _modern_constructor_globals(stmt.then_body, names)
      for each branch in stmt.elifs
        names = _modern_constructor_globals(branch[1], names)
      end for
      names = _modern_constructor_globals(stmt.else_body, names)
    end if
    if kind == "While" or kind == "DoWhile" or kind == "For" or kind == "ForEach" or kind == "SynchronizedBlock" then names = _modern_constructor_globals(stmt.body, names) end if
    if kind == "Switch" then
      for each arm in stmt.cases
        names = _modern_constructor_globals(arm.body, names)
      end for
      names = _modern_constructor_globals(stmt.default_body, names)
    end if
  end for
  return names
end function

/// Check constructor expressions with a callable's namespace, parameters and global bindings.
/// @internal
function _modern_constructor_function(state, fn, shadows)
  saved_prefix = state.current_qname_prefix
  saved_file = state.current_file_prefix
  saved_alias_file = state.current_alias_file
  saved_cache = state.qualify_cache
  qname = fn.name
  if s.contains(qname, ".") == false then qname = saved_prefix + qname end if
  dot = s.lastIndexOf(qname, ".")
  state.current_qname_prefix = ""
  if dot >= 0 then state.current_qname_prefix = s.substr(qname, 0, dot + 1) end if
  state.current_file_prefix = _strpair_get(state.file_prefix_map, t.ast_filename(fn))
  ctor_alias_file = t.ast_filename(fn)
  if typeof(ctor_alias_file) == "string" and ctor_alias_file != "" then state.current_alias_file = ctor_alias_file end if
  state.qualify_cache = t.fastmap_new(64)
  state = _modern_constructor_expression(state, fn.param_defaults, shadows)
  globals = _modern_constructor_globals(fn.body, [])
  local_shadows = []
  for each name in shadows
    if _arr_has_str(globals, name) == false then local_shadows = local_shadows + [name] end if
  end for
  local_shadows = local_shadows + fn.params
  result = _modern_constructor_block(state, fn.body, local_shadows, globals, true, "")
  state = result[0]
  state.current_qname_prefix = saved_prefix
  state.current_file_prefix = saved_file
  state.current_alias_file = saved_alias_file
  state.qualify_cache = saved_cache
  return state
end function

/// Track lexical bindings while validating constructor expressions in statement blocks.
/// @internal
function _modern_constructor_block(state, body, shadows, global_names, in_function, namespace_prefix)
  if typeof(body) != "array" then return [state, shadows, global_names] end if
  for each stmt in body
    kind = t.ast_kind(stmt)
    if in_function == false then
      stmt_file = t.ast_filename(stmt)
      state.current_file_prefix = _strpair_get(state.file_prefix_map, stmt_file)
      if typeof(stmt_file) == "string" and stmt_file != "" then state.current_alias_file = stmt_file end if
      state.current_qname_prefix = state.current_file_prefix
      if namespace_prefix != "" then state.current_qname_prefix = namespace_prefix end if
      state.qualify_cache = t.fastmap_new(64)
    end if
    if kind == "NamespaceDef" then
      nested = state.current_qname_prefix + stmt.name + "."
      result = _modern_constructor_block(state, stmt.body, shadows, global_names, false, nested)
      state = result[0]
      continue
    end if
    if kind == "FunctionDef" then
      if in_function then shadows = shadows + [stmt.name] end if
      state = _modern_constructor_function(state, stmt, shadows)
      continue
    end if
    if kind == "StructDef" then
      state = _modern_constructor_expression(state, stmt.field_defaults, shadows)
      // Class/struct methods are hoisted with their true qualified names.
      for each entry in state.user_functions
        fn = entry[1]
        if s.startsWith(fn.name, stmt.name + ".") then state = _modern_constructor_function(state, fn, shadows) end if
      end for
      continue
    end if
    if kind == "GlobalDecl" then
      global_names = global_names + stmt.names
      continue
    end if
    if kind == "Assign" or kind == "ConstDecl" or kind == "SynchronizedDecl" then
      state = _modern_constructor_expression(state, stmt.expr, shadows)
      if in_function and _arr_has_str(global_names, stmt.name) == false then shadows = shadows + [stmt.name] end if
      continue
    end if
    if kind == "If" then
      state = _modern_constructor_expression(state, stmt.cond, shadows)
      result = _modern_constructor_block(state, stmt.then_body, shadows, global_names, in_function, namespace_prefix)
      state = result[0]
      for each branch in stmt.elifs
        state = _modern_constructor_expression(state, branch[0], shadows)
        result = _modern_constructor_block(state, branch[1], shadows, global_names, in_function, namespace_prefix)
        state = result[0]
      end for
      result = _modern_constructor_block(state, stmt.else_body, shadows, global_names, in_function, namespace_prefix)
      state = result[0]
      continue
    end if
    if kind == "While" or kind == "DoWhile" or kind == "SynchronizedBlock" then
      if kind == "SynchronizedBlock" then
        state = _modern_constructor_expression(state, stmt.lock, shadows)
      else
        state = _modern_constructor_expression(state, stmt.cond, shadows)
      end if
      result = _modern_constructor_block(state, stmt.body, shadows, global_names, in_function, namespace_prefix)
      state = result[0]
      continue
    end if
    if kind == "For" or kind == "ForEach" then
      if kind == "For" then
        state = _modern_constructor_expression(state, [stmt.start, stmt.end_expr], shadows)
      else
        state = _modern_constructor_expression(state, stmt.iterable, shadows)
      end if
      result = _modern_constructor_block(state, stmt.body, shadows + [stmt.var], global_names, in_function, namespace_prefix)
      state = result[0]
      continue
    end if
    if kind == "Switch" then
      state = _modern_constructor_expression(state, stmt.expr, shadows)
      for each arm in stmt.cases
        state = _modern_constructor_expression(state, [arm.values, arm.range_start, arm.range_end], shadows)
        result = _modern_constructor_block(state, arm.body, shadows, global_names, in_function, namespace_prefix)
        state = result[0]
      end for
      result = _modern_constructor_block(state, stmt.default_body, shadows, global_names, in_function, namespace_prefix)
      state = result[0]
      continue
    end if
    state = _modern_constructor_expression(state, stmt, shadows)
  end for
  return [state, shadows, global_names]
end function

/// Validate Modern new-expressions before optimization can discard their source nodes.
///
/// Returns the backend state with constructor diagnostics and restored lookup context.
/// @param state Backend state containing resolved types, namespaces and diagnostics.
/// @param program Parsed statement array to inspect for Modern constructor markers.
function validate_modern_constructors(state, program)
  if ml.has_modern_constructors() == false then return state end if
  saved_prefix = state.current_qname_prefix
  saved_file = state.current_file_prefix
  saved_alias_file = state.current_alias_file
  saved_cache = state.qualify_cache
  result = _modern_constructor_block(state, program, [], [], false, "")
  state = result[0]
  state.current_qname_prefix = saved_prefix
  state.current_file_prefix = saved_file
  state.current_alias_file = saved_alias_file
  state.qualify_cache = saved_cache
  return state
end function
