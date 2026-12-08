/* Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0. */
//! Resolve lexical scalar bindings before flat ARM64 frame planning.
//! Globals, parameters and function names keep their source spelling. Each
//! first local/block write gets a private name after its RHS has been resolved.
package mlc.macos_scope

import mlc.tools as t
import std.string as s

struct ScopeState
  serial,
  scopes,
  visible_globals,
  all_globals,
  functions,
  prefix,
  in_function,
  function_globals,
  problem,
end struct

function _contains(values, name)
  i = 0
  while i < len(values)
    if values[i] == name then return true end if
    i += 1
  end while
  return false
end function

function _qualified(prefix, name)
  if prefix == "" or s.contains(name, ".") then return name end if
  return prefix + "." + name
end function

function _parent(name)
  i = len(name) - 1
  while i >= 0
    if name[i] == "." then return s.substr(name, 0, i) end if
    i -= 1
  end while
  return ""
end function

function _fail(st, node, message)
  if st.problem == "" then
    st.problem = "macos-arm64: " + message
    filename = t.ast_filename(node)
    if filename != "" then st.problem = st.problem + " (" + filename + ":" + t.ast_pos(node) + ")" end if
  end if
  return st
end function

function _fresh(st, name)
  st.serial = st.serial + 1
  return "#macscope_" + st.serial + "_" + name
end function

function _global_match(st, name, names)
  prefix = st.prefix
  while prefix != ""
    candidate = _qualified(prefix, name)
    if _contains(names, candidate) then return true end if
    prefix = _parent(prefix)
  end while
  return _contains(names, name)
end function

function _local(st, name)
  si = len(st.scopes) - 1
  while si >= 0
    scope = st.scopes[si]
    bi = len(scope) - 1
    while bi >= 0
      if scope[bi][0] == name then return scope[bi][1] end if
      bi -= 1
    end while
    si -= 1
  end while
  return ""
end function

function _read(st, name, node)
  if st.in_function and _contains(st.function_globals, name) then return name end if
  local = _local(st, name)
  if local != "" then return local end if
  if st.in_function == false and _global_match(st, name, st.visible_globals) == false and _global_match(st, name, st.all_globals) then
    _fail(st, node, "undefined variable '" + name + "' before its declaration")
  end if
  return name
end function

function _write(st, name)
  if st.in_function and (_contains(st.function_globals, name) or s.contains(name, ".")) then return name end if
  local = _local(st, name)
  if local != "" then return local end if
  if st.in_function == false then
    if len(st.scopes) == 0 then
      st.visible_globals = st.visible_globals + [_qualified(st.prefix, name)]
      return name
    end if
    if _global_match(st, name, st.visible_globals) then return name end if
  end if
  internal_name = _fresh(st, name)
  last = len(st.scopes) - 1
  st.scopes[last] = st.scopes[last] + [[name, internal_name]]
  return internal_name
end function

function _expression(st, node)
  if st.problem != "" then return node end if
  kind = t.ast_kind(node)
  if kind == "Var" then
    name = _read(st, t.ast_name(node), node)
    if name != t.ast_name(node) then
      if t.ast_is_leaf(node) then return t.ast_leaf_new("Var", name, t.ast_pos(node), t.ast_filename(node)) end if
      node.name = name
    end if
  else if kind == "Bin" then
    left = _expression(st, t.ast_left(node))
    right = _expression(st, t.ast_right(node))
    if t.ast_is_bin(node) then
      if left != t.ast_left(node) or right != t.ast_right(node) then return t.ast_bin_new(left, t.ast_op(node), right, t.ast_pos(node), t.ast_filename(node)) end if
    else
      node.left = left
      node.right = right
    end if
  else if kind == "Coalesce" then
    node.left = _expression(st, node.left)
    node.right = _expression(st, node.right)
  else if kind == "Unary" then
    node.right = _expression(st, node.right)
  else if kind == "TypeGuard" or kind == "IsType" then
    node.expr = _expression(st, node.expr)
  else if kind == "Call" then
    node.callee = _expression(st, node.callee)
    ai = 0
    while ai < len(node.args)
      node.args[ai] = _expression(st, node.args[ai])
      ai += 1
    end while
  else if kind == "Member" or kind == "SafeMember" then
    node.target = _expression(st, node.target)
  end if
  return node
end function

function _references(node, name)
  kind = t.ast_kind(node)
  if kind == "Var" then return t.ast_name(node) == name end if
  if kind == "Bin" then return _references(t.ast_left(node), name) or _references(t.ast_right(node), name) end if
  if kind == "Coalesce" then return _references(node.left, name) or _references(node.right, name) end if
  if kind == "Unary" then return _references(node.right, name) end if
  if kind == "TypeGuard" or kind == "IsType" then return _references(node.expr, name) end if
  if kind == "Call" then
    if _references(node.callee, name) then return true end if
    ai = 0
    while ai < len(node.args)
      if _references(node.args[ai], name) then return true end if
      ai += 1
    end while
  end if
  if kind == "Member" or kind == "SafeMember" then return _references(node.target, name) end if
  return false
end function

function _push(st, bindings)
  st.scopes = st.scopes + [bindings]
  return st
end function

function _pop(st)
  keep = []
  i = 0
  while i + 1 < len(st.scopes)
    keep = keep + [st.scopes[i]]
    i += 1
  end while
  st.scopes = keep
  return st
end function

function _scoped(st, body)
  _push(st, [])
  _block(st, body)
  _pop(st)
  return st
end function

function _block(st, body)
  i = 0
  while i < len(body) and st.problem == ""
    node = body[i]
    kind = t.ast_kind(node)
    if kind == "Assign" or kind == "ConstDecl" then
      node.expr = _expression(st, node.expr)
      node.name = _write(st, node.name)
    else if kind == "Print" or kind == "ExprStmt" or kind == "Return" then
      node.expr = _expression(st, node.expr)
    else if kind == "If" then
      node.cond = _expression(st, node.cond)
      _scoped(st, node.then_body)
      ei = 0
      while ei < len(node.elifs)
        node.elifs[ei][0] = _expression(st, node.elifs[ei][0])
        _scoped(st, node.elifs[ei][1])
        ei += 1
      end while
      _scoped(st, node.else_body)
    else if kind == "While" then
      node.cond = _expression(st, node.cond)
      _scoped(st, node.body)
    else if kind == "DoWhile" then
      _scoped(st, node.body)
      node.cond = _expression(st, node.cond)
    else if kind == "For" then
      source_name = node.var
      if _references(node.start, source_name) then
        _fail(st, node, "for initializer references its fresh loop variable; not supported in the scalar profile")
        return st
      end if
      node.start = _expression(st, node.start)
      internal_name = _fresh(st, source_name)
      _push(st, [[source_name, internal_name]])
      node.var = internal_name
      node.end_expr = _expression(st, node.end_expr)
      _scoped(st, node.body)
      _pop(st)
    else if kind == "GlobalDecl" and st.in_function == false then
      _fail(st, node, "'global' is only allowed inside functions")
    end if
    i += 1
  end while
  return st
end function

function _root(st, body, prefix, discover)
  active = prefix
  previous_file = ""
  i = 0
  while i < len(body) and st.problem == ""
    node = body[i]
    filename = t.ast_filename(node)
    if filename != "" and previous_file != "" and filename != previous_file then active = prefix end if
    if filename != "" then previous_file = filename end if
    kind = t.ast_kind(node)
    if kind == "NamespaceDecl" then
      active = _qualified(prefix, node.name)
    else if kind == "NamespaceDef" then
      _root(st, node.body, _qualified(active, node.name), discover)
    else if discover then
      if kind == "Assign" or kind == "ConstDecl" then st.all_globals = st.all_globals + [_qualified(active, node.name)] end if
    else if kind == "FunctionDef" then
      st.functions = st.functions + [[node, active]]
    else
      st.prefix = active
      _block(st, [node])
    end if
    i += 1
  end while
  return st
end function

function _globals(body)
  result = []
  i = 0
  while i < len(body)
    node = body[i]
    kind = t.ast_kind(node)
    if kind == "GlobalDecl" then
      result = result + node.names
    else if kind == "If" then
      result = result + _globals(node.then_body) + _globals(node.else_body)
      ei = 0
      while ei < len(node.elifs)
        result = result + _globals(node.elifs[ei][1])
        ei += 1
      end while
    else if kind == "While" or kind == "DoWhile" or kind == "For" then
      result = result + _globals(node.body)
    end if
    i += 1
  end while
  return result
end function

function _function(st, node, prefix)
  st.prefix = prefix
  st.in_function = true
  st.function_globals = _globals(node.body)
  parameters = []
  i = 0
  while i < len(node.params)
    name = node.params[i]
    if _contains(st.function_globals, name) then _fail(st, node, "global '" + name + "' conflicts with a parameter") end if
    parameters = parameters + [[name, name]]
    i += 1
  end while
  st.scopes = [parameters]
  _block(st, node.body)
  st.scopes = []
  st.function_globals = []
  st.in_function = false
  return st
end function

/// Prepare one newly parsed scalar AST; returns the same AST or an Error.
/// Compact leaves/binaries are replaced with new handles retaining source data.
function prepare(program)
  st = ScopeState(0, [], [], [], [], "", false, [], "")
  _root(st, program, "", true)
  _root(st, program, "", false)
  i = 0
  while i < len(st.functions) and st.problem == ""
    _function(st, st.functions[i][0], st.functions[i][1])
    i += 1
  end while
  if st.problem != "" then return error(1, st.problem) end if
  return program
end function
