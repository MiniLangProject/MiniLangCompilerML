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

// Emits the shared managed heap, allocator, root frames and mark/sweep GC.
//! Provides the mlc codegen codegen_memory package.

package mlc.codegen.codegen_memory
import std.string as s
import mlc.asm as a
import mlc.constants as c
import mlc.tools as t
import mlc.data as d
import mlc.codegen.codegen_concurrent_gc as cgc

/// Track mem page size.
const MEM_PAGE_SIZE = 0x1000
/// Track mem reserve granularity.
const MEM_RESERVE_GRANULARITY = 0x10000
/// Track heap size default.
const HEAP_SIZE_DEFAULT = 0x02000000
/// Track heap commit default.
const HEAP_COMMIT_DEFAULT = HEAP_SIZE_DEFAULT
/// Track heap reserve default.
const HEAP_RESERVE_DEFAULT = 1024 * 1024 * 1024 * 4
/// Track heap reserve min.
const HEAP_RESERVE_MIN = HEAP_SIZE_DEFAULT
/// Track heap grow min.
const HEAP_GROW_MIN = 0x01000000
/// Track alloc min split.
const ALLOC_MIN_SPLIT = 32
/// TLABs are formatted ranges inside the one shared heap, never private heaps.
const TLAB_SIZE = 0x10000
/// Keep the lock-free path aligned with the runtime's young-object class. Larger arrays/strings/byte buffers go through the exact central path.
const TLAB_MAX_OBJECT_SIZE = 0x100
/// Track thread handoff cursor offset.
const THREAD_HANDOFF_CURSOR_OFFSET = 136
/// Track thread handoff root base offset.
const THREAD_HANDOFF_ROOT_BASE_OFFSET = 88
/// Track thread tlab start offset.
const THREAD_TLAB_START_OFFSET = 176
/// Track thread tlab cursor offset.
const THREAD_TLAB_CURSOR_OFFSET = 184
/// Track thread tlab end offset.
const THREAD_TLAB_END_OFFSET = 192
/// Optional per-thread category for heap-monitor acquisition timing.
const THREAD_HEAP_PROFILE_KIND_OFFSET = 216
/// Track gc mark stack qwords.
const GC_MARK_STACK_QWORDS = 33554432
/// Track gc default bytes limit.
const GC_DEFAULT_BYTES_LIMIT = 64 << 20
/// Sentinel for the unboxed signed-i64 maximum. Tagged MiniLang integers cannot represent 0x7FFFFFFFFFFFFFFF directly, so the data helper writes its bytes.
const GC_DISABLE_PERIODIC_LIMIT = -1
/// Track gc young default bytes limit.
const GC_YOUNG_DEFAULT_BYTES_LIMIT = 8 << 20
/// Track gc young object max bytes.
const GC_YOUNG_OBJECT_MAX_BYTES = 256
/// Track memory enable refcount.
const MEMORY_ENABLE_REFCOUNT = false

/// Emit emit mov rax i64 max in the managed-memory runtime.
/// @internal
function _heap_page_size(state)
  if state.target == "macos-arm64" then return 0x4000 end if
  return MEM_PAGE_SIZE
end function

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

/// Reports whether has label.
/// @internal
function _has_label(labels, name)
  if typeof(labels) != "array" or len(labels) <= 0 then return false end if
  for i = 0 to len(labels) - 1
    it = labels[i]
    if typeof(it) == "struct" and it.name == name then return true end if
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

/// Emit ensure data u64 in the managed-memory runtime.
/// @internal
function _ensure_data_u64(db, name, value)
  if d.data_has_label(db, name) then return db end if
  return d.data_add_u64(db, name, value)
end function

/// Emit ensure gc limit data in the managed-memory runtime.
/// @internal
function _ensure_gc_limit_data(db, name, value)
  if d.data_has_label(db, name) then return db end if
  if value == GC_DISABLE_PERIODIC_LIMIT then
    return d.data_add_bytes(db, name, bytes([0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0xFF, 0x7F]))
  end if
  return d.data_add_u64(db, name, value)
end function

/// Emit ensure rdata str in the managed-memory runtime.
/// @internal
function _ensure_rdata_str(rb, name, text)
  if d.rdata_has_label(rb, name) then return rb end if
  return d.rdata_add_str_nl(rb, name, text, false)
end function

/// Emit mark bitmap bytes for heap bytes in the managed-memory runtime.
/// @internal
function _mark_bitmap_bytes_for_heap_bytes(heap_bytes)
  if heap_bytes < 0 then heap_bytes = 0 end if
  return (heap_bytes + 63) >> 6
end function

/// Emit rlabel len in the managed-memory runtime.
/// @internal
function _rlabel_len(labels, name)
  if typeof(labels) != "array" or len(labels) <= 0 then return 0 end if
  for i = 0 to len(labels) - 1
    it = labels[i]
    if typeof(it) == "struct" and it.name == name then
      if typeof(it.length) == "int" then return it.length end if
      return 0
    end if
  end for
  return 0
end function

/// Emit heap cfg get any in the managed-memory runtime.
/// @internal
function _heap_cfg_get_any(state, key)
  cfg = 0
  if typeof(state) == "struct" then cfg = state.heap_config end if
  if typeof(cfg) != "array" or len(cfg) <= 0 then return 0 end if
  for i = 0 to len(cfg) - 1
    it = cfg[i]
    if typeof(it) == "struct" and typeof(it.key) == "string" and it.key == key then
      return it.value
    end if
    if typeof(it) == "array" and len(it) >= 2 and typeof(it[0]) == "string" and it[0] == key then
      return it[1]
    end if
  end for
  return 0
end function

/// Emit heap cfg get int in the managed-memory runtime.
/// @internal
function _heap_cfg_get_int(state, key, defaultv)
  v = _heap_cfg_get_any(state, key)
  if typeof(v) == "int" then return v end if
  return defaultv
end function

/// Emit heap cfg get bool in the managed-memory runtime.
/// @internal
function _heap_cfg_get_bool(state, key, defaultv)
  v = _heap_cfg_get_any(state, key)
  if typeof(v) == "bool" then return v end if
  return defaultv
end function

/// Emit heap cfg has any in the managed-memory runtime.
/// @internal
function _heap_cfg_has_any(state)
  cfg = 0
  if typeof(state) == "struct" then cfg = state.heap_config end if
  return typeof(cfg) == "array" and len(cfg) > 0
end function

/// Stable index-to-counter mapping for allocation-free runtime diagnostics.
/// @internal
function _gc_stat_labels(state)
  labels = ["gc_collections", "gc_live_bytes", "gc_last_reclaimed", "gc_largest_free",
          "gc_mark_peak", "gc_central_requests", "gc_free_probes", "gc_tlab_refills",
          "gc_tlab_retired_bytes", "gc_bytes_limit", "gc_young_bytes_limit",
          "gc_adaptive", "gc_central_bytes", "gc_mark_capacity", "gc_purged_bytes",
          "gc_thread_contexts"]
  // Keep disabled collector-specific indices reserved.
  labels = labels + ["gc_concurrent_completed", "gc_concurrent_phase", "gc_concurrent_pause_ticks", "gc_concurrent_pause_max", "gc_concurrent_overflows", "gc_concurrent_marked"]
  return labels + ["gc_object_requests", "gc_object_requested_bytes", "gc_pause_total_ns", "gc_pause_max_ns", "gc_pause_last_ns"]
end function

/// Read a monotonic clock without managed allocation; collector regs are saved.
/// @internal
function emit_gc_pause_clock(state, prefix)
  failed = prefix + "_failed"
  done = prefix + "_done"
  if state.is_elf_target then
    state.asm = a.mov_r32_imm32(state.asm, "edi", 1)
    state.asm = a.lea_r64_membase_disp(state.asm, "rsi", "rsp", 8)
    state.asm = a.mov_rax_imm64(state.asm, 228)
    state.asm = a.emit(state.asm, fromHex("0f05"))
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", failed)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 8)
    state.asm = a.imul_r64_r64_imm(state.asm, "rax", "rax", 1000000000)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 16)
    state.asm = a.add_r64_r64(state.asm, "rax", "r10")
  else
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_pause_frequency")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", prefix + "_frequency_ready")
    state.asm = a.lea_r64_rip(state.asm, "rcx", "gc_pause_frequency")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceFrequency")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", failed)
    state.asm = a.mark(state.asm, prefix + "_frequency_ready")
    state.asm = a.lea_r64_rip(state.asm, "rcx", "gc_pause_clock_value")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceCounter")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", failed)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_pause_clock_value")
  end if
  state.asm = a.jmp(state.asm, done)
  state.asm = a.mark(state.asm, failed)
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Record collector work after rendezvous and before mutators resume.
/// @internal
function emit_gc_pause_finish(state)
  state = emit_gc_pause_clock(state, "gc_pause_end_clock")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_pause_started")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "gc_pause_record_done")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "b", "gc_pause_record_done")
  state.asm = a.sub_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  if not state.is_elf_target then
    state.asm = a.lea_r11_rip(state.asm, "gc_pause_frequency")
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r11", 0)
    state.asm = a.test_r64_r64(state.asm, "r10", "r10")
    state.asm = a.jcc(state.asm, "e", "gc_pause_record_done")
    state.asm = a.mov_rcx_imm32(state.asm, 1000000000)
    state.asm = a.mul_r64(state.asm, "rcx")
    state.asm = a.div_r64(state.asm, "r10")
  end if
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_pause_last_ns")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_pause_total_ns")
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_pause_total_ns")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_pause_max_ns")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.jcc(state.asm, "ae", "gc_pause_record_done")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_pause_max_ns")
  state.asm = a.mark(state.asm, "gc_pause_record_done")
  return state
end function

/// Emit init in the managed-memory runtime.
/// @internal
function __init__(state)
  return state
end function

/// Emit ensure gc data in the managed-memory runtime.
/// @param state Value supplied for `state`.
function ensure_gc_data(state)
  db = state.data
  bb = state.bss

  // Keep all runtime counters naturally aligned for concurrent scalar reads.
  if d.data_has_label(db, "gc_roots_head") == false then db = d.data_pad_align(db, 8) end if
  db = _ensure_data_u64(db, "gc_roots_head", 0)
  db = _ensure_data_u64(db, "gc_free_head", 0)
  // Exact-size continuation cursor; invalidated when new holes appear.
  db = _ensure_data_u64(db, "gc_free_search_size", 0)
  db = _ensure_data_u64(db, "gc_free_search_prev", 0)
  db = _ensure_data_u64(db, "gc_mark_low_usage", 0)

  // Target GC CLI settings must initialize both pressure counters.  Keeping
  // these values only in the compiler's parsed configuration made
  // --gc-limit ineffective in generated programs and diverged from Python.
  periodic_limit = GC_DEFAULT_BYTES_LIMIT
  young_limit = GC_YOUNG_DEFAULT_BYTES_LIMIT
  configured_limit = _heap_cfg_get_any(state, "gc_bytes_limit")
  if typeof(configured_limit) == "int" and configured_limit > 0 then
    periodic_limit = configured_limit
    young_limit = configured_limit
  end if
  if _heap_cfg_get_any(state, "gc_disable_periodic") == true then
    periodic_limit = GC_DISABLE_PERIODIC_LIMIT
    young_limit = GC_DISABLE_PERIODIC_LIMIT
  end if
  db = _ensure_data_u64(db, "gc_bytes_since", 0)
  db = _ensure_gc_limit_data(db, "gc_bytes_limit", periodic_limit)
  db = _ensure_data_u64(db, "gc_young_bytes_since", 0)
  db = _ensure_gc_limit_data(db, "gc_young_bytes_limit", young_limit)

  // These diagnostic reads never allocate or acquire the heap monitor.
  stat_labels = _gc_stat_labels(state)
  for i = 0 to len(stat_labels) - 1
    value = 0
    if stat_labels[i] == "gc_adaptive" and configured_limit == 0 and _heap_cfg_get_any(state, "gc_disable_periodic") != true then value = 1 end if
    db = _ensure_data_u64(db, stat_labels[i], value)
  end for
  for each label in ["gc_pause_started", "gc_pause_clock_value", "gc_pause_frequency"]
    db = _ensure_data_u64(db, label, 0)
  end for
  if _heap_cfg_get_bool(state, "gc_lock_profile", false) then
    for each label in ["gc_lock_profile_frequency", "gc_lock_profile_snapshot_start", "gc_lock_profile_bitmap_start", "gc_lock_profile_merge_start", "gc_lock_profile_snapshot_phase_start"]
      db = _ensure_data_u64(db, label, 0)
    end for
    if not d.data_has_label(db, "gc_lock_profile_data") then
      db = d.data_pad_align(db, 8)
      db = d.data_add_bytes(db, "gc_lock_profile_data", bytes(8 * 6 * 8, 0))
    end if
    if not d.data_has_label(db, "gc_lock_profile_outliers") then
      db = d.data_pad_align(db, 8)
      db = d.data_add_bytes(db, "gc_lock_profile_outliers", bytes(8 * 16 * 2 * 8, 0))
    end if
  end if
  db = _ensure_data_u64(db, "gc_free_miss_size", 0)

  for i = 0 to 7
    nm = "gc_tmp" + i
    db = _ensure_data_u64(db, nm, t.enc_void())
  end for

  db = _ensure_data_u64(db, "gc_mark_top", 0)
  db = _ensure_data_u64(db, "gc_mark_bits_base", 0)
  db = _ensure_data_u64(db, "gc_mark_bits_end", 0)
  db = _ensure_data_u64(db, "gc_mark_bits_reserve_end", 0)

  db = _ensure_data_u64(db, "heap_base", 0)
  db = _ensure_data_u64(db, "heap_ptr", 0)
  db = _ensure_data_u64(db, "heap_end", 0)
  db = _ensure_data_u64(db, "heap_reserve_end", 0)
  db = _ensure_data_u64(db, "heap_min_end", 0)
  db = _ensure_data_u64(db, "heap_commit_bytes", 0)
  db = _ensure_data_u64(db, "heap_reserve_bytes", 0)

  // The worklist lives outside the managed heap; growth never invokes GC.
  if _has_label(bb.labels, "gc_mark_stack_base") == false then
    bb = d.bss_reserve(bb, "gc_mark_stack_base", 8, 8)
  end if

  state.data = db
  state.bss = bb
  return state
end function

/// Emit emit heap init in the managed-memory runtime.
/// @param state Value supplied for `state`.
/// @param heap_size Value supplied for `heap_size`.
function emit_heap_init(state, heap_size)
  state = ensure_gc_data(state)

  reserve_bytes = _heap_cfg_get_int(state, "reserve_bytes", HEAP_RESERVE_DEFAULT)
  commit_bytes = _heap_cfg_get_int(state, "commit_bytes", HEAP_COMMIT_DEFAULT)
  shrink_min_bytes = _heap_cfg_get_int(state, "shrink_min_bytes", 0)
  if shrink_min_bytes <= 0 then
    shrink_min_bytes = _heap_cfg_get_int(state, "heap_shrink_min_bytes", commit_bytes)
  end if

  if _heap_cfg_has_any(state) == false and typeof(heap_size) == "int" and heap_size > 0 and heap_size != HEAP_SIZE_DEFAULT then
    reserve_bytes = heap_size
    commit_bytes = heap_size
    shrink_min_bytes = commit_bytes
  end if

  if typeof(reserve_bytes) != "int" or reserve_bytes <= 0 then
    reserve_bytes = toNumber("4294967296")
    if typeof(reserve_bytes) != "int" or reserve_bytes <= 0 then
      reserve_bytes = HEAP_SIZE_DEFAULT
    end if
  end if
  if typeof(commit_bytes) != "int" or commit_bytes <= 0 then
    commit_bytes = HEAP_COMMIT_DEFAULT
  end if
  if typeof(shrink_min_bytes) != "int" or shrink_min_bytes <= 0 then
    shrink_min_bytes = commit_bytes
  end if
  reserve_bytes = t.align_up(reserve_bytes, MEM_RESERVE_GRANULARITY)
  commit_bytes = t.align_up(commit_bytes, _heap_page_size(state))
  shrink_min_bytes = t.align_up(shrink_min_bytes, _heap_page_size(state))
  if commit_bytes > reserve_bytes then commit_bytes = reserve_bytes end if
  if shrink_min_bytes > commit_bytes then shrink_min_bytes = commit_bytes end if

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ok_res = "heap_res_ok_" + lid
  l_ok_com = "heap_com_ok_" + lid

  // reserve: base = VirtualAlloc(NULL, reserve, MEM_RESERVE, PAGE_READWRITE)
  state.asm = a.xor_ecx_ecx(state.asm)
  state.asm = a.mov_rax_imm64(state.asm, reserve_bytes)
  state.asm = a.mov_rdx_rax(state.asm)
  state.asm = a.mov_r8d_imm32(state.asm, 0x2000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_ok_res)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, l_ok_res)

  state.asm = a.mov_rip_qword_rax(state.asm, "heap_base")
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_ptr")

  // commit: VirtualAlloc(base, commit, MEM_COMMIT, PAGE_READWRITE)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, commit_bytes)
  state.asm = a.mov_rdx_rax(state.asm)
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_ok_com)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, l_ok_com)

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_ptr")

  // heap_end = base + commit
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, commit_bytes)
  state.asm = a.add_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rip_qword_rdx(state.asm, "heap_end")

  // heap_min_end = base + shrink_min_bytes
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, shrink_min_bytes)
  state.asm = a.add_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rip_qword_rdx(state.asm, "heap_min_end")

  // heap_reserve_end = base + reserve
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, reserve_bytes)
  state.asm = a.add_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rip_qword_rdx(state.asm, "heap_reserve_end")

  state.asm = a.mov_rax_imm64(state.asm, commit_bytes)
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_commit_bytes")
  state.asm = a.mov_rax_imm64(state.asm, reserve_bytes)
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_reserve_bytes")

  bitmap_reserve_bytes = _mark_bitmap_bytes_for_heap_bytes(reserve_bytes)
  bitmap_commit_bytes = _mark_bitmap_bytes_for_heap_bytes(commit_bytes)
  bitmap_reserve_bytes = t.align_up(bitmap_reserve_bytes, MEM_RESERVE_GRANULARITY)
  bitmap_commit_bytes = t.align_up(bitmap_commit_bytes, _heap_page_size(state))

  // Reserve the GC mark bitmap alongside the heap.
  state.asm = a.xor_ecx_ecx(state.asm)
  state.asm = a.mov_rax_imm64(state.asm, bitmap_reserve_bytes)
  state.asm = a.mov_rdx_rax(state.asm)
  state.asm = a.mov_r8d_imm32(state.asm, 0x2000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  lbl_ok_bm_res = "heap_bm_res_ok_" + state.label_id
  state.label_id = state.label_id + 1
  state.asm = a.jcc(state.asm, "ne", lbl_ok_bm_res)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, lbl_ok_bm_res)

  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_bits_base")

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_base")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, bitmap_commit_bytes)
  state.asm = a.mov_rdx_rax(state.asm)
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  lbl_ok_bm_com = "heap_bm_com_ok_" + state.label_id
  state.label_id = state.label_id + 1
  state.asm = a.jcc(state.asm, "ne", lbl_ok_bm_com)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, lbl_ok_bm_com)

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_base")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, bitmap_commit_bytes)
  state.asm = a.add_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rip_qword_rdx(state.asm, "gc_mark_bits_end")

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_base")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, bitmap_reserve_bytes)
  state.asm = a.add_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rip_qword_rdx(state.asm, "gc_mark_bits_reserve_end")
  // Reserve the existing maximum but initially commit only 64 KiB.
  state.asm = a.xor_ecx_ecx(state.asm)
  state.asm = a.mov_rax_imm64(state.asm, GC_MARK_STACK_QWORDS * 8)
  state.asm = a.mov_rdx_rax(state.asm)
  state.asm = a.mov_r8d_imm32(state.asm, 0x2000)
  state.asm = a.mov_r9d_imm32(state.asm, 4)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "gc_stack_reserve_ok")
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, "gc_stack_reserve_ok")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_stack_base")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_rax_imm64(state.asm, 65536)
  state.asm = a.mov_rdx_rax(state.asm)
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 4)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "gc_stack_commit_ok")
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mark(state.asm, "gc_stack_commit_ok")
  state.asm = a.mov_rax_imm64(state.asm, 8192)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_capacity")

  return state
end function

/// Emit emit gc init globals in the managed-memory runtime.
/// @param state Value supplied for `state`.
/// @param disable_periodic Value supplied for `disable_periodic`.
function emit_gc_init_globals(state, disable_periodic)
  state = ensure_gc_data(state)

  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_roots_head")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_head")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_top")

  if disable_periodic then
    state.asm = a.mov_rax_imm64(state.asm, 0)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_since")
    state = _emit_mov_rax_i64_max(state)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_limit")
    state.asm = a.mov_rax_imm64(state.asm, 0)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_since")
    state = _emit_mov_rax_i64_max(state)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_limit")
  end if

  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  for i = 0 to 7
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tmp" + i)
  end for

  return state
end function

/// Emit emit gc clear root slots in the managed-memory runtime.
/// @param state Value supplied for `state`.
/// @param root_base Value supplied for `root_base`.
/// @param root_top Value supplied for `root_top`.
function emit_gc_clear_root_slots(state, root_base, root_top)
  root_count = (root_top - root_base) / 8
  if root_count <= 0 then return state end if

  // Avoid the register-save/counting loop for tiny leaf frames.
  if root_count <= 4 then
    for i = 0 to root_count - 1
      state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", root_base + i * 8, t.enc_void(), true)
    end for
    return state
  end if

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "gcclr_loop_" + lid

  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x00, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x08, "rdx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x10, "r8")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x18, "r9")
  state.asm = a.mov_r64_r64(state.asm, "r11", "r10")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.lea_r64_membase_disp(state.asm, "r10", "rsp", root_base)
  state.asm = a.mov_r32_imm32(state.asm, "ecx", root_count)
  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.mov_membase_disp_r64(state.asm, "r10", 0, "rax")
  state.asm = a.add_r64_imm(state.asm, "r10", 8)
  state.asm = a.dec_r32(state.asm, "ecx")
  state.asm = a.jcc(state.asm, "ne", l_loop)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x00)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x08)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rsp", 0x10)
  state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", 0x18)
  state.asm = a.mov_r64_r64(state.asm, "r10", "r11")
  return state
end function

/// Retire handoff roots only after live values have precise published roots.
/// @param state Code-generation state.
function emit_gc_release_handoffs(state)
  if state.native_threads_possible == false then return state end if
  // Only call at compiler-known publication boundaries. Allocation
  // helpers may still need these roots while constructing an object.
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 88, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 96, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 104, t.enc_void(), true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", 112, t.enc_void(), true)
  return state
end function

/// Isolate hot runtime entries/loops on a 32-byte instruction-fetch boundary.
/// The object-tail base makes padding identical to monolithic codegen.
/// @param state Code-generation state including the canonical text offset.
function emit_runtime_alignment(state)
  stream_pos = a.pos(state.asm) + _heap_cfg_get_int(state, "cg_object_text_base", 0)
  while (stream_pos & 31) != 0
    state.asm = a.nop(state.asm)
    stream_pos += 1
  end while
  return state
end function

/// Emit emit gc push root frame in the managed-memory runtime.
/// @param state Value supplied for `state`.
/// @param root_rec_off Value supplied for `root_rec_off`.
/// @param root_base Value supplied for `root_base`.
/// @param root_top Value supplied for `root_top`.
function emit_gc_push_root_frame(state, root_rec_off, root_base, root_top)
  state = ensure_gc_data(state)
  root_count = (root_top - root_base) >> 3
  threaded_roots = state.native_threads_possible
  if threaded_roots then state.asm = a.mov_r11_gs_qword_28(state.asm) end if

  if threaded_roots then
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 48)
  else
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_roots_head")
  end if
  state.asm = a.mov_rsp_disp32_rax(state.asm, root_rec_off + 0)

  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rsp", root_base)
  state.asm = a.mov_rsp_disp32_rax(state.asm, root_rec_off + 8)

  state.asm = a.mov_rax_imm64(state.asm, root_count)
  state.asm = a.mov_rsp_disp32_rax(state.asm, root_rec_off + 16)

  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rsp", root_rec_off)
  if threaded_roots then
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 48, "rax")
  else
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_roots_head")
  end if
  return state
end function

/// Emit emit gc pop root frame in the managed-memory runtime.
/// @param state Value supplied for `state`.
/// @param root_rec_off Value supplied for `root_rec_off`.
function emit_gc_pop_root_frame(state, root_rec_off)
  state = ensure_gc_data(state)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", root_rec_off + 0)
  if state.native_threads_possible then
    state.asm = a.mov_r11_gs_qword_28(state.asm)
    state.asm = a.mov_membase_disp_r64(state.asm, "r11", 48, "rdx")
  else
    state.asm = a.mov_rip_qword_rdx(state.asm, "gc_roots_head")
  end if
  return state
end function

/// Emit the shared-heap allocator, including the TLAB fast path and synchronized refill/GC fallback. Every successful return owns exactly one initialized block.
/// @param state Value supplied for `state`.
function emit_alloc_function(state)
  state = ensure_gc_data(state)

  rb = state.rdata
  rb = _ensure_rdata_str(rb, "oom_hdr", "ERROR: out of memory (MiniLang heap exhausted)\n")
  rb = _ensure_rdata_str(rb, "oom_requested", "requested=")
  rb = _ensure_rdata_str(rb, "oom_reserved", "reserved=")
  rb = _ensure_rdata_str(rb, "oom_committed", "committed=")
  rb = _ensure_rdata_str(rb, "oom_used", "used=")
  rb = _ensure_rdata_str(rb, "oom_nl", "\n")
  state.rdata = rb
  oom_hdr_len = d.rdata_label_length(rb, "oom_hdr")
  oom_requested_len = d.rdata_label_length(rb, "oom_requested")
  oom_reserved_len = d.rdata_label_length(rb, "oom_reserved")
  oom_committed_len = d.rdata_label_length(rb, "oom_committed")
  oom_used_len = d.rdata_label_length(rb, "oom_used")
  oom_nl_len = d.rdata_label_length(rb, "oom_nl")

  // Public TLAB wrapper. The owned remainder is always a valid free block, so
  // the cooperative collector can linearly parse the heap at every safepoint.
  threaded_heap = state.native_threads_possible
  periodic_collector = "fn_gc_collect"
  if _heap_cfg_get_bool(state, "gc_concurrent", false) then
    periodic_collector = "fn_gc_concurrent_request"
    state.used_helpers = _append_unique(state.used_helpers, periodic_collector)
    state = cgc.ensure_data(state)
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_free_take")
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_free_push")
  end if
  state.asm = a.mark(state.asm, "fn_alloc")
  if _uses_gc_stats(state) then
    // Public requests include bump/TLAB hits but exclude internal refills.
    state.asm = a.lea_r64_membase_disp(state.asm, "r10", "rcx", 15)
    state.asm = a.and_r64_imm(state.asm, "r10", -8)
    state.asm = a.lea_rax_rip(state.asm, "gc_object_requests")
    if threaded_heap then
      state.asm = a.emit(state.asm, fromHex("f048ff00"))
    else
      state.asm = a.emit(state.asm, fromHex("48ff00"))
    end if
    state.asm = a.lea_rax_rip(state.asm, "gc_object_requested_bytes")
    if threaded_heap then
      state.asm = a.emit(state.asm, fromHex("f04c0110"))
    else
      state.asm = a.emit(state.asm, fromHex("4c0110"))
    end if
  end if
  // Single-threaded targets do not initialize MiniLang's GS context slot.
  // Avoid interpreting Windows' arbitrary TEB user pointer as a TLAB context.
  if threaded_heap == false then
    // Unfragmented single-thread bump path; fallback retains the full checks.
    state.asm = a.cmp_r64_imm(state.asm, "rcx", 248)
    state.asm = a.jcc(state.asm, "a", "alloc_single_slow")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_head")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", "alloc_single_slow")
    state.asm = a.lea_r64_membase_disp(state.asm, "r11", "rcx", 15)
    state.asm = a.and_r64_imm(state.asm, "r11", -8)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_bytes_since")
    state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
    state.asm = a.add_r64_r64(state.asm, "r8", "r11")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_bytes_limit")
    state.asm = a.cmp_r64_r64(state.asm, "r8", "rax")
    state.asm = a.jcc(state.asm, "ae", "alloc_single_slow")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_young_bytes_since")
    state.asm = a.mov_r64_r64(state.asm, "r9", "rax")
    state.asm = a.add_r64_r64(state.asm, "r9", "r11")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_young_bytes_limit")
    state.asm = a.cmp_r64_r64(state.asm, "r9", "rax")
    state.asm = a.jcc(state.asm, "ae", "alloc_single_slow")
    state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.add_r64_r64(state.asm, "r10", "r11")
    state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
    state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
    state.asm = a.jcc(state.asm, "a", "alloc_single_slow")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_since")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_since")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_rip_qword_rax(state.asm, "heap_ptr")
    state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "r11")
    state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rdx", 8)
    state.asm = a.ret(state.asm)
    state.asm = a.mark(state.asm, "alloc_single_slow")
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.jmp(state.asm, "alloc_slow_internal")
  end if
  lid_tlab = state.label_id
  state.label_id = state.label_id + 1
  l_tlab_refill = "tlab_refill_" + lid_tlab
  l_tlab_consume = "tlab_consume_" + lid_tlab
  l_tlab_return = "tlab_return_" + lid_tlab
  l_tlab_refill_consume = "tlab_refill_consume_" + lid_tlab
  l_tlab_refill_return = "tlab_refill_return_" + lid_tlab
  l_alloc_direct = "alloc_direct_slow_" + lid_tlab

  state.asm = a.mov_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.add_r64_imm(state.asm, "r10", c.GC_HEADER_SIZE + 7)
  state.asm = a.and_r64_imm(state.asm, "r10", -8)
  state.asm = a.cmp_r64_imm(state.asm, "r10", TLAB_MAX_OBJECT_SIZE)
  state.asm = a.jcc(state.asm, "a", l_alloc_direct)

  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "e", l_alloc_direct)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", THREAD_TLAB_CURSOR_OFFSET)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_tlab_refill)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "r11", THREAD_TLAB_END_OFFSET)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.jcc(state.asm, "ae", l_tlab_refill)

  state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
  state.asm = a.sub_r64_r64(state.asm, "r8", "rax")
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r10")
  state.asm = a.jcc(state.asm, "b", l_tlab_refill)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r8")
  state.asm = a.sub_r64_r64(state.asm, "rcx", "r10")
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "e", l_tlab_consume)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", ALLOC_MIN_SPLIT)
  state.asm = a.jcc(state.asm, "b", l_tlab_consume)

  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.add_r64_r64(state.asm, "rdx", "r10")
  state.asm = a.or_r64_imm(state.asm, "rcx", c.GC_BLOCK_FREE_BIT)
  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", 0, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, "rdx")
  state.asm = a.jmp(state.asm, l_tlab_return)

  state.asm = a.mark(state.asm, l_tlab_consume)
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", 0, "r8")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, "rdx")

  state.asm = a.mark(state.asm, l_tlab_return)
  state.asm = a.add_rax_imm8(state.asm, c.GC_HEADER_SIZE)
  state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HANDOFF_CURSOR_OFFSET)
  state.asm = a.and_r64_imm(state.asm, "r10", 3)
  state.asm = a.mov_mem_bis_r64(state.asm, "r11", "r10", 8, THREAD_HANDOFF_ROOT_BASE_OFFSET, "rax")
  state.asm = a.inc_r32(state.asm, "r10d")
  state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HANDOFF_CURSOR_OFFSET, "r10d")
  state.asm = a.ret(state.asm)

  // Refill via one centrally accounted 64-KiB block, then partition its first
  // object and leave the rest as the next private free tail.
  state.asm = a.mark(state.asm, l_tlab_refill)
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "r10")
  state.asm = a.call(state.asm, "tlab_retire_internal")
  state.asm = a.mov_rcx_imm32(state.asm, TLAB_SIZE - c.GC_HEADER_SIZE)
  state.asm = a.mov_r32_imm32(state.asm, "edx", 1)
  state.asm = a.call(state.asm, "alloc_slow_internal")
  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "rax", 0 - c.GC_HEADER_SIZE)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x20)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rdx", 0)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_TLAB_START_OFFSET, "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
  state.asm = a.add_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_TLAB_END_OFFSET, "r8")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.sub_r64_r64(state.asm, "r9", "r10")
  state.asm = a.cmp_r64_imm(state.asm, "r9", ALLOC_MIN_SPLIT)
  state.asm = a.jcc(state.asm, "b", l_tlab_refill_consume)
  state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
  state.asm = a.add_r64_r64(state.asm, "r8", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r9")
  state.asm = a.or_r64_imm(state.asm, "rcx", c.GC_BLOCK_FREE_BIT)
  state.asm = a.mov_membase_disp_r64(state.asm, "r8", 0, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, "r8")
  state.asm = a.jmp(state.asm, l_tlab_refill_return)

  state.asm = a.mark(state.asm, l_tlab_refill_consume)
  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, "r8")
  state.asm = a.mark(state.asm, l_tlab_refill_return)
  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rdx", c.GC_HEADER_SIZE)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_alloc_direct)
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.jmp(state.asm, "alloc_slow_internal")

  // Return the current private tail to the central free list. A collection
  // that wins while heap_enter parks us clears the cursor and rebuilds the
  // list itself, so the locked recheck prevents duplicate insertion.
  state.asm = a.mark(state.asm, "tlab_retire_internal")
  if threaded_heap == false then
    state.asm = a.ret(state.asm)
  end if
  lid_retire = state.label_id
  state.label_id = state.label_id + 1
  l_retire_clear = "tlab_retire_clear_" + lid_retire
  l_retire_locked_empty = "tlab_retire_locked_empty_" + lid_retire
  l_retire_link = "tlab_retire_link_" + lid_retire
  l_retire_publish = "tlab_retire_publish_" + lid_retire
  l_retire_done = "tlab_retire_done_" + lid_retire
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "e", l_retire_done)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "r11", THREAD_TLAB_CURSOR_OFFSET)
  state.asm = a.mov_r64_membase_disp(state.asm, "r9", "r11", THREAD_TLAB_END_OFFSET)
  state.asm = a.test_r64_r64(state.asm, "r8", "r8")
  state.asm = a.jcc(state.asm, "e", l_retire_clear)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "ae", l_retire_clear)
  if threaded_heap then state.asm = a.call(state.asm, "fn_heap_enter") end if
  state.asm = a.mov_r11_gs_qword_28(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "r11", THREAD_TLAB_CURSOR_OFFSET)
  state.asm = a.mov_r64_membase_disp(state.asm, "r9", "r11", THREAD_TLAB_END_OFFSET)
  state.asm = a.test_r64_r64(state.asm, "r8", "r8")
  state.asm = a.jcc(state.asm, "e", l_retire_locked_empty)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "r9")
  state.asm = a.jcc(state.asm, "ae", l_retire_locked_empty)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_START_OFFSET, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_END_OFFSET, 0, true)
  state.asm = a.mov_r64_r64(state.asm, "r10", "r9")
  state.asm = a.sub_r64_r64(state.asm, "r10", "r8")
  // Account for explicitly retired private tails.
  if _uses_gc_stats(state) then
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tlab_retired_bytes")
    state.asm = a.add_r64_r64(state.asm, "rax", "r10")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tlab_retired_bytes")
  end if
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_miss_size")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_size")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_head")
  if _heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.or_r64_imm(state.asm, "r10", c.GC_BLOCK_FREE_BIT)
    state.asm = a.mov_membase_disp_r64(state.asm, "r8", 0, "r10")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
    state.asm = a.call(state.asm, "fn_gc_free_push")
    state.asm = a.jmp(state.asm, l_retire_publish + "_done")
  end if
  // A central TLAB refill splits its 64-KiB range from the front of a free
  // block and links the right remainder at the list head. If no intervening
  // central allocation changed that head, retire the private tail directly
  // into the remainder. This prevents adjacent sub-TLAB fragments from
  // accumulating until the next full sweep.
  state.asm = a.cmp_r64_r64(state.asm, "r9", "rax")
  state.asm = a.jcc(state.asm, "ne", l_retire_link)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rax", 0)
  state.asm = a.test_r64_imm32(state.asm, "rcx", c.GC_BLOCK_FREE_BIT)
  state.asm = a.jcc(state.asm, "e", l_retire_link)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", c.GC_OFF_NEXT_FREE)
  state.asm = a.jmp(state.asm, l_retire_publish)

  state.asm = a.mark(state.asm, l_retire_link)
  state.asm = a.mark(state.asm, l_retire_publish)
  state.asm = a.or_r64_imm(state.asm, "r10", c.GC_BLOCK_FREE_BIT)
  state.asm = a.mov_membase_disp_r64(state.asm, "r8", 0, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "r8", c.GC_OFF_NEXT_FREE, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_head")
  state.asm = a.mark(state.asm, l_retire_publish + "_done")
  if threaded_heap then state.asm = a.call(state.asm, "fn_heap_leave") end if
  state.asm = a.jmp(state.asm, l_retire_done)

  state.asm = a.mark(state.asm, l_retire_locked_empty)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_START_OFFSET, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_END_OFFSET, 0, true)
  if threaded_heap then state.asm = a.call(state.asm, "fn_heap_leave") end if
  state.asm = a.jmp(state.asm, l_retire_done)

  state.asm = a.mark(state.asm, l_retire_clear)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_START_OFFSET, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_CURSOR_OFFSET, 0, true)
  state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_TLAB_END_OFFSET, 0, true)
  state.asm = a.mark(state.asm, l_retire_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)

  // Central free-list/bump/grow/GC path. RDX=1 identifies a TLAB batch so the
  // young-pressure counter is charged once per refill instead of per object.
  state.asm = a.mark(state.asm, "alloc_slow_internal")

  state.asm = a.sub_rsp_imm8(state.asm, 0x58)

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x48, "rdx")
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
    if _heap_cfg_get_bool(state, "gc_lock_profile", false) then
      // RDX=1 reserves a TLAB batch; RDX=0 is a direct allocation.
      lid_profile = state.label_id
      state.label_id = state.label_id + 1
      l_profile_direct = "alloc_profile_direct_" + lid_profile
      l_profile_ready = "alloc_profile_ready_" + lid_profile
      state.asm = a.mov_r11_gs_qword_28(state.asm)
      state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
      state.asm = a.jcc(state.asm, "e", l_profile_direct)
      state.asm = a.mov_r32_imm32(state.asm, "r10d", 1)
      state.asm = a.jmp(state.asm, l_profile_ready)
      state.asm = a.mark(state.asm, l_profile_direct)
      state.asm = a.mov_r32_imm32(state.asm, "r10d", 2)
      state.asm = a.mark(state.asm, l_profile_ready)
      state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HEAP_PROFILE_KIND_OFFSET, "r10d")
    end if
    state.asm = a.call(state.asm, "fn_heap_enter")
    if _heap_cfg_get_bool(state, "gc_lock_profile", false) then
      state.asm = a.mov_r11_gs_qword_28(state.asm)
      state.asm = a.mov_membase_disp_imm32(state.asm, "r11", THREAD_HEAP_PROFILE_KIND_OFFSET, 0, false)
    end if
  end if

  lid_fix = state.label_id
  state.label_id = state.label_id + 1
  l_fix_ok = "alloc_heap_ok_" + lid_fix
  l_fix_do = "alloc_heap_fix_" + lid_fix
  l_fix_done = "alloc_heap_fix_done_" + lid_fix
  l_fix_res_ok = "alloc_heap_fix_res_ok_" + lid_fix
  l_fix_end_ok = "alloc_heap_fix_end_ok_" + lid_fix
  l_fix_ptr_ok = "alloc_heap_fix_ptr_ok_" + lid_fix
  l_fix_commit_nonzero = "alloc_heap_fix_commit_nonzero_" + lid_fix
  l_fix_commit_default = "alloc_heap_fix_commit_default_" + lid_fix
  l_fix_commit_ok = "alloc_heap_fix_commit_ok_" + lid_fix
  l_fix_ptr_ge_base = "alloc_heap_fix_ptr_ge_base_" + lid_fix
  l_fix_ptr_le_end = "alloc_heap_fix_ptr_le_end_" + lid_fix

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_reserve_end")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  state.asm = a.cmp_r64_r64(state.asm, "r11", "r10")
  state.asm = a.jcc(state.asm, "a", l_fix_res_ok)
  state.asm = a.jmp(state.asm, l_fix_do)
  state.asm = a.mark(state.asm, l_fix_res_ok)

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r10")
  state.asm = a.jcc(state.asm, "ae", l_fix_end_ok)
  state.asm = a.jmp(state.asm, l_fix_do)
  state.asm = a.mark(state.asm, l_fix_end_ok)

  state.asm = a.cmp_r64_r64(state.asm, "rax", "r11")
  state.asm = a.jcc(state.asm, "be", l_fix_ptr_ok)
  state.asm = a.jmp(state.asm, l_fix_do)

  state.asm = a.mark(state.asm, l_fix_ptr_ok)
  state.asm = a.mov_rdx_rip_qword(state.asm, "heap_ptr")
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "r10")
  state.asm = a.jcc(state.asm, "ae", l_fix_ok)
  state.asm = a.jmp(state.asm, l_fix_do)

  state.asm = a.mark(state.asm, l_fix_ok)
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "be", l_fix_done)

  state.asm = a.mark(state.asm, l_fix_do)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_reserve_bytes")
  state.asm = a.add_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_reserve_end")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "r10")

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_commit_bytes")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "nz", l_fix_commit_nonzero)
  state.asm = a.jmp(state.asm, l_fix_commit_default)
  state.asm = a.mark(state.asm, l_fix_commit_nonzero)

  state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.jcc(state.asm, "be", l_fix_commit_ok)

  state.asm = a.mark(state.asm, l_fix_commit_default)
  state.asm = a.mov_rax_imm64(state.asm, HEAP_COMMIT_DEFAULT)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.jcc(state.asm, "be", l_fix_commit_ok)
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")

  state.asm = a.mark(state.asm, l_fix_commit_ok)
  state.asm = a.add_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_end")

  state.asm = a.mov_rdx_rip_qword(state.asm, "heap_ptr")
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "r10")
  state.asm = a.jcc(state.asm, "ae", l_fix_ptr_ge_base)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r10")
  state.asm = a.mark(state.asm, l_fix_ptr_ge_base)
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "be", l_fix_ptr_le_end)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mark(state.asm, l_fix_ptr_le_end)
  state.asm = a.mov_rip_qword_rdx(state.asm, "heap_ptr")

  state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "r10")
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_fix_done)
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mark(state.asm, l_fix_done)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x38)
  state.asm = a.add_rcx_imm8(state.asm, c.GC_HEADER_SIZE)
  state.asm = a.add_rcx_imm8(state.asm, 7)
  state.asm = a.and_r64_imm(state.asm, "rcx", -8)

  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x20)
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x30)
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x40)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_retry = "alloc_retry_" + lid
  l_periodic_done = "alloc_periodic_done_" + lid
  l_young_skip = "alloc_young_skip_" + lid
  l_young_account = "alloc_young_account_" + lid
  l_try_free = "alloc_try_free_" + lid
  l_free_loop = "alloc_free_loop_" + lid
  l_free_advance = "alloc_free_adv_" + lid
  l_free_found = "alloc_free_found_" + lid
  l_free_head = "alloc_free_head_" + lid
  l_free_unlinked = "alloc_free_unlinked_" + lid
  l_free_nosplit = "alloc_free_nosplit_" + lid
  l_bump = "alloc_bump_" + lid
  l_grow = "alloc_grow_" + lid
  l_ok = "alloc_ok_" + lid
  l_oom = "alloc_oom_" + lid
  l_free_return = "alloc_free_return_" + lid

  // Count each central request once, including prepaid batches, not retries.
  if _uses_gc_stats(state) then
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_central_requests")
    state.asm = a.add_rax_imm8(state.asm, 1)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_central_requests")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_central_bytes")
    state.asm = a.add_r64_r64(state.asm, "rax", "rcx")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_central_bytes")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x48)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", l_retry + "_counted")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tlab_refills")
    state.asm = a.add_rax_imm8(state.asm, 1)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_tlab_refills")
    state.asm = a.mark(state.asm, l_retry + "_counted")
  end if
  state.asm = a.mark(state.asm, l_retry)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)

  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x40)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "nz", l_periodic_done)

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_bytes_since")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.add_r64_r64(state.asm, "rdx", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_since")

  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x48)
  state.asm = a.test_r64_r64(state.asm, "r11", "r11")
  state.asm = a.jcc(state.asm, "ne", l_young_account)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", GC_YOUNG_OBJECT_MAX_BYTES)
  state.asm = a.jcc(state.asm, "a", l_young_skip)
  state.asm = a.mark(state.asm, l_young_account)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_young_bytes_since")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_since")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_young_bytes_limit")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "b", l_young_skip)
  state.asm = a.call(state.asm, periodic_collector)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_bytes_since")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mark(state.asm, l_young_skip)

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_bytes_limit")
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "b", l_periodic_done)
  state.asm = a.call(state.asm, periodic_collector)

  state.asm = a.mark(state.asm, l_periodic_done)
  state.asm = a.mov_rax_imm64(state.asm, 1)
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x40)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mark(state.asm, l_try_free)
  if _heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 72)
    state.asm = a.call(state.asm, "fn_gc_free_take")
    state.asm = a.test_r64_r64(state.asm, "r8", "r8")
    state.asm = a.jcc(state.asm, "e", l_bump)
    // Account actual partial-TLAB capacity. Pressure may already have reset.
    state.asm = a.mov_r64_membase_disp(state.asm, "r9", "rsp", 32)
    state.asm = a.sub_r64_r64(state.asm, "r9", "rcx")
    state.asm = a.jcc(state.asm, "e", l_free_unlinked)
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32, "rcx")
    counters = ["gc_bytes_since", "gc_young_bytes_since"]
    if _uses_gc_stats(state) then counters = counters + ["gc_central_bytes"] end if
    for each name in counters
      state.asm = a.mov_rax_rip_qword(state.asm, name)
      state.asm = a.cmp_r64_r64(state.asm, "rax", "r9")
      state.asm = a.jcc(state.asm, "ae", l_try_free + "_adjust_" + name)
      state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
      state.asm = a.mark(state.asm, l_try_free + "_adjust_" + name)
      state.asm = a.sub_r64_r64(state.asm, "rax", "r9")
      state.asm = a.mov_rip_qword_rax(state.asm, name)
    end for
    state.asm = a.jmp(state.asm, l_free_unlinked)
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_miss_size")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_try_free + "_search")
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.jcc(state.asm, "ae", l_bump)
  state.asm = a.mark(state.asm, l_try_free + "_search")

  // Try the head without cursor bookkeeping on the common successful
  // path. Only a failed head probe consults the exact-size prefix cache.
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_head")
  state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x28)
  state.asm = a.mark(state.asm, l_free_loop)
  state.asm = a.test_r64_r64(state.asm, "r8", "r8")
  state.asm = a.jcc(state.asm, "z", l_bump)
  // Measure actual free-list nodes examined.
  if _uses_gc_stats(state) then
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_probes")
    state.asm = a.add_rax_imm8(state.asm, 1)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_probes")
  end if

  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "r8", 0)
  state.asm = a.and_r64_imm(state.asm, "rdx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rcx")
  state.asm = a.jcc(state.asm, "b", l_free_advance)
  state.asm = a.jmp(state.asm, l_free_found)

  state.asm = a.mark(state.asm, l_free_advance)
  // A zero predecessor means this was the initial head probe. A cached
  // predecessor skips only a prefix proven undersized for this exact
  // request. Every request still examines new split blocks at the head.
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x28)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", l_free_advance + "_next")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_search_size")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.jcc(state.asm, "ne", l_free_advance + "_next")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_search_prev")
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x28)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rax", c.GC_OFF_NEXT_FREE)
  state.asm = a.jmp(state.asm, l_free_loop)
  state.asm = a.mark(state.asm, l_free_advance + "_next")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x28)
  state.asm = a.mov_r64_membase_disp(state.asm, "r8", "r8", c.GC_OFF_NEXT_FREE)
  state.asm = a.jmp(state.asm, l_free_loop)

  state.asm = a.mark(state.asm, l_free_found)
  state.asm = a.mov_r64_membase_disp(state.asm, "r9", "r8", c.GC_OFF_NEXT_FREE)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x28)
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "z", l_free_head)
  state.asm = a.mov_membase_disp_r64(state.asm, "r10", c.GC_OFF_NEXT_FREE, "r9")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_size")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_prev")
  state.asm = a.jmp(state.asm, l_free_unlinked)

  state.asm = a.mark(state.asm, l_free_head)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r9")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_head")

  // A head allocation has no skipped prefix. Invalidate any cursor
  // from a different request before this block can be recycled.
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_size")
  state.asm = a.mark(state.asm, l_free_unlinked)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rdx")
  state.asm = a.sub_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.cmp_r64_imm(state.asm, "r11", ALLOC_MIN_SPLIT)
  state.asm = a.jcc(state.asm, "b", l_free_nosplit)

  state.asm = a.mov_r64_r64(state.asm, "rdx", "r8")
  state.asm = a.add_r64_r64(state.asm, "rdx", "rcx")

  state.asm = a.or_r64_imm(state.asm, "r11", c.GC_BLOCK_FREE_BIT)
  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "r11")
  if _heap_cfg_get_bool(state, "gc_concurrent", false) then
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.call(state.asm, "fn_gc_free_push")
    state.asm = a.mov_membase_disp_r64(state.asm, "r8", 0, "rcx")
    state.asm = a.jmp(state.asm, l_free_return)
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_head")
  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", c.GC_OFF_NEXT_FREE, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_head")
  state.asm = a.mov_membase_disp_r64(state.asm, "r8", 0, "rcx")

  state.asm = a.jmp(state.asm, l_free_return)

  state.asm = a.mark(state.asm, l_free_nosplit)
  state.asm = a.mov_membase_disp_r64(state.asm, "r8", 0, "rdx")
  state.asm = a.mark(state.asm, l_free_return)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.add_rax_imm8(state.asm, c.GC_HEADER_SIZE)
  if threaded_heap then
    state.asm = a.mov_r11_gs_qword_28(state.asm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HANDOFF_CURSOR_OFFSET)
    state.asm = a.and_r64_imm(state.asm, "r10", 3)
    state.asm = a.mov_mem_bis_r64(state.asm, "r11", "r10", 8, THREAD_HANDOFF_ROOT_BASE_OFFSET, "rax")
    state.asm = a.inc_r32(state.asm, "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HANDOFF_CURSOR_OFFSET, "r10d")
  end if
  if threaded_heap then state.asm = a.call(state.asm, "fn_heap_leave") end if
  state.asm = a.add_rsp_imm8(state.asm, 0x58)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, l_bump)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_miss_size")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_bump + "_remember")
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.jcc(state.asm, "ae", l_bump + "_remember_done")
  state.asm = a.mark(state.asm, l_bump + "_remember")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_miss_size")
  state.asm = a.mark(state.asm, l_bump + "_remember_done")
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
  state.asm = a.mov_rdx_rax(state.asm)

  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
  state.asm = a.jcc(state.asm, "be", l_ok)

  state.asm = a.mark(state.asm, l_grow)
  // The address space is already reserved. Commit the next growth quantum
  // before forcing a full collection so gc_bytes_limit remains effective for
  // large live graphs that cross committed-heap boundaries.
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
  state.asm = a.call(state.asm, "fn_heap_grow")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "nz", l_retry)

  // At the reserved ceiling, allow one emergency collection before OOM.
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x30)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "nz", l_oom)
  state.asm = a.mov_rax_imm64(state.asm, 1)
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x30)
  state.asm = a.call(state.asm, "fn_gc_collect")
  state.asm = a.jmp(state.asm, l_retry)

  state.asm = a.mark(state.asm, l_oom)
  state.asm = a.mov_rcx_imm32(state.asm, -12)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_GetStdHandle")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_rsp_disp32_rax(state.asm, 0x40)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_hdr")
  state.asm = a.mov_r8d_imm32(state.asm, oom_hdr_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_requested")
  state.asm = a.mov_r8d_imm32(state.asm, oom_requested_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x38)
  state.asm = a.shl_r64_imm8(state.asm, "rax", 3)
  state.asm = a.or_r64_imm(state.asm, "rax", 1)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.call(state.asm, "fn_int_to_dec")
  state.asm = a.mov_r8d_edx(state.asm)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_nl")
  state.asm = a.mov_r8d_imm32(state.asm, oom_nl_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_reserved")
  state.asm = a.mov_r8d_imm32(state.asm, oom_reserved_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.call(state.asm, "fn_heap_bytes_reserved")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.call(state.asm, "fn_int_to_dec")
  state.asm = a.mov_r8d_edx(state.asm)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_nl")
  state.asm = a.mov_r8d_imm32(state.asm, oom_nl_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_committed")
  state.asm = a.mov_r8d_imm32(state.asm, oom_committed_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.call(state.asm, "fn_heap_bytes_committed")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.call(state.asm, "fn_int_to_dec")
  state.asm = a.mov_r8d_edx(state.asm)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_nl")
  state.asm = a.mov_r8d_imm32(state.asm, oom_nl_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_used")
  state.asm = a.mov_r8d_imm32(state.asm, oom_used_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.call(state.asm, "fn_heap_bytes_used")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.call(state.asm, "fn_int_to_dec")
  state.asm = a.mov_r8d_edx(state.asm)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rsp", 0x40)
  state.asm = a.lea_rdx_rip(state.asm, "oom_nl")
  state.asm = a.mov_r8d_imm32(state.asm, oom_nl_len)
  state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x30)
  state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mark(state.asm, l_ok)
  state.asm = a.mov_rax_r10(state.asm)
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_ptr")

  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "rcx")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.add_rax_imm8(state.asm, c.GC_HEADER_SIZE)
  if threaded_heap then
    state.asm = a.mov_r11_gs_qword_28(state.asm)
    state.asm = a.mov_r32_membase_disp(state.asm, "r10d", "r11", THREAD_HANDOFF_CURSOR_OFFSET)
    state.asm = a.and_r64_imm(state.asm, "r10", 3)
    state.asm = a.mov_mem_bis_r64(state.asm, "r11", "r10", 8, THREAD_HANDOFF_ROOT_BASE_OFFSET, "rax")
    state.asm = a.inc_r32(state.asm, "r10d")
    state.asm = a.mov_membase_disp_r32(state.asm, "r11", THREAD_HANDOFF_CURSOR_OFFSET, "r10d")
  end if
  if threaded_heap then state.asm = a.call(state.asm, "fn_heap_leave") end if
  state.asm = a.add_rsp_imm8(state.asm, 0x58)
  state.asm = a.ret(state.asm)
  return state
end function

/// Log the overwritten slot for snapshot-at-the-beginning collection. The
/// register-preserving leaf helper cannot allocate or poll a safepoint.
/// @param state Backend state receiving the optional deletion barrier.
/// @param base Register addressing the object's reference slot.
/// @param displacement Byte offset of the slot relative to base.
function emit_gc_write_barrier(state, base, displacement)
  if _heap_cfg_get_bool(state, "gc_concurrent", false) == false then return state end if
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_satb_record")
  state.asm = a.emit(state.asm, fromHex("9c"))
  state.asm = a.push_reg(state.asm, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", base, displacement)
  state.asm = a.call(state.asm, "fn_gc_satb_record")
  state.asm = a.pop_reg(state.asm, "rax")
  state.asm = a.emit(state.asm, fromHex("9d"))
  return state
end function

/// Preserve an overwritten array reference without disturbing values or FLAGS.
/// @param state Backend state receiving the optional indexed deletion barrier.
/// @param base Register containing the array base address.
/// @param index Register containing the untagged element index.
/// @param displacement Byte offset before the scaled index.
function emit_gc_write_barrier_index(state, base, index, displacement)
  if _heap_cfg_get_bool(state, "gc_concurrent", false) == false then return state end if
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_satb_record")
  state.asm = a.emit(state.asm, fromHex("9c"))
  state.asm = a.push_reg(state.asm, "rax")
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", base, index, 8, displacement)
  state.asm = a.call(state.asm, "fn_gc_satb_record")
  state.asm = a.pop_reg(state.asm, "rax")
  state.asm = a.emit(state.asm, fromHex("9d"))
  return state
end function

/// Preserve every destination reference before copyArray overwrites a range.
/// This helper has no safepoints; a new snapshot cannot begin halfway through
/// the inactive fast path or between logging and the following bulk copy.
/// @param state Backend state receiving the copyArray destination-range barrier.
function emit_gc_write_barrier_range(state)
  if _heap_cfg_get_bool(state, "gc_concurrent", false) == false then return state end if
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_satb_record")
  lid = state.label_id
  state.label_id = state.label_id + 1
  state.asm = a.emit(state.asm, fromHex("9c"))
  state.asm = a.push_reg(state.asm, "rax")
  state.asm = a.push_reg(state.asm, "rcx")
  state.asm = a.push_reg(state.asm, "r9")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_satb_active")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "satb_range_done_" + lid)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.shr_r64_imm8(state.asm, "r9", 3)
  state.asm = a.mark(state.asm, "satb_range_loop_" + lid)
  state.asm = a.test_r64_r64(state.asm, "r9", "r9")
  state.asm = a.jcc(state.asm, "e", "satb_range_done_" + lid)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rcx", 0)
  state.asm = a.call(state.asm, "fn_gc_satb_record")
  state.asm = a.add_r64_imm(state.asm, "rcx", 8)
  state.asm = a.dec_r64(state.asm, "r9")
  state.asm = a.jmp(state.asm, "satb_range_loop_" + lid)
  state.asm = a.mark(state.asm, "satb_range_done_" + lid)
  state.asm = a.pop_reg(state.asm, "r9")
  state.asm = a.pop_reg(state.asm, "rcx")
  state.asm = a.pop_reg(state.asm, "rax")
  state.asm = a.emit(state.asm, fromHex("9d"))
  return state
end function

/// Start a timed world-stop handshake with the heap monitor already held.
/// @param state Backend state receiving timer and world-stop calls.
function emit_gc_concurrent_pause_begin(state)
  state.asm = a.lea_r64_rip(state.asm, "rcx", "gc_concurrent_pause_start")
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceCounter")
  state.asm = a.call_rax(state.asm)
  state.asm = a.call(state.asm, "fn_gc_world_stop")
  return state
end function

/// Record pause ticks, resume managed threads and release the heap monitor.
/// @param state Backend state receiving accounting and world-resume calls.
function emit_gc_concurrent_pause_end(state)
  lid = state.label_id
  state.label_id = state.label_id + 1
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceCounter")
  state.asm = a.call_rax(state.asm)
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rsp", 0x20)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_pause_start")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_pause_ticks")
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_pause_ticks")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_pause_max")
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "be", "gc_pause_max_done_" + lid)
  state.asm = a.mov_rip_qword_rdx(state.asm, "gc_concurrent_pause_max")
  state.asm = a.mark(state.asm, "gc_pause_max_done_" + lid)
  state.asm = a.call(state.asm, "fn_gc_world_resume")
  state.asm = a.call(state.asm, "fn_heap_leave")
  return state
end function

/// Branch for a snapshot-free address, clobbering only RAX/R8/R9 and flags.
/// @param state Backend state receiving the exclusion check.
/// @param pointer Register containing an in-heap address below the frozen frontier.
/// @param target Label selected when the address belongs to a reusable range.
function emit_gc_reuse_test(state, pointer, target)
  done = "gc_reuse_test_" + state.label_id
  state.label_id = state.label_id + 1
  // The minimum also disables all bitmap reads on metadata OOM.
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_reuse_min")
  state.asm = a.cmp_r64_r64(state.asm, pointer, "rax")
  state.asm = a.jcc(state.asm, "b", done)
  state.asm = a.mov_r64_r64(state.asm, "r8", pointer)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.sub_r64_r64(state.asm, "r8", "rax")
  state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_reuse_bits")
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rax", "r9", 8, 0)
  state.asm = a.bt_r64_r64(state.asm, "rax", "r8")
  state.asm = a.jcc(state.asm, "b", target)
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Emit the collector, tracing only the frozen snapshot in concurrent mode.
/// @param state Backend state receiving the GC runtime.
function emit_gc_collect_function(state)
  state = ensure_gc_data(state)
  if typeof(state.rdata) == "struct" then
    state.rdata = _ensure_rdata_str(state.rdata, "gc_ms_overflow", "ERROR: GC mark stack overflow\n")
  end if
  threaded_gc = state.native_threads_possible
  concurrent_gc = _heap_cfg_get_bool(state, "gc_concurrent", false)
  measure_pause = _uses_gc_stats(state) and not concurrent_gc and (state.target == "linux-x64" or state.target == "windows-x64")
  if measure_pause and not state.is_elf_target then
    for each item in state.imports
      if item.key == "kernel32.dll" then
        item.values = _append_unique(item.values, "QueryPerformanceCounter")
        item.values = _append_unique(item.values, "QueryPerformanceFrequency")
      end if
    end for
  end if
  collector_label = "fn_gc_collect"
  sweep_frontier_label = "heap_ptr"
  free_head_label = "gc_free_head"
  if concurrent_gc then
    collector_label = "fn_gc_concurrent_cycle"
    sweep_frontier_label = "gc_concurrent_frontier"
    free_head_label = "gc_concurrent_free_head"
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_satb_pop")
  end if
  shrink_enabled = _heap_cfg_get_bool(state, "shrink_enabled", false)
  shrink_threshold = _heap_cfg_get_int(state, "shrink_threshold_bytes", 0)
  // Match Python's `configured_value or 4 MiB` semantics. A missing entry is
  // represented as integer zero by the compact self-hosted config reader.
  if shrink_threshold <= 0 then shrink_threshold = 4 << 20 end if
  if threaded_gc then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_world_stop")
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_world_resume")
  end if
  state.asm = a.mark(state.asm, collector_label)

  // Preserve non-volatile regs used by collector.
  state.asm = a.push_rbx(state.asm)
  state.asm = a.push_rbp(state.asm)
  state.asm = a.push_reg(state.asm, "rsi")
  state.asm = a.push_r12(state.asm)
  state.asm = a.push_r13(state.asm)
  state.asm = a.push_r14(state.asm)
  state.asm = a.push_r15(state.asm)
  state.asm = a.push_reg(state.asm, "rdi")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  if threaded_gc then
    state.asm = a.call(state.asm, "fn_heap_enter")
    if concurrent_gc then
      // The central free list and frontier are frozen by the heap monitor.
      // Private TLAB allocations may continue while this immutable exclusion
      // snapshot is prepared.
      state = emit_gc_lock_profile_begin(state, "gc_lock_profile_snapshot_start")
      state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_frontier")
      state.used_helpers = state.used_helpers + ["fn_gc_reuse_snapshot", "fn_gc_reuse_end", "fn_gc_reuse_publish"]
      state.asm = a.call(state.asm, "fn_gc_reuse_snapshot")
      state = emit_gc_lock_profile_finish(state, "gc_lock_profile_snapshot_start", 2)
      // Only this collector reads or writes the mark bitmap. Clear its used
      // prefix before asking mutators to park; existing private TLAB
      // allocations may continue under this monitor.
      state = emit_gc_lock_profile_begin(state, "gc_lock_profile_bitmap_start")
      state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
      state.asm = a.mov_r64_r64(state.asm, "rbp", "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_base")
      state.asm = a.mov_r64_r64(state.asm, "rdi", "rax")
      state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
      state.asm = a.sub_r64_r64(state.asm, "rax", "rbp")
      state.asm = a.add_r64_imm(state.asm, "rax", 63)
      state.asm = a.shr_r64_imm8(state.asm, "rax", 6)
      state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
      state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
      state.asm = a.rep_stosb(state.asm)
      state = emit_gc_lock_profile_finish(state, "gc_lock_profile_bitmap_start", 3)
      state = emit_gc_concurrent_pause_begin(state)
    else
      state.asm = a.call(state.asm, "fn_gc_world_stop")
    end if
  end if
  if measure_pause then
    state = emit_gc_pause_clock(state, "gc_pause_begin_clock")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_pause_started")
  end if

  lid = state.label_id
  state.label_id = state.label_id + 1
  L_MARK_VALUE = "gc_mark_value_" + lid
  L_MARK_VALUE_RET = "gc_mark_value_ret_" + lid
  L_BODY = "gc_body_" + lid
  L_MARK_LOOP = "gc_mark_loop_" + lid
  L_MARK_DONE = "gc_mark_done_" + lid
  L_SCAN_ARRAY = "gc_scan_array_" + lid
  L_SCAN_ARRAY_LOOP = "gc_scan_array_loop_" + lid
  L_SCAN_ARRAY_DONE = "gc_scan_array_done_" + lid
  L_SCAN_STRUCT = "gc_scan_struct_" + lid
  L_SCAN_STRUCT_LOOP = "gc_scan_struct_loop_" + lid
  L_SCAN_STRUCT_DONE = "gc_scan_struct_done_" + lid
  L_SCAN_FUNCTION = "gc_scan_function_" + lid
  L_SCAN_ENV = "gc_scan_env_" + lid
  L_SCAN_ENV_LOCAL = "gc_scan_env_local_" + lid
  L_SCAN_ENV_LOOP = "gc_scan_env_loop_" + lid
  L_SCAN_ENV_DONE = "gc_scan_env_done_" + lid
  L_SCAN_BOX = "gc_scan_box_" + lid
  L_MS_OVERFLOW = "gc_mark_stack_overflow_" + lid
  L_ROOT_FRAMES = "gc_root_frames_" + lid
  L_ROOT_FRAME_LOOP = "gc_root_frame_loop_" + lid
  L_ROOT_FRAME_SLOTS = "gc_root_frame_slots_" + lid
  L_ROOT_FRAME_SLOTS_LOOP = "gc_root_frame_slots_loop_" + lid
  L_ROOT_FRAME_NEXT = "gc_root_frame_next_" + lid
  L_CONTEXT_LOOP = "gc_context_loop_" + lid
  L_CONTEXT_NEXT = "gc_context_next_" + lid
  L_SWEEP_LOOP = "gc_sweep_loop_" + lid
  L_SWEEP_LIVE = "gc_sweep_live_" + lid
  L_SWEEP_DEAD = "gc_sweep_dead_" + lid
  L_SWEEP_DONE = "gc_sweep_done_" + lid
  L_REBUILD_LOOP = "gc_rebuild_loop_" + lid
  L_REBUILD_LIVE = "gc_rebuild_live_" + lid
  L_REBUILD_NEXT = "gc_rebuild_next_" + lid
  L_REBUILD_DONE = "gc_rebuild_done_" + lid
  L_REBUILD2_LOOP = "gc_rebuild2_loop_" + lid
  L_REBUILD2_LIVE = "gc_rebuild2_live_" + lid
  L_REBUILD2_NEXT = "gc_rebuild2_next_" + lid
  L_REBUILD2_DONE = "gc_rebuild2_done_" + lid
  L_REBUILD2_AFTER = "gc_rebuild2_after_" + lid
  L_COAL_LOOP = "gc_coal_loop_" + lid
  L_COAL_DONE = "gc_coal_done_" + lid
  L_COAL2_LOOP = "gc_coal2_loop_" + lid
  L_COAL2_DONE = "gc_coal2_done_" + lid
  L_TRIM_SKIP = "gc_trim_skip_" + lid
  L_TRIM_DONE = "gc_trim_done_" + lid

  if concurrent_gc then
    // Existing free ranges remain excluded, including later splits.
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    for each name in ["gc_concurrent_free_head", "gc_concurrent_free_tail", "gc_satb_count", "gc_satb_overflow", "gc_concurrent_marked"]
      state.asm = a.mov_rip_qword_rax(state.asm, name)
    end for
  end if
  // Reset collection-local counters while holding the heap/world monitor.
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_collections")
  state.asm = a.add_rax_imm8(state.asm, 1)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_collections")
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_live_bytes")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_last_reclaimed")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_largest_free")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_peak")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_miss_size")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_size")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_purged_bytes")
  // Stable OS-reserved worklist address, committed on demand.
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_stack_base")
  state.asm = a.mov_r64_r64(state.asm, "r12", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rbp", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_base")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "rax")

  // A fresh bitmap is essential: stale bits from plausible interior pointers
  // can become real headers after a free-list split. Concurrent collection
  // already cleared it before the world-stop handshake.
  if not concurrent_gc then
    state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
    state.asm = a.sub_r64_r64(state.asm, "rax", "rbp")
    state.asm = a.add_r64_imm(state.asm, "rax", 63)
    state.asm = a.shr_r64_imm8(state.asm, "rax", 6)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r64_r64(state.asm, "rdi", "rsi")
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.rep_stosb(state.asm)
  end if

  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_top")

  // Jump over local helper body.
  state.asm = a.jmp(state.asm, L_BODY)

  concurrent_gc_bound_label = "heap_end"
  if concurrent_gc then concurrent_gc_bound_label = "gc_concurrent_frontier" end if

  // local helper: mark tagged value in RAX
  state = emit_runtime_alignment(state)
  state.asm = a.mark(state.asm, L_MARK_VALUE)
  // The tag test preserves RAX and avoids the copy/mask dependency chain.
  state.asm = a.test_r64_imm32(state.asm, "rax", 7)
  state.asm = a.jcc(state.asm, "ne", L_MARK_VALUE_RET)

  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")

  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rbp", c.GC_HEADER_SIZE)
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "b", L_MARK_VALUE_RET)

  state.asm = a.mov_rax_rip_qword(state.asm, concurrent_gc_bound_label)
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "ae", L_MARK_VALUE_RET)

  state.asm = a.sub_r64_imm(state.asm, "rdx", c.GC_HEADER_SIZE)
  if concurrent_gc then
    // Do not even read a protected header: a mutator may be splitting
    // it or initializing a new object while the worker traces roots.
    state = emit_gc_reuse_test(state, "rdx", L_MARK_VALUE_RET)
    state.asm = a.mov_rax_rip_qword(state.asm, concurrent_gc_bound_label)
  end if
  // A value reached through another edge has already been checked and
  // traced. Test its bitmap bit before touching the object header again.
  // The word and index stay live across validation for the first visit.
  state.asm = a.mov_r64_r64(state.asm, "r8", "rdx")
  state.asm = a.sub_r64_r64(state.asm, "r8", "rbp")
  state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
  state.asm = a.mov_r64_mem_bis(state.asm, "rcx", "rsi", "r9", 8, 0)
  state.asm = a.bt_r64_r64(state.asm, "rcx", "r8")
  state.asm = a.jcc(state.asm, "b", L_MARK_VALUE_RET)
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rdx", 0)
  state.asm = a.test_r64_imm32(state.asm, "r10", c.GC_BLOCK_FREE_BIT)
  state.asm = a.jcc(state.asm, "ne", L_MARK_VALUE_RET)

  state.asm = a.and_r64_imm(state.asm, "r10", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.cmp_r64_imm(state.asm, "r10", c.GC_HEADER_SIZE + 8)
  state.asm = a.jcc(state.asm, "b", L_MARK_VALUE_RET)
  state.asm = a.add_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.jcc(state.asm, "b", L_MARK_VALUE_RET)
  // Reuse heap_end from the bounds check: no call or allocation intervenes.
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "a", L_MARK_VALUE_RET)

  // One bit per 8 heap bytes. Register BTS masks the index modulo 64;
  // page-aligned bitmap commitment covers the final aligned word as well.
  // Only the collector writes mark bits, including in concurrent mode.
  state.asm = a.bts_r64_r64(state.asm, "rcx", "r8")
  state.asm = a.mov_mem_bis_r64(state.asm, "rsi", "r9", 8, 0, "rcx")
  // Only pointer-bearing objects need worklist entries; leaves remain marked.
  state.asm = a.movzx_r32_membase_disp(state.asm, "ecx", "r11", 0)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_CLOSURE)
  state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_ENV)
  state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_ENV_LOCAL)
  state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_BOX)
  state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  if threaded_gc then
    state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_THREAD)
    state.asm = a.jcc(state.asm, "e", L_MARK_VALUE + "_push")
  end if
  state.asm = a.jmp(state.asm, L_MARK_VALUE_RET)
  state.asm = a.mark(state.asm, L_MARK_VALUE + "_push")

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_top")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_capacity")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "b", L_MARK_VALUE + "_capacity_ok")
  state.asm = a.cmp_r64_imm(state.asm, "r10", GC_MARK_STACK_QWORDS)
  state.asm = a.jcc(state.asm, "ae", L_MS_OVERFLOW)
  state.asm = a.sub_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x28, "r11")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r12")
  state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 4)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", L_MARK_VALUE + "_grown")
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.jmp(state.asm, L_MS_OVERFLOW)
  state.asm = a.mark(state.asm, L_MARK_VALUE + "_grown")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x20)
  state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 0x28)
  state.asm = a.add_rsp_imm8(state.asm, 0x38)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_capacity")
  state.asm = a.shl_rax_imm8(state.asm, 1)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_capacity")
  state.asm = a.mark(state.asm, L_MARK_VALUE + "_capacity_ok")

  state.asm = a.mov_mem_bis_r64(state.asm, "r12", "r10", 8, 0, "r11")
  state.asm = a.inc_r64(state.asm, "r10")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_top")

  // Peak is sampled before popping, after each monotonic run of pushes.
  state.asm = a.mark(state.asm, L_MARK_VALUE_RET)
  state.asm = a.ret(state.asm)

  state.asm = a.mark(state.asm, L_MS_OVERFLOW)
  if typeof(state.rdata) == "struct" then
    ln = d.rdata_label_length(state.rdata, "gc_ms_overflow")
    state.asm = a.mov_rcx_imm32(state.asm, -12)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_GetStdHandle")
    state.asm = a.call_rax(state.asm)
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.lea_rdx_rip(state.asm, "gc_ms_overflow")
    state.asm = a.mov_r8d_imm32(state.asm, ln)
    state.asm = a.lea_r64_membase_disp(state.asm, "r9", "rsp", 0x28)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 0x20, 0, true)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_WriteFile")
    state.asm = a.call_rax(state.asm)
  end if
  state.asm = a.mov_rcx_imm32(state.asm, 1)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_ExitProcess")
  state.asm = a.call_rax(state.asm)

  state.asm = a.mark(state.asm, L_BODY)
  // R15 holds the pending-work peak throughout marking; RBX counts roots.
  state.asm = a.xor_r32_r32(state.asm, "r15d", "r15d")

  // Shared runtime-helper scratch remains part of the precise root set.
  for i = 0 to 7
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_tmp" + i)
    state.asm = a.call(state.asm, L_MARK_VALUE)
  end for

  // Roots: global slots
  if typeof(state.global_slots) == "array" and len(state.global_slots) > 0 then
    for gi = 0 to len(state.global_slots) - 1
      glb = state.global_slots[gi]
      if typeof(glb) != "string" or glb == "" then continue end if
      state.asm = a.mov_rax_rip_qword(state.asm, glb)
      state.asm = a.call(state.asm, L_MARK_VALUE)
    end for
  end if

  // Module-private roots are registered before any module initializer runs.
  if d.data_has_label(state.data, "ml_native_roots_head") then
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_roots_head")
    state.asm = a.mov_r64_r64(state.asm, "r13", "rax")
    state.asm = a.mark(state.asm, L_BODY + "_native_roots")
    state.asm = a.test_r64_r64(state.asm, "r13", "r13")
    state.asm = a.jcc(state.asm, "e", L_ROOT_FRAMES)
    state.asm = a.mov_r64_membase_disp(state.asm, "r14", "r13", 8)
    state.asm = a.mov_r64_membase_disp(state.asm, "rbx", "r13", 16)
    state.asm = a.mark(state.asm, L_BODY + "_native_root_slot")
    state.asm = a.test_r64_r64(state.asm, "rbx", "rbx")
    state.asm = a.jcc(state.asm, "e", L_BODY + "_native_roots_next")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r14", 0)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 0)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.add_r64_imm(state.asm, "r14", 8)
    state.asm = a.dec_r64(state.asm, "rbx")
    state.asm = a.jmp(state.asm, L_BODY + "_native_root_slot")
    state.asm = a.mark(state.asm, L_BODY + "_native_roots_next")
    state.asm = a.mov_r64_membase_disp(state.asm, "r13", "r13", 0)
    state.asm = a.jmp(state.asm, L_BODY + "_native_roots")
  end if

  state.asm = a.mark(state.asm, L_ROOT_FRAMES)
  if threaded_gc then
    state.asm = a.mov_rax_rip_qword(state.asm, "thread_contexts_head")
    state.asm = a.mov_r64_r64(state.asm, "rdi", "rax")
    state.asm = a.mark(state.asm, L_CONTEXT_LOOP)
    state.asm = a.test_r64_r64(state.asm, "rdi", "rdi")
    state.asm = a.jcc(state.asm, "e", L_MARK_LOOP + "_entry")
    // The registry is weak for inactive objects. A native epilogue can
    // outlive the inactive publication: retain the context until the OS
    // has actually signalled completion. Never wait for a running worker.
    state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rdi", 128)
    state.asm = a.cmp_r32_imm(state.asm, "eax", 3)
    state.asm = a.jcc(state.asm, "ne", L_CONTEXT_LOOP + "_active")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rdi", 8)
    state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
    state.asm = a.jcc(state.asm, "e", L_CONTEXT_NEXT)
    state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_WaitForSingleObject")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r32_r32(state.asm, "eax", "eax")
    state.asm = a.jcc(state.asm, "e", L_CONTEXT_NEXT)
    state.asm = a.mark(state.asm, L_CONTEXT_LOOP + "_active")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdi")
    state.asm = a.call(state.asm, L_MARK_VALUE)
    // Stop-the-world collection revokes every private allocation range before
    // sweep/coalescing; resumed threads must refill from the rebuilt heap.
    state.asm = a.mov_membase_disp_imm32(state.asm, "rdi", THREAD_TLAB_START_OFFSET, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rdi", THREAD_TLAB_CURSOR_OFFSET, 0, true)
    state.asm = a.mov_membase_disp_imm32(state.asm, "rdi", THREAD_TLAB_END_OFFSET, 0, true)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 24)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 40)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 144)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 152)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    for i = 0 to 7
      state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 56 + i * 8)
      state.asm = a.call(state.asm, L_MARK_VALUE)
    end for
    state.asm = a.mov_r64_membase_disp(state.asm, "r13", "rdi", 48)
  else
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_roots_head")
    state.asm = a.mov_r64_r64(state.asm, "r13", "rax")
  end if
  state.asm = a.mark(state.asm, L_ROOT_FRAME_LOOP)
  state.asm = a.test_r64_r64(state.asm, "r13", "r13")
  if threaded_gc then
    state.asm = a.jcc(state.asm, "e", L_CONTEXT_NEXT)
  else
    state.asm = a.jcc(state.asm, "e", L_MARK_LOOP + "_entry")
  end if

  state.asm = a.mov_r64_membase_disp(state.asm, "r14", "r13", 8)
  state.asm = a.mov_r64_membase_disp(state.asm, "rbx", "r13", 16)

  state.asm = a.mark(state.asm, L_ROOT_FRAME_SLOTS)
  state.asm = a.mark(state.asm, L_ROOT_FRAME_SLOTS_LOOP)
  state.asm = a.test_r64_r64(state.asm, "rbx", "rbx")
  state.asm = a.jcc(state.asm, "e", L_ROOT_FRAME_NEXT)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r14", 0)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.add_r64_imm(state.asm, "r14", 8)
  state.asm = a.dec_r64(state.asm, "rbx")
  state.asm = a.jmp(state.asm, L_ROOT_FRAME_SLOTS_LOOP)

  state.asm = a.mark(state.asm, L_ROOT_FRAME_NEXT)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r13", 0)
  state.asm = a.mov_r64_r64(state.asm, "r13", "rax")
  state.asm = a.jmp(state.asm, L_ROOT_FRAME_LOOP)

  if threaded_gc then
    state.asm = a.mark(state.asm, L_CONTEXT_NEXT)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rdi", 120)
    state.asm = a.jmp(state.asm, L_CONTEXT_LOOP)
  end if

  state.asm = a.mark(state.asm, L_MARK_LOOP + "_entry")
  if concurrent_gc then
    state.asm = a.mov_rax_imm64(state.asm, 1)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_satb_active")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_phase")
    state = emit_gc_concurrent_pause_end(state)
    state.asm = a.call(state.asm, "fn_gc_reuse_publish")
  end if

  // mark loop
  state = emit_runtime_alignment(state)
  state.asm = a.mark(state.asm, L_MARK_LOOP)
  if concurrent_gc and _heap_cfg_get_bool(state, "gc_frame_requested", false) then state = cgc.emit_frame_tick(state) end if
  if concurrent_gc then
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_satb_overflow")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", L_MARK_DONE)
    // Drain deleted edges continuously, rather than deferring their graph to
    // the final handshake. This keeps remark independent of mutation volume.
    state.asm = a.call(state.asm, "fn_gc_satb_pop")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_MARK_LOOP + "_logged_done")
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.jmp(state.asm, L_MARK_LOOP)
    state.asm = a.mark(state.asm, L_MARK_LOOP + "_logged_done")
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_top")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  // Trimming also needs the peak when application diagnostics are absent.
  // Sampling once per pop preserves the exact maximum without stores per push.
  if _uses_gc_stats(state) or shrink_enabled then
    state.asm = a.cmp_r64_r64(state.asm, "r10", "r15")
    state.asm = a.jcc(state.asm, "be", L_MARK_LOOP + "_peak_done")
    state.asm = a.mov_r64_r64(state.asm, "r15", "r10")
    state.asm = a.mark(state.asm, L_MARK_LOOP + "_peak_done")
  end if
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "e", L_MARK_DONE)

  if concurrent_gc then
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_marked")
    state.asm = a.inc_r64(state.asm, "rax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_marked")
  end if
  state.asm = a.dec_r64(state.asm, "r10")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_top")
  state.asm = a.mov_r64_mem_bis(state.asm, "r11", "r12", "r10", 8, 0)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r11")

  state.asm = a.movzx_r32_membase_disp(state.asm, "ecx", "rax", 0)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_ARRAY)
  state.asm = a.jcc(state.asm, "e", L_SCAN_ARRAY)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_STRUCT)
  state.asm = a.jcc(state.asm, "e", L_SCAN_STRUCT)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_CLOSURE)
  state.asm = a.jcc(state.asm, "e", L_SCAN_FUNCTION)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_ENV)
  state.asm = a.jcc(state.asm, "e", L_SCAN_ENV)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_ENV_LOCAL)
  state.asm = a.jcc(state.asm, "e", L_SCAN_ENV_LOCAL)
  state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_BOX)
  state.asm = a.jcc(state.asm, "e", L_SCAN_BOX)
  if threaded_gc then
    state.asm = a.cmp_r32_imm(state.asm, "ecx", c.OBJ_THREAD)
    state.asm = a.jcc(state.asm, "e", L_MARK_LOOP + "_thread")
  end if
  state.asm = a.jmp(state.asm, L_MARK_LOOP)
  if threaded_gc then

    // Only tagged payload fields belong to the object's managed graph.
    // Native handles, stack links and weak NEXT links must never be traced.
    state.asm = a.mark(state.asm, L_MARK_LOOP + "_thread")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", c.GC_OFF_BLOCK_SIZE)
    state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
    state.asm = a.cmp_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 208)
    state.asm = a.jcc(state.asm, "b", L_MARK_LOOP)
    state.asm = a.mov_r64_r64(state.asm, "rdi", "r11")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 40)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 144)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 152)
    state.asm = a.call(state.asm, L_MARK_VALUE)
    state.asm = a.jmp(state.asm, L_MARK_LOOP)
  end if

  state.asm = a.mark(state.asm, L_SCAN_ARRAY)
  // Raw native values can conservatively resemble interior heap pointers.
  // Bound embedded counts to the candidate block before scanning payloads.
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rax", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.sub_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 8)
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rax", 4)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.jcc(state.asm, "a", L_MARK_LOOP)
  state.asm = a.lea_r64_membase_disp(state.asm, "rbx", "rax", 8)
  state.asm = a.mov_r32_r32(state.asm, "r14d", "edx")
  state.asm = a.xor_r32_r32(state.asm, "r13d", "r13d")
  state.asm = a.mark(state.asm, L_SCAN_ARRAY_LOOP)
  state.asm = a.cmp_r32_r32(state.asm, "r13d", "r14d")
  state.asm = a.jcc(state.asm, "ge", L_SCAN_ARRAY_DONE)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rbx", "r13", 8, 0)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.inc_r32(state.asm, "r13d")
  state.asm = a.jmp(state.asm, L_SCAN_ARRAY_LOOP)
  state.asm = a.mark(state.asm, L_SCAN_ARRAY_DONE)
  state.asm = a.jmp(state.asm, L_MARK_LOOP)

  state.asm = a.mark(state.asm, L_SCAN_STRUCT)
  has_binary_gc_layouts = false
  if typeof(state.extern_abi_structs) == "array" then
    for each layout in state.extern_abi_structs
      if try(layout.is_binary) == true then
        if t.fastmap_get(state.struct_ids_index, layout.qname, -1) >= 0 then
          has_binary_gc_layouts = true
        end if
      end if
    end for
  end if
  if has_binary_gc_layouts then
    state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rax", 4)
    for each layout in state.extern_abi_structs
      if try(layout.is_binary) == true then
        sid_binary = t.fastmap_get(state.struct_ids_index, layout.qname, -1)
        if sid_binary >= 0 then
          state.asm = a.cmp_r32_imm(state.asm, "ecx", sid_binary)
          state.asm = a.jcc(state.asm, "e", "gc_binary_scan_" + sid_binary)
        end if
      end if
    end for
    state.asm = a.jmp(state.asm, "gc_regular_struct_scan")
    for each layout in state.extern_abi_structs
      if try(layout.is_binary) == true then
        sid_binary = t.fastmap_get(state.struct_ids_index, layout.qname, -1)
        if sid_binary >= 0 then
          state.asm = a.mark(state.asm, "gc_binary_scan_" + sid_binary)
          has_binary_gc_references = false
          if len(layout.types) > 0 then
            for ref_field = 0 to len(layout.types) - 1
              ref_type = s.toLowerAscii(layout.types[ref_field])
              if ref_type == "bytes" or ref_type == "string" or ref_type == "array" or s.startsWith(ref_type, "array<") then
                if not has_binary_gc_references then
                  state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
                  has_binary_gc_references = true
                end if
                state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rbx", 8 + layout.offsets[ref_field])
                state.asm = a.call(state.asm, L_MARK_VALUE)
              end if
            end for
          end if
          state.asm = a.jmp(state.asm, L_MARK_LOOP)
        end if
      end if
    end for
    state.asm = a.mark(state.asm, "gc_regular_struct_scan")
  end if
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rax", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rdx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.sub_r64_imm(state.asm, "rdx", c.GC_HEADER_SIZE + 8)
  state.asm = a.shr_r64_imm8(state.asm, "rdx", 3)
  state.asm = a.lea_r64_membase_disp(state.asm, "rbx", "rax", 8)
  state.asm = a.mov_r32_r32(state.asm, "r14d", "edx")
  state.asm = a.xor_r32_r32(state.asm, "r13d", "r13d")
  state.asm = a.mark(state.asm, L_SCAN_STRUCT_LOOP)
  state.asm = a.cmp_r32_r32(state.asm, "r13d", "r14d")
  state.asm = a.jcc(state.asm, "ge", L_SCAN_STRUCT_DONE)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rbx", "r13", 8, 0)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.inc_r32(state.asm, "r13d")
  state.asm = a.jmp(state.asm, L_SCAN_STRUCT_LOOP)
  state.asm = a.mark(state.asm, L_SCAN_STRUCT_DONE)
  state.asm = a.jmp(state.asm, L_MARK_LOOP)

  state.asm = a.mark(state.asm, L_SCAN_FUNCTION)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 24)
  state.asm = a.jcc(state.asm, "b", L_MARK_LOOP)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 16)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.jmp(state.asm, L_MARK_LOOP)

  state.asm = a.mark(state.asm, L_SCAN_ENV)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 16)
  state.asm = a.jcc(state.asm, "b", L_MARK_LOOP)
  state.asm = a.sub_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 16)
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.jcc(state.asm, "a", L_MARK_LOOP)
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r11")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rdi", 8)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "rdi", 4)
  state.asm = a.lea_r64_membase_disp(state.asm, "rbx", "rdi", 16)
  state.asm = a.mov_r32_r32(state.asm, "r14d", "edx")
  state.asm = a.xor_r32_r32(state.asm, "r13d", "r13d")
  state.asm = a.mark(state.asm, L_SCAN_ENV_LOOP)
  state.asm = a.cmp_r32_r32(state.asm, "r13d", "r14d")
  state.asm = a.jcc(state.asm, "ge", L_SCAN_ENV_DONE)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rbx", "r13", 8, 0)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.inc_r32(state.asm, "r13d")
  state.asm = a.jmp(state.asm, L_SCAN_ENV_LOOP)
  state.asm = a.mark(state.asm, L_SCAN_ENV_DONE)
  state.asm = a.jmp(state.asm, L_MARK_LOOP)

  state.asm = a.mark(state.asm, L_SCAN_ENV_LOCAL)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.sub_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 8)
  state.asm = a.shr_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.mov_r32_membase_disp(state.asm, "edx", "r11", 4)
  state.asm = a.cmp_r32_r32(state.asm, "edx", "ecx")
  state.asm = a.jcc(state.asm, "a", L_MARK_LOOP)
  state.asm = a.mov_r64_r64(state.asm, "rdi", "r11")
  state.asm = a.lea_r64_membase_disp(state.asm, "rbx", "rdi", 8)
  state.asm = a.mov_r32_r32(state.asm, "r14d", "edx")
  state.asm = a.xor_r32_r32(state.asm, "r13d", "r13d")
  state.asm = a.jmp(state.asm, L_SCAN_ENV_LOOP)

  state.asm = a.mark(state.asm, L_SCAN_BOX)
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", c.GC_OFF_BLOCK_SIZE)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.cmp_r64_imm(state.asm, "rcx", c.GC_HEADER_SIZE + 16)
  state.asm = a.jcc(state.asm, "b", L_MARK_LOOP)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r11", 8)
  state.asm = a.call(state.asm, L_MARK_VALUE)
  state.asm = a.jmp(state.asm, L_MARK_LOOP)

  state.asm = a.mark(state.asm, L_MARK_DONE)
  if concurrent_gc then
    state.asm = a.call(state.asm, "fn_heap_enter")
    state = emit_gc_concurrent_pause_begin(state)
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_satb_overflow")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", L_MARK_DONE + "_snapshot_ready")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_satb_count")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_snapshot_ready")
    state = emit_gc_concurrent_pause_end(state)
    state.asm = a.jmp(state.asm, L_MARK_LOOP)
    state.asm = a.mark(state.asm, L_MARK_DONE + "_snapshot_ready")
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_satb_active")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_satb_overflow")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_overflow_done")
    // On log overflow retain every allocated snapshot block. The worker can
    // perform this linear fallback after resuming the game; reclaim none.
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_overflows")
    state.asm = a.inc_r64(state.asm, "rax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_overflows")
    state.asm = a.mov_rax_imm64(state.asm, 4)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_phase")
    state = emit_gc_concurrent_pause_end(state)
    state.asm = a.mov_r64_r64(state.asm, "rbx", "rbp")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_frontier")
    state.asm = a.mov_r64_r64(state.asm, "r14", "rax")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_retain_loop")
    state.asm = a.cmp_r64_r64(state.asm, "rbx", "r14")
    state.asm = a.jcc(state.asm, "ae", L_MARK_DONE + "_retain_done")
    state = emit_gc_reuse_test(state, "rbx", L_MARK_DONE + "_retain_reuse")
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rbx", 0)
    state.asm = a.test_r64_imm32(state.asm, "r10", c.GC_BLOCK_FREE_BIT)
    state.asm = a.jcc(state.asm, "ne", L_MARK_DONE + "_retain_next")
    state.asm = a.mov_r64_r64(state.asm, "r8", "rbx")
    state.asm = a.sub_r64_r64(state.asm, "r8", "rbp")
    state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
    state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
    state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rsi", "r9", 8, 0)
    state.asm = a.bts_r64_r64(state.asm, "rax", "r8")
    state.asm = a.mov_mem_bis_r64(state.asm, "rsi", "r9", 8, 0, "rax")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_retain_next")
    state.asm = a.and_r64_imm(state.asm, "r10", c.GC_BLOCK_SIZE_MASK)
    state.asm = a.add_r64_r64(state.asm, "rbx", "r10")
    state.asm = a.jmp(state.asm, L_MARK_DONE + "_retain_loop")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_retain_reuse")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rbx")
    state.asm = a.call(state.asm, "fn_gc_reuse_end")
    state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
    state.asm = a.jmp(state.asm, L_MARK_DONE + "_retain_loop")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_retain_done")
    state.asm = a.call(state.asm, "fn_heap_enter")
    state = emit_gc_concurrent_pause_begin(state)
    state.asm = a.mark(state.asm, L_MARK_DONE + "_overflow_done")
  end if
  if threaded_gc then

    // Reap weak registry entries before sweep can recycle their storage.
    // Running/native-epilogue contexts were rooted above. A retained Thread
    // keeps status/result/identity readable; an unreachable one also closes
    // its terminated native handle. Close failure conservatively retains
    // and traces the object for a later retry, never a dangling handle.
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_thread_contexts")
    state.asm = a.lea_rax_rip(state.asm, "thread_contexts_head")
    state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
    state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rbx", 0)
    state.asm = a.mark(state.asm, L_MARK_DONE + "_weak_loop")
    state.asm = a.test_r64_r64(state.asm, "rdi", "rdi")
    state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_weak_done")
    state.asm = a.lea_rax_rip(state.asm, "main_thread_context")
    state.asm = a.cmp_r64_r64(state.asm, "rdi", "rax")
    state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_weak_next")
    if state.target == "macos-arm64" then
      // Temporarily attached foreign pthread contexts live outside the managed
      // heap and are explicitly removed before the C callback returns.
      state.asm = a.mov_r32_membase_disp(state.asm, "eax", "rdi", 0)
      state.asm = a.test_r32_r32(state.asm, "eax", "eax")
      state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_weak_next")
    end if
    if concurrent_gc then
      state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_frontier")
      state.asm = a.cmp_r64_r64(state.asm, "rdi", "rax")
      state.asm = a.jcc(state.asm, "ae", L_MARK_DONE + "_weak_live")
      state = emit_gc_reuse_test(state, "rdi", L_MARK_DONE + "_weak_live")
    end if
    state.asm = a.lea_r64_membase_disp(state.asm, "r8", "rdi", -c.GC_HEADER_SIZE)
    state.asm = a.sub_r64_r64(state.asm, "r8", "rbp")
    state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
    state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
    state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
    state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rsi", "r9", 8, 0)
    state.asm = a.bt_r64_r64(state.asm, "rax", "r8")
    state.asm = a.jcc(state.asm, "b", L_MARK_DONE + "_weak_live")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rdi", 8)
    state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
    state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_weak_unlink")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_CloseHandle")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r32_r32(state.asm, "eax", "eax")
    state.asm = a.jcc(state.asm, "ne", L_MARK_DONE + "_weak_unlink")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rdi")
    state.asm = a.call(state.asm, L_MARK_VALUE)
    if concurrent_gc then
      state.asm = a.mov_rax_imm64(state.asm, 1)
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_satb_active")
      state = emit_gc_concurrent_pause_end(state)
    end if
    state.asm = a.jmp(state.asm, L_MARK_LOOP)
    state.asm = a.mark(state.asm, L_MARK_DONE + "_weak_unlink")
    state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rdi", 120)
    state.asm = a.mov_membase_disp_r64(state.asm, "rbx", 0, "rdi")
    state.asm = a.jmp(state.asm, L_MARK_DONE + "_weak_loop")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_weak_live")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_thread_contexts")
    state.asm = a.inc_r64(state.asm, "rax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_thread_contexts")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_weak_next")
    state.asm = a.lea_r64_membase_disp(state.asm, "rbx", "rdi", 120)
    state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "rbx", 0)
    state.asm = a.jmp(state.asm, L_MARK_DONE + "_weak_loop")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_weak_done")
  end if
  state.asm = a.mov_r64_r64(state.asm, "rax", "r15")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_peak")

  if concurrent_gc then
    state.asm = a.mov_rax_imm64(state.asm, 2)
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_phase")
    state = emit_gc_concurrent_pause_end(state)
  end if

  // Sweep pass 1: keep bitmap marks intact and compute the new live heap end.
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, free_head_label)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, sweep_frontier_label)
  state.asm = a.mov_r64_r64(state.asm, "r14", "rax")
  state.asm = a.mov_r64_r64(state.asm, "r15", "rbx")

  // Accumulate statistics in registers; publish once after the sweep.
  state.asm = a.xor_r32_r32(state.asm, "r12d", "r12d")
  state.asm = a.xor_r32_r32(state.asm, "r13d", "r13d")
  state = emit_runtime_alignment(state)
  state.asm = a.mark(state.asm, L_SWEEP_LOOP)
  if concurrent_gc and _heap_cfg_get_bool(state, "gc_frame_requested", false) then state = cgc.emit_frame_tick(state) end if
  state.asm = a.cmp_r64_r64(state.asm, "rbx", "r14")
  state.asm = a.jcc(state.asm, "ae", L_SWEEP_DONE)

  if concurrent_gc then state = emit_gc_reuse_test(state, "rbx", L_SWEEP_LOOP + "_reuse") end if

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rbx", 0)
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "e", L_SWEEP_DONE)
  state.asm = a.and_r64_imm(state.asm, "r10", c.GC_BLOCK_SIZE_MASK)

  state.asm = a.mov_r64_r64(state.asm, "r8", "rbx")
  state.asm = a.sub_r64_r64(state.asm, "r8", "rbp")
  state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rsi", "r9", 8, 0)
  state.asm = a.bt_r64_r64(state.asm, "rax", "r8")
  state.asm = a.jcc(state.asm, "b", L_SWEEP_LIVE)

  // Exclude already-free blocks and unused TLAB tails from reclaimed bytes.
  if _uses_gc_stats(state) then
    state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rbx", 0)
    state.asm = a.test_r64_imm32(state.asm, "rdx", c.GC_BLOCK_FREE_BIT)
    state.asm = a.jcc(state.asm, "ne", L_SWEEP_LOOP + "_dead_free")
    state.asm = a.add_r64_r64(state.asm, "r13", "r10")
    state.asm = a.mark(state.asm, L_SWEEP_LOOP + "_dead_free")
  end if
  state.asm = a.add_r64_r64(state.asm, "rbx", "r10")
  state.asm = a.jmp(state.asm, L_SWEEP_LOOP)

  state.asm = a.mark(state.asm, L_SWEEP_LIVE)
  // Count reachable block bytes, including headers, not the heap frontier.
  state.asm = a.add_r64_r64(state.asm, "r12", "r10")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rbx")
  state.asm = a.add_r64_r64(state.asm, "rdx", "r10")
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "r15")
  state.asm = a.jcc(state.asm, "be", L_SWEEP_DEAD)
  state.asm = a.mov_r64_r64(state.asm, "r15", "rdx")

  state.asm = a.mark(state.asm, L_SWEEP_DEAD)
  state.asm = a.add_r64_r64(state.asm, "rbx", "r10")
  state.asm = a.jmp(state.asm, L_SWEEP_LOOP)

  if concurrent_gc then
    state.asm = a.mark(state.asm, L_SWEEP_LOOP + "_reuse")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rbx")
    state.asm = a.call(state.asm, "fn_gc_reuse_end")
    state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
    state.asm = a.jmp(state.asm, L_SWEEP_LOOP)
  end if
  state.asm = a.mark(state.asm, L_SWEEP_DONE)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r12")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_live_bytes")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r13")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_last_reclaimed")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r15")
  if concurrent_gc == false then state.asm = a.mov_rip_qword_rax(state.asm, "heap_ptr") end if

  // Sweep pass 2: rebuild free list from the side bitmap and clear live bits.
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, free_head_label)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, sweep_frontier_label)
  state.asm = a.mov_r64_r64(state.asm, "r14", "rax")

  state = emit_runtime_alignment(state)
  state.asm = a.mark(state.asm, L_REBUILD2_LOOP)
  if concurrent_gc and _heap_cfg_get_bool(state, "gc_frame_requested", false) then state = cgc.emit_frame_tick(state) end if
  state.asm = a.cmp_r64_r64(state.asm, "rbx", "r14")
  state.asm = a.jcc(state.asm, "ae", L_REBUILD2_DONE)

  if concurrent_gc then state = emit_gc_reuse_test(state, "rbx", L_REBUILD2_LOOP + "_reuse") end if

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rbx", 0)
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "e", L_REBUILD2_DONE)
  state.asm = a.and_r64_imm(state.asm, "r10", c.GC_BLOCK_SIZE_MASK)

  state.asm = a.mov_r64_r64(state.asm, "r8", "rbx")
  state.asm = a.sub_r64_r64(state.asm, "r8", "rbp")
  state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rsi", "r9", 8, 0)
  state.asm = a.bt_r64_r64(state.asm, "rax", "r8")
  state.asm = a.jcc(state.asm, "b", L_REBUILD2_LIVE)

  state.asm = a.mark(state.asm, L_COAL2_LOOP)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rbx")
  state.asm = a.add_r64_r64(state.asm, "r11", "r10")
  state.asm = a.cmp_r64_r64(state.asm, "r11", "r14")
  state.asm = a.jcc(state.asm, "ae", L_COAL2_DONE)

  if concurrent_gc then state = emit_gc_reuse_test(state, "r11", L_COAL2_DONE) end if

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", 0)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "e", L_COAL2_DONE)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)

  state.asm = a.mov_r64_r64(state.asm, "r8", "r11")
  state.asm = a.sub_r64_r64(state.asm, "r8", "rbp")
  state.asm = a.shr_r64_imm8(state.asm, "r8", 3)
  state.asm = a.mov_r64_r64(state.asm, "r9", "r8")
  state.asm = a.shr_r64_imm8(state.asm, "r9", 6)
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "rsi", "r9", 8, 0)
  state.asm = a.bt_r64_r64(state.asm, "rax", "r8")
  state.asm = a.jcc(state.asm, "b", L_COAL2_DONE)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", 0)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.jmp(state.asm, L_COAL2_LOOP)

  state.asm = a.mark(state.asm, L_COAL2_DONE)
  // Largest reusable hole after GC, excluding the untouched heap tail.
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_largest_free")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "be", L_MARK_DONE + "_largest_done")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_largest_free")
  state.asm = a.mark(state.asm, L_MARK_DONE + "_largest_done")
  // Discard full dead payload pages only; headers, links and live edges stay mapped.
  if shrink_enabled then
    state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rbx", 16 + _heap_page_size(state) - 1)
    state.asm = a.and_r64_imm(state.asm, "rcx", -_heap_page_size(state))
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rbx")
    state.asm = a.add_r64_r64(state.asm, "rdx", "r10")
    state.asm = a.and_r64_imm(state.asm, "rdx", -_heap_page_size(state))
    state.asm = a.cmp_r64_r64(state.asm, "rdx", "rcx")
    state.asm = a.jcc(state.asm, "be", L_MARK_DONE + "_purge_done")
    state.asm = a.sub_r64_r64(state.asm, "rdx", "rcx")
    state.asm = a.cmp_r64_imm(state.asm, "rdx", shrink_threshold)
    state.asm = a.jcc(state.asm, "b", L_MARK_DONE + "_purge_done")
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 0x20, "r10")
    state.asm = a.mov_r64_r64(state.asm, "r13", "rdx")
    state.asm = a.mov_r8d_imm32(state.asm, 0x80000)
    state.asm = a.mov_r9d_imm32(state.asm, 4)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
    state.asm = a.call_rax(state.asm)
    state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rsp", 0x20)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_purge_done")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_purged_bytes")
    state.asm = a.add_r64_r64(state.asm, "rax", "r13")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_purged_bytes")
    state.asm = a.mark(state.asm, L_MARK_DONE + "_purge_done")
  end if
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.or_r64_imm(state.asm, "rax", c.GC_BLOCK_FREE_BIT)
  state.asm = a.mov_membase_disp_r64(state.asm, "rbx", 0, "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, free_head_label)
  if concurrent_gc then
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", L_COAL2_DONE + "_tail_done")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rbx")
    state.asm = a.mov_rip_qword_rdx(state.asm, "gc_concurrent_free_tail")
    state.asm = a.mark(state.asm, L_COAL2_DONE + "_tail_done")
  end if
  state.asm = a.mov_membase_disp_r64(state.asm, "rbx", c.GC_OFF_NEXT_FREE, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rbx")
  state.asm = a.mov_rip_qword_rax(state.asm, free_head_label)
  state.asm = a.jmp(state.asm, L_REBUILD2_NEXT)

  state.asm = a.mark(state.asm, L_REBUILD2_LIVE)
  // The bitmap is bulk-cleared at GC entry; per-live-object clearing is redundant.
  state.asm = a.mov_membase_disp_r64(state.asm, "rbx", 0, "r10")

  state.asm = a.mark(state.asm, L_REBUILD2_NEXT)
  state.asm = a.add_r64_r64(state.asm, "rbx", "r10")
  state.asm = a.jmp(state.asm, L_REBUILD2_LOOP)

  if concurrent_gc then
    state.asm = a.mark(state.asm, L_REBUILD2_LOOP + "_reuse")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rbx")
    state.asm = a.call(state.asm, "fn_gc_reuse_end")
    state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
    state.asm = a.jmp(state.asm, L_REBUILD2_LOOP)
  end if
  state.asm = a.mark(state.asm, L_REBUILD2_DONE)
  state.asm = a.jmp(state.asm, L_REBUILD2_AFTER)

  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, free_head_label)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, sweep_frontier_label)
  state.asm = a.mov_r64_r64(state.asm, "r14", "rax")

  state.asm = a.mark(state.asm, L_REBUILD_LOOP)
  if concurrent_gc and _heap_cfg_get_bool(state, "gc_frame_requested", false) then state = cgc.emit_frame_tick(state) end if
  state.asm = a.cmp_r64_r64(state.asm, "rbx", "r14")
  state.asm = a.jcc(state.asm, "ae", L_REBUILD_DONE)

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rbx", 0)
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "e", L_REBUILD_DONE)

  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "rbx", c.GC_HEADER_SIZE)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rdx", 0)
  state.asm = a.test_r32_r32(state.asm, "ecx", "ecx")
  // Live blocks stay out of the rebuilt free list.
  state.asm = a.jcc(state.asm, "ne", L_REBUILD_NEXT)

  // Merge adjacent dead blocks before linking one maximal free range.
  state.asm = a.mark(state.asm, L_COAL_LOOP)
  state.asm = a.mov_r64_r64(state.asm, "r11", "rbx")
  state.asm = a.add_r64_r64(state.asm, "r11", "r10")
  state.asm = a.cmp_r64_r64(state.asm, "r11", "r14")
  state.asm = a.jcc(state.asm, "ae", L_COAL_DONE)

  state.asm = a.lea_r64_membase_disp(state.asm, "rdx", "r11", c.GC_HEADER_SIZE)
  state.asm = a.mov_r32_membase_disp(state.asm, "ecx", "rdx", 0)
  state.asm = a.test_r32_r32(state.asm, "ecx", "ecx")
  state.asm = a.jcc(state.asm, "ne", L_COAL_DONE)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r11", 0)
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rbx", 0, "r10")
  state.asm = a.jmp(state.asm, L_COAL_LOOP)

  state.asm = a.mark(state.asm, L_COAL_DONE)
  // Link the maximal coalesced range into the rebuilt free list.
  state.asm = a.mov_rax_rip_qword(state.asm, free_head_label)
  state.asm = a.mov_membase_disp_r64(state.asm, "rbx", 8, "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rbx")
  state.asm = a.mov_rip_qword_rax(state.asm, free_head_label)

  state.asm = a.mark(state.asm, L_REBUILD_NEXT)
  // r10 contains the complete coalesced size, so one step skips every merge.
  state.asm = a.add_r64_r64(state.asm, "rbx", "r10")
  state.asm = a.jmp(state.asm, L_REBUILD_LOOP)

  state.asm = a.mark(state.asm, L_REBUILD_DONE)
  state.asm = a.mark(state.asm, L_REBUILD2_AFTER)

  if shrink_enabled then
    // Trim committed pages above the live heap frontier after rebuilding the
    // free list. The lower bound and threshold mirror the Python backend so
    // both compilers retain identical runtime behavior and target bytes.
    state.asm = a.mov_rax_rip_qword(state.asm, concurrent_gc_bound_label)
    state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, sweep_frontier_label)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.add_r64_imm(state.asm, "r10", _heap_page_size(state) - 1)
    state.asm = a.and_r64_imm(state.asm, "r10", -_heap_page_size(state))

    state.asm = a.mov_rax_rip_qword(state.asm, "heap_min_end")
    state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
    state.asm = a.jcc(state.asm, "ae", L_TRIM_DONE)
    state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
    state.asm = a.mark(state.asm, L_TRIM_DONE)

    state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
    state.asm = a.jcc(state.asm, "ae", L_TRIM_SKIP)
    state.asm = a.mov_r64_r64(state.asm, "rdx", "r11")
    state.asm = a.sub_r64_r64(state.asm, "rdx", "r10")
    state.asm = a.cmp_r64_imm(state.asm, "rdx", shrink_threshold)
    state.asm = a.jcc(state.asm, "b", L_TRIM_SKIP)

    // VirtualFree/madvise may clobber volatile registers; r13 preserves the
    // new committed end until the platform adapter returns.
    state.asm = a.mov_r64_r64(state.asm, "r13", "r10")
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r10")
    state.asm = a.mov_r8d_imm32(state.asm, 0x4000)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualFree")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_TRIM_SKIP)
    state.asm = a.mov_r64_r64(state.asm, "rax", "r13")
    state.asm = a.mov_rip_qword_rax(state.asm, "heap_end")
    state.asm = a.mark(state.asm, L_TRIM_SKIP)

    // --heap-shrink also trims out-of-heap GC metadata. Keep bitmap coverage
    // for the full committed heap, not merely its live prefix.
    state.asm = a.mov_rax_rip_qword(state.asm, concurrent_gc_bound_label)
    state.asm = a.mov_rdx_rip_qword(state.asm, "heap_base")
    state.asm = a.sub_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.add_r64_imm(state.asm, "rax", 63)
    state.asm = a.shr_r64_imm8(state.asm, "rax", 6)
    state.asm = a.add_r64_imm(state.asm, "rax", _heap_page_size(state) - 1)
    state.asm = a.and_r64_imm(state.asm, "rax", -_heap_page_size(state))
    state.asm = a.mov_rdx_rip_qword(state.asm, "gc_mark_bits_base")
    state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
    state.asm = a.mov_r64_r64(state.asm, "r13", "rax")
    state.asm = a.mov_rdx_rip_qword(state.asm, "gc_mark_bits_end")
    state.asm = a.sub_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.cmp_r64_imm(state.asm, "rdx", 65536)
    state.asm = a.jcc(state.asm, "b", L_TRIM_SKIP + "_bitmap_done")
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_r8d_imm32(state.asm, 0x4000)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualFree")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_TRIM_SKIP + "_bitmap_done")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r13")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_bits_end")
    state.asm = a.mark(state.asm, L_TRIM_SKIP + "_bitmap_done")
    // Eight consecutive collections using at most a quarter of capacity
    // provide hysteresis. Retain twice the observed peak (at least 64 KiB)
    // so a transient dip does not cause commit/decommit thrashing.
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_capacity")
    state.asm = a.cmp_r64_imm(state.asm, "rax", 8192)
    state.asm = a.jcc(state.asm, "be", L_TRIM_SKIP + "_work_reset")
    state.asm = a.shr_r64_imm8(state.asm, "rax", 2)
    state.asm = a.mov_rdx_rip_qword(state.asm, "gc_mark_peak")
    state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.jcc(state.asm, "a", L_TRIM_SKIP + "_work_reset")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_low_usage")
    state.asm = a.inc_r64(state.asm, "rax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_low_usage")
    state.asm = a.cmp_r64_imm(state.asm, "rax", 8)
    state.asm = a.jcc(state.asm, "b", L_TRIM_SKIP + "_work_done")
    state.asm = a.shl_r64_imm8(state.asm, "rdx", 1)
    state.asm = a.mov_r64_imm64(state.asm, "r14", 8192)
    state.asm = a.mark(state.asm, L_TRIM_SKIP + "_work_size")
    state.asm = a.cmp_r64_r64(state.asm, "r14", "rdx")
    state.asm = a.jcc(state.asm, "ae", L_TRIM_SKIP + "_work_release")
    state.asm = a.shl_r64_imm8(state.asm, "r14", 1)
    state.asm = a.jmp(state.asm, L_TRIM_SKIP + "_work_size")
    state.asm = a.mark(state.asm, L_TRIM_SKIP + "_work_release")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_stack_base")
    state.asm = a.mov_r64_r64(state.asm, "rcx", "r14")
    state.asm = a.shl_r64_imm8(state.asm, "rcx", 3)
    state.asm = a.add_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_rdx_rip_qword(state.asm, "gc_mark_capacity")
    state.asm = a.sub_r64_r64(state.asm, "rdx", "r14")
    state.asm = a.shl_r64_imm8(state.asm, "rdx", 3)
    state.asm = a.mov_r8d_imm32(state.asm, 0x4000)
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualFree")
    state.asm = a.call_rax(state.asm)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", L_TRIM_SKIP + "_work_reset")
    state.asm = a.mov_r64_r64(state.asm, "rax", "r14")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_capacity")
    state.asm = a.mark(state.asm, L_TRIM_SKIP + "_work_reset")
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_low_usage")
    state.asm = a.mark(state.asm, L_TRIM_SKIP + "_work_done")
  end if

  if concurrent_gc then
    // Free-bin publication and completion state are protected by the heap
    // monitor. Mutators may keep running; central allocations wait only for
    // this monitor instead of a second world-stop handshake.
    state.asm = a.call(state.asm, "fn_heap_enter")
    state = emit_gc_lock_profile_begin(state, "gc_lock_profile_merge_start")
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_free_merge")
    state.used_helpers = _append_unique(state.used_helpers, "fn_gc_free_stats")
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_free_head")
    state.asm = a.call(state.asm, "fn_gc_free_merge")
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_miss_size")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_size")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_free_search_prev")
    if _uses_gc_stats(state) then
      // Sample actual current bins, including partial TLAB splits.
      state.asm = a.call(state.asm, "fn_gc_free_stats")
      state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
      state.asm = a.mov_rip_qword_rax(state.asm, "gc_largest_free")
    end if
  end if
  state.asm = a.mov_rax_imm64(state.asm, 0)
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_since")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_since")

  // Adapt only defaults; explicit CLI/runtime limits remain fixed.
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_adaptive")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", L_MARK_DONE + "_adaptive_done")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_live_bytes")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 1)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 67108864)
  state.asm = a.jcc(state.asm, "ae", L_MARK_DONE + "_gc_bytes_limit_floor")
  state.asm = a.mov_rax_imm64(state.asm, 67108864)
  state.asm = a.mark(state.asm, L_MARK_DONE + "_gc_bytes_limit_floor")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 268435456)
  state.asm = a.jcc(state.asm, "be", L_MARK_DONE + "_gc_bytes_limit_cap")
  state.asm = a.mov_rax_imm64(state.asm, 268435456)
  state.asm = a.mark(state.asm, L_MARK_DONE + "_gc_bytes_limit_cap")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_bytes_limit")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_live_bytes")
  state.asm = a.shr_r64_imm8(state.asm, "rax", 2)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 8388608)
  state.asm = a.jcc(state.asm, "ae", L_MARK_DONE + "_gc_young_bytes_limit_floor")
  state.asm = a.mov_rax_imm64(state.asm, 8388608)
  state.asm = a.mark(state.asm, L_MARK_DONE + "_gc_young_bytes_limit_floor")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 67108864)
  state.asm = a.jcc(state.asm, "be", L_MARK_DONE + "_gc_young_bytes_limit_cap")
  state.asm = a.mov_rax_imm64(state.asm, 67108864)
  state.asm = a.mark(state.asm, L_MARK_DONE + "_gc_young_bytes_limit_cap")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_young_bytes_limit")
  state.asm = a.mark(state.asm, L_MARK_DONE + "_adaptive_done")

  if measure_pause then state = emit_gc_pause_finish(state) end if
  if concurrent_gc then
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_completed")
    state.asm = a.inc_r64(state.asm, "rax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_completed")
    state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
    state.asm = a.mov_rip_qword_rax(state.asm, "gc_concurrent_phase")
    // Signal under the monitor, before another request can reset the event.
    state.asm = a.mov_rax_rip_qword(state.asm, "gc_concurrent_done")
    state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "iat_SetEvent")
    state.asm = a.call_rax(state.asm)
    state = emit_gc_lock_profile_finish(state, "gc_lock_profile_merge_start", 4)
    state.asm = a.call(state.asm, "fn_heap_leave")
  else if threaded_gc then
    state.asm = a.call(state.asm, "fn_gc_world_resume")
    state.asm = a.call(state.asm, "fn_heap_leave")
  end if

  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.pop_reg(state.asm, "rdi")
  state.asm = a.pop_r15(state.asm)
  state.asm = a.pop_r14(state.asm)
  state.asm = a.pop_r13(state.asm)
  state.asm = a.pop_r12(state.asm)
  state.asm = a.pop_reg(state.asm, "rsi")
  state.asm = a.pop_rbp(state.asm)
  state.asm = a.pop_rbx(state.asm)

  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit incref function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_incref_function(state)
  state.asm = a.mark(state.asm, "fn_incref")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit decref function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_decref_function(state)
  state.asm = a.mark(state.asm, "fn_decref")
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit heap count function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_heap_count_function(state)
  state = ensure_gc_data(state)
  threaded_heap = state.native_threads_possible
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
  end if
  state.asm = a.mark(state.asm, "fn_heap_count")
  if threaded_heap then
    state.asm = a.sub_rsp_imm8(state.asm, 0x28)
    state.asm = a.call(state.asm, "fn_heap_enter")
  end if

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "heap_count_loop_" + lid
  l_live = "heap_count_live_" + lid
  l_done = "heap_count_done_" + lid
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r10_rax(state.asm)

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  state.asm = a.xor_r64_r64(state.asm, "r8", "r8")

  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
  state.asm = a.jcc(state.asm, "ae", l_done)

  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r10", 0)
  state.asm = a.test_r64_imm32(state.asm, "rcx", c.GC_BLOCK_FREE_BIT)
  state.asm = a.jcc(state.asm, "e", l_live)

  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_live)
  state.asm = a.inc_r64(state.asm, "r8")
  state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r10", 0)
  state.asm = a.and_r64_imm(state.asm, "rcx", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.add_r64_r64(state.asm, "r10", "rcx")
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  if threaded_heap then
    state.asm = a.call(state.asm, "fn_heap_leave")
    state.asm = a.add_rsp_imm8(state.asm, 0x28)
  end if
  state.asm = a.ret(state.asm)
  return state
end function

/// Begin an optional lock-profile interval with a private collector timestamp.
/// @internal
function emit_gc_lock_profile_begin(state, label)
  if not _heap_cfg_get_bool(state, "gc_lock_profile", false) then return state end if
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_lock_profile_clock")
  state.asm = a.call(state.asm, "fn_gc_lock_profile_clock")
  state.asm = a.mov_rip_qword_rax(state.asm, label)
  return state
end function

/// Finish an optional interval while the collector owns its category.
/// @internal
function emit_gc_lock_profile_finish(state, label, category)
  if not _heap_cfg_get_bool(state, "gc_lock_profile", false) then return state end if
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_lock_profile_clock")
  state.used_helpers = _append_unique(state.used_helpers, "fn_gc_lock_profile_record")
  lid = state.label_id
  state.label_id = state.label_id + 1
  done = "gc_lock_profile_finish_" + lid
  state.asm = a.call(state.asm, "fn_gc_lock_profile_clock")
  state.asm = a.mov_r64_r64(state.asm, "r8", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, label)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", done)
  state.asm = a.cmp_r64_r64(state.asm, "r8", "rax")
  state.asm = a.jcc(state.asm, "b", done)
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r8")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r32_imm32(state.asm, "ecx", category)
  state.asm = a.call(state.asm, "fn_gc_lock_profile_record")
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Return a QPC tick without managed allocation, using the Win64 ABI.
/// @param state Native runtime emitter state.
function emit_gc_lock_profile_clock_function(state)
  state = ensure_gc_data(state)
  state.asm = a.mark(state.asm, "fn_gc_lock_profile_clock")
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)
  state.asm = a.lea_r64_membase_disp(state.asm, "rcx", "rsp", 0x20)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_QueryPerformanceCounter")
  state.asm = a.call_rax(state.asm)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "gc_lock_profile_clock_ok")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jmp(state.asm, "gc_lock_profile_clock_done")
  state.asm = a.mark(state.asm, "gc_lock_profile_clock_ok")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0x20)
  state.asm = a.mark(state.asm, "gc_lock_profile_clock_done")
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.ret(state.asm)
  return state
end function

/// Record count, total, maximum, maximum timestamp and 2 ms outliers.
/// RCX=category, RDX=duration ticks, R8=end tick; each category has one writer.
/// @param state Native runtime emitter state.
function emit_gc_lock_profile_record_function(state)
  state = ensure_gc_data(state)
  state.asm = a.mark(state.asm, "fn_gc_lock_profile_record")
  state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
  state.asm = a.jcc(state.asm, "e", "gc_lock_profile_record_done")
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 8)
  state.asm = a.jcc(state.asm, "ae", "gc_lock_profile_record_done")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rcx")
  state.asm = a.imul_r64_r64_imm(state.asm, "rcx", "rcx", 48)
  state.asm = a.lea_r64_rip(state.asm, "r9", "gc_lock_profile_data")
  state.asm = a.add_r64_r64(state.asm, "r9", "rcx")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r9", 0)
  state.asm = a.inc_r64(state.asm, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 0, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r9", 8)
  state.asm = a.add_r64_r64(state.asm, "rax", "rdx")
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 8, "rax")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r9", 16)
  state.asm = a.cmp_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.jcc(state.asm, "be", "gc_lock_profile_max_done")
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 16, "rdx")
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 24, "r8")
  state.asm = a.mark(state.asm, "gc_lock_profile_max_done")
  state.asm = a.imul_r64_r64_imm(state.asm, "r10", "rdx", 500)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_lock_profile_frequency")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "gc_lock_profile_record_done")
  state.asm = a.cmp_r64_r64(state.asm, "r10", "rax")
  state.asm = a.jcc(state.asm, "b", "gc_lock_profile_record_done")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r9", 32)
  state.asm = a.inc_r64(state.asm, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 32, "rax")
  state.asm = a.mov_membase_disp_r64(state.asm, "r9", 40, "r8")
  // Keep the last sixteen >=2 ms events per category without allocating.
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.dec_r64(state.asm, "r10")
  state.asm = a.and_r64_imm(state.asm, "r10", 15)
  state.asm = a.shl_r64_imm8(state.asm, "r10", 4)
  state.asm = a.imul_r64_r64_imm(state.asm, "r11", "r11", 256)
  state.asm = a.lea_r64_rip(state.asm, "rax", "gc_lock_profile_outliers")
  state.asm = a.add_r64_r64(state.asm, "rax", "r11")
  state.asm = a.add_r64_r64(state.asm, "rax", "r10")
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", 0, "rdx")
  state.asm = a.mov_membase_disp_r64(state.asm, "rax", 8, "r8")
  state.asm = a.mark(state.asm, "gc_lock_profile_record_done")
  state.asm = a.ret(state.asm)
  return state
end function

/// Read a lock-profile scalar independently of gc_stat().
/// @param state Native runtime emitter state.
function emit_gc_lock_stat_function(state)
  state.asm = a.mark(state.asm, "fn_gc_lock_stat")
  if not _heap_cfg_get_bool(state, "gc_lock_profile", false) then
    state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
    state.asm = a.ret(state.asm)
    return state
  end if
  state = ensure_gc_data(state)
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 1)
  state.asm = a.jcc(state.asm, "ne", "gc_lock_stat_invalid")
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  state.asm = a.test_r64_r64(state.asm, "rcx", "rcx")
  state.asm = a.jcc(state.asm, "ne", "gc_lock_stat_data")
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_lock_profile_frequency")
  state.asm = a.jmp(state.asm, "gc_lock_stat_return")
  state.asm = a.mark(state.asm, "gc_lock_stat_data")
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 190)
  state.asm = a.jcc(state.asm, "a", "gc_lock_stat_extended")
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 30)
  state.asm = a.jcc(state.asm, "a", "gc_lock_stat_outlier")
  state.asm = a.dec_r64(state.asm, "rcx")
  state.asm = a.jmp(state.asm, "gc_lock_stat_data_load")
  state.asm = a.mark(state.asm, "gc_lock_stat_extended")
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 208)
  state.asm = a.jcc(state.asm, "a", "gc_lock_stat_extended_outlier")
  state.asm = a.sub_r64_imm(state.asm, "rcx", 161)
  state.asm = a.jmp(state.asm, "gc_lock_stat_data_load")
  state.asm = a.mark(state.asm, "gc_lock_stat_extended_outlier")
  state.asm = a.cmp_r64_imm(state.asm, "rcx", 304)
  state.asm = a.jcc(state.asm, "a", "gc_lock_stat_invalid")
  state.asm = a.sub_r64_imm(state.asm, "rcx", 49)
  state.asm = a.jmp(state.asm, "gc_lock_stat_outlier_load")
  state.asm = a.mark(state.asm, "gc_lock_stat_data_load")
  state.asm = a.lea_r64_rip(state.asm, "r11", "gc_lock_profile_data")
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "rcx", 8, 0)
  state.asm = a.jmp(state.asm, "gc_lock_stat_return")
  state.asm = a.mark(state.asm, "gc_lock_stat_outlier")
  state.asm = a.sub_r64_imm(state.asm, "rcx", 31)
  state.asm = a.mark(state.asm, "gc_lock_stat_outlier_load")
  state.asm = a.lea_r64_rip(state.asm, "r11", "gc_lock_profile_outliers")
  state.asm = a.mov_r64_mem_bis(state.asm, "rax", "r11", "rcx", 8, 0)
  state.asm = a.mark(state.asm, "gc_lock_stat_return")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, 1)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, "gc_lock_stat_invalid")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.ret(state.asm)
  return state
end function

/// Read one diagnostic counter without allocation; invalid indices return void.
/// @param state Value supplied for `state`.
function emit_gc_stat_function(state)
  state = ensure_gc_data(state)
  lid = state.label_id
  state.label_id = state.label_id + 1
  done = "gc_stat_done_" + lid
  invalid = "gc_stat_invalid_" + lid
  state.asm = a.mark(state.asm, "fn_gc_stat")
  state.asm = a.mov_r64_r64(state.asm, "rax", "rcx")
  state.asm = a.and_r64_imm(state.asm, "rax", 7)
  state.asm = a.cmp_r64_imm(state.asm, "rax", 1)
  state.asm = a.jcc(state.asm, "ne", invalid)
  state.asm = a.sar_r64_imm8(state.asm, "rcx", 3)
  labels = _gc_stat_labels(state)
  for index = 0 to len(labels) - 1
    enabled = true
    if index >= 16 and index <= 21 and not _heap_cfg_get_bool(state, "gc_concurrent", false) then enabled = false end if
    if index >= 24 and (_heap_cfg_get_bool(state, "gc_concurrent", false) or (state.target != "linux-x64" and state.target != "windows-x64")) then enabled = false end if
    if enabled then
    next_label = "gc_stat_next_" + lid + "_" + index
    state.asm = a.cmp_r64_imm(state.asm, "rcx", index)
    state.asm = a.jcc(state.asm, "ne", next_label)
    state.asm = a.mov_rax_rip_qword(state.asm, labels[index])
    state.asm = a.shl_rax_imm8(state.asm, 3)
    state.asm = a.or_rax_imm8(state.asm, 1)
    state.asm = a.jmp(state.asm, done)
    state.asm = a.mark(state.asm, next_label)
    end if
  end for
  state.asm = a.mark(state.asm, invalid)
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, done)
  state.asm = a.ret(state.asm)
  return state
end function

/// Reports whether application code references diagnostic counters.
/// @internal
function _uses_gc_stats(state)
  requested = _heap_cfg_get_any(state, "gc_stats_requested")
  if typeof(requested) == "bool" then return requested end if
  // Direct calls and first-class builtin addresses precede the support tail.
  tracked = a.get_tracked_helpers(state.asm)
  for each helpers in [state.used_helpers, tracked]
    for each label in helpers
      if label == "fn_gc_stat" then return true end if
    end for
  end for
  return false
end function

/// Return the heap frontier offset, not reachable/live object bytes.
/// @param state Native runtime emitter state.
function emit_heap_bytes_used_function(state)
  state = ensure_gc_data(state)
  threaded_heap = state.native_threads_possible
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
  end if
  state.asm = a.mark(state.asm, "fn_heap_bytes_used")
  if threaded_heap then
    state.asm = a.sub_rsp_imm8(state.asm, 0x28)
    state.asm = a.call(state.asm, "fn_heap_enter")
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_ptr")
  state.asm = a.mov_r10_rax(state.asm)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.sub_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  if threaded_heap then
    state.asm = a.call(state.asm, "fn_heap_leave")
    state.asm = a.add_rsp_imm8(state.asm, 0x28)
  end if
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit heap bytes committed function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_heap_bytes_committed_function(state)
  state = ensure_gc_data(state)
  threaded_heap = state.native_threads_possible
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
  end if
  state.asm = a.mark(state.asm, "fn_heap_bytes_committed")
  if threaded_heap then
    state.asm = a.sub_rsp_imm8(state.asm, 0x28)
    state.asm = a.call(state.asm, "fn_heap_enter")
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.sub_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  if threaded_heap then
    state.asm = a.call(state.asm, "fn_heap_leave")
    state.asm = a.add_rsp_imm8(state.asm, 0x28)
  end if
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit heap bytes reserved function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_heap_bytes_reserved_function(state)
  state = ensure_gc_data(state)
  threaded_heap = state.native_threads_possible
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
  end if
  state.asm = a.mark(state.asm, "fn_heap_bytes_reserved")
  if threaded_heap then
    state.asm = a.sub_rsp_imm8(state.asm, 0x28)
    state.asm = a.call(state.asm, "fn_heap_enter")
  end if
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_reserve_end")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.sub_r64_r64(state.asm, "r10", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rax", "r10")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  if threaded_heap then
    state.asm = a.call(state.asm, "fn_heap_leave")
    state.asm = a.add_rsp_imm8(state.asm, 0x28)
  end if
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit heap free blocks function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_heap_free_blocks_function(state)
  if _heap_cfg_get_bool(state, "gc_concurrent", false) then return cgc.emit_heap_free_stat(state, false) end if
  state = ensure_gc_data(state)
  threaded_heap = state.native_threads_possible
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
  end if
  state.asm = a.mark(state.asm, "fn_heap_free_blocks")
  state.asm = a.push_r13(state.asm)
  if threaded_heap then
    state.asm = a.sub_rsp_imm8(state.asm, 0x20)
    state.asm = a.call(state.asm, "fn_heap_enter")
  end if

  state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_head")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")

  state.asm = a.mov_r64_imm64(state.asm, "r13", 200000)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "hfb_loop_" + lid
  l_done = "hfb_done_" + lid
  l_bad = "hfb_bad_" + lid

  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.cmp_r64_imm(state.asm, "r10", 0)
  state.asm = a.jcc(state.asm, "e", l_done)

  state.asm = a.dec_r64(state.asm, "r13")
  state.asm = a.jcc(state.asm, "z", l_bad)

  state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
  state.asm = a.jcc(state.asm, "b", l_bad)
  state.asm = a.cmp_r64_r64(state.asm, "r10", "r9")
  state.asm = a.jcc(state.asm, "ae", l_bad)

  state.asm = a.test_r64_imm32(state.asm, "r10", 7)
  state.asm = a.jcc(state.asm, "ne", l_bad)

  state.asm = a.inc_r32(state.asm, "r8d")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r10", c.GC_OFF_NEXT_FREE)
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_bad)
  state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  if threaded_heap then
    state.asm = a.call(state.asm, "fn_heap_leave")
    state.asm = a.add_rsp_imm8(state.asm, 0x20)
  end if
  state.asm = a.pop_r13(state.asm)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit heap free bytes function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_heap_free_bytes_function(state)
  if _heap_cfg_get_bool(state, "gc_concurrent", false) then return cgc.emit_heap_free_stat(state, true) end if
  state = ensure_gc_data(state)
  threaded_heap = state.native_threads_possible
  if threaded_heap then
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_enter")
    state.used_helpers = _append_unique(state.used_helpers, "fn_heap_leave")
  end if
  state.asm = a.mark(state.asm, "fn_heap_free_bytes")
  state.asm = a.push_r13(state.asm)
  if threaded_heap then
    state.asm = a.sub_rsp_imm8(state.asm, 0x20)
    state.asm = a.call(state.asm, "fn_heap_enter")
  end if

  state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_free_head")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rax")

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.mov_r64_r64(state.asm, "r9", "rax")

  state.asm = a.mov_r64_imm64(state.asm, "r13", 200000)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_loop = "hfb2_loop_" + lid
  l_done = "hfb2_done_" + lid
  l_bad = "hfb2_bad_" + lid

  state.asm = a.mark(state.asm, l_loop)
  state.asm = a.cmp_r64_imm(state.asm, "r10", 0)
  state.asm = a.jcc(state.asm, "e", l_done)

  state.asm = a.dec_r64(state.asm, "r13")
  state.asm = a.jcc(state.asm, "z", l_bad)

  state.asm = a.cmp_r64_r64(state.asm, "r10", "r11")
  state.asm = a.jcc(state.asm, "b", l_bad)
  state.asm = a.cmp_r64_r64(state.asm, "r10", "r9")
  state.asm = a.jcc(state.asm, "ae", l_bad)
  state.asm = a.test_r64_imm32(state.asm, "r10", 7)
  state.asm = a.jcc(state.asm, "ne", l_bad)

  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r10", 0)
  state.asm = a.and_r64_imm(state.asm, "rax", c.GC_BLOCK_SIZE_MASK)
  state.asm = a.add_r64_r64(state.asm, "r8", "rax")

  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r10", c.GC_OFF_NEXT_FREE)
  state.asm = a.jmp(state.asm, l_loop)

  state.asm = a.mark(state.asm, l_bad)
  state.asm = a.xor_r32_r32(state.asm, "r8d", "r8d")

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.mov_r64_r64(state.asm, "rax", "r8")
  state.asm = a.shl_rax_imm8(state.asm, 3)
  state.asm = a.or_rax_imm8(state.asm, c.TAG_INT)
  if threaded_heap then
    state.asm = a.call(state.asm, "fn_heap_leave")
    state.asm = a.add_rsp_imm8(state.asm, 0x20)
  end if
  state.asm = a.pop_r13(state.asm)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit emit heap grow function in the managed-memory runtime.
/// @param state Value supplied for `state`.
function emit_heap_grow_function(state)
  state = ensure_gc_data(state)
  state.asm = a.mark(state.asm, "fn_heap_grow")

  grow_min = _heap_cfg_get_int(state, "grow_min_bytes", HEAP_GROW_MIN)
  if typeof(grow_min) != "int" or grow_min <= 0 then grow_min = HEAP_GROW_MIN end if
  grow_min = t.align_up(grow_min, _heap_page_size(state))

  state.asm = a.push_rbx(state.asm)
  state.asm = a.push_r12(state.asm)
  state.asm = a.sub_rsp_imm8(state.asm, 0x28)

  lid = state.label_id
  state.label_id = state.label_id + 1
  l_ok = "hg_ok_" + lid
  l_bitmap_ok = "hg_bitmap_ok_" + lid
  l_bitmap_call = "hg_bitmap_call_" + lid
  l_call = "hg_call_" + lid
  l_fail = "hg_fail_" + lid
  l_done = "hg_done_" + lid
  l_use_min = "hg_use_min_" + lid

  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")

  state.asm = a.cmp_r64_r64(state.asm, "rcx", "r11")
  state.asm = a.jcc(state.asm, "be", l_ok)

  state.asm = a.mov_r64_r64(state.asm, "rdx", "rcx")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "r11")
  state.asm = a.add_r64_imm(state.asm, "rdx", _heap_page_size(state) - 1)
  state.asm = a.and_r64_imm(state.asm, "rdx", -_heap_page_size(state))

  // cmp r64, imm32 sign-extends; large quanta need a full-width operand.
  if grow_min <= 0x7FFFFFFF then
    state.asm = a.cmp_r64_imm(state.asm, "rdx", grow_min)
  else
    state.asm = a.mov_r64_imm64(state.asm, "r10", grow_min)
    state.asm = a.cmp_r64_r64(state.asm, "rdx", "r10")
  end if
  state.asm = a.jcc(state.asm, "ae", l_use_min)
  state.asm = a.mov_r64_imm64(state.asm, "rdx", grow_min)
  state.asm = a.mark(state.asm, l_use_min)

  state.asm = a.mov_r64_r64(state.asm, "rbx", "r11")
  state.asm = a.add_r64_r64(state.asm, "rbx", "rdx")

  // The growth quantum is a preference, not an extra reservation demand.
  // RCX still holds the actual requested end. Clamp the preferred end
  // only when the request itself fits; never commit beyond the reserve.
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_reserve_end")
  state.asm = a.cmp_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.jcc(state.asm, "a", l_fail)
  state.asm = a.cmp_r64_r64(state.asm, "rbx", "rax")
  state.asm = a.jcc(state.asm, "be", l_call)
  state.asm = a.mov_r64_r64(state.asm, "rbx", "rax")

  // Grow the bitmap first so GC metadata always covers committed heap pages.
  state.asm = a.mark(state.asm, l_call)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_base")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rbx")
  state.asm = a.sub_r64_r64(state.asm, "r10", "rax")
  state.asm = a.add_r64_imm(state.asm, "r10", 63)
  state.asm = a.shr_r64_imm8(state.asm, "r10", 6)
  state.asm = a.add_r64_imm(state.asm, "r10", _heap_page_size(state) - 1)
  state.asm = a.and_r64_imm(state.asm, "r10", -_heap_page_size(state))

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_base")
  state.asm = a.mov_r64_r64(state.asm, "r12", "rax")
  state.asm = a.add_r64_r64(state.asm, "r12", "r10")

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_end")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r12")
  state.asm = a.jcc(state.asm, "ae", l_bitmap_ok)

  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_reserve_end")
  state.asm = a.cmp_r64_r64(state.asm, "r12", "rax")
  state.asm = a.jcc(state.asm, "be", l_bitmap_call)
  state.asm = a.jmp(state.asm, l_fail)

  state.asm = a.mark(state.asm, l_bitmap_call)
  state.asm = a.mov_rax_rip_qword(state.asm, "gc_mark_bits_end")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "r12")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "rax")
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)

  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_fail)

  state.asm = a.mov_r64_r64(state.asm, "rax", "r12")
  state.asm = a.mov_rip_qword_rax(state.asm, "gc_mark_bits_end")

  state.asm = a.mark(state.asm, l_bitmap_ok)
  state.asm = a.mov_rax_rip_qword(state.asm, "heap_end")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rax")
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r11")
  state.asm = a.mov_r64_r64(state.asm, "rdx", "rbx")
  state.asm = a.sub_r64_r64(state.asm, "rdx", "r11")
  state.asm = a.mov_r8d_imm32(state.asm, 0x1000)
  state.asm = a.mov_r9d_imm32(state.asm, 0x04)
  state.asm = a.mov_rax_rip_qword(state.asm, "iat_VirtualAlloc")
  state.asm = a.call_rax(state.asm)

  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", l_fail)

  // Publish the heap-end cursor held in RBX.
  state.asm = a.mov_r64_r64(state.asm, "rax", "rbx")
  state.asm = a.mov_rip_qword_rax(state.asm, "heap_end")

  state.asm = a.mark(state.asm, l_ok)
  state.asm = a.xor_eax_eax(state.asm)
  state.asm = a.inc_r32(state.asm, "eax")
  state.asm = a.jmp(state.asm, l_done)

  state.asm = a.mark(state.asm, l_fail)
  state.asm = a.xor_eax_eax(state.asm)

  state.asm = a.mark(state.asm, l_done)
  state.asm = a.add_rsp_imm8(state.asm, 0x28)
  state.asm = a.pop_r12(state.asm)
  state.asm = a.pop_rbx(state.asm)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit cg memory init in the managed-memory runtime.
/// @param state Value supplied for `state`.
function cg_memory_init(state)
  return ensure_gc_data(state)
end function
