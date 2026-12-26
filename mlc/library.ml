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

//! Native library ABI wrappers, owned handles, and the MinUX scalar compatibility emitter.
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
import std.string as s
import mlc.library_support as support
import mlc.library_types as types
import mlc.library_boundary as boundary
import mlc.constants as c
import mlc.codegen.codegen_core as core
import mlc.codegen.codegen_expr as expr
import mlc.codegen.codegen_memory as mem
import mlc.codegen.codegen_scope as scope

const MAX_PARAMETERS = 6

/// A shared-library validation failure with its message and source offset.
struct LibraryDiagnostic
  message,
  pos,
end struct

/// Find a parameter name and return its index, or -1 when absent.
/// @param names Ordered parameter names.
/// @param name Identifier to find.
/// @internal
function _identifier_index(names, name)
  i = 0
  while i < len(names)
    if names[i] == name then return i end if
    i = i + 1
  end while
  return -1
end function

/// A normal managed program with primitive ABI metadata for its native exports.
struct LibraryProgram
  program,
  specs,
end struct

/// Runtime ownership API; thread parameters are implicit native-boundary values.
function api_specs()
  return [
    ["ml_value_i64", "__ml_lib_integer", ["i64"], "handle", ["value"]],
    ["ml_value_get_i64", "__ml_lib_integer", ["handle"], "i64", ["value"]],
    ["ml_value_f64", "__ml_lib_float", ["double"], "handle", ["value"]],
    ["ml_value_get_f64", "__ml_lib_float", ["handle"], "double", ["value"]],
    ["ml_value_bool", "__ml_lib_bool", ["bool"], "handle", ["value"]],
    ["ml_value_get_bool", "__ml_lib_bool", ["handle"], "bool", ["value"]],
    ["ml_value_retain", "__ml_lib_retain", ["raw"], "raw", ["value"]],
    ["ml_value_release", "__ml_lib_release", ["raw"], "status", ["value"]],
    ["ml_value_string", "__ml_lib_string", ["ptr", "i64"], "handle", ["data", "length"]],
    ["ml_value_bytes", "__ml_lib_bytes", ["ptr", "i64"], "handle", ["data", "length"]],
    ["ml_value_size", "__ml_lib_size", ["handle"], "status", ["value"]],
    ["ml_value_type", "__ml_lib_type", ["handle"], "handle", ["value"]],
    ["ml_value_is_error", "__ml_lib_is_error", ["handle"], "bool", ["value"]],
    ["ml_value_error_code", "__ml_lib_error_code", ["handle"], "i64", ["value"]],
    ["ml_value_error_message", "__ml_lib_error_message", ["handle"], "handle", ["value"]],
    ["ml_value_copy_utf8", "__ml_lib_copy_utf8", ["handle", "ptr", "i64"], "status", ["value", "buffer", "capacity"]],
    ["ml_value_copy_bytes", "__ml_lib_copy_bytes", ["handle", "ptr", "i64"], "status", ["value", "buffer", "capacity"]],
    ["ml_value_array", "__ml_lib_array", ["i64"], "handle", ["length"]],
    ["ml_value_array_get", "__ml_lib_array_get", ["handle", "i64"], "handle", ["value", "index"]],
    ["ml_value_array_set", "__ml_lib_array_set", ["handle", "i64", "handle"], "status", ["value", "index", "item"]],
    ["ml_invoke", "__ml_lib_invoke", ["ptr", "i64", "ptr"], "handle", ["name", "count", "arguments"]],
    ["ml_call", "__ml_lib_call", ["handle", "i64", "ptr"], "handle", ["callable", "count", "arguments"]],
    ["ml_last_error", "__ml_lib_last_error", ["thread"], "handle", ["thread"]],
    ["ml_clear_error", "__ml_lib_clear_error", ["thread"], "void", ["thread"]],
  ]
end function

/// Select a native scalar or an owned managed-value handle.
/// @param name Declared MiniLang type name of the parameter or result.
/// @param optional Whether an optional parameter crosses the boundary as a handle.
/// @param variadic Whether the variadic tail parameter crosses as a handle.
function _abi_type(name, optional = false, variadic = false)
  if optional or variadic then return "handle" end if
  if typeof(name) != "string" then return "handle" end if
  if name == "int" then return "i64" end if
  if name == "float" or name == "f64" then return "double" end if
  if name == "pointer" then return "ptr" end if
  if name == "i8" or name == "u8" or name == "i16" or name == "u16" or name == "i32" or name == "u32" or
     name == "i64" or name == "u64" or name == "ptr" or name == "double" or name == "f32" or
     name == "bool" or name == "void" then return name end if
  return "handle"
end function

/// Build an argument-list expression for the shared generic-call dispatcher.
/// @param count Number of positional arguments to spell out.
function _dispatch_arguments(count)
  arguments = []
  i = 0
  while i < count
    arguments = arguments + ["args[" + i + "]"]
    i = i + 1
  end while
  return s.join(arguments, ", ")
end function

/// Collect entry-file functions with their package and lexical namespace.
/// @param statements Top-level declarations of one file.
/// @param entry Normalized path of the entry file owning the exported functions.
/// @param file_prefixes Cache of namespace prefixes per file.
/// @param prefix Namespace prefix accumulated while recursing into namespace definitions.
/// @param current_file File the statements belong to.
function _collect_exports(statements, entry, file_prefixes, prefix = "", current_file = "")
  functions = []
  for each node in statements
    filename = t.ast_filename(node)
    if filename == "" then filename = current_file end if
    if filename == "" then filename = entry end if
    if filename != current_file then
      current_file = filename
      prefix = t.fastmap_get(file_prefixes, filename, "")
    end if
    kind = t.ast_kind(node)
    if kind == "NamespaceDecl" then
      prefix = node.name + "."
      file_prefixes = t.fastmap_set(file_prefixes, filename, prefix)
    else if kind == "NamespaceDef" then
      functions = functions + _collect_exports(node.body, entry, file_prefixes, prefix + node.name + ".", current_file)
    else if kind == "FunctionDef" and s.replaceAll(filename, "\\", "/") == entry then
      functions = functions + [[node, prefix + node.name]]
    end if
  end for
  return functions
end function

/// Add ownership and dispatch helpers while retaining the ordinary language AST.
/// @param program Parsed program AST to extend with the support source.
/// @param input_path Entry file path matched against function source files.
/// @param target Compile target selecting the native memmove/strlen libraries.
function prepare_program(program, input_path, target)
  entry = s.replaceAll(input_path, "\\", "/")
  functions = _collect_exports(program, entry, t.fastmap_new(64))
  runtime_specs = api_specs()
  names = t.fastmap_new(64)
  for each spec in runtime_specs
    names = t.fastmap_set(names, spec[0], true)
  end for
  names = t.fastmap_set(names, "ml_library_status", true)
  names = t.fastmap_set(names, "ml_library_shutdown", true)
  specs = []
  for each function_record in functions
    fn = function_record[0]
    qname = function_record[1]
    export_name = s.replaceAll(qname, ".", "__")
    if s.startsWith(export_name, "__ml_lib_") or t.fastmap_has(names, export_name) then return error(1, "conflicting or reserved library export " + export_name) end if
    names = t.fastmap_set(names, export_name, true)
    parameter_abi = []
    i = 0
    while i < len(fn.params)
      ty = void
      optional = false
      if typeof(fn.param_types) == "array" and i < len(fn.param_types) then ty = fn.param_types[i] end if
      if typeof(fn.param_optional) == "array" and i < len(fn.param_optional) then optional = fn.param_optional[i] end if
      abi = _abi_type(ty, optional, i == fn.variadic_index)
      if ty == "void" then abi = "handle" end if
      parameter_abi = parameter_abi + [abi]
      i = i + 1
    end while
    result_abi = _abi_type(fn.return_type, fn.return_optional)
    if fn.is_async or fn.is_iterator then result_abi = "handle" end if
    specs = specs + [[export_name, qname, parameter_abi, result_abi, fn.params + []]]
  end for
  if len(specs) == 0 and target == "minux-x64" then return error(1, "library requires at least one exported function") end if
  if len(specs) + len(runtime_specs) > 65536 then return error(1, "library supports at most 65536 exports") end if
  types.reset_arity()
  types.normalize(program)
  dispatch = ["function __ml_lib_dispatch(name, args)"]
  fi = 0
  while fi < len(functions)
    fn = functions[fi][0]
    spec = specs[fi]
    export_name = spec[0]
    qname = spec[1]
    dispatch = dispatch + ["  if name == \"" + export_name + "\" or name == \"" + qname + "\" then"]
    fixed = len(fn.params)
    if fn.variadic_index >= 0 then fixed = fn.variadic_index end if
    minimum = 0
    i = 0
    while i < fixed
      has_default = typeof(fn.param_defaults) == "array" and i < len(fn.param_defaults) and typeof(fn.param_defaults[i]) != "void"
      if not has_default then minimum = i + 1 end if
      i = i + 1
    end while
    maximum = fixed
    if fn.variadic_index >= 0 then maximum = fixed - 1 end if
    count = minimum
    while count <= maximum
      dispatch = dispatch + ["    if len(args) == " + count + " then return try(" + qname + "(" + _dispatch_arguments(count) + ")) end if"]
      count = count + 1
    end while
    if fn.variadic_index >= 0 then
      dispatch = dispatch + ["    if len(args) >= " + fixed + " then", "      tail = array(len(args) - " + fixed + ", void)",
        "      i = " + fixed, "      while i < len(args)", "        tail[i - " + fixed + "] = try(args[i])", "        i = i + 1",
        "      end while", "      callable = " + qname]
      supplied = _dispatch_arguments(fixed)
      if supplied != "" then supplied = supplied + ", " end if
      dispatch = dispatch + ["      return try(callable(" + supplied + "tail))", "    end if"]
    end if
    dispatch = dispatch + ["    return error(1606, \"Wrong number of native arguments\")", "  end if"]
    fi = fi + 1
  end while
  dispatch = dispatch + ["  return error(1607, \"Unknown native library export\")", "end function", "function __ml_lib_dispatch_callable(callable, args)"]
  count = 0
  while count <= types.maximum_arity()
    dispatch = dispatch + ["  if len(args) == " + count + " then return try(callable(" + _dispatch_arguments(count) + ")) end if"]
    count = count + 1
  end while
  dispatch = dispatch + ["  return error(1606, \"Wrong number of callable arguments\")", "end function"]
  native_lib = "libc.so.6"
  native_copy_lib = native_lib
  native_copy = "memmove"
  native_copy_result = "ptr"
  if target == "windows-x64" then
    native_lib = "msvcrt.dll"
    native_copy_lib = "kernel32.dll"
    native_copy = "RtlMoveMemory"
    native_copy_result = "void"
  end if
  prefix = "extern function __ml_lib_memmove(destination as ptr, source as ptr, count as u64) from \"" + native_copy_lib + "\" symbol \"" + native_copy + "\" returns " + native_copy_result + "\n"
  prefix = prefix + "extern function __ml_lib_strlen(value as ptr) from \"" + native_lib + "\" symbol \"strlen\" returns u64\n"
  generated = parser.parse_program(prefix + support.source_text() + "\n" + s.join(dispatch, "\n"), "<native-library-support>")
  if typeof(generated) != "array" then
    message = "failed to parse native library support"
    if typeof(try(generated.message)) == "string" then message = generated.message end if
    return error(1, message)
  end if
  return LibraryProgram(generated + program, specs + runtime_specs)
end function

/// Return the C spelling of one public ABI type.
/// @param ty ABI type name taken from an export specification.
function _header_type(ty)
  if ty == "handle" or ty == "raw" then return "ml_value" end if
  if ty == "status" or ty == "i64" then return "int64_t" end if
  if ty == "ptr" then return "void *" end if
  if ty == "u64" then return "uint64_t" end if
  if ty == "i32" then return "int32_t" end if
  if ty == "u32" then return "uint32_t" end if
  if ty == "i16" then return "int16_t" end if
  if ty == "u16" then return "uint16_t" end if
  if ty == "i8" then return "int8_t" end if
  if ty == "u8" or ty == "bool" then return "uint8_t" end if
  if ty == "double" then return "double" end if
  if ty == "f32" then return "float" end if
  return "void"
end function

/// Write exact public prototypes beside the successfully written image.
/// @param specs Export specifications whose prototypes are declared.
/// @param output_path Path of the written shared image; the header is placed beside it with a .h suffix.
function write_header(specs, output_path)
  name = path.fileName(output_path)
  guard = "MINILANG_"
  raw_name = bytes(name)
  for i = 0 to len(raw_name) - 1
    ch = raw_name[i]
    if (ch >= 65 and ch <= 90) or (ch >= 97 and ch <= 122) or (ch >= 48 and ch <= 57) then
      guard = guard + s.toUpperAscii(stringSlice(name, i, 1))
    else
      guard = guard + "_"
    end if
  end for
  guard = guard + "_H"
  lines = ["#ifndef " + guard, "#define " + guard, "#include <stdint.h>", "#ifdef __cplusplus", "extern \"C\" {", "#endif", "",
    "typedef uint64_t ml_value;",
    "/* 0 is void. Handles belong to this library; release each owned handle.",
    " * Managed integers range from -(1LL<<60) through (1LL<<60)-1.",
    " * ml_value_retain returns a NEW independently owned handle.",
    " * UTF-8/bytes copies exclude a NUL terminator. Status 0 means success.",
    " * A failing status/size/copy returns -1; other scalar failures return 0.",
    " * ml_last_error returns an owned error handle for the calling thread.",
    " * Stop workers and release values before unloading the library. */", ""]
  for each spec in specs
    arguments = []
    i = 0
    while i < len(spec[2])
      ty = spec[2][i]
      if ty != "thread" then arguments = arguments + [_header_type(ty) + " arg" + i] end if
      i = i + 1
    end while
    args = s.join(arguments, ", ")
    if args == "" then args = "void" end if
    lines = lines + [_header_type(spec[3]) + " " + spec[0] + "(" + args + ");"]
  end for
  lines = lines + ["", "/* Status: 0 uninitialized, 1 initializing, 2 ready, 3 failed, 4 closed.",
    " * Shutdown: 0 success/already closed, 1 busy, 2 failure.",
    " * Shutdown is nonblocking and requires no live handles or workers. */",
    "int64_t ml_library_status(void);", "int64_t ml_library_shutdown(void);",
    "", "#ifdef __cplusplus", "}", "#endif", "#endif /* " + guard + " */", ""]
  return fs.writeAllText(output_path + ".h", s.join(lines, "\n"))
end function

/// Branch on a managed error while leaving its tagged value intact.
/// @param state Codegen state receiving the branch instructions.
/// @param label Target label jumped to when rax holds a managed error value.
function _error_branch(state, label)
  good = "library_not_error_" + state.label_id
  state.label_id = state.label_id + 1
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.and_r64_imm(state.asm, "r11", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", good)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", good)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "ne", good)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 4)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", c.ERROR_STRUCT_ID)
  state.asm = a.jcc(state.asm, "e", label)
  state.asm = a.mark(state.asm, good)
  return state
end function

/// Normalize narrow C registers and reject unrepresentable signed61 input.
/// @param state Codegen state receiving the conversion instructions.
/// @param kind Declared C integer kind such as "i32", "u64" or "ptr".
/// @param fail Label jumped to when the value leaves the signed61 range.
function _integer_from_native(state, kind, fail)
  width = 0
  if kind == "i8" or kind == "u8" then width = 8 end if
  if kind == "i16" or kind == "u16" then width = 16 end if
  if kind == "i32" or kind == "u32" then width = 32 end if
  if width > 0 then
    shift = 64 - width
    state.asm = a.shl_rax_imm8(state.asm, shift)
    if s.startsWith(kind, "i") then
      state.asm = a.sar_r64_imm8(state.asm, "rax", shift)
    else
      state.asm = a.shr_r64_imm8(state.asm, "rax", shift)
    end if
  end if
  if kind == "u64" or kind == "ptr" or kind == "raw" then
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "s", fail)
  end if
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r11")
  state.asm = a.jcc(state.asm, "ne", fail)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  return state
end function

/// Convert a managed integer and enforce the declared C result width.
/// @param state Codegen state receiving the conversion instructions.
/// @param kind Declared C result kind whose range must be enforced.
/// @param fail Label jumped to when the value does not fit the declared width.
function _integer_to_native(state, kind, fail)
  state = expr._emit_extern_arg_to_native(state, "i64", fail, 0, 0, 0)
  limited = true
  low = 0
  high = 0
  if kind == "i8" then
    low = -128; high = 127
  else if kind == "u8" then
    high = 255
  else if kind == "i16" then
    low = -32768; high = 32767
  else if kind == "u16" then
    high = 65535
  else if kind == "i32" then
    low = -2147483648; high = 2147483647
  else if kind == "u32" then
    high = 4294967295
  else if kind == "u64" or kind == "ptr" or kind == "raw" then
    high = 1152921504606846975
  else
    limited = false
  end if
  if limited then
    state.asm = a.mov_r64_imm64(state.asm, "r11", low)
    state.asm = a.cmp_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jcc(state.asm, "l", fail)
    state.asm = a.mov_r64_imm64(state.asm, "r11", high)
    state.asm = a.cmp_r64_r64(state.asm, "rax", "r11")
    state.asm = a.jcc(state.asm, "g", fail)
  end if
  return state
end function

/// Emit one full native-to-managed ABI adapter with an owned root frame.
/// @param state Codegen state receiving the adapter instructions.
/// @param spec One export specification: export name, qualified name, parameter and result ABIs.
/// @param index Position of the spec in the export list, used for unique labels.
function _emit_export(state, spec, index)
  export_name = spec[0]
  qname = spec[1]
  params = spec[2]
  result = spec[3]
  label = "ml_export_" + index
  invalid = label + "_invalid"
  invalid_handle = label + "_invalid_handle"
  failed = label + "_error"
  converted = label + "_converted"
  leave = label + "_leave"
  no_context = label + "_no_context"
  restore = label + "_restore"
  n = len(params)
  stack_arguments = n - 4
  if stack_arguments < 0 then stack_arguments = 0 end if
  shadow = t.align_up(32 + stack_arguments * 8, 16)
  raw_base = shadow
  roots = t.align_up(raw_base + n * 8, 8)
  result_root = roots + n * 8
  root_top = result_root + 16
  boundary_offset = root_top
  record = boundary_offset + 64
  raw_result = record + 32
  xmm_save = t.align_up(raw_result + 8, 16)
  frame = t.align_to_mod(xmm_save + 160, 16, 8)
  start = a.pos(state.asm)
  state.asm = a.mark(state.asm, label)
  saves = ["rbx", "rbp", "rsi", "rdi", "r12", "r13", "r14", "r15"]
  for each reg in saves
    state.asm = a.push_reg(state.asm, reg)
  end for
  state.asm = a.sub_rsp_imm32(state.asm, frame)
  for reg = 6 to 15
    state.asm = a.movdqu_membase_disp_xmm(state.asm, "rsp", xmm_save + (reg - 6) * 16, "xmm" + reg)
  end for

  integer_index = 0
  floating_index = 0
  stack_index = 0
  physical_index = 0
  windows_args = ["rcx", "rdx", "r8", "r9"]
  sysv_args = ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  i = 0
  while i < n
    kind = params[i]
    if kind == "thread" then i = i + 1; continue end if
    floating = kind == "double" or kind == "f32"
    source_kind = "stack"
    source_register = ""
    source_offset = 0
    if state.target == "windows-x64" then
      if physical_index < 4 then
        if floating then
          source_kind = "float"
          source_register = "xmm" + physical_index
        else
          source_kind = "reg"
          source_register = windows_args[physical_index]
        end if
      else
        source_offset = frame + 64 + 40 + (physical_index - 4) * 8
      end if
    else if floating and floating_index < 8 then
      source_kind = "float"
      source_register = "xmm" + floating_index
      floating_index = floating_index + 1
    else if not floating and integer_index < 6 then
      source_kind = "reg"
      source_register = sysv_args[integer_index]
      integer_index = integer_index + 1
    else
      source_offset = frame + 64 + 8 + stack_index * 8
      stack_index = stack_index + 1
    end if
    physical_index = physical_index + 1
    if source_kind == "float" then
      state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", raw_base + i * 8, source_register)
    else
      if source_kind == "reg" then
        state.asm = a.mov_r64_r64(state.asm, "rax", source_register)
      else
        state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", source_offset)
      end if
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", raw_base + i * 8, "rax")
    end if
    i = i + 1
  end while

  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", boundary_offset)
  state.asm = a.call(state.asm, "ml_library_enter")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", no_context)
  state = mem.emit_gc_clear_root_slots(state, roots, root_top)
  state = mem.emit_gc_push_root_frame(state, record, roots, root_top)

  if not s.startsWith(qname, "__ml_lib_") then
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", boundary_offset + 32)
    state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.or_r64_imm8(state.asm, "rcx", c.TAG_INT)
    state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
    state.asm = a.call(state.asm, "fn_user___ml_lib_clear_error")
  end if
  i = 0
  while i < n
    kind = params[i]
    if kind == "thread" then
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", boundary_offset + 32)
      state = _integer_from_native(state, "i64", invalid)
    else if kind == "double" or kind == "f32" then
      if kind == "f32" then
        state.asm = a.movss_xmm_membase_disp(state.asm, "xmm0", "rsp", raw_base + i * 8)
        state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm0", "xmm0")
      else
        state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", raw_base + i * 8)
      end if
      state = core.emit_force_xmm0_to_float_value(state)
    else if kind == "handle" then
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", raw_base + i * 8)
      state = _integer_from_native(state, "raw", invalid_handle)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
      state.asm = a.call(state.asm, "fn_user___ml_lib_valid")
      state.asm = a.cmp_r64_imm(state.asm, "rax", 10)
      state.asm = a.jcc(state.asm, "ne", invalid_handle)
      state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", raw_base + i * 8)
      state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
      state.asm = a.or_r64_imm8(state.asm, "rcx", c.TAG_INT)
      state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
      state.asm = a.call(state.asm, "fn_user___ml_lib_get")
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", raw_base + i * 8)
      if kind == "bool" then
        state.asm = a.and_r64_imm(state.asm, "rax", 255)
        state.asm = a.test_r64_r64(state.asm, "rax", "rax")
        state.asm = a.setcc_al(state.asm, "ne")
        state.asm = a.movzx_r32_r8(state.asm, "eax", "al")
        state.asm = a.shl_rax_imm8(state.asm, 3)
        state.asm = a.or_rax_imm8(state.asm, c.TAG_BOOL)
      else
        state = _integer_from_native(state, kind, invalid)
      end if
    end if
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", roots + i * 8, "rax")
    i = i + 1
  end while
  i = 0
  while i < n
    if i < 4 then
      state.asm = a.mov_r64_membase_disp(state.asm, windows_args[i], "rsp", roots + i * 8)
    else
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", roots + i * 8)
      state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32 + (i - 4) * 8, "rax")
    end if
    i = i + 1
  end while
  state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
  state.asm = a.call(state.asm, "fn_user_" + qname)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", result_root, "rax")
  if export_name != "ml_last_error" and export_name != "ml_value_retain" and export_name != "ml_value_is_error" and export_name != "ml_value_error_code" and export_name != "ml_value_error_message" then
    state = _error_branch(state, failed)
  end if
  state.asm = a.jmp(state.asm, converted)

  state.asm = a.mark(state.asm, invalid_handle)
  state = expr._emit_make_error_const(state, 1601, "Invalid or released library handle")
  state.asm = a.jmp(state.asm, failed)
  state.asm = a.mark(state.asm, invalid)
  state = expr._emit_make_error_const(state, 1605, "Native value is outside its MiniLang ABI range or type")
  state.asm = a.mark(state.asm, failed)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", result_root, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", boundary_offset + 32)
  state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.or_r64_imm8(state.asm, "rcx", c.TAG_INT)
  state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
  state.asm = a.call(state.asm, "fn_user___ml_lib_set_error")
  if result != "handle" then
    failure_result = 0
    if result == "status" then failure_result = -1 end if
    state.asm = a.mov_r64_imm64(state.asm, "rax", failure_result)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", raw_result, "rax")
    state.asm = a.jmp(state.asm, leave)
  end if
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", result_root)
  state.asm = a.mark(state.asm, converted)
  if result == "handle" then
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
    state.asm = a.call(state.asm, "fn_user___ml_lib_pin")
    state = _integer_to_native(state, "raw", invalid)
  else if result == "void" then
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  else if result == "double" or result == "f32" then
    state = core.emit_to_double_xmm(state, 0, invalid)
    if result == "f32" then state.asm = a.cvtsd2ss_xmm_xmm(state.asm, "xmm0", "xmm0") end if
    state.asm = a.movq_r64_xmm(state.asm, "rax", "xmm0")
  else if result == "bool" then
    state = expr._emit_extern_arg_to_native(state, "bool", invalid, 0, 0, 0)
  else
    result_kind = result
    if result == "status" then result_kind = "i64" end if
    state = _integer_to_native(state, result_kind, invalid)
  end if
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", raw_result, "rax")
  state.asm = a.mark(state.asm, leave)
  state = mem.emit_gc_pop_root_frame(state, record)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", boundary_offset)
  state.asm = a.call(state.asm, "ml_library_leave")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", raw_result)
  state.asm = a.jmp(state.asm, restore)
  state.asm = a.mark(state.asm, no_context)
  failure_result = 0
  if result == "status" then failure_result = -1 end if
  state.asm = a.mov_r64_imm64(state.asm, "rax", failure_result)
  state.asm = a.mark(state.asm, restore)
  if result == "double" or result == "f32" then state.asm = a.movq_xmm_r64(state.asm, "xmm0", "rax") end if
  for reg = 6 to 15
    state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm" + reg, "rsp", xmm_save + (reg - 6) * 16)
  end for
  state.asm = a.add_rsp_imm32(state.asm, frame)
  for each reg in ["r15", "r14", "r13", "r12", "rdi", "rsi", "rbp", "rbx"]
    state.asm = a.pop_reg(state.asm, reg)
  end for
  state.asm = a.ret(state.asm)
  state.library_exports = state.library_exports + [[export_name, label, a.pos(state.asm) - start]]
  return state
end function

/// Append native ABI wrappers before normal managed function emission.
/// @param state Codegen state holding library_specs and the asm buffer.
function emit_runtime_exports(state)
  i = 0
  while i < len(state.library_specs)
    state = _emit_export(state, state.library_specs[i], i)
    i = i + 1
  end while
  state = boundary.emit_helpers(state)
  live_binding = scope.cg_resolve_binding(state, "__ml_lib_live")
  return boundary.emit_lifecycle(state, live_binding.label)
end function

// Both native ABIs leave these three registers volatile.
/// Select one of the three volatile expression-temporary registers.
/// @param depth Temporary nesting depth: zero, one, or two.
/// @internal
function _temporary(depth)
  if depth == 0 then return "rax" end if
  if depth == 1 then return "r10" end if
  return "r11"
end function

/// Emit an i64 library expression using the selected temporary register.
/// @param asm Assembler receiving the expression instructions.
/// @param expr Integer expression AST to lower.
/// @param params Ordered parameter names available to the expression.
/// @param arg_regs Argument-register sequence for the selected native ABI.
/// @param depth Current nesting depth in the three-register temporary pool.
/// @internal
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

/// Check the restricted required-i64 signature accepted by library exports.
/// @param fn Parsed function declaration to validate.
/// @internal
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

/// Validate library declarations and assemble a runtime-free shared image.
/// @param statements Parsed top-level declarations.
/// @param name Library filename recorded in its native image.
/// @param target Native target selecting Windows x64 or an ELF image.
/// @internal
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

/// Check that a nonempty library filename uses the supported ASCII characters.
/// @param name Output basename to validate.
/// @internal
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
/// Returns zero after writing the image, or two after reporting a validation or I/O failure.
/// @param input_path Source file containing the exported function declarations.
/// @param output_path Destination library filename and path.
/// @param target Native target selecting the PE DLL or ELF shared-image backend.
/// @param syntax Entry-file dialect override: auto, classic, or modern.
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
