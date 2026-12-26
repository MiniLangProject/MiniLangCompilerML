/*
Copyright 2026 Nils Kopal

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

// Emits reusable runtime helpers and non-allocating language builtins.
//! Provides the mlc codegen codegen_runtime package.

package mlc.codegen.codegen_runtime
import mlc.asm as a
import mlc.constants as c
import mlc.data as d
import mlc.tools as t
import mlc.codegen.codegen_memory as mem
import mlc.codegen.codegen_concurrent_gc as cgc

/// Construct a cold runtime error from a tagged code and immortal rdata text. Saves arguments outside call shadow space; no managed argument is hidden from the GC. Captures the caller's current debug location after allocation.
/// @internal
function emit_make_error_const_function(state)
  state.asm = a.mark(state.asm, "fn_make_error_const")
  state.asm = a.sub_rsp_imm32(state.asm, 56)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 40, "rdx")
  state.asm = a.mov_rcx_imm32(state.asm, 48)
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRUCT, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, c.ERROR_STRUCT_ID, false)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 32)
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 40)
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 16, "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_script")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 24, "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_func")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 32, "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "dbg_loc_line")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 40, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.add_rsp_imm32(state.asm, 56)
  state.asm = a.ret(state.asm)
  return state
end function
/// Initialize runtime code generation without retaining additional state.
/// @param state Active code-generation state, returned unchanged.
function cg_runtime_init(state)
  return state
end function

/// Build an exact 64-bit immediate in RAX from two 32-bit halves. This avoids out-of-range MiniLang integer literals in compiler source.
/// @internal
function _emit_mov_rax_u64_hi_lo(state, hi32, lo32)
  state.asm = a.mov_r32_imm32(state.asm, "eax", hi32)
  state.asm = a.shl_rax_imm8(state.asm, 32)
  if lo32 != 0 then
    state.asm = a.mov_r32_imm32(state.asm, "edx", lo32)
    state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  end if
  return state
end function

/// RAX = 0x7FFFFFFFFFFFFFFF without using an out-of-range source literal.
/// @internal
function _emit_mov_rax_i64_max(state)
  imax = toNumber("9223372036854775807")
  if typeof(imax) == "int" then
    state.asm = a.mov_rax_imm64(state.asm, imax)
    return state
  end if
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.dec_r64(state.asm, "rax")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 1)
  return state
end function

/// Emit emit to double xmm in the native runtime.
/// @internal
function _emit_to_double_xmm(state, xmm, fail_label)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_int = "todbl_int_" + lid
  l_immf = "todbl_immf_" + lid
  l_ptr = "todbl_ptr_" + lid
  l_done = "todbl_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_int)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_immf)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "e", l_ptr)
  state.asm = a.jmp(state.asm, fail_label)

  state.asm = a.mark(state.asm, l_int)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  if xmm == 1 or xmm == "xmm1" then
    state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm1", "rcx")
  else
    state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm0", "rcx")
  end if
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_immf)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  if xmm == 1 or xmm == "xmm1" then
    state.asm = a.movq_xmm_r64(state.asm, "xmm1", "rcx")
    state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm1", "xmm1")
  else
    state.asm = a.movq_xmm_r64(state.asm, "xmm0", "rcx")
    state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm0", "xmm0")
  end if
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_ptr)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "ne", fail_label)
  if xmm == 1 or xmm == "xmm1" then
    state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm1", "rax", 8)
  else
    state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rax", 8)
  end if

  state.asm = a.mark(state.asm, l_done)
  return state
end function

/// Allow retagging only when the truncated integer fits in signed 61 bits.
/// @param state Runtime code-generation state with the truncated integer in RAX.
/// @param fallback Label reached when the integer cannot be retagged.
function _emit_float_integer_range_guard(state, fallback)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "r11", 3)
  state.asm = a.sar_r64_imm8(state.asm, "r11", 3)
  state.asm = a.cmp_r64_r64(state.asm, "r11", "rax")
  state.asm = a.jcc(state.asm, "ne", fallback)
  return state
end function

/// Emit emit normalize xmm0 to value in the native runtime.
/// @internal
function _emit_normalize_xmm0_to_value(state)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_int = "norm_int_" + lid
  l_try_immf = "norm_try_immf_" + lid
  l_box = "norm_box_" + lid
  l_end = "norm_end_" + lid

  state.asm = a.cvttsd2si_r64_xmm(state.asm, "rax", "xmm0")
  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm1", "rax")
  state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
  // NaN sets both PF and ZF; only ordered equality may normalize to int.
  state.asm = a.jcc(state.asm, "p", l_try_immf)
  state.asm = a.jcc(state.asm, "e", l_int)
  state.asm = a.jmp(state.asm, l_try_immf)

  state.asm = a.mark(state.asm, l_int)
  state = _emit_float_integer_range_guard(state, l_try_immf)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jmp(state.asm, l_end)

  state.asm = a.mark(state.asm, l_try_immf)
  state.asm = a.cvtsd2ss_xmm_xmm(state.asm, "xmm2", "xmm0")
  state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm3", "xmm2")
  state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm3")
  state.asm = a.jcc(state.asm, "ne", l_box)
  state.asm = a.jcc(state.asm, "p", l_box)
  state.asm = a.movd_r32_xmm(state.asm, "eax", "xmm2")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_FLOAT)
  state.asm = a.jmp(state.asm, l_end)

  state.asm = a.mark(state.asm, l_box)
  state.asm = a.call(state.asm, "fn_box_float")

  state.asm = a.mark(state.asm, l_end)
  return state
end function

/// Emit emit force xmm0 to float value in the native runtime.
/// @internal
function _emit_force_xmm0_to_float_value(state)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_box = "forcef_box_" + lid
  l_end = "forcef_end_" + lid

  state.asm = a.cvtsd2ss_xmm_xmm(state.asm, "xmm2", "xmm0")
  state.asm = a.cvtss2sd_xmm_xmm(state.asm, "xmm3", "xmm2")
  state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm3")
  state.asm = a.jcc(state.asm, "ne", l_box)
  state.asm = a.jcc(state.asm, "p", l_box)
  state.asm = a.movd_r32_xmm(state.asm, "eax", "xmm2")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_FLOAT)
  state.asm = a.jmp(state.asm, l_end)

  state.asm = a.mark(state.asm, l_box)
  state.asm = a.call(state.asm, "fn_box_float")

  state.asm = a.mark(state.asm, l_end)
  return state
end function

/// Emit emit cpu init function in the native runtime.
/// @param state Value supplied for `state`.
function emit_cpu_init_function(state)
  state.asm = a.mark(state.asm, "fn_cpu_init")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_have_leaf1 = "cpuinit_leaf1_" + lid
  l_no_sse2 = "cpuinit_no_sse2_" + lid
  l_no_sse42 = "cpuinit_no_sse42_" + lid
  l_no_aes = "cpuinit_no_aes_" + lid
  l_no_pclmul = "cpuinit_no_pclmul_" + lid
  l_no_avx = "cpuinit_no_avx_" + lid
  l_no_avx2 = "cpuinit_no_avx2_" + lid
  l_no_sha = "cpuinit_no_sha_" + lid
  l_no_erms = "cpuinit_no_erms_" + lid
  l_no_fsrm = "cpuinit_no_fsrm_" + lid
  l_store = "cpuinit_store_" + lid
  l_done = "cpuinit_done_" + lid

  state.asm = a.push_reg(state.asm, "rbx")
  state.asm = a.xor_r32_r32(state.asm, "r9d", "r9d")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.cpuid(state.asm)
  state.asm = a.mov_r32_r32(state.asm, "r11d", "eax")
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 1)
  state.asm = a.jcc(state.asm, "ae", l_have_leaf1)
  state.asm = a.jmp(state.asm, l_store)

  state.asm = a.mark(state.asm, l_have_leaf1)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 1)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.cpuid(state.asm)

  // SSE2, SSE4.2/CRC32, AES-NI, and PCLMULQDQ feature bits.
  state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 26)
  state.asm = a.jcc(state.asm, "e", l_no_sse2)
  state.asm = a.or_r32_imm(state.asm, "r9d", 1)
  state.asm = a.mark(state.asm, l_no_sse2)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "ecx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 20)
  state.asm = a.jcc(state.asm, "e", l_no_sse42)
  state.asm = a.or_r32_imm(state.asm, "r9d", 2)
  state.asm = a.mark(state.asm, l_no_sse42)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "ecx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 25)
  state.asm = a.jcc(state.asm, "e", l_no_aes)
  state.asm = a.or_r32_imm(state.asm, "r9d", 16)
  state.asm = a.mark(state.asm, l_no_aes)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "ecx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 1)
  state.asm = a.jcc(state.asm, "e", l_no_pclmul)
  state.asm = a.or_r32_imm(state.asm, "r9d", 32)
  state.asm = a.mark(state.asm, l_no_pclmul)

  // AVX additionally requires OSXSAVE and XMM/YMM state in XCR0.
  state.asm = a.mov_r32_r32(state.asm, "r10d", "ecx")
  state.asm = a.and_r32_imm(state.asm, "r10d", (1 << 27) | (1 << 28))
  state.asm = a.cmp_r32_imm(state.asm, "r10d", (1 << 27) | (1 << 28))
  state.asm = a.jcc(state.asm, "ne", l_no_avx)

  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.xgetbv(state.asm)
  state.asm = a.and_r32_imm(state.asm, "eax", 0x6)
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0x6)
  state.asm = a.jcc(state.asm, "ne", l_no_avx)
  state.asm = a.or_r32_imm(state.asm, "r9d", 4)
  state.asm = a.mark(state.asm, l_no_avx)

  state.asm = a.cmp_r32_imm(state.asm, "r11d", 7)
  state.asm = a.jcc(state.asm, "b", l_store)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 7)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.cpuid(state.asm)

  state.asm = a.mov_r32_r32(state.asm, "r8d", "r9d")
  state.asm = a.and_r32_imm(state.asm, "r8d", 4)
  state.asm = a.jcc(state.asm, "e", l_no_avx2)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "ebx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 5)
  state.asm = a.jcc(state.asm, "e", l_no_avx2)
  state.asm = a.or_r32_imm(state.asm, "r9d", 8)
  state.asm = a.mark(state.asm, l_no_avx2)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "ebx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 29)
  state.asm = a.jcc(state.asm, "e", l_no_sha)
  state.asm = a.or_r32_imm(state.asm, "r9d", 64)
  state.asm = a.mark(state.asm, l_no_sha)
  // ERMS: CPUID.7.0:EBX[9]; FSRM: EDX[4] (MOVS only, not STOS).
  state.asm = a.mov_r32_r32(state.asm, "r8d", "ebx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 9)
  state.asm = a.jcc(state.asm, "e", l_no_erms)
  state.asm = a.or_r32_imm(state.asm, "r9d", 128)
  state.asm = a.mark(state.asm, l_no_erms)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 1 << 4)
  state.asm = a.jcc(state.asm, "e", l_no_fsrm)
  state.asm = a.or_r32_imm(state.asm, "r9d", 256)
  state.asm = a.mark(state.asm, l_no_fsrm)

  state.asm = a.mark(state.asm, l_store)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.mov_rip_dword_eax(state.asm, "cpu_features_detected")
  state.asm = a.mov_rip_dword_eax(state.asm, "cpu_features_active")
  state.asm = a.shr_r32_imm8(state.asm, "eax", 3)
  state.asm = a.and_r32_imm(state.asm, "eax", 1)
  state.asm = a.mov_rip_dword_eax(state.asm, "cpu_has_avx2")

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.pop_reg(state.asm, "rbx")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit runtime cpu features function in the native runtime.
/// @param state Value supplied for `state`.
function emit_runtime_cpu_features_function(state)
  state.asm = a.mark(state.asm, "fn_runtime_cpu_features")
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_detected")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit runtime cpu active features function in the native runtime.
/// @param state Value supplied for `state`.
function emit_runtime_cpu_active_features_function(state)
  state.asm = a.mark(state.asm, "fn_runtime_cpu_active_features")
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.ret(state.asm)
  return state
end function

/// Limit dispatch to detected features. A negative mask restores all features.
/// @param state Value supplied for `state`.
function emit_runtime_cpu_set_mask_function(state)
  state.asm = a.mark(state.asm, "fn_runtime_cpu_set_mask")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "cpumask_fail_" + lid
  l_requested = "cpumask_requested_" + lid
  l_store = "cpumask_store_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.and_r64_imm(state.asm, "r8", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r8", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "eax")
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
  state.asm = a.jcc(state.asm, "ge", l_requested)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_detected")
  state.asm = a.jmp(state.asm, l_store)
  state.asm = a.mark(state.asm, l_requested)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_detected")
  state.asm = a.and_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.mark(state.asm, l_store)
  state.asm = a.mov_rip_dword_eax(state.asm, "cpu_features_active")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "eax")
  state.asm = a.shr_r32_imm8(state.asm, "r10d", 3)
  state.asm = a.and_r32_imm(state.asm, "r10d", 1)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.mov_rip_dword_eax(state.asm, "cpu_has_avx2")
  state.asm = a.mov_r32_r32(state.asm, "eax", "r11d")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit mem eq bytes function in the native runtime.
/// @param state Value supplied for `state`.
function emit_mem_eq_bytes_function(state)
  state.asm = a.mark(state.asm, "fn_mem_eq_bytes")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_true = "memeq_true_" + lid
  l_false = "memeq_false_" + lid
  l_false_avx = "memeq_false_avx_" + lid
  l_avx_check = "memeq_avx_check_" + lid
  l_avx_loop = "memeq_avx_loop_" + lid
  l_avx_done = "memeq_avx_done_" + lid
  l_sse_check = "memeq_sse_check_" + lid
  l_sse_loop = "memeq_sse_loop_" + lid
  l_tail = "memeq_tail_" + lid
  l_tail_loop = "memeq_tail_loop_" + lid
  l_done = "memeq_done_" + lid

  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.test_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.jcc(state.asm, "e", l_true)

  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")

  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_has_avx2")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_sse_check)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "b", l_sse_check)

  state.asm = a.mark(state.asm, l_avx_check)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "b", l_avx_done)
  state.asm = a.mark(state.asm, l_avx_loop)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm0", "r9", 0)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm1", "r10", 0)
  state.asm = a.vpcmpeqb_ymm_ymm_ymm(state.asm, "ymm0", "ymm0", "ymm1")
  state.asm = a.vpmovmskb_r32_ymm(state.asm, "eax", "ymm0")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.jcc(state.asm, "ne", l_false_avx)
  state.asm = a.add_r64_imm(state.asm, "r9", 32)
  state.asm = a.add_r64_imm(state.asm, "r10", 32)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 32)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "ae", l_avx_loop)

  state.asm = a.mark(state.asm, l_avx_done)
  state.asm = a.vzeroupper(state.asm)

  state.asm = a.mark(state.asm, l_sse_check)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 1)
  state.asm = a.jcc(state.asm, "e", l_tail)
  state.asm = a.mark(state.asm, l_sse_loop)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 16)
  state.asm = a.jcc(state.asm, "b", l_tail)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "r9", 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r10", 0)
  state.asm = a.pcmpeqb_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "eax", "xmm0")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0xFFFF)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.add_r64_imm(state.asm, "r10", 16)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 16)
  state.asm = a.jmp(state.asm, l_sse_loop)

  state.asm = a.mark(state.asm, l_tail)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mark(state.asm, l_tail_loop)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r10", 0)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.inc_r64(state.asm, "r10")
  state.asm = a.dec_r32(state.asm, "r11d")
  state.asm = a.jcc(state.asm, "ne", l_tail_loop)
  state.asm = a.jmp(state.asm, l_true)

  state.asm = a.mark(state.asm, l_false_avx)
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.jmp(state.asm, l_false)

  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Compare byte buffers without value-dependent early exits.
/// @param state Value supplied for `state`.
function emit_bytes_constant_time_eq_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_constant_time_eq")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_false = "cteq_false_" + lid
  l_loop = "cteq_loop_" + lid
  l_true = "cteq_true_" + lid
  l_done = "cteq_done_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "r9", 4)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r11d", "eax")
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r9", "rcx", 1, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r8d", "rax", 0)
  state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r10", "rcx", 1, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
  state.asm = a.xor_r32_r32(state.asm, "eax", "r8d")
  state.asm = a.or_r32_r32(state.asm, "edx", "eax")
  state.asm = a.inc_r32(state.asm, "ecx")
  state.asm = a.cmp_r32_r32(state.asm, "ecx", "r11d")
  state.asm = a.jcc(state.asm, "b", l_loop)
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit ensure byte search table in the native runtime.
/// @internal
function _ensure_byte_search_table(state)
  if d.rdata_has_label(state.rdata, "byte_broadcast_table") then return state end if
  raw = bytes(8192, 0)
  for value = 0 to 255
    for lane = 0 to 31
      raw[(value * 32) + lane] = value
    end for
  end for
  state.rdata = d.rdata_add_bytes(state.rdata, "byte_broadcast_table", raw)
  return state
end function

/// Emit the cache-line-aligned header that starts a byte scan loop.
/// @param state Code generation state whose assembly stream receives the header.
/// @param target Label marking the first loop iteration.
/// @internal
function _emit_byte_scan_loop_header(state, target)
  // Skip longer padding with a five-byte forward jump. Shorter padding
  // falls through, so removing a jump-to-next cannot undo alignment.
  stream_base = mem._heap_cfg_get_int(state, "cg_object_text_base", 0)
  if ((64 - ((stream_base + a.pos(state.asm)) % 64)) % 64) > 5 then
    state.asm = a.jmp(state.asm, target)
  end if
  state.asm = a.align_loop(state.asm, stream_base, 64)
  state.asm = a.mark(state.asm, target)
  return state
end function

/// Raw dynamic byte search with AVX2, SSE2, and scalar dispatch.
/// @param state Value supplied for `state`.
function emit_find_byte_forward_function(state)
  state = _ensure_byte_search_table(state)
  state.asm = a.mark(state.asm, "fn_find_byte_forward")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_avx_loop = "findb_avx_loop_" + lid
  l_avx_found = "findb_avx_found_" + lid
  l_sse = "findb_sse_" + lid
  l_sse_loop = "findb_sse_loop_" + lid
  l_sse_found = "findb_sse_found_" + lid
  l_scalar = "findb_scalar_" + lid
  l_scalar_loop = "findb_scalar_loop_" + lid
  l_scalar_found = "findb_scalar_found_" + lid
  l_miss = "findb_miss_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "edx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 0xFF)
  state.asm = a.shl_r64_imm8(state.asm, "r8", 5)
  state.asm = a.lea_rax_rip(state.asm, "byte_broadcast_table")
  state.asm = a.add_r64_r64(state.asm, "r8", "rax")
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 8)
  state.asm = a.jcc(state.asm, "e", l_sse)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "b", l_sse)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm1", "r8", 0)
  state = _emit_byte_scan_loop_header(state, l_avx_loop)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm0", "r9", 0)
  state.asm = a.vpcmpeqb_ymm_ymm_ymm(state.asm, "ymm0", "ymm0", "ymm1")
  state.asm = a.vpmovmskb_r32_ymm(state.asm, "eax", "ymm0")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_avx_found)
  state.asm = a.add_r64_imm(state.asm, "r9", 32)
  state.asm = a.add_r32_imm(state.asm, "ecx", 32)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 32)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "ae", l_avx_loop)
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.jmp(state.asm, l_sse)
  state.asm = a.mark(state.asm, l_avx_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_sse)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 1)
  state.asm = a.jcc(state.asm, "e", l_scalar)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 16)
  state.asm = a.jcc(state.asm, "b", l_scalar)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r8", 0)
  state = _emit_byte_scan_loop_header(state, l_sse_loop)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "r9", 0)
  state.asm = a.pcmpeqb_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "eax", "xmm0")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_sse_found)
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.add_r32_imm(state.asm, "ecx", 16)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 16)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 16)
  state.asm = a.jcc(state.asm, "ae", l_sse_loop)
  state.asm = a.jmp(state.asm, l_scalar)
  state.asm = a.mark(state.asm, l_sse_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_scalar)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_miss)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r8d", "r8", 0)
  state.asm = a.mark(state.asm, l_scalar_loop)
  state.asm = a.cmp_r8_membase_disp(state.asm, "r8b", "r9", 0)
  state.asm = a.jcc(state.asm, "e", l_scalar_found)
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.inc_r32(state.asm, "ecx")
  state.asm = a.dec_r32(state.asm, "r11d")
  state.asm = a.jcc(state.asm, "ne", l_scalar_loop)
  state.asm = a.mark(state.asm, l_miss)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_scalar_found)
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit find byte reverse function in the native runtime.
/// @param state Value supplied for `state`.
function emit_find_byte_reverse_function(state)
  state = _ensure_byte_search_table(state)
  state.asm = a.mark(state.asm, "fn_find_byte_reverse")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_avx_loop = "rfindb_avx_loop_" + lid
  l_avx_found = "rfindb_avx_found_" + lid
  l_sse = "rfindb_sse_" + lid
  l_sse_loop = "rfindb_sse_loop_" + lid
  l_sse_found = "rfindb_sse_found_" + lid
  l_scalar = "rfindb_scalar_" + lid
  l_scalar_loop = "rfindb_scalar_loop_" + lid
  l_scalar_found = "rfindb_scalar_found_" + lid
  l_miss = "rfindb_miss_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.add_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "edx")
  state.asm = a.and_r32_imm(state.asm, "r8d", 0xFF)
  state.asm = a.shl_r64_imm8(state.asm, "r8", 5)
  state.asm = a.lea_rax_rip(state.asm, "byte_broadcast_table")
  state.asm = a.add_r64_r64(state.asm, "r8", "rax")
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 8)
  state.asm = a.jcc(state.asm, "e", l_sse)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "b", l_sse)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm1", "r8", 0)
  state = _emit_byte_scan_loop_header(state, l_avx_loop)
  state.asm = a.sub_r64_imm(state.asm, "r9", 32)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 32)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm0", "r9", 0)
  state.asm = a.vpcmpeqb_ymm_ymm_ymm(state.asm, "ymm0", "ymm0", "ymm1")
  state.asm = a.vpmovmskb_r32_ymm(state.asm, "eax", "ymm0")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_avx_found)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "ae", l_avx_loop)
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.jmp(state.asm, l_sse)
  state.asm = a.mark(state.asm, l_avx_found)
  state.asm = a.bsr_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "r11d")
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_sse)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 1)
  state.asm = a.jcc(state.asm, "e", l_scalar)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 16)
  state.asm = a.jcc(state.asm, "b", l_scalar)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r8", 0)
  state = _emit_byte_scan_loop_header(state, l_sse_loop)
  state.asm = a.sub_r64_imm(state.asm, "r9", 16)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 16)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "r9", 0)
  state.asm = a.pcmpeqb_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "eax", "xmm0")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_sse_found)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 16)
  state.asm = a.jcc(state.asm, "ae", l_sse_loop)
  state.asm = a.jmp(state.asm, l_scalar)
  state.asm = a.mark(state.asm, l_sse_found)
  state.asm = a.bsr_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "r11d")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_scalar)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_miss)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r8d", "r8", 0)
  state.asm = a.mark(state.asm, l_scalar_loop)
  state.asm = a.dec_r64(state.asm, "r9")
  state.asm = a.dec_r32(state.asm, "r11d")
  state.asm = a.cmp_r8_membase_disp(state.asm, "r8b", "r9", 0)
  state.asm = a.jcc(state.asm, "e", l_scalar_found)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "ne", l_scalar_loop)
  state.asm = a.mark(state.asm, l_miss)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_scalar_found)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r11d")
  state.asm = a.ret(state.asm)
  return state
end function

/// Address one needle byte and zero-extend it into the comparison register.
/// @param state Code generation state whose assembly stream receives the load.
/// @param reg 64-bit register holding the offset into the needle.
/// @param byte_reg Destination register receiving the zero-extended byte.
/// @param base Register holding the needle origin address.
/// @param reverse Negate the offset for backward searches.
/// @internal
function _emit_search_byte(state, reg, byte_reg, base, reverse)
  if reverse then
    state.asm = a.neg_r64(state.asm, reg)
  end if
  state.asm = a.add_r64_r64(state.asm, reg, base)
  state.asm = a.movzx_r32_membase_disp(state.asm, byte_reg, reg, 0)
  return state
end function

/// Emit the maximal-suffix preprocessing that seeds the two-way search factorization.
/// @param state Code generation state whose assembly stream receives the loop.
/// @param reverse Scan the needle from its end instead of its start.
/// @param opposite_order Invert the candidate comparison for reversed scans.
/// @internal
function _emit_maximal_suffix(state, reverse, opposite_order)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "max_suffix_loop_" + lid
  l_same = "max_suffix_same_" + lid
  l_skip = "max_suffix_skip_" + lid
  l_advance = "max_suffix_advance_" + lid
  l_done = "max_suffix_done_" + lid
  // rdx: needle origin, r8d: cut (suffix position + 1), r9d: candidate,
  // r10d: matched offset, r11d: tentative period.
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x30)
  state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.xor_r32_r32(state.asm, "r9d", "r9d")
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
  state.asm = a.mov_r32_imm32(state.asm, "r11d", 1)
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.add_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x38)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ae", l_done)
  state = _emit_search_byte(state, "rax", "eax", "rdx", reverse)
  state.asm = a.mov_r32_r32(state.asm, "ecx", "r8d")
  state.asm = a.add_r32_r32(state.asm, "ecx", "r10d")
  state.asm = a.dec_r32(state.asm, "ecx")
  state = _emit_search_byte(state, "rcx", "ecx", "rdx", reverse)
  state.asm = a.cmp_r32_r32(state.asm, "ecx", "eax")
  state.asm = a.jcc(state.asm, "e", l_same)
  if opposite_order then
    state.asm = a.jcc(state.asm, "b", l_skip)
  else
    state.asm = a.jcc(state.asm, "a", l_skip)
  end if
  state.asm = a.inc_r32(state.asm, "r9d")
  state.asm = a.mov_r32_r32(state.asm, "r8d", "r9d")
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
  state.asm = a.mov_r32_imm32(state.asm, "r11d", 1)
  state.asm = a.jmp(state.asm, l_loop)
  state.asm = a.mark(state.asm, l_same)
  state.asm = a.cmp_r32_r32(state.asm, "r10d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_advance)
  state.asm = a.inc_r32(state.asm, "r10d")
  state.asm = a.jmp(state.asm, l_loop)
  state.asm = a.mark(state.asm, l_skip)
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r9d")
  state.asm = a.add_r32_r32(state.asm, "r11d", "r10d")
  state.asm = a.inc_r32(state.asm, "r11d")
  state.asm = a.sub_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.mark(state.asm, l_advance)
  state.asm = a.add_r32_r32(state.asm, "r9d", "r10d")
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
  state.asm = a.jmp(state.asm, l_loop)
  state.asm = a.mark(state.asm, l_done)
  return state
end function

/// Emit the two-way verification loop that confirms candidates of the string search.
/// @param state Code generation state whose assembly stream receives the loop.
/// @param reverse Translate the found offset back for reversed searches.
/// @param l_miss Label jumped to when no occurrence exists.
/// @param l_return Label jumped to with the match offset in eax.
/// @internal
function _emit_two_way_search(state, reverse, l_miss, l_return)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_factor = "two_way_factor_" + lid
  l_periodic = "two_way_periodic_" + lid
  l_aperiodic_shift = "two_way_aperiodic_shift_" + lid
  l_scan = "two_way_scan_" + lid
  l_candidate = "two_way_candidate_" + lid
  l_right = "two_way_right_" + lid
  l_left_start = "two_way_left_start_" + lid
  l_left = "two_way_left_" + lid
  l_shift = "two_way_shift_" + lid
  l_period_shift = "two_way_period_shift_" + lid
  l_next = "two_way_next_" + lid
  l_found = "two_way_found_" + lid
  // eax is the first unverified physical candidate. Internally use
  // logical indices so both searches implement the same factorization.
  if reverse then
    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x28)
    state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rsp", 0x38)
    state.asm = a.sub_r32_r32(state.asm, "ecx", "r9d")
    state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x40, "ecx")
    state.asm = a.sub_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x28)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x20)
    state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "rdx", "rcx", 1, -1)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rdx")
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x30)
    state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "rdx", "r9", 1, -1)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rdx")
  end if
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x44, "eax")
  // The later of the two maximal suffixes gives the critical cut.
  state = _emit_maximal_suffix(state, reverse, false)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x2C, "r8d")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x3C, "r11d")
  state = _emit_maximal_suffix(state, reverse, true)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x2C)
  state.asm = a.cmp_r32_r32(state.asm, "r8d", "eax")
  state.asm = a.jcc(state.asm, "be", l_factor)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x2C, "r8d")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x3C, "r11d")
  state.asm = a.mark(state.asm, l_factor)
  // A periodic needle can remember m - period verified bytes after a
  // period shift. In the nonperiodic case use the safe larger shift.
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x2C)
  state.asm = a.test_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.jcc(state.asm, "e", l_periodic)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x30)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x3C)
  if reverse then
    state.asm = a.sub_r64_r64(state.asm, "rcx", "r8")
    state.asm = a.inc_r64(state.asm, "rcx")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rcx")
    state.asm = a.sub_r64_r64(state.asm, "rdx", "rax")
  else
    state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "rcx", "rax", 1, 0)
  end if
  state.asm = a.call(state.asm, "fn_mem_eq_bytes")
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_bool(true))
  state.asm = a.jcc(state.asm, "e", l_periodic)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x38)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x2C)
  state.asm = a.sub_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ae", l_aperiodic_shift)
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.mark(state.asm, l_aperiodic_shift)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x3C, "eax")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, l_scan)
  state.asm = a.mark(state.asm, l_periodic)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x38)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x3C)
  state.asm = a.sub_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.mark(state.asm, l_scan)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x4C, "eax")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  // At a candidate the right factor is compared first. A mismatch
  // shifts past the failed prefix; a left-factor mismatch shifts by
  // the period, retaining overlap only for a periodic needle.
  state.asm = a.mark(state.asm, l_candidate)
  state.asm = a.mov_r32_r32(state.asm, "r11d", "eax")
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rsp", 0x44)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x40)
  state.asm = a.cmp_r32_r32(state.asm, "r10d", "ecx")
  state.asm = a.jcc(state.asm, "a", l_miss)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x20)
  if reverse then
    state.asm = a.sub_r64_r64(state.asm, "rdx", "r10")
  else
    state.asm = a.add_r64_r64(state.asm, "rdx", "r10")
  end if
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 0x30)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rsp", 0x38)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rsp", 0x2C)
  state.asm = a.cmp_r32_r32(state.asm, "r10d", "r11d")
  state.asm = a.jcc(state.asm, "ae", l_right)
  state.asm = a.mov_r32_r32(state.asm, "r10d", "r11d")
  state.asm = a.mark(state.asm, l_right)
  state.asm = a.cmp_r32_r32(state.asm, "r10d", "r9d")
  state.asm = a.jcc(state.asm, "ae", l_left_start)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "r10d")
  state = _emit_search_byte(state, "rax", "eax", "rdx", reverse)
  state = _emit_search_byte(state, "rcx", "ecx", "r8", reverse)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ne", l_shift)
  state.asm = a.inc_r32(state.asm, "r10d")
  state.asm = a.jmp(state.asm, l_right)
  state.asm = a.mark(state.asm, l_left_start)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rsp", 0x2C)
  state.asm = a.mark(state.asm, l_left)
  state.asm = a.cmp_r32_r32(state.asm, "r10d", "r11d")
  state.asm = a.jcc(state.asm, "be", l_found)
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "r10d")
  state = _emit_search_byte(state, "rax", "eax", "rdx", reverse)
  state = _emit_search_byte(state, "rcx", "ecx", "r8", reverse)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ne", l_period_shift)
  state.asm = a.jmp(state.asm, l_left)
  state.asm = a.mark(state.asm, l_shift)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x2C)
  state.asm = a.sub_r32_r32(state.asm, "r10d", "ecx")
  state.asm = a.inc_r32(state.asm, "r10d")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, l_next)
  state.asm = a.mark(state.asm, l_period_shift)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "rsp", 0x3C)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x4C)
  state.asm = a.mark(state.asm, l_next)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x44)
  state.asm = a.add_r32_r32(state.asm, "ecx", "r10d")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x44, "ecx")
  state.asm = a.jmp(state.asm, l_candidate)
  state.asm = a.mark(state.asm, l_found)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x44)
  if reverse then
    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x40)
    state.asm = a.sub_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  end if
  state.asm = a.jmp(state.asm, l_return)
  return state
end function

/// Store the comparison budget that bounds full compares inside the search loop.
/// @param state Code generation state whose assembly stream receives the computation.
/// @internal
function _emit_search_budget(state)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_store = "search_budget_store_" + lid
  // Allow 2*n + 8*m bytes of full comparisons. Short needles have a
  // fixed upper bound on comparison work and always stay on SIMD.
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "rdx", "r9", 4, 0)
  state.asm = a.add_r64_r64(state.asm, "r10", "r10")
  state.asm = a.cmp_r32_imm(state.asm, "r9d", 32)
  state.asm = a.jcc(state.asm, "a", l_store)
  state.asm = a.mov_rax_imm64(state.asm, -1)
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mark(state.asm, l_store)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "r10")
  return state
end function

/// Raw substring search built on SIMD first-byte candidate discovery.
/// @param state Value supplied for `state`.
function emit_mem_indexof_function(state)
  state.asm = a.mark(state.asm, "fn_mem_indexof")
  state.asm = a.sub_rsp_imm8(state.asm, 0x58)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "memidx_loop_" + lid
  l_miss = "memidx_miss_" + lid
  l_found = "memidx_found_" + lid
  l_done = "memidx_done_" + lid
  l_linear = "memidx_linear_" + lid
  l_return = "memidx_return_" + lid
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rcx")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x28, "edx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "r8")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x38, "r9d")
  state.asm = a.test_r32_r32(state.asm, "r9d", "r9d")
  state.asm = a.jcc(state.asm, "e", l_found)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "edx")
  state.asm = a.jcc(state.asm, "a", l_miss)
  state.asm = a.mov_r32_r32(state.asm, "eax", "edx")
  state.asm = a.sub_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x40, "eax")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x44, 0, false)
  state = _emit_search_budget(state)
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x44)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x40)
  state.asm = a.sub_r32_r32(state.asm, "edx", "eax")
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 0x30)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r8d", "r8", 0)
  state.asm = a.call(state.asm, "fn_find_byte_forward")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.jcc(state.asm, "e", l_miss)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x44)
  state.asm = a.add_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x48, "eax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x30)
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x38)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x50)
  state.asm = a.sub_r64_r64(state.asm, "r10", "r8")
  state.asm = a.jcc(state.asm, "b", l_linear)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "r10")
  state.asm = a.call(state.asm, "fn_mem_eq_bytes")
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_bool(true))
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x44, "eax")
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x40)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "be", l_loop)
  state.asm = a.jmp(state.asm, l_miss)
  state.asm = a.mark(state.asm, l_found)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_miss)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_bool(true))
  state.asm = a.jcc(state.asm, "ne", l_return)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.mark(state.asm, l_return)
  state.asm = a.add_rsp_imm8(state.asm, 0x58)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_linear)
  return _emit_two_way_search(state, false, l_miss, l_return)
end function

/// Emit emit mem lastindexof function in the native runtime.
/// @param state Value supplied for `state`.
function emit_mem_lastindexof_function(state)
  state.asm = a.mark(state.asm, "fn_mem_lastindexof")
  state.asm = a.sub_rsp_imm8(state.asm, 0x58)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "memridx_loop_" + lid
  l_miss = "memridx_miss_" + lid
  l_empty = "memridx_empty_" + lid
  l_success = "memridx_success_" + lid
  l_done = "memridx_done_" + lid
  l_linear = "memridx_linear_" + lid
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rcx")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x28, "edx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "r8")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x38, "r9d")
  state.asm = a.test_r32_r32(state.asm, "r9d", "r9d")
  state.asm = a.jcc(state.asm, "e", l_empty)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "edx")
  state.asm = a.jcc(state.asm, "a", l_miss)
  state.asm = a.mov_r32_r32(state.asm, "eax", "edx")
  state.asm = a.sub_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x40, "eax")
  state = _emit_search_budget(state)
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x40)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 0x30)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r8d", "r8", 0)
  state.asm = a.call(state.asm, "fn_find_byte_reverse")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.jcc(state.asm, "e", l_miss)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x48, "eax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x30)
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x38)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x50)
  state.asm = a.sub_r64_r64(state.asm, "r10", "r8")
  state.asm = a.jcc(state.asm, "b", l_linear)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "r10")
  state.asm = a.call(state.asm, "fn_mem_eq_bytes")
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_bool(true))
  state.asm = a.jcc(state.asm, "e", l_success)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x40, "eax")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_loop)
  state.asm = a.jmp(state.asm, l_miss)
  state.asm = a.mark(state.asm, l_empty)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x28)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_success)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_miss)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x58)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_linear)
  return _emit_two_way_search(state, true, l_miss, l_done)
end function

/// Creates make crc table.
/// @internal
function _make_crc_table(poly)
  raw = bytes(1024, 0)
  for value = 0 to 255
    crc = value
    for bit = 0 to 7
      if (crc & 1) != 0 then crc = (crc >> 1) ^ poly else crc = crc >> 1 end if
    end for
    off = value * 4
    raw[off] = crc & 0xFF
    raw[off + 1] = (crc >> 8) & 0xFF
    raw[off + 2] = (crc >> 16) & 0xFF
    raw[off + 3] = (crc >> 24) & 0xFF
  end for
  return raw
end function

/// Emit ensure crc tables in the native runtime.
/// @internal
function _ensure_crc_tables(state)
  if not d.rdata_has_label(state.rdata, "crc32c_table") then
    state.rdata = d.rdata_add_bytes(state.rdata, "crc32c_table", _make_crc_table(0x82F63B78))
  end if
  if not d.rdata_has_label(state.rdata, "crc32_table") then
    state.rdata = d.rdata_add_bytes(state.rdata, "crc32_table", _make_crc_table(0xEDB88320))
  end if
  return state
end function

/// Emit emit crc32c update raw function in the native runtime.
/// @param state Value supplied for `state`.
function emit_crc32c_update_raw_function(state)
  state = _ensure_crc_tables(state)
  state.asm = a.mark(state.asm, "fn_crc32c_update_raw")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_sw = "crc32c_sw_" + lid
  l_hw_q = "crc32c_hw_q_" + lid
  l_hw_b = "crc32c_hw_b_" + lid
  l_sw_loop = "crc32c_sw_loop_" + lid
  l_finish = "crc32c_finish_" + lid
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "r8d")
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 2)
  state.asm = a.jcc(state.asm, "e", l_sw)
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.mark(state.asm, l_hw_q)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 8)
  state.asm = a.jcc(state.asm, "b", l_hw_b)
  state.asm = a.crc32_r64_membase_disp(state.asm, "rax", "r9", 0)
  state.asm = a.add_r64_imm(state.asm, "r9", 8)
  state.asm = a.sub_r32_imm(state.asm, "r10d", 8)
  state.asm = a.jmp(state.asm, l_hw_q)
  state.asm = a.mark(state.asm, l_hw_b)
  state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jcc(state.asm, "e", l_finish)
  state.asm = a.crc32_r32_membase_disp8(state.asm, "eax", "r9", 0)
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.jmp(state.asm, l_hw_b)
  state.asm = a.mark(state.asm, l_sw)
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.lea_r11_rip(state.asm, "crc32c_table")
  state.asm = a.mark(state.asm, l_sw_loop)
  state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jcc(state.asm, "e", l_finish)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r9", 0)
  state.asm = a.xor_r32_r32(state.asm, "edx", "eax")
  state.asm = a.and_r32_imm(state.asm, "edx", 0xFF)
  state.asm = a.shr_r32_imm8(state.asm, "eax", 8)
  state.asm = a.mov_r32_mem_bis(state.asm, "edx", "r11", "rdx", 4, 0)
  state.asm = a.xor_r32_r32(state.asm, "eax", "edx")
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.jmp(state.asm, l_sw_loop)
  state.asm = a.mark(state.asm, l_finish)
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit IEEE CRC32 with PCLMUL folding for at least 64 bytes and an exact table tail. Folding/reduction adapted from Intel ISA-L; see THIRD_PARTY_NOTICES.md. Uses only volatile XMM registers, no overreads or allocation.
/// @param state Value supplied for `state`.
function emit_crc32_update_raw_function(state)
  state = _ensure_crc_tables(state)
  state.rdata = d.rdata_add_bytes(state.rdata, "crc32_fold_constants", fromHex("9e00aacc00000000d0971975010000009e00aacc000000002461cd6301000000401601f701000000400671db0100000000000000ffffffffffffffffffffffffffffffffffffffff0000000000000000"))
  state.asm = a.mark(state.asm, "fn_crc32_update_raw")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "crc32_sw_loop_" + lid
  l_finish = "crc32_finish_" + lid
  l_table = "crc32_table_" + lid
  l_fold = "crc32_fold_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "r8d")
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 64)
  state.asm = a.jcc(state.asm, "b", l_table)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 32)
  state.asm = a.jcc(state.asm, "e", l_table)
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.movq_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r9", 0)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.lea_r11_rip(state.asm, "crc32_fold_constants")
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm3", "r11", 0)
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.sub_r32_imm(state.asm, "r10d", 16)
  state.asm = a.mark(state.asm, l_fold)
  state.asm = a.movapd_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.pclmulqdq_xmm_xmm_imm8(state.asm, "xmm0", "xmm3", 1)
  state.asm = a.pclmulqdq_xmm_xmm_imm8(state.asm, "xmm1", "xmm3", 16)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r9", 0)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.sub_r32_imm(state.asm, "r10d", 16)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 16)
  state.asm = a.jcc(state.asm, "ae", l_fold)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm3", "r11", 16)
  state.asm = a.movapd_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.pclmulqdq_xmm_xmm_imm8(state.asm, "xmm0", "xmm3", 0)
  state.asm = a.psrldq_xmm_imm8(state.asm, "xmm1", 8)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.movapd_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.pslldq_xmm_imm8(state.asm, "xmm0", 4)
  state.asm = a.pclmulqdq_xmm_xmm_imm8(state.asm, "xmm0", "xmm3", 16)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm3", "r11", 48)
  state.asm = a.pand_xmm_xmm(state.asm, "xmm0", "xmm3")
  state.asm = a.movapd_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.movapd_xmm_xmm(state.asm, "xmm2", "xmm0")
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm3", "r11", 32)
  state.asm = a.pclmulqdq_xmm_xmm_imm8(state.asm, "xmm0", "xmm3", 0)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm2")
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm2", "r11", 64)
  state.asm = a.pand_xmm_xmm(state.asm, "xmm0", "xmm2")
  state.asm = a.movapd_xmm_xmm(state.asm, "xmm2", "xmm0")
  state.asm = a.pclmulqdq_xmm_xmm_imm8(state.asm, "xmm0", "xmm3", 16)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm2")
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.psrldq_xmm_imm8(state.asm, "xmm0", 8)
  state.asm = a.movd_r32_xmm(state.asm, "eax", "xmm0")
  state.asm = a.lea_r11_rip(state.asm, "crc32_table")
  state.asm = a.jmp(state.asm, l_loop)
  state.asm = a.mark(state.asm, l_table)
  state.asm = a.mov_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "r8d")
  state.asm = a.lea_r11_rip(state.asm, "crc32_table")
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jcc(state.asm, "e", l_finish)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r9", 0)
  state.asm = a.xor_r32_r32(state.asm, "edx", "eax")
  state.asm = a.and_r32_imm(state.asm, "edx", 0xFF)
  state.asm = a.shr_r32_imm8(state.asm, "eax", 8)
  state.asm = a.mov_r32_mem_bis(state.asm, "edx", "r11", "rdx", 4, 0)
  state.asm = a.xor_r32_r32(state.asm, "eax", "edx")
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.jmp(state.asm, l_loop)
  state.asm = a.mark(state.asm, l_finish)
  state.asm = a.xor_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.ret(state.asm)
  return state
end function

/// Validate tagged arguments once before entering a raw CRC hot loop.
/// @internal
function _emit_native_crc_wrapper(state, label, raw_label)
  state.asm = a.mark(state.asm, label)
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = label + "_fail_" + lid
  l_done = label + "_done_" + lid
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
  state.asm = a.jcc(state.asm, "l", l_fail)
  state.asm = a.mov_r64_imm64(state.asm, "r10", 0xFFFFFFFF)
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "r10")
  state.asm = a.jcc(state.asm, "a", l_fail)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "ecx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rdx", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rdx")
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rdx", 4)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
  state.asm = a.cmp_r64_imm(state.asm, "r8", 0)
  state.asm = a.jcc(state.asm, "l", l_fail)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.sar_r64_imm8(state.asm, "r9", 3)
  state.asm = a.cmp_r64_imm(state.asm, "r9", 0)
  state.asm = a.jcc(state.asm, "l", l_fail)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.add_r64_r64(state.asm, "rax", "r9")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r11")
  state.asm = a.jcc(state.asm, "a", l_fail)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x30, "r9d")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x28)
  state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "rdx", "r8", 1, 8)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x20)
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x30)
  state.asm = a.call(state.asm, raw_label)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit native crc32c function in the native runtime.
/// @param state Value supplied for `state`.
function emit_native_crc32c_function(state)
  return _emit_native_crc_wrapper(state, "fn_native_crc32c", "fn_crc32c_update_raw")
end function

/// Emit emit native crc32 function in the native runtime.
/// @param state Value supplied for `state`.
function emit_native_crc32_function(state)
  return _emit_native_crc_wrapper(state, "fn_native_crc32", "fn_crc32_update_raw")
end function

/// Emit emit scan nul bytes function in the native runtime.
/// @param state Value supplied for `state`.
function emit_scan_nul_bytes_function(state)
  state.asm = a.mark(state.asm, "fn_scan_nul_bytes")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_avx_setup = "scan0b_avx_setup_" + lid
  l_avx_loop = "scan0b_avx_loop_" + lid
  l_avx_found = "scan0b_avx_found_" + lid
  l_avx_done = "scan0b_avx_done_" + lid
  l_sse_setup = "scan0b_sse_setup_" + lid
  l_sse_loop = "scan0b_sse_loop_" + lid
  l_sse_found = "scan0b_sse_found_" + lid
  l_tail = "scan0b_tail_" + lid
  l_tail_loop = "scan0b_tail_loop_" + lid
  l_done = "scan0b_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.xor_r32_r32(state.asm, "r9d", "r9d")

  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_has_avx2")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_sse_setup)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 32)
  state.asm = a.jcc(state.asm, "b", l_sse_setup)

  state.asm = a.mark(state.asm, l_avx_setup)
  state.asm = a.vpxor_ymm_ymm_ymm(state.asm, "ymm0", "ymm0", "ymm0")
  state.asm = a.mark(state.asm, l_avx_loop)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.sub_r32_imm(state.asm, "eax", 32)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.jcc(state.asm, "l", l_avx_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "r8", "r9", 1, 0)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm1", "r11", 0)
  state.asm = a.vpcmpeqb_ymm_ymm_ymm(state.asm, "ymm1", "ymm1", "ymm0")
  state.asm = a.vpmovmskb_r32_ymm(state.asm, "eax", "ymm1")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_avx_found)
  state.asm = a.add_r32_imm(state.asm, "r9d", 32)
  state.asm = a.jmp(state.asm, l_avx_loop)

  state.asm = a.mark(state.asm, l_avx_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_avx_done)
  state.asm = a.vzeroupper(state.asm)

  state.asm = a.mark(state.asm, l_sse_setup)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm0")
  state.asm = a.mark(state.asm, l_sse_loop)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.sub_r32_imm(state.asm, "eax", 16)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.jcc(state.asm, "l", l_tail)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "r8", "r9", 1, 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r11", 0)
  state.asm = a.pcmpeqb_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "eax", "xmm1")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_sse_found)
  state.asm = a.add_r32_imm(state.asm, "r9d", 16)
  state.asm = a.jmp(state.asm, l_sse_loop)

  state.asm = a.mark(state.asm, l_sse_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_tail)
  state.asm = a.mark(state.asm, l_tail_loop)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "r10d")
  state.asm = a.jcc(state.asm, "ge", l_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "r8", "r9", 1, 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.inc_r32(state.asm, "r9d")
  state.asm = a.jmp(state.asm, l_tail_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r32_r32(state.asm, "edx", "r9d")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit scan byte2 bytes function in the native runtime.
/// @param state Value supplied for `state`.
function emit_scan_byte2_bytes_function(state)
  state.asm = a.mark(state.asm, "fn_scan_byte2_bytes")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_sse_loop = "scan2b_sse_loop_" + lid
  l_sse_found = "scan2b_sse_found_" + lid
  l_tail = "scan2b_tail_" + lid
  l_tail_loop = "scan2b_tail_loop_" + lid
  l_done = "scan2b_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "edx")

  state.asm = a.movzx_r32_r8(state.asm, "eax", "r8b")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 8)
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 16)
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 32)
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.movq_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.punpcklqdq_xmm_xmm(state.asm, "xmm0", "xmm0")

  state.asm = a.movzx_r32_r8(state.asm, "eax", "r9b")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 8)
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 16)
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 32)
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.movq_xmm_r64(state.asm, "xmm2", "rax")
  state.asm = a.punpcklqdq_xmm_xmm(state.asm, "xmm2", "xmm2")

  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")

  state.asm = a.mark(state.asm, l_sse_loop)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r11d")
  state.asm = a.sub_r32_imm(state.asm, "eax", 16)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "l", l_tail)
  state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r10", "rcx", 1, 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "rax", 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm3", "rax", 0)
  state.asm = a.pcmpeqb_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.pcmpeqb_xmm_xmm(state.asm, "xmm3", "xmm2")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "eax", "xmm1")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "edx", "xmm3")
  state.asm = a.or_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_sse_found)
  state.asm = a.add_r32_imm(state.asm, "ecx", 16)
  state.asm = a.jmp(state.asm, l_sse_loop)

  state.asm = a.mark(state.asm, l_sse_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.add_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_tail)
  state.asm = a.mark(state.asm, l_tail_loop)
  state.asm = a.cmp_r32_r32(state.asm, "ecx", "r11d")
  state.asm = a.jcc(state.asm, "ge", l_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r10", "rcx", 1, 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
  state.asm = a.movzx_r32_r8(state.asm, "edx", "r8b")
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.movzx_r32_r8(state.asm, "edx", "r9b")
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.inc_r32(state.asm, "ecx")
  state.asm = a.jmp(state.asm, l_tail_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit scan nul wchars function in the native runtime.
/// @param state Value supplied for `state`.
function emit_scan_nul_wchars_function(state)
  state.asm = a.mark(state.asm, "fn_scan_nul_wchars")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_avx_setup = "scan0w_avx_setup_" + lid
  l_avx_loop = "scan0w_avx_loop_" + lid
  l_avx_found = "scan0w_avx_found_" + lid
  l_avx_done = "scan0w_avx_done_" + lid
  l_sse_setup = "scan0w_sse_setup_" + lid
  l_sse_loop = "scan0w_sse_loop_" + lid
  l_sse_found = "scan0w_sse_found_" + lid
  l_tail = "scan0w_tail_" + lid
  l_tail_loop = "scan0w_tail_loop_" + lid
  l_done = "scan0w_done_" + lid
  l_tail_cont = "scan0w_tail_cont_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.xor_r32_r32(state.asm, "r9d", "r9d")

  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_has_avx2")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_sse_setup)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 16)
  state.asm = a.jcc(state.asm, "b", l_sse_setup)

  state.asm = a.mark(state.asm, l_avx_setup)
  state.asm = a.vpxor_ymm_ymm_ymm(state.asm, "ymm0", "ymm0", "ymm0")
  state.asm = a.mark(state.asm, l_avx_loop)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.sub_r32_imm(state.asm, "eax", 16)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.jcc(state.asm, "l", l_avx_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "r8", "r9", 2, 0)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm1", "r11", 0)
  state.asm = a.vpcmpeqw_ymm_ymm_ymm(state.asm, "ymm1", "ymm1", "ymm0")
  state.asm = a.vpmovmskb_r32_ymm(state.asm, "eax", "ymm1")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_avx_found)
  state.asm = a.add_r32_imm(state.asm, "r9d", 16)
  state.asm = a.jmp(state.asm, l_avx_loop)

  state.asm = a.mark(state.asm, l_avx_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.shr_r32_imm8(state.asm, "eax", 1)
  state.asm = a.add_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_avx_done)
  state.asm = a.vzeroupper(state.asm)

  state.asm = a.mark(state.asm, l_sse_setup)
  state.asm = a.pxor_xmm_xmm(state.asm, "xmm0", "xmm0")
  state.asm = a.mark(state.asm, l_sse_loop)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.sub_r32_imm(state.asm, "eax", 8)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.jcc(state.asm, "l", l_tail)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "r8", "r9", 2, 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r11", 0)
  state.asm = a.pcmpeqw_xmm_xmm(state.asm, "xmm1", "xmm0")
  state.asm = a.pmovmskb_r32_xmm(state.asm, "eax", "xmm1")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_sse_found)
  state.asm = a.add_r32_imm(state.asm, "r9d", 8)
  state.asm = a.jmp(state.asm, l_sse_loop)

  state.asm = a.mark(state.asm, l_sse_found)
  state.asm = a.bsf_r32_r32(state.asm, "eax", "eax")
  state.asm = a.shr_r32_imm8(state.asm, "eax", 1)
  state.asm = a.add_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_tail)
  state.asm = a.mark(state.asm, l_tail_loop)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "r10d")
  state.asm = a.jcc(state.asm, "ge", l_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "r8", "r9", 2, 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_tail_cont)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r11", 1)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.mark(state.asm, l_tail_cont)
  state.asm = a.inc_r32(state.asm, "r9d")
  state.asm = a.jmp(state.asm, l_tail_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r32_r32(state.asm, "edx", "r9d")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit bytes hash function in the native runtime.
/// @param state Value supplied for `state`.
function emit_bytes_hash_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_hash")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "bhash_fail_" + lid
  l_loop = "bhash_loop_" + lid
  l_done = "bhash_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)

  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "r9", 4)
  state.asm = a.mov_r64_imm64(state.asm, "rax", 2166136261)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.cmp_r32_r32(state.asm, "ecx", "r11d")
  state.asm = a.jcc(state.asm, "ge", l_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "r9", "rcx", 1, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r10d", "r10", 0)
  state.asm = a.xor_r64_r64(state.asm, "rax", "r10")
  state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", 16777619)
  state.asm = a.and_r64_imm(state.asm, "rax", 0xFFFFFFFF)
  state.asm = a.inc_r32(state.asm, "ecx")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm8(state.asm, "rax", c.TAG_INT)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit string hash function in the native runtime.
/// @param state Value supplied for `state`.
function emit_string_hash_function(state)
  state.asm = a.mark(state.asm, "fn_string_hash")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "shash_fail_" + lid
  l_loop = "shash_loop_" + lid
  l_done = "shash_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "ne", l_fail)

  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "r9", 4)
  state.asm = a.mov_r64_imm64(state.asm, "rax", 2166136261)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.cmp_r32_r32(state.asm, "ecx", "r11d")
  state.asm = a.jcc(state.asm, "ge", l_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "r9", "rcx", 1, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "r10d", "r10", 0)
  state.asm = a.xor_r64_r64(state.asm, "rax", "r10")
  state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", 16777619)
  state.asm = a.and_r64_imm(state.asm, "rax", 0xFFFFFFFF)
  state.asm = a.inc_r32(state.asm, "ecx")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm8(state.asm, "rax", c.TAG_INT)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit bytes startswith function in the native runtime.
/// @param state Value supplied for `state`.
function emit_bytes_startswith_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_startswith")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_false = "bstarts_false_" + lid
  l_true = "bstarts_true_" + lid
  l_done = "bstarts_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r8", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_false)

  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r8", 4)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "r9", 4)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.cmp_r32_r32(state.asm, "r11d", "r10d")
  state.asm = a.jcc(state.asm, "g", l_false)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r8", 8)
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r9", 8)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "r11d")
  state.asm = a.call(state.asm, "fn_mem_eq_bytes")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit bytes endswith function in the native runtime.
/// @param state Value supplied for `state`.
function emit_bytes_endswith_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_endswith")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_false = "bends_false_" + lid
  l_true = "bends_true_" + lid
  l_done = "bends_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r8", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_false)

  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r8", 4)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "r9", 4)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.cmp_r32_r32(state.asm, "r11d", "r10d")
  state.asm = a.jcc(state.asm, "g", l_false)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r10d")
  state.asm = a.sub_r32_r32(state.asm, "eax", "r11d")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r8", 8)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r9", 8)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "r11d")
  state.asm = a.call(state.asm, "fn_mem_eq_bytes")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit bytes indexof function in the native runtime.
/// @param state Value supplied for `state`.
function emit_bytes_indexof_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_indexof")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "bidx_fail_" + lid
  l_not_found = "bidx_not_found_" + lid
  l_start_nonneg = "bidx_start_nonneg_" + lid
  l_start_in_range = "bidx_start_in_range_" + lid
  l_prepare = "bidx_prepare_" + lid
  l_found = "bidx_found_" + lid
  l_done = "bidx_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "r11", 4)

  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)

  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.sar_r64_imm8(state.asm, "r8", 3)
  state.asm = a.cmp_r64_imm(state.asm, "r8", 0)
  state.asm = a.jcc(state.asm, "ge", l_start_nonneg)
  state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.mark(state.asm, l_start_nonneg)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "le", l_start_in_range)
  state.asm = a.mov_r64_r64(state.asm, "r8", "r9")
  state.asm = a.mark(state.asm, l_start_in_range)

  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r10", 4)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "edx")
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "ne", l_prepare)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm8(state.asm, "rax", c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_prepare)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "r9d")
  state.asm = a.jcc(state.asm, "g", l_not_found)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x24, "r8d")
  state.asm = a.lea_r64_mem_bis(state.asm, "rcx", "r11", "r8", 1, 8)
  state.asm = a.mov_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.sub_r32_r32(state.asm, "eax", "r8d")
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.lea_r64_membase_disp(state.asm, "r8", "r10", 8)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rsp", 0x20)
  state.asm = a.call(state.asm, "fn_mem_indexof")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.jcc(state.asm, "e", l_not_found)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rsp", 0x24)
  state.asm = a.add_r32_r32(state.asm, "eax", "r9d")

  state.asm = a.mark(state.asm, l_found)
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm8(state.asm, "rax", c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_not_found)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_int(-1))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit bytes lastindexof function in the native runtime.
/// @param state Value supplied for `state`.
function emit_bytes_lastindexof_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_lastindexof")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "bridx_fail_" + lid
  l_not_found = "bridx_not_found_" + lid
  l_prepare = "bridx_prepare_" + lid
  l_found = "bridx_found_" + lid
  l_done = "bridx_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "r11", 4)

  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r10", 4)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "edx")
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "ne", l_prepare)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm8(state.asm, "rax", c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_prepare)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "r9d")
  state.asm = a.jcc(state.asm, "g", l_not_found)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
  state.asm = a.mov_r32_r32(state.asm, "edx", "r9d")
  state.asm = a.lea_r64_membase_disp(state.asm, "r8", "r10", 8)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rsp", 0x20)
  state.asm = a.call(state.asm, "fn_mem_lastindexof")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0xFFFFFFFF)
  state.asm = a.jcc(state.asm, "e", l_not_found)

  state.asm = a.mark(state.asm, l_found)
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm8(state.asm, "rax", c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_not_found)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_int(-1))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit bytes compare function in the native runtime.
/// @param state Value supplied for `state`.
function emit_bytes_compare_function(state)
  state.asm = a.mark(state.asm, "fn_bytes_compare")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "bcmp_fail_" + lid
  l_loop = "bcmp_loop_" + lid
  l_done = "bcmp_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r8", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r9", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_fail)

  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r8", 4)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "r9", 4)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "r10d")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x24, "r11d")
  state.asm = a.xor_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.cmp_r32_r32(state.asm, "r11d", "r10d")
  state.asm = a.jcc(state.asm, "ge", l_loop)
  state.asm = a.mov_r32_r32(state.asm, "r10d", "r11d")

  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "rax", "r8", "rcx", 1, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rax", 0)
  state.asm = a.lea_r64_mem_bis(state.asm, "rdx", "r9", "rcx", 1, 8)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rdx", 0)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "b", l_done + "_neg")
  state.asm = a.jcc(state.asm, "a", l_done + "_pos")
  state.asm = a.inc_r64(state.asm, "rcx")
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x20)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x24)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "b", l_done + "_neg")
  state.asm = a.jcc(state.asm, "a", l_done + "_pos")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_int(0))
  state.asm = a.jmp(state.asm, l_done + "_ret")

  state.asm = a.mark(state.asm, l_done + "_neg")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_int(-1))
  state.asm = a.jmp(state.asm, l_done + "_ret")

  state.asm = a.mark(state.asm, l_done + "_pos")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_int(1))
  state.asm = a.jmp(state.asm, l_done + "_ret")

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

  state.asm = a.mark(state.asm, l_done + "_ret")
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit builtin copy string bytes function in the native runtime.
/// @param state Value supplied for `state`.
function emit_builtin_copyStringBytes_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_copyStringBytes")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret_void = "bcopys_ret_void_" + lid
  l_len_dst = "bcopys_len_dst_" + lid
  l_len_src = "bcopys_len_src_" + lid

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 5)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "r8")
  state.asm = a.mov_r64_r64(state.asm, "r8", "r9")

  // dst must be OBJ_BYTES
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  // dstOff -> r9d
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r9d", "eax")

  // src must be OBJ_STRING
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  // srcOff -> r8d
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "eax")

  // len -> edx
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x28)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")

  // Clamp length to available tail room in both buffers.
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "eax")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "eax", "r9d")

  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r10", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r8d", "ecx")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "ecx", "r8d")

  state.asm = a.cmp_r32_r32(state.asm, "edx", "eax")
  state.asm = a.jcc(state.asm, "le", l_len_dst)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.mark(state.asm, l_len_dst)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.jcc(state.asm, "le", l_len_src)
  state.asm = a.mov_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.mark(state.asm, l_len_src)
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "le", l_ret_void)

  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "edx")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
  state.asm = a.add_r64_r64(state.asm, "rcx", "r9")
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r10", 8)
  state.asm = a.add_r64_r64(state.asm, "rdx", "r8")
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x20)
  state.asm = a.call(state.asm, "fn_copy_bytes")

  state.asm = a.mark(state.asm, l_ret_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Copy non-overlapping ranges with bounded small loads, vectors, and ERMS from 64 KiB. FSRM alone does not select short REP, which regresses unaligned Zen copies.
/// @param state Value supplied for `state`.
function emit_copy_bytes_function(state)
  state.asm = a.mark(state.asm, "fn_copy_bytes")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret = "cpy_ret_" + lid
  l_scalar_small = "cpy_scalar_small_" + lid
  l_scalar_loop = "cpy_scalar_loop_" + lid
  l_qword_small = "cpy_qword_small_" + lid
  l_xmm_small = "cpy_xmm_small_" + lid
  l_large = "cpy_large_" + lid
  l_avx_loop = "cpy_avx_loop_" + lid
  l_avx_done = "cpy_avx_done_" + lid
  l_avx_tail = "cpy_avx_tail_" + lid
  l_rep = "cpy_rep_" + lid
  l_dispatch = "cpy_dispatch_" + lid
  l_vector = "cpy_vector_" + lid

  state.asm = a.test_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 8)
  state.asm = a.jcc(state.asm, "b", l_scalar_small)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 16)
  state.asm = a.jcc(state.asm, "b", l_qword_small)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 32)
  state.asm = a.jcc(state.asm, "be", l_xmm_small)
  state.asm = a.jmp(state.asm, l_large)

  state.asm = a.mark(state.asm, l_scalar_small)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.mark(state.asm, l_scalar_loop)
  state.asm = a.mov_r8_membase_disp(state.asm, "al", "r10", 0)
  state.asm = a.mov_membase_disp_r8(state.asm, "r9", 0, "al")
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.inc_r64(state.asm, "r10")
  state.asm = a.dec_r32(state.asm, "r11d")
  state.asm = a.jcc(state.asm, "ne", l_scalar_loop)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_qword_small)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdx", 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "rcx", 0, "rax")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.sub_r32_imm(state.asm, "r11d", 8)
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "rdx", "r11", 1, 0)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r10", 0)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "rcx", "r11", 1, 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 0, "rax")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_xmm_small)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "rdx", 0)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "rcx", 0, "xmm0")
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 16)
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.sub_r32_imm(state.asm, "r11d", 16)
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "rdx", "r11", 1, 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "r10", 0)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "rcx", "r11", 1, 0)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 0, "xmm0")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_large)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 64)
  state.asm = a.jcc(state.asm, "a", l_dispatch)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "rdx", 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "rdx", 16)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "rcx", 0, "xmm0")
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "rcx", 16, "xmm1")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.sub_r32_imm(state.asm, "r11d", 32)
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "rdx", "r11", 1, 0)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "rcx", "r11", 1, 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm0", "r10", 0)
  state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm1", "r10", 16)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 0, "xmm0")
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 16, "xmm1")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_dispatch)
  // Keep doubling string copies below 64 KiB vectorized: an earlier REP
  // crossover regresses allocation-heavy stringRepeat workloads on Zen.
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 65536)
  state.asm = a.jcc(state.asm, "b", l_vector)
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_features_active")
  state.asm = a.and_r32_imm(state.asm, "eax", 128)
  state.asm = a.jcc(state.asm, "ne", l_rep)
  state.asm = a.mark(state.asm, l_vector)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.mov_eax_rip_dword(state.asm, "cpu_has_avx2")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_rep)

  state.asm = a.mark(state.asm, l_avx_loop)
  // Interleave loads/stores: grouping both loads penalizes the measured
  // hot-source / newly allocated destination string-concatenation case.
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm0", "r10", 0)
  state.asm = a.vmovdqu_membase_disp_ymm(state.asm, "r9", 0, "ymm0")
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm1", "r10", 32)
  state.asm = a.vmovdqu_membase_disp_ymm(state.asm, "r9", 32, "ymm1")
  state.asm = a.add_r64_imm(state.asm, "r9", 64)
  state.asm = a.add_r64_imm(state.asm, "r10", 64)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 64)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 64)
  state.asm = a.jcc(state.asm, "ae", l_avx_loop)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 32)
  state.asm = a.jcc(state.asm, "b", l_avx_tail)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm0", "r10", 0)
  state.asm = a.vmovdqu_membase_disp_ymm(state.asm, "r9", 0, "ymm0")
  state.asm = a.add_r64_imm(state.asm, "r9", 32)
  state.asm = a.add_r64_imm(state.asm, "r10", 32)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 32)
  state.asm = a.mark(state.asm, l_avx_tail)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_avx_done)
  state.asm = a.lea_r64_mem_bis(state.asm, "r10", "r10", "r11", 1, -32)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "r9", "r11", 1, -32)
  state.asm = a.vmovdqu_ymm_membase_disp(state.asm, "ymm0", "r10", 0)
  state.asm = a.vmovdqu_membase_disp_ymm(state.asm, "r9", 0, "ymm0")
  state.asm = a.mark(state.asm, l_avx_done)
  state.asm = a.vzeroupper(state.asm)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_rep)
  state.asm = a.push_reg(state.asm, "rsi")
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "r8d")
  state.asm = a.rep_movsb(state.asm)
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.pop_reg(state.asm, "rsi")

  state.asm = a.mark(state.asm, l_ret)
  state.asm = a.ret(state.asm)
  return state
end function

/// Move RCX/RDX/R8D bytes safely across overlapping source and destination.
/// Disjoint intervals retain the optimized copy helper. Directional qword copies
/// keep aligned array cells intact while concurrent GC scans their tagged values.
/// @param state Value supplied for `state`.
function emit_move_bytes_function(state)
  state.asm = a.mark(state.asm, "fn_move_bytes")
  // Tail jumps do not participate in the assembler's call tracking.
  state.used_helpers = state.used_helpers + ["fn_copy_bytes"]
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret = "move_ret_" + lid
  l_lower = "move_lower_" + lid
  l_copy = "move_copy_" + lid
  l_backward = "move_backward_" + lid
  l_backward_bytes = "move_backward_bytes_" + lid
  l_backward_byte_loop = "move_backward_byte_loop_" + lid
  l_forward = "move_forward_" + lid
  l_forward_bytes = "move_forward_bytes_" + lid
  l_forward_byte_loop = "move_forward_byte_loop_" + lid

  state.asm = a.test_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r32_r32(state.asm, "r11d", "r8d")
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "b", l_lower)

  // dst > src: use the pointer distance to avoid end-address overflow.
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.sub_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r8")
  state.asm = a.jcc(state.asm, "ae", l_copy)
  state.asm = a.add_r64_r64(state.asm, "r9", "r8")
  state.asm = a.add_r64_r64(state.asm, "r10", "r8")
  state.asm = a.mark(state.asm, l_backward)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 8)
  state.asm = a.jcc(state.asm, "b", l_backward_bytes)
  state.asm = a.sub_r64_imm(state.asm, "r9", 8)
  state.asm = a.sub_r64_imm(state.asm, "r10", 8)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r10", 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 0, "rax")
  state.asm = a.sub_r32_imm(state.asm, "r11d", 8)
  state.asm = a.jmp(state.asm, l_backward)

  state.asm = a.mark(state.asm, l_backward_bytes)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mark(state.asm, l_backward_byte_loop)
  state.asm = a.dec_r64(state.asm, "r9")
  state.asm = a.dec_r64(state.asm, "r10")
  state.asm = a.mov_r8_membase_disp(state.asm, "al", "r10", 0)
  state.asm = a.mov_membase_disp_r8(state.asm, "r9", 0, "al")
  state.asm = a.dec_r32(state.asm, "r11d")
  state.asm = a.jcc(state.asm, "ne", l_backward_byte_loop)
  state.asm = a.jmp(state.asm, l_ret)

  // dst < src: forward copies preserve unread source bytes.
  state.asm = a.mark(state.asm, l_lower)
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.sub_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r8")
  state.asm = a.jcc(state.asm, "ae", l_copy)
  // REP MOVSQ has a setup cost on short ranges, but avoids one branch
  // per qword on larger forward-overlapping copies. Keep qword stores
  // atomic for tagged array cells while the concurrent collector scans.
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 1024)
  state.asm = a.jcc(state.asm, "b", l_forward)
  state.asm = a.push_reg(state.asm, "rsi")
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r9")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "r11d")
  state.asm = a.shr_r32_imm8(state.asm, "ecx", 3)
  state.asm = a.rep_movsq(state.asm)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rdi")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rsi")
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.pop_reg(state.asm, "rsi")
  state.asm = a.and_r32_imm(state.asm, "r11d", 7)
  state.asm = a.jmp(state.asm, l_forward_bytes)
  state.asm = a.mark(state.asm, l_forward)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", 8)
  state.asm = a.jcc(state.asm, "b", l_forward_bytes)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r10", 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 0, "rax")
  state.asm = a.add_r64_imm(state.asm, "r9", 8)
  state.asm = a.add_r64_imm(state.asm, "r10", 8)
  state.asm = a.sub_r32_imm(state.asm, "r11d", 8)
  state.asm = a.jmp(state.asm, l_forward)

  state.asm = a.mark(state.asm, l_forward_bytes)
  state.asm = a.test_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mark(state.asm, l_forward_byte_loop)
  state.asm = a.mov_r8_membase_disp(state.asm, "al", "r10", 0)
  state.asm = a.mov_membase_disp_r8(state.asm, "r9", 0, "al")
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.inc_r64(state.asm, "r10")
  state.asm = a.dec_r32(state.asm, "r11d")
  state.asm = a.jcc(state.asm, "ne", l_forward_byte_loop)
  state.asm = a.mark(state.asm, l_ret)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_copy)
  state.asm = a.jmp(state.asm, "fn_copy_bytes")
  return state
end function

/// Fill bounded ranges with SSE2 through 256 bytes, then the established REP STOSB path. Avoid dispatch loads and unnecessary vector setup for large fills; FSRM is not a store capability.
/// @param state Value supplied for `state`.
function emit_fill_bytes_function(state)
  state.asm = a.mark(state.asm, "fn_fill_bytes")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret = "fillb_ret_" + lid
  l_scalar = "fillb_scalar_" + lid
  l_scalar_loop = "fillb_scalar_loop_" + lid
  l_after_pattern = "fillb_after_pattern_" + lid
  l_qword = "fillb_qword_" + lid
  l_xmm = "fillb_xmm_" + lid
  l_xmm_loop = "fillb_xmm_loop_" + lid
  l_tail = "fillb_tail_" + lid
  l_rep = "fillb_rep_" + lid

  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.cmp_r32_imm(state.asm, "edx", 8)
  state.asm = a.jcc(state.asm, "b", l_scalar)
  // Avoid dispatch-global loads and vector setup for cache-sized STOS workloads.
  state.asm = a.cmp_r32_imm(state.asm, "edx", 256)
  state.asm = a.jcc(state.asm, "a", l_rep)

  state.asm = a.movzx_r32_r8(state.asm, "eax", "r8b")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "r10", 8)
  state.asm = a.or_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "r10", 16)
  state.asm = a.or_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.shl_r64_imm8(state.asm, "r10", 32)
  state.asm = a.or_r64_r64(state.asm, "rax", "r10")
  state.asm = a.jmp(state.asm, l_after_pattern)

  state.asm = a.mark(state.asm, l_scalar)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.mark(state.asm, l_scalar_loop)
  state.asm = a.mov_membase_disp_r8(state.asm, "r9", 0, "r8b")
  state.asm = a.inc_r64(state.asm, "r9")
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.jcc(state.asm, "ne", l_scalar_loop)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_after_pattern)
  state.asm = a.cmp_r32_imm(state.asm, "edx", 16)
  state.asm = a.jcc(state.asm, "b", l_qword)

  state.asm = a.movq_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.punpcklqdq_xmm_xmm(state.asm, "xmm0", "xmm0")
  state.asm = a.cmp_r32_imm(state.asm, "edx", 32)
  state.asm = a.jcc(state.asm, "be", l_xmm)

  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.mark(state.asm, l_xmm_loop)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 16)
  state.asm = a.jcc(state.asm, "b", l_tail)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 0, "xmm0")
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.sub_r32_imm(state.asm, "r10d", 16)
  state.asm = a.jmp(state.asm, l_xmm_loop)

  state.asm = a.mark(state.asm, l_qword)
  state.asm = a.mov_membase_disp_r64(state.asm, "rcx", 0, "rax")
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.sub_r32_imm(state.asm, "r10d", 8)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "rcx", "r10", 1, 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 0, "rax")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_xmm)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "rcx", 0, "xmm0")
  state.asm = a.cmp_r32_imm(state.asm, "edx", 16)
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.sub_r32_imm(state.asm, "r10d", 16)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "rcx", "r10", 1, 0)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 0, "xmm0")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_tail)
  state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jcc(state.asm, "e", l_ret)
  // At least two vectors were stored; the final overlapping vector is in bounds.
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "r9", "r10", 1, -16)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 0, "xmm0")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_rep)
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "rcx")
  state.asm = a.mov_r8_r8(state.asm, "al", "r8b")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "edx")
  state.asm = a.rep_stosb(state.asm)
  state.asm = a.pop_reg(state.asm, "rdi")

  state.asm = a.mark(state.asm, l_ret)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit fill qwords function in the native runtime.
/// @param state Value supplied for `state`.
function emit_fill_qwords_function(state)
  state.asm = a.mark(state.asm, "fn_fill_qwords")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret = "fillq_ret_" + lid
  l_small = "fillq_small_" + lid
  l_rep = "fillq_rep_" + lid

  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.cmp_r32_imm(state.asm, "edx", 1)
  state.asm = a.jcc(state.asm, "e", l_small)
  state.asm = a.cmp_r32_imm(state.asm, "edx", 4)
  state.asm = a.jcc(state.asm, "a", l_rep)

  state.asm = a.movq_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.punpcklqdq_xmm_xmm(state.asm, "xmm0", "xmm0")
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "rcx", 0, "xmm0")
  state.asm = a.cmp_r32_imm(state.asm, "edx", 2)
  state.asm = a.jcc(state.asm, "e", l_ret)
  state.asm = a.mov_r32_r32(state.asm, "r10d", "edx")
  state.asm = a.shl_r32_imm8(state.asm, "r10d", 3)
  state.asm = a.sub_r32_imm(state.asm, "r10d", 16)
  state.asm = a.lea_r64_mem_bis(state.asm, "r9", "rcx", "r10", 1, 0)
  state.asm = a.movdqu_membase_disp_xmm(state.asm, "r9", 0, "xmm0")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_small)
  state.asm = a.mov_membase_disp_r64(state.asm, "rcx", 0, "rax")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_rep)
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "rcx")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "edx")
  state.asm = a.rep_stosq(state.asm)
  state.asm = a.pop_reg(state.asm, "rdi")

  state.asm = a.mark(state.asm, l_ret)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit int to dec function in the native runtime.
/// @param state Value supplied for `state`.
function emit_int_to_dec_function(state)
  state.asm = a.mark(state.asm, "fn_int_to_dec")
  state.asm = a.push_reg(state.asm, "rdi")

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.sar_rax_imm8(state.asm, 3)

  state.asm = a.lea_r9_rip(state.asm, "intbuf_end")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r9")

  // rax == 0 -> "0"
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "nz", "itd_nonzero")
  state.asm = a.dec_r64(state.asm, "rdi")
  state.asm = a.mov_membase_disp_imm8(state.asm, "rdi", 0, 0x30)
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdi")
  state.asm = a.mov_r32_imm32(state.asm, "edx", 1)
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, "itd_nonzero")
  state.asm = a.xor_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ge", "itd_pos")
  state.asm = a.neg_r64(state.asm, "rax")
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
  state.asm = a.mark(state.asm, "itd_pos")

  // Exact unsigned /10. Emit the reciprocal as halves to preserve all 64 bits.
  state.asm = a.mov_r64_u64_hi_lo_exact(state.asm, "r11", 0xCCCCCCCC, 0xCCCCCCCD)
  state.asm = a.mark(state.asm, "itd_loop")
  state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
  state.asm = a.mul_r64(state.asm, "r11")
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.imul_r64_r64_imm(state.asm, "rdx", "rdx", 10)
  state.asm = a.sub_r64_r64(state.asm, "r8", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r8")
  state.asm = a.add_r8_imm8(state.asm, "dl", 48)
  state.asm = a.dec_r64(state.asm, "rdi")
  state.asm = a.mov_membase_disp_r8(state.asm, "rdi", 0, "dl")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "nz", "itd_loop")

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 0)
  state.asm = a.jcc(state.asm, "e", "itd_done")
  state.asm = a.dec_r64(state.asm, "rdi")
  state.asm = a.mov_membase_disp_imm8(state.asm, "rdi", 0, 0x2D)

  state.asm = a.mark(state.asm, "itd_done")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdi")
  state.asm = a.mov_r64_r64(state.asm, "r11", "r9")
  state.asm = a.sub_r64_r64(state.asm, "r11", "rdi")
  state.asm = a.mov_r32_r32(state.asm, "edx", "r11d")
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit to number function in the native runtime.
/// @param state Value supplied for `state`.
function emit_toNumber_function(state)
  state.asm = a.mark(state.asm, "fn_toNumber")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_immf = "ton_immf_" + lid
  l_ptr = "ton_ptr_" + lid
  l_float = "ton_float_" + lid
  l_str = "ton_str_" + lid
  l_fail = "ton_fail_" + lid
  l_done = "ton_done_" + lid

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)

  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_immf)

  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "e", l_ptr)

  state.asm = a.jmp(state.asm, l_fail)

  state.asm = a.mark(state.asm, l_immf)
  state = _emit_to_double_xmm(state, 0, l_fail)
  state = _emit_normalize_xmm0_to_value(state)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_ptr)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_float)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "e", l_str)
  state.asm = a.jmp(state.asm, l_fail)

  state.asm = a.mark(state.asm, l_float)
  state = _emit_to_double_xmm(state, 0, l_fail)
  state = _emit_normalize_xmm0_to_value(state)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_str)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
  state.asm = a.lea_r64_membase_disp(state.asm, "r8", "rax", 8)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.add_r64_r64(state.asm, "r9", "rdx")

  l_tl = "ton_tl_" + lid
  l_tl_done = "ton_tl_done_" + lid
  state.asm = a.mark(state.asm, l_tl)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "ge", l_tl_done)
  state.asm = a.mov_r8_membase_disp(state.asm, "al", "r8", 0)
  state.asm = a.cmp_r8_imm8(state.asm, "al", 32)
  state.asm = a.jcc(state.asm, "g", l_tl_done)
  state.asm = a.inc_r64(state.asm, "r8")
  state.asm = a.jmp(state.asm, l_tl)
  state.asm = a.mark(state.asm, l_tl_done)

  l_tr = "ton_tr_" + lid
  l_tr_done = "ton_tr_done_" + lid
  state.asm = a.mark(state.asm, l_tr)
  state.asm = a.cmp_r64_r64(state.asm, "r9", "r8")
  state.asm = a.jcc(state.asm, "le", l_tr_done)
  state.asm = a.mov_r8_membase_disp(state.asm, "al", "r9", -1)
  state.asm = a.cmp_r8_imm8(state.asm, "al", 32)
  state.asm = a.jcc(state.asm, "g", l_tr_done)
  state.asm = a.dec_r64(state.asm, "r9")
  state.asm = a.jmp(state.asm, l_tr)
  state.asm = a.mark(state.asm, l_tr_done)

  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "e", l_fail)

  state.asm = a.xor_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.mov_r8_membase_disp(state.asm, "al", "r8", 0)
  state.asm = a.cmp_r8_imm8(state.asm, "al", 45)
  l_nosign = "ton_nosign_" + lid
  state.asm = a.jcc(state.asm, "ne", l_nosign)
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
  state.asm = a.inc_r64(state.asm, "r8")
  state.asm = a.mark(state.asm, l_nosign)

  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  l_dig = "ton_dig_" + lid
  l_dig_done = "ton_dig_done_" + lid
  state.asm = a.mark(state.asm, l_dig)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "ge", l_dig_done)
  state.asm = a.movzx_r32_membase_disp(state.asm, "ecx", "r8", 0)
  state.asm = a.cmp_r8_imm8(state.asm, "cl", 48)
  state.asm = a.jcc(state.asm, "l", l_dig_done)
  state.asm = a.cmp_r8_imm8(state.asm, "cl", 57)
  state.asm = a.jcc(state.asm, "g", l_dig_done)
  state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", 10)
  state.asm = a.sub_r32_imm(state.asm, "ecx", 48)
  state.asm = a.add_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.inc_r64(state.asm, "r8")
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.jmp(state.asm, l_dig)
  state.asm = a.mark(state.asm, l_dig_done)

  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "z", l_fail)

  l_make_int = "ton_make_int_" + lid
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "e", l_make_int)

  state.asm = a.cmp_membase_disp_imm8(state.asm, "r8", 0, 46)
  state.asm = a.jcc(state.asm, "ne", l_fail)
  state.asm = a.inc_r64(state.asm, "r8")

  state.asm = a.xor_r32_r32(state.asm, "r11d", "r11d")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  l_fd = "ton_fd_" + lid
  l_fd_done = "ton_fd_done_" + lid
  state.asm = a.mark(state.asm, l_fd)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "ge", l_fd_done)
  state.asm = a.movzx_r32_membase_disp(state.asm, "ecx", "r8", 0)
  state.asm = a.cmp_r8_imm8(state.asm, "cl", 48)
  state.asm = a.jcc(state.asm, "l", l_fd_done)
  state.asm = a.cmp_r8_imm8(state.asm, "cl", 57)
  state.asm = a.jcc(state.asm, "g", l_fd_done)
  state.asm = a.imul_r64_r64_imm(state.asm, "r11", "r11", 10)
  state.asm = a.sub_r32_imm(state.asm, "ecx", 48)
  state.asm = a.add_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.inc_r64(state.asm, "r8")
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.jmp(state.asm, l_fd)
  state.asm = a.mark(state.asm, l_fd_done)

  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "z", l_fail)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "ne", l_fail)

  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm1", "r11")
  state.asm = a.mov_rax_u64_hi_lo_exact(state.asm, 1072693248, 0)
  state.asm = a.movq_xmm_r64(state.asm, "xmm2", "rax")
  state.asm = a.mov_rax_u64_hi_lo_exact(state.asm, 1076101120, 0)
  state.asm = a.movq_xmm_r64(state.asm, "xmm3", "rax")

  state.asm = a.mov_r32_r32(state.asm, "ecx", "edx")
  l_pow = "ton_pow_" + lid
  l_pow_done = "ton_pow_done_" + lid
  state.asm = a.mark(state.asm, l_pow)
  state.asm = a.test_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.jcc(state.asm, "z", l_pow_done)
  state.asm = a.mulsd_xmm_xmm(state.asm, "xmm2", "xmm3")
  state.asm = a.dec_r32(state.asm, "ecx")
  state.asm = a.jmp(state.asm, l_pow)
  state.asm = a.mark(state.asm, l_pow_done)

  state.asm = a.divsd_xmm_xmm(state.asm, "xmm1", "xmm2")
  state.asm = a.addsd_xmm_xmm(state.asm, "xmm0", "xmm1")

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 0)
  l_pos = "ton_pos_" + lid
  state.asm = a.jcc(state.asm, "e", l_pos)
  state.asm = a.mov_rax_u64_hi_lo_exact(state.asm, 3220176896, 0)
  state.asm = a.movq_xmm_r64(state.asm, "xmm3", "rax")
  state.asm = a.mulsd_xmm_xmm(state.asm, "xmm0", "xmm3")
  state.asm = a.mark(state.asm, l_pos)
  state = _emit_normalize_xmm0_to_value(state)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_make_int)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 0)
  l_mi_pos = "ton_mi_pos_" + lid
  state.asm = a.jcc(state.asm, "e", l_mi_pos)
  state.asm = a.neg_r64(state.asm, "rax")
  state.asm = a.mark(state.asm, l_mi_pos)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit to float function in the native runtime.
/// @param state Value supplied for `state`.
function emit_toFloat_function(state)
  state.asm = a.mark(state.asm, "fn_toFloat")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_fail = "toflt_fail_" + lid
  l_done = "toflt_done_" + lid

  state.asm = a.call(state.asm, "fn_toNumber")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "e", l_done)
  state = _emit_to_double_xmm(state, 0, l_fail)
  state = _emit_force_xmm0_to_float_value(state)
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit typeof function in the native runtime.
/// @param state Value supplied for `state`.
function emit_typeof_function(state)
  state.asm = a.mark(state.asm, "fn_typeof")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_int = "tof_int_" + lid
  l_bool = "tof_bool_" + lid
  l_void = "tof_void_" + lid
  l_enum = "tof_enum_" + lid
  l_immf = "tof_immf_" + lid
  l_ptr = "tof_ptr_" + lid
  l_str = "tof_str_" + lid
  l_arr = "tof_arr_" + lid
  l_flt = "tof_flt_" + lid
  l_bytes = "tof_bytes_" + lid
  l_fun = "tof_fun_" + lid
  l_thread = "tof_thread_" + lid
  l_nativeptr = "tof_nativeptr_" + lid
  l_sti = "tof_sti_" + lid
  l_stt = "tof_stt_" + lid
  l_unk = "tof_unk_" + lid

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)

  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_int)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_BOOL)
  state.asm = a.jcc(state.asm, "e", l_bool)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "e", l_void)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_ENUM)
  state.asm = a.jcc(state.asm, "e", l_enum)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_immf)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "e", l_ptr)
  state.asm = a.jmp(state.asm, l_unk)

  state.asm = a.mark(state.asm, l_int)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_int")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_bool)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_bool")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_void)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_void")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_enum)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_enum")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_immf)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_float")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_ptr)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)

  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "e", l_str)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_arr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "e", l_arr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "e", l_bytes)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_flt)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FUNCTION)
  state.asm = a.jcc(state.asm, "e", l_fun)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_CLOSURE)
  state.asm = a.jcc(state.asm, "e", l_fun)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BUILTIN)
  state.asm = a.jcc(state.asm, "e", l_fun)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_THREAD)
  state.asm = a.jcc(state.asm, "e", l_thread)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_NATIVE_PTR)
  state.asm = a.jcc(state.asm, "e", l_nativeptr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "e", l_sti)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCTTYPE)
  state.asm = a.jcc(state.asm, "e", l_stt)
  state.asm = a.jmp(state.asm, l_unk)

  state.asm = a.mark(state.asm, l_str)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_string")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_arr)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_array")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_bytes)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_bytes")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_flt)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_float")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_fun)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_function")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_thread)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_thread")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_nativeptr)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_pointer")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_sti)
  l_err = "tof_err_" + lid
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.ERROR_STRUCT_ID)
  state.asm = a.jcc(state.asm, "e", l_err)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_struct")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_err)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_error")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_stt)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_struct")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_unk)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_unknown")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit type name function in the native runtime.
/// @param state Value supplied for `state`.
function emit_typeName_function(state)
  state.asm = a.mark(state.asm, "fn_typeName")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_int = "tna_int_" + lid
  l_bool = "tna_bool_" + lid
  l_void = "tna_void_" + lid
  l_enum = "tna_enum_" + lid
  l_immf = "tna_immf_" + lid
  l_ptr = "tna_ptr_" + lid
  l_str = "tna_str_" + lid
  l_arr = "tna_arr_" + lid
  l_flt = "tna_flt_" + lid
  l_bytes = "tna_bytes_" + lid
  l_fun = "tna_fun_" + lid
  l_thread = "tna_thread_" + lid
  l_nativeptr = "tna_nativeptr_" + lid
  l_sti = "tna_sti_" + lid
  l_stt = "tna_stt_" + lid
  l_unk = "tna_unk_" + lid

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)

  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", l_int)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_BOOL)
  state.asm = a.jcc(state.asm, "e", l_bool)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_VOID)
  state.asm = a.jcc(state.asm, "e", l_void)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_ENUM)
  state.asm = a.jcc(state.asm, "e", l_enum)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_immf)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "e", l_ptr)
  state.asm = a.jmp(state.asm, l_unk)

  state.asm = a.mark(state.asm, l_int)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_int")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_bool)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_bool")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_void)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_void")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_enum)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.and_r64_imm(state.asm, "rdx", 0xFFFF)
  if typeof(state.typename_enum_by_id) == "array" and len(state.typename_enum_by_id) > 0 then
    for ei = 0 to len(state.typename_enum_by_id) - 1
      it_e = state.typename_enum_by_id[ei]
      eid = -1
      lbl_e = ""
      if typeof(it_e) == "array" and len(it_e) >= 2 then
        if typeof(it_e[0]) == "int" then eid = it_e[0] end if
        if typeof(it_e[1]) == "string" then lbl_e = it_e[1] end if
      else
        if typeof(it_e) == "struct" then
          if typeof(it_e.key) == "int" then eid = it_e.key end if
          if typeof(it_e.value) == "string" then lbl_e = it_e.value end if
        end if
      end if
      if eid < 0 or lbl_e == "" then continue end if
      l_enext = "tna_e_next_" + eid + "_" + lid + "_" + ei
      state.asm = a.cmp_r32_imm(state.asm, "edx", eid)
      state.asm = a.jcc(state.asm, "ne", l_enext)
      state.asm = a.lea_rax_rip(state.asm, lbl_e)
      state.asm = a.ret(state.asm)
      state.asm = a.mark(state.asm, l_enext)
    end for
  end if
  state.asm = a.lea_rax_rip(state.asm, "obj_type_enum")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_immf)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_float")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_ptr)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "e", l_str)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_arr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "e", l_arr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "e", l_bytes)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_flt)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FUNCTION)
  state.asm = a.jcc(state.asm, "e", l_fun)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_CLOSURE)
  state.asm = a.jcc(state.asm, "e", l_fun)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BUILTIN)
  state.asm = a.jcc(state.asm, "e", l_fun)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_THREAD)
  state.asm = a.jcc(state.asm, "e", l_thread)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_NATIVE_PTR)
  state.asm = a.jcc(state.asm, "e", l_nativeptr)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "e", l_sti)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRUCTTYPE)
  state.asm = a.jcc(state.asm, "e", l_stt)
  state.asm = a.jmp(state.asm, l_unk)

  state.asm = a.mark(state.asm, l_str)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_string")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_arr)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_array")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_bytes)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_bytes")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_flt)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_float")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_fun)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_function")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_thread)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_thread")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_nativeptr)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_pointer")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_sti)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
  if typeof(state.typename_struct_by_id) == "array" and len(state.typename_struct_by_id) > 0 then
    for si = 0 to len(state.typename_struct_by_id) - 1
      it_s = state.typename_struct_by_id[si]
      sid = -1
      lbl_s = ""
      if typeof(it_s) == "array" and len(it_s) >= 2 then
        if typeof(it_s[0]) == "int" then sid = it_s[0] end if
        if typeof(it_s[1]) == "string" then lbl_s = it_s[1] end if
      else
        if typeof(it_s) == "struct" then
          if typeof(it_s.key) == "int" then sid = it_s.key end if
          if typeof(it_s.value) == "string" then lbl_s = it_s.value end if
        end if
      end if
      if sid < 0 or lbl_s == "" then continue end if
      l_snext = "tna_s_next_" + sid + "_" + lid + "_" + si
      state.asm = a.cmp_r32_imm(state.asm, "edx", sid)
      state.asm = a.jcc(state.asm, "ne", l_snext)
      state.asm = a.lea_rax_rip(state.asm, lbl_s)
      state.asm = a.ret(state.asm)
      state.asm = a.mark(state.asm, l_snext)
    end for
  end if
  state.asm = a.lea_rax_rip(state.asm, "obj_type_struct")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_stt)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 8)
  if typeof(state.typename_struct_by_id) == "array" and len(state.typename_struct_by_id) > 0 then
    for ti = 0 to len(state.typename_struct_by_id) - 1
      it_t = state.typename_struct_by_id[ti]
      tid = -1
      lbl_t = ""
      if typeof(it_t) == "array" and len(it_t) >= 2 then
        if typeof(it_t[0]) == "int" then tid = it_t[0] end if
        if typeof(it_t[1]) == "string" then lbl_t = it_t[1] end if
      else
        if typeof(it_t) == "struct" then
          if typeof(it_t.key) == "int" then tid = it_t.key end if
          if typeof(it_t.value) == "string" then lbl_t = it_t.value end if
        end if
      end if
      if tid < 0 or lbl_t == "" then continue end if
      l_tnext = "tna_t_next_" + tid + "_" + lid + "_" + ti
      state.asm = a.cmp_r32_imm(state.asm, "edx", tid)
      state.asm = a.jcc(state.asm, "ne", l_tnext)
      state.asm = a.lea_rax_rip(state.asm, lbl_t)
      state.asm = a.ret(state.asm)
      state.asm = a.mark(state.asm, l_tnext)
    end for
  end if
  state.asm = a.lea_rax_rip(state.asm, "obj_type_struct")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_unk)
  state.asm = a.lea_rax_rip(state.asm, "obj_type_unknown")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit strlen function in the native runtime.
/// @param state Value supplied for `state`.
function emit_strlen_function(state)
  state.asm = a.mark(state.asm, "fn_strlen")
  // Float printing retains the original buffer in R11 across this helper.
  state.asm = a.push_reg(state.asm, "r11")
  // A native C string may end immediately before an unmapped guard page.
  loop_label = "strlen_loop_" + state.label_id
  state.label_id = state.label_id + 1
  done = loop_label + "_done"
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.mark(state.asm, loop_label)
  state.asm = a.lea_r64_mem_bis(state.asm, "r11", "rcx", "rdx", 1, 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", done)
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.jmp(state.asm, loop_label)
  state.asm = a.mark(state.asm, done)
  state.asm = a.pop_reg(state.asm, "r11")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit string eq function in the native runtime.
/// @param state Value supplied for `state`.
function emit_string_eq_function(state)
  state.asm = a.mark(state.asm, "fn_str_eq")

  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_false = "streq_false_" + lid
  l_true = "streq_true_" + lid
  l_done = "streq_done_" + lid

  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rdx")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rcx", 4)
  state.asm = a.mov_r32_membase_disp(state.asm, "r9d", "rdx", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r8d", "r9d")
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.test_r32_r32(state.asm, "r8d", "r8d")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rcx", 8)
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "rdx", 8)
  state.asm = a.call(state.asm, "fn_mem_eq_bytes")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Compare values with streamed array continuations and an exact pair memo.
/// Flat arrays use constant inline space; nested graphs grow a traced workspace
/// only after 32 distinct pairs. Memo collisions compare both array pointers;
/// cycles terminate and shared DAG nodes are visited once per ordered pair.
/// @param state Code-generation state, returned with the helper emitted.
function emit_value_eq_function(state)
  state.asm = a.mark(state.asm, "fn_val_eq")

  // Save non-volatile regs (Windows x64 ABI)
  state.asm = a.push_rbx(state.asm)
  state.asm = a.push_reg(state.asm, "rsi")
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.push_r12(state.asm)
  state.asm = a.push_r13(state.asm)
  state.asm = a.push_r14(state.asm)
  state.asm = a.push_r15(state.asm)

  state.used_helpers = state.used_helpers + ["fn_alloc"]
  // Seven pushes align RSP to 16 bytes. Keep shadow space separate from
  // the spill-only GC record and five rooted values at +0x30..+0x50.
  // Continuations contain array1, array2, next index and length (32 bytes).
  INLINE_BYTES = 32 * 32
  FRAME_BYTES = 160 + 2 * INLINE_BYTES
  state.asm = a.sub_rsp_imm32(state.asm, FRAME_BYTES)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 32, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 40, 0, true)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 64, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 72, "rdx")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 80, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 88, 0, true)
  state.asm = a.lea_r64_membase_disp(state.asm, "r14", "rsp", 160)
  state.asm = a.mov_r64_r64(state.asm, "r13", "r14")
  state.asm = a.lea_r64_membase_disp(state.asm, "r15", "r14", INLINE_BYTES)
  state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rdx")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "vale_it_loop_" + lid
  l_pair = "vale_it_pair_" + lid
  l_false = "vale_it_false_" + lid
  l_true = "vale_it_true_" + lid
  l_done = "vale_it_done_" + lid
  l_ptr = "vale_it_ptr_" + lid
  l_num = "vale_it_num_" + lid
  l_enum = "vale_it_enum_" + lid

  state.asm = a.jmp(state.asm, l_pair)
  state.asm = a.mark(state.asm, l_loop)
  // Resume the innermost array. Its index advances before visiting a
  // child, retaining the ancestor pair until all siblings were checked.
  state.asm = a.cmp_r64_r64(state.asm, "r13", "r14")
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r13", -16)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r13", -8)
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.jcc(state.asm, "b", "vale_it_element_" + lid)
  state.asm = a.sub_r64_imm(state.asm, "r13", 32)
  state.asm = a.jmp(state.asm, l_loop)
  state.asm = a.mark(state.asm, "vale_it_element_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "r13", -32)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "r13", -24)
  // Encoded index i*8+TAG_INT addresses element i with displacement 7;
  // it remains a valid non-pointer if collection scans a spilled frame.
  state.asm = a.mov_r64_mem_bis(state.asm, "r10", "rsi", "rcx", 1, 8 - c.TAG_INT)
  state.asm = a.mov_r64_mem_bis(state.asm, "r11", "rdi", "rcx", 1, 8 - c.TAG_INT)
  state.asm = a.add_r64_imm(state.asm, "rcx", 8)
  state.asm = a.mov_membase_disp_r64(state.asm, "r13", -16, "rcx")

  state.asm = a.mark(state.asm, l_pair)
  // Fast path: identical tagged values -> continue
  state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
  state.asm = a.jcc(state.asm, "e", l_loop)

  // tag1 -> r8, tag2 -> r9
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.and_rax_imm8(state.asm, 7)
  state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.and_rax_imm8(state.asm, 7)
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")

  // Enums are not numeric: enum == enum only by identity (handled by fast-path)
  // If either operand is TAG_ENUM here, values differ -> not equal.
  state.asm = a.cmp_r64_imm(state.asm, "r8", c.TAG_ENUM)
  state.asm = a.jcc(state.asm, "e", l_enum)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_ENUM)
  state.asm = a.jcc(state.asm, "e", l_enum)

  // If both pointers -> pointer path else numeric path
  state.asm = a.cmp_r64_imm(state.asm, "r8", 0)
  state.asm = a.jcc(state.asm, "ne", l_num)
  state.asm = a.cmp_r64_imm(state.asm, "r9", 0)
  state.asm = a.jcc(state.asm, "e", l_ptr)
  state.asm = a.jmp(state.asm, l_num)

  // ---- pointer path ----
  state.asm = a.mark(state.asm, l_ptr)
  // type1 in eax, type2 in edx
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "r11", 0)

  // if type == OBJ_STRING
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_STRING)
  l_is_arr = "vale_it_is_arr_" + lid
  l_is_flt = "vale_it_is_flt_" + lid
  l_is_other = "vale_it_is_other_" + lid
  l_arr_pair = "vale_it_arr_pair_" + lid
  l_arr_scan = "vale_it_arr_scan_" + lid
  l_type_mismatch = "vale_it_type_mismatch_" + lid
  state.asm = a.jcc(state.asm, "ne", l_is_arr)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "ne", l_false)
  // call fn_str_eq(r10,r11) -> bool in rax
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
  state.asm = a.call(state.asm, "fn_str_eq")
  state.asm = a.cmp_rax_imm32(state.asm, t.enc_bool(true))
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.jmp(state.asm, l_loop)

  // if type == OBJ_ARRAY / OBJ_ARRAY_IMM
  state.asm = a.mark(state.asm, l_is_arr)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_arr_pair)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "e", l_arr_pair)
  state.asm = a.jmp(state.asm, l_is_flt)

  state.asm = a.mark(state.asm, l_arr_pair)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_arr_scan)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "ne", l_type_mismatch)
  state.asm = a.mark(state.asm, l_arr_scan)
  // Compare lengths
  state.asm = a.mov_r32_membase_disp(state.asm, "ebx", "r10", 4)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "ebx", "ecx")
  state.asm = a.jcc(state.asm, "ne", l_false)
  // if len==0 -> continue
  state.asm = a.test_r32_r32(state.asm, "ebx", "ebx")
  state.asm = a.jcc(state.asm, "e", l_loop)

  // A flat array needs neither a hash initialization nor allocation.
  // Initialize the pair memo lazily on the first distinct nested pair.
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 88)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "vale_it_memo_" + lid)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 88, 1, true)
  state.asm = a.jmp(state.asm, "vale_it_push_" + lid)
  state.asm = a.mark(state.asm, "vale_it_memo_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 32)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "vale_it_lookup_" + lid)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 48, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 56, "r11")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r15")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r14")
  state.asm = a.lea_r64_membase_disp(state.asm, "r8", "rcx", -16)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 120, "r8")
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.rep_stosq(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r14", 0)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "r14", 8)
  state.asm = a.call(state.asm, "vale_it_hash_" + lid)
  state.asm = a.mov_mem_bis_r64(state.asm, "r15", "r9", 1, 0, "r10")
  state.asm = a.mov_mem_bis_r64(state.asm, "r15", "r9", 1, 8, "r11")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 32, 1, true)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 48)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 56)

  // Every collision checks both pointers. Completed pairs remain memoized
  // too: any later mismatch aborts the entire comparison, and retaining
  // these pairs prevents exponential work on diamond-shaped shared DAGs.
  state.asm = a.mark(state.asm, "vale_it_lookup_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 120)
  state.asm = a.call(state.asm, "vale_it_hash_" + lid)
  state.asm = a.mark(state.asm, "vale_it_probe_" + lid)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r15", "r9", 1, 0)
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_void())
  state.asm = a.jcc(state.asm, "e", "vale_it_capacity_" + lid)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r10")
  state.asm = a.jcc(state.asm, "ne", "vale_it_collision_" + lid)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r15", "r9", 1, 8)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r11")
  state.asm = a.jcc(state.asm, "e", l_loop)
  state.asm = a.mark(state.asm, "vale_it_collision_" + lid)
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.and_r64_r64(state.asm, "r9", "r8")
  state.asm = a.jmp(state.asm, "vale_it_probe_" + lid)

  // Capacity is measured in distinct pairs, keeping the memo at <= 50%
  // load. Active continuation depth can never exceed the pair count.
  state.asm = a.mark(state.asm, "vale_it_capacity_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 88)
  state.asm = a.shl_rax_imm8(state.asm, 5)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r14")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.jcc(state.asm, "b", "vale_it_insert_" + lid)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 48, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 56, "r11")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 152, "rbx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 40)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "vale_it_rooted_" + lid)
  // On the first spill, publish all initialized inline pairs as precise
  // roots. Unused continuation slots are cleared before the record is
  // linked; raw indices in record/hash metadata never become GC values.
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r13")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r13")
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.rep_stosq(state.asm)
  state = mem.emit_gc_push_root_frame(state, 96, 48, 88)
  state = mem.emit_gc_push_root_frame(state, 128, 160, 160 + 2 * INLINE_BYTES)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 40, 1, true)
  state.asm = a.mark(state.asm, "vale_it_rooted_" + lid)
  // Double both banks. The workspace is a real traced array: all visited
  // arrays are independently retained, even after their frame completes.
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r14")
  state.asm = a.add_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "b", "vale_it_exhausted_" + lid)
  state.asm = a.add_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "b", "vale_it_exhausted_" + lid)
  // OBJ_ARRAY's length field is u32; refuse an unrepresentable workspace
  // through the fatal resource path rather than truncate its root span.
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 35)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "vale_it_exhausted_" + lid)
  state.asm = a.add_r64_imm(state.asm, "rcx", 8)
  state.asm = a.jcc(state.asm, "b", "vale_it_exhausted_" + lid)
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", 0, c.OBJ_ARRAY, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", 4, 0, false)
  state.asm = a.lea_r64_membase_disp(state.asm, "r12", "rax", 8)
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r12")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r14")
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 1)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.rep_stosq(state.asm)
  // Use the 64-bit REP count directly. The generic byte-copy helper has
  // a u32 byte-count contract, smaller than a representable workspace.
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r12")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "r14")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r13")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r14")
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.rep_movsq(state.asm)
  // Rehash into the larger bank; copying bucket offsets would silently
  // break collision chains when the mask changes.
  state.asm = a.mov_r64_r64(state.asm, "rbx", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rbx", "r14")
  state.asm = a.add_r64_r64(state.asm, "rbx", "rbx")
  state.asm = a.lea_r64_membase_disp(state.asm, "r8", "rbx", -16)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 120, "r8")
  state.asm = a.add_r64_r64(state.asm, "rbx", "r12")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "r15")
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rdi", "r14")
  state.asm = a.add_r64_r64(state.asm, "rdi", "r15")
  state.asm = a.mark(state.asm, "vale_it_rehash_" + lid)
  state.asm = a.cmp_r64_r64(state.asm, "rsi", "rdi")
  state.asm = a.jcc(state.asm, "ae", "vale_it_rehashed_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsi", 0)
  state.asm = a.cmp_r64_imm(state.asm, "r10", t.enc_void())
  state.asm = a.jcc(state.asm, "e", "vale_it_rehash_next_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsi", 8)
  state.asm = a.call(state.asm, "vale_it_hash_" + lid)
  state.asm = a.mark(state.asm, "vale_it_rehash_probe_" + lid)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rbx", "r9", 1, 0)
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_void())
  state.asm = a.jcc(state.asm, "e", "vale_it_rehash_store_" + lid)
  state.asm = a.add_r64_imm(state.asm, "r9", 16)
  state.asm = a.and_r64_r64(state.asm, "r9", "r8")
  state.asm = a.jmp(state.asm, "vale_it_rehash_probe_" + lid)
  state.asm = a.mark(state.asm, "vale_it_rehash_store_" + lid)
  state.asm = a.mov_mem_bis_r64(state.asm, "rbx", "r9", 1, 0, "r10")
  state.asm = a.mov_mem_bis_r64(state.asm, "rbx", "r9", 1, 8, "r11")
  state.asm = a.mark(state.asm, "vale_it_rehash_next_" + lid)
  state.asm = a.add_r64_imm(state.asm, "rsi", 16)
  state.asm = a.jmp(state.asm, "vale_it_rehash_" + lid)
  state.asm = a.mark(state.asm, "vale_it_rehashed_" + lid)
  state.asm = a.sub_r64_r64(state.asm, "r13", "r14")
  state.asm = a.add_r64_r64(state.asm, "r13", "r12")
  state.asm = a.mov_r64_r64(state.asm, "r15", "rbx")
  state.asm = a.mov_r64_r64(state.asm, "r14", "r12")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r15")
  state.asm = a.sub_r64_r64(state.asm, "rax", "r14")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 2)
  state.asm = a.mov_membase_disp_r32(state.asm, "r12", -4, "eax")
  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "r12", -8)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 80, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rbx", "rsp", 152)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 48)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 56)
  state.asm = a.jmp(state.asm, "vale_it_lookup_" + lid)
  state.asm = a.mark(state.asm, "vale_it_insert_" + lid)
  state.asm = a.mov_mem_bis_r64(state.asm, "r15", "r9", 1, 0, "r10")
  state.asm = a.mov_mem_bis_r64(state.asm, "r15", "r9", 1, 8, "r11")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 88)
  state.asm = a.inc_r64(state.asm, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 88, "rax")
  state.asm = a.mark(state.asm, "vale_it_push_" + lid)
  state.asm = a.mov_membase_disp_r64(state.asm, "r13", 0, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "r13", 8, "r11")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r13", 16, t.enc_int(0), true)
  state.asm = a.shl_r64_imm8(state.asm, "rbx", 3)
  state.asm = a.or_r64_imm(state.asm, "rbx", c.TAG_INT)
  state.asm = a.mov_membase_disp_r64(state.asm, "r13", 24, "rbx")
  state.asm = a.add_r64_imm(state.asm, "r13", 32)
  state.asm = a.jmp(state.asm, l_loop)

  // if type == OBJ_FLOAT
  state.asm = a.mark(state.asm, l_is_flt)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "edx")
  state.asm = a.jcc(state.asm, "ne", l_type_mismatch)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "ne", l_is_other)
  // Compare doubles: NaN => false
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "r10", 8)
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm1", "r11", 8)
  state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.jcc(state.asm, "p", l_false)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.jmp(state.asm, l_loop)

  // Opaque pointers compare all native bits, never their wrapper addresses.
  state.asm = a.mark(state.asm, l_is_other)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_NATIVE_PTR)
  state.asm = a.jcc(state.asm, "ne", l_type_mismatch)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r10", 8)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "r11", 8)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.jcc(state.asm, "e", l_loop)
  state.asm = a.mark(state.asm, l_type_mismatch)
  state.asm = a.jmp(state.asm, l_false)

  // ---- numeric path (int/bool/float mix) ----
  state.asm = a.mark(state.asm, l_num)
  // If both immediates (non-pointer) -> compare raw integers
  state.asm = a.cmp_r64_imm(state.asm, "r8", 0)
  l_num_mix = "vale_it_num_mix_" + lid
  state.asm = a.jcc(state.asm, "e", l_num_mix)
  state.asm = a.cmp_r64_imm(state.asm, "r9", 0)
  state.asm = a.jcc(state.asm, "e", l_num_mix)
  state.asm = a.cmp_r64_imm(state.asm, "r8", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_num_mix)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_num_mix)
  // rax = v1>>3, rdx = v2>>3
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
  state.asm = a.sar_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.jmp(state.asm, l_loop)

  // Mixed numeric or float: convert both to double and compare
  state.asm = a.mark(state.asm, l_num_mix)
  // v1 -> xmm0
  l_v1_imm = "vale_it_v1_imm_" + lid
  l_v1_immf = "vale_it_v1_immf_" + lid
  l_v1_done = "vale_it_v1_done_" + lid
  state.asm = a.cmp_r64_imm(state.asm, "r8", 0)
  state.asm = a.jcc(state.asm, "ne", l_v1_imm)
  // pointer: must be float
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "r10", 8)
  state.asm = a.jmp(state.asm, l_v1_done)

  state.asm = a.mark(state.asm, l_v1_imm)
  state.asm = a.cmp_r64_imm(state.asm, "r8", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_v1_immf)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm0", "rax")
  state.asm = a.jmp(state.asm, l_v1_done)

  state.asm = a.mark(state.asm, l_v1_immf)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state = _emit_to_double_xmm(state, 0, l_false)

  state.asm = a.mark(state.asm, l_v1_done)

  // v2 -> xmm1
  l_v2_imm = "vale_it_v2_imm_" + lid
  l_v2_immf = "vale_it_v2_immf_" + lid
  l_v2_done = "vale_it_v2_done_" + lid
  state.asm = a.cmp_r64_imm(state.asm, "r9", 0)
  state.asm = a.jcc(state.asm, "ne", l_v2_imm)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm1", "r11", 8)
  state.asm = a.jmp(state.asm, l_v2_done)

  state.asm = a.mark(state.asm, l_v2_imm)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", l_v2_immf)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cvtsi2sd_xmm_r64(state.asm, "xmm1", "rax")
  state.asm = a.jmp(state.asm, l_v2_done)

  state.asm = a.mark(state.asm, l_v2_immf)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state = _emit_to_double_xmm(state, 1, l_false)

  state.asm = a.mark(state.asm, l_v2_done)
  state.asm = a.ucomisd_xmm_xmm(state.asm, "xmm0", "xmm1")
  state.asm = a.jcc(state.asm, "p", l_false)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.jmp(state.asm, l_loop)

  // ---- return paths ----
  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_enum)
  state.asm = a.jmp(state.asm, l_false)

  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 40)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "e", "vale_it_unrooted_" + lid)
  state = mem.emit_gc_pop_root_frame(state, 128)
  state = mem.emit_gc_pop_root_frame(state, 96)
  state.asm = a.mark(state.asm, "vale_it_unrooted_" + lid)
  state.asm = a.add_rsp_imm32(state.asm, FRAME_BYTES)
  state.asm = a.pop_r15(state.asm)
  state.asm = a.pop_r14(state.asm)
  state.asm = a.pop_r13(state.asm)
  state.asm = a.pop_r12(state.asm)
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.pop_reg(state.asm, "rsi")
  state.asm = a.pop_rbx(state.asm)
  state.asm = a.ret(state.asm)

  // Local non-allocating leaf: R10/R11 are an ordered pointer pair,
  // R8 is a byte-offset mask, R9 receives a bucket offset. Mixing both
  // pointers before masking avoids aligned/adjacent allocator clusters.
  state.asm = a.mark(state.asm, "vale_it_hash_" + lid)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 3)
  state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", 73244475)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.xor_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 16)
  state.asm = a.xor_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", 73244475)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 16)
  state.asm = a.xor_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.shl_rax_imm8(state.asm, 4)
  state.asm = a.and_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.ret(state.asm)

  // Resource exhaustion must not masquerade as a legitimate inequality.
  // Normal exhaustion uses fn_alloc's diagnostic/fatal path; this guard
  // covers an impossible-to-represent doubled workspace size.
  state.asm = a.mark(state.asm, "vale_it_exhausted_" + lid)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.call_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.emit(state.asm, fromHex("0f0b"))
  return state
end function

/// Emit emit unhandled error exit function in the native runtime.
/// @param state Value supplied for `state`.
function emit_unhandled_error_exit_function(state)
  state.asm = a.mark(state.asm, "fn_unhandled_error_exit")
  state.asm = a.sub_rsp_imm8(state.asm, 0x68)

  /// Emit native x64 code for writefile ptr len.
  /// @internal
  function _emit_writefile_ptr_len(state2)
    state2.asm = a.mov_r64_r64(state2.asm, "rcx", "rbx")
    state2.asm = a.lea_r9_rip(state2.asm, "bytesWritten")
    state2.asm = a.mov_qword_ptr_rsp20_rax_zero(state2.asm)
    state2.asm = a.mov_rax_rip_qword(state2.asm, "iat_WriteFile")
    state2.asm = a.call_rax(state2.asm)
    return state2
  end function

  /// Emit native x64 code for writefile.
  /// @internal
  function _emit_writefile(state2, lbl, ln)
    state2.asm = a.lea_rdx_rip(state2.asm, lbl)
    state2.asm = a.mov_r8d_imm32(state2.asm, ln)
    return _emit_writefile_ptr_len(state2)
  end function

  // Save error fields to local slots.
  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 8)  // code
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 16)  // message
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x38, "rax")

  lid_nf = state.label_id
  state.label_id = state.label_id + 1
  l_nf_old = "unh_nf_old_" + lid_nf
  l_nf_done = "unh_nf_done_" + lid_nf

  // Guard origin fields for legacy 2-field error objects.
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "r11", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rdx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.sub_r64_imm(state.asm, "rdx", c.GC_HEADER_SIZE + 8)
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.cmp_r32_imm(state.asm, "edx", 5)
  state.asm = a.jcc(state.asm, "l", l_nf_old)

  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 24)  // script
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 32)  // func
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x48, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 40)  // line
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "rax")
  state.asm = a.jmp(state.asm, l_nf_done)

  state.asm = a.mark(state.asm, l_nf_old)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x48, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "rax")
  state.asm = a.mark(state.asm, l_nf_done)

  // "Error occured: no="
  state = _emit_writefile(state, "err_occ_prefix", 18)

  // Print code
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x30)
  state.asm = a.call(state.asm, "fn_int_to_dec")
  state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state = _emit_writefile_ptr_len(state)

  // " message="
  state = _emit_writefile(state, "err_occ_mid", 9)

  // Print message through value_to_string.
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x38)
  state.asm = a.call(state.asm, "fn_value_to_string")
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rax", 4)
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "rax", 8)
  state = _emit_writefile_ptr_len(state)

  state = _emit_writefile(state, "nl", 1)

  // Optional origin line: "  at <script>:<line> in <func>"
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_skip = "unh_loc_skip_" + lid
  l_exit = "unh_loc_exit_" + lid

  // script must be non-empty string
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x40)
  state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_skip)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "ne", l_skip)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  state.asm = a.cmp_r32_imm(state.asm, "edx", 0)
  state.asm = a.jcc(state.asm, "e", l_skip)

  // line must be positive tagged int
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x50)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r10")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_skip)
  state.asm = a.cmp_r64_imm(state.asm, "r10", t.enc_int(0))
  state.asm = a.jcc(state.asm, "le", l_skip)

  state = _emit_writefile(state, "err_occ_at", 5)

  // Reload script ptr after call clobbers.
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x40)
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r11", 8)
  state = _emit_writefile_ptr_len(state)

  state = _emit_writefile(state, "err_occ_colon", 1)

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x50)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
  state.asm = a.call(state.asm, "fn_int_to_dec")
  state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state = _emit_writefile_ptr_len(state)

  // func must be string
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x48)
  state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_exit)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "ne", l_exit)

  state = _emit_writefile(state, "err_occ_in", 4)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x48)
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "r11", 4)
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r11", 8)
  state = _emit_writefile_ptr_len(state)
  state = _emit_writefile(state, "nl", 1)
  state.asm = a.jmp(state.asm, l_exit)

  state.asm = a.mark(state.asm, l_skip)
  state.asm = a.jmp(state.asm, l_exit)

  state.asm = a.mark(state.asm, l_exit)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.call_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.add_rsp_imm8(state.asm, 0x68)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit init argvw function in the native runtime.
/// @param state Value supplied for `state`.
function emit_init_argvw_function(state)
  state.asm = a.mark(state.asm, "fn_init_argvw")

  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ok = "argvw_ok_" + lid
  l_done = "argvw_done_" + lid

  state.asm = a.call_rip_qword(state.asm, "iat_GetCommandLineW")

  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.lea_rdx_rip(state.asm, "ml_argc")
  state.asm = a.call_rip_qword(state.asm, "iat_CommandLineToArgvW")

  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_ok)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_dword_eax(state.asm, "ml_argc")
  state.asm = a.xor_r64_r64(state.asm, "rax", "rax")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_argvw")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_ok)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_argvw")

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit build args linux in the native runtime.
/// @internal
function _emit_build_args_linux(state)
  state.asm = a.mark(state.asm, "fn_build_args")
  state.asm = a.sub_rsp_imm32(state.asm, 0x88)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x78, "rsi")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x80, "rdi")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_zero = "linux_args_zero_" + lid
  l_alloc = "linux_args_alloc_" + lid
  l_loop = "linux_args_loop_" + lid
  l_done = "linux_args_done_" + lid

  state.asm = a.mov_eax_rip_dword(state.asm, "ml_argc")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 1)
  state.asm = a.jcc(state.asm, "le", l_zero)
  state.asm = a.dec_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x48, "eax")
  state.asm = a.jmp(state.asm, l_alloc)
  state.asm = a.mark(state.asm, l_zero)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x48, "eax")

  state.asm = a.mark(state.asm, l_alloc)
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_argvw")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "rax")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x4C, 0, false)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x48)
  state.asm = a.shl_r32_imm8(state.asm, "ecx", 3)
  state.asm = a.add_r32_imm(state.asm, "ecx", 8)
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_r11_rax(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "eax")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40, "r11")
  state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp0")

  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x4C)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x48)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ge", l_done)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x50)
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rax", 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x58, "rcx")
  state.asm = a.call(state.asm, "fn_strlen")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x60, "edx")

  state.asm = a.mov_r32_r32(state.asm, "ecx", "edx")
  state.asm = a.add_r32_imm(state.asm, "ecx", 9)
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x68, "rax")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", 0, c.OBJ_STRING, false)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x60)
  state.asm = a.mov_membase_disp_r32(state.asm, "rax", 4, "ecx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "rsp", 0x58)
  state.asm = a.lea_r64_membase_disp(state.asm, "rdi", "rax", 8)
  state.asm = a.rep_movsb(state.asm)
  state.asm = a.mov_membase_disp_imm8(state.asm, "rdi", 0, 0)

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x40)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x4C)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x68)
  state.asm = a.mov_mem_bis_r64(state.asm, "r10", "rdx", 8, 8, "r11")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x4C)
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x4C, "eax")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_dword_eax(state.asm, "ml_argc")
  state.asm = a.xor_r64_r64(state.asm, "rax", "rax")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_argvw")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x40)
  state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "rsp", 0x78)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rsp", 0x80)
  state.asm = a.add_rsp_imm32(state.asm, 0x88)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit build args function in the native runtime.
/// @param state Value supplied for `state`.
function emit_build_args_function(state)
  if state.is_elf_target then return _emit_build_args_linux(state) end if
  state.asm = a.mark(state.asm, "fn_build_args")
  // Frame:
  // [rsp+0x40] array_base (qword)
  // [rsp+0x48] n (dword)
  // [rsp+0x4C] i (dword)
  // [rsp+0x50] argvw (qword)
  // [rsp+0x58] wide_ptr (qword)
  // [rsp+0x60] tmp (dword)
  // [rsp+0x64] len (dword)
  state.asm = a.sub_rsp_imm32(state.asm, 0x88)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_n0 = "args_n0_" + lid
  l_loop = "args_loop_" + lid
  l_done = "args_done_" + lid
  l_len0 = "args_len0_" + lid
  l_free = "args_free_" + lid
  l_done_alloc = l_done + "_alloc"
  l_len0_done = l_len0 + "_done"
  l_free_skip = l_free + "_skip"

  state.asm = a.call(state.asm, "fn_init_argvw")

  // n = max(ml_argc - 1, 0)
  state.asm = a.mov_eax_rip_dword(state.asm, "ml_argc")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 1)
  state.asm = a.jcc(state.asm, "le", l_n0)
  state.asm = a.dec_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x48, "eax")
  state.asm = a.jmp(state.asm, l_done_alloc)

  state.asm = a.mark(state.asm, l_n0)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x48, "eax")

  state.asm = a.mark(state.asm, l_done_alloc)
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_argvw")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x50, "rax")

  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x4C, 0, false)

  // Allocate OBJ_ARRAY: size = 8 + n*8
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x48)
  state.asm = a.shl_r32_imm8(state.asm, "ecx", 3)
  state.asm = a.add_r32_imm(state.asm, "ecx", 8)
  state.asm = a.call(state.asm, "fn_alloc")

  state.asm = a.mov_r11_rax(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "eax")

  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40, "r11")
  state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp0")

  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x48)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_free)

  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x4C)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x48)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ge", l_free)

  // wide_ptr = argvw[i+1]
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x50)
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rax", 0)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x58, "r8")

  // bytes_with_nul = WideCharToMultiByte(..., NULL, 0, NULL, NULL)
  state.asm = a.mov_r32_imm32(state.asm, "ecx", 65001)
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.mov_r32_imm32(state.asm, "r9d", 0xFFFFFFFF)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x28, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
  state.asm = a.call_rip_qword(state.asm, "iat_WideCharToMultiByte")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x60, "eax")

  // len = max(bytes_with_nul - 1, 0)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_len0)
  state.asm = a.dec_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x64, "eax")
  state.asm = a.jmp(state.asm, l_len0_done)

  state.asm = a.mark(state.asm, l_len0)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x64, "eax")

  state.asm = a.mark(state.asm, l_len0_done)

  // Allocate OBJ_STRING: size = 9 + len
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x64)
  state.asm = a.add_r32_imm(state.asm, "ecx", 9)
  state.asm = a.call(state.asm, "fn_alloc")

  state.asm = a.mov_r11_rax(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_STRING, false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x64)
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", 4, "eax")

  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x68, "r11")
  state.asm = a.lea_r64_membase_disp(state.asm, "r10", "r11", 8)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x70, "r10")

  // WideCharToMultiByte(..., dest, len+1, NULL, NULL)
  state.asm = a.mov_r32_imm32(state.asm, "ecx", 65001)
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 0x58)
  state.asm = a.mov_r32_imm32(state.asm, "r9d", 0xFFFFFFFF)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "r10")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x28, 0, true)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x64)
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x28, "eax")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x30, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x38, 0, true)
  state.asm = a.call_rip_qword(state.asm, "iat_WideCharToMultiByte")

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x70)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rsp", 0x64)
  state.asm = a.add_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_membase_disp_imm8(state.asm, "rax", 0, 0)

  // array[i] = string_ptr
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x40)
  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "r10", 8)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x4C)
  state.asm = a.shl_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x68)
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", 0, "r11")

  // i++
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x4C)
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x4C, "eax")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_free)
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_argvw")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_free_skip)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.call_rip_qword(state.asm, "iat_LocalFree")

  state.asm = a.mark(state.asm, l_free_skip)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_dword_eax(state.asm, "ml_argc")
  state.asm = a.xor_r64_r64(state.asm, "rax", "rax")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_argvw")

  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x40)
  state.asm = a.add_rsp_imm32(state.asm, 0x88)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit builtin copy bytes function in the native runtime.
/// @param state Value supplied for `state`.
function emit_builtin_copyBytes_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_copyBytes")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret_void = "bcopy_ret_void_" + lid
  l_len_dst = "bcopy_len_dst_" + lid
  l_len_src = "bcopy_len_src_" + lid

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 5)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "r8")
  state.asm = a.mov_r64_r64(state.asm, "r8", "r9")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r9d", "eax")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "eax")

  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x28)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")

  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "eax")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "eax", "r9d")

  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r10", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r8d", "ecx")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "ecx", "r8d")

  state.asm = a.cmp_r32_r32(state.asm, "edx", "eax")
  state.asm = a.jcc(state.asm, "le", l_len_dst)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.mark(state.asm, l_len_dst)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.jcc(state.asm, "le", l_len_src)
  state.asm = a.mov_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.mark(state.asm, l_len_src)
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "le", l_ret_void)

  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "edx")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
  state.asm = a.add_r64_r64(state.asm, "rcx", "r9")
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r10", 8)
  state.asm = a.add_r64_r64(state.asm, "rdx", "r8")
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x20)
  state.asm = a.call(state.asm, "fn_move_bytes")

  state.asm = a.mark(state.asm, l_ret_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Copy tagged array cells in one native bulk operation. Bounds and type handling deliberately match copyBytes(): invalid inputs are a no-op and the requested length is clipped to both remaining array tails.
/// @param state Value supplied for `state`.
/// Check R10 against the contract byte in EDX, preserving store inputs.
/// @internal
function emit_typed_array_element_function(state)
  state.asm = a.mark(state.asm, "fn_typed_array_element")
  lid = state.label_id
  state.label_id = state.label_id + 1
  hit = "tarray_element_ok_" + lid
  miss = "tarray_element_bad_" + lid
  other = "tarray_element_other_" + lid
  flt = "tarray_element_float_" + lid
  boolean = "tarray_element_bool_" + lid
  pointer = "tarray_element_ptr_" + lid
  byte = "tarray_element_bytes_" + lid
  state.asm = a.mov_r32_r32(state.asm, "r8d", "edx")
  state.asm = a.shr_r32_imm8(state.asm, "r8d", 8)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 128)
  state.asm = a.jcc(state.asm, "b", other)
  state.asm = a.cmp_r64_imm(state.asm, "r10", t.enc_void())
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.and_r32_imm(state.asm, "r8d", 127)
  state.asm = a.mark(state.asm, other)
  state.asm = a.mov_r32_r32(state.asm, "r9d", "r10d")
  state.asm = a.and_r32_imm(state.asm, "r9d", 7)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 1)
  state.asm = a.jcc(state.asm, "ne", flt)
  state.asm = a.cmp_r32_imm(state.asm, "r9d", c.TAG_INT)
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.jmp(state.asm, miss)
  state.asm = a.mark(state.asm, flt)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 2)
  state.asm = a.jcc(state.asm, "ne", boolean)
  state.asm = a.cmp_r32_imm(state.asm, "r9d", c.TAG_FLOAT)
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.jmp(state.asm, pointer)
  state.asm = a.mark(state.asm, boolean)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 3)
  state.asm = a.jcc(state.asm, "ne", pointer)
  state.asm = a.cmp_r32_imm(state.asm, "r9d", c.TAG_BOOL)
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.jmp(state.asm, miss)
  state.asm = a.mark(state.asm, pointer)
  state.asm = a.cmp_r32_imm(state.asm, "r9d", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", miss)
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "e", miss)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 2)
  state.asm = a.jcc(state.asm, "ne", byte)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_FLOAT)
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.jmp(state.asm, miss)
  state.asm = a.mark(state.asm, byte)
  state.asm = a.cmp_r32_imm(state.asm, "r8d", 4)
  state.asm = a.jcc(state.asm, "ne", "tarray_element_bytes_only_" + lid)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.jmp(state.asm, miss)
  state.asm = a.mark(state.asm, "tarray_element_bytes_only_" + lid)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "e", hit)
  state.asm = a.mark(state.asm, miss)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, hit)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 1)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit the runtime helper for copying between checked array buffers.
/// @param state Current code-generation state and x64 assembler stream.
function emit_builtin_copyArray_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_copyArray")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret_void = "acopy_ret_void_" + lid
  l_len_dst = "acopy_len_dst_" + lid
  l_len_src = "acopy_len_src_" + lid
  l_dst_type_ok = "acopy_dst_type_ok_" + lid
  l_src_type_ok = "acopy_src_type_ok_" + lid

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 5)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "r8")
  state.asm = a.mov_r64_r64(state.asm, "r8", "r9")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_dst_type_ok)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  // Typed immediate arrays keep both their contract and their scan policy.
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "ne", l_dst_type_ok)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
  state.asm = a.mark(state.asm, l_dst_type_ok)

  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r9d", "eax")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_src_type_ok)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mark(state.asm, l_src_type_ok)
  l_compatible = "acopy_contract_ok_" + lid
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", 255)
  state.asm = a.jcc(state.asm, "be", l_compatible)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r10", 0)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mark(state.asm, l_compatible)

  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "eax")

  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x28)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")

  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "eax")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "eax", "r9d")

  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r10", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r8d", "ecx")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "ecx", "r8d")

  state.asm = a.cmp_r32_r32(state.asm, "edx", "eax")
  state.asm = a.jcc(state.asm, "le", l_len_dst)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.mark(state.asm, l_len_dst)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.jcc(state.asm, "le", l_len_src)
  state.asm = a.mov_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.mark(state.asm, l_len_src)
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "le", l_ret_void)

  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x20, "edx")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
  state.asm = a.shl_r64_imm8(state.asm, "r9", 3)
  state.asm = a.add_r64_r64(state.asm, "rcx", "r9")
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r10", 8)
  state.asm = a.shl_r64_imm8(state.asm, "r8", 3)
  state.asm = a.add_r64_r64(state.asm, "rdx", "r8")
  state.asm = a.mov_r32_membase_disp(state.asm, "r8d", "rsp", 0x20)
  state.asm = a.shl_r64_imm8(state.asm, "r8", 3)
  state = mem.emit_gc_write_barrier_range(state)
  state.asm = a.call(state.asm, "fn_move_bytes")

  state.asm = a.mark(state.asm, l_ret_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit builtin fill bytes function in the native runtime.
/// @param state Value supplied for `state`.
function emit_builtin_fillBytes_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_fillBytes")
  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ret_void = "bfill_ret_void_" + lid
  l_len_ok = "bfill_len_ok_" + lid

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 4)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r10", "r9")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)

  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
  state.asm = a.and_r64_imm(state.asm, "r9", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r9", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r9d", "eax")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0x7FFFFFFF)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")

  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rcx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_ret_void)
  state.asm = a.sar_r64_imm8(state.asm, "rax", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "l", l_ret_void)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 255)
  state.asm = a.jcc(state.asm, "g", l_ret_void)
  state.asm = a.mov_r32_r32(state.asm, "r8d", "eax")

  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "r9d", "eax")
  state.asm = a.jcc(state.asm, "ge", l_ret_void)
  state.asm = a.sub_r32_r32(state.asm, "eax", "r9d")
  state.asm = a.cmp_r32_r32(state.asm, "edx", "eax")
  state.asm = a.jcc(state.asm, "le", l_len_ok)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.mark(state.asm, l_len_ok)
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "le", l_ret_void)

  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "r11", 8)
  state.asm = a.add_r64_r64(state.asm, "rcx", "r9")
  state.asm = a.call(state.asm, "fn_fill_bytes")

  state.asm = a.mark(state.asm, l_ret_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit builtin len function in the native runtime.
/// @param state Value supplied for `state`.
function emit_builtin_len_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_len")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ok = "bl_ok_" + lid
  l_ret0 = "bl_ret0_" + lid

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")

  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.and_r64_imm(state.asm, "r10", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_ret0)

  state.asm = a.movzx_r32_membase_disp(state.asm, "edx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_STRING)
  state.asm = a.jcc(state.asm, "e", l_ok)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", l_ok)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_ARRAY_IMM)
  state.asm = a.jcc(state.asm, "e", l_ok)
  state.asm = a.cmp_r32_imm(state.asm, "edx", c.OBJ_BYTES)
  state.asm = a.jcc(state.asm, "e", l_ok)
  state.asm = a.jmp(state.asm, l_ret0)

  state.asm = a.mark(state.asm, l_ok)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
  state.asm = a.mov_r32_r32(state.asm, "eax", "edx")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_ret0)
  state.asm = a.mov_rax_imm64(state.asm, c.TAG_INT)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit builtin input function in the native runtime.
/// @param state Value supplied for `state`.
function emit_builtin_input_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_input")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_call = "bi_call_" + lid
  l_ret_void = "bi_ret_void_" + lid

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 0)
  state.asm = a.jcc(state.asm, "e", l_call)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 1)
  state.asm = a.jcc(state.asm, "e", l_call)
  state.asm = a.jmp(state.asm, l_ret_void)

  state.asm = a.mark(state.asm, l_call)
  state.asm = a.call(state.asm, "fn_input")
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_ret_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit first-class gc_collect_async, falling back to synchronous collection by default.
/// @param state Value supplied for `state`.
function emit_builtin_gc_collect_async_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_gc_collect_async")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  collector = "fn_gc_collect"
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then collector = "fn_gc_concurrent_request" end if
  state = mem.emit_gc_release_handoffs(state)
  state.asm = a.call(state.asm, collector)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Grant the Windows concurrent worker a soft microsecond budget for this frame.
/// @param state Backend state receiving the first-class frame builtin.
function emit_builtin_gc_frame_step_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_gc_frame_step")
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) == false or mem._heap_cfg_get_bool(state, "gc_frame_requested", false) == false then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
    state.asm = a.ret(state.asm)
    return state
  end if
  state = cgc.ensure_data(state)
  for each item in state.imports
    if item.key == "kernel32.dll" then item.values = mem._append_unique(item.values, "QueryPerformanceFrequency") end if
  end for
  state.asm = a.cmp_r32_imm(state.asm, "r10d", 1)
  state.asm = a.jcc(state.asm, "ne", "gc_frame_step_invalid")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", "gc_frame_step_invalid")
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 0)
  state.asm = a.jcc(state.asm, "l", "gc_frame_step_invalid")
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "e", "gc_frame_step_disable")
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 1000000)
  state.asm = a.jcc(state.asm, "be", "gc_frame_step_clamped")
  state.asm = a.mov_rcx_imm32(state.asm, 1000000)
  state.asm = a.mark(state.asm, "gc_frame_step_clamped")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rcx")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceCounter")
  state.asm = a.call_rax(state.asm)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 0x28)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceFrequency")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x30)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x28)
  state.asm = a.imul_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.mov_rcx_imm32(state.asm, 1000000)
  state.asm = a.div_r64(state.asm, "rcx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x20)
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_frame_deadline")
  state.asm = a.mov_rax_imm64(state.asm, 1)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_frame_mode")
  state.asm = a.jmp(state.asm, "gc_frame_step_signal")
  state.asm = a.mark(state.asm, "gc_frame_step_disable")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_frame_mode")
  state.asm = a.mark(state.asm, "gc_frame_step_signal")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_frame_go")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "gc_frame_step_done")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_SetEvent")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, "gc_frame_step_done")
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, "gc_frame_step_invalid")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit first-class gc_collect with aligned shadow space for native callbacks.
/// @param state Backend state receiving the synchronous builtin wrapper.
function emit_builtin_gc_collect_function(state)
  state.asm = a.mark(state.asm, "fn_builtin_gc_collect")
  // A first-class builtin is a real callee: reserve Win64 shadow space
  // and align RSP before entering the collector and its OS callbacks.
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state = mem.emit_gc_release_handoffs(state)
  state.asm = a.call(state.asm, "fn_gc_collect")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit builtin gc set limit function in the native runtime.
/// @param state Value supplied for `state`.
function emit_builtin_gc_set_limit_function(state)
  // Retire prepaid allocation bytes so the new limit applies to the caller's
  // very next allocation instead of only after its current TLAB is exhausted.
  state.used_helpers = state.used_helpers + ["fn_alloc"]
  state.asm = a.mark(state.asm, "fn_builtin_gc_set_limit")

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_call = "bgsl_call_" + lid
  l_ret_void = "bgsl_ret_void_" + lid
  l_disable = "bgsl_disable_" + lid
  l_done = "bgsl_done_" + lid
  l_not_int = "bgsl_not_int_" + lid

  state.asm = a.cmp_r32_imm(state.asm, "r10d", 1)
  state.asm = a.jcc(state.asm, "e", l_call)
  state.asm = a.jmp(state.asm, l_ret_void)

  state.asm = a.mark(state.asm, l_call)

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.and_r64_imm(state.asm, "rdx", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rdx", c.TAG_INT)
  state.asm = a.jcc(state.asm, "ne", l_not_int)

  state.asm = a.sar_rax_imm8(state.asm, 3)

  state.asm = a.cmp_r64_imm(state.asm, "rax", 0)
  state.asm = a.jcc(state.asm, "le", l_disable)

  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_limit")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_limit")
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_since")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_since")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_not_int)
  state.asm = a.jmp(state.asm, l_disable)

  state.asm = a.mark(state.asm, l_disable)
  state.asm = a.mov_rax_u64_hi_lo_exact(state.asm, 2147483647, 4294967295)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_limit")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_limit")
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_since")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_since")

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_adaptive")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.call(state.asm, "tlab_retire_internal")
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_ret_void)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit call stats function in the native runtime.
/// @param state Value supplied for `state`.
function emit_callStats_function(state)
  state.asm = a.mark(state.asm, "fn_callStats")

  if state.call_profile == false then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.ret(state.asm)
    return state
  end if

  n = 0
  if typeof(state.callprof_n) == "int" and state.callprof_n > 0 then n = state.callprof_n end if
  name_labels = []
  if typeof(state.callprof_name_labels) == "array" then name_labels = state.callprof_name_labels end if

  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  // Allocate OBJ_ARRAY: size = 8 + n*8
  state.asm = a.mov_r32_imm32(state.asm, "ecx", n)
  state.asm = a.shl_r32_imm8(state.asm, "ecx", 3)
  state.asm = a.add_r32_imm(state.asm, "ecx", 8)
  state.asm = a.call(state.asm, "fn_alloc")

  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 0, c.OBJ_ARRAY, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 4, n, false)

  // Save array ptr and root during nested allocations.
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "r11")
  state.asm = a.mov_rip_qword_r11(state.asm, "gc_tmp0")

  if n > 0 then
    for i = 0 to n - 1
      // Allocate callStat struct: type + struct_id + 2 fields.
      state.asm = a.mov_rcx_imm32(state.asm, 24)
      state.asm = a.call(state.asm, "fn_alloc")
      state.asm = a.mov_r64_r64(state.asm, "r10", "rax")

      state.asm = a.mov_membase_disp_imm32(state.asm, "r10", 0, c.OBJ_STRUCT, false)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r10", 4, c.CALLSTAT_STRUCT_ID, false)

      if i < len(name_labels) and typeof(name_labels[i]) == "string" and name_labels[i] != "" then
        state.asm = a.lea_rax_rip(state.asm, name_labels[i])
        state.asm = a.mov_membase_disp_r64(state.asm, "r10", 8, "rax")
      else
        state.asm = a.mov_membase_disp_imm32(state.asm, "r10", 8, t.enc_void(), true)
      end if

      // field1 = tagged call count from callprof_counts[i]
      state.asm = a.lea_r11_rip(state.asm, "callprof_counts")
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", i * 8)
      state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
      state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
      state.asm = a.mov_membase_disp_r64(state.asm, "r10", 16, "rax")

      // array[i] = struct
      state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x20)
      state.asm = a.mov_membase_disp_r64(state.asm, "r11", 8 + i * 8, "r10")
    end for
  end if

  // Unroot temp and return array pointer.
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp0")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function
