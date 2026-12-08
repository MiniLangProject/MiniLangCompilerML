/* Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0. */

//! Deterministic direct Mach-O ARM64 PIE writer, including ad-hoc signing.
// No external assembler, linker, SDK, signing tool or crypto library is used.
// libSystem is the sole dependency recorded in generated executables.
// Format references (definitions only):
// https://github.com/apple-oss-distributions/xnu/blob/main/EXTERNAL_HEADERS/mach-o/loader.h
// https://github.com/apple-oss-distributions/xnu/blob/main/osfmk/kern/cs_blobs.h
// Keep layout and serialization byte-identical to MiniLangCompilerPy/mlc/macho.py.
package mlc.macho
import mlc.macho_sha256 as hash
import std.string as s

const IMAGE_BASE = 0x100000000
const SEGMENT_ALIGNMENT = 0x4000
const SIGNING_PAGE_SIZE = 0x1000
const SIGNING_IDENTIFIER = "minilang.macos-arm64\0"

/// Preferred addresses and file offsets before the loader applies ASLR.
struct MachOLayout
  image_base,
  text_offset,
  text_va,
  rodata_offset,
  rodata_va,
  text_segment_size,
  data_offset,
  data_va,
  got_offset,
  got_va,
  data_segment_size,
  linkedit_offset,
end struct

function _align(value, alignment)
  return (value + alignment - 1) & ~(alignment - 1)
end function

function _u32(value)
  output = bytes(4, 0)
  for i = 0 to 3
    output[i] = (value >> (i * 8)) & 255
  end for
  return output
end function

function _u64(value)
  output = bytes(8, 0)
  for i = 0 to 7
    output[i] = (value >> (i * 8)) & 255
  end for
  return output
end function

function _be32(value)
  output = bytes(4, 0)
  for i = 0 to 3
    output[3 - i] = (value >> (i * 8)) & 255
  end for
  return output
end function

function _be64(value)
  output = bytes(8, 0)
  for i = 0 to 7
    output[7 - i] = (value >> (i * 8)) & 255
  end for
  return output
end function

function _read32(source, at)
  return source[at] | (source[at + 1] << 8) | (source[at + 2] << 16) | (source[at + 3] << 24)
end function

function _read64(source, at)
  value = 0
  for i = 0 to 7
    value = value | (source[at + i] << (i * 8))
  end for
  return value
end function

function _write32(output, at, value)
  for i = 0 to 3
    output[at + i] = (value >> (i * 8)) & 255
  end for
end function

function _words(values)
  output = bytes(len(values) * 4, 0)
  if len(values) > 0 then
    for i = 0 to len(values) - 1
      _write32(output, i * 4, values[i])
    end for
  end if
  return output
end function

function _uleb(value)
  if value < 0 then return error(1, "ULEB128 requires a nonnegative value") end if
  output = bytes(0)
  while true
    part = value & 127
    value = value >> 7
    if value != 0 then part = part | 128 end if
    output = output + bytes([part])
    if value == 0 then return output end if
  end while
end function

function _pad(blob, alignment)
  return blob + bytes(_align(len(blob), alignment) - len(blob), 0)
end function

/// Compute deterministic preferred addresses; import i uses got_va + 8*i.
function plan_macho_arm64(text_size, rodata_size, data_size, import_count, image_base = IMAGE_BASE)
  sizes = [text_size, rodata_size, data_size, import_count]
  for i = 0 to 3
    if typeof(sizes[i]) != "int" or sizes[i] < 0 then
      return error(1, "Mach-O sizes and import count must be nonnegative integers")
    end if
    if sizes[i] > 0xFFFFFFFF then return error(1, "Mach-O sizes and import count exceed the 32-bit file-offset range") end if
  end for
  text_offset = SEGMENT_ALIGNMENT
  rodata_offset = _align(text_offset + text_size, 8)
  data_offset = _align(rodata_offset + rodata_size, SEGMENT_ALIGNMENT)
  got_offset = _align(data_offset + data_size, 8)
  last_byte = got_offset + 8 * import_count
  if last_byte < data_offset + 1 then last_byte = data_offset + 1 end if
  linkedit_offset = _align(last_byte, SEGMENT_ALIGNMENT)
  if linkedit_offset >= 0x100000000 then
    return error(1, "Mach-O image exceeds the supported 32-bit file-offset range")
  end if
  if image_base != 0 and image_base != IMAGE_BASE then return error(1, "unsupported Mach-O preferred image base") end if
  return MachOLayout(image_base, text_offset, image_base + text_offset,
    rodata_offset, image_base + rodata_offset, data_offset,
    data_offset, image_base + data_offset, got_offset, image_base + got_offset,
    linkedit_offset - data_offset, linkedit_offset)
end function

function _name(value)
  raw = bytes(value)
  return raw + bytes(16 - len(raw), 0)
end function

function _section(name, segment, va, size, offset, alignment, flags = 0, reserved1 = 0)
  return _name(name) + _name(segment) + _u64(va) + _u64(size) +
    _words([offset, alignment, 0, 0, flags, reserved1, 0, 0])
end function

function _segment(name, va, vmsize, offset, filesize, protection, sections)
  payload = bytes(0)
  if len(sections) > 0 then
    for i = 0 to len(sections) - 1
      payload = payload + sections[i]
    end for
  end if
  return _words([0x19, 72 + len(payload)]) + _name(name) + _u64(va) + _u64(vmsize) +
    _u64(offset) + _u64(filesize) + _words([protection, protection, len(sections), 0]) + payload
end function

function _string_command(kind, value, dylib = false)
  payload = bytes(value) + bytes(1, 0)
  prefix_size = 12
  if dylib then prefix_size = 24 end if
  size = _align(prefix_size + len(payload), 8)
  result = _words([kind, size, prefix_size])
  if dylib then result = result + _words([0, 0x10000, 0x10000]) end if
  return result + payload + bytes(size - len(result) - len(payload), 0)
end function

function _exports(entry_va)
  names = [bytes("_main\0"), bytes("_mh_execute_header\0")]
  addresses = [entry_va - IMAGE_BASE, 0]
  nodes = []
  for i = 0 to 1
    terminal = _uleb(0) + _uleb(addresses[i])
    nodes = nodes + [_uleb(len(terminal)) + terminal + bytes(1, 0)]
  end for
  root_size = 2 + len(names[0]) + 1 + len(names[1]) + 1
  while true
    root = bytes([0, 2]) + names[0] + _uleb(root_size) + names[1] + _uleb(root_size + len(nodes[0]))
    if len(root) == root_size then return root + nodes[0] + nodes[1] end if
    root_size = len(root)
  end while
end function

function _normalize_imports(imports)
  if typeof(imports) != "array" then return error(1, "Mach-O imports must be an array") end if
  result = []
  if len(imports) > 0 then
    for i = 0 to len(imports) - 1
      c_name = imports[i]
      if typeof(c_name) != "string" or len(c_name) == 0 or len(c_name) > 1024 then
        return error(1, "Mach-O imports must be nonempty C symbol names")
      end if
      raw = bytes(c_name)
      for j = 0 to len(raw) - 1
        if raw[j] <= 32 or raw[j] >= 127 then return error(1, "Mach-O import contains an invalid symbol character") end if
      end for
      if i > 0 then
        for j = 0 to i - 1
          if c_name == imports[j] then return error(1, "duplicate Mach-O import: " + c_name) end if
        end for
      end if
      // C '_exit' is Mach-O '__exit': never remove a source underscore.
      result = result + [bytes("_" + c_name)]
    end for
  end if
  return result
end function

function _patch_text(text, text_va, patches)
  output = bytes(len(text), 0)
  copyBytes(output, 0, text, 0, len(text))
  seen = bytes(len(text) div 4, 0)
  if typeof(patches) != "array" then return error(1, "ARM64 patches must be an array") end if
  if len(patches) > 0 then
    for i = 0 to len(patches) - 1
      patch = patches[i]
      if typeof(patch) != "array" or len(patch) != 3 then
        return error(1, "ARM64 patch must be [offset, kind, absolute_target_va]")
      end if
      offset = patch[0]
      kind = patch[1]
      target = patch[2]
      if typeof(offset) != "int" or offset < 0 or offset % 4 != 0 or offset + 4 > len(text) then
        return error(1, "ARM64 patch offset is invalid or unaligned")
      end if
      if seen[offset div 4] != 0 then return error(1, "ARM64 patch offset is repeated") end if
      seen[offset div 4] = 1
      if typeof(target) != "int" or target < 0 then return error(1, "ARM64 patch target must be an unsigned virtual address") end if
      instruction = _read32(output, offset)
      if kind == "adrp" then
        if (instruction & 0x9F000000) != 0x90000000 then return error(1, "adrp patch does not reference an ADRP instruction") end if
        pages = (target >> 12) - ((text_va + offset) >> 12)
        if pages < -1048576 or pages >= 1048576 then return error(1, "ARM64 ADRP target exceeds its signed 21-bit page range") end if
        encoded = pages & 0x1FFFFF
        instruction = (instruction & 0x9F00001F) | ((encoded & 3) << 29) | ((encoded >> 2) << 5)
      else if kind == "add_lo12" then
        if (instruction & 0xFFC00000) != 0x91000000 then return error(1, "add_lo12 patch requires an unshifted 64-bit ADD immediate") end if
        instruction = (instruction & 0xFFC003FF) | ((target & 0xFFF) << 10)
      else if kind == "ldr64_lo12" then
        if (instruction & 0xFFC00000) != 0xF9400000 or target % 8 != 0 then return error(1, "ldr64_lo12 requires a 64-bit LDR and an aligned target") end if
        instruction = (instruction & 0xFFC003FF) | (((target & 0xFFF) >> 3) << 10)
      else if kind == "b26" or kind == "bl26" then
        opcode = 0x14000000
        if kind == "bl26" then opcode = 0x94000000 end if
        if (instruction & 0xFC000000) != opcode then return error(1, "ARM64 branch patch does not match its branch opcode") end if
        delta = target - (text_va + offset)
        if delta % 4 != 0 or delta < -134217728 or delta >= 134217728 then return error(1, "ARM64 branch target is unaligned or outside its range") end if
        instruction = opcode | ((delta >> 2) & 0x3FFFFFF)
      else
        return error(1, "unsupported ARM64 patch kind: " + kind)
      end if
      _write32(output, offset, instruction)
    end for
  end if
  return output
end function

// Bottom-up merge sort: rebase order must not affect image bytes.
function _sort_offsets(values)
  count = len(values)
  result = array(count, 0)
  scratch = array(count, 0)
  if count > 0 then
    for i = 0 to count - 1
      result[i] = values[i]
    end for
  end if
  width = 1
  while width < count
    first = 0
    while first < count
      middle = first + width
      if middle > count then middle = count end if
      last = first + 2 * width
      if last > count then last = count end if
      left = first
      right = middle
      at = first
      while at < last
        take_left = false
        if right >= last then take_left = true end if
        if left < middle and right < last then take_left = result[left] <= result[right] end if
        if take_left then
          scratch[at] = result[left]
          left = left + 1
        else
          scratch[at] = result[right]
          right = right + 1
        end if
        at = at + 1
      end while
      first = last
    end while
    swap = result
    result = scratch
    scratch = swap
    width = width * 2
  end while
  return result
end function

function _signature_size(code_limit)
  hash_offset = _align(88 + len(bytes(SIGNING_IDENTIFIER)), 8)
  slots = (code_limit + SIGNING_PAGE_SIZE - 1) div SIGNING_PAGE_SIZE
  return _align(20 + hash_offset + slots * 32, 16)
end function

function _signature(image, code_limit, executable_size, executable = true)
  identifier = bytes(SIGNING_IDENTIFIER)
  hash_offset = _align(88 + len(identifier), 8)
  slots = (code_limit + SIGNING_PAGE_SIZE - 1) div SIGNING_PAGE_SIZE
  cd_size = hash_offset + slots * 32
  fields = [0xFADE0C02, cd_size, 0x20400, 0x20002, hash_offset, 88, 0, slots, code_limit]
  header = bytes(0)
  for i = 0 to len(fields) - 1
    header = header + _be32(fields[i])
  end for
  flags = 0
  if executable then flags = 1 end if
  header = header + bytes([32, 2, 0, 12]) + bytes(16, 0) +
    _be64(0) + _be64(0) + _be64(executable_size) + _be64(flags)
  directory = bytes(cd_size, 0)
  copyBytes(directory, 0, header, 0, len(header))
  copyBytes(directory, 88, identifier, 0, len(identifier))
  for i = 0 to slots - 1
    offset = i * SIGNING_PAGE_SIZE
    count = SIGNING_PAGE_SIZE
    if count > code_limit - offset then count = code_limit - offset end if
    digest = hash.sha256(image, offset, count)
    if typeof(digest) == "error" then return digest end if
    copyBytes(directory, hash_offset + i * 32, digest, 0, 32)
  end for
  result = _be32(0xFADE0CC0) + _be32(20 + cd_size) + _be32(1) + _be32(0) + _be32(20) + directory
  return result + bytes(_signature_size(code_limit) - len(result), 0)
end function

/// Emit one native ARM64 program. Imports are unprefixed C symbol names.
/// Patches are [text offset, kind, preferred VA]; data_rebases are aligned
/// offsets of absolute image pointers in data. Entry follows Darwin C main.
/// Returns bytes, or a structured error if any layout/fixup is invalid.
function build_macho_arm64(text, rodata, data, entry_offset, imports, code_patches = [], data_rebases = [], debug_sections = [], dylib_name = void, native_exports = [])
  if typeof(text) != "bytes" or typeof(rodata) != "bytes" or typeof(data) != "bytes" then
    return error(1, "Mach-O sections must be byte buffers")
  end if
  if len(text) == 0 or len(text) % 4 != 0 then return error(1, "ARM64 text must contain a whole number of instructions") end if
  if typeof(entry_offset) != "int" or entry_offset < 0 or entry_offset % 4 != 0 or entry_offset >= len(text) then
    return error(1, "Mach-O entry offset must identify an aligned text instruction")
  end if
  symbols = _normalize_imports(imports)
  if typeof(symbols) == "error" then return symbols end if
  is_dylib = typeof(dylib_name) != "void"
  image_base = IMAGE_BASE
  if is_dylib then image_base = 0 end if
  layout = plan_macho_arm64(len(text), len(rodata), len(data), len(symbols), image_base)
  if typeof(layout) == "error" then return layout end if
  text = _patch_text(text, layout.text_va, code_patches)
  if typeof(text) == "error" then return text end if
  debug_offset = layout.linkedit_offset
  debug_data = bytes(0)
  debug_headers = []
  for each section in debug_sections
    name = section[0]
    raw_name = bytes(name)
    if len(raw_name) < 7 or len(raw_name) > 15 or s.startsWith(name, ".debug_") == false then
      return error(1, "unsupported Mach-O DWARF section name")
    end if
    native_name = "__" + s.substr(name, 1, len(name) - 1)
    debug_data = _pad(debug_data, 8)
    position = debug_offset + len(debug_data)
    debug_headers = debug_headers + [_section(native_name, "__DWARF", image_base + position, len(section[1]), position, 3, 0x02000000)]
    debug_data = debug_data + section[1]
  end for
  if len(debug_headers) > 0 then layout.linkedit_offset = _align(debug_offset + len(debug_data), SEGMENT_ALIGNMENT) end if
  data_segment_index = 2
  if is_dylib then data_segment_index = 1 end if

  if typeof(data_rebases) != "array" then return error(1, "Mach-O data rebases must be an array") end if
  if len(data_rebases) > 0 then
    for i = 0 to len(data_rebases) - 1
      offset = data_rebases[i]
      if typeof(offset) != "int" or offset < 0 or offset % 8 != 0 or offset + 8 > len(data) then
        return error(1, "Mach-O data rebase must name an aligned data pointer")
      end if
    end for
  end if
  rebases = _sort_offsets(data_rebases)
  rebase = bytes(0)
  if len(rebases) > 0 then
    rebase = bytes([0x11])
    for i = 0 to len(rebases) - 1
      offset = rebases[i]
      if i > 0 and offset == rebases[i - 1] then return error(1, "duplicate Mach-O data rebase") end if
      // Preferred image addresses fit in 33 bits. Check the original high
      // bytes before decoding into MiniLang's tagged integer representation.
      expected_high = image_base >> 32
      if data[offset + 4] != expected_high or data[offset + 5] != 0 or data[offset + 6] != 0 or data[offset + 7] != 0 then
        return error(1, "Mach-O rebased pointer must point inside text or data")
      end if
      target = _read64(data, offset)
      if target < layout.image_base or target >= layout.image_base + layout.linkedit_offset then
        return error(1, "Mach-O rebased pointer must point inside text or data")
      end if
      rebase = rebase + bytes([0x20 | data_segment_index]) + _uleb(offset) + bytes([0x51])
    end for
    rebase = rebase + bytes(1, 0)
  end if
  bind = bytes(0)
  if len(symbols) > 0 then
    bind = bytes([0x11, 0x51])
    for i = 0 to len(symbols) - 1
      bind = bind + bytes([0x40]) + symbols[i] + bytes([0, 0x70 | data_segment_index]) +
        _uleb(layout.got_offset - layout.data_offset + i * 8) + bytes([0x90])
    end for
    bind = bind + bytes(1, 0)
  end if

  exports = bytes(0)
  if not is_dylib then exports = _exports(layout.text_va + entry_offset) end if
  strings = bytes(1, 0)
  nlists = bytes(0)
  def_names = [bytes("_main"), bytes("_mh_execute_header")]
  def_values = [layout.text_va + entry_offset, IMAGE_BASE]
  def_descs = [0, 0x10]
  if is_dylib then
    if typeof(dylib_name) != "string" or len(dylib_name) == 0 then return error(1, "Mach-O dylib install name must be nonempty") end if
    def_names = []
    def_values = []
    def_descs = []
    trie_exports = []
    seen = []
    for each exported in native_exports
      encoded = _normalize_imports([exported[0]])
      if typeof(encoded) == "error" then return encoded end if
      offset = exported[1]
      size = exported[2]
      if offset < 0 or offset % 4 != 0 or size <= 0 or offset + size > len(text) then return error(1, "invalid Mach-O library export") end if
      for each old_name in seen
        if old_name == exported[0] then return error(1, "duplicate Mach-O library export") end if
      end for
      seen = seen + [exported[0]]
      def_names = def_names + [encoded[0]]
      def_values = def_values + [layout.text_va + offset]
      def_descs = def_descs + [0]
      trie_exports = trie_exports + [[encoded[0], layout.text_va + offset - image_base]]
    end for
    if len(def_names) == 0 then return error(1, "Mach-O library requires native exports") end if
    exports = _export_trie(trie_exports)
    if typeof(exports) == "error" then return exports end if
  end if
  definition_count = len(def_names)
  for i = 0 to definition_count - 1
    nlists = nlists + _u32(len(strings)) + bytes([0x0F, 1, def_descs[i], 0]) + _u64(def_values[i])
    strings = strings + def_names[i] + bytes(1, 0)
  end for
  if len(symbols) > 0 then
    for i = 0 to len(symbols) - 1
      nlists = nlists + _u32(len(strings)) + bytes([1, 0, 0, 1]) + _u64(0)
      strings = strings + symbols[i] + bytes(1, 0)
    end for
  end if

  // dyld requires pointer alignment for every LINKEDIT bytecode blob.
  linkedit = _pad(rebase, 8)
  rebase_off = 0
  if len(rebase) > 0 then rebase_off = layout.linkedit_offset end if
  bind_off = 0
  if len(bind) > 0 then bind_off = layout.linkedit_offset + len(linkedit) end if
  linkedit = _pad(linkedit + bind, 8)
  export_off = layout.linkedit_offset + len(linkedit)
  linkedit = _pad(linkedit + exports, 8)
  symoff = layout.linkedit_offset + len(linkedit)
  linkedit = linkedit + nlists
  indirect_off = 0
  if len(symbols) > 0 then
    indirect_off = layout.linkedit_offset + len(linkedit)
    for i = 0 to len(symbols) - 1
      linkedit = linkedit + _u32(definition_count + i)
    end for
  end if
  stroff = layout.linkedit_offset + len(linkedit)
  linkedit = linkedit + strings
  signature_off = _align(layout.linkedit_offset + len(linkedit), 16)
  linkedit = linkedit + bytes(signature_off - layout.linkedit_offset - len(linkedit), 0)
  signature_size = _signature_size(signature_off)
  file_size = signature_off + signature_size
  if file_size >= 0x100000000 then return error(1, "signed Mach-O image exceeds the 32-bit file-offset range") end if
  linkedit_size = file_size - layout.linkedit_offset

  commands = [
    _segment("__PAGEZERO", 0, IMAGE_BASE, 0, 0, 0, []),
    _segment("__TEXT", image_base, layout.text_segment_size, 0, layout.text_segment_size, 5, [
      _section("__text", "__TEXT", layout.text_va, len(text), layout.text_offset, 2, 0x80000400),
      _section("__const", "__TEXT", layout.rodata_va, len(rodata), layout.rodata_offset, 3)]),
    _segment("__DATA", layout.data_va, layout.data_segment_size, layout.data_offset, layout.data_segment_size, 3, [
      _section("__data", "__DATA", layout.data_va, len(data), layout.data_offset, 3),
      _section("__got", "__DATA", layout.got_va, len(symbols) * 8, layout.got_offset, 3, 6)]),
    _segment("__LINKEDIT", image_base + layout.linkedit_offset, _align(linkedit_size, SEGMENT_ALIGNMENT),
      layout.linkedit_offset, linkedit_size, 1, []),
    _words([0x80000022, 48, rebase_off, len(rebase), bind_off, len(bind), 0, 0, 0, 0, export_off, len(exports)]),
    _words([2, 24, symoff, definition_count + len(symbols), stroff, len(strings)]),
    _words([0x0B, 80, 0, 0, 0, definition_count, definition_count, len(symbols), 0, 0, 0, 0, 0, 0, indirect_off, len(symbols), 0, 0, 0, 0]),
    _string_command(0x0E, "/usr/lib/dyld"),
    _string_command(0x0C, "/usr/lib/libSystem.B.dylib", true),
    _words([0x32, 24, 1, 0x000B0000, 0, 0]),
    _words([0x1B, 24]) + bytes(16, 0),
    _words([0x80000028, 24]) + _u64(layout.text_offset + entry_offset) + _u64(0),
    _words([0x1D, 16, signature_off, signature_size])
  ]
  adjusted = []
  for i = 0 to len(commands) - 1
    command = commands[i]
    kind = _read32(command, 0)
    if is_dylib and (i == 0 or kind == 0x0E or kind == 0x80000028) then continue end if
    if kind == 0x19 and i == 3 and len(debug_headers) > 0 then
      adjusted = adjusted + [_segment("__DWARF", image_base + debug_offset, layout.linkedit_offset - debug_offset,
        debug_offset, layout.linkedit_offset - debug_offset, 1, debug_headers)]
    end if
    if is_dylib and kind == 0x1D then adjusted = adjusted + [_string_command(0x0D, dylib_name, true)] end if
    adjusted = adjusted + [command]
  end for
  commands = adjusted
  load_commands = bytes(0)
  for i = 0 to len(commands) - 1
    load_commands = load_commands + commands[i]
  end for
  image_kind = 2
  image_flags = 0x0020008D
  if is_dylib then image_kind = 6; image_flags = 0x8D end if
  header = _words([0xFEEDFACF, 0x0100000C, 0, image_kind, len(commands), len(load_commands), image_flags, 0])
  if len(header) + len(load_commands) > layout.text_offset then return error(1, "Mach-O load commands do not fit the reserved header page") end if
  image = bytes(file_size, 0)
  copyBytes(image, 0, header, 0, len(header))
  copyBytes(image, 32, load_commands, 0, len(load_commands))
  copyBytes(image, layout.text_offset, text, 0, len(text))
  if len(rodata) > 0 then copyBytes(image, layout.rodata_offset, rodata, 0, len(rodata)) end if
  if len(data) > 0 then copyBytes(image, layout.data_offset, data, 0, len(data)) end if
  if len(debug_data) > 0 then copyBytes(image, debug_offset, debug_data, 0, len(debug_data)) end if
  copyBytes(image, layout.linkedit_offset, linkedit, 0, len(linkedit))
  // Content-derived UUIDv8: hash the unsigned image while its UUID is zero.
  identity = hash.sha256(image, 0, signature_off)
  if typeof(identity) == "error" then return identity end if
  identity[6] = (identity[6] & 15) | 0x80
  identity[8] = (identity[8] & 63) | 0x80
  uuid_offset = 32
  for each command in commands
    if _read32(command, 0) == 0x1B then uuid_offset = uuid_offset + 8; break end if
    uuid_offset = uuid_offset + len(command)
  end for
  copyBytes(image, uuid_offset, identity, 0, 16)
  signature = _signature(image, signature_off, layout.text_segment_size, not is_dylib)
  if typeof(signature) == "error" then return signature end if
  copyBytes(image, signature_off, signature, 0, len(signature))
  return image
end function

/// Encode a character trie with image-relative addresses, without a 255-export limit.
/// Child offsets are iterated until all ULEB128 lengths stabilize.
function _export_trie(exports)
  nodes = [[-1, [], [], 0]]
  for each exported in exports
    index = 0
    for each character in exported[0]
      node = nodes[index]
      child = -1
      if len(node[1]) > 0 then
        for i = 0 to len(node[1]) - 1
          if node[1][i] == character then child = node[2][i]; break end if
        end for
      end if
      if child < 0 then
        child = len(nodes)
        node[1] = node[1] + [character]
        node[2] = node[2] + [child]
        nodes = nodes + [[-1, [], [], 0]]
      end if
      index = child
    end for
    if nodes[index][0] != -1 then return error(1, "duplicate Mach-O export") end if
    nodes[index][0] = exported[1]
  end for
  for iteration = 0 to 31
    result = bytes(0)
    changed = false
    for each node in nodes
      offset = len(result)
      if node[3] != offset then changed = true end if
      node[3] = offset
      terminal = bytes(0)
      if node[0] >= 0 then terminal = _uleb(0) + _uleb(node[0]) end if
      result = result + _uleb(len(terminal)) + terminal + bytes([len(node[1])])
      if len(node[1]) > 0 then
        for i = 0 to len(node[1]) - 1
          result = result + bytes([node[1][i], 0]) + _uleb(nodes[node[2][i]][3])
        end for
      end if
    end for
    if changed == false then return result end if
  end for
  return error(1, "Mach-O export trie layout did not converge")
end function
