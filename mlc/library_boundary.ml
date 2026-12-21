/*
Copyright 2026 Nils Kopal
Licensed under the Apache License, Version 2.0.
*/

//! GC-aware host entrances for native shared-library exports.
package mlc.library_boundary
import mlc.asm as a
import mlc.data as d
import mlc.tools as t
import mlc.codegen.codegen_threads as threads
import mlc.codegen.codegen_memory as memory

// Keep the emission order paired with the Python reference module.
// A wrapper-owned 64-byte frame stores: previous TLS +0, entrance kind +8,
// managed context +16, previous GC state +24, OS thread ID +32,
// error status +40, TLS changed +48, nonblocking request +56.
const FRAME_SIZE = 64

/// Append a value to a slot list only when the list does not contain it yet.
/// @param values Existing vector or array of names.
/// @param value Name to add when it is still missing.
function _append_unique(values, value)
  if t.arr_vec_is(values) then
    count = t.arr_vec_count(values)
    if count > 0 then
      for i = 0 to count - 1
        if t.arr_vec_get(values, i, void) == value then return values end if
      end for
    end if
    return t.arr_vec_push(values, value)
  end if
  for each old in values
    if old == value then return values end if
  end for
  return values + [value]
end function

/// Materialize native entrance state and the persistent initialization root.
/// @param state Codegen state receiving thread data, data labels and helper registrations.
function prepare(state)
  state.native_threads_possible = true
  state = threads.ensure_thread_data(state)
  for each pair in [["ml_library_owner", 0], ["ml_library_init_state", 0], ["ml_library_init_error", t.enc_void()]]
    if d.data_has_label(state.data, pair[0]) == false then
      state.data = d.data_pad_align(state.data, 8)
      state.data = d.data_add_u64(state.data, pair[0], pair[1])
    end if
  end for
  state.global_slots = _append_unique(state.global_slots, "ml_library_init_error")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_enter")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_leave")
  if state.target == "windows-x64" then
    for each group in state.imports
      if group.key == "kernel32.dll" then
        group.values = _append_unique(group.values, "GetCurrentThreadId")
      end if
    end for
  end if
  return state
end function

/// Save caller-saved registers and reserve the wrapper's local stack area.
/// @param state Codegen state receiving the instructions.
/// @param local_size Stack bytes to reserve below the saved registers.
function _prologue(state, local_size)
  for each reg in ["r12", "r13", "r14", "r15", "rdi", "rsi"]
    state.asm = a.push_reg(state.asm, reg)
  end for
  state.asm = a.sub_rsp_imm8(state.asm, local_size)
  state.asm = a.mov_r64_r64(state.asm, "r12", "rcx")
  return state
end function

/// Release the prologue's stack area, restore its registers and return from the wrapper.
/// @param state Codegen state receiving the instructions.
/// @param local_size Stack bytes previously reserved by `_prologue`.
function _epilogue(state, local_size)
  state.asm = a.add_rsp_imm8(state.asm, local_size)
  for each reg in ["rsi", "rdi", "r15", "r14", "r13", "r12"]
    state.asm = a.pop_reg(state.asm, reg)
  end for
  state.asm = a.ret(state.asm)
  return state
end function

/// Enter or leave the GC coordination critical section through its imported API.
/// @param state Codegen state receiving the call instructions.
/// @param operation "Enter" or "Leave" selecting the critical-section API.
function _coord(state, operation)
  state.asm = a.lea_r64_rip(state.asm, "rcx", "gc_coord_monitor")
  state.asm = a.call_rip_qword(state.asm, (("iat_" + operation) + "CriticalSection"))
  return state
end function

/// Write the saved thread-local value back after a nested native call.
/// @param state Codegen state receiving the instructions.
/// @param windows True to restore through the GS register, false via the set_threadarea syscall.
function _restore_tls(state, windows)
  if windows then
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 0)
    state.asm = a.mov_gs_qword_28_rax(state.asm)
  else
    state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "r12", 0)
    state.asm = a.mov_r32_imm32(state.asm, "edi", 4097)
    state.asm = a.mov_r32_imm32(state.asm, "eax", 158)
    state.asm = a.emit(state.asm, bytes([15, 5]))
  end if
  return state
end function

/// Emit the ml_library_enter and ml_library_try_enter helpers that install a managed context for a native call.
/// @param state Codegen state receiving the helper instructions.
function emit_enter(state)
  windows = state.target == "windows-x64"
  state.asm = a.mark(state.asm, "ml_library_enter")
  state.asm = a.xor_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jmp(state.asm, "ml_library_enter_common")
  state.asm = a.mark(state.asm, "ml_library_try_enter")
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
  state.asm = a.mark(state.asm, "ml_library_enter_common")
  state = _prologue(state, 40)
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", 56, "r10")
  for each pair in [[8, 3], [16, 0], [24, 2], [40, 0], [48, 0]]
    offset = pair[0]
    value = pair[1]
    state.asm = a.mov_membase_disp_imm32(state.asm, "r12", offset, value, true)
  end for
  if windows then
    state.asm = a.mov_rax_gs_qword_28(state.asm)
    state.asm = a.mov_membase_disp_r64(state.asm, "r12", 0, "rax")
    state.asm = a.call_rip_qword(state.asm, "iat_GetCurrentThreadId")
  else
    state.asm = a.lea_r64_membase_disp(state.asm, "rsi", "r12", 0)
    state.asm = a.mov_r32_imm32(state.asm, "edi", 4100)
    state.asm = a.mov_r32_imm32(state.asm, "eax", 158)
    state.asm = a.emit(state.asm, bytes([15, 5]))
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_enter_os_error")
    state.asm = a.mov_r32_imm32(state.asm, "eax", 186)
    state.asm = a.emit(state.asm, bytes([15, 5]))
  end if
  state.asm = a.mov_r64_r64(state.asm, "r13", "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", 32, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 56)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_claim")
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_state")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 2)
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_claim")
  if windows == false then
    // The full pthread identity is stored in each native thread handle page.
    state.asm = a.call_rip_qword(state.asm, "elfiat_runtime_pthread_self")
    state.asm = a.mov_r64_r64(state.asm, "r15", "rax")
  end if
  state.asm = a.mark(state.asm, "ml_library_enter_lookup")
  state = _coord(state, "Enter")
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_state")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 2)
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_lookup_miss")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_lookup_wait")
  state.asm = a.mov_rax_rip_qword(state.asm, "thread_contexts_head")
  state.asm = a.mov_r64_r64(state.asm, "r14", "rax")
  state.asm = a.mark(state.asm, "ml_library_enter_lookup_loop")
  state.asm = a.test_r64_r64(state.asm, "r14", "r14")
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_miss")
  // Native IDs can be reused; ignore inactive weak registry entries.
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r14", 128)
  state.asm = a.cmp_r32_imm(state.asm, "eax", 3)
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_next")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "r12", 0)
  if windows then
    state.asm = a.cmp_r64_r64(state.asm, "r14", "rdx")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_found")
    state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
    state.asm = a.cmp_r64_r64(state.asm, "r14", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_next")
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r14", 16)
    state.asm = a.cmp_r32_r32(state.asm, "eax", "r13d")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_found")
  else
    state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
    state.asm = a.cmp_r64_r64(state.asm, "r14", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_enter_lookup_worker")
    state.asm = a.lea_rax_rip(state.asm, "linux_gs_area")
    state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_found")
    state.asm = a.jmp(state.asm, "ml_library_enter_lookup_next")
    state.asm = a.mark(state.asm, "ml_library_enter_lookup_worker")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r14", 8)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_next")
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.add_r64_imm(state.asm, "rax", 64)
    state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_found")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 0)
    state.asm = a.cmp_r64_r64(state.asm, "rax", "r15")
    state.asm = a.jcc(state.asm, "e", "ml_library_enter_lookup_found")
  end if
  state.asm = a.mark(state.asm, "ml_library_enter_lookup_next")
  state.asm = a.mov_r64_membase_disp(state.asm, "r14", "r14", 120)
  state.asm = a.jmp(state.asm, "ml_library_enter_lookup_loop")
  state.asm = a.mark(state.asm, "ml_library_enter_lookup_found")
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", 16, "r14")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r14", 128)
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", 24, "rax")
  // Reentry through another library must restore this worker's own context.
  if windows then
    state.asm = a.mov_r64_r64(state.asm, "rax", "r14")
    state.asm = a.mov_gs_qword_28_rax(state.asm)
  else
    state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
    state.asm = a.cmp_r64_r64(state.asm, "r14", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_enter_lookup_install_worker")
    state.asm = a.lea_r64_rip(state.asm, "rsi", "linux_gs_area")
    state.asm = a.jmp(state.asm, "ml_library_enter_lookup_install_gs")
    state.asm = a.mark(state.asm, "ml_library_enter_lookup_install_worker")
    state.asm = a.mov_r64_membase_disp(state.asm, "rsi", "r14", 8)
    state.asm = a.add_r64_imm(state.asm, "rsi", 64)
    state.asm = a.mark(state.asm, "ml_library_enter_lookup_install_gs")
    state.asm = a.mov_r32_imm32(state.asm, "edi", 4097)
    state.asm = a.mov_r32_imm32(state.asm, "eax", 158)
    state.asm = a.emit(state.asm, bytes([15, 5]))
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_enter_lookup_os_error")
  end if
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 48, 1, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 8, 2, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r14", 128, 0, false)
  state = _coord(state, "Leave")
  state.asm = a.jmp(state.asm, "ml_library_enter_success")
  if windows == false then
    state.asm = a.mark(state.asm, "ml_library_enter_lookup_os_error")
    state = _coord(state, "Leave")
    state.asm = a.jmp(state.asm, "ml_library_enter_os_error")
  end if
  state.asm = a.mark(state.asm, "ml_library_enter_lookup_wait")
  state = _coord(state, "Leave")
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.call_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.jmp(state.asm, "ml_library_enter_lookup")
  state.asm = a.mark(state.asm, "ml_library_enter_lookup_miss")
  state = _coord(state, "Leave")
  state.asm = a.mark(state.asm, "ml_library_enter_claim")
  state.asm = a.lea_r11_rip(state.asm, "ml_library_owner")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.lock_cmpxchg_membase_disp_r64(state.asm, "r11", 0, "r13")
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_outer")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r13")
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_recursive")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 56)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_busy")
  state.asm = a.emit(state.asm, bytes([243, 144]))
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.call_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.jmp(state.asm, "ml_library_enter_claim")
  state.asm = a.mark(state.asm, "ml_library_enter_outer")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 8, 0, true)
  state.asm = a.jmp(state.asm, "ml_library_enter_install")
  state.asm = a.mark(state.asm, "ml_library_enter_recursive")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 8, 1, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_state")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 2)
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_recursive_error")
  state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rax", 128)
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", 24, "rax")
  state.asm = a.mark(state.asm, "ml_library_enter_install")
  if windows then
    state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
    state.asm = a.mov_gs_qword_28_rax(state.asm)
  else
    state.asm = a.lea_r64_rip(state.asm, "rsi", "linux_gs_area")
    state.asm = a.mov_r32_imm32(state.asm, "edi", 4097)
    state.asm = a.mov_r32_imm32(state.asm, "eax", 158)
    state.asm = a.emit(state.asm, bytes([15, 5]))
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_enter_os_error")
    state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
    state.asm = a.mov_gs_qword_28_rax(state.asm)
  end if
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 48, 1, true)
  state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", 16, "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_state")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 2)
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_running")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 4)
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_closed")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_init_error")
  state.asm = a.mov_rax_imm64(state.asm, 1)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_state")
  state.asm = a.call(state.asm, "__ml_entry")
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_void())
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_init_failed")
  state.asm = a.mov_rax_imm64(state.asm, 2)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_state")
  state.asm = a.jmp(state.asm, "ml_library_enter_success")
  state.asm = a.mark(state.asm, "ml_library_enter_running")
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.mark(state.asm, "ml_library_enter_success")
  state.asm = a.mov_rcx_imm32(state.asm, 4294967285)
  state.asm = a.call_rip_qword(state.asm, "iat_GetStdHandle")
  state.asm = a.mov_rbx_rax(state.asm)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, "ml_library_enter_done")
  state.asm = a.mark(state.asm, "ml_library_enter_init_failed")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_error")
  state.asm = a.mov_rax_imm64(state.asm, 3)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_state")
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  state.asm = a.mark(state.asm, "ml_library_enter_init_error")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 40, 2, true)
  state.asm = a.jmp(state.asm, "ml_library_enter_cleanup")
  state.asm = a.mark(state.asm, "ml_library_enter_recursive_error")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 40, 3, true)
  state.asm = a.jmp(state.asm, "ml_library_enter_cleanup")
  state.asm = a.mark(state.asm, "ml_library_enter_closed")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 40, 4, true)
  state.asm = a.jmp(state.asm, "ml_library_enter_cleanup")
  state.asm = a.mark(state.asm, "ml_library_enter_busy")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 40, 5, true)
  state.asm = a.jmp(state.asm, "ml_library_enter_cleanup")
  state.asm = a.mark(state.asm, "ml_library_enter_os_error")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 40, 1, true)
  state.asm = a.mark(state.asm, "ml_library_enter_cleanup")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 48)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_library_enter_cleanup_unlock")
  state = _restore_tls(state, windows)
  state.asm = a.mark(state.asm, "ml_library_enter_cleanup_unlock")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 8)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_enter_cleanup_return")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_owner")
  state.asm = a.mark(state.asm, "ml_library_enter_cleanup_return")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 40)
  state.asm = a.mark(state.asm, "ml_library_enter_done")
  state = _epilogue(state, 40)
  return state
end function

/// Emit the ml_library_leave helper that restores GC state, TLS and the entrance lock after a native call.
/// @param state Codegen state receiving the helper instructions.
function emit_leave(state)
  windows = state.target == "windows-x64"
  state.asm = a.mark(state.asm, "ml_library_leave")
  state = _prologue(state, 56)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32, "rax")
  state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", 40, "xmm0")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 24)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_library_leave_restore")
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  state.asm = a.mark(state.asm, "ml_library_leave_restore")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 48)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_library_leave_unlock")
  state = _restore_tls(state, windows)
  state.asm = a.mark(state.asm, "ml_library_leave_unlock")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 8)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_leave_done")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_owner")
  state.asm = a.mark(state.asm, "ml_library_leave_done")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 32)
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", 40)
  state = _epilogue(state, 56)
  return state
end function

/// Emit ml_library_shutdown_prepare, which validates quiescence before committing the closed state.
/// @param state Codegen state receiving the helper instructions.
function _emit_shutdown_prepare(state)
  state.asm = a.mark(state.asm, "ml_library_shutdown_prepare")
  state = _prologue(state, 40)
  if memory._heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_r32_imm32(state.asm, "eax", 1)
    state = _epilogue(state, 40)
    return state
  end if
  if state.native_module_mode then
    // Recheck with the entry lock held, after any concurrent first-call init.
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_roots_head")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy")
  end if
  state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 8)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy")
  state = _coord(state, "Enter")
  state.asm = a.mov_rax_rip_qword(state.asm, "managed_thread_count")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 1)
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy_locked")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy_locked")
  state.asm = a.mov_rax_rip_qword(state.asm, "thread_contexts_head")
  state.asm = a.mov_r64_r64(state.asm, "r14", "rax")
  state.asm = a.mark(state.asm, "ml_library_shutdown_scan")
  state.asm = a.test_r64_r64(state.asm, "r14", "r14")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_close_start")
  state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
  state.asm = a.cmp_r64_r64(state.asm, "r14", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_scan_next")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r14", 128)
  state.asm = a.cmp_r32_imm(state.asm, "eax", 3)
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy_locked")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r14", 8)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_scan_next")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.call_rip_qword(state.asm, "iat_WaitForSingleObject")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_busy_locked")
  state.asm = a.mark(state.asm, "ml_library_shutdown_scan_next")
  state.asm = a.mov_r64_membase_disp(state.asm, "r14", "r14", 120)
  state.asm = a.jmp(state.asm, "ml_library_shutdown_scan")
  state.asm = a.mark(state.asm, "ml_library_shutdown_close_start")
  state.asm = a.mov_rax_rip_qword(state.asm, "thread_contexts_head")
  state.asm = a.mov_r64_r64(state.asm, "r14", "rax")
  state.asm = a.mark(state.asm, "ml_library_shutdown_close")
  state.asm = a.test_r64_r64(state.asm, "r14", "r14")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_commit")
  state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
  state.asm = a.cmp_r64_r64(state.asm, "r14", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_close_next")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r14", 8)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_close_next")
  state.asm = a.call_rip_qword(state.asm, "iat_CloseHandle")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_busy_locked")
  state.asm = a.mov_membase_disp_imm32(state.asm, "r14", 8, 0, true)
  state.asm = a.mark(state.asm, "ml_library_shutdown_close_next")
  state.asm = a.mov_r64_membase_disp(state.asm, "r14", "r14", 120)
  state.asm = a.jmp(state.asm, "ml_library_shutdown_close")
  state.asm = a.mark(state.asm, "ml_library_shutdown_commit")
  state.asm = a.mov_rax_imm64(state.asm, 4)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_state")
  state = _coord(state, "Leave")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, "ml_library_shutdown_prepare_done")
  state.asm = a.mark(state.asm, "ml_library_shutdown_busy_locked")
  state = _coord(state, "Leave")
  state.asm = a.mark(state.asm, "ml_library_shutdown_busy")
  state.asm = a.mov_r32_imm32(state.asm, "eax", 1)
  state.asm = a.mark(state.asm, "ml_library_shutdown_prepare_done")
  state = _epilogue(state, 40)
  return state
end function

/// Emit ml_library_shutdown_finish, which frees heap and mark-bit mappings and clears the runtime globals.
/// @param state Codegen state receiving the helper instructions.
function _emit_shutdown_finish(state)
  windows = state.target == "windows-x64"
  state.asm = a.mark(state.asm, "ml_library_shutdown_finish")
  state = _prologue(state, 56)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 32, 0, true)
  // Keep the entrance lock until native cleanup is complete.
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", 8, 1, true)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r12")
  state.asm = a.call(state.asm, "ml_library_leave")
  for each pair in [["heap_base", "heap_reserve_end", 0], ["gc_mark_bits_base", "gc_mark_bits_reserve_end", 0], ["gc_mark_stack_base", "", ((256 * 1024) * 1024)]]
    base = pair[0]
    mapping_end = pair[1]
    size = pair[2]
    done = ("ml_library_shutdown_free_" + base)
    state.asm = a.mov_rax_rip_qword(state.asm, base)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", done)
    if windows then
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
      state.asm = a.mov_r32_imm32(state.asm, "r8d", 32768)
      state.asm = a.call_rip_qword(state.asm, "iat_VirtualFree")
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "ne", (done + "_ok"))
    else
      state.asm = a.mov_r64_r64(state.asm, "rdi", "rax")
      if mapping_end != "" then
        state.asm = a.mov_rax_rip_qword(state.asm, mapping_end)
        state.asm = a.sub_r64_r64(state.asm, "rax", "rdi")
        state.asm = a.mov_r64_r64(state.asm, "rsi", "rax")
      else
        state.asm = a.mov_r64_imm64(state.asm, "rsi", size)
      end if
      state.asm = a.mov_r32_imm32(state.asm, "eax", 11)
      state.asm = a.emit(state.asm, bytes([15, 5]))
      state.asm = a.test_r64_r64(state.asm, "rax", "rax")
      state.asm = a.jcc(state.asm, "e", (done + "_ok"))
    end if
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 32, 2, true)
    state.asm = a.jmp(state.asm, done)
    state.asm = a.mark(state.asm, (done + "_ok"))
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mov_rip_qword_rax(state.asm, base)
    state.asm = a.mark(state.asm, done)
  end for
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "thread_contexts_head")
  state.asm = a.mov_rip_qword_rax(state.asm, "managed_thread_count")
  state.asm = a.lea_r11_rip(state.asm, "main_thread_context")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 48, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", 120, "rax")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_error")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_owner")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 32)
  state = _epilogue(state, 56)
  return state
end function

/// Emit the ml_library_status and ml_library_shutdown exports plus the shutdown prepare and finish helpers.
/// @param state Codegen state receiving the lifecycle instructions.
/// @param live_slot_label Label of the global slot tracking live library values.
function emit_lifecycle(state, live_slot_label)
  start = a.pos(state.asm)
  state.asm = a.mark(state.asm, "ml_library_status")
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_state")
  state.asm = a.ret(state.asm)
  state.library_exports = state.library_exports + [["ml_library_status", "ml_library_status", (a.pos(state.asm) - start)]]
  start = a.pos(state.asm)
  state.asm = a.mark(state.asm, "ml_library_shutdown")
  if state.native_module_mode then
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_attached_host")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_shared_busy")
    // An owning C-loaded image must retain its heap while any attached native
    // dependency can still hold roots, handles or initialized module state.
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_roots_head")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_private")
    state.asm = a.mark(state.asm, "ml_library_shutdown_shared_busy")
    state.asm = a.mov_r32_imm32(state.asm, "eax", 1)
    state.asm = a.ret(state.asm)
    state.asm = a.mark(state.asm, "ml_library_shutdown_private")
  end if
  saves = ["rbx", "rbp", "rsi", "rdi", "r12", "r13", "r14", "r15"]
  for each reg in saves
    state.asm = a.push_reg(state.asm, reg)
  end for
  state.asm = a.sub_rsp_imm32(state.asm, 280)
  for index = 6 to 16 - 1
    state.asm = a.movdqu_membase_disp_xmm(state.asm, "rsp", (112 + ((index - 6) * 16)), "xmm" + index)
  end for
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 32)
  state.asm = a.call(state.asm, "ml_library_try_enter")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_no_context")
  state.asm = a.mov_rax_rip_qword(state.asm, live_slot_label)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.sar_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 32)
  state.asm = a.call(state.asm, "ml_library_shutdown_prepare")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 96, "rax")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_library_shutdown_release")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 32)
  state.asm = a.call(state.asm, "ml_library_shutdown_finish")
  state.asm = a.jmp(state.asm, "ml_library_shutdown_return")
  state.asm = a.mark(state.asm, "ml_library_shutdown_release")
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 32)
  state.asm = a.call(state.asm, "ml_library_leave")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 96)
  state.asm = a.jmp(state.asm, "ml_library_shutdown_return")
  state.asm = a.mark(state.asm, "ml_library_shutdown_no_context")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 4)
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_already_closed")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 5)
  state.asm = a.jcc(state.asm, "e", "ml_library_shutdown_other_owner")
  state.asm = a.mov_r32_imm32(state.asm, "eax", 2)
  state.asm = a.jmp(state.asm, "ml_library_shutdown_return")
  state.asm = a.mark(state.asm, "ml_library_shutdown_other_owner")
  state.asm = a.mov_r32_imm32(state.asm, "eax", 1)
  state.asm = a.jmp(state.asm, "ml_library_shutdown_return")
  state.asm = a.mark(state.asm, "ml_library_shutdown_already_closed")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mark(state.asm, "ml_library_shutdown_return")
  for index = 6 to 16 - 1
    state.asm = a.movdqu_xmm_membase_disp(state.asm, "xmm" + index, "rsp", (112 + ((index - 6) * 16)))
  end for
  state.asm = a.add_rsp_imm32(state.asm, 280)
  for save_index = len(saves) - 1 to 0
    reg = saves[save_index]
    state.asm = a.pop_reg(state.asm, reg)
  end for
  state.asm = a.ret(state.asm)
  state.library_exports = state.library_exports + [["ml_library_shutdown", "ml_library_shutdown", (a.pos(state.asm) - start)]]
  state = _emit_shutdown_prepare(state)
  state = _emit_shutdown_finish(state)
  return state
end function

/// Emit enter/leave once; ENTER failure already restores TLS and its lock.
/// @param state Codegen state receiving the entrance helpers.
function emit_helpers(state)
  state = prepare(state)
  for each label in a.get_labels(state.asm)
    if label.name == "ml_library_enter" then return state end if
  end for
  state = emit_enter(state)
  return emit_leave(state)
end function
