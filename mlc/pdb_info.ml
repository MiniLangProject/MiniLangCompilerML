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

//! Builds native COFF/CodeView companions and matching Windows PDB references.
package mlc.pdb_info
import mlc.tools as t
import mlc.debug_info as debug_info
import std.fs as fs
import std.path as path
import std.process as process
import std.string as s

/// Round a byte count up to the next four-byte boundary.
/// @param value Unaligned byte count or offset.
/// @internal
function _pad4(value)
  return t.align_up(value, 4)
end function

/// Encode a CodeView string with a terminating zero byte.
/// @param value String to encode.
/// @internal
function _cstr(value)
  return bytes(value) + bytes(1, 0)
end function

/// Create a padded CodeView symbol record with a 16-bit length prefix.
/// @param kind CodeView symbol-record kind.
/// @param payload Record data after the kind field.
/// @internal
function _record(kind, payload)
  body = t.u16(kind) + payload
  while ((len(body) + 2) & 3) != 0
    body = body + bytes(1, 0)
  end while
  if len(body) > 65535 then return error(1, "CodeView symbol record is too large") end if
  return t.u16(len(body)) + body
end function

/// Append a padded CodeView subsection to a byte-page builder.
/// @param data Byte-page builder receiving the subsection.
/// @param kind CodeView subsection kind.
/// @param payload Subsection bytes without its header.
/// @internal
function _subsection(data, kind, payload)
  data = t.byte_pages_append(data, t.u32(kind) + t.u32(len(payload)) + payload)
  while (t.byte_pages_len(data) & 3) != 0
    data = t.byte_pages_append(data, bytes(1, 0))
  end while
  return data
end function

// Returns [CodeView bytes, COFF relocations, COFF symbols].
/// Build CodeView bytes and their COFF relocation and symbol records.
/// @param asm Assembler with finalized code labels and source debug records.
/// @internal
function _codeview(asm)
  records = debug_info.collect_records(asm)
  rows = records[0]
  functions = records[1]
  files = []
  file_ids = t.fastmap_new(64)
  if len(rows) > 0 then
    for i = 0 to len(rows) - 1
      file = rows[i][1]
      if t.fastmap_get(file_ids, file, -1) < 0 then
        file_ids = t.fastmap_set(file_ids, file, len(files) * 8)
        files = files + [file]
      end if
    end for
  end if
  if len(functions) > 0 then
    for i = 0 to len(functions) - 1
      file = functions[i][3]
      if t.fastmap_get(file_ids, file, -1) < 0 then
        file_ids = t.fastmap_set(file_ids, file, len(files) * 8)
        files = files + [file]
      end if
    end for
  end if

  data = t.byte_pages_new()
  data = t.byte_pages_append(data, t.u32(4)) // CV_SIGNATURE_C13
  obj = _record(0x1101, t.u32(0) + _cstr("minilang-debug.obj"))
  compile3 = _record(0x113c, t.u32(0) + t.u16(0xd0) + bytes(16, 0) + _cstr("MiniLang"))
  data = _subsection(data, 0xf1, obj + compile3)
  reloc_b = t.arr_chunk_new(256)
  symbols_b = t.arr_chunk_new(64)
  symbols_b = t.arr_chunk_push(symbols_b, ["mlstart", 0])
  row_cursor = 0

  if len(functions) > 0 then
  for fi = 0 to len(functions) - 1
    fn = functions[fi]
    name = fn[0]
    first = fn[1]
    last = fn[2]
    size = last - first
    symbol_id = fi + 1
    symbols_b = t.arr_chunk_push(symbols_b, [name, first])
    proc = t.u32(0) + t.u32(0) + t.u32(0) + t.u32(size) + t.u32(0) + t.u32(size) + t.u32(0)
    proc = proc + t.u32(0) + t.u16(0) + bytes([0]) + _cstr(name)
    proc_record = _record(0x1110, proc)
    if typeof(proc_record) == "error" then return proc_record end if
    base = t.byte_pages_len(data) + 8
    data = _subsection(data, 0xf1, proc_record + _record(6, bytes(0)))
    reloc_b = t.arr_chunk_push(reloc_b, [base + 32, symbol_id, 0x000b])
    reloc_b = t.arr_chunk_push(reloc_b, [base + 36, symbol_id, 0x000a])

    while row_cursor < len(rows) and rows[row_cursor][0] < first
      row_cursor = row_cursor + 1
    end while
    lines_data = t.byte_pages_new()
    lines_data = t.byte_pages_append(lines_data, t.u32(0) + t.u16(0) + t.u16(0) + t.u32(size))
    scan = row_cursor
    if scan >= len(rows) or rows[scan][0] >= last then
      lines_data = t.byte_pages_append(lines_data, t.u32(t.fastmap_get(file_ids, fn[3], 0)) + t.u32(1) + t.u32(20))
      lines_data = t.byte_pages_append(lines_data, t.u32(0) + t.u32(0x80000000 | (fn[4] & 0x00ffffff)))
    else
      while scan < len(rows) and rows[scan][0] < last
        file = rows[scan][1]
        block_end = scan + 1
        while block_end < len(rows) and rows[block_end][0] < last and rows[block_end][1] == file
          block_end = block_end + 1
        end while
        count = block_end - scan
        lines_data = t.byte_pages_append(lines_data, t.u32(t.fastmap_get(file_ids, file, 0)) + t.u32(count) + t.u32(12 + count * 8))
        for li = scan to block_end - 1
          row = rows[li]
          lines_data = t.byte_pages_append(lines_data, t.u32(row[0] - first) + t.u32(0x80000000 | (row[2] & 0x00ffffff)))
        end for
        scan = block_end
      end while
    end if
    row_cursor = scan
    base = t.byte_pages_len(data) + 8
    data = _subsection(data, 0xf2, t.byte_pages_to_bytes(lines_data))
    reloc_b = t.arr_chunk_push(reloc_b, [base, symbol_id, 0x000b])
    reloc_b = t.arr_chunk_push(reloc_b, [base + 4, symbol_id, 0x000a])
  end for
  end if

  checksums = t.byte_pages_new()
  strings = t.byte_pages_new()
  strings = t.byte_pages_append(strings, bytes(1, 0))
  if len(files) > 0 then
    for i = 0 to len(files) - 1
      checksums = t.byte_pages_append(checksums, t.u32(t.byte_pages_len(strings)) + bytes(4, 0))
      strings = t.byte_pages_append(strings, _cstr(s.replaceAll(files[i], "/", "\\")))
    end for
  end if
  data = _subsection(data, 0xf4, t.byte_pages_to_bytes(checksums))
  data = _subsection(data, 0xf3, t.byte_pages_to_bytes(strings))
  return [t.byte_pages_to_bytes(data), t.arr_chunk_finish(reloc_b), t.arr_chunk_finish(symbols_b)]
end function

/// Encode a COFF section-table entry for companion-object data.
/// @param name Exactly eight encoded section-name bytes.
/// @param size Number of raw section bytes.
/// @param data_at File offset of the raw section data.
/// @param reloc_at File offset of the section relocation table.
/// @param reloc_count Number of section relocation records.
/// @param characteristics COFF section characteristic flags.
/// @internal
function _coff_section(name, size, data_at, reloc_at, reloc_count, characteristics)
  return bytes(name) + t.u32(0) + t.u32(0) + t.u32(size) + t.u32(data_at) +
         t.u32(reloc_at) + t.u32(0) + t.u16(reloc_count) + t.u16(0) + t.u32(characteristics)
end function

/// Build the AMD64 COFF object containing code and CodeView data.
/// @param text Emitted native machine-code bytes.
/// @param cv Encoded CodeView debug subsection bytes.
/// @param relocations CodeView relocation tuples: offset, symbol index, and relocation type.
/// @param symbols Native symbol tuples containing name and code offset.
/// @internal
function _coff_object(text, cv, relocations, symbols)
  if len(relocations) > 65535 then return error(1, "too many CodeView relocations") end if
  text_at = 100
  cv_at = _pad4(text_at + len(text))
  reloc_at = _pad4(cv_at + len(cv))
  sym_at = reloc_at + len(relocations) * 10
  strings = t.byte_pages_new()
  strings = t.byte_pages_append(strings, t.u32(0))
  symbol_data = t.byte_pages_new()
  for i = 0 to len(symbols) - 1
    name = bytes(symbols[i][0])
    name_field = bytes(8, 0)
    if len(name) <= 8 then
      copyBytes(name_field, 0, name, 0, len(name))
    else
      name_field = t.u32(0) + t.u32(t.byte_pages_len(strings))
      strings = t.byte_pages_append(strings, name + bytes(1, 0))
    end if
    symbol_data = t.byte_pages_append(symbol_data, name_field + t.u32(symbols[i][1]) + t.u16(1) + t.u16(0) + bytes([2, 0]))
  end for
  string_data = t.byte_pages_to_bytes(strings)
  copyBytes(string_data, 0, t.u32(len(string_data)), 0, 4)
  sym_data = t.byte_pages_to_bytes(symbol_data)
  result = bytes(sym_at + len(sym_data) + len(string_data), 0)
  coff = t.u16(0x8664) + t.u16(2) + t.u32(0) + t.u32(sym_at) + t.u32(len(symbols)) + t.u16(0) + t.u16(0)
  sec_text = _coff_section(".text\0\0\0", len(text), text_at, 0, 0, 0x60000020)
  sec_cv = _coff_section(".debug$S", len(cv), cv_at, reloc_at, len(relocations), 0x42000040)
  copyBytes(result, 0, coff + sec_text + sec_cv, 0, 100)
  copyBytes(result, text_at, text, 0, len(text))
  copyBytes(result, cv_at, cv, 0, len(cv))
  if len(relocations) > 0 then
    for i = 0 to len(relocations) - 1
      rel = relocations[i]
      entry = t.u32(rel[0]) + t.u32(rel[1]) + t.u16(rel[2])
      copyBytes(result, reloc_at + i * 10, entry, 0, 10)
    end for
  end if
  copyBytes(result, sym_at, sym_data, 0, len(sym_data))
  copyBytes(result, sym_at + len(sym_data), string_data, 0, len(string_data))
  return result
end function

/// Read a little-endian 16-bit value, or return -1 for an invalid range.
/// @param data Input byte buffer.
/// @param at Byte offset of the value.
/// @internal
function _u16_at(data, at)
  if at < 0 or at + 2 > len(data) then return -1 end if
  return data[at] | (data[at + 1] << 8)
end function

/// Read a little-endian 32-bit value, or return -1 for an invalid range.
/// @param data Input byte buffer.
/// @param at Byte offset of the value.
/// @internal
function _u32_at(data, at)
  if at < 0 or at + 4 > len(data) then return -1 end if
  return data[at] | (data[at + 1] << 8) | (data[at + 2] << 16) | (data[at + 3] << 24)
end function

/// Validate the companion code section and extract its CodeView RSDS record.
/// @param image Linked PE companion image.
/// @param text Machine-code bytes that the companion must preserve.
/// @param expected_rva Required relative virtual address of the companion code section.
/// @internal
function _companion_rsds(image, text, expected_rva)
  pe_at = _u32_at(image, 0x3c)
  if pe_at < 0 or pe_at + 24 > len(image) or slice(image, pe_at, 4) != bytes("PE\0\0") then return error(1, "PDB companion is not PE") end if
  section_count = _u16_at(image, pe_at + 6)
  opt_size = _u16_at(image, pe_at + 20)
  opt_at = pe_at + 24
  sections_at = opt_at + opt_size
  text_ok = false
  debug_rva = _u32_at(image, opt_at + 112 + 6 * 8)
  debug_size = _u32_at(image, opt_at + 112 + 6 * 8 + 4)
  directory_at = -1
  for i = 0 to section_count - 1
    at = sections_at + i * 40
    if at + 40 > len(image) then return error(1, "invalid PDB companion sections") end if
    name = slice(image, at, 8)
    rva = _u32_at(image, at + 12)
    size = _u32_at(image, at + 16)
    raw_at = _u32_at(image, at + 20)
    if slice(name, 0, 5) == bytes(".text") then
      if rva != expected_rva or raw_at + len(text) > len(image) then return error(1, "PDB companion text layout differs") end if
      if slice(image, raw_at, len(text)) != text then return error(1, "PDB companion text bytes differ") end if
      text_ok = true
    end if
    if debug_rva >= rva and debug_rva < rva + size then directory_at = raw_at + debug_rva - rva end if
  end for
  if text_ok == false or directory_at < 0 then return error(1, "PDB companion has no matching debug directory") end if
  for i = 0 to (debug_size / 28) - 1
    at = directory_at + i * 28
    kind = _u32_at(image, at + 12)
    data_size = _u32_at(image, at + 16)
    data_at = _u32_at(image, at + 24)
    if kind == 2 and data_at >= 0 and data_at + data_size <= len(image) and slice(image, data_at, 4) == bytes("RSDS") then
      return slice(image, data_at, data_size)
    end if
  end for
  return error(1, "PDB companion has no CodeView signature")
end function

/// Locate MSVC link.exe through overrides, installed toolsets, or PATH.
/// @internal
function _find_linker()
  link_override = process.environment("MLC_LINK_EXE")
  if typeof(link_override) == "string" and fs.isFile(link_override) then return link_override end if
  tools_dir = process.environment("VCToolsInstallDir")
  if typeof(tools_dir) == "string" then
    candidate = path.join(tools_dir, "bin/Hostx64/x64/link.exe")
    if fs.isFile(candidate) then return candidate end if
  end if
  program_files = process.environment("ProgramFiles")
  if typeof(program_files) == "string" then
    for each version in ["18", "2022", "2019"]
      for each edition in ["Community", "Professional", "Enterprise", "BuildTools"]
        root = path.join(program_files, "Microsoft Visual Studio/" + version + "/" + edition + "/VC/Tools/MSVC")
        if fs.isDir(root) == false then continue end if
        versions = fs.listDir(root)
        if typeof(versions) != "array" then continue end if
        for i = 0 to len(versions) - 1
          candidate = path.join(root, versions[i] + "/bin/Hostx64/x64/link.exe")
          if fs.isFile(candidate) then return candidate end if
        end for
      end for
    end for
  end if
  path_env = process.environment("PATH")
  if typeof(path_env) == "string" then
    directories = s.split(path_env, ";")
    for i = 0 to len(directories) - 1
      candidate = path.join(directories[i], "link.exe")
      if fs.isFile(candidate) then return candidate end if
    end for
  end if
  return ""
end function

/// Write the matching PDB and return RSDS bytes for the real PE debug directory.
/// Returns the RSDS record with the requested PDB reference, or an error value.
/// @param asm Assembler containing finalized source and function debug records.
/// @param text Exact machine-code bytes included in the companion image.
/// @param output_exe Output executable path used to derive PDB and temporary filenames.
/// @param text_rva Required relative virtual address of the code section.
/// @param reference_path PDB path stored in the RSDS record; an empty string uses the generated PDB path.
/// @param runner Callback invoked with the linker path and argument array, returning its exit code.
function build(asm, text, output_exe, text_rva, reference_path, runner)
  linker = _find_linker()
  if linker == "" then return error(1, "MSVC x64 link.exe is required for --pdb") end if
  cv = _codeview(asm)
  if typeof(cv) == "error" then return cv end if
  obj = _coff_object(text, cv[0], cv[1], cv[2])
  if typeof(obj) == "error" then return obj end if
  pdb_path = path.changeExtension(output_exe, ".pdb")
  obj_path = output_exe + ".pdb-companion.obj"
  companion_exe = output_exe + ".pdb-companion.exe"
  written = fs.writeAllBytes(obj_path, obj)
  if typeof(written) == "error" then return error(1, "cannot write PDB companion object") end if
  args = ["/NOLOGO", "/NODEFAULTLIB", "/DEBUG:FULL", "/INCREMENTAL:NO",
          "/OPT:NOREF", "/OPT:NOICF", "/FIXED", "/DYNAMICBASE:NO",
          "/BASE:0x140000000", "/ENTRY:mlstart", "/SUBSYSTEM:CONSOLE", "/MACHINE:X64",
          "/OUT:" + companion_exe, "/PDB:" + pdb_path, obj_path]
  rc = runner(linker, args)
  if rc != 0 then
    fs.delete(obj_path)
    fs.delete(companion_exe)
    return error(1, "PDB companion link failed (exit " + rc + ")")
  end if
  companion = fs.readAllBytes(companion_exe)
  fs.delete(obj_path)
  fs.delete(companion_exe)
  if typeof(companion) == "error" then return error(1, "cannot read PDB companion image") end if
  rsds = _companion_rsds(companion, text, text_rva)
  if typeof(rsds) == "error" then return rsds end if
  reference = reference_path
  if reference == "" then reference = pdb_path end if
  if path.isAbsolute(reference) == false then reference = path.join(process.currentDirectory(), reference) end if
  return slice(rsds, 0, 24) + _cstr(reference)
end function
