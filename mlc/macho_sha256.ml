/* Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0. */

//! Portable SHA-256 for deterministic Mach-O ad-hoc signatures.
// This module deliberately has no FFI, CPU-specific assembly or crypto-library
// import. The constants and operations implement FIPS PUB 180-4, section 6.2.
// https://csrc.nist.gov/pubs/fips/180-4/upd1/final
package mlc.macho_sha256

K = [
  0x428A2F98, 0x71374491, 0xB5C0FBCF, 0xE9B5DBA5,
  0x3956C25B, 0x59F111F1, 0x923F82A4, 0xAB1C5ED5,
  0xD807AA98, 0x12835B01, 0x243185BE, 0x550C7DC3,
  0x72BE5D74, 0x80DEB1FE, 0x9BDC06A7, 0xC19BF174,
  0xE49B69C1, 0xEFBE4786, 0x0FC19DC6, 0x240CA1CC,
  0x2DE92C6F, 0x4A7484AA, 0x5CB0A9DC, 0x76F988DA,
  0x983E5152, 0xA831C66D, 0xB00327C8, 0xBF597FC7,
  0xC6E00BF3, 0xD5A79147, 0x06CA6351, 0x14292967,
  0x27B70A85, 0x2E1B2138, 0x4D2C6DFC, 0x53380D13,
  0x650A7354, 0x766A0ABB, 0x81C2C92E, 0x92722C85,
  0xA2BFE8A1, 0xA81A664B, 0xC24B8B70, 0xC76C51A3,
  0xD192E819, 0xD6990624, 0xF40E3585, 0x106AA070,
  0x19A4C116, 0x1E376C08, 0x2748774C, 0x34B0BCB5,
  0x391C0CB3, 0x4ED8AA4A, 0x5B9CCA4F, 0x682E6FF3,
  0x748F82EE, 0x78A5636F, 0x84C87814, 0x8CC70208,
  0x90BEFFFA, 0xA4506CEB, 0xBEF9A3F7, 0xC67178F2
]

/// Rotate a positive 32-bit word right, retaining exactly 32 result bits.
function _ror(value, count)
  return ((value >> count) | ((value << (32 - count)) & 0xFFFFFFFF)) & 0xFFFFFFFF
end function

/// Hash one byte range; count -1 selects the rest of the buffer.
/// @param source Source bytes.
/// @param offset First included byte.
/// @param count Number of included bytes, or -1.
/// @returns A 32-byte digest, or an error for an invalid range.
function sha256(source, offset = 0, count = -1)
  if typeof(source) != "bytes" then return error(1, "SHA-256 source must be bytes") end if
  if typeof(offset) != "int" or typeof(count) != "int" then return error(1, "SHA-256 range must be integral") end if
  if count == -1 then count = len(source) - offset end if
  if offset < 0 or count < 0 or offset > len(source) or count > len(source) - offset then
    return error(1, "SHA-256 source range is out of bounds")
  end if
  padded_size = ((count + 72) div 64) * 64
  padded = bytes(padded_size, 0)
  if count > 0 then copyBytes(padded, 0, source, offset, count) end if
  padded[count] = 128
  bit_count = count * 8
  for i = 0 to 7
    padded[padded_size - 1 - i] = (bit_count >> (i * 8)) & 255
  end for
  state = [0x6A09E667, 0xBB67AE85, 0x3C6EF372, 0xA54FF53A,
           0x510E527F, 0x9B05688C, 0x1F83D9AB, 0x5BE0CD19]
  words = array(64, 0)
  for block = 0 to padded_size div 64 - 1
    at = block * 64
    for i = 0 to 15
      pos = at + i * 4
      words[i] = (padded[pos] << 24) | (padded[pos + 1] << 16) |
                 (padded[pos + 2] << 8) | padded[pos + 3]
    end for
    for i = 16 to 63
      a = words[i - 15]
      b = words[i - 2]
      sigma0 = _ror(a, 7) ^ _ror(a, 18) ^ (a >> 3)
      sigma1 = _ror(b, 17) ^ _ror(b, 19) ^ (b >> 10)
      words[i] = (words[i - 16] + sigma0 + words[i - 7] + sigma1) & 0xFFFFFFFF
    end for
    a = state[0]
    b = state[1]
    c = state[2]
    d = state[3]
    e = state[4]
    f = state[5]
    g = state[6]
    h = state[7]
    for i = 0 to 63
      upper1 = _ror(e, 6) ^ _ror(e, 11) ^ _ror(e, 25)
      choose = (e & f) ^ ((e ^ 0xFFFFFFFF) & g)
      temp1 = (h + upper1 + choose + K[i] + words[i]) & 0xFFFFFFFF
      upper0 = _ror(a, 2) ^ _ror(a, 13) ^ _ror(a, 22)
      majority = (a & b) ^ (a & c) ^ (b & c)
      temp2 = (upper0 + majority) & 0xFFFFFFFF
      h = g
      g = f
      f = e
      e = (d + temp1) & 0xFFFFFFFF
      d = c
      c = b
      b = a
      a = (temp1 + temp2) & 0xFFFFFFFF
    end for
    work = [a, b, c, d, e, f, g, h]
    for i = 0 to 7
      state[i] = (state[i] + work[i]) & 0xFFFFFFFF
    end for
  end for
  digest = bytes(32, 0)
  for i = 0 to 7
    for j = 0 to 3
      digest[i * 4 + j] = (state[i] >> ((3 - j) * 8)) & 255
    end for
  end for
  return digest
end function
