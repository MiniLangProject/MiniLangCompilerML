// Native logical-assembler smoke and metadata contract. The Python test emits
// the same operations independently and compares the resolved A64 bytes.
import mlc.asm as a

struct LiveTemporary
  reg,
  off,
  dirty,
end struct

function main(args)
  asm = a.new_arm64()
  asm.record_calls = true
  a.mark(asm, "entry")
  a.mov_r64_imm64(asm, "rax", -7)
  a.mov_r32_imm32(asm, "r11d", 0xFFFFFFFF)
  a.mov_r64_u64_hi_lo_exact(asm, "r10", 0xFEDCBA98, 0x89ABCDEF)
  a.mov_r64_tagged_int(asm, "rdx", 1152921504606846975)
  a.mov_r64_r64(asm, "rsp", "rbp")
  a.push_reg(asm, "rax")
  a.pop_reg(asm, "r8")
  a.add_r64_r64(asm, "r8", "rax")
  a.sub_r32_imm(asm, "r11d", 3)
  a.cmp_r64_imm(asm, "rax", -1)
  a.setcc_r8(asm, "be", "al")
  a.mov_membase_disp_r64(asm, "rbp", -16, "r8")
  a.mov_r64_membase_disp(asm, "rdx", "rbp", -16)
  a.mov_r64_mem_bis(asm, "r9", "rbp", "rcx", 8, 24)
  a.mov_rax_rip_qword(asm, "gc_tmp0")
  a.lea_r64_rip(asm, "r11", "data")
  a.jcc(asm, "np", "done")
  a.shl_r64_imm8(asm, "r8", 3)
  a.sar_r64_cl(asm, "r9")
  a.imul_r64_r64_imm(asm, "rax", "r8", -17)
  a.imul_r64_r64_imm(asm, "rax", "r8", 0)
  a.lea_r64_mem_bis(asm, "rdx", "r8", 0, 2, 4)
  a.mul_r64(asm, "r8")
  a.cqo(asm)
  a.idiv_r64(asm, "r9")
  a.movq_xmm_r64(asm, "xmm0", "rax")
  a.cvtsi2sd_xmm_r64(asm, "xmm1", "rdx")
  a.addsd_xmm_xmm(asm, "xmm0", "xmm1")
  a.ucomisd_xmm_xmm(asm, "xmm0", "xmm1")
  a.cvttsd2si_r64_xmm(asm, "rax", "xmm0")
  a.cvtsd2ss_xmm_xmm(asm, "xmm2", "xmm0")
  a.cvtss2sd_xmm_xmm(asm, "xmm3", "xmm2")
  a.roundsd_xmm_xmm_imm8(asm, "xmm4", "xmm3", 3)
  a.movdqu_xmm_membase_disp(asm, "xmm5", "rbp", -48)
  a.pcmpeqb_xmm_xmm(asm, "xmm4", "xmm5")
  a.pmovmskb_r32_xmm(asm, "eax", "xmm4")
  a.pclmulqdq_xmm_xmm_imm8(asm, "xmm4", "xmm5", 17)
  a.crc32_r32_membase_disp8(asm, "eax", "rbp", -3)
  a.lock_cmpxchg_membase_disp_r64(asm, "rbp", -8, "r8")
  a.rep_movsq(asm)
  a.emit(asm, [0x9C])
  a.emit(asm, [0x9D])
  a.emit(asm, [0xF3, 0x90])
  a.emit(asm, [0xF0, 0x48, 0xFF, 0])
  a.lea_rax_rip(asm, "fn_helper")
  a.call_rax(asm)
  tmp = LiveTemporary("r8", 32, true)
  asm.before_call_live_temps = [tmp]
  a.call(asm, "fn_helper")
  a.call_rip_qword(asm, "elfiat_runtime_write")
  a.mark(asm, "done")
  a.ret(asm)
  a.mark(asm, "fn_helper")
  a.ret(asm)
  a.mark(asm, "__darwin_write")
  a.ret(asm)
  data = try(a.finish_native(asm, 0x100004000, ["data"], [0x100123456]))
  if typeof(data) != "bytes" then
    print "FAIL: " + asm.native.error_message
    if typeof(data) == "error" then print data.message end if
    return 1
  end if
  if asm.size != len(data) or tmp.dirty then
    print "FAIL: native size or root spill tracking"
    return 1
  end if
  calls = a.get_calls(asm)
  helpers = a.get_tracked_helpers(asm)
  if len(calls) != 2 or calls[0] != "fn_helper" or calls[1] != "__darwin_write" or len(helpers) != 1 or helpers[0] != "fn_helper" then
    print "FAIL: native helper or call tracking"
    return 1
  end if
  digits = "0123456789abcdef"
  text = ""
  i = 0
  while i < len(data)
    text = text + digits[(data[i] >> 4) & 15] + digits[data[i] & 15]
    i = i + 1
  end while
  print text
  return 0
end function
