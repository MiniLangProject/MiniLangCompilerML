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

// Deterministic PE32+ layout, import table and executable writer.
//! Provides the mlc pe package.

package mlc.pe
import mlc.tools as t
import std.sort as sort

/// Track kernel32.
const KERNEL32 = "kernel32.dll"
/// Track msvcrt.
const MSVCRT = "msvcrt.dll"

/// Track image scn cnt code.
const IMAGE_SCN_CNT_CODE = 0x00000020
/// Track image scn cnt initialized data.
const IMAGE_SCN_CNT_INITIALIZED_DATA = 0x00000040
/// Track image scn cnt uninitialized data.
const IMAGE_SCN_CNT_UNINITIALIZED_DATA = 0x00000080

/// One fully laid-out PE section and its file/image coordinates.
struct PESection
  /// Name associated with `PESection`.
  name,
  /// Backing data owned by `PESection`.
  data,
  /// Characteristics associated with `PESection`.
  characteristics,
  /// Virt addr associated with `PESection`.
  virt_addr,
  /// Virt size associated with `PESection`.
  virt_size,
  /// Raw addr associated with `PESection`.
  raw_addr,
  /// Raw size associated with `PESection`.
  raw_size,
end struct

/// Mutable PE32+ image plan populated before final serialization.
struct PEBuilder
  /// Image base associated with `PEBuilder`.
  image_base,
  /// Section alignment associated with `PEBuilder`.
  section_alignment,
  /// File alignment associated with `PEBuilder`.
  file_alignment,
  /// Sections associated with `PEBuilder`.
  sections,
  /// Entry rva associated with `PEBuilder`.
  entry_rva,
  /// Import rva associated with `PEBuilder`.
  import_rva,
  /// Import size associated with `PEBuilder`.
  import_size,
  /// Subsystem associated with `PEBuilder`.
  subsystem,
  is_dll,
  export_rva,
  export_size,
  reloc_rva,
  reloc_size,
  debug_rva,
  debug_size,
end struct

/// Small name/value record used by deterministic lookup tables.
struct NamedInt
  /// Name associated with `NamedInt`.
  name,
  /// Value associated with `NamedInt`.
  value,
end struct

/// Imported DLL name and its ordered function list.
struct ImportDll
  /// Dll associated with `ImportDll`.
  dll,
  /// Funcs associated with `ImportDll`.
  funcs,
end struct

/// Resolved import-address-table RVA for one native symbol.
struct IatSymbol
  /// Dll associated with `IatSymbol`.
  dll,
  /// Func associated with `IatSymbol`.
  func,
  /// Rva associated with `IatSymbol`.
  rva,
end struct

/// Serialized import section plus directory and symbol metadata.
struct IdataResult
  /// Backing data owned by `IdataResult`.
  data,
  /// Import dir rva associated with `IdataResult`.
  import_dir_rva,
  /// Idata total size associated with `IdataResult`.
  idata_total_size,
  /// Iat symbols associated with `IdataResult`.
  iat_symbols,
end struct

/// Emit bytes from array in the Windows PE image.
/// @internal
function _bytes_from_array(arr)
  b = bytes(len(arr), 0)
  if len(arr) <= 0 then return b end if
  for i = 0 to len(arr) - 1
    b[i] = arr[i] & 0xFF
  end for
  return b
end function

/// Emit bytes pad to in the Windows PE image.
/// @internal
function _bytes_pad_to(b, size)
  if len(b) >= size then return b end if
  return b + bytes(size - len(b), 0)
end function

/// Emit bytes ljust in the Windows PE image.
/// @internal
function _bytes_ljust(b, size)
  return _bytes_pad_to(b, size)
end function

/// Emit bytes write at in the Windows PE image.
/// @internal
function _bytes_write_at(dst, offset, src)
  if len(src) <= 0 then return dst end if
  copyBytes(dst, offset, src, 0, len(src))
  return dst
end function

/// Emit named get in the Windows PE image.
/// @internal
function _named_get(arr, name, default_value)
  if typeof(arr) == "struct" then
    return t.fastmap_get(arr, name, default_value)
  end if
  if len(arr) <= 0 then return default_value end if
  for i = 0 to len(arr) - 1
    if arr[i].name == name then return arr[i].value end if
  end for
  return default_value
end function

/// Emit named set in the Windows PE image.
/// @internal
function _named_set(arr, name, value)
  mapv = arr
  if typeof(mapv) != "struct" then
    mapv = t.fastmap_new(64)
    if typeof(arr) == "array" and len(arr) > 0 then
      for i = 0 to len(arr) - 1
        it = arr[i]
        if typeof(it) == "struct" and typeof(it.name) == "string" then
          mapv = t.fastmap_set(mapv, it.name, it.value)
        end if
      end for
    end if
  end if
  return t.fastmap_set(mapv, name, value)
end function

/// Emit imports get funcs in the Windows PE image.
/// @internal
function _imports_get_funcs(imports, dll)
  if len(imports) <= 0 then return [] end if
  for i = 0 to len(imports) - 1
    if imports[i].dll == dll then
      return imports[i].funcs
    end if
  end for
  return []
end function

/// Emit section name bytes in the Windows PE image.
/// @internal
function _section_name_bytes(name)
  nm = bytes(name)
  if len(nm) >= 8 then
    return nm
  end if
  return _bytes_ljust(nm, 8)
end function

/// Emit next section raw addr in the Windows PE image.
/// @internal
function _next_section_raw_addr(pe)
  if len(pe.sections) <= 0 then
    return 0
  end if
  last = pe.sections[len(pe.sections) - 1]
  return last.raw_addr + last.raw_size
end function

/// Returns find section by name.
/// @internal
function _find_section_by_name(pe, name)
  if len(pe.sections) <= 0 then return 0 end if
  for i = 0 to len(pe.sections) - 1
    if pe.sections[i].name == name then
      return pe.sections[i]
    end if
  end for
  return 0
end function

/// Create a Windows x64 image plan with stable alignment defaults.
function newPEBuilder()
  return PEBuilder(
  0x140000000,
  0x1000,
  0x200,
  [],
  0,
  0,
  0,
  3,
  false,
  0, 0, 0, 0,
  0, 0
)
end function

/// Append one section; layout() assigns its addresses later.
/// @param pe Value supplied for `pe`.
/// @param name Name of the requested item.
/// @param data Data to process.
/// @param characteristics Value supplied for `characteristics`.
function add_section(pe, name, data, characteristics)
  sec = PESection(name, data, characteristics, 0, 0, 0, 0)
  pe.sections = pe.sections +[sec]
  return pe
end function

/// Assign deterministic virtual and file offsets to every section.
/// @param pe Value supplied for `pe`.
function layout(pe)
  dos_stub = 0x80
  pe_sig = 4
  coff = 20
  opt = 0xF0
  shdr = 40 * len(pe.sections)
  headers_size = t.align_up(dos_stub + pe_sig + coff + opt + shdr, pe.file_alignment)

  rva = t.align_up(headers_size, pe.section_alignment)
  raw = headers_size

  if len(pe.sections) > 0 then
    for i = 0 to len(pe.sections) - 1
      sec = pe.sections[i]
      sec.virt_addr = rva
      if sec.virt_size == 0 then
        sec.virt_size = len(sec.data)
      end if
      sec.raw_addr = raw
      sec.raw_size = t.align_up(len(sec.data), pe.file_alignment)
      pe.sections[i] = sec

      rva = t.align_up(rva + sec.virt_size, pe.section_alignment)
      raw = raw + sec.raw_size
    end for
  end if
  return pe
end function

/// Serialize headers and aligned section payloads into the final PE bytes.
/// @param pe Value supplied for `pe`.
function build(pe)
  pe = layout(pe)

  // COFF long section names let GDB find .debug_abbrev/.debug_frame.
  long_names = t.u32(0)
  section_names = []
  symbol_table_offset = 0
  for i = 0 to len(pe.sections) - 1
    sec = pe.sections[i]
    raw_end = sec.raw_addr + sec.raw_size
    if raw_end > symbol_table_offset then symbol_table_offset = raw_end end if
    if len(bytes(sec.name)) > 8 then
      section_names = section_names + [_section_name_bytes("/" + len(long_names))]
      long_names = long_names + bytes(sec.name) + bytes(1, 0)
    else
      section_names = section_names + [_section_name_bytes(sec.name)]
    end if
  end for
  if len(long_names) <= 4 then symbol_table_offset = 0 end if

  size_of_image = 0
  if len(pe.sections) > 0 then
    for i = 0 to len(pe.sections) - 1
      sec = pe.sections[i]
      end_rva = t.align_up(sec.virt_addr + sec.virt_size, pe.section_alignment)
      if end_rva > size_of_image then
        size_of_image = end_rva
      end if
    end for
  end if

  // DOS header
  dos = bytes("MZ")
  dos = dos + _bytes_from_array([0x90, 0x00, 0x03, 0x00, 0x00, 0x00, 0x04, 0x00, 0x00, 0x00, 0xFF, 0xFF, 0x00, 0x00])
  dos = dos + _bytes_from_array([0xB8, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x00, 0x40, 0x00, 0x00, 0x00])
  dos = _bytes_pad_to(dos, 0x3C)
  dos = dos + t.u32(0x80)
  dos = _bytes_pad_to(dos, 0x80)

  pehdr = bytes("PE\0\0")

  // COFF header
  machine = 0x8664
  num_sections = len(pe.sections)
  coffh = t.u16(machine)
  coffh = coffh + t.u16(num_sections)
  coffh = coffh + t.u32(0) + t.u32(symbol_table_offset) + t.u32(0)
  coffh = coffh + t.u16(0xF0)
  characteristics = 0x0022
  if pe.is_dll then characteristics = characteristics | 0x2000 end if
  coffh = coffh + t.u16(characteristics)

  // Optional header (PE32+)
  magic = 0x20B
  major_linker = 14
  minor_linker = 0

  size_code = 0
  size_init_data = 0
  size_uninit_data = 0
  if len(pe.sections) > 0 then
    for i = 0 to len(pe.sections) - 1
      sec = pe.sections[i]
      vs = t.align_up(sec.virt_size, pe.section_alignment)
      if (sec.characteristics & IMAGE_SCN_CNT_CODE) != 0 then
        size_code = size_code + vs
      end if
      if (sec.characteristics & IMAGE_SCN_CNT_INITIALIZED_DATA) != 0 then
        size_init_data = size_init_data + vs
      end if
      if (sec.characteristics & IMAGE_SCN_CNT_UNINITIALIZED_DATA) != 0 then
        size_uninit_data = size_uninit_data + vs
      end if
    end for
  end if

  addr_entry = pe.entry_rva
  base_of_code = 0
  tsec = _find_section_by_name(pe, ".text")
  if typeof(tsec) == "struct" then
    base_of_code = tsec.virt_addr
  end if

  size_headers = t.align_up(0x80 + 4 + 20 + 0xF0 + 40 * len(pe.sections), pe.file_alignment)
  subsystem = pe.subsystem
  if subsystem == 0 then subsystem = 3 end if
  dll_chars = 0x0100 | 0x8000
  if pe.reloc_size > 0 then dll_chars = dll_chars | 0x0040 end if

  opt = bytes(0)
  opt = opt + t.u16(magic)
  opt = opt + _bytes_from_array([major_linker & 0xFF, minor_linker & 0xFF])
  opt = opt + t.u32(size_code)
  opt = opt + t.u32(size_init_data)
  opt = opt + t.u32(size_uninit_data)
  opt = opt + t.u32(addr_entry)
  opt = opt + t.u32(base_of_code)
  opt = opt + t.u64(pe.image_base)
  opt = opt + t.u32(pe.section_alignment)
  opt = opt + t.u32(pe.file_alignment)
  opt = opt + t.u16(6) + t.u16(0) + t.u16(0) + t.u16(0) + t.u16(6) + t.u16(0)
  opt = opt + t.u32(0)
  opt = opt + t.u32(size_of_image)
  opt = opt + t.u32(size_headers)
  opt = opt + t.u32(0)
  opt = opt + t.u16(subsystem) + t.u16(dll_chars)
  opt = opt + t.u64(0x100000)
  opt = opt + t.u64(0x1000)
  opt = opt + t.u64(0x100000)
  opt = opt + t.u64(0x1000)
  opt = opt + t.u32(0)
  opt = opt + t.u32(16)

  for i = 0 to 15
    rva = 0
    sz = 0
    if i == 0 then
      rva = pe.export_rva
      sz = pe.export_size
    else if i == 1 then
      rva = pe.import_rva
      sz = pe.import_size
    else if i == 5 then
      rva = pe.reloc_rva
      sz = pe.reloc_size
    else if i == 6 then
      rva = pe.debug_rva
      sz = pe.debug_size
    end if
    opt = opt + t.u32(rva)
    opt = opt + t.u32(sz)
  end for

  if len(opt) != 0xF0 then
    return error(1, "Optional header size mismatch")
  end if

  // section headers
  sh = bytes(0)
  if len(pe.sections) > 0 then
    for i = 0 to len(pe.sections) - 1
      sec = pe.sections[i]
      sh = sh + section_names[i]
      sh = sh + t.u32(sec.virt_size)
      sh = sh + t.u32(sec.virt_addr)
      sh = sh + t.u32(sec.raw_size)
      sh = sh + t.u32(sec.raw_addr)
      sh = sh + t.u32(0) + t.u32(0)
      sh = sh + t.u16(0) + t.u16(0)
      sh = sh + t.u32(sec.characteristics)
    end for
  end if

  header = dos + pehdr + coffh + opt + sh

  total_size = size_headers
  if len(pe.sections) > 0 then
    for i = 0 to len(pe.sections) - 1
      sec = pe.sections[i]
      end_pos = sec.raw_addr + sec.raw_size
      if end_pos > total_size then total_size = end_pos end if
    end for
  end if

  image = bytes(total_size, 0)
  image = _bytes_write_at(image, 0, header)

  if len(pe.sections) > 0 then
    for i = 0 to len(pe.sections) - 1
      sec = pe.sections[i]
      if sec.raw_size <= 0 then continue end if
      image = _bytes_write_at(image, sec.raw_addr, sec.data)
    end for
  end if

  if symbol_table_offset > 0 then
    copyBytes(long_names, 0, t.u32(len(long_names)), 0, 4)
    image = image + long_names
  end if

  return image
end function

/// Build a deterministic .idata section and resolved IAT symbol table.
/// @param imports Value supplied for `imports`.
/// @param base_rva Value supplied for `base_rva`.
function build_idata(imports, base_rva)
  dlls_b = t.arr_chunk_new(32)
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      dlls_b = t.arr_chunk_push(dlls_b, imports[i].dll)
    end for
  end if
  dlls = t.arr_chunk_finish(dlls_b)

  desc_count = len(dlls)
  buf_p = t.byte_pages_new()
  buf_p = t.byte_pages_append(buf_p, bytes(20 *(desc_count + 1), 0))

  ilt_rva = t.fastmap_new(64)
  iat_rva = t.fastmap_new(64)
  dll_name_rva = t.fastmap_new(64)
  hn_rva = t.fastmap_new(256)
  iat_symbols_b = t.arr_chunk_new(64)

  // ILT
  if len(dlls) > 0 then
    for di = 0 to len(dlls) - 1
      dll = dlls[di]
      cur = base_rva + t.byte_pages_len(buf_p)
      ilt_rva = _named_set(ilt_rva, dll, cur)
      funcs = _imports_get_funcs(imports, dll)
      buf_p = t.byte_pages_append(buf_p, bytes(8 *(len(funcs) + 1), 0))
    end for
  end if

  // IAT
  if len(dlls) > 0 then
    for di = 0 to len(dlls) - 1
      dll = dlls[di]
      cur = base_rva + t.byte_pages_len(buf_p)
      iat_rva = _named_set(iat_rva, dll, cur)
      funcs = _imports_get_funcs(imports, dll)
      base_iat = cur
      if len(funcs) > 0 then
        for fi = 0 to len(funcs) - 1
          iat_symbols_b = t.arr_chunk_push(iat_symbols_b, IatSymbol(dll, funcs[fi], base_iat + fi * 8))
        end for
      end if
      buf_p = t.byte_pages_append(buf_p, bytes(8 *(len(funcs) + 1), 0))
    end for
  end if
  iat_symbols = t.arr_chunk_finish(iat_symbols_b)

  // DLL names
  if len(dlls) > 0 then
    for di = 0 to len(dlls) - 1
      dll = dlls[di]
      dll_name_rva = _named_set(dll_name_rva, dll, base_rva + t.byte_pages_len(buf_p))
      buf_p = t.byte_pages_append(buf_p, bytes(dll))
      buf_p = t.byte_pages_append(buf_p, bytes(1, 0))
    end for
  end if

  // Hint/Name entries
  if len(dlls) > 0 then
    for di = 0 to len(dlls) - 1
      dll = dlls[di]
      funcs = _imports_get_funcs(imports, dll)
      if len(funcs) > 0 then
        for fi = 0 to len(funcs) - 1
          fn = funcs[fi]
          key = dll +"|" + fn
          hn_rva = _named_set(hn_rva, key, base_rva + t.byte_pages_len(buf_p))
          buf_p = t.byte_pages_append(buf_p, t.u16(0))
          buf_p = t.byte_pages_append(buf_p, bytes(fn))
          buf_p = t.byte_pages_append(buf_p, bytes(1, 0))
          if (t.byte_pages_len(buf_p) % 2) == 1 then
            buf_p = t.byte_pages_append(buf_p, bytes(1, 0))
          end if
        end for
      end if
    end for
  end if

  // Patch ILT/IAT entries
  if len(dlls) > 0 then
    for di = 0 to len(dlls) - 1
      dll = dlls[di]
      funcs = _imports_get_funcs(imports, dll)
      ilt_start = _named_get(ilt_rva, dll, 0) - base_rva
      iat_start = _named_get(iat_rva, dll, 0) - base_rva
      if len(funcs) > 0 then
        for fi = 0 to len(funcs) - 1
          fn = funcs[fi]
          key = dll +"|" + fn
          entry = _named_get(hn_rva, key, 0)
          buf_p = t.byte_pages_write_at(buf_p, ilt_start + fi * 8, t.u64(entry))
          buf_p = t.byte_pages_write_at(buf_p, iat_start + fi * 8, t.u64(entry))
        end for
      end if
    end for
  end if

  // Import descriptors
  if len(dlls) > 0 then
    for di = 0 to len(dlls) - 1
      dll = dlls[di]
      d_off = di * 20
      orig_first_thunk = _named_get(ilt_rva, dll, 0)
      name_rva = _named_get(dll_name_rva, dll, 0)
      first_thunk = _named_get(iat_rva, dll, 0)
      desc = t.u32(orig_first_thunk)
      desc = desc + t.u32(0) + t.u32(0)
      desc = desc + t.u32(name_rva)
      desc = desc + t.u32(first_thunk)
      buf_p = t.byte_pages_write_at(buf_p, d_off, desc)
    end for
  end if

  buf = t.byte_pages_to_bytes(buf_p)
  import_dir_rva = base_rva
  return IdataResult(buf, import_dir_rva, len(buf), iat_symbols)
end function


/// Compare two export entries by their bytewise symbol-name ordering.
/// @param left Export entry whose first element contains its symbol name.
/// @param right Export entry to compare with the left entry.
/// @internal
function _export_name_before(left, right)
  return bytesCompare(bytes(left[0]), bytes(right[0])) < 0
end function

/// Serialize the PE export directory, address tables, ordinals, and name strings.
/// @param name DLL filename written to the export directory's name string.
/// @param exports Name-sorted entries containing symbol names and text-relative offsets.
/// @param text_rva Relative virtual address of the executable text section.
/// @param base_rva Relative virtual address of the export directory section.
/// @internal
function _exports(name, exports, text_rva, base_rva)
  count = len(exports)
  funcs = 40
  names = funcs + 4 * count
  ordinals = names + 4 * count
  strings_off = ordinals + 2 * count
  strings = bytes(name) + bytes(1, 0)
  func_table = bytes(0)
  name_table = bytes(0)
  ordinal_table = bytes(0)
  for i = 0 to count - 1
    func_table = func_table + t.u32(text_rva + exports[i][1])
    name_table = name_table + t.u32(base_rva + strings_off + len(strings))
    ordinal_table = ordinal_table + t.u16(i)
    strings = strings + bytes(exports[i][0]) + bytes(1, 0)
  end for
  directory = bytes(12, 0) + t.u32(base_rva + strings_off) + t.u32(1)
  directory = directory + t.u32(count) + t.u32(count)
  directory = directory + t.u32(base_rva + funcs) + t.u32(base_rva + names) + t.u32(base_rva + ordinals)
  return directory + func_table + name_table + ordinal_table + strings
end function

/// Build a relocatable PE DLL containing position-independent leaf functions.
/// @param text Position-independent machine-code bytes for the exported functions.
/// @param name DLL filename recorded in its export directory.
/// @param exports Entries containing each exported name and text-relative function offset.
function build_dll(text, name, exports)
  sorted_exports = sort.sortBy(exports, _export_name_before)
  pe = newPEBuilder()
  pe.is_dll = true
  pe.image_base = 0x180000000
  pe = add_section(pe, ".text", text, 0x60000020)
  pe = add_section(pe, ".edata", _exports(name, sorted_exports, 0, 0), 0x40000040)
  // ABSOLUTE-only relocation block for an image without absolute addresses.
  pe = add_section(pe, ".reloc", t.u32(0) + t.u32(12) + t.u32(0), 0x42000040)
  pe = layout(pe)
  code = _find_section_by_name(pe, ".text")
  edata = _find_section_by_name(pe, ".edata")
  reloc = _find_section_by_name(pe, ".reloc")
  edata.data = _exports(name, sorted_exports, code.virt_addr, edata.virt_addr)
  reloc.data = t.u32(code.virt_addr) + t.u32(12) + t.u32(0)
  pe.export_rva = edata.virt_addr
  pe.export_size = len(edata.data)
  pe.reloc_rva = reloc.virt_addr
  pe.reloc_size = len(reloc.data)
  return build(pe)
end function

/// Serialize named entry points for a full-runtime DLL.
/// @param name DLL basename recorded in the export directory.
/// @param exports Entries containing name, text-relative offset and code size.
/// @param text_rva RVA of the executable section.
/// @param base_rva RVA of the export directory.
function build_exports(name, exports, text_rva, base_rva)
  return _exports(name, sort.sortBy(exports, _export_name_before), text_rva, base_rva)
end function

/// Compare two absolute relocation RVAs.
/// @internal
function _relocation_before(left, right)
  return left < right
end function

/// Append the relocation directory after imports and optional exports.
/// @param pe PE image with its code and data RVAs already assigned.
/// @param relocations Absolute pointer RVAs in the final data sections.
function add_base_relocations(pe, relocations)
  blocks = try(build_base_relocations(relocations))
  if typeof(blocks) == "error" then return blocks end if
  pe = add_section(pe, ".reloc", blocks, 0x42000040)
  pe = layout(pe)
  pe.reloc_rva = pe.sections[len(pe.sections) - 1].virt_addr
  pe.reloc_size = len(blocks)
  return pe
end function

/// Serialize page-grouped DIR64 fixups for absolute pointers in EXEs and DLLs.
/// @param relocations RVAs of 64-bit pointers requiring loader rebasing.
function build_base_relocations(relocations)
  addresses = sort.sortBy(relocations, _relocation_before)
  if len(addresses) == 0 then return t.u32(0) + t.u32(12) + t.u32(0) end if
  blocks = bytes(0)
  index = 0
  previous = -1
  while index < len(addresses)
    page = addresses[index] & -4096
    entries = bytes(0)
    while index < len(addresses) and (addresses[index] & -4096) == page
      address = addresses[index]
      if address < 0 or address > 0xFFFFFFF8 then
        return error(1, "PE base relocation lies outside the image RVA range")
      end if
      if address != previous then entries = entries + t.u16(0xA000 | (address - page)) end if
      previous = address
      index = index + 1
    end while
    if len(entries) % 4 != 0 then entries = entries + t.u16(0) end if
    blocks = blocks + t.u32(page) + t.u32(8 + len(entries)) + entries
  end while
  return blocks
end function
