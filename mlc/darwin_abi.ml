//! Collision-free identity for an explicitly typed Darwin C call signature.
// Objective-C and fixed typed views of variadic functions may share a native
// symbol while requiring different argument-marshalling thunks.
package mlc.darwin_abi
import mlc.sysv_runtime as signatures
import mlc.tools as t
import std.string as s

function physical_type(param)
  ty = signatures._extern_param_type(param)
  if ty == "void" or ty == "none" or ty == "" then return "v" end if
  if ty == "double" then return "f8" end if
  if ty == "f32" then return "f4" end if
  if ty == "i32" then return "s4" end if
  if ty == "u32" then return "u4" end if
  if ty == "i16" then return "s2" end if
  if ty == "u16" then return "u2" end if
  if ty == "i8" then return "s1" end if
  if ty == "u8" then return "u1" end if
  if ty == "bool" then return "u1" end if
  if ty == "int" or ty == "i64" or ty == "u64" or ty == "ptr" or ty == "pointer" or ty == "cstr" or ty == "cstring" or ty == "wstr" or ty == "wstring" or ty == "bytes" or ty == "buffer" or ty == "bytebuffer" then return "g8" end if
  raw = ""
  if typeof(param) == "struct" then raw = "" + param.ty else raw = "" + param end if
  return "a" + t.extern_library_label_token(raw)
end function

function signature_key(sig)
  params = sig.params
  result = "p" + len(params) + "_"
  index = 0
  while index < len(params)
    if index > 0 then result = result + "_" end if
    result = result + physical_type(params[index])
    index = index + 1
  end while
  return result + "_r" + physical_type(sig.ret_ty) + "_v" + (sig.variadic_fixed + 1)
end function

function iat_label(library, symbol_name, sig)
  return "iat_" + t.extern_library_label_token(library) + "_" + len(bytes(symbol_name)) + "_" + symbol_name + "__" + signature_key(sig)
end function

function aggregate_layout(param, layouts)
  ty = ""
  if typeof(param) == "struct" then
    if typeof(try(param.is_out)) == "bool" and param.is_out then return void end if
    ty = "" + param.ty
  else
    ty = "" + param
  end if
  if typeof(layouts) != "array" then return void end if
  for each layout in layouts
    if layout.qname == ty and try(layout.is_binary) != true then return layout end if
  end for
  return void
end function

function hfa_fields(layout, layouts)
  fields = []
  for index = 0 to len(layout.types) - 1
    ty = layout.types[index]
    offset = layout.offsets[index]
    nested = aggregate_layout(ty, layouts)
    if typeof(nested) == "struct" then
      members = hfa_fields(nested, layouts)
      if len(members) == 0 then return [] end if
      for each member in members fields = fields + [[member[0], offset + member[1]]] end for
    else
      lower = s.toLowerAscii(ty)
      if lower != "double" and lower != "f64" and lower != "f32" then return [] end if
      width = 8
      if lower == "f32" then width = 4 end if
      fields = fields + [[width, offset]]
    end if
  end for
  if len(fields) < 1 or len(fields) > 4 then return [] end if
  for each field in fields
    if field[0] != fields[0][0] then return [] end if
  end for
  return fields
end function
