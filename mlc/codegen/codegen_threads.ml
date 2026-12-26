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

// Emits native threads, synchronization and stop-the-world GC coordination.
//! Provides the mlc codegen codegen_threads package.

package mlc.codegen.codegen_threads
import mlc.asm as a
import mlc.constants as c
import mlc.data as d
import mlc.tools as t
import mlc.codegen.codegen_memory as mem

/// Native thread-context layout. Tagged managed values occupy qword fields and are scanned as GC roots; status and counters use native integer fields.
const THREAD_TYPE = 0
/// Track thread status.
const THREAD_STATUS = 4
/// Track thread handle.
const THREAD_HANDLE = 8
/// Track thread id.
const THREAD_ID = 16
/// Track thread code.
const THREAD_CODE = 24
/// Track thread stop.
const THREAD_STOP = 32
/// Track thread result.
const THREAD_RESULT = 40
/// Track thread roots.
const THREAD_ROOTS = 48
/// Track thread tmp0.
const THREAD_TMP0 = 56
/// Track thread next.
const THREAD_NEXT = 120
/// Track thread gc state.
const THREAD_GC_STATE = 128
/// Cursor for the four allocation-handoff roots at THREAD_TMP0+32.
const THREAD_HANDOFF_CURSOR = 136
/// Track thread alloc cursor.
const THREAD_ALLOC_CURSOR = THREAD_HANDOFF_CURSOR
/// Track thread arg.
const THREAD_ARG = 144
/// Track thread logical id.
const THREAD_LOGICAL_ID = 152
/// Track thread arity.
const THREAD_ARITY = 160
/// Track thread heap bypass depth.
const THREAD_HEAP_BYPASS_DEPTH = 168
/// Per-thread allocation ranges carved from the shared process heap.
const THREAD_TLAB_START = 176
/// Track thread tlab cursor.
const THREAD_TLAB_CURSOR = 184
/// Track thread tlab end.
const THREAD_TLAB_END = 192
/// Active Join() operations retain THREAD_HANDLE until their native wait ends.
const THREAD_HANDLE_USERS = 200
/// Track thread context size.
const THREAD_CONTEXT_SIZE = 208
/// Present only in concurrent-GC images; counts real recursive heap locks.
const THREAD_HEAP_LOCK_DEPTH = 208
/// Optional lock-profile category for the current central allocation.
const THREAD_HEAP_PROFILE_KIND = 216

/// Public lifecycle states stored in THREAD_STATUS.
const THREAD_CREATED = 0
/// Track thread running.
const THREAD_RUNNING = 1
/// Track thread stop requested.
const THREAD_STOP_REQUESTED = 2
/// Track thread completed.
const THREAD_COMPLETED = 3
/// Track thread stopped.
const THREAD_STOPPED = 4
/// Track thread failed.
const THREAD_FAILED = 5
/// Private states used while publishing a native worker/configuration update. Status() maps them to stable public strings rather than exposing new states.
const THREAD_STARTING = 6
/// Track thread configuring.
const THREAD_CONFIGURING = 7

/// Collector-facing states used by cooperative stop-the-world coordination.
const GC_THREAD_RUNNING = 0
/// Track gc thread parked.
const GC_THREAD_PARKED = 1
/// Track gc thread native.
const GC_THREAD_NATIVE = 2
/// Track gc thread inactive.
const GC_THREAD_INACTIVE = 3
/// Track gc thread collector.
const GC_THREAD_COLLECTOR = 4

/// Reports whether has label.
/// @internal
function _has_label(labels, name)
  if typeof(labels) != "array" or len(labels) <= 0 then return false end if
  for i = 0 to len(labels) - 1
    if labels[i].name == name then return true end if
  end for
  return false
end function

/// Updates append unique.
/// @internal
function _append_unique(values, value)
  if typeof(values) != "array" then values = [] end if
  if len(values) <= 0 then return [value] end if
  for i = 0 to len(values) - 1
    if values[i] == value then return values end if
  end for
  return values + [value]
end function

/// Creates new label id.
/// @internal
function _new_label_id(state)
  state.label_id = state.label_id + 1
  return state.label_id
end function

/// Reserve one extra depth field only when the background collector is enabled.
/// @param state Value supplied for `state`.
function _concurrent_context_extra(state)
  if mem._heap_cfg_get_bool(state, "gc_lock_profile", false) then return 16 end if
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then return 8 end if
  return 0
end function

/// Materialize global monitors, the main context and coordination counters once.
/// @param state Backend state receiving shared thread data.
function ensure_thread_data(state)
  if d.data_has_label(state.data, "sync_monitor") == false then
    state.data = d.data_pad_align(state.data, 8)
    state.data = d.data_add_bytes(state.data, "sync_monitor", bytes(40, 0))
  end if
  if d.data_has_label(state.data, "heap_monitor") == false then
    state.data = d.data_pad_align(state.data, 8)
    state.data = d.data_add_bytes(state.data, "heap_monitor", bytes(40, 0))
  end if
  if d.data_has_label(state.data, "gc_coord_monitor") == false then
    state.data = d.data_pad_align(state.data, 8)
    state.data = d.data_add_bytes(state.data, "gc_coord_monitor", bytes(40, 0))
  end if
  if d.data_has_label(state.data, "main_thread_context") == false then
    state.data = d.data_pad_align(state.data, 8)
    state.data = d.data_add_bytes(state.data, "main_thread_context", bytes(THREAD_CONTEXT_SIZE + _concurrent_context_extra(state), 0))
  end if
  if d.data_has_label(state.data, "thread_contexts_head") == false then
    state.data = d.data_add_u64(state.data, "thread_contexts_head", 0)
  end if
  if d.data_has_label(state.data, "gc_requested") == false then
    state.data = d.data_add_u64(state.data, "gc_requested", 0)
  end if
  if d.data_has_label(state.data, "managed_thread_count") == false then
    state.data = d.data_add_u64(state.data, "managed_thread_count", 1)
  end if
  return state
end function

/// Initialize the main thread context and all process-wide critical sections.
/// @param state Value supplied for `state`.
function emit_sync_init(state)
  state = ensure_thread_data(state)
  state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
  state.asm = a.mov_gs_qword_28_rax(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TYPE, 0, false)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_RESULT)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_RESULT, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_ROOTS, 0, true)
  for i = 0 to 7
    state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + i * 8, t.enc_void(), true)
  end for
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_NEXT, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_GC_STATE, GC_THREAD_RUNNING, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HANDOFF_CURSOR, 0, false)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_ARG)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_ARG, t.enc_void(), true)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_LOGICAL_ID)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_LOGICAL_ID, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_ARITY, 0, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HEAP_BYPASS_DEPTH, 0, false)
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HEAP_LOCK_DEPTH, 0, false)
  end if
  if mem._heap_cfg_get_bool(state, "gc_lock_profile", false) then
    state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HEAP_PROFILE_KIND, 0, false)
  end if
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TLAB_START, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TLAB_CURSOR, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TLAB_END, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HANDLE_USERS, 0, false)
  state.asm = a.mov_rip_qword_rax(state.asm, "thread_contexts_head")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_requested")
  initial_count = 1
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then initial_count = 2 end if
  state.asm = a.mov_rax_imm64(state.asm, initial_count)
  state.asm = a.mov_rip_qword_rax(state.asm, "managed_thread_count")
  monitors = ["sync_monitor", "heap_monitor", "gc_coord_monitor"]
  for i = 0 to len(monitors) - 1
    state.asm = a.lea_rax_rip(state.asm, monitors[i])
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_InitializeCriticalSection")
    state.asm = a.call_rax(state.asm)
  end for
  if uses_win_host_tls(state) then
    for each group in state.imports
      if group.key == "kernel32.dll" then
        for each tls_symbol in ["TlsAlloc", "TlsSetValue", "TlsGetValue"]
          group.values = _append_unique(group.values, tls_symbol)
        end for
      end if
    end for
    state.asm = a.call_rip_qword(state.asm, "iat_TlsAlloc")
    state.asm = a.mov_rip_qword_rax(state.asm, "host_callback_tls_index")
    state.asm = a.mov_rax_rip_qword(state.asm, "host_callback_tls_index")
    state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.lea_r64_rip(state.asm, "rdx", "main_thread_context")
    state.asm = a.call_rip_qword(state.asm, "iat_TlsSetValue")
  end if
  if mem._heap_cfg_get_bool(state, "gc_lock_profile", false) then
    state = mem.ensure_gc_data(state)
    state.asm = a.lea_r64_rip(state.asm, "rcx", "gc_lock_profile_frequency")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceFrequency")
    state.asm = a.call_rax(state.asm)
  end if
  return state
end function

/// Whether executable callbacks require a private Windows TLS slot.
/// @param state Code-generation state describing the target and output mode.
function uses_win_host_tls(state)
  return state.target == "windows-x64" and state.native_threads_possible and not state.library_mode
end function

/// Find this runtime's context even while a DLL owns the GS slot.
/// @param state Code-generation state for the Windows callback bridge.
/// @param frame Stack offset for the interrupted context and previous GC state.
/// @param failed Label reached when the host runtime has no thread context.
/// @param running Label reached after the host context is ready to run managed code.
function emit_win_host_callback_enter(state, frame, failed, running)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_enter")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_leave")
  state.asm = a.mov_rax_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", frame, "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "host_callback_tls_index")
  state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
  state.asm = a.call_rip_qword(state.asm, "iat_TlsGetValue")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", failed)
  state.asm = a.mov_gs_qword_28_rax(state.asm)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", THREAD_GC_STATE)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", frame + 8, "r11d")
  state.asm = a.cmp_r32_imm(state.asm, "r11d", GC_THREAD_NATIVE)
  state.asm = a.jcc(state.asm, "ne", running)
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.mark(state.asm, running)
  return state
end function

/// Restore the interrupted runtime and GC state after a Windows callback.
/// @param state Code-generation state for the Windows callback bridge.
/// @param frame Stack offset for the saved context, GC state and return value.
/// @param restored Label reached once any previous native GC state is restored.
function emit_win_host_callback_leave(state, frame, restored)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", frame + 16, "rax")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", frame + 8)
  state.asm = a.cmp_r32_imm(state.asm, "eax", GC_THREAD_NATIVE)
  state.asm = a.jcc(state.asm, "ne", restored)
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  state.asm = a.mark(state.asm, restored)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", frame)
  state.asm = a.mov_gs_qword_28_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", frame + 16)
  return state
end function

/// Emit a cheap conditional call that parks when collection was requested.
/// @param state Value supplied for `state`.
function emit_gc_safepoint_poll(state)
  if state.native_threads_possible == false then return state end if
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_safepoint")
  done = "gc_poll_done_" + _new_label_id(state)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", done)
  state = mem.emit_gc_release_handoffs(state)
  state.asm = a.call(state.asm, "fn_gc_safepoint")
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Cooperatively turn a stop request into an early function return.
/// @param state Value supplied for `state`.
function emit_thread_cancellation_poll(state)
  if state.native_threads_possible == false then return state end if
  if state.in_function == false then return state end if
  if typeof(state.func_ret_label) != "string" or state.func_ret_label == "" then return state end if
  lid = _new_label_id(state)
  l_done = "thread_cancel_done_" + lid
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_TYPE)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", c.OBJ_THREAD)
  state.asm = a.jcc(state.asm, "ne", l_done)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", THREAD_STOP_REQUESTED)
  state.asm = a.jcc(state.asm, "ne", l_done)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.jmp(state.asm, state.func_ret_label)
  state.asm = a.mark(state.asm, l_done)
  return state
end function

/// Emit emit managed thread count delta in the native threading runtime.
/// @internal
function _emit_managed_thread_count_delta(state, delta)
  lid = _new_label_id(state)
  l_retry = "managed_thread_count_retry_" + lid
  state.asm = a.lea_r11_rip(state.asm, "managed_thread_count")
  state.asm = a.mark(state.asm, l_retry)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", 0)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  if delta >= 0 then
    state.asm = a.inc_r32(state.asm, "edx")
  else
    state.asm = a.dec_r32(state.asm, "edx")
  end if
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "r11", 0, "edx")
  state.asm = a.jcc(state.asm, "ne", l_retry)
  return state
end function

/// Emit the slow path that publishes a parked state until GC resumes the world.
/// @param state Value supplied for `state`.
function emit_gc_safepoint_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_gc_safepoint")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  lid = _new_label_id(state)
  l_done = "gcsafe_done_" + lid
  l_wait = "gcsafe_wait_" + lid
  l_recheck = "gcsafe_recheck_" + lid
  l_park = "gcsafe_park_" + lid
  l_resume = "gcsafe_resume_" + lid
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_done)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_resume)
  state.asm = a.mark(state.asm, l_park)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_PARKED, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, l_wait)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_wait)
  state.asm = a.mark(state.asm, l_recheck)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  // A back-to-back collection must observe this thread as parked before it
  // waits. Publish the state while the coordination monitor is still held.
  state.asm = a.jcc(state.asm, "ne", l_park)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_RUNNING, false)
  state.asm = a.mark(state.asm, l_resume)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  // Reacquire the monitor before waiting so a newly requested collection
  // cannot see RUNNING while this thread spins for the request to clear.
  state.asm = a.jcc(state.asm, "ne", l_recheck)
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Mark the current thread native so the collector does not wait for a poll.
/// @param state Value supplied for `state`.
function emit_gc_native_enter_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_safepoint")
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_gc_native_enter")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  lid = _new_label_id(state)
  l_retry = "gcnative_enter_retry_" + lid
  l_ready = "gcnative_enter_ready_" + lid
  state.asm = a.mark(state.asm, l_retry)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_ready)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.call(state.asm, "fn_gc_safepoint")
  state.asm = a.jmp(state.asm, l_retry)
  state.asm = a.mark(state.asm, l_ready)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_NATIVE, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Rejoin managed execution, parking first when a collection is active.
/// @param state Value supplied for `state`.
function emit_gc_native_leave_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_gc_native_leave")
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
  state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", 0x28, "xmm0")
  lid = _new_label_id(state)
  l_wait = "gcnative_leave_wait_" + lid
  l_lock = "gcnative_leave_lock_" + lid
  l_running = "gcnative_leave_running_" + lid
  state.asm = a.mark(state.asm, l_lock)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_running)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_PARKED, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, l_wait)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_wait)
  state.asm = a.jmp(state.asm, l_lock)
  state.asm = a.mark(state.asm, l_running)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_RUNNING, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", 0x28)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)
  return state
end function

/// Remove a terminating managed worker from collector participation.
/// @param state Value supplied for `state`.
function emit_gc_managed_exit_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_gc_managed_exit")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  // No runtime helper is constructing values after the entry returns.
  // Keep the published result, but retire scratch/handoff roots at exit.
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 0 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 1 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 2 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 3 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 4 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 5 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 6 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + 7 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_INACTIVE, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Serialize heap mutation while preserving re-entrant allocation depth.
/// @param state Value supplied for `state`.
function emit_heap_enter_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_safepoint")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_enter")
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_heap_enter")
  lid_fast = _new_label_id(state)
  l_locked_fast = "heap_enter_locked_" + lid_fast
  if mem._heap_cfg_get_bool(state, "darwin_callbacks", false) then
    // Foreign pthreads can attach at any instant, so always use the monitor.
    state.asm = a.jmp(state.asm, l_locked_fast)
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "managed_thread_count")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 1)
  state.asm = a.jcc(state.asm, "a", l_locked_fast)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HEAP_BYPASS_DEPTH)
  state.asm = a.inc_r32(state.asm, "r10d")
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HEAP_BYPASS_DEPTH, "r10d")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_locked_fast)
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  lid = _new_label_id(state)
  l_retry = "heap_enter_retry_" + lid
  l_owned = "heap_enter_owned_" + lid
  state.asm = a.mark(state.asm, l_retry)
  state.asm = a.call(state.asm, "fn_gc_safepoint")
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  if mem._heap_cfg_get_bool(state, "gc_lock_profile", false) then
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_lock_profile_clock")
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_lock_profile_record")
    l_clock = "heap_enter_profile_clock_" + lid
    l_enter = "heap_enter_profile_enter_" + lid
    state.asm = a.mov_r11_gs_qword_28(state.asm)
    state.asm = a.lea_r64_rip(state.asm, "r10", "main_thread_context")
    state.asm = a.cmp_r64_r64(state.asm, "r11", "r10")
    state.asm = a.jcc(state.asm, "ne", l_clock)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HEAP_PROFILE_KIND)
    state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
    state.asm = a.jcc(state.asm, "e", l_clock)
    state.asm = a.call(state.asm, "fn_gc_lock_profile_clock")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
    state.asm = a.jmp(state.asm, l_enter)
    state.asm = a.mark(state.asm, l_clock)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
    state.asm = a.mark(state.asm, l_enter)
  end if
  state.asm = a.lea_rax_rip(state.asm, "heap_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  if mem._heap_cfg_get_bool(state, "gc_lock_profile", false) then
    l_record_done = "heap_enter_profile_done_" + lid
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", l_record_done)
    state.asm = a.call(state.asm, "fn_gc_lock_profile_clock")
    state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
    state.asm = a.cmp_r64_r64(state.asm, "r8", "rax")
    state.asm = a.jcc(state.asm, "b", l_record_done)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r8")
    state.asm = a.sub_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.mov_r11_gs_qword_28(state.asm)
    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "r11", THREAD_HEAP_PROFILE_KIND)
    state.asm = a.dec_r64(state.asm, "rcx")
    state.asm = a.call(state.asm, "fn_gc_lock_profile_record")
    state.asm = a.mark(state.asm, l_record_done)
  end if
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_requested")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_owned)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.lea_rax_rip(state.asm, "heap_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.call(state.asm, "fn_gc_safepoint")
  state.asm = a.jmp(state.asm, l_retry)
  state.asm = a.mark(state.asm, l_owned)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HEAP_LOCK_DEPTH)
    state.asm = a.inc_r32(state.asm, "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HEAP_LOCK_DEPTH, "r10d")
  end if
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_RUNNING, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Release the heap monitor at the outermost allocation depth.
/// @param state Value supplied for `state`.
function emit_heap_leave_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_heap_leave")
  lid = _new_label_id(state)
  l_locked = "heap_leave_locked_" + lid
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HEAP_BYPASS_DEPTH)
  state.asm = a.test_r32_r32(state.asm, "r10d", "r10d")
  state.asm = a.jcc(state.asm, "e", l_locked)
  state.asm = a.dec_r32(state.asm, "r10d")
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HEAP_BYPASS_DEPTH, "r10d")
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, l_locked)
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HEAP_LOCK_DEPTH)
    state.asm = a.dec_r32(state.asm, "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HEAP_LOCK_DEPTH, "r10d")
  end if
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
  state.asm = a.movsd_membase_disp_xmm(state.asm, "rsp", 0x28, "xmm0")
  state.asm = a.lea_rax_rip(state.asm, "heap_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
  state.asm = a.movsd_xmm_membase_disp(state.asm, "xmm0", "rsp", 0x28)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)
  return state
end function

/// Request collection and wait until every other managed thread is safe.
/// @param state Value supplied for `state`.
function emit_gc_world_stop_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_gc_world_stop")
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "r11")
  lid = _new_label_id(state)
  l_wait = "gcworld_wait_" + lid
  l_scan = "gcworld_scan_" + lid
  l_next = "gcworld_next_" + lid
  l_not_ready = "gcworld_not_ready_" + lid
  l_ready = "gcworld_ready_" + lid
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_COLLECTOR, false)
  state.asm = a.mov_rax_imm64(state.asm, 1)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_requested")
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, l_wait)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "thread_contexts_head")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mark(state.asm, l_scan)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "e", l_ready)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x30)
  state.asm = a.cmp_r64_r64(state.asm, "r11", "r10")
  state.asm = a.jcc(state.asm, "e", l_next)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_GC_STATE)
  state.asm = a.cmp_r32_imm(state.asm, "eax", GC_THREAD_RUNNING)
  state.asm = a.jcc(state.asm, "e", l_not_ready)
  state.asm = a.mark(state.asm, l_next)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "r11", THREAD_NEXT)
  state.asm = a.jmp(state.asm, l_scan)
  state.asm = a.mark(state.asm, l_not_ready)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.call_rax(state.asm)
  state.asm = a.jmp(state.asm, l_wait)
  state.asm = a.mark(state.asm, l_ready)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)
  return state
end function

/// Clear the collection request and make parked threads runnable again.
/// @param state Value supplied for `state`.
function emit_gc_world_resume_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_gc_world_resume")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_requested")
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_GC_STATE, GC_THREAD_RUNNING, false)
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Enter the process-wide monitor used by synchronized language constructs.
/// @param state Value supplied for `state`.
function emit_sync_enter_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_enter")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_leave")
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_sync_enter")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  state.asm = a.lea_rax_rip(state.asm, "sync_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Leave the process-wide synchronized monitor.
/// @param state Value supplied for `state`.
function emit_sync_leave_function(state)
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_sync_leave")
  state.asm = a.push_reg(state.asm, "rax")
  state.asm = a.sub_rsp_imm8(state.asm, 0x20)
  state.asm = a.lea_rax_rip(state.asm, "sync_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x20)
  state.asm = a.pop_reg(state.asm, "rax")
  state.asm = a.ret(state.asm)
  return state
end function

/// Allocate a GC-owned Thread and register a weak lifecycle link.
/// @param state Code-generation state.
function emit_thread_new_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_alloc")
  state = ensure_thread_data(state)
  state.asm = a.mark(state.asm, "fn_thread_new")
  state.asm = a.sub_rsp_imm8(state.asm, 0x78)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x38, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x40, "rdx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x48, "r8")
  // Protect the logical id across managed allocation, including when the
  // constructor is nested in an expression with no named local.
  state = mem.emit_gc_push_root_frame(state, 0x50, 0x48, 0x50)
  state.asm = a.mov_r32_imm32(state.asm, "ecx", THREAD_CONTEXT_SIZE + _concurrent_context_extra(state))
  state.asm = a.call(state.asm, "fn_alloc")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rax")
  // Managed storage may be recycled. Initialize every native field rather
  // than relying on the zero-filled pages of the old permanent arenas.
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TYPE, c.OBJ_THREAD, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_STATUS, THREAD_CREATED, false)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HANDLE, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_ID, 0, true)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x38)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_CODE)
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", THREAD_CODE, "r11")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_STOP, 0, true)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_RESULT)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_RESULT, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_ROOTS, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 0 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 1 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 2 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 3 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 4 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 5 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 6 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TMP0 + 7 * 8, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_GC_STATE, GC_THREAD_INACTIVE, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HANDOFF_CURSOR, 0, true)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_ARG)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_ARG, t.enc_void(), true)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x48)
  state = mem.emit_gc_write_barrier(state, "rax", THREAD_LOGICAL_ID)
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", THREAD_LOGICAL_ID, "r11")
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x40)
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", THREAD_ARITY, "r11")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HEAP_BYPASS_DEPTH, 0, true)
  if mem._heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HEAP_LOCK_DEPTH, 0, false)
  end if
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TLAB_START, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TLAB_CURSOR, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_TLAB_END, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rax", THREAD_HANDLE_USERS, 0, true)
  // NEXT is a weak registry link, never a managed ownership edge. GC
  // prunes unreachable inactive contexts before recycling their blocks.
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_EnterCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "thread_contexts_head")
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x30)
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_NEXT, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")
  state.asm = a.mov_rip_qword_rax(state.asm, "thread_contexts_head")
  state.asm = a.lea_rax_rip(state.asm, "gc_coord_monitor")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_LeaveCriticalSection")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x30)
  state = mem.emit_gc_pop_root_frame(state, 0x50)
  state.asm = a.add_rsp_imm8(state.asm, 0x78)
  state.asm = a.ret(state.asm)
  return state
end function

/// Publish the argument and create the native worker exactly once.
/// @param state Value supplied for `state`.
function emit_thread_start_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_thread_entry")
  state.asm = a.mark(state.asm, "fn_thread_start")
  state.asm = a.sub_rsp_imm8(state.asm, 0x58)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rcx")
  lid = _new_label_id(state)
  l_not_created = "thstart_not_created_" + lid
  l_wrong_arity = "thstart_wrong_arity_" + lid
  l_create_fail = "thstart_create_fail_" + lid
  l_claim = "thstart_claim_" + lid
  l_claimed = "thstart_claimed_" + lid
  l_done = "thstart_done_" + lid
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rcx", THREAD_ARITY)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "r8d")
  state.asm = a.jcc(state.asm, "ne", l_wrong_arity)
  // Claim with a private state. Stop() may publish a pending request while the
  // native handle is being created because STARTING is publicly alive.
  state.asm = a.mark(state.asm, l_claim)
  state.asm = a.mov_r32_imm32(state.asm, "eax", THREAD_CREATED)
  state.asm = a.mov_r32_imm32(state.asm, "r11d", THREAD_STARTING)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "rcx", THREAD_STATUS, "r11d")
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_CREATED)
  state.asm = a.jcc(state.asm, "e", l_claimed)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_CONFIGURING)
  state.asm = a.jcc(state.asm, "ne", l_not_created)
  state.asm = a.emit(state.asm, fromHex("f390"))
  state.asm = a.jmp(state.asm, l_claim)
  state.asm = a.mark(state.asm, l_claimed)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rcx", THREAD_STOP, 0, false)
  state = mem.emit_gc_write_barrier(state, "rcx", THREAD_ARG)
  state.asm = a.mov_membase_disp_r64(state.asm, "rcx", THREAD_ARG, "rdx")
  state = _emit_managed_thread_count_delta(state, 1)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rax")
  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rsp", 0x40)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rax")
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.lea_r8_rip(state.asm, "fn_thread_entry")
  state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_CreateThread")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x30)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_create_fail)
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_HANDLE, "rax")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x40)
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_ID, "eax")
  state.asm = a.mov_r32_imm32(state.asm, "eax", THREAD_STARTING)
  state.asm = a.mov_r32_imm32(state.asm, "edx", THREAD_RUNNING)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "r11", THREAD_STATUS, "edx")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_create_fail)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_STATUS, THREAD_FAILED, false)
  state = mem.emit_gc_write_barrier(state, "r11", THREAD_ARG)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_ARG, t.enc_void(), true)
  state = _emit_managed_thread_count_delta(state, -1)
  state.asm = a.mark(state.asm, l_wrong_arity)
  state.asm = a.mark(state.asm, l_not_created)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x58)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread stop function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_stop_function(state)
  state.asm = a.mark(state.asm, "fn_thread_stop")
  lid = _new_label_id(state)
  l_false = "thstop_false_" + lid
  l_starting = "thstop_starting_" + lid
  l_true = "thstop_true_" + lid
  l_retry = "thstop_retry_" + lid
  l_done = "thstop_done_" + lid
  state.asm = a.mark(state.asm, l_retry)
  state.asm = a.mov_r32_imm32(state.asm, "eax", THREAD_RUNNING)
  state.asm = a.mov_r32_imm32(state.asm, "edx", THREAD_STOP_REQUESTED)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "rcx", THREAD_STATUS, "edx")
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_RUNNING)
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "e", l_starting)
  state.asm = a.jmp(state.asm, l_false)
  state.asm = a.mark(state.asm, l_starting)
  state.asm = a.mov_r32_imm32(state.asm, "eax", THREAD_STARTING)
  state.asm = a.mov_r32_imm32(state.asm, "edx", THREAD_STOP_REQUESTED)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "rcx", THREAD_STATUS, "edx")
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_RUNNING)
  state.asm = a.jcc(state.asm, "e", l_retry)
  state.asm = a.jmp(state.asm, l_false)
  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread join function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_join_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_enter")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_leave")
  state.asm = a.mark(state.asm, "fn_thread_join")
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rdx")
  lid = _new_label_id(state)
  l_false = "thjoin_false_" + lid
  l_wait_handle = "thjoin_wait_handle_" + lid
  l_have_published_state = "thjoin_have_published_state_" + lid
  l_ref_retry = "thjoin_ref_retry_" + lid
  l_ref_lost = "thjoin_ref_lost_" + lid
  l_ref_lost_retry = "thjoin_ref_lost_retry_" + lid
  l_release_retry = "thjoin_release_retry_" + lid
  l_done = "thjoin_done_" + lid
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  state.asm = a.mark(state.asm, l_wait_handle)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x20)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "ne", l_have_published_state)
  // Time spent awaiting handle publication consumes the caller's timeout.
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x28)
  state.asm = a.test_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jcc(state.asm, "e", l_false)
  state.asm = a.mov_r32_imm32(state.asm, "ecx", 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x28)
  state.asm = a.cmp_r32_imm32(state.asm, "edx", -1)
  state.asm = a.jcc(state.asm, "e", l_wait_handle)
  state.asm = a.dec_r32(state.asm, "edx")
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x28, "edx")
  state.asm = a.jmp(state.asm, l_wait_handle)
  state.asm = a.mark(state.asm, l_have_published_state)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", THREAD_HANDLE)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_false)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rax")
  // Pin the handle, then recheck its identity. Close may have removed it
  // between the first load and our reference increment, in which case the
  // saved native value must never be dereferenced.
  state.asm = a.mark(state.asm, l_ref_retry)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_HANDLE_USERS)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.inc_r32(state.asm, "edx")
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "r11", THREAD_HANDLE_USERS, "edx")
  state.asm = a.jcc(state.asm, "ne", l_ref_retry)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r11", THREAD_HANDLE)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x30)
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "ne", l_ref_lost)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rsp", 0x28)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WaitForSingleObject")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_membase_disp_r32(state.asm, "rsp", 0x30, "eax")
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x20)
  state.asm = a.mark(state.asm, l_release_retry)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_HANDLE_USERS)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.dec_r32(state.asm, "edx")
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "r11", THREAD_HANDLE_USERS, "edx")
  state.asm = a.jcc(state.asm, "ne", l_release_retry)
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rsp", 0x30)
  state.asm = a.cmp_r32_imm(state.asm, "eax", 0)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_ref_lost)
  state.asm = a.mark(state.asm, l_ref_lost_retry)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_HANDLE_USERS)
  state.asm = a.mov_r32_r32(state.asm, "edx", "eax")
  state.asm = a.dec_r32(state.asm, "edx")
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "r11", THREAD_HANDLE_USERS, "edx")
  state.asm = a.jcc(state.asm, "ne", l_ref_lost_retry)
  state.asm = a.jmp(state.asm, l_false)
  state.asm = a.mark(state.asm, l_false)
  l_false_ready = "thjoin_false_ready_" + lid
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_GC_STATE)
  state.asm = a.cmp_r32_imm(state.asm, "r10d", GC_THREAD_NATIVE)
  state.asm = a.jcc(state.asm, "ne", l_false_ready)
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.mark(state.asm, l_false_ready)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread alive function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_alive_function(state)
  state.asm = a.mark(state.asm, "fn_thread_alive")
  lid = _new_label_id(state)
  l_true = "thalive_true_" + lid
  l_done = "thalive_done_" + lid
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rcx", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_RUNNING)
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STOP_REQUESTED)
  state.asm = a.jcc(state.asm, "e", l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_true)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread id function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_id_function(state)
  state.asm = a.mark(state.asm, "fn_thread_id")
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rcx", THREAD_ID)
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, 1)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread logical id function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_logical_id_function(state)
  state.asm = a.mark(state.asm, "fn_thread_logical_id")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rcx", THREAD_LOGICAL_ID)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread set logical id function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_set_logical_id_function(state)
  state.asm = a.mark(state.asm, "fn_thread_set_logical_id")
  lid = _new_label_id(state)
  l_false = "thsetid_false_" + lid
  l_done = "thsetid_done_" + lid
  state.asm = a.mov_r32_imm32(state.asm, "eax", THREAD_CREATED)
  state.asm = a.mov_r32_imm32(state.asm, "r11d", THREAD_CONFIGURING)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "rcx", THREAD_STATUS, "r11d")
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_CREATED)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state = mem.emit_gc_write_barrier(state, "rcx", THREAD_LOGICAL_ID)
  state.asm = a.mov_membase_disp_r64(state.asm, "rcx", THREAD_LOGICAL_ID, "rdx")
  state.asm = a.mov_membase_disp_imm32(state.asm, "rcx", THREAD_STATUS, THREAD_CREATED, false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread result function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_result_function(state)
  state.asm = a.mark(state.asm, "fn_thread_result")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rcx", THREAD_RESULT)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread current logical id function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_current_logical_id_function(state)
  state.asm = a.mark(state.asm, "fn_thread_current_logical_id")
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", THREAD_LOGICAL_ID)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread status function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_status_function(state)
  names = ["obj_thread_created", "obj_thread_running", "obj_thread_stop_requested", "obj_thread_completed", "obj_thread_stopped", "obj_thread_failed"]
  values = ["Created", "Running", "StopRequested", "Completed", "Stopped", "Failed"]
  for i = 0 to len(names) - 1
    if d.rdata_has_label(state.rdata, names[i]) == false then
      state.rdata = d.rdata_add_obj_string(state.rdata, names[i], values[i])
    end if
  end for
  state.asm = a.mark(state.asm, "fn_thread_status")
  lid = _new_label_id(state)
  l_done = "thstatus_done_" + lid
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rcx", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "e", "thstatus_1_" + lid)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_CONFIGURING)
  state.asm = a.jcc(state.asm, "e", "thstatus_0_" + lid)
  for status = 0 to len(names) - 1
    state.asm = a.cmp_r32_imm(state.asm, "eax", status)
    state.asm = a.jcc(state.asm, "e", "thstatus_" + status + "_" + lid)
  end for
  state.asm = a.lea_rax_rip(state.asm, "obj_thread_failed")
  state.asm = a.jmp(state.asm, l_done)
  for status = 0 to len(names) - 1
    state.asm = a.mark(state.asm, "thstatus_" + status + "_" + lid)
    state.asm = a.lea_rax_rip(state.asm, names[status])
    state.asm = a.jmp(state.asm, l_done)
  end for
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread close function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_close_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_enter")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_leave")
  state.asm = a.mark(state.asm, "fn_thread_close")
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x30, "rcx")
  lid = _new_label_id(state)
  l_false = "thclose_false_" + lid
  l_wait_users = "thclose_wait_users_" + lid
  l_wait_native = "thclose_wait_native_" + lid
  l_native_restore = "thclose_native_restore_" + lid
  l_done = "thclose_done_" + lid
  // Closing a never-started Thread atomically consumes its one-shot
  // lifecycle. Racing Start/SetLogicalId cannot republish cleared roots.
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rcx", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_CREATED)
  state.asm = a.jcc(state.asm, "ne", l_done + "_handle")
  state.asm = a.mov_r32_imm32(state.asm, "edx", THREAD_STOPPED)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "rcx", THREAD_STATUS, "edx")
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.jmp(state.asm, l_done + "_clear")
  state.asm = a.mark(state.asm, l_done + "_handle")
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_CONFIGURING)
  state.asm = a.jcc(state.asm, "e", l_false)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_RUNNING)
  state.asm = a.jcc(state.asm, "e", l_false)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STOP_REQUESTED)
  state.asm = a.jcc(state.asm, "e", l_false)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "e", l_false)
  // Take the handle atomically so concurrent Close() calls cannot both close
  // it or clear the registered roots while another closer is still using it.
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rcx", THREAD_HANDLE)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_false)
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.lock_cmpxchg_membase_disp_r64(state.asm, "rcx", THREAD_HANDLE, "rdx")
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "rax")
  // A blocking closer must be invisible to stop-the-world scans. Otherwise a
  // worker parked while retiring its final TLAB can form a Close/GC deadlock.
  state.asm = a.call(state.asm, "fn_gc_native_enter")
  // Existing joins own references to the removed handle. Let all of them leave
  // their native waits before releasing the handle or Linux control mapping.
  state.asm = a.mark(state.asm, l_wait_users)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x30)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_HANDLE_USERS)
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_wait_native)
  state.asm = a.mov_r32_imm32(state.asm, "ecx", 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.call_rax(state.asm)
  state.asm = a.jmp(state.asm, l_wait_users)
  // Terminal publication precedes the last native epilogue instructions.
  // Close owns the handle now, so wait before clearing roots or releasing it.
  state.asm = a.mark(state.asm, l_wait_native)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x28)
  state.asm = a.mov_r32_imm32(state.asm, "edx", -1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WaitForSingleObject")
  state.asm = a.call_rax(state.asm)
  l_restore = "thclose_restore_" + lid
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "ne", l_native_restore)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x28)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_CloseHandle")
  state.asm = a.call_rax(state.asm)
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", l_restore)
  state.asm = a.mark(state.asm, l_done + "_clear")
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x30)
  state = mem.emit_gc_write_barrier(state, "r11", THREAD_CODE)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_CODE, t.enc_void(), true)
  state = mem.emit_gc_write_barrier(state, "r11", THREAD_RESULT)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_RESULT, t.enc_void(), true)
  state = mem.emit_gc_write_barrier(state, "r11", THREAD_ARG)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_ARG, t.enc_void(), true)
  state = mem.emit_gc_write_barrier(state, "r11", THREAD_LOGICAL_ID)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_LOGICAL_ID, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_START, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_CURSOR, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_END, 0, true)
  for i = 0 to 7
    state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TMP0 + i * 8, t.enc_void(), true)
  end for
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_native_restore)
  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.mark(state.asm, l_restore)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x30)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x28)
  state.asm = a.lock_cmpxchg_membase_disp_r64(state.asm, "r11", THREAD_HANDLE, "rdx")
  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread stop requested function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_stop_requested_function(state)
  state.asm = a.mark(state.asm, "fn_thread_stop_requested")
  lid = _new_label_id(state)
  l_false = "thsr_false_" + lid
  l_done = "thsr_done_" + lid
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_TYPE)
  state.asm = a.cmp_r32_imm(state.asm, "eax", c.OBJ_THREAD)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r11", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STOP_REQUESTED)
  state.asm = a.jcc(state.asm, "ne", l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(true))
  state.asm = a.jmp(state.asm, l_done)
  state.asm = a.mark(state.asm, l_false)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_bool(false))
  state.asm = a.mark(state.asm, l_done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit thread alloc function in the native threading runtime.
/// @param state Value supplied for `state`.
function emit_thread_alloc_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_alloc")
  state.asm = a.mark(state.asm, "fn_thread_alloc")
  state.asm = a.jmp(state.asm, "fn_alloc")
  return state
end function

/// Bridge the target's native worker entrypoint to managed code and publish its result.
/// @param state Value supplied for `state`.
function emit_thread_entry_function(state)
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_native_leave")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_managed_exit")
  // fn_alloc also emits the private TLAB-retirement helper used below.
  state.used_helpers = _append_unique(state.used_helpers, "fn_alloc")
  state.asm = a.mark(state.asm, "fn_thread_entry")
  state.asm = a.push_reg(state.asm, "rbx")
  state.asm = a.push_reg(state.asm, "r12")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.mov_r64_r64(state.asm, "r12", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_gs_qword_28_rax(state.asm)
  if uses_win_host_tls(state) then
    state.asm = a.mov_rax_rip_qword(state.asm, "host_callback_tls_index")
    state.asm = a.mov_r32_r32(state.asm, "ecx", "eax")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r12")
    state.asm = a.call_rip_qword(state.asm, "iat_TlsSetValue")
  end if
  lid = _new_label_id(state)
  l_finish = "thentry_finish_" + lid
  l_finalize = "thentry_finalize_" + lid
  l_wait_start = "thentry_wait_start_" + lid
  l_start_published = "thentry_start_published_" + lid

  // The worker can run before Start() has received and stored its handle.
  state.asm = a.mark(state.asm, l_wait_start)
  state.asm = a.mov_r32_membase_disp(state.asm, "eax", "r12", THREAD_STATUS)
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STARTING)
  state.asm = a.jcc(state.asm, "ne", l_start_published)
  state.asm = a.xor_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_Sleep")
  state.asm = a.call_rax(state.asm)
  state.asm = a.jmp(state.asm, l_wait_start)
  state.asm = a.mark(state.asm, l_start_published)

  state.asm = a.mov_rcx_imm32(state.asm, 0xFFFFFFF5)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_GetStdHandle")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rbx_rax(state.asm)

  state.asm = a.call(state.asm, "fn_gc_native_leave")
  state.asm = a.mov_r64_imm64(state.asm, "r10", t.enc_void())
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r12", THREAD_ARG)
  // The callee parameter slot becomes the precise root before its first poll.
  state = mem.emit_gc_write_barrier(state, "r12", THREAD_ARG)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", THREAD_ARG, t.enc_void(), true)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", THREAD_CODE)
  state.asm = a.call_rax(state.asm)
  state = mem.emit_gc_write_barrier(state, "r12", THREAD_RESULT)
  state.asm = a.mov_membase_disp_r64(state.asm, "r12", THREAD_RESULT, "rax")
  l_not_error = "thentry_not_error_" + lid
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.and_r64_imm(state.asm, "r11", 7)
  state.asm = a.cmp_r64_imm(state.asm, "r11", c.TAG_PTR)
  state.asm = a.jcc(state.asm, "ne", l_not_error)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "ne", l_not_error)
  state.asm = a.mov_r32_membase_disp(state.asm, "r11d", "rax", 4)
  state.asm = a.cmp_r32_imm(state.asm, "r11d", c.ERROR_STRUCT_ID)
  state.asm = a.jcc(state.asm, "ne", l_not_error)
  state.asm = a.mov_r32_imm32(state.asm, "edx", THREAD_FAILED)
  state.asm = a.jmp(state.asm, l_finalize)
  state.asm = a.mark(state.asm, l_not_error)
  state.asm = a.mov_r32_imm32(state.asm, "edx", THREAD_COMPLETED)
  state.asm = a.mark(state.asm, l_finalize)
  state.asm = a.mov_r32_imm32(state.asm, "eax", THREAD_RUNNING)
  state.asm = a.lock_cmpxchg_membase_disp_r32(state.asm, "r12", THREAD_STATUS, "edx")
  state.asm = a.cmp_r32_imm(state.asm, "eax", THREAD_STOP_REQUESTED)
  state.asm = a.jcc(state.asm, "ne", l_finish)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r12", THREAD_STATUS, THREAD_STOPPED, false)
  state.asm = a.jmp(state.asm, l_finish)
  state.asm = a.mark(state.asm, l_finish)
  state.asm = a.call(state.asm, "tlab_retire_internal")
  state.asm = a.call(state.asm, "fn_gc_managed_exit")
  state = _emit_managed_thread_count_delta(state, -1)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_gs_qword_28_rax(state.asm)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.pop_reg(state.asm, "r12")
  state.asm = a.pop_reg(state.asm, "rbx")
  state.asm = a.ret(state.asm)
  return state
end function
