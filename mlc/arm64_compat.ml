//! Native AArch64 implementation of MiniLang's logical assembler operations.
// Shares the established tagged-value, heap, GC and call ABI with the Python
// compiler. See docs/MACOS_RUNTIME_ABI.md. No external assembler is used.
package mlc.arm64_compat
import mlc.arm64 as n
import mlc.tools as t

struct NativeLabel
  name,
  pos,
end struct

function initialize(asm)
  asm.arch = "arm64"
  asm.native = n.new()
  asm.arm64_serial = 0
  return asm
end function

function sync(asm)
  asm.size = asm.native.size
  asm.buf_valid = false
  return asm
end function

function materialize(asm)
  asm.size = asm.native.size
  if asm.buf_valid == false then
    asm.buf = bytes(asm.size, 0)
    copyBytes(asm.buf, 0, asm.native.buffer, 0, asm.size)
    asm.buf_valid = true
  end if
  return asm
end function

function get_patches(asm)
  result = array(asm.native.patch_count, void)
  copyArray(result, 0, asm.native.patches, 0, asm.native.patch_count)
  return result
end function

function finish(asm, base, names, values)
  return n.finish(asm.native, base, names, values)
end function

function _fail(asm, message)
  n._fail(asm.native, message)
  return asm
end function

function _pick(condition, yes, no)
  if condition then return yes end if
  return no
end function

function _contains(items, value)
  for each item in items
    if typeof(item) == "array" then
      if len(item) > 0 and item[0] == value then return true end if
    else
      if item == value then return true end if
    end if
  end for
  return false
end function

function _map_get(items, key, fallback)
  for each item in items
    if item[0] == key then return item[1] end if
  end for
  return fallback
end function

function _starts_with(text, prefix)
  if typeof(text) != "string" or len(text) < len(prefix) then return false end if
  i = 0
  while i < len(prefix)
    if text[i] != prefix[i] then return false end if
    i = i + 1
  end while
  return true
end function

function _slice(text, first, last)
  result = ""
  i = first
  while i < last
    result = result + text[i]
    i = i + 1
  end while
  return result
end function

function _scale_bits(scale)
  if scale == 1 then return 0 end if
  if scale == 2 then return 1 end if
  if scale == 4 then return 2 end if
  if scale == 8 then return 3 end if
  return -1
end function

function _r(asm, name)
  if typeof(name) == "int" then
    if name >= 0 and name <= 31 and name != 18 then return name end if
    _fail(asm, "Invalid ARM64 adapter register")
    return 0
  end if
  result = _rid_any(name)
  if result < 0 then
    _fail(asm, "Unknown logical register: " + name)
    return 0
  end if
  return result
end function

function _v(asm, name)
  if typeof(name) == "int" then
    if name >= 0 and name < 32 then return name end if
  else
    if name == "xmm0" or name == "ymm0" then return 0 end if
    if name == "xmm1" or name == "ymm1" then return 1 end if
    if name == "xmm2" or name == "ymm2" then return 2 end if
    if name == "xmm3" or name == "ymm3" then return 3 end if
    if name == "xmm4" or name == "ymm4" then return 4 end if
    if name == "xmm5" or name == "ymm5" then return 5 end if
    if name == "xmm6" or name == "ymm6" then return 6 end if
    if name == "xmm7" or name == "ymm7" then return 7 end if
    if name == "xmm8" or name == "ymm8" then return 8 end if
    if name == "xmm9" or name == "ymm9" then return 9 end if
    if name == "xmm10" or name == "ymm10" then return 10 end if
    if name == "xmm11" or name == "ymm11" then return 11 end if
    if name == "xmm12" or name == "ymm12" then return 12 end if
    if name == "xmm13" or name == "ymm13" then return 13 end if
    if name == "xmm14" or name == "ymm14" then return 14 end if
    if name == "xmm15" or name == "ymm15" then return 15 end if
  end if
  _fail(asm, "Unknown vector register")
  return 0
end function

function _gc_tmp_context_offset(asm, label)
  if label == "gc_tmp0" then return 56 end if
  if label == "gc_tmp1" then return 64 end if
  if label == "gc_tmp2" then return 72 end if
  if label == "gc_tmp3" then return 80 end if
  if label == "gc_tmp4" then return 88 end if
  if label == "gc_tmp5" then return 96 end if
  if label == "gc_tmp6" then return 104 end if
  if label == "gc_tmp7" then return 112 end if
  return void
end function

function mark(asm, name)
  n.mark(asm.native, name)
  asm.labels = []
  entry = NativeLabel(name, asm.native.size)
  result = t.arr_chunked_push(asm.labels_chunks, asm.labels_tail, entry, 256)
  asm.labels_chunks = result[0]
  asm.labels_tail = result[1]
  asm.label_pos_map = t.fastmap_set(asm.label_pos_map, name, asm.native.size)
  return sync(asm)
end function

// Calls retain the existing GC root spill and runtime helper discovery hooks.
function _hooks(asm, label = void)
  live = asm.before_call_live_temps
  if typeof(live) == "array" then
    for each tmp in live
      if typeof(tmp) == "struct" then
        if typeof(tmp.reg) == "string" and tmp.reg != "" and tmp.dirty == true then
          _mem_store(asm, "rsp", tmp.off, tmp.reg)
          tmp.dirty = false
        end if
      end if
    end for
  end if
  if typeof(label) == "string" then
    if asm.record_calls then
      result = t.arr_chunked_push(asm.calls_chunks, asm.calls_tail, label, 256)
      asm.calls_chunks = result[0]
      asm.calls_tail = result[1]
    end if
    if _starts_with(label, "fn_") and not _starts_with(label, "fn_user_") and not _starts_with(label, "fn_extern_") and not _starts_with(label, "fn_ret_") and not _starts_with(label, "fn_defer_") then
      if t.fastmap_has(asm.tracked_helper_map, label) == false then
        asm.tracked_helpers = asm.tracked_helpers + [label]
        asm.tracked_helper_map = t.fastmap_set(asm.tracked_helper_map, label, 1)
      end if
    end if
  end if
  return asm
end function

function inline _rid_any(name)
  if typeof(name) != "string" then return -1 end if
  n = len(name)
  if n == 2 then
    if name == "r8" then return 8 end if
    if name == "r9" then return 9 end if
    if name == "al" then return 0 end if
    if name == "cl" then return 1 end if
    if name == "dl" then return 2 end if
    if name == "bl" then return 3 end if
    return -1
  end if
  if n == 3 then
    if name == "rax" then return 0 end if
    if name == "rcx" then return 1 end if
    if name == "rdx" then return 2 end if
    if name == "rbx" then return 3 end if
    if name == "rsp" then return 4 end if
    if name == "rbp" then return 5 end if
    if name == "rsi" then return 6 end if
    if name == "rdi" then return 7 end if
    if name == "r10" then return 10 end if
    if name == "r11" then return 11 end if
    if name == "r12" then return 12 end if
    if name == "r13" then return 13 end if
    if name == "r14" then return 14 end if
    if name == "r15" then return 15 end if
    if name == "eax" then return 0 end if
    if name == "ecx" then return 1 end if
    if name == "edx" then return 2 end if
    if name == "ebx" then return 3 end if
    if name == "esp" then return 4 end if
    if name == "ebp" then return 5 end if
    if name == "esi" then return 6 end if
    if name == "edi" then return 7 end if
    if name == "spl" then return 4 end if
    if name == "bpl" then return 5 end if
    if name == "sil" then return 6 end if
    if name == "dil" then return 7 end if
    if name == "r8b" or name == "r8d" then return 8 end if
    if name == "r9b" or name == "r9d" then return 9 end if
    return -1
  end if
  if n == 4 then
    if name == "r10b" or name == "r10d" then return 10 end if
    if name == "r11b" or name == "r11d" then return 11 end if
    if name == "r12b" or name == "r12d" then return 12 end if
    if name == "r13b" or name == "r13d" then return 13 end if
    if name == "r14b" or name == "r14d" then return 14 end if
    if name == "r15b" or name == "r15d" then return 15 end if
  end if
  return -1
end function

function _label(asm, stem = "local")
  asm.arm64_serial = asm.arm64_serial + 1
  return ("__a64compat_" + stem + "_" + asm.arm64_serial)
end function

function _word(asm, word)
  n.emit_u32(asm.native, (word & 4294967295))
end function

function _mrs(asm, rd)
  _word(asm, (3577430528 | rd))
end function

function _msr(asm, rn)
  _word(asm, (3575333376 | rn))
end function

function _imm(asm, rd, value)
  n.mov_imm(asm.native, rd, value)
end function

function _mov(asm, rd, rn, width = 64)
  _word(asm, ((_pick((width == 64), 2852127712, 704644064) | (rn << 16)) | rd))
end function

function _ubfx(asm, rd, rn, start, width)
  _word(asm, ((((3544186880 | (start << 16)) | (((start + width) - 1) << 10)) | (rn << 5)) | rd))
end function

function _bfi(asm, rd, rn, start, width)
  _word(asm, ((((3007315968 | ((-(start) & 63) << 16)) | ((width - 1) << 10)) | (rn << 5)) | rd))
end function

function _sync_sp(asm)
  n.lsr_imm(asm.native, 28, 4, 4)
  n.lsl_imm(asm.native, 28, 28, 4)
  n.mov_reg(asm.native, 31, 28)
end function

function _written(asm, rd)
  if (rd == 4) then
    _sync_sp(asm)
  end if
end function

function _result(asm, rd, rn, width)
  if (width < 32) then
    _bfi(asm, rd, rn, 0, width)
  else
    _mov(asm, rd, rn, width)
  end if
  _written(asm, rd)
end function

function _barrier(asm)
  _word(asm, 3573758911)
end function

function _addr(asm, base, disp = 0, index = void, scale = 1, rd = 19)
  b = _r(asm, base)
  if (typeof(index) == "void") then
    _mov(asm, rd, b)
  else
    if (not _contains([1, 2, 4, 8], scale)) then
      return _fail(asm, "invalid logical address scale")
    end if
    _word(asm, ((((2332033024 | (_r(asm, index) << 16)) | (((_scale_bits(scale) + 1) - 1) << 10)) | (b << 5)) | rd))
  end if
  if disp then
    _imm(asm, 20, disp)
    n.add_reg(asm.native, rd, rd, 20)
  end if
  return rd
end function

function _load(asm, rd, address, size = 8)
  _barrier(asm)
  n.ldr(asm.native, rd, address, 0, size)
  _barrier(asm)
end function

function _store(asm, rs, address, size = 8)
  _barrier(asm)
  n.str(asm.native, rs, address, 0, size)
  _barrier(asm)
end function

function _mem_load(asm, dst, base, disp = 0, size = 8, index = void, scale = 1, zero = false)
  d = _r(asm, dst)
  _addr(asm, base, disp, index, scale)
  if ((size < 4) and not (zero)) then
    _load(asm, 21, 19, size)
    _result(asm, d, 21, (size * 8))
  else
    _load(asm, d, 19, size)
    _written(asm, d)
  end if
end function

function _mem_store(asm, base, disp, src, size = 8, index = void, scale = 1)
  _addr(asm, base, disp, index, scale)
  _store(asm, _r(asm, src), 19, size)
end function

function _rip_addr(asm, label, rd = 19)
  offset = _gc_tmp_context_offset(asm, label)
  if (typeof(offset) != "void") then
    n.ldr(asm.native, rd, 27, 40)
    n.add_imm(asm.native, rd, rd, offset)
  else
    n.address(asm.native, rd, label)
  end if
  return rd
end function

function _rip_load(asm, rd, label, size = 8)
  _rip_addr(asm, label)
  _load(asm, rd, 19, size)
end function

function _rip_store(asm, rs, label, size = 8)
  _rip_addr(asm, label)
  _store(asm, rs, 19, size)
end function

function mov_r64_rip_qword(asm, dst, label)
  _rip_load(asm, _r(asm, dst), label)
  _written(asm, _r(asm, dst))
end function

function mov_rip_qword_r64(asm, label, src)
  _rip_store(asm, _r(asm, src), label)
end function

function _invert_carry(asm)
  _mrs(asm, 22)
  _imm(asm, 23, (1 << 29))
  n.eor_reg(asm.native, 22, 22, 23)
  _msr(asm, 22)
end function

function _alu(asm, op, dst, src, width = 64, immediate = false, write = true)
  d = _r(asm, dst)
  _mov(asm, 19, d)
  if immediate then
    _imm(asm, 20, src)
  else
    _mov(asm, 20, _r(asm, src))
  end if
  _alu_regs(asm, op, 19, 20, width)
  if write then
    _result(asm, d, 21, width)
  end if
end function

function _alu_regs(asm, op, left, right, width = 64)
  if (left != 19) then
    _mov(asm, 19, left)
  end if
  if (right != 20) then
    _mov(asm, 20, right)
  end if
  shift = _pick((width < 32), (64 - width), 0)
  if shift then
    n.lsl_imm(asm.native, 19, 19, shift)
    n.lsl_imm(asm.native, 20, 20, shift)
  end if
  wide = (width != 32)
  sf = _pick(wide, 2147483648, 0)
  if (_contains(["add", "sub", "cmp"], op)) then
    _word(asm, ((((sf | _pick((op == "add"), 721420288, 1795162112)) | (20 << 16)) | (19 << 5)) | 21))
    if (op != "add") then
      _invert_carry(asm)
    end if
  else
    if (_contains(["and", "test", "or", "xor"], op)) then
      opcode = _map_get([["and", 167772160], ["test", 167772160], ["or", 704643072], ["xor", 1241513984]], op, void)
      _word(asm, ((((sf | opcode) | (20 << 16)) | (19 << 5)) | 21))
      _word(asm, (((sf | 1778384927) | (21 << 16)) | (21 << 5)))
    else
      return _fail(asm, ("unsupported ALU operation " + op))
    end if
  end if
  if shift then
    n.lsr_imm(asm.native, 21, 21, shift)
  end if
  _mov(asm, 24, 21)
end function

function _carry_from(asm, saved)
  _mrs(asm, 22)
  _ubfx(asm, 23, saved, 29, 1)
  _bfi(asm, 22, 23, 29, 1)
  _msr(asm, 22)
end function

function _incdec(asm, reg, delta, width = 64)
  _mrs(asm, 26)
  _alu(asm, _pick((delta > 0), "add", "sub"), reg, 1, width, true)
  _carry_from(asm, 26)
end function

function _parity(asm, rd = 16)
  _mov(asm, rd, 24)
  for each shift in [4, 2, 1]
    n.lsr_imm(asm.native, 17, rd, shift)
    n.eor_reg(asm.native, rd, rd, 17)
  end for
  _imm(asm, 17, 1)
  n.eor_reg(asm.native, rd, rd, 17)
  n.and_reg(asm.native, rd, rd, 17)
end function

function _condition(asm, cc, rd = 16)
  aliases = [["z", "e"], ["nz", "ne"], ["c", "b"], ["nae", "b"], ["nc", "ae"], ["nb", "ae"], ["na", "be"], ["nbe", "a"], ["pe", "p"], ["po", "np"], ["nge", "l"], ["nl", "ge"], ["ng", "le"], ["nle", "g"]]
  cc = _map_get(aliases, cc, cc)
  conds = [["e", "eq"], ["ne", "ne"], ["o", "vs"], ["no", "vc"], ["s", "mi"], ["ns", "pl"], ["b", "cs"], ["ae", "cc"], ["l", "lt"], ["ge", "ge"], ["le", "le"], ["g", "gt"]]
  if (_contains(conds, cc)) then
    n.cset(asm.native, rd, _map_get(conds, cc, void))
  else
    if (_contains(["be", "a"], cc)) then
      _mrs(asm, rd)
      n.lsr_imm(asm.native, 17, rd, 1)
      n.orr_reg(asm.native, rd, rd, 17)
      _ubfx(asm, rd, rd, 29, 1)
      if (cc == "a") then
        _imm(asm, 17, 1)
        n.eor_reg(asm.native, rd, rd, 17)
      end if
    else
      if (_contains(["p", "np"], cc)) then
        _parity(asm, rd)
        if (cc == "np") then
          _imm(asm, 17, 1)
          n.eor_reg(asm.native, rd, rd, 17)
        end if
      else
        return _fail(asm, ("unsupported logical condition " + cc))
      end if
    end if
  end if
end function

function align_loop(asm, stream_base = 0, alignment = 16)
  if alignment < 4 or (alignment % 4) != 0 or (stream_base % 4) != 0 then return end if
  while ((asm.native.size + stream_base) % alignment)
    nop(asm)
  end while
end function

function nop(asm)
  n.nop(asm.native)
end function

function jmp(asm, label)
  n.jump(asm.native, label)
end function

function jmp_r64(asm, reg)
  n.br(asm.native, _r(asm, reg))
end function

function jcc(asm, cc, label)
  skip = _label(asm, "jcc")
  _condition(asm, cc)
  n.cbz(asm.native, 16, skip)
  n.jump(asm.native, label)
  mark(asm, skip)
end function

function _push(asm, reg)
  if (reg == 4) then
    _mov(asm, 23, 4)
    reg = 23
  end if
  n.sub_imm(asm.native, 4, 4, 8)
  _sync_sp(asm)
  n.str(asm.native, reg, 4)
end function

function _pop(asm, reg)
  n.ldr(asm.native, _pick((reg == 4), 23, reg), 4)
  n.add_imm(asm.native, 4, 4, 8)
  if (reg == 4) then
    _mov(asm, 4, 23)
  end if
  _sync_sp(asm)
end function

function _call(asm, label = void, reg = void)
  done = _label(asm, "return")
  if (typeof(reg) != "void") then
    _mov(asm, 25, reg)
  end if
  n.address(asm.native, 16, done)
  _push(asm, 16)
  if (typeof(label) != "void") then
    n.jump(asm.native, label)
  else
    n.br(asm.native, 25)
  end if
  mark(asm, done)
end function

function call(asm, label)
  _hooks(asm, label)
  _call(asm, label = label)
end function

function call_rax(asm)
  _hooks(asm)
  _call(asm, reg = 0)
end function

function call_membase_disp(asm, base, disp = 0)
  _hooks(asm)
  _addr(asm, base, disp)
  _load(asm, 16, 19)
  _call(asm, reg = 16)
end function

function call_rip_qword(asm, label)
  if _starts_with(label, "elfiat_runtime_") then
    call(asm, ("__darwin_" + _slice(label, len("elfiat_runtime_"), len(label))))
    return
  end if
  _hooks(asm)
  _rip_addr(asm, label)
  _load(asm, 16, 19)
  _call(asm, reg = 16)
end function

function ret(asm)
  _pop(asm, 16)
  n.br(asm.native, 16)
end function

function leave(asm)
  mov_r64_r64(asm, "rsp", "rbp")
  pop_reg(asm, "rbp")
end function

function push_reg(asm, reg)
  _push(asm, _r(asm, reg))
end function

function pop_reg(asm, reg)
  _pop(asm, _r(asm, reg))
end function

function mov_r64_imm64(asm, dst, imm)
  d = _r(asm, dst)
  _imm(asm, d, imm)
  _written(asm, d)
end function

function mov_r32_imm32(asm, dst, imm)
  mov_r64_imm64(asm, dst, (imm & 4294967295))
end function

function mov_r64_r64(asm, dst, src)
  _mov(asm, _r(asm, dst), _r(asm, src))
  _written(asm, _r(asm, dst))
end function

function mov_r32_r32(asm, dst, src)
  _mov(asm, _r(asm, dst), _r(asm, src), 32)
  _written(asm, _r(asm, dst))
end function

function mov_r8_r8(asm, dst, src)
  _result(asm, _r(asm, dst), _r(asm, src), 8)
end function

function mov_membase_disp_imm32(asm, base, disp, imm, qword = false)
  _addr(asm, base, disp)
  value = (imm & 4294967295)
  if (qword and (value & 2147483648)) then
    value = value - (1 << 32)
  end if
  _imm(asm, 21, value)
  _store(asm, 21, 19, _pick(qword, 8, 4))
end function

function mov_membase_disp_imm8(asm, base, disp, imm)
  _addr(asm, base, disp)
  _imm(asm, 21, (imm & 255))
  _store(asm, 21, 19, 1)
end function

function lea_r64_rip(asm, dst, label)
  _rip_addr(asm, label, _r(asm, dst))
  _written(asm, _r(asm, dst))
end function

function lea_r64_membase_disp(asm, dst, base, disp = 0)
  _addr(asm, base, disp)
  _mov(asm, _r(asm, dst), 19)
  _written(asm, _r(asm, dst))
end function

function lea_r64_mem_bis(asm, dst, base, index, scale = 8, disp = 0)
  _addr(asm, base, disp, index, scale)
  _mov(asm, _r(asm, dst), 19)
  _written(asm, _r(asm, dst))
end function

function mov_rax_gs_qword_28(asm)
  n.ldr(asm.native, 0, 27, 40)
end function

function mov_r10_gs_qword_28(asm)
  n.ldr(asm.native, 10, 27, 40)
end function

function mov_r11_gs_qword_28(asm)
  n.ldr(asm.native, 11, 27, 40)
end function

function mov_gs_qword_28_rax(asm)
  n.str(asm.native, 0, 27, 40)
end function

function cmp_r8_membase_disp(asm, reg8, base, disp = 0)
  _addr(asm, base, disp)
  _load(asm, 20, 19, 1)
  _alu_regs(asm, "cmp", _r(asm, reg8), 20, 8)
end function

function cmp_membase_disp_imm8(asm, base, disp, imm)
  _addr(asm, base, disp)
  _load(asm, 21, 19, 1)
  _imm(asm, 20, (imm & 255))
  _alu_regs(asm, "cmp", 21, 20, 8)
end function

function test_r64_imm32(asm, reg, imm)
  imm = imm & 4294967295
  _alu(asm, "test", reg, _pick((imm & 2147483648), (imm - (1 << 32)), imm), 64, true, false)
end function

function setcc_r8(asm, dst8, cc)
  _condition(asm, cc)
  _result(asm, _r(asm, dst8), 16, 8)
end function

function cmovcc_r64_r64(asm, cc, dst, src)
  done = _label(asm, "cmov")
  _condition(asm, cc)
  n.cbz(asm.native, 16, done)
  mov_r64_r64(asm, dst, src)
  mark(asm, done)
end function

function movzx_r32_r8(asm, dst32, src8)
  _ubfx(asm, _r(asm, dst32), _r(asm, src8), 0, 8)
  _written(asm, _r(asm, dst32))
end function

function movzx_r32_membase_disp(asm, dst32, base, disp = 0)
  _mem_load(asm, dst32, base, disp, 1, zero = true)
end function

function neg_r64(asm, reg)
  _mov(asm, 20, _r(asm, reg))
  _imm(asm, 19, 0)
  _alu_regs(asm, "sub", 19, 20, 64)
  _result(asm, _r(asm, reg), 21, 64)
end function

function inc_r64(asm, reg)
  _incdec(asm, reg, 1)
end function

function dec_r64(asm, reg)
  _incdec(asm, reg, -(1))
end function

function inc_r32(asm, reg)
  _incdec(asm, reg, 1, 32)
end function

function dec_r32(asm, reg)
  _incdec(asm, reg, -(1), 32)
end function

function _mem_incdec(asm, base, disp, delta)
  _addr(asm, base, disp, rd = 25)
  _load(asm, 21, 25)
  _incdec(asm, 21, delta)
  _store(asm, 21, 25)
end function

function inc_membase_disp_qword(asm, base, disp)
  _mem_incdec(asm, base, disp, 1)
end function

function dec_membase_disp_qword(asm, base, disp)
  _mem_incdec(asm, base, disp, -(1))
end function

function _shift(asm, op, reg, count, width = 64, variable = false)
  d = _r(asm, reg)
  _mov(asm, 19, d, width)
  if variable then
    _ubfx(asm, 20, 1, 0, _pick((width == 64), 6, 5))
  else
    _imm(asm, 20, (count & (width - 1)))
  end if
  done = _label(asm, "shift_done")
  n.cbz(asm.native, 20, done)
  _mrs(asm, 26)
  sf = _pick((width == 64), 2147483648, 0)
  if (_contains(["rol", "ror"], op)) then
    if (op == "rol") then
      n.neg(asm.native, 21, 20)
    else
      _mov(asm, 21, 20)
    end if
    _word(asm, ((((sf | 448801792) | (21 << 16)) | (19 << 5)) | 21))
    _ubfx(asm, 22, 21, _pick((op == "rol"), 0, (width - 1)), 1)
    _mov(asm, 23, 26)
    _bfi(asm, 23, 22, 29, 1)
    multi = _label(asm, "rotate_multi")
    n.sub_imm(asm.native, 25, 20, 1)
    n.cbnz(asm.native, 25, multi)
    _ubfx(asm, 25, 21, (width - 1), 1)
    if (op == "ror") then
      _ubfx(asm, 22, 21, (width - 2), 1)
    end if
    n.eor_reg(asm.native, 25, 25, 22)
    _bfi(asm, 23, 25, 28, 1)
    mark(asm, multi)
    _msr(asm, 23)
  else
    opcode = _map_get([["shl", 448798720], ["shr", 448799744], ["sar", 448800768]], op, void)
    _word(asm, ((((sf | opcode) | (20 << 16)) | (19 << 5)) | 21))
    if (op == "shl") then
      _imm(asm, 22, width)
      n.sub_reg(asm.native, 22, 22, 20)
    else
      n.sub_imm(asm.native, 22, 20, 1)
    end if
    n.lsrv(asm.native, 22, 19, 22)
    _ubfx(asm, 22, 22, 0, 1)
    _word(asm, (((sf | 1778384927) | (21 << 16)) | (21 << 5)))
    _mrs(asm, 23)
    _bfi(asm, 23, 22, 29, 1)
    multi = _label(asm, "shift_multi")
    n.sub_imm(asm.native, 25, 20, 1)
    n.cbnz(asm.native, 25, multi)
    if (op == "shl") then
      _ubfx(asm, 25, 21, (width - 1), 1)
      n.eor_reg(asm.native, 25, 25, 22)
      _bfi(asm, 23, 25, 28, 1)
    else
      if (op == "shr") then
        _ubfx(asm, 25, 19, (width - 1), 1)
        _bfi(asm, 23, 25, 28, 1)
      end if
    end if
    mark(asm, multi)
    _msr(asm, 23)
    _mov(asm, 24, 21)
  end if
  _result(asm, d, 21, width)
  mark(asm, done)
  if (width == 32) then
    _mov(asm, d, d, 32)
    _written(asm, d)
  end if
end function

function _bit(asm, value, index, setting = false)
  d = _r(asm, value)
  _mrs(asm, 22)
  _ubfx(asm, 20, _r(asm, index), 0, 6)
  n.lsrv(asm.native, 21, d, 20)
  _ubfx(asm, 21, 21, 0, 1)
  _bfi(asm, 22, 21, 29, 1)
  _msr(asm, 22)
  if setting then
    _imm(asm, 21, 1)
    n.lslv(asm.native, 21, 21, 20)
    n.orr_reg(asm.native, d, d, 21)
    _written(asm, d)
  end if
end function

function bt_r64_r64(asm, value, index)
  _bit(asm, value, index)
end function

function bts_r64_r64(asm, dst, index)
  _bit(asm, dst, index, true)
end function

function _bitscan(asm, dst, src, width, reverse)
  _mov(asm, 19, _r(asm, src), width)
  _mrs(asm, 22)
  done = _label(asm, "bitscan_done")
  empty = _label(asm, "bitscan_empty")
  n.cbz(asm.native, 19, empty)
  if not (reverse) then
    _word(asm, ((_pick((width == 64), 3670016000, 1522532352) | (19 << 5)) | 19))
  end if
  _word(asm, ((_pick((width == 64), 3670020096, 1522536448) | (19 << 5)) | 21))
  if reverse then
    _imm(asm, 20, (width - 1))
    n.sub_reg(asm.native, 21, 20, 21)
  end if
  _result(asm, _r(asm, dst), 21, width)
  _imm(asm, 20, 0)
  n.b(asm.native, done)
  mark(asm, empty)
  _imm(asm, 20, 1)
  mark(asm, done)
  _bfi(asm, 22, 20, 30, 1)
  _msr(asm, 22)
end function

function bsf_r32_r32(asm, dst, src)
  _bitscan(asm, dst, src, 32, false)
end function

function bsr_r32_r32(asm, dst, src)
  _bitscan(asm, dst, src, 32, true)
end function

function bsf_r64_r64(asm, dst, src)
  _bitscan(asm, dst, src, 64, false)
end function

function bsr_r64_r64(asm, dst, src)
  _bitscan(asm, dst, src, 64, true)
end function

function _mul_flags(asm, overflow, saved)
  _bfi(asm, saved, overflow, 29, 1)
  _bfi(asm, saved, overflow, 28, 1)
  _msr(asm, saved)
end function

function _imul(asm, dst, src, imm = void)
  d = _r(asm, dst)
  _mov(asm, 19, _r(asm, src))
  if (typeof(imm) == "void") then
    _mov(asm, 20, d)
  else
    imm = imm & 4294967295
    _imm(asm, 20, _pick((imm & 2147483648), (imm - (1 << 32)), imm))
  end if
  _mrs(asm, 26)
  _word(asm, (((2604694528 | (20 << 16)) | (19 << 5)) | 22))
  n.mul(asm.native, 21, 19, 20)
  n.asr_imm(asm.native, 23, 21, 63)
  n.cmp_reg(asm.native, 22, 23)
  n.cset(asm.native, 23, "ne")
  _mul_flags(asm, 23, 26)
  _result(asm, d, 21, 64)
end function

function imul_r64_r64(asm, dst, src)
  _imul(asm, dst, src)
end function

function imul_r64_r64_imm(asm, dst, src, imm)
  _imul(asm, dst, src, imm)
end function

function mul_r64(asm, src)
  _mov(asm, 19, _r(asm, src))
  _mrs(asm, 26)
  _word(asm, ((2613083136 | (19 << 16)) | 2))
  n.mul(asm.native, 0, 0, 19)
  n.cmp_imm(asm.native, 2, 0)
  n.cset(asm.native, 23, "ne")
  _mul_flags(asm, 23, 26)
end function

function cqo(asm)
  n.asr_imm(asm.native, 2, 0, 63)
end function

function _divide_unsigned(asm)
  valid = _label(asm, "division_valid")
  bad = _label(asm, "division_trap")
  loop_label = _label(asm, "division_loop")
  subtract = _label(asm, "division_subtract")
  nextbit = _label(asm, "division_next")
  n.cbz(asm.native, 19, bad)
  n.cmp_reg(asm.native, 21, 19)
  n.b_cond(asm.native, "lo", valid)
  mark(asm, bad)
  n.brk(asm.native, 209)
  mark(asm, valid)
  _imm(asm, 22, 64)
  mark(asm, loop_label)
  n.lsr_imm(asm.native, 23, 21, 63)
  n.lsl_imm(asm.native, 21, 21, 1)
  n.lsr_imm(asm.native, 25, 20, 63)
  n.orr_reg(asm.native, 21, 21, 25)
  n.lsl_imm(asm.native, 20, 20, 1)
  n.cbnz(asm.native, 23, subtract)
  n.cmp_reg(asm.native, 21, 19)
  n.b_cond(asm.native, "lo", nextbit)
  mark(asm, subtract)
  n.sub_reg(asm.native, 21, 21, 19)
  n.add_imm(asm.native, 20, 20, 1)
  mark(asm, nextbit)
  n.sub_imm(asm.native, 22, 22, 1)
  n.cbnz(asm.native, 22, loop_label)
end function

function div_r64(asm, src)
  _mov(asm, 19, _r(asm, src))
  _mov(asm, 20, 0)
  _mov(asm, 21, 2)
  _mrs(asm, 26)
  _divide_unsigned(asm)
  _mov(asm, 0, 20)
  _mov(asm, 2, 21)
  _msr(asm, 26)
end function

function idiv_r64(asm, src)
  _mov(asm, 19, _r(asm, src))
  _mov(asm, 20, 0)
  _mov(asm, 21, 2)
  _mrs(asm, 26)
  n.asr_imm(asm.native, 16, 21, 63)
  n.asr_imm(asm.native, 17, 19, 63)
  n.eor_reg(asm.native, 17, 17, 16)
  positive = _label(asm, "idiv_positive_dividend")
  n.cbz(asm.native, 16, positive)
  _word(asm, (((3942645760 | (20 << 16)) | (31 << 5)) | 20))
  _word(asm, (((3657433088 | (21 << 16)) | (31 << 5)) | 21))
  mark(asm, positive)
  n.asr_imm(asm.native, 23, 19, 63)
  n.eor_reg(asm.native, 19, 19, 23)
  n.sub_reg(asm.native, 19, 19, 23)
  _divide_unsigned(asm)
  qpositive = _label(asm, "idiv_positive_quotient")
  qdone = _label(asm, "idiv_quotient_done")
  valid = _label(asm, "idiv_negative_valid")
  n.cbz(asm.native, 17, qpositive)
  n.mov_imm_parts(asm.native, 22, 0, 2147483648)
  n.cmp_reg(asm.native, 20, 22)
  n.b_cond(asm.native, "ls", valid)
  n.brk(asm.native, 209)
  mark(asm, valid)
  n.neg(asm.native, 20, 20)
  n.b(asm.native, qdone)
  mark(asm, qpositive)
  n.lsr_imm(asm.native, 22, 20, 63)
  n.cbz(asm.native, 22, qdone)
  n.brk(asm.native, 209)
  mark(asm, qdone)
  rdone = _label(asm, "idiv_remainder_done")
  n.cbz(asm.native, 16, rdone)
  n.neg(asm.native, 21, 21)
  mark(asm, rdone)
  _mov(asm, 0, 20)
  _mov(asm, 2, 21)
  _msr(asm, 26)
end function

function _push_flags(asm)
  _mrs(asm, 19)
  _imm(asm, 20, 2)
  for each _loop_pair_1 in [[29, 0], [30, 6], [31, 7], [28, 11]]
    source = _loop_pair_1[0]
    target = _loop_pair_1[1]
    _ubfx(asm, 21, 19, source, 1)
    _bfi(asm, 20, 21, target, 1)
  end for
  _parity(asm)
  _bfi(asm, 20, 16, 2, 1)
  _push(asm, 20)
end function

function _pop_flags(asm)
  _pop(asm, 19)
  _imm(asm, 20, 0)
  for each _loop_pair_2 in [[0, 29], [6, 30], [7, 31], [11, 28]]
    source = _loop_pair_2[0]
    target = _loop_pair_2[1]
    _ubfx(asm, 21, 19, source, 1)
    _bfi(asm, 20, 21, target, 1)
  end for
  _ubfx(asm, 24, 19, 2, 1)
  _imm(asm, 21, 1)
  n.eor_reg(asm.native, 24, 24, 21)
  _msr(asm, 20)
end function

function _cmpxchg(asm, base, disp, src, width)
  _addr(asm, base, disp, rd = 25)
  _mov(asm, 26, 0, width)
  loop_label = _label(asm, "cas_retry")
  mismatch = _label(asm, "cas_mismatch")
  done = _label(asm, "cas_done")
  size = (width div 8)
  _barrier(asm)
  mark(asm, loop_label)
  _word(asm, ((_pick((width == 64), 3361733632, 2287991808) | (25 << 5)) | 20))
  _word(asm, ((_pick((width == 64), 3942645791, 1795162143) | (20 << 16)) | (26 << 5)))
  n.b_cond(asm.native, "ne", mismatch)
  _word(asm, (((_pick((width == 64), 3355507712, 2281765888) | (21 << 16)) | (25 << 5)) | _r(asm, src)))
  n.cbnz(asm.native, 21, loop_label)
  n.b(asm.native, done)
  mark(asm, mismatch)
  _word(asm, 3573759839)
  mark(asm, done)
  _mov(asm, 25, 20, width)
  _alu_regs(asm, "cmp", 26, 20, width)
  _mov(asm, 0, 25, width)
  _barrier(asm)
end function

function lock_cmpxchg_membase_disp_r32(asm, base, disp, src)
  _cmpxchg(asm, base, disp, src, 32)
end function

function lock_cmpxchg_membase_disp_r64(asm, base, disp, src)
  _cmpxchg(asm, base, disp, src, 64)
end function

function _atomic_update(asm, op)
  _mov(asm, 25, 0)
  _mrs(asm, 26)
  loop_label = _label(asm, "atomic_update")
  _barrier(asm)
  mark(asm, loop_label)
  _word(asm, ((3361733632 | (25 << 5)) | 19))
  if (op == "inc") then
    n.add_imm(asm.native, 20, 19, 1)
  else
    n.add_reg(asm.native, 20, 19, 10)
  end if
  _word(asm, (((3355507712 | (21 << 16)) | (25 << 5)) | 20))
  n.cbnz(asm.native, 21, loop_label)
  if (op == "inc") then
    _imm(asm, 20, 1)
  else
    _mov(asm, 20, 10)
  end if
  _alu_regs(asm, "add", 19, 20)
  if (op == "inc") then
    _carry_from(asm, 26)
  end if
  _barrier(asm)
end function

function _rep(asm, size, store = false, compare = false)
  done = _label(asm, "rep_done")
  loop_label = _label(asm, "rep_loop")
  n.cbz(asm.native, 1, done)
  mark(asm, loop_label)
  if compare then
    _load(asm, 21, 6, 1)
    _load(asm, 20, 7, 1)
    _alu_regs(asm, "cmp", 21, 20, 8)
  else
    if not (store) then
      _load(asm, 21, 6, size)
    end if
    _store(asm, _pick(store, 0, 21), 7, size)
  end if
  if not (store) then
    n.add_imm(asm.native, 6, 6, size)
  end if
  n.add_imm(asm.native, 7, 7, size)
  n.sub_imm(asm.native, 1, 1, 1)
  if compare then
    n.b_cond(asm.native, "ne", done)
  end if
  n.cbnz(asm.native, 1, loop_label)
  mark(asm, done)
end function

function rep_movsb(asm)
  _rep(asm, 1)
end function

function rep_movsq(asm)
  _rep(asm, 8)
end function

function rep_stosb(asm)
  _rep(asm, 1, true)
end function

function rep_stosq(asm)
  _rep(asm, 8, true)
end function

function repe_cmpsb(asm)
  _rep(asm, 1, false, true)
end function

function cpuid(asm)
  for each reg in [0, 1, 2, 3]
    _imm(asm, reg, 0)
  end for
end function

function xgetbv(asm)
  _imm(asm, 0, 0)
  _imm(asm, 2, 0)
end function

function _vget(asm, rd, vn, lane = 0)
  _word(asm, (((1309162496 | (lane << 20)) | (vn << 5)) | rd))
end function

function _vput(asm, vd, rn, lane = 0)
  _word(asm, (((1309154304 | (lane << 20)) | (rn << 5)) | vd))
end function

function _fp_memory(asm, load, vector, base, disp, size)
  _addr(asm, base, disp)
  _barrier(asm)
  opcode = _map_get([[4, 3170893824], [8, 4244635648], [16, 1031798784]], size, void)
  if load then
    opcode = opcode | 4194304
  end if
  _word(asm, ((opcode | (19 << 5)) | _v(asm, vector)))
  _barrier(asm)
end function

function movsd_xmm_xmm(asm, dst, src)
  _vget(asm, 23, _v(asm, src))
  _vput(asm, _v(asm, dst), 23)
end function

function movsd_xmm_membase_disp(asm, dst, base, disp = 0)
  _fp_memory(asm, true, dst, base, disp, 8)
end function

function movsd_membase_disp_xmm(asm, base, disp, src)
  _fp_memory(asm, false, src, base, disp, 8)
end function

function movss_xmm_membase_disp(asm, dst, base, disp = 0)
  _fp_memory(asm, true, dst, base, disp, 4)
end function

function movss_membase_disp_xmm(asm, base, disp, src)
  _fp_memory(asm, false, src, base, disp, 4)
end function

function movdqu_xmm_membase_disp(asm, dst, base, disp = 0)
  _fp_memory(asm, true, dst, base, disp, 16)
end function

function movdqu_membase_disp_xmm(asm, base, disp, src)
  _fp_memory(asm, false, src, base, disp, 16)
end function

function _fp_binary(asm, op, dst, src)
  d = _v(asm, dst)
  s = _v(asm, src)
  _vget(asm, 23, d, 1)
  opcode = _map_get([["add", 509618176], ["sub", 509622272], ["mul", 509609984], ["div", 509614080]], op, void)
  _word(asm, (((opcode | (s << 16)) | (d << 5)) | d))
  _vput(asm, d, 23, 1)
end function

function addsd_xmm_xmm(asm, dst, src)
  _fp_binary(asm, "add", dst, src)
end function

function subsd_xmm_xmm(asm, dst, src)
  _fp_binary(asm, "sub", dst, src)
end function

function mulsd_xmm_xmm(asm, dst, src)
  _fp_binary(asm, "mul", dst, src)
end function

function divsd_xmm_xmm(asm, dst, src)
  _fp_binary(asm, "div", dst, src)
end function

function ucomisd_xmm_xmm(asm, a, b)
  n.fcmp(asm.native, _v(asm, a), _v(asm, b))
  n.cset(asm.native, 19, "vs")
  n.cset(asm.native, 20, "mi")
  n.cset(asm.native, 21, "eq")
  n.orr_reg(asm.native, 20, 20, 19)
  n.orr_reg(asm.native, 21, 21, 19)
  n.lsl_imm(asm.native, 20, 20, 29)
  n.lsl_imm(asm.native, 21, 21, 30)
  n.orr_reg(asm.native, 20, 20, 21)
  _imm(asm, 24, 1)
  n.eor_reg(asm.native, 24, 24, 19)
  _msr(asm, 20)
end function

function cvtsi2sd_xmm_r64(asm, dst, src)
  d = _v(asm, dst)
  _vget(asm, 23, d, 1)
  n.scvtf(asm.native, d, _r(asm, src))
  _vput(asm, d, 23, 1)
end function

function cvttsd2si_r64_xmm(asm, dst, src)
  d = _r(asm, dst)
  s = _v(asm, src)
  _mrs(asm, 26)
  _vget(asm, 19, s)
  _ubfx(asm, 19, 19, 0, 63)
  n.mov_imm_parts(asm.native, 20, 0, 1138753536)
  n.cmp_reg(asm.native, 19, 20)
  ordinary = _label(asm, "fp_to_int_valid")
  done = _label(asm, "fp_to_int_done")
  n.b_cond(asm.native, "lo", ordinary)
  n.mov_imm_parts(asm.native, d, 0, 2147483648)
  n.b(asm.native, done)
  mark(asm, ordinary)
  n.fcvtzs(asm.native, d, s)
  mark(asm, done)
  _msr(asm, 26)
  _written(asm, d)
end function

function cvtsd2ss_xmm_xmm(asm, dst, src)
  d = _v(asm, dst)
  s = _v(asm, src)
  _vget(asm, 22, d)
  _vget(asm, 23, d, 1)
  _word(asm, ((509755392 | (s << 5)) | d))
  _vget(asm, 21, d)
  _bfi(asm, 22, 21, 0, 32)
  n.fmov_d_x(asm.native, d, 22)
  _vput(asm, d, 23, 1)
end function

function cvtss2sd_xmm_xmm(asm, dst, src)
  d = _v(asm, dst)
  s = _v(asm, src)
  _vget(asm, 23, d, 1)
  _word(asm, ((505593856 | (s << 5)) | d))
  _vput(asm, d, 23, 1)
end function

function roundsd_xmm_xmm_imm8(asm, dst, src, imm)
  d = _v(asm, dst)
  s = _v(asm, src)
  _vget(asm, 23, d, 1)
  opcode = _pick((imm & 4), 510115840, [509886464, 509952000, 509919232, 509984768][(imm & 3)])
  _word(asm, ((opcode | (s << 5)) | d))
  _vput(asm, d, 23, 1)
end function

function movq_xmm_r64(asm, dst, src)
  n.fmov_d_x(asm.native, _v(asm, dst), _r(asm, src))
end function

function movq_r64_xmm(asm, dst, src)
  n.fmov_x_d(asm.native, _r(asm, dst), _v(asm, src))
  _written(asm, _r(asm, dst))
end function

function movd_r32_xmm(asm, dst, src)
  _word(asm, ((505806848 | (_v(asm, src) << 5)) | _r(asm, dst)))
  _written(asm, _r(asm, dst))
end function

function _vector_binary(asm, op, dst, src1, src2)
  opcode = _map_get([["xor", 1847598080], ["and", 1310727168], ["or", 1319115776], ["eq8", 1847626752], ["eq16", 1851821056], ["zip64", 1321220096]], op, void)
  _word(asm, (((opcode | (src2 << 16)) | (src1 << 5)) | dst))
end function

function xorpd_xmm_xmm(asm, dst, src)
  _vector_binary(asm, "xor", _v(asm, dst), _v(asm, dst), _v(asm, src))
end function

function pxor_xmm_xmm(asm, dst, src)
  xorpd_xmm_xmm(asm, dst, src)
end function

function pand_xmm_xmm(asm, dst, src)
  _vector_binary(asm, "and", _v(asm, dst), _v(asm, dst), _v(asm, src))
end function

function movapd_xmm_xmm(asm, dst, src)
  _vector_binary(asm, "or", _v(asm, dst), _v(asm, src), _v(asm, src))
end function

function pcmpeqb_xmm_xmm(asm, dst, src)
  _vector_binary(asm, "eq8", _v(asm, dst), _v(asm, dst), _v(asm, src))
end function

function pcmpeqw_xmm_xmm(asm, dst, src)
  _vector_binary(asm, "eq16", _v(asm, dst), _v(asm, dst), _v(asm, src))
end function

function punpcklqdq_xmm_xmm(asm, dst, src)
  _vector_binary(asm, "zip64", _v(asm, dst), _v(asm, dst), _v(asm, src))
end function

function _movemask(asm, dst, src, upper = false)
  _vget(asm, 19, src)
  _vget(asm, 20, src, 1)
  if not (upper) then
    _imm(asm, _r(asm, dst), 0)
  end if
  index = 0
  while index < 16
    _ubfx(asm, 21, _pick((index < 8), 19, 20), (7 + ((index % 8) * 8)), 1)
    n.lsl_imm(asm.native, 21, 21, (index + _pick(upper, 16, 0)))
    n.orr_reg(asm.native, _r(asm, dst), _r(asm, dst), 21)
    index = index + 1
  end while
  _written(asm, _r(asm, dst))
end function

function pmovmskb_r32_xmm(asm, dst32, src)
  _movemask(asm, dst32, _v(asm, src))
end function

function _vector_byte_shift(asm, dst, imm, left)
  d = _v(asm, dst)
  count = ((imm & 255) * 8)
  _vget(asm, 19, d)
  _vget(asm, 20, d, 1)
  if (count >= 128) then
    _imm(asm, 19, 0)
    _imm(asm, 20, 0)
  else
    if (count >= 64) then
      if left then
        n.lsl_imm(asm.native, 20, 19, (count - 64))
        _imm(asm, 19, 0)
      else
        n.lsr_imm(asm.native, 19, 20, (count - 64))
        _imm(asm, 20, 0)
      end if
    else
      if count then
        if left then
          n.lsr_imm(asm.native, 21, 19, (64 - count))
          n.lsl_imm(asm.native, 20, 20, count)
          n.orr_reg(asm.native, 20, 20, 21)
          n.lsl_imm(asm.native, 19, 19, count)
        else
          n.lsl_imm(asm.native, 21, 20, (64 - count))
          n.lsr_imm(asm.native, 19, 19, count)
          n.orr_reg(asm.native, 19, 19, 21)
          n.lsr_imm(asm.native, 20, 20, count)
        end if
      end if
    end if
  end if
  _vput(asm, d, 19)
  _vput(asm, d, 20, 1)
end function

function psrldq_xmm_imm8(asm, dst, imm)
  _vector_byte_shift(asm, dst, imm, false)
end function

function pslldq_xmm_imm8(asm, dst, imm)
  _vector_byte_shift(asm, dst, imm, true)
end function

function vmovdqu_ymm_membase_disp(asm, dst, base, disp = 0)
  d = _v(asm, dst)
  _fp_memory(asm, true, d, base, disp, 16)
  _fp_memory(asm, true, (d + 16), base, (disp + 16), 16)
end function

function vmovdqu_membase_disp_ymm(asm, base, disp, src)
  s = _v(asm, src)
  _fp_memory(asm, false, s, base, disp, 16)
  _fp_memory(asm, false, (s + 16), base, (disp + 16), 16)
end function

function _ymm_binary(asm, op, dst, src1, src2)
  d = _v(asm, dst)
  a = _v(asm, src1)
  b = _v(asm, src2)
  _vector_binary(asm, op, d, a, b)
  _vector_binary(asm, op, (d + 16), (a + 16), (b + 16))
end function

function vpcmpeqb_ymm_ymm_ymm(asm, dst, src1, src2)
  _ymm_binary(asm, "eq8", dst, src1, src2)
end function

function vpcmpeqw_ymm_ymm_ymm(asm, dst, src1, src2)
  _ymm_binary(asm, "eq16", dst, src1, src2)
end function

function vpxor_ymm_ymm_ymm(asm, dst, src1, src2)
  _ymm_binary(asm, "xor", dst, src1, src2)
end function

function vpmovmskb_r32_ymm(asm, dst32, src)
  _movemask(asm, dst32, _v(asm, src))
  _movemask(asm, dst32, (_v(asm, src) + 16), true)
end function

function vzeroupper(asm)
  reg = 16
  while reg < 32
    _vector_binary(asm, "xor", reg, reg, reg)
    reg = reg + 1
  end while
end function

function pclmulqdq_xmm_xmm_imm8(asm, dst, src, imm)
  _vget(asm, 19, _v(asm, dst), (imm & 1))
  _vget(asm, 20, _v(asm, src), ((imm >> 4) & 1))
  _imm(asm, 21, 0)
  _imm(asm, 22, 0)
  _imm(asm, 25, 0)
  _imm(asm, 23, 64)
  loop_label = _label(asm, "clmul_loop")
  skip = _label(asm, "clmul_skip")
  mark(asm, loop_label)
  _ubfx(asm, 26, 20, 0, 1)
  n.cbz(asm.native, 26, skip)
  n.eor_reg(asm.native, 21, 21, 19)
  n.eor_reg(asm.native, 22, 22, 25)
  mark(asm, skip)
  n.lsr_imm(asm.native, 26, 19, 63)
  n.lsl_imm(asm.native, 25, 25, 1)
  n.orr_reg(asm.native, 25, 25, 26)
  n.lsl_imm(asm.native, 19, 19, 1)
  n.lsr_imm(asm.native, 20, 20, 1)
  n.sub_imm(asm.native, 23, 23, 1)
  n.cbnz(asm.native, 23, loop_label)
  _vput(asm, _v(asm, dst), 21)
  _vput(asm, _v(asm, dst), 22, 1)
end function

function _crc32(asm, dst, base, disp, size)
  _addr(asm, base, disp)
  _load(asm, 20, 19, size)
  _mov(asm, 19, _r(asm, dst), 32)
  _imm(asm, 22, 2197175160)
  _loop_index_5 = 0
  while _loop_index_5 < size
    _ubfx(asm, 21, 20, 0, 8)
    n.eor_reg(asm.native, 19, 19, 21)
    _loop_index_6 = 0
    while _loop_index_6 < 8
      _ubfx(asm, 21, 19, 0, 1)
      n.neg(asm.native, 21, 21)
      n.and_reg(asm.native, 21, 21, 22)
      n.lsr_imm(asm.native, 19, 19, 1)
      n.eor_reg(asm.native, 19, 19, 21)
      _loop_index_6 = _loop_index_6 + 1
    end while
    n.lsr_imm(asm.native, 20, 20, 8)
    _loop_index_5 = _loop_index_5 + 1
  end while
  _mov(asm, _r(asm, dst), 19, 32)
  _written(asm, _r(asm, dst))
end function

function crc32_r64_membase_disp(asm, dst64, base, disp = 0)
  _crc32(asm, dst64, base, disp, 8)
end function

function crc32_r32_membase_disp8(asm, dst32, base, disp = 0)
  _crc32(asm, dst32, base, disp, 1)
end function

function je(asm, label)
  jcc(asm, "e", label)
end function

function jz(asm, label)
  jcc(asm, "z", label)
end function

function jne(asm, label)
  jcc(asm, "ne", label)
end function

function jnz(asm, label)
  jcc(asm, "nz", label)
end function

function jl(asm, label)
  jcc(asm, "l", label)
end function

function jle(asm, label)
  jcc(asm, "le", label)
end function

function jg(asm, label)
  jcc(asm, "g", label)
end function

function jge(asm, label)
  jcc(asm, "ge", label)
end function

function jb(asm, label)
  jcc(asm, "b", label)
end function

function jbe(asm, label)
  jcc(asm, "be", label)
end function

function ja(asm, label)
  jcc(asm, "a", label)
end function

function jae(asm, label)
  jcc(asm, "ae", label)
end function

function mov_rax_rsp_disp8(asm, disp)
  mov_r64_membase_disp(asm, "rax", "rsp", disp)
end function

function mov_rsp_disp8_rax(asm, disp)
  mov_membase_disp_r64(asm, "rsp", disp, "rax")
end function

function mov_rax_rsp_disp32(asm, disp)
  mov_r64_membase_disp(asm, "rax", "rsp", disp)
end function

function mov_rsp_disp32_rax(asm, disp)
  mov_membase_disp_r64(asm, "rsp", disp, "rax")
end function

function push_rbx(asm)
  push_reg(asm, "rbx")
end function

function pop_rbx(asm)
  pop_reg(asm, "rbx")
end function

function push_r12(asm)
  push_reg(asm, "r12")
end function

function pop_r12(asm)
  pop_reg(asm, "r12")
end function

function push_r13(asm)
  push_reg(asm, "r13")
end function

function pop_r13(asm)
  pop_reg(asm, "r13")
end function

function push_r14(asm)
  push_reg(asm, "r14")
end function

function pop_r14(asm)
  pop_reg(asm, "r14")
end function

function push_r15(asm)
  push_reg(asm, "r15")
end function

function pop_r15(asm)
  pop_reg(asm, "r15")
end function

function push_rbp(asm)
  push_reg(asm, "rbp")
end function

function pop_rbp(asm)
  pop_reg(asm, "rbp")
end function

function mov_rbp_rsp(asm)
  mov_r64_r64(asm, "rbp", "rsp")
end function

function cmp_r64_imm32(asm, reg, imm)
  cmp_r64_imm(asm, reg, imm)
end function

function cmp_r32_imm32(asm, reg, imm)
  cmp_r32_imm(asm, reg, imm)
end function

function mov_rax_imm64(asm, imm)
  mov_r64_imm64(asm, "rax", imm)
end function

function mov_rcx_imm32(asm, imm)
  mov_r32_imm32(asm, "ecx", imm)
end function

function mov_r8d_imm32(asm, imm)
  mov_r32_imm32(asm, "r8d", imm)
end function

function mov_r9d_imm32(asm, imm)
  mov_r32_imm32(asm, "r9d", imm)
end function

function mov_rbx_rax(asm)
  mov_r64_r64(asm, "rbx", "rax")
end function

function mov_rcx_rbx(asm)
  mov_r64_r64(asm, "rcx", "rbx")
end function

function mov_rdx_rax(asm)
  mov_r64_r64(asm, "rdx", "rax")
end function

function mov_r10_rax(asm)
  mov_r64_r64(asm, "r10", "rax")
end function

function mov_r11_rax(asm)
  mov_r64_r64(asm, "r11", "rax")
end function

function mov_rax_r10(asm)
  mov_r64_r64(asm, "rax", "r10")
end function

function mov_rax_r11(asm)
  mov_r64_r64(asm, "rax", "r11")
end function

function add_rax_r10(asm)
  add_r64_r64(asm, "rax", "r10")
end function

function sub_rax_r11(asm)
  sub_r64_r64(asm, "rax", "r11")
end function

function add_rax_imm8(asm, imm)
  add_r64_imm(asm, "rax", imm)
end function

function sub_rax_imm8(asm, imm)
  sub_r64_imm(asm, "rax", imm)
end function

function and_rax_imm8(asm, imm)
  and_r64_imm(asm, "rax", imm)
end function

function or_rax_imm8(asm, imm)
  or_r64_imm(asm, "rax", imm)
end function

function sar_rax_imm8(asm, imm)
  sar_r64_imm8(asm, "rax", imm)
end function

function shl_rax_imm8(asm, imm)
  shl_r64_imm8(asm, "rax", imm)
end function

function neg_rax(asm)
  neg_r64(asm, "rax")
end function

function add_rcx_imm8(asm, imm)
  add_r64_imm(asm, "rcx", imm)
end function

function add_rcx_imm32(asm, imm)
  add_r64_imm(asm, "rcx", imm)
end function

function cmp_rax_r10(asm)
  cmp_r64_r64(asm, "rax", "r10")
end function

function cmp_rax_imm8(asm, imm)
  cmp_r64_imm(asm, "rax", imm)
end function

function cmp_rax_imm32(asm, imm)
  cmp_r64_imm(asm, "rax", imm)
end function

function test_rax_imm32(asm, imm)
  test_r64_imm32(asm, "rax", imm)
end function

function setcc_al(asm, cc)
  setcc_r8(asm, "al", cc)
end function

function movzx_eax_al(asm)
  movzx_r32_r8(asm, "eax", "al")
end function

function mov_r8d_edx(asm)
  mov_r32_r32(asm, "r8d", "edx")
end function

function mov_qword_ptr_rsp20_rax_zero(asm)
  xor_r32_r32(asm, "eax", "eax")
  mov_membase_disp_r64(asm, "rsp", 32, "rax")
end function

function xor_ecx_ecx(asm)
  xor_r32_r32(asm, "ecx", "ecx")
end function

function xor_eax_eax(asm)
  xor_r32_r32(asm, "eax", "eax")
end function

function add_r8_r8(asm, dst, src)
  _alu(asm, "add", dst, src, 8, false, true)
end function

function add_r8_imm(asm, dst, imm)
  _alu(asm, "add", dst, imm, 8, true, true)
end function

function add_r8_imm8(asm, dst, imm)
  _alu(asm, "add", dst, imm, 8, true, true)
end function

function add_r8_imm32(asm, dst, imm)
  _alu(asm, "add", dst, imm, 8, true, true)
end function

function sub_r8_r8(asm, dst, src)
  _alu(asm, "sub", dst, src, 8, false, true)
end function

function sub_r8_imm(asm, dst, imm)
  _alu(asm, "sub", dst, imm, 8, true, true)
end function

function sub_r8_imm8(asm, dst, imm)
  _alu(asm, "sub", dst, imm, 8, true, true)
end function

function sub_r8_imm32(asm, dst, imm)
  _alu(asm, "sub", dst, imm, 8, true, true)
end function

function and_r8_r8(asm, dst, src)
  _alu(asm, "and", dst, src, 8, false, true)
end function

function and_r8_imm(asm, dst, imm)
  _alu(asm, "and", dst, imm, 8, true, true)
end function

function and_r8_imm8(asm, dst, imm)
  _alu(asm, "and", dst, imm, 8, true, true)
end function

function and_r8_imm32(asm, dst, imm)
  _alu(asm, "and", dst, imm, 8, true, true)
end function

function or_r8_r8(asm, dst, src)
  _alu(asm, "or", dst, src, 8, false, true)
end function

function or_r8_imm(asm, dst, imm)
  _alu(asm, "or", dst, imm, 8, true, true)
end function

function or_r8_imm8(asm, dst, imm)
  _alu(asm, "or", dst, imm, 8, true, true)
end function

function or_r8_imm32(asm, dst, imm)
  _alu(asm, "or", dst, imm, 8, true, true)
end function

function xor_r8_r8(asm, dst, src)
  _alu(asm, "xor", dst, src, 8, false, true)
end function

function xor_r8_imm(asm, dst, imm)
  _alu(asm, "xor", dst, imm, 8, true, true)
end function

function xor_r8_imm8(asm, dst, imm)
  _alu(asm, "xor", dst, imm, 8, true, true)
end function

function xor_r8_imm32(asm, dst, imm)
  _alu(asm, "xor", dst, imm, 8, true, true)
end function

function cmp_r8_r8(asm, dst, src)
  _alu(asm, "cmp", dst, src, 8, false, false)
end function

function cmp_r8_imm(asm, dst, imm)
  _alu(asm, "cmp", dst, imm, 8, true, false)
end function

function cmp_r8_imm8(asm, dst, imm)
  _alu(asm, "cmp", dst, imm, 8, true, false)
end function

function cmp_r8_imm32(asm, dst, imm)
  _alu(asm, "cmp", dst, imm, 8, true, false)
end function

function test_r8_r8(asm, dst, src)
  _alu(asm, "test", dst, src, 8, false, false)
end function

function test_r8_imm(asm, dst, imm)
  _alu(asm, "test", dst, imm, 8, true, false)
end function

function test_r8_imm8(asm, dst, imm)
  _alu(asm, "test", dst, imm, 8, true, false)
end function

function test_r8_imm32(asm, dst, imm)
  _alu(asm, "test", dst, imm, 8, true, false)
end function

function add_r32_r32(asm, dst, src)
  _alu(asm, "add", dst, src, 32, false, true)
end function

function add_r32_imm(asm, dst, imm)
  _alu(asm, "add", dst, imm, 32, true, true)
end function

function add_r32_imm8(asm, dst, imm)
  _alu(asm, "add", dst, imm, 32, true, true)
end function

function add_r32_imm32(asm, dst, imm)
  _alu(asm, "add", dst, imm, 32, true, true)
end function

function sub_r32_r32(asm, dst, src)
  _alu(asm, "sub", dst, src, 32, false, true)
end function

function sub_r32_imm(asm, dst, imm)
  _alu(asm, "sub", dst, imm, 32, true, true)
end function

function sub_r32_imm8(asm, dst, imm)
  _alu(asm, "sub", dst, imm, 32, true, true)
end function

function sub_r32_imm32(asm, dst, imm)
  _alu(asm, "sub", dst, imm, 32, true, true)
end function

function and_r32_r32(asm, dst, src)
  _alu(asm, "and", dst, src, 32, false, true)
end function

function and_r32_imm(asm, dst, imm)
  _alu(asm, "and", dst, imm, 32, true, true)
end function

function and_r32_imm8(asm, dst, imm)
  _alu(asm, "and", dst, imm, 32, true, true)
end function

function and_r32_imm32(asm, dst, imm)
  _alu(asm, "and", dst, imm, 32, true, true)
end function

function or_r32_r32(asm, dst, src)
  _alu(asm, "or", dst, src, 32, false, true)
end function

function or_r32_imm(asm, dst, imm)
  _alu(asm, "or", dst, imm, 32, true, true)
end function

function or_r32_imm8(asm, dst, imm)
  _alu(asm, "or", dst, imm, 32, true, true)
end function

function or_r32_imm32(asm, dst, imm)
  _alu(asm, "or", dst, imm, 32, true, true)
end function

function xor_r32_r32(asm, dst, src)
  _alu(asm, "xor", dst, src, 32, false, true)
end function

function xor_r32_imm(asm, dst, imm)
  _alu(asm, "xor", dst, imm, 32, true, true)
end function

function xor_r32_imm8(asm, dst, imm)
  _alu(asm, "xor", dst, imm, 32, true, true)
end function

function xor_r32_imm32(asm, dst, imm)
  _alu(asm, "xor", dst, imm, 32, true, true)
end function

function cmp_r32_r32(asm, dst, src)
  _alu(asm, "cmp", dst, src, 32, false, false)
end function

function cmp_r32_imm(asm, dst, imm)
  _alu(asm, "cmp", dst, imm, 32, true, false)
end function

function cmp_r32_imm8(asm, dst, imm)
  _alu(asm, "cmp", dst, imm, 32, true, false)
end function

function test_r32_r32(asm, dst, src)
  _alu(asm, "test", dst, src, 32, false, false)
end function

function test_r32_imm(asm, dst, imm)
  _alu(asm, "test", dst, imm, 32, true, false)
end function

function test_r32_imm8(asm, dst, imm)
  _alu(asm, "test", dst, imm, 32, true, false)
end function

function test_r32_imm32(asm, dst, imm)
  _alu(asm, "test", dst, imm, 32, true, false)
end function

function add_r64_r64(asm, dst, src)
  _alu(asm, "add", dst, src, 64, false, true)
end function

function add_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "add", dst, imm, 64, true, true)
end function

function add_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "add", dst, imm, 64, true, true)
end function

function add_r64_imm32(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "add", dst, imm, 64, true, true)
end function

function sub_r64_r64(asm, dst, src)
  _alu(asm, "sub", dst, src, 64, false, true)
end function

function sub_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "sub", dst, imm, 64, true, true)
end function

function sub_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "sub", dst, imm, 64, true, true)
end function

function sub_r64_imm32(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "sub", dst, imm, 64, true, true)
end function

function and_r64_r64(asm, dst, src)
  _alu(asm, "and", dst, src, 64, false, true)
end function

function and_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "and", dst, imm, 64, true, true)
end function

function and_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "and", dst, imm, 64, true, true)
end function

function and_r64_imm32(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "and", dst, imm, 64, true, true)
end function

function or_r64_r64(asm, dst, src)
  _alu(asm, "or", dst, src, 64, false, true)
end function

function or_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "or", dst, imm, 64, true, true)
end function

function or_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "or", dst, imm, 64, true, true)
end function

function or_r64_imm32(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "or", dst, imm, 64, true, true)
end function

function xor_r64_r64(asm, dst, src)
  _alu(asm, "xor", dst, src, 64, false, true)
end function

function xor_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "xor", dst, imm, 64, true, true)
end function

function xor_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "xor", dst, imm, 64, true, true)
end function

function xor_r64_imm32(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "xor", dst, imm, 64, true, true)
end function

function cmp_r64_r64(asm, dst, src)
  _alu(asm, "cmp", dst, src, 64, false, false)
end function

function cmp_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "cmp", dst, imm, 64, true, false)
end function

function cmp_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "cmp", dst, imm, 64, true, false)
end function

function test_r64_r64(asm, dst, src)
  _alu(asm, "test", dst, src, 64, false, false)
end function

function test_r64_imm(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "test", dst, imm, 64, true, false)
end function

function test_r64_imm8(asm, dst, imm)
  imm = imm & 0xFFFFFFFF
  if (imm & 0x80000000) != 0 then imm = imm - 0x100000000 end if
  _alu(asm, "test", dst, imm, 64, true, false)
end function

function mov_r8_membase_disp(asm, dst, base, disp = 0)
  _mem_load(asm, dst, base, disp, 1)
end function

function mov_membase_disp_r8(asm, base, disp, src)
  _mem_store(asm, base, disp, src, 1)
end function

function mov_r16_membase_disp(asm, dst, base, disp = 0)
  _mem_load(asm, dst, base, disp, 2)
end function

function mov_membase_disp_r16(asm, base, disp, src)
  _mem_store(asm, base, disp, src, 2)
end function

function mov_r32_membase_disp(asm, dst, base, disp = 0)
  _mem_load(asm, dst, base, disp, 4)
end function

function mov_membase_disp_r32(asm, base, disp, src)
  _mem_store(asm, base, disp, src, 4)
end function

function mov_r64_membase_disp(asm, dst, base, disp = 0)
  _mem_load(asm, dst, base, disp, 8)
end function

function mov_membase_disp_r64(asm, base, disp, src)
  _mem_store(asm, base, disp, src, 8)
end function

function mov_r32_mem_bis(asm, dst, base, index, scale = 8, disp = 0)
  _mem_load(asm, dst, base, disp, 4, index, scale)
end function

function mov_mem_bis_r32(asm, base, index, scale, disp, src)
  _mem_store(asm, base, disp, src, 4, index, scale)
end function

function mov_r64_mem_bis(asm, dst, base, index, scale = 8, disp = 0)
  _mem_load(asm, dst, base, disp, 8, index, scale)
end function

function mov_mem_bis_r64(asm, base, index, scale, disp, src)
  _mem_store(asm, base, disp, src, 8, index, scale)
end function

function lea_rax_rip(asm, label)
  lea_r64_rip(asm, 0, label)
end function

function mov_rax_rip_qword(asm, label)
  _rip_load(asm, 0, label)
end function

function mov_rip_qword_rax(asm, label)
  _rip_store(asm, 0, label)
end function

function lea_rdx_rip(asm, label)
  lea_r64_rip(asm, 2, label)
end function

function mov_rdx_rip_qword(asm, label)
  _rip_load(asm, 2, label)
end function

function mov_rip_qword_rdx(asm, label)
  _rip_store(asm, 2, label)
end function

function lea_r8_rip(asm, label)
  lea_r64_rip(asm, 8, label)
end function

function mov_r8_rip_qword(asm, label)
  _rip_load(asm, 8, label)
end function

function mov_rip_qword_r8(asm, label)
  _rip_store(asm, 8, label)
end function

function lea_r9_rip(asm, label)
  lea_r64_rip(asm, 9, label)
end function

function mov_r9_rip_qword(asm, label)
  _rip_load(asm, 9, label)
end function

function mov_rip_qword_r9(asm, label)
  _rip_store(asm, 9, label)
end function

function lea_r11_rip(asm, label)
  lea_r64_rip(asm, 11, label)
end function

function mov_r11_rip_qword(asm, label)
  _rip_load(asm, 11, label)
end function

function mov_rip_qword_r11(asm, label)
  _rip_store(asm, 11, label)
end function

function mov_eax_rip_dword(asm, label)
  _rip_load(asm, 0, label, 4)
end function

function mov_rip_dword_eax(asm, label)
  _rip_store(asm, 0, label, 4)
end function

function shl_r32_imm8(asm, reg, imm)
  _shift(asm, "shl", reg, imm, 32)
end function

function shl_r32_cl(asm, reg)
  _shift(asm, "shl", reg, 0, 32, true)
end function

function shr_r32_imm8(asm, reg, imm)
  _shift(asm, "shr", reg, imm, 32)
end function

function shr_r32_cl(asm, reg)
  _shift(asm, "shr", reg, 0, 32, true)
end function

function sar_r32_imm8(asm, reg, imm)
  _shift(asm, "sar", reg, imm, 32)
end function

function sar_r32_cl(asm, reg)
  _shift(asm, "sar", reg, 0, 32, true)
end function

function rol_r32_imm8(asm, reg, imm)
  _shift(asm, "rol", reg, imm, 32)
end function

function rol_r32_cl(asm, reg)
  _shift(asm, "rol", reg, 0, 32, true)
end function

function ror_r32_imm8(asm, reg, imm)
  _shift(asm, "ror", reg, imm, 32)
end function

function ror_r32_cl(asm, reg)
  _shift(asm, "ror", reg, 0, 32, true)
end function

function shl_r64_imm8(asm, reg, imm)
  _shift(asm, "shl", reg, imm, 64)
end function

function shl_r64_cl(asm, reg)
  _shift(asm, "shl", reg, 0, 64, true)
end function

function shr_r64_imm8(asm, reg, imm)
  _shift(asm, "shr", reg, imm, 64)
end function

function shr_r64_cl(asm, reg)
  _shift(asm, "shr", reg, 0, 64, true)
end function

function sar_r64_imm8(asm, reg, imm)
  _shift(asm, "sar", reg, imm, 64)
end function

function sar_r64_cl(asm, reg)
  _shift(asm, "sar", reg, 0, 64, true)
end function

function rol_r64_imm8(asm, reg, imm)
  _shift(asm, "rol", reg, imm, 64)
end function

function rol_r64_cl(asm, reg)
  _shift(asm, "rol", reg, 0, 64, true)
end function

function ror_r64_imm8(asm, reg, imm)
  _shift(asm, "ror", reg, imm, 64)
end function

function ror_r64_cl(asm, reg)
  _shift(asm, "ror", reg, 0, 64, true)
end function

function mov_r64_u64_hi_lo_exact(asm, dst, hi32, lo32)
  n.mov_imm_parts(asm.native, _r(asm, dst), lo32 & 0xFFFFFFFF, hi32 & 0xFFFFFFFF)
  _written(asm, _r(asm, dst))
end function

function mov_r64_tagged_int(asm, dst, value)
  lo = ((value & 0x1FFFFFFF) << 3) | 1
  hi = (value >> 29) & 0xFFFFFFFF
  mov_r64_u64_hi_lo_exact(asm, dst, hi, lo)
end function

function _bytes_match(data, values)
  if len(data) != len(values) then return false end if
  i = 0
  while i < len(values)
    if data[i] != values[i] then return false end if
    i = i + 1
  end while
  return true
end function

function emit(asm, data)
  if _bytes_match(data, [0xF3, 0x90]) then
    n.yield_hint(asm.native)
  else if _bytes_match(data, [0x0F, 0x0B]) then
    n.brk(asm.native, 0xBAD)
  else if _bytes_match(data, [0x0F, 0x05]) then
    call(asm, "__darwin_syscall")
  else if _bytes_match(data, [0x9C]) then
    _push_flags(asm)
  else if _bytes_match(data, [0x9D]) then
    _pop_flags(asm)
  else if _bytes_match(data, [0xF0, 0x48, 0xFF, 0]) or _bytes_match(data, [0x48, 0xFF, 0]) then
    _atomic_update(asm, "inc")
  else if _bytes_match(data, [0xF0, 0x4C, 0x01, 0x10]) or _bytes_match(data, [0x4C, 0x01, 0x10]) then
    _atomic_update(asm, "add")
  else
    _fail(asm, "Unsupported compiler-owned raw sequence for ARM64")
  end if
  return sync(asm)
end function
