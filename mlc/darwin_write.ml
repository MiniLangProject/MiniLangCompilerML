//! Complete-write service for managed console and file output.
// Source externs retain C write semantics. This private service retries EINTR
// and short writes so one managed WriteFile operation never silently truncates.
package mlc.darwin_write
import mlc.asm as a

function emit_write_all(state)
  asm = state.asm
  a.mark(asm, "__darwin_write")
  a.emit(asm, [0x9C])
  for each register in ["rsi", "rdx", "r12", "r13"] a.push_reg(asm, register) end for
  a.mov_r64_r64(asm, "r12", "rdx")
  a.xor_r32_r32(asm, "r13d", "r13d")
  a.mark(asm, "__darwin_write_loop")
  a.test_r64_r64(asm, "r12", "r12")
  a.je(asm, "__darwin_write_complete")
  a.mov_r64_r64(asm, "rdx", "r12")
  a.call(asm, "__darwin_write_once")
  a.cmp_r64_imm(asm, "rax", -4)
  a.je(asm, "__darwin_write_loop")
  a.test_r64_r64(asm, "rax", "rax")
  a.jl(asm, "__darwin_write_failed")
  a.je(asm, "__darwin_write_no_progress")
  a.cmp_r64_r64(asm, "rax", "r12")
  a.ja(asm, "__darwin_write_no_progress")
  a.add_r64_r64(asm, "r13", "rax")
  a.add_r64_r64(asm, "rsi", "rax")
  a.sub_r64_r64(asm, "r12", "rax")
  a.jmp(asm, "__darwin_write_loop")
  a.mark(asm, "__darwin_write_no_progress")
  a.mov_r64_imm64(asm, "rax", -5)
  a.mark(asm, "__darwin_write_failed")
  a.test_r64_r64(asm, "r13", "r13")
  a.je(asm, "__darwin_write_epilogue")
  a.mark(asm, "__darwin_write_complete")
  a.mov_r64_r64(asm, "rax", "r13")
  a.mark(asm, "__darwin_write_epilogue")
  for each register in ["r13", "r12", "rdx", "rsi"] a.pop_reg(asm, register) end for
  a.emit(asm, [0x9D])
  a.ret(asm)
  state.asm = asm
  return state
end function
