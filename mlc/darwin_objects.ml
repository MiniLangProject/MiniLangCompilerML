//! Relocatable ARM64 MLO sections and a native, host-independent Mach-O link.
// Uses the established MLO1/version-2 container. Architecture and runtime ABI
// are explicit; every A64 fixup retains its native kind and signed addend.
package mlc.darwin_objects
import mlc.asm as a
import mlc.arm64 as n
import mlc.data as d
import mlc.tools as t
import mlc.darwin_runtime as runtime
import std.string as s

struct LinkedState
  asm,
  rdata,
  data,
  bss,
end struct

struct LinkAccumulator
  state,
  known,
  text_patches,
  rdata_labels,
  rdata_patches,
  data_labels,
  data_patches,
  bss_labels,
end struct

function relocation_kind(kind, addend)
  return "arm64:" + kind + ":" + addend
end function

function parse_relocation(encoded)
  if typeof(encoded) != "string" then return error(1, "Invalid ARM64 MLO relocation kind") end if
  parts = s.split(encoded, ":")
  if len(parts) != 3 or parts[0] != "arm64" then return error(1, "Unknown ARM64 MLO relocation: " + encoded) end if
  kind = parts[1]
  if kind != "jump" and kind != "branch26" and kind != "branch19" and kind != "adr21" and
     kind != "page21" and kind != "pageoff12" and kind != "pageoff_load8" then
    return error(1, "Unknown ARM64 MLO relocation: " + encoded)
  end if
  digits = bytes(parts[2])
  if len(digits) == 0 then return error(1, "Missing ARM64 MLO addend") end if
  index = 0
  negative = digits[0] == 45
  if negative then index = 1 end if
  if index == len(digits) or (digits[index] == 48 and index + 1 < len(digits)) then return error(1, "Invalid ARM64 MLO addend") end if
  value = 0
  while index < len(digits)
    digit = digits[index] - 48
    if digit < 0 or digit > 9 then return error(1, "Invalid ARM64 MLO addend") end if
    if negative then
      if value < (-1152921504606846976 + digit) div 10 then return error(1, "ARM64 MLO addend outside range") end if
      value = value * 10 - digit
    else
      if value > (1152921504606846975 - digit) div 10 then return error(1, "ARM64 MLO addend outside range") end if
      value = value * 10 + digit
    end if
    index = index + 1
  end while
  return [kind, value]
end function

function _validate_header(obj)
  if typeof(obj) != "struct" then return error(1, "Invalid MiniLang object") end if
  if obj.kind != "macos-arm64:entry" and obj.kind != "macos-arm64:module" and obj.kind != "macos-arm64:support" then
    return error(1, "macOS linker requires macos-arm64 MLO objects")
  end if
  if typeof(obj.text) != "bytes" or typeof(obj.rdata) != "bytes" or typeof(obj.data) != "bytes" or
     typeof(obj.bss_size) != "int" or obj.bss_size < 0 or (len(obj.text) & 3) != 0 then
    return error(1, "Invalid macOS object section size or text alignment")
  end if
  expected = runtime.imports()
  matches = 0
  for each record in obj.imports
    if typeof(record) != "array" or len(record) != 2 then return error(1, "Invalid macOS object import metadata") end if
    if record[0] == "macos-arm64:libSystem" then
      matches = matches + 1
      if typeof(record[1]) != "array" or len(record[1]) != len(expected) then return error(1, "macOS MLO runtime import ABI does not match this compiler") end if
      for i = 0 to len(expected) - 1
        if record[1][i] != expected[i] then return error(1, "macOS MLO runtime import ABI does not match this compiler") end if
      end for
    end if
  end for
  if matches != 1 then return error(1, "macOS MLO runtime import ABI does not match this compiler") end if
  if obj.entry_label != "" then
    found = false
    for each label in obj.asm_labels
      if label.name == "_start" then found = true end if
    end for
    if obj.entry_label != "_start" or not found then return error(1, "Invalid macOS object entry point") end if
  end if
  return true
end function

function _add_label(link, section, name, offset, size, base)
  if typeof(name) != "string" or name == "" or t.fastmap_has(link.known, name) or s.startsWith(name, "__darwin_got_") then
    return error(1, "Duplicate or invalid macOS object symbol: " + name)
  end if
  if typeof(offset) != "int" or offset < 0 or offset > size then return error(1, "macOS object symbol outside section: " + name) end if
  link.known = t.fastmap_set(link.known, name, 1)
  position = base + offset
  if section == 0 then
    native = link.state.asm.native
    saved_size = native.size
    native.size = position
    n.mark(native, name)
    native.size = saved_size
    if native.error_message != "" then return error(1, native.error_message) end if
  else if section == 1 then
    link.rdata_labels = t.arr_chunk_push(link.rdata_labels, d.DataRangeLabel(name, position, 0))
  else if section == 2 then
    link.data_labels = t.arr_chunk_push(link.data_labels, d.DataLabel(name, position))
  else
    link.bss_labels = t.arr_chunk_push(link.bss_labels, d.DataLabel(name, position))
  end if
  return true
end function

function _target_name(link, target, object_index, text_base, text_size)
  if typeof(target) == "int" then
    if target < 0 or target > text_size then return error(1, "Local macOS relocation target outside object text") end if
    name = "__mlo_local_" + object_index + "_" + target
    if t.fastmap_has(link.known, name) == false then
      added = try(_add_label(link, 0, name, target, text_size, text_base))
      if typeof(added) == "error" then return added end if
    end if
    return name
  end if
  if typeof(target) != "string" or target == "" then return error(1, "Invalid macOS MLO relocation target") end if
  return target
end function

function _append_object(link, obj, object_index, offsets)
  sizes = [len(obj.text), len(obj.rdata), len(obj.data), obj.bss_size]
  groups = [obj.asm_labels, obj.rdata_labels, obj.data_labels, obj.bss_labels]
  for section = 0 to 3
    for each label in groups[section]
      added = try(_add_label(link, section, label.name, label.offset, sizes[section], offsets[section]))
      if typeof(added) == "error" then return added end if
    end for
  end for
  copyBytes(link.state.asm.native.buffer, offsets[0], obj.text, 0, sizes[0])
  copyBytes(link.state.rdata.data, offsets[1], obj.rdata, 0, sizes[1])
  copyBytes(link.state.data.data, offsets[2], obj.data, 0, sizes[2])
  occupied = t.fastmap_new(len(obj.asm_patches) * 2 + 16)
  for each patch in obj.asm_patches
    parsed = try(parse_relocation(patch.kind))
    if typeof(parsed) == "error" then return parsed end if
    width = 4
    if parsed[0] == "jump" then width = 12 end if
    offset = patch.offset
    if typeof(offset) != "int" or offset < 0 or (offset & 3) != 0 or offset + width > sizes[0] then
      return error(1, "ARM64 MLO relocation outside text or misaligned")
    end if
    site = offset
    while site < offset + width
      if t.fastmap_has(occupied, "" + site) then return error(1, "Overlapping ARM64 MLO relocation sites") end if
      occupied = t.fastmap_set(occupied, "" + site, 1)
      site = site + 4
    end while
    name = try(_target_name(link, patch.target, object_index, offsets[0], sizes[0]))
    if typeof(name) == "error" then return name end if
    link.text_patches = t.arr_chunk_push(link.text_patches, n.Arm64Fixup(offsets[0] + offset, parsed[0], name, parsed[1]))
  end for
  for section = 1 to 2
    patches = obj.rdata_patches
    if section == 2 then patches = obj.data_patches end if
    occupied = t.fastmap_new(len(patches) * 2 + 16)
    for each patch in patches
      offset = patch.offset
      if patch.kind != "abs64" or typeof(offset) != "int" or offset < 0 or (offset & 7) != 0 or offset + 8 > sizes[section] then
        return error(1, "Invalid macOS MLO absolute data relocation")
      end if
      if t.fastmap_has(occupied, "" + offset) then return error(1, "Duplicate macOS MLO data relocation site") end if
      occupied = t.fastmap_set(occupied, "" + offset, 1)
      name = try(_target_name(link, patch.target, object_index, offsets[0], sizes[0]))
      if typeof(name) == "error" then return name end if
      record = d.DataPatch(offsets[section] + offset, name, "abs64")
      if section == 1 then
        link.rdata_patches = t.arr_chunk_push(link.rdata_patches, record)
      else
        link.data_patches = t.arr_chunk_push(link.data_patches, record)
      end if
    end for
  end for
  return true
end function

/// Read each object at most twice. Only final section buffers and relocation
/// records survive each iteration, preserving bounded fragment ownership.
/// read_object is the existing validated MLO decoder supplied by the compiler.
function link_state(paths, read_object)
  if typeof(paths) != "array" or len(paths) == 0 then return error(1, "No macOS MiniLang objects to link") end if
  sizes = [0, 0, 0, 0]
  metadata = t.arr_chunk_new(64)
  entries = 0
  for each path in paths
    obj = try(read_object(path))
    if typeof(obj) == "error" then return obj end if
    valid = try(_validate_header(obj))
    if typeof(valid) == "error" then return valid end if
    if obj.entry_label != "" then entries = entries + 1 end if
    delta = [len(obj.text), len(obj.rdata), len(obj.data), obj.bss_size]
    metadata = t.arr_chunk_push(metadata, delta)
    for section = 0 to 3
      sizes[section] = sizes[section] + delta[section]
      if sizes[section] > 0xFFFFFFFF then return error(1, "macOS object stream exceeds 32-bit section size") end if
    end for
    obj = 0
  end for
  if entries != 1 then return error(1, "macOS MLO link requires exactly one entry object") end if
  metadata = t.arr_chunk_finish(metadata)
  state = LinkedState(a.new_arm64(), d.newRDataBuilder(), d.newDataBuilder(), d.newBssBuilder())
  state.asm.native.buffer = bytes(sizes[0], 0)
  state.asm.native.size = sizes[0]
  state.asm.size = sizes[0]
  state.rdata.data = bytes(sizes[1], 0)
  state.rdata.used = sizes[1]
  state.data.data = bytes(sizes[2], 0)
  state.data.used = sizes[2]
  state.bss.size = sizes[3]
  link = LinkAccumulator(state, t.fastmap_new(1024), t.arr_chunk_new(256),
    t.arr_chunk_new(256), t.arr_chunk_new(256), t.arr_chunk_new(256),
    t.arr_chunk_new(256), t.arr_chunk_new(256))
  offsets = [0, 0, 0, 0]
  for index = 0 to len(paths) - 1
    obj = try(read_object(paths[index]))
    if typeof(obj) == "error" then return obj end if
    valid = try(_validate_header(obj))
    if typeof(valid) == "error" then return valid end if
    delta = [len(obj.text), len(obj.rdata), len(obj.data), obj.bss_size]
    for section = 0 to 3
      if delta[section] != metadata[index][section] then return error(1, "MLO section sizes changed during linking") end if
    end for
    added = try(_append_object(link, obj, index, offsets))
    if typeof(added) == "error" then return added end if
    for section = 0 to 3 offsets[section] = offsets[section] + delta[section] end for
    obj = 0
  end for
  native = state.asm.native
  native.patches = t.arr_chunk_finish(link.text_patches)
  native.patch_count = len(native.patches)
  state.rdata.labels = link.rdata_labels
  state.rdata.patches = link.rdata_patches
  state.data.labels = link.data_labels
  state.data.patches = link.data_patches
  state.bss.labels = t.arr_chunk_finish(link.bss_labels)
  // The target encoder and Mach-O writer validate unknown symbols, branch
  // ranges, pointer-slot alignment and rebases before any output is published.
  return state
end function
