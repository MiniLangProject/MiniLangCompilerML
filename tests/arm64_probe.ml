// Cross-implementation opcode/fixup probe. Build and execute on an existing
// supported host; its stdout must equal the Python Arm64 fixture's hex bytes.
import mlc.arm64 as a

function main(args)
  enc = a.new()
  a.mark(enc, "entry")
  a.stp_pre(enc, 29, 30, 31, -16)
  a.mov_reg(enc, 29, 31)
  a.sub_imm(enc, 31, 31, 32)
  a.mov_imm(enc, 0, 42)
  a.mov_imm(enc, 1, -7)
  a.mov_imm_parts(enc, 2, 0x89ABCDEF, 0xFEDCBA98)
  a.mov_reg(enc, 3, 0)
  a.add_reg(enc, 4, 0, 3)
  a.sub_reg(enc, 5, 4, 0)
  a.add_imm(enc, 6, 5, 4096)
  a.and_reg(enc, 7, 5, 4)
  a.orr_reg(enc, 8, 7, 1)
  a.eor_reg(enc, 9, 8, 2)
  a.mul(enc, 10, 4, 5)
  a.sdiv(enc, 11, 10, 4)
  a.udiv(enc, 12, 10, 4)
  a.msub(enc, 13, 11, 4, 10)
  a.neg(enc, 14, 1)
  a.lslv(enc, 15, 5, 3)
  a.lsrv(enc, 16, 5, 3)
  a.asrv(enc, 17, 1, 3)
  a.lsl_imm(enc, 19, 0, 3)
  a.lsr_imm(enc, 20, 2, 63)
  a.asr_imm(enc, 21, 1, 63)
  a.cmp_reg(enc, 0, 1)
  a.cmp_imm(enc, 0, 42)
  a.tst_reg(enc, 0, 1)
  a.cset(enc, 22, "eq")
  a.str(enc, 0, 31, 8, 8)
  a.ldr(enc, 23, 31, 8, 8)
  a.str(enc, 0, 29, -7, 1)
  a.ldr(enc, 24, 29, -7, 1)
  a.ldr(enc, 25, 29, 2, 2)
  a.str(enc, 0, 29, 4, 4)
  a.b_cond(enc, "eq", "done")
  a.cbz(enc, 0, "done")
  a.cbnz(enc, 1, "entry")
  a.bl(enc, "callee")
  a.b(enc, "done")
  a.mark(enc, "callee")
  a.address(enc, 0, "string")
  a.load_address(enc, 16, "got")
  a.blr(enc, 16)
  a.fmov_d_x(enc, 0, 0)
  a.fmov_x_d(enc, 0, 0)
  a.fadd(enc, 0, 1, 2)
  a.fsub(enc, 3, 4, 5)
  a.fmul(enc, 6, 7, 8)
  a.fdiv(enc, 9, 10, 11)
  a.fcmp(enc, 0, 1)
  a.scvtf(enc, 2, 3)
  a.fcvtzs(enc, 4, 5)
  a.ret(enc)
  a.mark(enc, "done")
  a.add_imm(enc, 31, 31, 32)
  a.ldp_post(enc, 29, 30, 31, 16)
  a.ret(enc)
  data = try(a.finish(enc, 0x100004000, ["string", "got"], [0x100003FED, 0x100010018]))
  if typeof(data) != "bytes" then
    print "ARM64 probe failed"
    print enc.error_message
    print typeof(data)
    if typeof(data) == "error" then print data.message end if
    return 1
  end if
  digits = "0123456789abcdef"
  hex = ""
  for i = 0 to len(data) - 1
    hex = hex + digits[(data[i] >> 4) & 15] + digits[data[i] & 15]
  end for
  print hex
  return 0
end function
