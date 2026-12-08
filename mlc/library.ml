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

// Compile runtime-free i64 functions to native shared libraries.
package mlc.library
import mlc.asm as a
import mlc.elf as elf
import mlc.frontend as frontend
import mlc.minilang_parser as parser
import mlc.pe as pe
import mlc.arm64 as arm
import mlc.macho as macho
import mlc.tools as t
import std.fs as fs
import std.path as path

const MAX_PARAMETERS = 6

struct LibraryDiagnostic
  message,
  pos,
end struct

function _identifier_index(names, name)
  i = 0
  while i < len(names)
    if names[i] == name then return i end if
    i = i + 1
  end while
  return -1
end function

// Both native ABIs leave these three registers volatile.
function _temporary(depth)
  if depth == 0 then return "rax" end if
  if depth == 1 then return "r10" end if
  return "r11"
end function

function _emit_expression(asm, expr, params, arg_regs, depth)
  if depth == 3 then
    return LibraryDiagnostic("library expression needs more than three temporary registers", t.ast_pos(expr))
  end if
  dest = _temporary(depth)
  kind = t.ast_kind(expr)
  if kind == "Num" then
    value = t.ast_value(expr)
    if typeof(value) == "int" then return a.mov_r64_imm64(asm, dest, value) end if
  else if kind == "Var" then
    index = _identifier_index(params, t.ast_name(expr))
    if index >= 0 then
      if index < len(arg_regs) then return a.mov_r64_r64(asm, dest, arg_regs[index]) end if
      // Windows x64 places extra arguments behind the return address and 32-byte home space.
      return a.mov_r64_membase_disp(asm, dest, "rsp", 8 * (index + 1))
    end if
  else if kind == "Unary" and t.ast_op(expr) == "-" then
    asm = _emit_expression(asm, t.ast_right(expr), params, arg_regs, depth)
    if asm is LibraryDiagnostic then return asm end if
    return a.neg_r64(asm, dest)
  else if kind == "Bin" then
    op = t.ast_op(expr)
    if op == "+" or op == "-" or op == "*" then
      asm = _emit_expression(asm, t.ast_left(expr), params, arg_regs, depth)
      if asm is LibraryDiagnostic then return asm end if
      asm = _emit_expression(asm, t.ast_right(expr), params, arg_regs, depth + 1)
      if asm is LibraryDiagnostic then return asm end if
      right = _temporary(depth + 1)
      if op == "+" then return a.add_r64_r64(asm, dest, right) end if
      if op == "-" then return a.sub_r64_r64(asm, dest, right) end if
      return a.imul_r64_r64(asm, dest, right)
    end if
  end if
  return LibraryDiagnostic("library expressions support only i64 parameters, integer literals and +, -, *", t.ast_pos(expr))
end function

function _has_native_signature(fn)
  if fn.return_type != "i64" or fn.return_optional or len(fn.params) > MAX_PARAMETERS or
     fn.variadic_index >= 0 or fn.is_async or fn.is_iterator or fn.is_synchronized then
    return false
  end if
  i = 0
  while i < len(fn.params)
    if fn.param_types[i] != "i64" or fn.param_optional[i] or typeof(fn.param_defaults[i]) != "void" then
      return false
    end if
    i = i + 1
  end while
  return true
end function

function _build_library(statements, name, target)
  if len(statements) == 0 then return LibraryDiagnostic("library requires at least one exported function", 0) end if
  asm = a.newAsmBuilder()
  native = arm.new()
  exports = []
  names = t.fastmap_new(64)
  arg_regs = ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  if target == "windows-x64" then arg_regs = ["rcx", "rdx", "r8", "r9"] end if
  for i = 0 to len(statements) - 1
    fn = statements[i]
    kind = t.ast_kind(fn)
    if kind == "NamespaceDecl" then continue end if
    if kind != "FunctionDef" or fn.name == "main" then
      return LibraryDiagnostic("library source must contain only top-level functions other than main", t.ast_pos(fn))
    end if
    if t.fastmap_get(names, fn.name, false) then
      return LibraryDiagnostic("duplicate library export " + fn.name, t.ast_pos(fn))
    end if
    if len(exports) == 65536 then
      return LibraryDiagnostic("library supports at most 65536 exports", t.ast_pos(fn))
    end if
    if not _has_native_signature(fn) then
      return LibraryDiagnostic("library function " + fn.name + " must take up to six required i64 parameters and return i64", t.ast_pos(fn))
    end if
    if len(fn.body) != 1 or t.ast_kind(fn.body[0]) != "Return" or typeof(fn.body[0].expr) == "void" then
      return LibraryDiagnostic("library function " + fn.name + " requires one return expression", t.ast_pos(fn))
    end if
    if target == "macos-arm64" then
      start = native.size
      native = _emit_arm_expression(native, fn.body[0].expr, fn.params, 0)
      if native is LibraryDiagnostic then return native end if
      arm.mov_reg(native, 0, 9)
      arm.ret(native)
      exports = exports + [[fn.name, start, native.size - start]]
    else
      start = a.pos(asm)
      asm = _emit_expression(asm, fn.body[0].expr, fn.params, arg_regs, 0)
      if asm is LibraryDiagnostic then return asm end if
      asm = a.ret(asm)
      exports = exports + [[fn.name, start, a.pos(asm) - start]]
    end if
    names = t.fastmap_set(names, fn.name, true)
  end for

  if len(exports) == 0 then return LibraryDiagnostic("library requires at least one exported function", 0) end if
  if target == "macos-arm64" then
    text = arm.finish(native, 0, [], [])
    if typeof(text) == "error" then return text end if
    return macho.build_macho_arm64(text, bytes(0), bytes(0), 0, [], [], [], [], "@rpath/" + name, exports)
  end if
  text = a.finalize(asm)
  if target == "windows-x64" then return pe.build_dll(text, name, exports) end if
  return elf.build_shared_elf64(text, name, exports)
end function

function _valid_filename(name)
  if len(name) == 0 then return false end if
  encoded = bytes(name)
  for i = 0 to len(encoded) - 1
    ch = encoded[i]
    if not ((ch >= 65 and ch <= 90) or (ch >= 97 and ch <= 122) or (ch >= 48 and ch <= 57) or
            ch == 45 or ch == 46 or ch == 95) then return false end if
  end for
  return true
end function

/// Emit each top-level function as an unqualified native export.
function compile_library(input_path, output_path, target, syntax = "auto")
  name = path.fileName(output_path)
  if not _valid_filename(name) then
    print "CompileError: library output requires an ASCII filename using letters, digits, _, . or -"
    return 2
  end if
  parsed = try(frontend.parse_program(input_path, syntax))
  if typeof(parsed) == "error" then
    print "CompileError: " + parsed.message
    return 2
  end if
  if len(parsed.errors) > 0 then
    diagnostic = parsed.errors[0]
    print parser.format_error(parsed.source, input_path, diagnostic.pos, diagnostic.message, "ParseError")
    return 2
  end if
  image = try(_build_library(parsed.program, name, target))
  if image is LibraryDiagnostic then
    print parser.format_error(parsed.source, input_path, image.pos, image.message, "CompileError")
    return 2
  end if
  if typeof(image) == "error" then
    print "CompileError: " + image.message
    return 2
  end if
  written = try(fs.writeAllBytes(output_path, image))
  if typeof(written) == "error" then
    print "CompileError: " + written.message
    return 2
  end if
  return 0
end function

/// Lower the shared runtime-free library subset directly to Apple's scalar C ABI.
function _emit_arm_expression(native, expr, params, depth)
  if depth == 3 then return LibraryDiagnostic("library expression needs more than three temporary registers", t.ast_pos(expr)) end if
  dest = 9 + depth
  kind = t.ast_kind(expr)
  if kind == "Num" then
    value = t.ast_value(expr)
    if typeof(value) == "int" then return arm.mov_imm(native, dest, value) end if
  else if kind == "Var" then
    index = _identifier_index(params, t.ast_name(expr))
    if index >= 0 then return arm.mov_reg(native, dest, index) end if
  else if kind == "Unary" and t.ast_op(expr) == "-" then
    native = _emit_arm_expression(native, t.ast_right(expr), params, depth)
    if native is LibraryDiagnostic then return native end if
    return arm.neg(native, dest, dest)
  else if kind == "Bin" then
    op = t.ast_op(expr)
    if op == "+" or op == "-" or op == "*" then
      native = _emit_arm_expression(native, t.ast_left(expr), params, depth)
      if native is LibraryDiagnostic then return native end if
      native = _emit_arm_expression(native, t.ast_right(expr), params, depth + 1)
      if native is LibraryDiagnostic then return native end if
      if op == "+" then return arm.add_reg(native, dest, dest, dest + 1) end if
      if op == "-" then return arm.sub_reg(native, dest, dest, dest + 1) end if
      return arm.mul(native, dest, dest, dest + 1)
    end if
  end if
  return LibraryDiagnostic("library expressions support only i64 parameters, integer literals and +, -, *", t.ast_pos(expr))
end function
