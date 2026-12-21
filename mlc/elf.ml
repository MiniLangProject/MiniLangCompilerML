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

// Deterministic fixed-address ELF64 image writer for Linux x86-64.
//! Provides the mlc elf package.

package mlc.elf
import mlc.tools as t
import std.string as s

/// Represents elflayout.
struct ELFLayout
  /// Base associated with `ELFLayout`.
  base,
  /// Text off associated with `ELFLayout`.
  text_off,
  /// Rdata off associated with `ELFLayout`.
  rdata_off,
  /// Data off associated with `ELFLayout`.
  data_off,
  /// Dynamic off associated with `ELFLayout`.
  dynamic_off,
  /// Bss off associated with `ELFLayout`.
  bss_off,
end struct

/// Represents dynamic blob.
struct DynamicBlob
  /// Backing data owned by `DynamicBlob`.
  data,
  /// Interp offset associated with `DynamicBlob`.
  interp_offset,
  /// Interp size associated with `DynamicBlob`.
  interp_size,
  /// Table offset associated with `DynamicBlob`.
  table_offset,
  /// Table size associated with `DynamicBlob`.
  table_size,
end struct

/// Represents string offset.
struct StringOffset
  /// Value associated with `StringOffset`.
  value,
  /// Offset associated with `StringOffset`.
  offset,
end struct

/// Lay out page-aligned load segments and keep the dynamic table adjacent to initialized data. Offsets are RVAs relative to the fixed image base.
/// @param text_size Value supplied for `text_size`.
/// @param rdata_size Value supplied for `rdata_size`.
/// @param data_size Value supplied for `data_size`.
/// @param dynamic_size Value supplied for `dynamic_size`.
/// @param target ELF platform, linux-x64 or minux-x64.
function plan_for_target(text_size, rdata_size, data_size, dynamic_size, target)
  text_off = 0x1000
  rdata_off = t.align_up(text_off + text_size, 0x1000)
  data_off = t.align_up(rdata_off + rdata_size, 0x1000)
  dynamic_off = t.align_up(data_off + data_size, 8)
  bss_off = t.align_up(dynamic_off + dynamic_size, 16)
  base = 0x400000
  if target == "minux-x64" then base = 0x100000000 end if
  return ELFLayout(base, text_off, rdata_off, data_off, dynamic_off, bss_off)
end function

/// Emit array has in the Linux ELF image.
/// @internal
function _array_has(values, wanted)
  if len(values) <= 0 then return false end if
  for i = 0 to len(values) - 1
    if values[i] == wanted then return true end if
  end for
  return false
end function

/// Resolve one already-interned dynamic string without allocating a map for the normally small Linux import surface.
/// @internal
function _string_offset(offsets, wanted)
  if len(offsets) <= 0 then return -1 end if
  for i = 0 to len(offsets) - 1
    if offsets[i].value == wanted then return offsets[i].offset end if
  end for
  return -1
end function

/// Extend a serialized metadata blob to the alignment required by ELF64 words.
/// @internal
function _pad_blob(blob, alignment)
  aligned = t.align_up(len(blob), alignment)
  if aligned > len(blob) then blob = blob + bytes(aligned - len(blob), 0) end if
  return blob
end function

// One SysV hash bucket forms a compact valid chain for every symbol.
/// @param symbol_count Number of dynamic symbols excluding the initial null symbol.
/// @internal
function _sysv_hash(symbol_count)
  first_symbol = 0
  if symbol_count > 0 then first_symbol = 1 end if
  table = t.u32(1) + t.u32(symbol_count + 1) + t.u32(first_symbol) + t.u32(0)
  i = 1
  while i <= symbol_count
    next_symbol = 0
    if i < symbol_count then next_symbol = i + 1 end if
    table = table + t.u32(next_symbol)
    i = i + 1
  end while
  return table
end function

/// Serialize PT_INTERP contents, SysV symbol/hash tables, RELA relocations and the DT_* vector as one deterministic data-segment blob. Import order remains significant because it is part of Python/self-hosted binary parity.
/// @internal
function _dynamic_blob(imports, image_base, data_off, blob_off, target, runpath = "")
  interp = bytes("/lib64/ld-linux-x86-64.so.2\0")
  if target == "minux-x64" then interp = bytes("/lib/ld-minux.so\0") end if
  blob = interp
  libraries = []
  symbols = []
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      item = imports[i]
      if _array_has(libraries, item.library) == false then libraries = libraries + [item.library] end if
      if _array_has(symbols, item.symbol_name) == false then symbols = symbols + [item.symbol_name] end if
    end for
  end if

  blob = _pad_blob(blob, 8)
  dynstr_off = len(blob)
  dynstr = bytes(1, 0)
  offsets = []
  combined = libraries + symbols
  if runpath != "" then combined = combined + [runpath] end if
  if len(combined) > 0 then
    for i = 0 to len(combined) - 1
      value = combined[i]
      if _string_offset(offsets, value) >= 0 then continue end if
      offsets = offsets + [StringOffset(value, len(dynstr))]
      dynstr = dynstr + bytes(value) + bytes(1, 0)
    end for
  end if
  blob = blob + dynstr

  blob = _pad_blob(blob, 8)
  dynsym_off = len(blob)
  blob = blob + bytes(24, 0)
  if len(symbols) > 0 then
    for i = 0 to len(symbols) - 1
      blob = blob + t.u32(_string_offset(offsets, symbols[i]))
      blob = blob + bytes([0x12, 0]) + t.u16(0) + t.u64(0) + t.u64(0)
    end for
  end if

  blob = _pad_blob(blob, 8)
  hash_off = len(blob)
  blob = blob + _sysv_hash(len(symbols))

  blob = _pad_blob(blob, 8)
  rela_off = len(blob)
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      item = imports[i]
      symbol_index = 0
      for si = 0 to len(symbols) - 1
        if symbols[si] == item.symbol_name then symbol_index = si + 1 end if
      end for
      relocation_offset = image_base + data_off + item.slot_offset
      relocation_info = (symbol_index << 32) | 6
      blob = blob + t.u64(relocation_offset) + t.u64(relocation_info) + t.u64(0)
    end for
  end if
  rela_size = len(imports) * 24

  blob = _pad_blob(blob, 8)
  table_off = len(blob)
  blob_addr = image_base + blob_off
  entry_count = 0
  if len(libraries) > 0 then
    for i = 0 to len(libraries) - 1
      blob = blob + t.u64(1) + t.u64(_string_offset(offsets, libraries[i]))
      entry_count = entry_count + 1
    end for
  end if
  if runpath != "" then
    blob = blob + t.u64(29) + t.u64(_string_offset(offsets, runpath))
    entry_count = entry_count + 1
  end if
  entries = [
    [4, blob_addr + hash_off], [5, blob_addr + dynstr_off], [6, blob_addr + dynsym_off],
    [10, len(dynstr)], [11, 24], [7, blob_addr + rela_off], [8, rela_size], [9, 24]
  ]
  entries = entries + [[0, 0]]
  for i = 0 to len(entries) - 1
    blob = blob + t.u64(entries[i][0]) + t.u64(entries[i][1])
    entry_count = entry_count + 1
  end for
  return DynamicBlob(blob, 0, len(interp), table_off, entry_count * 16)
end function

/// Measure the exact metadata payload with the same serializer used by build().
/// @param imports Value supplied for `imports`.
/// @param target ELF platform, linux-x64 or minux-x64.
/// @param runpath Optional DT_RUNPATH string measured for the target platform.
function dynamic_size_for_target(imports, target, runpath = "")
  if typeof(imports) != "array" or len(imports) <= 0 then return 0 end if
  return len(_dynamic_blob(imports, 0, 0, 0, target, runpath).data)
end function

/// Encode one ELF64 program header. File and virtual offsets intentionally use the same fixed-address layout so no section-header table is required.
/// @internal
function _ph(kind, flags, off, filesz, memsz, base, alignment)
  return t.u32(kind) + t.u32(flags) + t.u64(off) + t.u64(base + off) +
         t.u64(base + off) + t.u64(filesz) + t.u64(memsz) + t.u64(alignment)
end function

/// Assemble a minimal deterministic ET_EXEC image with RX text, read-only data, RW initialized/BSS storage and optional dynamic-loader metadata.
/// @param text Text to process.
/// @param rdata Value supplied for `rdata`.
/// @param data Data to process.
/// @param bss_size Value supplied for `bss_size`.
/// @param entry_offset Value supplied for `entry_offset`.
/// @param imports Value supplied for `imports`.
/// @param target ELF platform, linux-x64 or minux-x64.
/// @param runpath Optional DT_RUNPATH string embedded by the dynamic blob.
/// @param debug_sections Optional [name, bytes] DWARF sections appended after the loadable segments.
/// @param debug_functions Optional function symbols added to the appended symbol table.
function build_for_target(text, rdata, data, bss_size, entry_offset, imports, target, runpath = "", debug_sections = [], debug_functions = [])
  dyn_size = dynamic_size_for_target(imports, target, runpath)
  layout = plan_for_target(len(text), len(rdata), len(data), dyn_size, target)
  has_dynamic = dyn_size > 0
  dynamic = DynamicBlob(bytes(0), 0, 0, 0, 0)
  phnum = 4
  if has_dynamic then
    dynamic = _dynamic_blob(imports, layout.base, layout.data_off, layout.dynamic_off, target, runpath)
    phnum = 6
  end if

  ident = bytes([0x7F, 0x45, 0x4C, 0x46, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0])
  header = ident + t.u16(2) + t.u16(62) + t.u32(1)
  header = header + t.u64(layout.base + layout.text_off + entry_offset)
  header = header + t.u64(64) + t.u64(0) + t.u32(0)
  header = header + t.u16(64) + t.u16(56) + t.u16(phnum) + t.u16(0) + t.u16(0) + t.u16(0)
  data_filesz = layout.bss_off - layout.data_off
  if has_dynamic then
    header = header + _ph(3, 4, layout.dynamic_off + dynamic.interp_offset, dynamic.interp_size, dynamic.interp_size, layout.base, 1)
  end if
  header = header + _ph(1, 4, 0, layout.text_off, layout.text_off, layout.base, 0x1000)
  header = header + _ph(1, 5, layout.text_off, len(text), len(text), layout.base, 0x1000)
  header = header + _ph(1, 4, layout.rdata_off, len(rdata), len(rdata), layout.base, 0x1000)
  header = header + _ph(1, 6, layout.data_off, data_filesz, data_filesz + bss_size, layout.base, 0x1000)
  if has_dynamic then
    header = header + _ph(2, 6, layout.dynamic_off + dynamic.table_offset, dynamic.table_size, dynamic.table_size, layout.base, 8)
  end if
  if len(header) > layout.text_off then return error(1, "ELF headers overlap .text") end if

  image = bytes(layout.bss_off, 0)
  copyBytes(image, 0, header, 0, len(header))
  copyBytes(image, layout.text_off, text, 0, len(text))
  copyBytes(image, layout.rdata_off, rdata, 0, len(rdata))
  copyBytes(image, layout.data_off, data, 0, len(data))
  if has_dynamic then copyBytes(image, layout.dynamic_off, dynamic.data, 0, len(dynamic.data)) end if
  if len(debug_sections) > 0 then
    return _attach_debug(image, layout, dynamic, has_dynamic, len(text), len(rdata), len(data), bss_size, debug_sections, debug_functions)
  end if
  return image
end function

/// Lay out a Linux ELF image using the compatibility entry point.
/// @param text_size Length of executable text.
/// @param rdata_size Length of read-only data.
/// @param data_size Length of initialized writable data.
/// @param dynamic_size Length of dynamic-loader metadata.
function plan(text_size, rdata_size, data_size, dynamic_size)
  return plan_for_target(text_size, rdata_size, data_size, dynamic_size, "linux-x64")
end function
/// Measure dynamic-loader metadata for a Linux ELF image.
/// @param imports Native symbols to import.
function dynamic_size(imports)
  return dynamic_size_for_target(imports, "linux-x64")
end function
/// Assemble a Linux ELF image using the compatibility entry point.
/// @param text Executable text bytes.
/// @param rdata Read-only data bytes.
/// @param data Initialized writable data bytes.
/// @param bss_size Uninitialized storage length.
/// @param entry_offset Entry offset within text.
/// @param imports Native symbols to import.
function build(text, rdata, data, bss_size, entry_offset, imports)
  return build_for_target(text, rdata, data, bss_size, entry_offset, imports, "linux-x64")
end function

/// Serialize an ELF64 section header for an ordinary or debug-data section.
/// @param names Section-name string table searched for the section name.
/// @param name Section name whose offset is stored in the header.
/// @param kind ELF section-type value.
/// @param flags ELF section-flag bitmask.
/// @param address Virtual address of the section, or zero for non-loadable debug data.
/// @param offset File offset of the section payload.
/// @param size Payload size in bytes.
/// @param alignment Required section alignment in bytes.
/// @param link Section-header index linked to this section.
/// @param info Auxiliary section info, such as a hash-table bucket count.
/// @param entry_size Size of each entry for symbol or dynamic tables.
/// @internal
function _debug_section_header(names, name, kind, flags, address, offset, size, alignment = 1, link = 0, info = 0, entry_size = 0)
  return t.u32(s.indexOf(names, name + "\0", 0)) + t.u32(kind) + t.u64(flags) + t.u64(address) +
         t.u64(offset) + t.u64(size) + t.u32(link) + t.u32(info) +
         t.u64(alignment) + t.u64(entry_size)
end function

/// Add DWARF and function symbols after the loadable segments.
/// @param image Loadable ELF image without a section-header table.
/// @param layout Section layout produced by plan_for_target.
/// @param dynamic Serialized dynamic-loader metadata blob.
/// @param has_dynamic Whether the image carries a PT_DYNAMIC segment.
/// @param text_size Length of the executable text.
/// @param rdata_size Length of the read-only data.
/// @param data_size Length of the initialized writable data.
/// @param bss_size Length of the zero-initialized storage.
/// @param sections Extra debug sections as [name, bytes] pairs.
/// @param functions Function symbols with text offsets and sizes.
/// @internal
function _attach_debug(image, layout, dynamic, has_dynamic, text_size, rdata_size, data_size, bss_size, sections, functions)
  names = "\0.text\0.rdata\0.data\0.bss\0"
  count = 5 + len(sections) + 3
  if has_dynamic then
    names = names + ".dynamic\0"
    count = count + 1
  end if
  for each section in sections
    names = names + section[0] + "\0"
  end for
  names = names + ".symtab\0.strtab\0.shstrtab\0"

  symbols_builder = t.byte_pages_append(t.byte_pages_new(), bytes(24, 0))
  strings_builder = t.byte_pages_append(t.byte_pages_new(), bytes(1, 0))
  string_size = 1
  for each fn in functions
    name = bytes(fn[0] + "\0")
    symbols_builder = t.byte_pages_append(symbols_builder, t.u32(string_size) + bytes([0x12, 0]) + t.u16(1) +
                  t.u64(layout.base + layout.text_off + fn[1]) + t.u64(fn[2] - fn[1]))
    strings_builder = t.byte_pages_append(strings_builder, name)
    string_size = string_size + len(name)
  end for
  symbols = t.byte_pages_to_bytes(symbols_builder)
  strings = t.byte_pages_to_bytes(strings_builder)

  table = bytes(64, 0)
  table = table + _debug_section_header(names, ".text", 1, 6, layout.base + layout.text_off, layout.text_off, text_size)
  table = table + _debug_section_header(names, ".rdata", 1, 2, layout.base + layout.rdata_off, layout.rdata_off, rdata_size)
  table = table + _debug_section_header(names, ".data", 1, 3, layout.base + layout.data_off, layout.data_off, data_size)
  table = table + _debug_section_header(names, ".bss", 8, 3, layout.base + layout.bss_off, layout.bss_off, bss_size)
  if has_dynamic then
    dynamic_off = layout.dynamic_off + dynamic.table_offset
    table = table + _debug_section_header(names, ".dynamic", 6, 3, layout.base + dynamic_off, dynamic_off, dynamic.table_size, 8, 0, 0, 16)
  end if

  cursor = len(image)
  for each section in sections
    table = table + _debug_section_header(names, section[0], 1, 0, 0, cursor, len(section[1]))
    cursor = cursor + len(section[1])
  end for
  symbols_off = t.align_up(cursor, 8)
  strings_off = symbols_off + len(symbols)
  names_off = strings_off + len(strings)
  table = table + _debug_section_header(names, ".symtab", 2, 0, 0, symbols_off, len(symbols), 8, count - 2, 1, 24)
  table = table + _debug_section_header(names, ".strtab", 3, 0, 0, strings_off, len(strings))
  table = table + _debug_section_header(names, ".shstrtab", 3, 0, 0, names_off, len(names))

  table_off = t.align_up(names_off + len(names), 8)
  result = bytes(table_off + len(table), 0)
  copyBytes(result, 0, image, 0, len(image))
  cursor = len(image)
  for each section in sections
    copyBytes(result, cursor, section[1], 0, len(section[1]))
    cursor = cursor + len(section[1])
  end for
  copyBytes(result, symbols_off, symbols, 0, len(symbols))
  copyBytes(result, strings_off, strings, 0, len(strings))
  copyBytes(result, names_off, bytes(names), 0, len(names))
  copyBytes(result, table_off, table, 0, len(table))
  copyBytes(result, 40, t.u64(table_off), 0, 8)
  copyBytes(result, 58, t.u16(64) + t.u16(count) + t.u16(count - 1), 0, 6)
  return result
end function


/// Serialize one shared-object section header; the flags decide whether the address equals the file offset.
/// @param names Section-name string table searched for the section name.
/// @param name Section name whose offset is stored in the header.
/// @param kind ELF section-type value.
/// @param flags ELF section-flag bitmask.
/// @param off File offset of the section payload.
/// @param size Payload size in bytes.
/// @param alignment Required section alignment in bytes.
/// @param link Section-header index linked to this section.
/// @param info Auxiliary section info value.
/// @param entsize Size of each entry for symbol or dynamic tables.
/// @internal
function _shared_section(names, name, kind, flags, off, size, alignment, link, info, entsize)
  addr = 0
  if flags != 0 then addr = off end if
  return t.u32(s.indexOf(names, name + "\0", 0)) + t.u32(kind) + t.u64(flags) +
         t.u64(addr) + t.u64(off) + t.u64(size) + t.u32(link) + t.u32(info) +
         t.u64(alignment) + t.u64(entsize)
end function

/// Build a dependency-free SysV ELF64 shared object for Linux and MinUX.
/// @param text Position-independent machine-code bytes for the exported functions.
/// @param name Library filename stored as the shared object's SONAME.
/// @param exports Entries containing each symbol name, text-relative offset, and code size.
function build_shared_elf64(text, name, exports)
  page = 0x1000
  text_off = page
  strings_off = t.align_up(text_off + len(text), page)
  strings = bytes(1, 0) + bytes(name) + bytes(1, 0)
  symbols = bytes(24, 0)
  for i = 0 to len(exports) - 1
    export = exports[i]
    symbols = symbols + t.u32(len(strings)) + bytes([0x12, 0]) + t.u16(1)
    symbols = symbols + t.u64(text_off + export[1]) + t.u64(export[2])
    strings = strings + bytes(export[0]) + bytes(1, 0)
  end for
  symbols_off = t.align_up(strings_off + len(strings), 8)
  hash_table = _sysv_hash(len(exports))
  hash_off = symbols_off + len(symbols)
  dynamic_off = t.align_up(hash_off + len(hash_table), page)
  // HASH, STRTAB, SYMTAB, STRSZ, SYMENT, SONAME, NULL.
  tags = [[4, hash_off], [5, strings_off], [6, symbols_off], [10, len(strings)],
          [11, 24], [14, 1], [0, 0]]
  dynamic = bytes(0)
  for i = 0 to len(tags) - 1
    dynamic = dynamic + t.u64(tags[i][0]) + t.u64(tags[i][1])
  end for

  section_names = "\0.text\0.dynstr\0.dynsym\0.hash\0.dynamic\0.shstrtab\0"
  section_names_off = dynamic_off + len(dynamic)
  sections_off = t.align_up(section_names_off + len(section_names), 8)
  sections = bytes(64, 0)
  sections = sections + _shared_section(section_names, ".text", 1, 6, text_off, len(text), 1, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".dynstr", 3, 2, strings_off, len(strings), 1, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".dynsym", 11, 2, symbols_off, len(symbols), 8, 2, 1, 24)
  sections = sections + _shared_section(section_names, ".hash", 5, 2, hash_off, len(hash_table), 4, 3, 0, 4)
  sections = sections + _shared_section(section_names, ".dynamic", 6, 3, dynamic_off, len(dynamic), 8, 2, 0, 16)
  sections = sections + _shared_section(section_names, ".shstrtab", 3, 0, section_names_off, len(section_names), 1, 0, 0, 0)

  ident = bytes([0x7F, 0x45, 0x4C, 0x46, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0])
  header = ident + t.u16(3) + t.u16(62) + t.u32(1) + t.u64(0)
  header = header + t.u64(64) + t.u64(sections_off) + t.u32(0)
  header = header + t.u16(64) + t.u16(56) + t.u16(6) + t.u16(64) + t.u16(7) + t.u16(6)
  metadata_size = hash_off + len(hash_table) - strings_off
  header = header + _ph(1, 4, 0, page, page, 0, page)
  header = header + _ph(1, 5, text_off, len(text), len(text), 0, page)
  header = header + _ph(1, 4, strings_off, metadata_size, metadata_size, 0, page)
  header = header + _ph(1, 6, dynamic_off, len(dynamic), len(dynamic), 0, page)
  header = header + _ph(2, 6, dynamic_off, len(dynamic), len(dynamic), 0, 8)
  header = header + _ph(0x6474E551, 6, 0, 0, 0, 0, 16) // PT_GNU_STACK

  image = bytes(sections_off + len(sections), 0)
  copyBytes(image, 0, header, 0, len(header))
  copyBytes(image, text_off, text, 0, len(text))
  copyBytes(image, strings_off, strings, 0, len(strings))
  copyBytes(image, symbols_off, symbols, 0, len(symbols))
  copyBytes(image, hash_off, hash_table, 0, len(hash_table))
  copyBytes(image, dynamic_off, dynamic, 0, len(dynamic))
  copyBytes(image, section_names_off, bytes(section_names), 0, len(section_names))
  copyBytes(image, sections_off, sections, 0, len(sections))
  return image
end function

/// Loader metadata and its section offsets for a full-runtime shared object.
struct SharedDynamicBlob
  data,
  table_offset,
  table_size,
  strings_offset,
  strings_size,
  symbols_offset,
  symbols_size,
  hash_offset,
  hash_size,
  rela_offset,
  rela_size,
end struct

/// Plan a shared image with image-relative addresses and the normal section order.
/// @param text_size Size of executable code.
/// @param rdata_size Size of constants and constant pointer tables.
/// @param data_size Size of initialized writable data.
/// @param dynamic_size Size of loader metadata.
function plan_shared_elf64(text_size, rdata_size, data_size, dynamic_size)
  result = plan_for_target(text_size, rdata_size, data_size, dynamic_size, "linux-x64")
  result.base = 0
  return result
end function

/// Serialize shared-library exports, native imports and relative pointer fixups.
/// @internal
function _shared_dynamic_blob(name, exports, imports, relative_relocations, text_off, data_off, blob_off, init_offset, runpath = "")
  libraries = []
  imported_symbols = []
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      item = imports[i]
      if not _array_has(libraries, item.library) then libraries = libraries + [item.library] end if
      if not _array_has(imported_symbols, item.symbol_name) then imported_symbols = imported_symbols + [item.symbol_name] end if
    end for
  end if
  values = [name] + libraries
  if len(exports) > 0 then
    for i = 0 to len(exports) - 1 values = values + [exports[i][0]] end for
  end if
  values = values + imported_symbols
  if runpath != "" then values = values + [runpath] end if
  strings = bytes(1, 0)
  offsets = []
  for i = 0 to len(values) - 1
    value = values[i]
    if _string_offset(offsets, value) >= 0 then continue end if
    if s.indexOf(value, "\0", 0) >= 0 then return error(1, "ELF names cannot contain NUL") end if
    offsets = offsets + [StringOffset(value, len(strings))]
    strings = strings + bytes(value) + bytes(1, 0)
  end for
  blob = t.byte_pages_new()
  blob = t.byte_pages_append(blob, _pad_blob(strings, 8))
  symbols_off = t.byte_pages_len(blob)
  blob = t.byte_pages_append(blob, bytes(24, 0))
  if len(exports) > 0 then
    for i = 0 to len(exports) - 1
      item = exports[i]
      symbol_blob = t.u32(_string_offset(offsets, item[0])) + bytes([0x12, 0]) + t.u16(1)
      symbol_blob = symbol_blob + t.u64(text_off + item[1]) + t.u64(item[2])
      blob = t.byte_pages_append(blob, symbol_blob)
    end for
  end if
  if len(imported_symbols) > 0 then
    for i = 0 to len(imported_symbols) - 1
      symbol_blob = t.u32(_string_offset(offsets, imported_symbols[i])) + bytes([0x12, 0]) + t.u16(0)
      symbol_blob = symbol_blob + t.u64(0) + t.u64(0)
      blob = t.byte_pages_append(blob, symbol_blob)
    end for
  end if
  symbols_size = t.byte_pages_len(blob) - symbols_off
  hash_off = t.byte_pages_len(blob)
  hash_table = _sysv_hash(len(exports) + len(imported_symbols))
  blob = t.byte_pages_append(blob, hash_table)
  aligned = t.align_up(t.byte_pages_len(blob), 8)
  if aligned > t.byte_pages_len(blob) then blob = t.byte_pages_append(blob, bytes(aligned - t.byte_pages_len(blob), 0)) end if
  rela_off = t.byte_pages_len(blob)
  if len(relative_relocations) > 0 then
    for i = 0 to len(relative_relocations) - 1
      item = relative_relocations[i]
      blob = t.byte_pages_append(blob, t.u64(item[0]) + t.u64(8) + t.u64(item[1]))
    end for
  end if
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      item = imports[i]
      symbol_index = 0
      for si = 0 to len(imported_symbols) - 1
        if imported_symbols[si] == item.symbol_name then symbol_index = len(exports) + si + 1 end if
      end for
      blob = t.byte_pages_append(blob, t.u64(data_off + item.slot_offset) + t.u64((symbol_index << 32) | 6) + t.u64(0))
    end for
  end if
  rela_size = t.byte_pages_len(blob) - rela_off
  table_off = t.byte_pages_len(blob)
  tags = []
  if len(libraries) > 0 then
    for i = 0 to len(libraries) - 1 tags = tags + [[1, _string_offset(offsets, libraries[i])]] end for
  end if
  if runpath != "" then tags = tags + [[29, _string_offset(offsets, runpath)]] end if
  tags = tags + [[4, blob_off + hash_off], [5, blob_off], [6, blob_off + symbols_off],
                 [10, len(strings)], [11, 24], [14, _string_offset(offsets, name)],
                 [7, blob_off + rela_off], [8, rela_size], [9, 24]]
  if len(relative_relocations) > 0 then tags = tags + [[0x6FFFFFF9, len(relative_relocations)]] end if
  if init_offset >= 0 then tags = tags + [[12, text_off + init_offset]] end if
  tags = tags + [[0, 0]]
  for i = 0 to len(tags) - 1
    blob = t.byte_pages_append(blob, t.u64(tags[i][0]) + t.u64(tags[i][1]))
  end for
  return SharedDynamicBlob(t.byte_pages_to_bytes(blob), table_off, len(tags) * 16, 0,
                           len(strings), symbols_off, symbols_size, hash_off, len(hash_table), rela_off, rela_size)
end function

/// Measure loader metadata before section RVAs and pointer addends are known.
/// @param name Shared-object basename.
/// @param exports Export entries with name, text-relative offset and code size.
/// @param imports Dynamic imports using initialized-data pointer slots.
/// @param relative_count Number of absolute pointers in initialized data.
/// @param init_offset Optional no-argument native initializer, or -1.
/// @param runpath Optional DT_RUNPATH string included in the measured metadata.
function shared_dynamic_size(name, exports, imports, relative_count, init_offset = -1, runpath = "")
  if relative_count < 0 then return error(1, "negative ELF relative relocation count") end if
  result = _shared_dynamic_blob(name, exports, imports, [], 0, 0, 0, init_offset, runpath)
  if result is error then return result end if
  size = len(result.data) + relative_count * 24
  if relative_count > 0 then size = size + 16 end if
  return size
end function

/// Build an ET_DYN library with imports, exports, full runtime data and loader rebasing.
/// Executable code stays RX. Constants are RW only until PT_GNU_RELRO applies
/// after the loader has initialized absolute pointers; no text relocation is used.
/// @param text Position-independent executable code.
/// @param rdata Constants and constant pointer tables.
/// @param data Initialized writable storage.
/// @param bss_size Zero-initialized storage size.
/// @param name Shared-object basename.
/// @param exports Entries containing name, text-relative offset and size.
/// @param imports Native imports with initialized-data slot offsets.
/// @param relative_relocations Pairs of pointer RVA and target RVA.
/// @param init_offset Optional native initializer offset, or -1.
/// @param runpath Optional DT_RUNPATH string recorded in the dynamic section.
function build_runtime_shared_elf64(text, rdata, data, bss_size, name, exports, imports, relative_relocations, init_offset = -1, runpath = "")
  dyn_size = shared_dynamic_size(name, exports, imports, len(relative_relocations), init_offset, runpath)
  if dyn_size is error then return dyn_size end if
  layout = plan_shared_elf64(len(text), len(rdata), len(data), dyn_size)
  dynamic = _shared_dynamic_blob(name, exports, imports, relative_relocations,
                                 layout.text_off, layout.data_off, layout.dynamic_off, init_offset, runpath)
  if dynamic is error then return dynamic end if
  if len(relative_relocations) > 0 then
    for i = 0 to len(relative_relocations) - 1
      offset = relative_relocations[i][0]
      in_rdata = offset >= layout.rdata_off and offset <= layout.rdata_off + len(rdata) - 8
      in_data = offset >= layout.data_off and offset <= layout.data_off + len(data) - 8
      if not (in_rdata or in_data) then return error(1, "ELF relative relocation must reference an initialized data pointer") end if
    end for
  end if
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      if imports[i].slot_offset < 0 or imports[i].slot_offset > len(data) - 8 then
        return error(1, "ELF import slot lies outside initialized data")
      end if
    end for
  end if
  if len(exports) > 0 then
    for i = 0 to len(exports) - 1
      item = exports[i]
      if item[1] < 0 or item[2] < 0 or item[1] + item[2] > len(text) then
        return error(1, "ELF export lies outside executable text")
      end if
    end for
  end if
  if init_offset >= len(text) then return error(1, "ELF initializer lies outside executable text") end if

  data_filesz = layout.bss_off - layout.data_off
  segments = [[1, 4, 0, layout.text_off, layout.text_off, 0x1000],
              [1, 5, layout.text_off, len(text), len(text), 0x1000]]
  if len(rdata) > 0 then segments = segments + [[1, 6, layout.rdata_off, len(rdata), len(rdata), 0x1000]] end if
  segments = segments + [[1, 6, layout.data_off, data_filesz, data_filesz + bss_size, 0x1000],
                         [2, 6, layout.dynamic_off + dynamic.table_offset, dynamic.table_size, dynamic.table_size, 8],
                         [0x6474E551, 6, 0, 0, 0, 16]]
  if len(rdata) > 0 then
    relro_size = layout.data_off - layout.rdata_off
    segments = segments + [[0x6474E552, 4, layout.rdata_off, relro_size, relro_size, 1]]
  end if
  section_names = "\0.text\0.rdata\0.data\0.bss\0.dynstr\0.dynsym\0.hash\0.rela.dyn\0.dynamic\0.shstrtab\0"
  section_names_off = layout.bss_off
  sections_off = t.align_up(section_names_off + len(bytes(section_names)), 8)
  sections = bytes(64, 0)
  sections = sections + _shared_section(section_names, ".text", 1, 6, layout.text_off, len(text), 16, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".rdata", 1, 2, layout.rdata_off, len(rdata), 8, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".data", 1, 3, layout.data_off, len(data), 8, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".bss", 8, 3, layout.bss_off, bss_size, 16, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".dynstr", 3, 2, layout.dynamic_off, dynamic.strings_size, 1, 0, 0, 0)
  sections = sections + _shared_section(section_names, ".dynsym", 11, 2, layout.dynamic_off + dynamic.symbols_offset, dynamic.symbols_size, 8, 5, 1, 24)
  sections = sections + _shared_section(section_names, ".hash", 5, 2, layout.dynamic_off + dynamic.hash_offset, dynamic.hash_size, 4, 6, 0, 4)
  sections = sections + _shared_section(section_names, ".rela.dyn", 4, 2, layout.dynamic_off + dynamic.rela_offset, dynamic.rela_size, 8, 6, 0, 24)
  sections = sections + _shared_section(section_names, ".dynamic", 6, 3, layout.dynamic_off + dynamic.table_offset, dynamic.table_size, 8, 5, 0, 16)
  sections = sections + _shared_section(section_names, ".shstrtab", 3, 0, section_names_off, len(bytes(section_names)), 1, 0, 0, 0)

  ident = bytes([0x7F, 0x45, 0x4C, 0x46, 2, 1, 1, 0, 0, 0, 0, 0, 0, 0, 0, 0])
  header = ident + t.u16(3) + t.u16(62) + t.u32(1) + t.u64(0) + t.u64(64) + t.u64(sections_off) + t.u32(0)
  header = header + t.u16(64) + t.u16(56) + t.u16(len(segments)) + t.u16(64) + t.u16(11) + t.u16(10)
  for i = 0 to len(segments) - 1
    item = segments[i]
    header = header + _ph(item[0], item[1], item[2], item[3], item[4], 0, item[5])
  end for
  if len(header) > layout.text_off then return error(1, "ELF headers overlap .text") end if
  image = bytes(sections_off + len(sections), 0)
  copyBytes(image, 0, header, 0, len(header))
  copyBytes(image, layout.text_off, text, 0, len(text))
  copyBytes(image, layout.rdata_off, rdata, 0, len(rdata))
  copyBytes(image, layout.data_off, data, 0, len(data))
  copyBytes(image, layout.dynamic_off, dynamic.data, 0, len(dynamic.data))
  copyBytes(image, section_names_off, bytes(section_names), 0, len(bytes(section_names)))
  copyBytes(image, sections_off, sections, 0, len(sections))
  return image
end function
