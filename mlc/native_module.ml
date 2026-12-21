// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
//! Versioned data-only module records appended to PE DLL and ELF shared images.
package mlc.native_module
import mlc.cache_codec as codec
import mlc.tools as t
import std.checksum.crc32 as crc32
import std.checksum.crc32c as crc32c
import std.io.file as fileio
import std.string as s
import std.reflect._module_image as module_image

const MAGIC = "MLNMIR01"
const VERSION = 1
const MAX_PAYLOAD = 67108864
const MAX_DEPTH = 128
const MAX_NODES = 2000000

/// Mutable bounded encoder budget, independent of the output allocation.
struct Limits
  remaining,
end struct

/// Use a distinct compiler diagnostic family for malformed module metadata.
/// @param message Diagnostic text embedded in the error value.
function _error(message)
  return error(1661, message)
end function

/// Target selection follows the produced program, not the compiler host OS.
/// @param module_name Dotted module identifier from the entry declarations.
/// @param target Compile target such as "windows-x64" or "linux-x64".
function import_candidates(module_name, target)
  if typeof(module_name) != "string" then return [] end if
  stem = s.replaceAll(module_name, ".", "/")
  if target == "windows-x64" then return [stem + ".dll"] end if
  if target == "linux-x64" then
    slash = s.lastIndexOf(stem, "/")
    parent = ""
    name = stem
    if slash >= 0 then
      parent = s.substr(stem, 0, slash + 1)
      name = s.substr(stem, slash + 1, len(stem) - slash - 1)
    end if
    return [stem + ".so", parent + "lib" + name + ".so"]
  end if
  return []
end function

/// Preserve cache_codec's wire while enforcing public depth and node limits.
/// @param writer Incremental codec writer being filled.
/// @param limits Mutable node budget shared by the whole encoding.
/// @param value Primitive value or array to encode.
/// @param depth Current nesting depth checked against MAX_DEPTH.
function _write_data(writer, limits, value, depth)
  if not writer.valid then return end if
  if depth > MAX_DEPTH or limits.remaining <= 0 then writer.valid = false; return end if
  limits.remaining = limits.remaining - 1
  kind = typeof(value)
  if kind == "array" then
    if len(value) > limits.remaining then writer.valid = false; return end if
    codec.appendNumber(writer, 6, 2)
    codec.appendNumber(writer, len(value), 4)
    for each child in value
      _write_data(writer, limits, child, depth + 1)
      if not writer.valid then return end if
    end for
    return
  end if
  if kind == "string" then
    if len(value) > MAX_PAYLOAD then writer.valid = false; return end if
    raw = bytes(value)
    if not module_image.valid_utf8(raw, 0, len(raw)) then writer.valid = false; return end if
  end if
  codec.write(writer, value)
end function

/// Encode only bounded portable primitive values; no executable serializer.
/// @param value Root data value to encode.
function encode_data(value)
  writer = codec.writer()
  _write_data(writer, Limits(MAX_NODES), value, 0)
  result = codec.finish(writer)
  if typeof(result) != "bytes" then return _error("MiniLang module data exceeds its limits or contains an unsupported value") end if
  return result
end function

/// Delegate wire decoding to the shared module-image decoder.
/// @param raw Encoded payload bytes.
function decode_data(raw)
  return module_image.decode_data(raw)
end function

/// Read the target identifier stored inside a module image header.
/// @param image Raw bytes of a PE DLL or ELF shared image.
function image_target(image)
  return module_image.image_target(image)
end function

/// Checksums detect corruption; this footer makes no authenticity claim.
/// @param payload Exact bytes covered by the footer checksums.
function _footer(payload)
  return bytes(MAGIC) + t.u32(VERSION) + t.u32(len(payload)) + t.u32(crc32.compute(payload)) + t.u32(crc32c.compute(payload))
end function

/// Append one module record without changing PE/ELF virtual addresses.
/// @param image Existing PE or ELF image bytes.
/// @param metadata Data-only metadata record to encode.
function append_module(image, metadata)
  target = try(image_target(image))
  if typeof(target) == "error" then return target end if
  payload = try(encode_data(metadata))
  if typeof(payload) == "error" then return payload end if
  return image + payload + _footer(payload)
end function

/// Read and validate the module record appended to a shared image on disk.
/// @param path Path of the PE DLL or ELF shared object.
/// @param target Optional expected target identifier used for validation.
function read_module(path, target = "")
  return module_image.read_module(path, target)
end function

/// Append metadata to a just-written native artifact without rereading it all.
/// @param file Open read/write handle of the artifact to extend.
/// @param payload Already encoded module record without footer.
function _append_file_open(file, payload)
  size = try(fileio.size(file))
  if typeof(size) == "error" then return size end if
  header = try(module_image.read_header(file, size))
  if typeof(header) == "error" then return header end if
  target = try(image_target(header))
  if typeof(target) == "error" then return target end if
  footer = _footer(payload)
  result = try(fileio.writeAt(file, size, payload, 0, len(payload)))
  if typeof(result) != "error" then result = try(fileio.writeAt(file, size + len(payload), footer, 0, len(footer))) end if
  if typeof(result) == "error" then
    ignored = try(fileio.truncate(file, size))
    return result
  end if
  return true
end function

/// Write a footer after validating all data; restore the old length on failure.
/// @param path Path of the native artifact to extend.
/// @param metadata Data-only metadata record to encode.
function append_file(path, metadata)
  payload = try(encode_data(metadata))
  if typeof(payload) == "error" then return payload end if
  file = try(fileio.openReadWrite(path, false))
  if typeof(file) == "error" then return file end if
  result = try(_append_file_open(file, payload))
  closed = try(fileio.close(file))
  if typeof(result) == "error" then return result end if
  if typeof(closed) == "error" then return closed end if
  return result
end function
