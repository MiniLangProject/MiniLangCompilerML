// Native host regression for the portable Mach-O writer and signature hash.
import mlc.macho as macho
import mlc.macho_sha256 as hash
import std.fs as fs

function hex_bytes(value)
  digits = "0123456789abcdef"
  output = ""
  for i = 0 to len(value) - 1
    output = output + digits[value[i] >> 4] + digits[value[i] & 15]
  end for
  return output
end function

function u32(value)
  output = bytes(4, 0)
  for i = 0 to 3
    output[i] = (value >> (i * 8)) & 255
  end for
  return output
end function

function u64(value)
  output = bytes(8, 0)
  for i = 0 to 7
    output[i] = (value >> (i * 8)) & 255
  end for
  return output
end function

function main(args)
  vectors = [
    ["", "e3b0c44298fc1c149afbf4c8996fb92427ae41e4649b934ca495991b7852b855"],
    ["abc", "ba7816bf8f01cfea414140de5dae2223b00361a396177a9cb410ff61f20015ad"],
    ["abcdbcdecdefdefgefghfghighijhijkijkljklmklmnlmnomnopnopq", "248d6a61d20638b8e5c026930c3e6039a33ce45964ff2167f6ecedd419db06c1"]
  ]
  for i = 0 to len(vectors) - 1
    digest = hash.sha256(bytes(vectors[i][0]))
    if typeof(digest) == "error" then print digest.message return 1 end if
    if hex_bytes(digest) != vectors[i][1] then
      print "SHA-256 vector failed: " + i + " " + hex_bytes(digest)
      return 2
    end if
  end for
  if hex_bytes(hash.sha256(bytes("--abc--"), 2, 3)) != vectors[1][1] then return 3 end if
  if typeof(try(hash.sha256(bytes("abc"), -1, 1))) != "error" then return 4 end if
  if typeof(try(hash.sha256(bytes("abc"), 0, 4))) != "error" then return 5 end if

  message = bytes("MiniLang ARM64\n")
  words = [0xA9BF7BFD, 0x910003FD, 0xD2800020, 0x90000001,
    0x91000021, 0xD2800002 | (len(message) << 5), 0x90000010,
    0xF9400210, 0xD63F0200, 0x52800540, 0xA8C17BFD, 0xD65F03C0,
    0x14000000, 0x94000000]
  text = bytes(0)
  for i = 0 to len(words) - 1
    text = text + u32(words[i])
  end for
  layout = macho.plan_macho_arm64(len(text), len(message), 16, 3)
  if typeof(layout) == "error" then print layout.message return 6 end if
  data = u64(layout.rodata_va) + u64(layout.text_va + 4)
  patches = [[12, "adrp", layout.rodata_va], [16, "add_lo12", layout.rodata_va],
    [24, "adrp", layout.got_va], [28, "ldr64_lo12", layout.got_va],
    [48, "b26", layout.text_va], [52, "bl26", layout.text_va + 4]]
  image = macho.build_macho_arm64(text, message, data, 0, ["write", "exit", "_exit"], patches, [8, 0])
  if typeof(image) == "error" then print image.message return 7 end if
  if typeof(try(macho.build_macho_arm64(text, message, data, 0, ["write", "write"]))) != "error" then return 8 end if
  if typeof(try(macho.build_macho_arm64(text, message, data, 0, [], [], [0, 0]))) != "error" then return 9 end if
  if typeof(try(macho.build_macho_arm64(text, message, data, 1, []))) != "error" then return 10 end if
  if len(args) > 0 then
    written = fs.writeAllBytes(args[0], image)
    if typeof(written) == "error" then print written.message return 11 end if
    if written != true then return 12 end if
  end if
  print "[OK] Mach-O and SHA-256"
  return 0
end function
