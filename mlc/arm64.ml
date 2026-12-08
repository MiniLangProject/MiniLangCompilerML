//! Deterministic native AArch64 instruction encoder, independent of host tools.
// Instruction definitions follow Arm A64 DDI 0602. ADRP uses 4-KiB instruction
// pages independently of the Mach-O VM segment size. The Python sibling emits
// exactly the same bytes. This module has no imports and no inline assembly.

package mlc.arm64

/// Mutable instruction buffer and unresolved code/absolute-symbol references.
struct Arm64Builder
  buffer,
  size,
  label_names,
  label_offsets,
  label_count,
  patches,
  patch_count,
  error_message,
end struct

/// Relocation in a four-byte instruction word.
struct Arm64Fixup
  offset,
  kind,
  label,
  addend,
end struct

/// Create an encoder. Operations mutate it and also return it for chaining.
function new()
  return Arm64Builder(bytes(1024, 0), 0, array(32, void), array(32, 0), 0, array(32, void), 0, "")
end function

/// Preserve the first validation failure for finish().
function _fail(a, message)
  if a.error_message == "" then a.error_message = message end if
  return a
end function

/// Reject Apple's reserved x18; 31 is SP or ZR depending on the instruction.
function _reg(a, index)
  if typeof(index) != "int" then
    _fail(a, "ARM64 register index must be an integer")
    return false
  end if
  if index < 0 or index > 31 or index == 18 then
    _fail(a, "Invalid ARM64 register (x18 is reserved)")
    return false
  end if
  return true
end function

function _vreg(a, index)
  if typeof(index) != "int" then
    _fail(a, "ARM64 floating-point register index must be an integer")
    return false
  end if
  if index < 0 or index > 31 then
    _fail(a, "Invalid ARM64 floating-point register")
    return false
  end if
  return true
end function

function _condition(a, name)
  if name == "eq" then return 0 end if
  if name == "ne" then return 1 end if
  if name == "hs" or name == "cs" then return 2 end if
  if name == "lo" or name == "cc" then return 3 end if
  if name == "mi" then return 4 end if
  if name == "pl" then return 5 end if
  if name == "vs" then return 6 end if
  if name == "vc" then return 7 end if
  if name == "hi" then return 8 end if
  if name == "ls" then return 9 end if
  if name == "ge" then return 10 end if
  if name == "lt" then return 11 end if
  if name == "gt" then return 12 end if
  if name == "le" then return 13 end if
  if name == "al" then return 14 end if
  _fail(a, "Unknown ARM64 condition")
  return 0
end function

/// Emit one validated little-endian instruction word.
function emit_u32(a, word)
  if a.error_message != "" then return a end if
  if typeof(word) != "int" then return _fail(a, "ARM64 instruction must be an integer") end if
  if word < 0 or word > 0xFFFFFFFF then return _fail(a, "ARM64 instruction must fit 32 bits") end if
  if a.size + 4 > len(a.buffer) then
    grown = bytes(len(a.buffer) * 2, 0)
    copyBytes(grown, 0, a.buffer, 0, a.size)
    a.buffer = grown
  end if
  at = a.size
  a.buffer[at] = word & 255
  a.buffer[at + 1] = (word >> 8) & 255
  a.buffer[at + 2] = (word >> 16) & 255
  a.buffer[at + 3] = (word >> 24) & 255
  a.size = at + 4
  return a
end function

function _label_index(a, label)
  i = 0
  while i < a.label_count
    if a.label_names[i] == label then return i end if
    i = i + 1
  end while
  return -1
end function

/// Bind a nonempty label at the current code offset; duplicates are errors.
function mark(a, label)
  if a.error_message != "" then return a end if
  if typeof(label) != "string" then return _fail(a, "ARM64 label must be a string") end if
  if label == "" or _label_index(a, label) >= 0 then return _fail(a, "Invalid or duplicate ARM64 label") end if
  if a.label_count == len(a.label_names) then
    names = array(len(a.label_names) * 2, void)
    offsets = array(len(a.label_offsets) * 2, 0)
    copyArray(names, 0, a.label_names, 0, a.label_count)
    copyArray(offsets, 0, a.label_offsets, 0, a.label_count)
    a.label_names = names
    a.label_offsets = offsets
  end if
  a.label_names[a.label_count] = label
  a.label_offsets[a.label_count] = a.size
  a.label_count = a.label_count + 1
  return a
end function

function _fix(a, word, kind, label, addend)
  if a.error_message != "" then return a end if
  if typeof(label) != "string" then return _fail(a, "ARM64 fixup requires a label") end if
  if label == "" then return _fail(a, "ARM64 fixup requires a nonempty label") end if
  if a.patch_count == len(a.patches) then
    grown = array(len(a.patches) * 2, void)
    copyArray(grown, 0, a.patches, 0, a.patch_count)
    a.patches = grown
  end if
  a.patches[a.patch_count] = Arm64Fixup(a.size, kind, label, addend)
  a.patch_count = a.patch_count + 1
  return emit_u32(a, word)
end function

/// Load an exact 64-bit bit pattern from unsigned low/high 32-bit halves.
function mov_imm_parts(a, rd, low, high)
  if _reg(a, rd) == false then return a end if
  if rd == 31 or low < 0 or low > 0xFFFFFFFF or high < 0 or high > 0xFFFFFFFF then
    return _fail(a, "MOV immediate requires a GPR and two 32-bit halves")
  end if
  parts = [low & 65535, (low >> 16) & 65535, high & 65535, (high >> 16) & 65535]
  emit_u32(a, 0xD2800000 | (parts[0] << 5) | rd)
  for i = 1 to 3
    if parts[i] != 0 then emit_u32(a, 0xF2800000 | (i << 21) | (parts[i] << 5) | rd) end if
  end for
  return a
end function

/// Load a MiniLang integer's sign-extended 64-bit pattern. For wider raw
/// constants use mov_imm_parts to avoid the host's 61-bit integer payload.
function mov_imm(a, rd, value)
  if typeof(value) != "int" then return _fail(a, "MOV immediate must be an integer") end if
  return mov_imm_parts(a, rd, value & 0xFFFFFFFF, (value >> 32) & 0xFFFFFFFF)
end function

function mov_reg(a, rd, rn)
  if _reg(a, rd) == false or _reg(a, rn) == false then return a end if
  if rd == 31 or rn == 31 then return emit_u32(a, 0x91000000 | (rn << 5) | rd) end if
  return emit_u32(a, 0xAA0003E0 | (rn << 16) | rd)
end function

function _rrr(a, opcode, rd, rn, rm)
  if _reg(a, rd) == false or _reg(a, rn) == false or _reg(a, rm) == false then return a end if
  return emit_u32(a, opcode | (rm << 16) | (rn << 5) | rd)
end function

function add_reg(a, rd, rn, rm)
  return _rrr(a, 0x8B000000, rd, rn, rm)
end function

function sub_reg(a, rd, rn, rm)
  return _rrr(a, 0xCB000000, rd, rn, rm)
end function

function and_reg(a, rd, rn, rm)
  return _rrr(a, 0x8A000000, rd, rn, rm)
end function

function orr_reg(a, rd, rn, rm)
  return _rrr(a, 0xAA000000, rd, rn, rm)
end function

function eor_reg(a, rd, rn, rm)
  return _rrr(a, 0xCA000000, rd, rn, rm)
end function

function mul(a, rd, rn, rm)
  return _rrr(a, 0x9B007C00, rd, rn, rm)
end function

function sdiv(a, rd, rn, rm)
  return _rrr(a, 0x9AC00C00, rd, rn, rm)
end function

function udiv(a, rd, rn, rm)
  return _rrr(a, 0x9AC00800, rd, rn, rm)
end function

function msub(a, rd, rn, rm, ra)
  if _reg(a, ra) == false then return a end if
  return _rrr(a, 0x9B008000 | (ra << 10), rd, rn, rm)
end function

function neg(a, rd, rn)
  return sub_reg(a, rd, 31, rn)
end function

function lslv(a, rd, rn, rm)
  return _rrr(a, 0x9AC02000, rd, rn, rm)
end function

function lsrv(a, rd, rn, rm)
  return _rrr(a, 0x9AC02400, rd, rn, rm)
end function

function asrv(a, rd, rn, rm)
  return _rrr(a, 0x9AC02800, rd, rn, rm)
end function

function _immediate(a, opcode, rd, rn, value)
  if _reg(a, rd) == false or _reg(a, rn) == false then return a end if
  if typeof(value) != "int" then return _fail(a, "ADD/SUB immediate must be an integer") end if
  shift = 0
  if value > 4095 and (value & 4095) == 0 then
    value = value >> 12
    shift = 1 << 22
  end if
  if value < 0 or value > 4095 then return _fail(a, "ADD/SUB immediate must be imm12 or imm12 shifted by 12") end if
  return emit_u32(a, opcode | shift | (value << 10) | (rn << 5) | rd)
end function

function add_imm(a, rd, rn, value)
  return _immediate(a, 0x91000000, rd, rn, value)
end function

function sub_imm(a, rd, rn, value)
  return _immediate(a, 0xD1000000, rd, rn, value)
end function

function _shift(a, opcode, rd, rn, count, left)
  if _reg(a, rd) == false or _reg(a, rn) == false then return a end if
  if typeof(count) != "int" then return _fail(a, "ARM64 shift must be an integer") end if
  if count < 0 or count >= 64 then return _fail(a, "ARM64 shift must be in 0..63") end if
  immr = count
  imms = 63
  if left then
    immr = (64 - count) & 63
    imms = 63 - count
  end if
  return emit_u32(a, opcode | (immr << 16) | (imms << 10) | (rn << 5) | rd)
end function

function lsl_imm(a, rd, rn, count)
  return _shift(a, 0xD3400000, rd, rn, count, true)
end function

function lsr_imm(a, rd, rn, count)
  return _shift(a, 0xD3400000, rd, rn, count, false)
end function

function asr_imm(a, rd, rn, count)
  return _shift(a, 0x93400000, rd, rn, count, false)
end function

function cmp_reg(a, rn, rm)
  return _rrr(a, 0xEB000000, 31, rn, rm)
end function

function cmp_imm(a, rn, value)
  return _immediate(a, 0xF1000000, 31, rn, value)
end function

function tst_reg(a, rn, rm)
  return _rrr(a, 0xEA000000, 31, rn, rm)
end function

function cset(a, rd, condition)
  if _reg(a, rd) == false then return a end if
  cond = _condition(a, condition)
  if cond >= 14 then return _fail(a, "CSET requires a conditional condition code") end if
  return emit_u32(a, 0x9A9F07E0 | ((cond ^ 1) << 12) | rd)
end function

function b(a, label)
  return _fix(a, 0x14000000, "branch26", label, 0)
end function

function bl(a, label)
  return _fix(a, 0x94000000, "branch26", label, 0)
end function

function b_cond(a, condition, label)
  return _fix(a, 0x54000000 | _condition(a, condition), "branch19", label, 0)
end function

function cbz(a, rn, label)
  if _reg(a, rn) == false then return a end if
  return _fix(a, 0xB4000000 | rn, "branch19", label, 0)
end function

function cbnz(a, rn, label)
  if _reg(a, rn) == false then return a end if
  return _fix(a, 0xB5000000 | rn, "branch19", label, 0)
end function

function blr(a, rn)
  if _reg(a, rn) == false then return a end if
  if rn == 31 then return _fail(a, "BLR cannot target register 31") end if
  return emit_u32(a, 0xD63F0000 | (rn << 5))
end function

function br(a, rn)
  if _reg(a, rn) == false then return a end if
  if rn == 31 then return _fail(a, "BR cannot target register 31") end if
  return emit_u32(a, 0xD61F0000 | (rn << 5))
end function

function ret(a)
  return emit_u32(a, 0xD65F03C0)
end function

function nop(a)
  return emit_u32(a, 0xD503201F)
end function

function brk(a, immediate = 0)
  if immediate < 0 or immediate >= 65536 then return _fail(a, "BRK immediate must fit 16 bits") end if
  return emit_u32(a, 0xD4200000 | (immediate << 5))
end function

function _memory(a, load, rt, rn, offset, width)
  if _reg(a, rt) == false or _reg(a, rn) == false then return a end if
  scale = -1
  if width == 1 then scale = 0 end if
  if width == 2 then scale = 1 end if
  if width == 4 then scale = 2 end if
  if width == 8 then scale = 3 end if
  if scale < 0 then return _fail(a, "ARM64 memory size must be 1, 2, 4 or 8") end if
  opcode = scale << 30
  if load then opcode = opcode | 0x00400000 end if
  word = 0
  if offset >= 0 and offset <= 4095 * width and (offset & (width - 1)) == 0 then
    word = 0x39000000 | opcode | ((offset >> scale) << 10)
  else
    if offset < -256 or offset > 255 then return _fail(a, "ARM64 memory offset out of range") end if
    word = 0x38000000 | opcode | ((offset & 511) << 12)
  end if
  return emit_u32(a, word | (rn << 5) | rt)
end function

function ldr(a, rt, rn, offset = 0, width = 8)
  return _memory(a, true, rt, rn, offset, width)
end function

function str(a, rt, rn, offset = 0, width = 8)
  return _memory(a, false, rt, rn, offset, width)
end function

function _pair(a, opcode, rt, rt2, rn, offset)
  if _reg(a, rt) == false or _reg(a, rt2) == false or _reg(a, rn) == false then return a end if
  if (offset & 7) != 0 or offset < -512 or offset > 504 then return _fail(a, "ARM64 pair offset out of range or unaligned") end if
  if rn != 31 and (rn == rt or rn == rt2) then return _fail(a, "ARM64 pair writeback overlaps data register") end if
  if rn == 31 and (offset & 15) != 0 then return _fail(a, "ARM64 stack writeback must preserve 16-byte alignment") end if
  if opcode == 0xA8C00000 and rt == rt2 then return _fail(a, "LDP destinations must differ") end if
  return emit_u32(a, opcode | (((offset >> 3) & 127) << 15) | (rt2 << 10) | (rn << 5) | rt)
end function

function stp_pre(a, rt, rt2, rn, offset)
  return _pair(a, 0xA9800000, rt, rt2, rn, offset)
end function

function ldp_post(a, rt, rt2, rn, offset)
  return _pair(a, 0xA8C00000, rt, rt2, rn, offset)
end function

/// Emit ADRP+ADD for a named address.
function address(a, rd, label, addend = 0)
  if _reg(a, rd) == false then return a end if
  if rd == 31 then return _fail(a, "Address destination must be a GPR") end if
  _fix(a, 0x90000000 | rd, "page21", label, addend)
  return _fix(a, 0x91000000 | (rd << 5) | rd, "pageoff12", label, addend)
end function

/// Emit ADRP+LDR for an aligned pointer slot, e.g. a Mach-O GOT entry.
function load_address(a, rd, label, addend = 0)
  if _reg(a, rd) == false then return a end if
  if rd == 31 then return _fail(a, "Pointer destination must be a GPR") end if
  _fix(a, 0x90000000 | rd, "page21", label, addend)
  return _fix(a, 0xF9400000 | (rd << 5) | rd, "pageoff_load8", label, addend)
end function

function fmov_d_x(a, vd, rn)
  if _vreg(a, vd) == false or _reg(a, rn) == false then return a end if
  return emit_u32(a, 0x9E670000 | (rn << 5) | vd)
end function

function fmov_x_d(a, rd, vn)
  if _reg(a, rd) == false or _vreg(a, vn) == false then return a end if
  return emit_u32(a, 0x9E660000 | (vn << 5) | rd)
end function

function _frrr(a, opcode, vd, vn, vm)
  if _vreg(a, vd) == false or _vreg(a, vn) == false or _vreg(a, vm) == false then return a end if
  return emit_u32(a, opcode | (vm << 16) | (vn << 5) | vd)
end function

function fadd(a, vd, vn, vm)
  return _frrr(a, 0x1E602800, vd, vn, vm)
end function

function fsub(a, vd, vn, vm)
  return _frrr(a, 0x1E603800, vd, vn, vm)
end function

function fmul(a, vd, vn, vm)
  return _frrr(a, 0x1E600800, vd, vn, vm)
end function

function fdiv(a, vd, vn, vm)
  return _frrr(a, 0x1E601800, vd, vn, vm)
end function

function fcmp(a, vn, vm)
  if _vreg(a, vn) == false or _vreg(a, vm) == false then return a end if
  return emit_u32(a, 0x1E602000 | (vm << 16) | (vn << 5))
end function

function scvtf(a, vd, rn)
  if _vreg(a, vd) == false or _reg(a, rn) == false then return a end if
  return emit_u32(a, 0x9E620000 | (rn << 5) | vd)
end function

function fcvtzs(a, rd, vn)
  if _reg(a, rd) == false or _vreg(a, vn) == false then return a end if
  return emit_u32(a, 0x9E780000 | (vn << 5) | rd)
end function

function _read_word(data, at)
  return data[at] | (data[at + 1] << 8) | (data[at + 2] << 16) | (data[at + 3] << 24)
end function

function _write_word(data, at, word)
  data[at] = word & 255
  data[at + 1] = (word >> 8) & 255
  data[at + 2] = (word >> 16) & 255
  data[at + 3] = (word >> 24) & 255
  return data
end function

/// Resolve into a copy. Internal labels are code-relative; external names and
/// values are parallel arrays of absolute addresses. Errors never publish code.
function finish(a, base, names, values)
  if a.error_message != "" then return error(1, a.error_message) end if
  if base < 0 or (base & 3) != 0 then return error(1, "ARM64 code base must be nonnegative and word-aligned") end if
  if len(names) != len(values) then return error(1, "ARM64 symbol arrays differ in length") end if
  i = 0
  while i < len(names)
    if _label_index(a, names[i]) >= 0 then return error(1, "ARM64 internal/external label collision") end if
    j = 0
    while j < i
      if names[i] == names[j] then return error(1, "Duplicate ARM64 external symbol") end if
      j = j + 1
    end while
    i = i + 1
  end while
  output = bytes(a.size, 0)
  copyBytes(output, 0, a.buffer, 0, a.size)
  i = 0
  while i < a.patch_count
    patch = a.patches[i]
    li = _label_index(a, patch.label)
    target = -1
    found = false
    if li >= 0 then
      target = base + a.label_offsets[li] + patch.addend
      found = true
    else
      j = 0
      while j < len(names)
        if names[j] == patch.label then
          target = values[j] + patch.addend
          found = true
          break
        end if
        j = j + 1
      end while
    end if
    if found == false then return error(1, "Unresolved ARM64 label: " + patch.label) end if
    if target < 0 then return error(1, "ARM64 fixup address must be nonnegative") end if
    pc = base + patch.offset
    word = _read_word(output, patch.offset)
    if patch.kind == "branch26" or patch.kind == "branch19" then
      distance = target - pc
      if (distance & 3) != 0 then return error(1, "ARM64 branch target must be word-aligned") end if
      scaled = distance >> 2
      if patch.kind == "branch26" then
        if scaled < -33554432 or scaled >= 33554432 then return error(1, "ARM64 branch displacement outside signed 26-bit range") end if
        word = word | (scaled & 0x3FFFFFF)
      else
        if scaled < -262144 or scaled >= 262144 then return error(1, "ARM64 conditional branch displacement outside signed 19-bit range") end if
        word = word | ((scaled & 0x7FFFF) << 5)
      end if
    else if patch.kind == "page21" then
      pages = (target >> 12) - (pc >> 12)
      if pages < -1048576 or pages >= 1048576 then return error(1, "ARM64 ADRP displacement outside signed 21-bit range") end if
      encoded = pages & 0x1FFFFF
      word = word | ((encoded & 3) << 29) | ((encoded >> 2) << 5)
    else if patch.kind == "pageoff12" then
      word = word | ((target & 4095) << 10)
    else if patch.kind == "pageoff_load8" then
      if (target & 7) != 0 then return error(1, "ARM64 pointer slot must be 8-byte aligned") end if
      word = word | (((target & 4095) >> 3) << 10)
    else
      return error(1, "Unknown ARM64 relocation: " + patch.kind)
    end if
    _write_word(output, patch.offset, word)
    i = i + 1
  end while
  return output
end function
