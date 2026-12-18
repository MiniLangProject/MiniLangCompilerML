// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
//! Normalizes native export annotations without changing external/binary layouts.
package mlc.library_types
import mlc.tools as t

_maximum_arity = 32

/// Reset per-compilation callable-arity discovery.
function reset_arity()
  global _maximum_arity
  _maximum_arity = 32
end function

/// Return the widest declared callable seen during the normalization walk.
function maximum_arity()
  return _maximum_arity
end function

/// Map native scalar aliases to the types understood by the managed backend.
/// @param value Type name to map.
function managed_type(value)
  if typeof(value) != "string" then return value end if
  name = value
  if name == "i8" or name == "u8" or name == "i16" or name == "u16" or
     name == "i32" or name == "u32" or name == "i64" or name == "u64" or
     name == "ptr" or name == "pointer" then return "int" end if
  if name == "double" or name == "f32" or name == "f64" then return "__ml_native_number" end if
  return value
end function

/// Normalize function contracts and expression guards in place.
/// Native extern signatures and binary-field declarations retain their ABI widths.
/// @param node AST node, array of nodes or scalar to walk in place.
function normalize(node)
  global _maximum_arity
  if typeof(node) == "array" then
    for each child in node
      normalize(child)
    end for
    return node
  end if
  kind = t.ast_kind(node)
  if kind == "Bin" then
    // Both struct ASTs and compact binary-arena handles share these accessors.
    normalize(t.ast_left(node))
    normalize(t.ast_right(node))
    return node
  end if
  if kind == "" or typeof(node) != "struct" then return node end if
  if kind == "FunctionDef" or kind == "Lambda" or kind == "ExternFunctionDef" then
    if typeof(node.params) == "array" and len(node.params) + 1 > _maximum_arity then _maximum_arity = len(node.params) + 1 end if
  end if
  if kind == "FunctionDef" or kind == "Lambda" then
    if typeof(node.param_types) == "array" and len(node.param_types) > 0 then
      for i = 0 to len(node.param_types) - 1
        node.param_types[i] = managed_type(node.param_types[i])
      end for
    end if
    node.return_type = managed_type(node.return_type)
    normalize(node.param_defaults)
    normalize(node.body)
    return node
  end if
  if kind == "TypeGuard" or kind == "IsType" then
    node.type_name = managed_type(node.type_name)
    normalize(node.expr)
    return node
  end if
  if kind == "Assign" then
    node.declared_type = managed_type(node.declared_type)
    normalize(node.expr)
    return node
  end if
  if kind == "Print" or kind == "SynchronizedDecl" or kind == "ConstDecl" or
     kind == "ExprStmt" or kind == "Return" or kind == "Yield" or kind == "Defer" then
    normalize(node.expr)
    return node
  end if
  if kind == "ArrayLit" then normalize(node.items); return node end if
  if kind == "Unary" then normalize(node.right); return node end if
  if kind == "AsmExpr" then normalize(node.args); return node end if
  if kind == "Coalesce" then normalize(node.left); normalize(node.right); return node end if
  if kind == "Call" then normalize(node.callee); normalize(node.args); return node end if
  if kind == "Index" then normalize(node.target); normalize(node.index); return node end if
  if kind == "Member" or kind == "SafeMember" then normalize(node.target); return node end if
  if kind == "NamespaceDef" then normalize(node.body); return node end if
  if kind == "SynchronizedBlock" then
    normalize(node.lock)
    normalize(node.body)
    normalize(node.cleanup)
    return node
  end if
  if kind == "SetMember" then normalize(node.obj); normalize(node.expr); return node end if
  if kind == "SetIndex" then
    normalize(node.target)
    normalize(node.index)
    normalize(node.expr)
    return node
  end if
  if kind == "If" then
    normalize(node.cond)
    normalize(node.then_body)
    normalize(node.elifs)
    normalize(node.else_body)
    return node
  end if
  if kind == "While" or kind == "DoWhile" then normalize(node.cond); normalize(node.body); return node end if
  if kind == "For" then normalize(node.start); normalize(node.end_expr); normalize(node.body); return node end if
  if kind == "ForEach" then normalize(node.iterable); normalize(node.body); return node end if
  if kind == "SwitchCase" then
    normalize(node.values)
    normalize(node.range_start)
    normalize(node.range_end)
    normalize(node.body)
    return node
  end if
  if kind == "Switch" then
    normalize(node.expr)
    normalize(node.cases)
    normalize(node.default_body)
    return node
  end if
  if kind == "StructDef" then
    if typeof(node.fields) == "array" and len(node.fields) > _maximum_arity then _maximum_arity = len(node.fields) end if
    normalize(node.methods)
    normalize(node.field_defaults)
    return node
  end if
  if kind == "InterfaceDef" then normalize(node.methods); return node end if
  if kind == "EnumDef" then normalize(node.values); return node end if
  return node
end function
