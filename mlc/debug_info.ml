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

//! Builds DWARF v2 source-line, function-range, and stack-frame sections from assembler records.
package mlc.debug_info
import mlc.tools as t
import std.string as s
import std.path as path

/// Encode an unsigned integer as unsigned LEB128 bytes.
/// @param value Unsigned integer to encode.
/// @internal
function _uleb(value)
  v = value
  result = bytes(0)
  while true
    b = v & 127
    v = v >> 7
    if v != 0 then b = b | 128 end if
    result = result + bytes([b])
    if v == 0 then return result end if
  end while
end function

/// Encode a signed integer as signed LEB128.
/// @param value Signed integer to encode.
/// @internal
function _sleb(value)
  v = value
  result = bytes(0)
  while true
    b = v & 127
    v = v >> 7
    done = (v == 0 and (b & 64) == 0) or (v == -1 and (b & 64) != 0)
    if done == false then b = b | 128 end if
    result = result + bytes([b])
    if done then return result end if
  end while
end function

/// Encode a string followed by its terminating zero byte.
/// @param value String stored in a DWARF record.
/// @internal
function _cstring(value)
  return bytes(value) + bytes(1, 0)
end function

/// Prefix a DWARF unit payload with its 32-bit byte length.
/// @param data Unit payload without the length prefix.
/// @internal
function _unit(data)
  return t.u32(len(data)) + data
end function

// Arrays avoid tying the debug format to codegen's internal AST structures.
// Row: [text offset, filename, line, function].
// Function: [name, first offset, end offset, filename, line, prologue end, frame size].
/// Resolve assembler debug labels to source-line and function-range records.
///
/// Returns a pair containing the source-line rows and function ranges.
/// Invalid ranges and repeated source-line offsets are omitted.
/// @param asm Assembler with finalized label positions and collected debug metadata.
function collect_records(asm)
  rows_b = t.arr_chunk_new(256)
  last_offset = -1
  raw_rows = t.arr_chunk_finish(asm.debug_locations)
  if len(raw_rows) > 0 then
    for i = 0 to len(raw_rows) - 1
      record = raw_rows[i]
      offset = t.fastmap_get(asm.label_pos_map, record[0], -1)
      if typeof(offset) != "int" or offset < 0 or offset >= asm.size or record[2] <= 0 then continue end if
      if offset == last_offset then continue end if
      file = s.replaceAll(record[1], "\\", "/")
      rows_b = t.arr_chunk_push(rows_b, [offset, file, record[2], record[3]])
      last_offset = offset
    end for
  end if
  functions_b = t.arr_chunk_new(64)
  raw_functions = t.arr_chunk_finish(asm.debug_functions)
  if len(raw_functions) > 0 then
    for i = 0 to len(raw_functions) - 1
      record = raw_functions[i]
      first = t.fastmap_get(asm.label_pos_map, record[0], -1)
      last = t.fastmap_get(asm.label_pos_map, record[1], -1)
      prologue = t.fastmap_get(asm.label_pos_map, record[5], -1)
      if typeof(first) != "int" or typeof(last) != "int" or typeof(prologue) != "int" then continue end if
      if first < 0 or last <= first or prologue < first or record[4] <= 0 then continue end if
      file = s.replaceAll(record[3], "\\", "/")
      functions_b = t.arr_chunk_push(functions_b, [record[2], first, last, file, record[4], prologue, record[6]])
    end for
  end if
  return [t.arr_chunk_finish(rows_b), t.arr_chunk_finish(functions_b)]
end function

/// Collect source filenames and their one-based DWARF file identifiers.
/// @param rows Resolved source-line records.
/// @param functions Resolved function-range records.
/// @internal
function _files(rows, functions)
  result = []
  indexes = t.fastmap_new(64)
  for i = 0 to len(rows) - 1
    file = rows[i][1]
    if t.fastmap_get(indexes, file, 0) == 0 then
      result = result + [file]
      indexes = t.fastmap_set(indexes, file, len(result))
    end if
  end for
  if len(functions) > 0 then
    for i = 0 to len(functions) - 1
      file = functions[i][3]
      if t.fastmap_get(indexes, file, 0) == 0 then
        result = result + [file]
        indexes = t.fastmap_set(indexes, file, len(result))
      end if
    end for
  end if
  return [result, indexes]
end function

/// Build the DWARF v2 line program for the recorded source locations.
/// @param rows Nonempty source-line records in emitted code order.
/// @param files Source filenames in line-table order.
/// @param file_ids Map from source filename to one-based file identifier.
/// @param text_address Virtual address of the first emitted code byte.
/// @param sequence_end Code offset at which the line sequence ends.
/// @internal
function _line_section(rows, files, file_ids, text_address, sequence_end)
  header = bytes([1, 1, 251, 14, 10, 0, 1, 1, 1, 1, 0, 0, 0, 1, 0])
  for i = 0 to len(files) - 1
    header = header + _cstring(files[i]) + bytes(3, 0)
  end for
  header = header + bytes(1, 0)

  program = t.byte_pages_new()
  program = t.byte_pages_append(program, bytes([0, 9, 2]) + t.u64(text_address + rows[0][0]))
  address = rows[0][0]
  line = 1
  file_id = 1
  for i = 0 to len(rows) - 1
    row = rows[i]
    if row[0] > address then
      program = t.byte_pages_append(program, bytes([2]) + _uleb(row[0] - address))
      address = row[0]
    end if
    next_file = t.fastmap_get(file_ids, row[1], 1)
    if next_file != file_id then
      program = t.byte_pages_append(program, bytes([4]) + _uleb(next_file))
      file_id = next_file
    end if
    if row[2] != line then
      program = t.byte_pages_append(program, bytes([3]) + _sleb(row[2] - line))
      line = row[2]
    end if
    program = t.byte_pages_append(program, bytes([1]))
  end for
  if sequence_end > address then program = t.byte_pages_append(program, bytes([2]) + _uleb(sequence_end - address)) end if
  program = t.byte_pages_append(program, bytes([0, 1, 1]))
  return _unit(t.u16(2) + t.u32(len(header)) + header + t.byte_pages_to_bytes(program))
end function

/// Encode the compilation-unit and subprogram abbreviation declarations.
/// @internal
function _abbrev_section()
  // CU: name, compilation directory, statement list, low/high PC, language.
  cu = bytes([1, 0x11, 1, 0x03, 0x08, 0x1b, 0x08, 0x10, 0x06,
              0x11, 0x01, 0x12, 0x01, 0x13, 0x05, 0, 0])
  // Subprogram: name, declaration file/line, low/high PC, external.
  fn = bytes([2, 0x2e, 0, 0x03, 0x08, 0x3a, 0x05, 0x3b, 0x06,
              0x11, 0x01, 0x12, 0x01, 0x3f, 0x0c, 0, 0, 0])
  return cu + fn
end function

/// Build the compilation unit and its function-range entries.
/// @param rows Nonempty source-line records providing the first code offset.
/// @param functions Resolved function names, ranges, and declaration locations.
/// @param files Source filenames; the first names the compilation unit.
/// @param file_ids Map from source filename to one-based file identifier.
/// @param text_address Virtual address of the first emitted code byte.
/// @param sequence_end Code offset at which the compilation unit ends.
/// @internal
function _info_section(rows, functions, files, file_ids, text_address, sequence_end)
  info = t.byte_pages_new()
  info = t.byte_pages_append(info, t.u16(2) + t.u32(0) + bytes([8, 1]))
  source = files[0]
  directory = s.replaceAll(path.directoryName(source), "\\", "/")
  if len(directory) == 2 and directory[1] == ":" then directory = directory + "/" end if
  info = t.byte_pages_append(info, _cstring(path.fileName(source)) + _cstring(directory))
  info = t.byte_pages_append(info, t.u32(0) + t.u64(text_address + rows[0][0]) + t.u64(text_address + sequence_end) + t.u16(2))
  if len(functions) > 0 then
    for i = 0 to len(functions) - 1
      fn = functions[i]
      data = bytes([2]) + _cstring(fn[0])
      data = data + t.u16(t.fastmap_get(file_ids, fn[3], 1)) + t.u32(fn[4])
      data = data + t.u64(text_address + fn[1]) + t.u64(text_address + fn[2]) + bytes([1])
      info = t.byte_pages_append(info, data)
    end for
  end if
  info = t.byte_pages_append(info, bytes(1, 0))
  return _unit(t.byte_pages_to_bytes(info))
end function

/// Build the .debug_frame section: one CIE plus an FDE for every function range.
/// @param functions Resolved function ranges with prologue ends and frame sizes.
/// @param text_address Virtual address of the first emitted code byte.
/// @internal
function _frame_section(functions, text_address, arm64 = false)
  return_register = 16
  if arm64 then return_register = 30 end if
  cie = t.u32(0xffffffff) + bytes([1, 0]) + _uleb(1) + _sleb(-8) + bytes([return_register])
  if arm64 then
    cie = cie + bytes([0x0c, 4, 8, 0x9e, 1, 0x14, 4, 0])
  else
    cie = cie + bytes([0x0c, 7, 8, 0x90, 1])
  end if
  while ((len(cie) + 4) & 3) != 0
    cie = cie + bytes(1, 0)
  end while
  frames = t.byte_pages_new()
  frames = t.byte_pages_append(frames, _unit(cie))
  if len(functions) > 0 then
    for i = 0 to len(functions) - 1
      fn = functions[i]
      if fn[6] < 0 then continue end if
      instructions = bytes([4]) + t.u32(fn[5] - fn[1]) + bytes([0x0e]) + _uleb(fn[6] + 48)
      if arm64 then instructions = instructions + bytes([0x83, 2, 0x8c, 3, 0x8d, 4, 0x8e, 5, 0x8f, 6]) end if
      fde = t.u32(0) + t.u64(text_address + fn[1]) + t.u64(fn[2] - fn[1]) + instructions
      while ((len(fde) + 4) & 3) != 0
        fde = fde + bytes(1, 0)
      end while
      frames = t.byte_pages_append(frames, _unit(fde))
    end for
  end if
  return t.byte_pages_to_bytes(frames)
end function

/// Return section pairs: [[name, bytes], ...].
/// @param asm Assembler with finalized labels and debug metadata.
/// @param text_address Virtual address corresponding to code offset zero.
/// @param records Pre-resolved records from collect_records, or void to resolve them from asm.
function build(asm, text_address, records = void)
  if typeof(records) == "void" then records = collect_records(asm) end if
  rows = records[0]
  functions = records[1]
  if len(rows) == 0 then return [] end if
  file_info = _files(rows, functions)
  files = file_info[0]
  file_ids = file_info[1]
  sequence_end = asm.size
  if len(functions) > 0 then
    sequence_end = functions[0][2]
    for each fn in functions
      if fn[2] > sequence_end then sequence_end = fn[2] end if
    end for
  end if
  if sequence_end <= rows[len(rows) - 1][0] then sequence_end = rows[len(rows) - 1][0] + 1 end if
  return [
    [".debug_abbrev", _abbrev_section()],
    [".debug_info", _info_section(rows, functions, files, file_ids, text_address, sequence_end)],
    [".debug_line", _line_section(rows, files, file_ids, text_address, sequence_end)],
    [".debug_frame", _frame_section(functions, text_address, asm.arch == "arm64")]
  ]
end function
