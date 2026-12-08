// Byte-for-byte companion of tests/test_arm64_runtime_primitives.py.
import mlc.arm64 as a

function main(args)
  enc = a.new()
  a.alu_reg(enc, 0, 1, 2, "add", 32, true)
  a.alu_reg(enc, 0, 1, 2, "sub", 64, true)
  a.alu_reg(enc, 0, 1, 2, "and", 32, true)
  a.bitfield(enc, 3, 4, 0, 8, true)
  a.csel(enc, 5, 6, 7, "ne")
  a.umulh(enc, 8, 9, 10)
  a.smulh(enc, 11, 12, 13)
  a.clz(enc, 0, 1)
  a.rbit(enc, 2, 3, 32)
  a.mrs_nzcv(enc, 16)
  a.msr_nzcv(enc, 17)
  a.ldr_fp(enc, 0, 31, 16, 8)
  a.str_fp(enc, 1, 31, 32, 16)
  a.ldr_fp(enc, 2, 29, -8, 4)
  a.fmov(enc, 2, 3)
  a.fmov(enc, 4, 5, 32)
  a.fmov_s_w(enc, 6, 7)
  a.fmov_w_s(enc, 8, 9)
  a.fcvt_s_d(enc, 10, 11)
  a.fcvt_d_s(enc, 12, 13)
  a.fneg(enc, 14, 15)
  a.fabs(enc, 16, 17)
  a.fsqrt(enc, 18, 19)
  a.ldar(enc, 0, 1)
  a.stlr(enc, 2, 3, 4)
  a.ldaxr(enc, 4, 5)
  a.stlxr(enc, 6, 7, 8)
  a.dmb_ish(enc)
  a.clrex(enc)
  a.yield_hint(enc)
  data = try(a.finish(enc, 0, [], []))
  if typeof(data) != "bytes" then print enc.error_message; return 1 end if
  digits = "0123456789abcdef"
  result = ""
  index = 0
  while index < len(data)
    result = result + digits[(data[index] >> 4) & 15] + digits[data[index] & 15]
    index = index + 1
  end while
  print result
  enc = a.new()
  a.jump(enc, "near")
  a.mark(enc, "near")
  a.jump(enc, "forward")
  a.jump(enc, "backward")
  data = try(a.finish(enc, 0x100000000, ["forward", "backward"], [0x120000124, 0xE0000124]))
  if typeof(data) != "bytes" then print enc.error_message; return 1 end if
  result = ""
  index = 0
  while index < len(data)
    result = result + digits[(data[index] >> 4) & 15] + digits[data[index] & 15]
    index = index + 1
  end while
  print result
  return 0
end function
