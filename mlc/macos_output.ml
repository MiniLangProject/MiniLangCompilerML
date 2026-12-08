//! Portable app bundles, final A64 listings and image-label diagnostics.
package mlc.macos_output
import mlc.macho as macho
import mlc.data as d
import mlc.project as project
import std.fs as fs
import std.path as path
import std.string as s
import std.string_builder as sb

function _xml(value)
  value = s.replaceAll(value, "&", "&amp;")
  value = s.replaceAll(value, "<", "&lt;")
  value = s.replaceAll(value, ">", "&gt;")
  value = s.replaceAll(value, "\"", "&quot;")
  return s.replaceAll(value, "'", "&apos;")
end function

/// Return the executable path, preparing a conventional .app when requested.
function bundle_executable(output)
  if s.endsWith(s.toLowerAscii(output), ".app") == false then return output end if
  filename = path.fileName(output)
  name = s.substr(filename, 0, len(filename) - 4)
  if len(name) == 0 then return error(1, "macOS app name must be nonempty") end if
  identifier = "org.minilang."
  for each character in bytes(name)
    if character < 32 then return error(1, "macOS app name must contain no control characters") end if
    if (character >= 65 and character <= 90) or (character >= 97 and character <= 122) or
       (character >= 48 and character <= 57) or character == 45 or character == 46 then
      identifier = identifier + decode(bytes([character]))
    else
      identifier = identifier + "-"
    end if
  end for
  contents = fs.joinPath(output, "Contents")
  executable_dir = fs.joinPath(contents, "MacOS")
  for each directory in [output, contents, executable_dir, fs.joinPath(contents, "Resources")]
    if project._ensure_dir(directory) == false then return error(1, "cannot create macOS app directory: " + directory) end if
  end for
  pairs = [["CFBundleDevelopmentRegion", "en"], ["CFBundleExecutable", name],
    ["CFBundleIdentifier", identifier], ["CFBundleInfoDictionaryVersion", "6.0"],
    ["CFBundleName", name], ["CFBundlePackageType", "APPL"],
    ["CFBundleShortVersionString", "1.0"], ["CFBundleVersion", "1"],
    ["LSMinimumSystemVersion", "11.0"], ["NSPrincipalClass", "NSApplication"]]
  text = "<?xml version=\"1.0\" encoding=\"UTF-8\"?>\n<!DOCTYPE plist PUBLIC \"-//Apple//DTD PLIST 1.0//EN\" \"http://www.apple.com/DTDs/PropertyList-1.0.dtd\">\n<plist version=\"1.0\"><dict>\n"
  for each pair in pairs
    text = text + "<key>" + pair[0] + "</key><string>" + _xml(pair[1]) + "</string>\n"
  end for
  text = text + "<key>NSHighResolutionCapable</key><true/>\n</dict></plist>\n"
  result = fs.writeAllText(fs.joinPath(contents, "Info.plist"), text)
  if typeof(result) == "error" then return result end if
  result = fs.writeAllBytes(fs.joinPath(contents, "PkgInfo"), bytes("APPL????"))
  if typeof(result) == "error" then return result end if
  return fs.joinPath(executable_dir, name)
end function

function _hex(value, width)
  digits = "0123456789abcdef"
  result = ""
  for i = 0 to width - 1
    result = digits[value & 15] + result
    value = value >> 4
  end for
  return result
end function

/// Emit only final relocated ARM64 words, never the temporary macro stream.
function write_diagnostics(state, image, listing, labels, show_addr, show_bytes, show_text, dump_data, import_names)
  rdata_size = state.rdata.used
  data_offset = macho._align(rdata_size, 16)
  bss_offset = macho._align(data_offset + state.data.used, 16)
  data_size = bss_offset + state.bss.size
  native = state.asm.native
  layout = macho.plan_macho_arm64(native.size, 0, data_size, len(import_names))
  if labels != "" then
    builder = sb.StringBuilder.withCapacity(4096)
    builder.appendLine("[section] __text raw=" + native.size)
    builder.appendLine("[section] __data raw=" + data_size)
    if native.label_count > 0 then
      for i = 0 to native.label_count - 1
        builder.appendLine("[label] " + native.label_names[i] + " " + (layout.text_va + native.label_offsets[i]))
      end for
    end if
    groups = [[d.rdata_get_labels(state.rdata), 0], [d.data_get_labels(state.data), data_offset], [state.bss.labels, bss_offset]]
    for each group in groups
      for each record in group[0]
        builder.appendLine("[label] " + record.name + " " + (layout.data_va + group[1] + record.offset))
      end for
    end for
    for i = 0 to len(import_names) - 1
      builder.appendLine("[label] __darwin_got_" + import_names[i] + " " + (layout.got_va + i * 8))
    end for
    result = fs.writeAllText(labels, builder.toString())
    if typeof(result) == "error" then return result end if
  end if
  if listing == "" then return true end if
  builder = sb.StringBuilder.withCapacity(native.size * 10 + 4096)
  builder.appendLine("; MiniLang native ARM64 Mach-O listing; .inst words are final relocated A64 instructions")
  next_label = 0
  offset = 0
  while offset < native.size
    if show_text then
      while next_label < native.label_count and native.label_offsets[next_label] == offset
        builder.appendLine(native.label_names[next_label] + ":")
        next_label = next_label + 1
      end while
    end if
    line = ""
    if show_addr then line = _hex(layout.text_va + offset, 16) end if
    if show_bytes then
      if line != "" then line = line + "  " end if
      line = line + hex(slice(image, layout.text_offset + offset, 4))
    end if
    if show_text then
      if line != "" then line = line + "  " end if
      line = line + ".inst 0x" + _hex(macho._read32(image, layout.text_offset + offset), 8)
    end if
    builder.appendLine(line)
    offset = offset + 4
  end while
  if dump_data then
    builder.appendLine("; section __data")
    offset = 0
    while offset < data_size
      count = 16
      if count > data_size - offset then count = data_size - offset end if
      builder.appendLine(_hex(layout.data_va + offset, 16) + "  " + hex(slice(image, layout.data_offset + offset, count)))
      offset = offset + count
    end while
  end if
  return fs.writeAllText(listing, builder.toString())
end function
