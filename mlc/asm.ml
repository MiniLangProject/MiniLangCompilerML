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

// Deterministic x86-64 encoder, label patcher and assembly-listing support.
//! Provides the mlc asm package.

package mlc.asm
import mlc.tools as t
import mlc.arm64_compat as ac

/// Deferred rel32 relocation from an instruction field to a named label.
struct AsmPatch
  /// Pos associated with `AsmPatch`.
  pos,
  /// Target associated with `AsmPatch`.
  target,
  /// Kind associated with `AsmPatch`.
  kind,
end struct

/// Named code offset in the materialized instruction stream.
struct AsmLabel
  /// Name associated with `AsmLabel`.
  name,
  /// Pos associated with `AsmLabel`.
  pos,
end struct

/// Paged instruction stream plus chunked labels, patches and call metadata.
struct AsmBuilder
  /// Buf associated with `AsmBuilder`.
  buf,
  /// Current logical size of `AsmBuilder`.
  size,
  /// Labels associated with `AsmBuilder`.
  labels,
  /// Labels chunks associated with `AsmBuilder`.
  labels_chunks,
  /// Labels tail associated with `AsmBuilder`.
  labels_tail,
  /// Patches chunks associated with `AsmBuilder`.
  patches_chunks,
  /// Patches tail associated with `AsmBuilder`.
  patches_tail,
  /// Deferred patches chunks associated with `AsmBuilder`.
  deferred_patches_chunks,
  /// Deferred patches tail associated with `AsmBuilder`.
  deferred_patches_tail,
  /// Calls chunks associated with `AsmBuilder`.
  calls_chunks,
  /// Calls tail associated with `AsmBuilder`.
  calls_tail,
  /// Chunk pages associated with `AsmBuilder`.
  chunk_pages,
  /// Chunk tail associated with `AsmBuilder`.
  chunk_tail,
  /// Chunk size associated with `AsmBuilder`.
  chunk_size,
  /// Buf valid associated with `AsmBuilder`.
  buf_valid,
  /// Before call live temps associated with `AsmBuilder`.
  before_call_live_temps,
  /// Tracked helpers associated with `AsmBuilder`.
  tracked_helpers,
  /// Label pos map associated with `AsmBuilder`.
  label_pos_map,
  /// Peephole last jump associated with `AsmBuilder`.
  peephole_last_jump,
  /// Peephole last push associated with `AsmBuilder`.
  peephole_last_push,
  /// Record calls associated with `AsmBuilder`.
  record_calls,
  /// Tracked helper map associated with `AsmBuilder`.
  tracked_helper_map,
  /// Active chunk associated with `AsmBuilder`.
  active_chunk,
  /// Active chunk index associated with `AsmBuilder`.
  active_chunk_index,
  /// Conditional relocation immediately before an unlabelled near JMP.
  peephole_prev_jump_patch,
  /// Last forward branch in the current unlabelled straight-line span.
  forward_branch,
  /// Source locations are recorded only for explicitly requested debug builds.
  debug_enabled,
  debug_locations,
  debug_functions,
  debug_next_id,
  /// Native instruction target and state; x64 retains the established pages.
  arch,
  native,
  arm64_serial,
  /// Optional FastMaps from data/code labels to local address slots (0 = empty).
  /// The module binder owns these qword slots; ordinary encodings stay unchanged.
  shared_data_slots,
  shared_call_slots,
end struct

/// Encoded general-purpose-register number, width and REX requirement.
struct GPR
  /// Id associated with `GPR`.
  id,
  /// Current logical size of `GPR`.
  size,
  /// Force rex associated with `GPR`.
  force_rex,
end struct

/// Encoded ModRM/SIB memory operand tail and extension bits.
struct EncMem
  /// Rex x associated with `EncMem`.
  rex_x,
  /// Rex b associated with `EncMem`.
  rex_b,
  /// Tail associated with `EncMem`.
  tail,
end struct

/// Track materialize keepalive compiler state.
_materialize_keepalive = 0

/// Encode or manage starts with text in the native x64 assembler.
/// @internal
function _starts_with_text(text, prefix)
  if typeof(text) != "string" then return false end if
  if typeof(prefix) != "string" then return false end if
  if len(prefix) <= 0 then return true end if
  if len(text) < len(prefix) then return false end if
  for i = 0 to len(prefix) - 1
    if text[i] != prefix[i] then return false end if
  end for
  return true
end function

/// Encode or manage array contains text in the native x64 assembler.
/// @internal
function _array_contains_text(arr, value)
  if typeof(arr) != "array" or len(arr) <= 0 then return false end if
  for i = 0 to len(arr) - 1
    if arr[i] == value then return true end if
  end for
  return false
end function

/// Encode or manage keepalive barrier in the native x64 assembler.
/// @internal
function _keepalive_barrier(value)
  return value
end function

/// Creates alloc zero bytes keepalive.
/// @internal
function _alloc_zero_bytes_keepalive(keepalive, size)
  return bytes(size, 0)
end function

/// Create an empty assembler with production-sized page and index capacities.
function newAsmBuilder()
  cs = 65536
  first_chunk = bytes(cs, 0)
  asm = AsmBuilder(bytes(0), 0, [], [], [], [], [], [], [], [], [], [], [first_chunk], cs, false, [], [], t.fastmap_new(256), [], [], true, t.fastmap_new(256), first_chunk, 0, 0, [], false, t.arr_chunk_new(256), t.arr_chunk_new(64), 0, "x64", 0, 0, 0, 0)
  return asm
end function

/// Code generation discovers runtime helpers separately and never consumes the complete call history. Avoid retaining one string for every emitted call in large monolithic builds while preserving call recording for assembler users.
function newCodegenAsmBuilder()
  asm = newAsmBuilder()
  asm.record_calls = false
  return asm
end function

/// Materialize unresolved and active patch chunks in deterministic order.
/// @param asm Value supplied for `asm`.
function get_patches(asm)
  if asm.arch == "arm64" then return ac.get_patches(asm) end if
  patch_out = t.arr_chunk_new(1024)
  deferred_count = t.arr_chunked_count(asm.deferred_patches_chunks, asm.deferred_patches_tail, 256)
  if deferred_count > 0 then
    for i = 0 to deferred_count - 1
      patch_out = t.arr_chunk_push(patch_out, t.arr_chunked_get(asm.deferred_patches_chunks, asm.deferred_patches_tail, i, 256, 0))
    end for
  end if
  active_count = t.arr_chunked_count(asm.patches_chunks, asm.patches_tail, 256)
  if active_count > 0 then
    for i = 0 to active_count - 1
      patch_out = t.arr_chunk_push(patch_out, t.arr_chunked_get(asm.patches_chunks, asm.patches_tail, i, 256, 0))
    end for
  end if
  return t.arr_chunk_finish(patch_out)
end function

/// Fold same-fragment x64 PC-relative patches after materialization while walking the assembler's paged patch storage directly. Returning only the unresolved records prevents object emission from first flattening millions of local patches into a second managed array.
/// @internal
function _fold_materialized_patch_set(asm, patch_chunks, patch_tail, out_b)
  patch_groups = t.arr_chunked_groups(patch_chunks, patch_tail)
  if len(patch_groups) <= 0 then return [asm, out_b] end if
  for group_i = 0 to len(patch_groups) - 1
    patch_group = patch_groups[group_i]
    if typeof(patch_group) == "array" and len(patch_group) > 0 then
      for patch_i = 0 to len(patch_group) - 1
        p = patch_group[patch_i]
        folded = false
        if typeof(p) == "struct" then
          patch_pos = try(p.pos)
          patch_target = try(p.target)
          patch_kind = try(p.kind)
          if typeof(patch_pos) == "int" and typeof(patch_target) == "string" and (patch_kind == "rel32" or patch_kind == "rip32") then
            target_pos = -1
            if typeof(asm.label_pos_map) == "struct" then
              target_pos = t.fastmap_get(asm.label_pos_map, patch_target, -1)
              if typeof(target_pos) != "int" then target_pos = -1 end if
            end if
            if target_pos >= 0 and patch_pos >= 0 and patch_pos + 3 < asm.size and typeof(asm.buf) == "bytes" then
              disp = target_pos - (patch_pos + 4)
              asm.buf[patch_pos] = disp & 0xFF
              asm.buf[patch_pos + 1] = (disp >> 8) & 0xFF
              asm.buf[patch_pos + 2] = (disp >> 16) & 0xFF
              asm.buf[patch_pos + 3] = (disp >> 24) & 0xFF
              folded = true
            end if
          end if
        end if
        if folded == false then out_b = t.arr_chunk_push(out_b, p) end if
      end for
    end if
  end for
  return [asm, out_b]
end function

/// Encode or manage materialize and fold local patches in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function materialize_and_fold_local_patches(asm)
  if asm.arch == "arm64" then return [ac.materialize(asm), ac.get_patches(asm)] end if
  asm.forward_branch = []
  asm = _materialize_buffer(asm)
  out_b = t.arr_chunk_new(64)
  r = _fold_materialized_patch_set(asm, asm.deferred_patches_chunks, asm.deferred_patches_tail, out_b)
  asm = r[0]
  r = _fold_materialized_patch_set(asm, asm.patches_chunks, asm.patches_tail, r[1])
  asm = r[0]
  // The caller owns the returned unresolved array; release the consumed
  // chunk roots before it serializes the object.
  asm.deferred_patches_chunks = []
  asm.deferred_patches_tail = []
  asm.patches_chunks = []
  asm.patches_tail = []
  return [asm, t.arr_chunk_finish(r[1])]
end function

/// Apply every currently resolvable rel32 patch and retain forward references.
/// @internal
function _resolve_patch_set(asm, patch_chunks, patch_tail, kept_chunks, kept_tail)
  patch_count = t.arr_chunked_count(patch_chunks, patch_tail, 256)
  if patch_count <= 0 then return [asm, kept_chunks, kept_tail] end if
  for i = 0 to patch_count - 1
    p = t.arr_chunked_get(patch_chunks, patch_tail, i, 256, 0)
    resolved = false
    patch_pos = try(p.pos)
    patch_target = try(p.target)
    if typeof(p) == "struct" and typeof(patch_pos) == "int" and typeof(patch_target) == "string" then
      target_pos = -1
      if typeof(asm.label_pos_map) == "struct" then
        target_pos = t.fastmap_get(asm.label_pos_map, patch_target, -1)
        if typeof(target_pos) != "int" then target_pos = -1 end if
      end if
      if target_pos >= 0 and patch_pos >= 0 and patch_pos + 3 < asm.size then
        disp = target_pos - (patch_pos + 4)
        b = t.u32(disp)
        asm = _set_chunk_byte(asm, patch_pos, b[0])
        asm = _set_chunk_byte(asm, patch_pos + 1, b[1])
        asm = _set_chunk_byte(asm, patch_pos + 2, b[2])
        asm = _set_chunk_byte(asm, patch_pos + 3, b[3])
        resolved = true
      end if
    end if
    if resolved == false then
      app = t.arr_chunked_push(kept_chunks, kept_tail, p, 256)
      kept_chunks = app[0]
      kept_tail = app[1]
    end if
  end for
  return [asm, kept_chunks, kept_tail]
end function

/// Encode or manage resolve defined patches in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function resolve_defined_patches(asm)
  if asm.arch == "arm64" then return asm end if
  asm.forward_branch = []
  // Resolve only patches emitted since the previous phase. Forward targets
  // move to a deferred generation instead of being scanned again after every
  // 128 functions. This keeps large-program code generation linear.
  r = _resolve_patch_set(asm, asm.patches_chunks, asm.patches_tail, asm.deferred_patches_chunks, asm.deferred_patches_tail)
  asm = r[0]
  asm.deferred_patches_chunks = r[1]
  asm.deferred_patches_tail = r[2]
  asm.patches_chunks = []
  asm.patches_tail = []
  asm.buf_valid = false
  return asm
end function

/// Encode or manage resolve all defined patches in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function resolve_all_defined_patches(asm)
  if asm.arch == "arm64" then return asm end if
  asm.forward_branch = []
  // Once helper labels have been emitted, revisit deferred forward references
  // exactly once. Only PE-section/data/IAT relocations remain pending.
  r = _resolve_patch_set(asm, asm.deferred_patches_chunks, asm.deferred_patches_tail, [], [])
  asm = r[0]
  r = _resolve_patch_set(asm, asm.patches_chunks, asm.patches_tail, r[1], r[2])
  asm = r[0]
  asm.deferred_patches_chunks = r[1]
  asm.deferred_patches_tail = r[2]
  asm.patches_chunks = []
  asm.patches_tail = []
  asm.buf_valid = false
  return asm
end function

/// Returns get calls.
/// @param asm Value supplied for `asm`.
function get_calls(asm)
  return t.arr_chunked_finish(asm.calls_chunks, asm.calls_tail)
end function

/// Returns get labels.
/// @param asm Value supplied for `asm`.
function get_labels(asm)
  if asm.arch == "arm64" then
    native = asm.native
    result = array(native.label_count, void)
    i = 0
    while i < native.label_count
      result[i] = ac.NativeLabel(native.label_names[i], native.label_offsets[i])
      i = i + 1
    end while
    return result
  end if
  if typeof(asm.labels) == "array" and len(asm.labels) > 0 then
    return asm.labels
  end if
  return t.arr_chunked_finish(asm.labels_chunks, asm.labels_tail)
end function

/// Releases or resets clear calls.
/// @param asm Value supplied for `asm`.
function clear_calls(asm)
  asm.calls_chunks = []
  asm.calls_tail = []
  return asm
end function

/// Releases or resets clear tracked helpers.
/// @param asm Value supplied for `asm`.
function clear_tracked_helpers(asm)
  asm.tracked_helpers = []
  asm.tracked_helper_map = t.fastmap_new(256)
  return asm
end function

/// Returns get tracked helpers.
/// @param asm Value supplied for `asm`.
function get_tracked_helpers(asm)
  return asm.tracked_helpers
end function

/// Encode or manage patch push in the native x64 assembler.
/// @internal
function _patch_push(asm, patch)
  app = t.arr_chunked_push(asm.patches_chunks, asm.patches_tail, patch, 256)
  asm.patches_chunks = app[0]
  asm.patches_tail = app[1]
  return asm
end function

/// Encode or manage call push in the native x64 assembler.
/// @internal
function _call_push(asm, label)
  app = t.arr_chunked_push(asm.calls_chunks, asm.calls_tail, label, 256)
  asm.calls_chunks = app[0]
  asm.calls_tail = app[1]
  return asm
end function

/// Encode or manage track helper label in the native x64 assembler.
/// @internal
function _track_helper_label(asm, label)
  if typeof(label) != "string" or label == "" then return asm end if
  if _starts_with_text(label, "fn_") == false then return asm end if
  if _starts_with_text(label, "fn_user_") then return asm end if
  if _starts_with_text(label, "fn_extern_") then return asm end if
  // Per-function return/defer targets share the fn_ prefix with runtime
  // helpers, but they are ordinary labels in the current text fragment.
  // Tracking them as helpers makes large programs feed thousands of local
  // labels into the iterative support-tail emitter.
  if _starts_with_text(label, "fn_ret_") then return asm end if
  if _starts_with_text(label, "fn_defer_") then return asm end if
  if typeof(asm.tracked_helpers) != "array" then asm.tracked_helpers = [] end if
  if typeof(asm.tracked_helper_map) != "struct" then
    asm.tracked_helper_map = t.fastmap_new(256)
    if len(asm.tracked_helpers) > 0 then
      for i = 0 to len(asm.tracked_helpers) - 1
        existing = asm.tracked_helpers[i]
        if typeof(existing) == "string" then
          asm.tracked_helper_map = t.fastmap_set(asm.tracked_helper_map, existing, 1)
        end if
      end for
    end if
  end if
  if t.fastmap_has(asm.tracked_helper_map, label) == false then
    asm.tracked_helpers = asm.tracked_helpers + [label]
    asm.tracked_helper_map = t.fastmap_set(asm.tracked_helper_map, label, 1)
  end if
  return asm
end function

/// Encode or manage spill before call in the native x64 assembler.
/// @internal
function _spill_before_call(asm)
  live = asm.before_call_live_temps
  if typeof(live) != "array" or len(live) <= 0 then return asm end if
  for i = 0 to len(live) - 1
    tmp = live[i]
    if typeof(tmp) != "struct" then continue end if
    if typeof(tmp.reg) != "string" or tmp.reg == "" then continue end if
    if typeof(tmp.dirty) != "bool" or tmp.dirty == false then continue end if
    asm = mov_membase_disp_r64(asm, "rsp", tmp.off, tmp.reg)
    tmp.dirty = false
  end for
  return asm
end function

/// Encode or manage label push in the native x64 assembler.
/// @internal
function _label_push(asm, label)
  app = t.arr_chunked_push(asm.labels_chunks, asm.labels_tail, label, 256)
  asm.labels_chunks = app[0]
  asm.labels_tail = app[1]
  return asm
end function

/// Encode or manage label index in the native x64 assembler.
/// @internal
function _label_index(labels, name)
  if len(labels) <= 0 then return -1 end if
  for i = 0 to len(labels) - 1
    if labels[i].name == name then return i end if
  end for
  return -1
end function

/// Encode or manage label pos in the native x64 assembler.
/// @internal
function _label_pos(labels, name)
  idx = _label_index(labels, name)
  if idx < 0 then return -1 end if
  return labels[idx].pos
end function

/// Encode or manage rid any in the native x64 assembler.
/// @internal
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

/// Reports whether is r8 name.
/// @internal
function inline _is_r8_name(name as string) returns bool
  return name == "al" or name == "cl" or name == "dl" or name == "bl" or name == "spl" or name == "bpl" or name == "sil" or name == "dil" or name == "r8b" or name == "r9b" or name == "r10b" or name == "r11b" or name == "r12b" or name == "r13b" or name == "r14b" or name == "r15b"
end function

/// Reports whether is r32 name.
/// @internal
function inline _is_r32_name(name as string) returns bool
  return name == "eax" or name == "ecx" or name == "edx" or name == "ebx" or name == "esp" or name == "ebp" or name == "esi" or name == "edi" or name == "r8d" or name == "r9d" or name == "r10d" or name == "r11d" or name == "r12d" or name == "r13d" or name == "r14d" or name == "r15d"
end function

/// Recognize full-width GPRs without accepting their byte/dword aliases.
/// @internal
function inline _is_r64_name(name as string) returns bool
  return _rid_any(name) >= 0 and not _is_r8_name(name) and not _is_r32_name(name)
end function

/// Reports whether is force rex 8.
/// @internal
function inline _is_force_rex_8(name as string) returns bool
  return name == "spl" or name == "bpl" or name == "sil" or name == "dil"
end function

/// Encode or manage byte at in the native x64 assembler.
/// @internal
function _byte_at(asm, idx)
  if typeof(idx) != "int" or idx < 0 or idx >= asm.size then return -1 end if
  ci = idx >> 16
  off = idx & 0xFFFF
  pi = ci >> 8
  po = ci & 0xFF
  if pi < len(asm.chunk_pages) then
    pg = asm.chunk_pages[pi]
    if typeof(pg) == "array" and po >= 0 and po < len(pg) then
      ch = pg[po]
      if typeof(ch) == "bytes" and off >= 0 and off < len(ch) then return ch[off] end if
    end if
  else
    ti = ci - (len(asm.chunk_pages) << 8)
    if typeof(asm.chunk_tail) == "array" then
      if ti >= 0 and ti < len(asm.chunk_tail) and typeof(asm.chunk_tail[ti]) == "bytes" then
        ch2 = asm.chunk_tail[ti]
        if off >= 0 and off < len(ch2) then return ch2[off] end if
      end if
    else
      if typeof(asm.chunk_tail) == "struct" and typeof(asm.chunk_tail.data) == "array" then
        tn = t.arr_chunk_tail_len(asm.chunk_tail)
        if ti >= 0 and ti < tn and typeof(asm.chunk_tail.data[ti]) == "bytes" then
          ch3 = asm.chunk_tail.data[ti]
          if off >= 0 and off < len(ch3) then return ch3[off] end if
        end if
      end if
    end if
  end if
  return -1
end function

/// Encode or manage patches replace in the native x64 assembler.
/// @internal
function _patches_replace(asm, patches)
  asm.patches_chunks = []
  asm.patches_tail = []
  asm.deferred_patches_chunks = []
  asm.deferred_patches_tail = []
  if typeof(patches) != "array" then return asm end if
  for i = 0 to len(patches) - 1
    asm = _patch_push(asm, patches[i])
  end for
  return asm
end function

/// Releases or resets remove patch at.
/// @internal
function _remove_patch_at(asm, idx)
  patches = get_patches(asm)
  if typeof(patches) != "array" then return asm end if
  if idx < 0 or idx >= len(patches) then return asm end if
  kept = []
  for i = 0 to len(patches) - 1
    if i != idx then
      kept = kept + [patches[i]]
    end if
  end for
  return _patches_replace(asm, kept)
end function

/// Encode or manage last patch in the native x64 assembler.
/// @internal
function _last_patch(asm)
  tn = t.arr_chunk_tail_len(asm.patches_tail)
  if tn > 0 then return t.arr_chunk_tail_get(asm.patches_tail, tn - 1, 0) end if
  count = t.arr_chunked_count(asm.patches_chunks, asm.patches_tail, 256)
  return t.arr_chunked_get(asm.patches_chunks, asm.patches_tail, count - 1, 256, 0)
end function

/// Encode or manage drop last patch in the native x64 assembler.
/// @internal
function _drop_last_patch(asm)
  parts = t.arr_chunked_pop(asm.patches_chunks, asm.patches_tail, 256)
  asm.patches_chunks = parts[0]
  asm.patches_tail = parts[1]
  return asm
end function

/// Encode or manage chunk count in the native x64 assembler.
/// @internal
function _chunk_count(asm)
  n = 0
  if typeof(asm.chunk_pages) == "array" then n = n + (len(asm.chunk_pages) << 8) end if
  n = n + t.arr_chunk_tail_len(asm.chunk_tail)
  return n
end function

/// Encode or manage chunk get in the native x64 assembler.
/// @internal
function _chunk_get(asm, idx)
  if typeof(asm.active_chunk) == "bytes" and asm.active_chunk_index == idx then
    return asm.active_chunk
  end if
  pi = idx >> 8
  po = idx & 0xFF
  if pi < len(asm.chunk_pages) then
    pg = asm.chunk_pages[pi]
    return pg[po]
  end if
  ti = idx - (len(asm.chunk_pages) << 8)
  if typeof(asm.chunk_tail) == "array" then
    if ti >= 0 and ti < len(asm.chunk_tail) and typeof(asm.chunk_tail[ti]) == "bytes" then
      return asm.chunk_tail[ti]
    end if
  else
    if typeof(asm.chunk_tail) == "struct" and typeof(asm.chunk_tail.data) == "array" then
      tn = t.arr_chunk_tail_len(asm.chunk_tail)
      if ti >= 0 and ti < tn and typeof(asm.chunk_tail.data[ti]) == "bytes" then
        return asm.chunk_tail.data[ti]
      end if
    end if
  end if
  cs = asm.chunk_size
  if typeof(cs) != "int" or cs <= 0 then cs = 65536 end if
  return bytes(cs, 0)
end function

/// Encode or manage chunk set in the native x64 assembler.
/// @internal
function _chunk_set(asm, idx, chunk)
  asm.active_chunk = chunk
  asm.active_chunk_index = idx
  pi = idx >> 8
  po = idx & 0xFF
  if pi < len(asm.chunk_pages) then
    pg = asm.chunk_pages[pi]
    pg[po] = chunk
    asm.chunk_pages[pi] = pg
    return asm
  end if
  ti = idx - (len(asm.chunk_pages) << 8)
  asm.chunk_tail = t.arr_chunk_tail_set(asm.chunk_tail, ti, chunk)
  return asm
end function

/// Encode or manage chunk push in the native x64 assembler.
/// @internal
function _chunk_push(asm, chunk)
  app = t.arr_chunked_push(asm.chunk_pages, asm.chunk_tail, chunk, 256)
  asm.chunk_pages = app[0]
  asm.chunk_tail = app[1]
  return asm
end function

/// Materialization releases the paged backing store to reduce compiler peak memory. Recreate it lazily if a caller later resumes emission or patching. This keeps materialize() reusable without retaining both representations.
/// @internal
function _restore_materialized_chunks(asm)
  if typeof(asm) != "struct" or asm.buf_valid == false then return asm end if
  if typeof(asm.buf) != "bytes" or typeof(asm.size) != "int" or asm.size <= 0 then return asm end if
  cs = asm.chunk_size
  if typeof(cs) != "int" or cs <= 0 then cs = 65536 end if
  want_chunks = asm.size >> 16
  if (asm.size & 0xFFFF) != 0 then want_chunks = want_chunks + 1 end if
  if _chunk_count(asm) >= want_chunks then return asm end if

  asm.chunk_pages = []
  asm.chunk_tail = []
  src = 0
  ci = 0
  while src < asm.size
    chunk = bytes(cs, 0)
    take = asm.size - src
    if take > cs then take = cs end if
    copyBytes(chunk, 0, asm.buf, src, take)
    asm = _chunk_push(asm, chunk)
    asm.active_chunk = chunk
    asm.active_chunk_index = ci
    src = src + take
    ci = ci + 1
  end while
  return asm
end function

/// Encode or manage ensure capacity in the native x64 assembler.
/// @internal
function _ensure_capacity(asm, need)
  if need <= 0 then return asm end if
  // Normal emission keeps buf_valid false, so the hot capacity path avoids a
  // helper call unless a compact materialized snapshot is actually present.
  if asm.buf_valid then asm = _restore_materialized_chunks(asm) end if
  cs = asm.chunk_size
  if typeof(cs) != "int" or cs <= 0 then
    cs = 65536
    asm.chunk_size = cs
  end if
  if typeof(asm.chunk_pages) != "array" then asm.chunk_pages = [] end if
  if typeof(asm.chunk_tail) != "array" and typeof(asm.chunk_tail) != "struct" then asm.chunk_tail = [] end if

  want_chunks = need >> 16
  if (need & 0xFFFF) != 0 then want_chunks = want_chunks + 1 end if
  while _chunk_count(asm) < want_chunks
    asm = _chunk_push(asm, bytes(cs, 0))
  end while
  return asm
end function

/// Updates set chunk byte.
/// @internal
function _set_chunk_byte(asm, idx, value)
  asm = _ensure_capacity(asm, asm.size)
  ci = idx >> 16
  off = idx & 0xFFFF
  ch = _chunk_get(asm, ci)
  ch[off] = value & 0xFF
  asm = _chunk_set(asm, ci, ch)
  asm.buf_valid = false
  return asm
end function

/// Encode or manage materialize buffer in the native x64 assembler.
/// @internal
function _materialize_buffer(asm)
  if asm.arch == "arm64" then return ac.materialize(asm) end if
  /// Current materialize keepalive used by this routine.
  /// @internal
  global _materialize_keepalive
  if typeof(asm.buf) == "bytes" and asm.buf_valid and len(asm.buf) == asm.size then
    return asm
  end if
  if asm.size <= 0 then
    asm.buf = bytes(0)
    asm.buf_valid = true
    return asm
  end if

  _materialize_keepalive = asm
  asm = _ensure_capacity(asm, asm.size)
  asm_keep = asm
  _materialize_keepalive = asm_keep
  asm_keep = _keepalive_barrier(asm_keep)
  chunk_n = _chunk_count(asm_keep)
  if chunk_n < 0 then return asm_keep end if
  size0 = asm_keep.size
  buf_out = _alloc_zero_bytes_keepalive(asm_keep, size0)
  asm = asm_keep
  if typeof(_materialize_keepalive) == "struct" then asm = _materialize_keepalive end if
  cs = asm.chunk_size
  dst = 0
  ci = 0
  cn = _chunk_count(asm)
  while dst < asm.size and ci < cn
    ch = _chunk_get(asm, ci)
    take = cs
    left = asm.size - dst
    if left < take then take = left end if
    for j = 0 to take - 1
      buf_out[dst + j] = ch[j]
    end for
    dst = dst + take
    ci = ci + 1
  end while
  asm.buf = buf_out
  asm.buf_valid = true
  asm.chunk_pages = []
  asm.chunk_tail = []
  asm.active_chunk = bytes(0)
  asm.active_chunk_index = -1
  _materialize_keepalive = 0
  return asm
end function

/// Encode or manage emit in the native x64 assembler.
/// @internal
function _emit(asm, b)
  if asm.arch == "arm64" then return ac.emit(asm, b) end if
  if typeof(b) != "bytes" or len(b) <= 0 then return asm end if
  need = asm.size + len(b)
  asm = _ensure_capacity(asm, need)
  src = 0
  dst = asm.size
  cs = asm.chunk_size
  while src < len(b)
    ci = dst >> 16
    off = dst & 0xFFFF
    ch = _chunk_get(asm, ci)
    take = cs - off
    left = len(b) - src
    if left < take then take = left end if
    for j = 0 to take - 1
      ch[off + j] = b[src + j]
    end for
    asm = _chunk_set(asm, ci, ch)
    dst = dst + take
    src = src + take
  end while
  asm.size = need
  asm.buf_valid = false
  return asm
end function

/// Align a counted-loop header without allowing an earlier forward branch to
/// move it afterwards. Include the canonical stream base of an MLO fragment;
/// its local byte offset alone need not be aligned. Padding is entry-only.
/// @param asm Assembler whose next instruction begins a counted loop.
/// @param stream_base Canonical byte origin of this fragment in the final code stream.
/// @param alignment Loop instruction boundary in bytes.
function align_loop(asm, stream_base, alignment = 16)
  if asm.arch == "arm64" then
    ac.align_loop(asm, stream_base, alignment)
    return ac.sync(asm)
  end if
  asm.forward_branch = []
  padding = (alignment - ((pos(asm) + stream_base) % alignment)) % alignment
  if padding > 0 then asm = _emit(asm, bytes(padding, 144)) end if
  return asm
end function

/// Encode or manage emit8 in the native x64 assembler.
/// @internal
function _emit8(asm, x)
  if asm.arch == "arm64" then return ac._fail(asm, "Raw x64 emission is not an ARM64 macro operation") end if
  dst = asm.size
  need = dst + 1
  if asm.buf_valid or (dst & 0xFFFF) == 0 then
    asm = _ensure_capacity(asm, need)
  end if
  ci = dst >> 16
  off = dst & 0xFFFF
  ch = asm.active_chunk
  if typeof(ch) != "bytes" or asm.active_chunk_index != ci then
    ch = _chunk_get(asm, ci)
    asm.active_chunk = ch
    asm.active_chunk_index = ci
  end if
  ch[off] = x & 0xFF
  asm.active_chunk = ch
  asm.size = need
  asm.buf_valid = false
  return asm
end function

/// Encode or manage materialize in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function materialize(asm)
  if asm.arch == "arm64" then return ac.materialize(asm) end if
  return _materialize_buffer(asm)
end function

/// Encode or manage emit32 in the native x64 assembler.
/// @internal
function _emit32(asm, x)
  if asm.arch == "arm64" then return ac._fail(asm, "Raw x64 emission is not an ARM64 macro operation") end if
  dst = asm.size
  need = dst + 4
  asm = _ensure_capacity(asm, need)
  ci = dst >> 16
  off = dst & 0xFFFF
  if off <= 0xFFFC then
    ch = _chunk_get(asm, ci)
#if TARGET_ARCH == "x64"
    asm unsafe x64(inout ch as bytes, in off as int, in x as int)
      mov dword [ch.data + off], x
    end asm
#else
    ch[off] = x & 0xFF
    ch[off + 1] = (x >> 8) & 0xFF
    ch[off + 2] = (x >> 16) & 0xFF
    ch[off + 3] = (x >> 24) & 0xFF
#endif
    asm = _chunk_set(asm, ci, ch)
    asm.size = need
    asm.buf_valid = false
    return asm
  end if
  asm = _emit8(asm, x & 0xFF)
  asm = _emit8(asm, (x >> 8) & 0xFF)
  asm = _emit8(asm, (x >> 16) & 0xFF)
  return _emit8(asm, (x >> 24) & 0xFF)
end function

/// Add a relocation owned by a separately assembled fragment. This keeps large parent assemblers out of the fragment's per-instruction update path.
/// @param asm Value supplied for `asm`.
/// @param position Value supplied for `position`.
/// @param label Value supplied for `label`.
/// @param kind Value supplied for `kind`.
function add_patch(asm, position, label, kind)
  return _patch_push(asm, AsmPatch(position, label, kind))
end function

/// Encode or manage emit64 in the native x64 assembler.
/// @internal
function _emit64(asm, x)
  if asm.arch == "arm64" then return ac._fail(asm, "Raw x64 emission is not an ARM64 macro operation") end if
  dst = asm.size
  need = dst + 8
  asm = _ensure_capacity(asm, need)
  ci = dst >> 16
  off = dst & 0xFFFF
  if off <= 0xFFF8 then
    ch = _chunk_get(asm, ci)
    ch[off] = x & 0xFF
    ch[off + 1] = (x >> 8) & 0xFF
    ch[off + 2] = (x >> 16) & 0xFF
    ch[off + 3] = (x >> 24) & 0xFF
    ch[off + 4] = (x >> 32) & 0xFF
    ch[off + 5] = (x >> 40) & 0xFF
    ch[off + 6] = (x >> 48) & 0xFF
    ch[off + 7] = (x >> 56) & 0xFF
    asm = _chunk_set(asm, ci, ch)
    asm.size = need
    asm.buf_valid = false
    return asm
  end if
  for i = 0 to 7
    asm = _emit8(asm, (x >> (i * 8)) & 0xFF)
  end for
  return asm
end function

/// Encode or manage pos in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @returns The resulting `int` value.
function pos(asm as struct) returns int
  return asm.size
end function

/// Encode or manage emit rex in the native x64 assembler.
/// @internal
function _emit_rex(asm, w, r, x, b, force)
  if (w | r | x | b) == 0 and force == false then
    return asm
  end if
  v = 0x40 |((w & 1) << 3) |((r & 1) << 2) |((x & 1) << 1) |(b & 1)
  return _emit8(asm, v)
end function

/// Encode or manage emit modrm in the native x64 assembler.
/// @internal
function _emit_modrm(asm, mod, reg, rm)
  v = ((mod & 3) << 6) |((reg & 7) << 3) |(rm & 7)
  return _emit8(asm, v)
end function

/// Encode or manage modrm byte in the native x64 assembler.
/// @internal
function _modrm_byte(mod as int, reg as int, rm as int) returns int
  return ((mod & 3) << 6) |((reg & 7) << 3) |(rm & 7)
end function

/// Encode or manage sib byte in the native x64 assembler.
/// @internal
function _sib_byte(scale as int, index as int, base as int) returns int
  return ((scale & 3) << 6) |((index & 7) << 3) |(base & 7)
end function

/// Encode or manage fits i8 in the native x64 assembler.
/// @internal
function _fits_i8(x as int) returns bool
  return x >= -128 and x <= 127
end function

/// Encode or manage emit bytes u8 in the native x64 assembler.
/// @internal
function _emit_bytes_u8(v)
  b = bytes(1, 0)
  b[0] = v & 0xFF
  return b
end function

/// Emit ModRM/SIB and displacement directly, without temporary byte buffers.
/// REX and opcode bytes belong to the caller. RBP/R13 require disp8=0, and
/// RSP/R12 require a no-index SIB even when there is no displacement.
/// @internal
function _emit_mem_tail(asm, reg_field, base_id, disp)
  base_lo = base_id & 7
  mod = 0
  if disp != 0 or base_lo == 5 then
    mod = 2
    if _fits_i8(disp) then mod = 1 end if
  end if
  asm = _emit8(asm, _modrm_byte(mod, reg_field, base_lo))
  if base_lo == 4 then
    asm = _emit8(asm, _sib_byte(0, 4, base_lo))
  end if
  if mod == 1 then asm = _emit8(asm, disp) end if
  if mod == 2 then asm = _emit32(asm, disp) end if
  return asm
end function

/// Converts encode mem.
/// @internal
function _encode_mem(reg_field, base_id, disp)
  base_lo = base_id & 7
  rex_b = 0
  if base_id >= 8 then rex_b = 1 end if
  rex_x = 0

  use_sib = false
  if base_lo == 4 then use_sib = true end if

  mod = 0
  disp_bytes = bytes(0)
  if disp == 0 and base_lo != 5 then
    mod = 0
  else
    if _fits_i8(disp) then
      mod = 1
      disp_bytes = _emit_bytes_u8(disp)
    else
      mod = 2
      disp_bytes = t.u32(disp)
    end if
  end if

  if disp == 0 and base_lo == 5 then
    mod = 1
    disp_bytes = bytes(1, 0)
  end if

  tail = bytes(0)
  if use_sib then
    modrm = _modrm_byte(mod, reg_field, 4)
    sib = _sib_byte(0, 4, base_lo)
    tail = _emit_bytes_u8(modrm) + _emit_bytes_u8(sib) + disp_bytes
  else
    modrm = _modrm_byte(mod, reg_field, base_lo)
    tail = _emit_bytes_u8(modrm) + disp_bytes
  end if
  return EncMem(rex_x, rex_b, tail)
end function

/// Encode or manage scale bits in the native x64 assembler.
/// @internal
function _scale_bits(scale)
  if scale == 1 then return 0 end if
  if scale == 2 then return 1 end if
  if scale == 4 then return 2 end if
  if scale == 8 then return 3 end if
  return error(1, "Invalid SIB scale: " + scale)
end function

/// Append a validated indexed address without an EncMem or byte concatenations.
/// REX/opcode emission and index validation belong to the instruction emitter.
/// @internal
function _emit_mem_bis_tail(asm, reg_field, base_id, index_id, scale_bits, disp)
  base_lo = base_id & 7
  mod = 0
  if disp != 0 or base_lo == 5 then
    mod = 2
    if _fits_i8(disp) then mod = 1 end if
  end if
  asm = _emit8(asm, _modrm_byte(mod, reg_field, 4))
  asm = _emit8(asm, _sib_byte(scale_bits, index_id & 7, base_lo))
  if mod == 1 then asm = _emit8(asm, disp) end if
  if mod == 2 then asm = _emit32(asm, disp) end if
  return asm
end function

/// Encode an independent memory operand for external users and regression oracles.
/// @internal
function _encode_mem_bis(reg_field, base_id, index_id, scale, disp)
  base_lo = base_id & 7
  idx_lo = index_id & 7
  rex_b = 0
  if base_id >= 8 then rex_b = 1 end if
  rex_x = 0
  if index_id >= 8 then rex_x = 1 end if
  if idx_lo == 4 then
    return error(1, "SIB index cannot be rsp/r12")
  end if

  mod = 0
  disp_bytes = bytes(0)
  if disp == 0 and base_lo != 5 then
    mod = 0
  else
    if _fits_i8(disp) then
      mod = 1
      disp_bytes = _emit_bytes_u8(disp)
    else
      mod = 2
      disp_bytes = t.u32(disp)
    end if
  end if

  if disp == 0 and base_lo == 5 then
    mod = 1
    disp_bytes = bytes(1, 0)
  end if

  modrm = _modrm_byte(mod, reg_field, 4)
  sib = _sib_byte(_scale_bits(scale), idx_lo, base_lo)
  tail = _emit_bytes_u8(modrm) + _emit_bytes_u8(sib) + disp_bytes
  return EncMem(rex_x, rex_b, tail)
end function

/// Encode or manage vex3 in the native x64 assembler.
/// @internal
function _vex3(m, w, vvvv, l, pp, r, x, b)
  rb = 1
  if r != 0 then rb = 0 end if
  xb = 1
  if x != 0 then xb = 0 end if
  bb = 1
  if b != 0 then bb = 0 end if
  b1 = (rb << 7) |(xb << 6) |(bb << 5) |(m & 0x1F)
  v_field = 0xF
  if vvvv == void then
    v_field = 0xF
  else
    v_field = 0xF ^ (vvvv & 0xF)
  end if
  b2 = ((w & 1) << 7) |(v_field << 3) |((l & 1) << 2) |(pp & 0x3)
  return _emit_bytes_u8(0xC4) + _emit_bytes_u8(b1) + _emit_bytes_u8(b2)
end function

/// Encode or manage xmm id in the native x64 assembler.
/// @internal
function _xmm_id(name)
  if name == "xmm0" then return 0 end if
  if name == "xmm1" then return 1 end if
  if name == "xmm2" then return 2 end if
  if name == "xmm3" then return 3 end if
  if name == "xmm4" then return 4 end if
  if name == "xmm5" then return 5 end if
  if name == "xmm6" then return 6 end if
  if name == "xmm7" then return 7 end if
  if name == "xmm8" then return 8 end if
  if name == "xmm9" then return 9 end if
  if name == "xmm10" then return 10 end if
  if name == "xmm11" then return 11 end if
  if name == "xmm12" then return 12 end if
  if name == "xmm13" then return 13 end if
  if name == "xmm14" then return 14 end if
  if name == "xmm15" then return 15 end if
  return -1
end function

/// Encode or manage ymm id in the native x64 assembler.
/// @internal
function _ymm_id(name)
  if name == "ymm0" then return 0 end if
  if name == "ymm1" then return 1 end if
  if name == "ymm2" then return 2 end if
  if name == "ymm3" then return 3 end if
  if name == "ymm4" then return 4 end if
  if name == "ymm5" then return 5 end if
  if name == "ymm6" then return 6 end if
  if name == "ymm7" then return 7 end if
  if name == "ymm8" then return 8 end if
  if name == "ymm9" then return 9 end if
  if name == "ymm10" then return 10 end if
  if name == "ymm11" then return 11 end if
  if name == "ymm12" then return 12 end if
  if name == "ymm13" then return 13 end if
  if name == "ymm14" then return 14 end if
  if name == "ymm15" then return 15 end if
  return -1
end function

/// Encode or manage emit in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param b Second input value.
function emit(asm, b)
  if asm.arch == "arm64" then
    ac.emit(asm, b)
    return ac.sync(asm)
  end if
  return _emit(asm, b)
end function

/// Encode or manage emit8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param x Value supplied for `x`.
function emit8(asm, x)
  return _emit8(asm, x)
end function

/// Encode or manage emit32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param x Value supplied for `x`.
function emit32(asm, x)
  return _emit32(asm, x)
end function

/// Encode or manage emit64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param x Value supplied for `x`.
function emit64(asm, x)
  return _emit64(asm, x)
end function

/// Encode or manage mov rax gs qword 28 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rax_gs_qword_28(asm)
  if asm.arch == "arm64" then
    ac.mov_rax_gs_qword_28(asm)
    return ac.sync(asm)
  end if
  vals = [0x65, 0x48, 0x8B, 0x04, 0x25, 0x28, 0, 0, 0]
  for i = 0 to len(vals) - 1 asm = _emit8(asm, vals[i]) end for
  return asm
end function

/// Encode or manage mov r11 gs qword 28 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_r11_gs_qword_28(asm)
  if asm.arch == "arm64" then
    ac.mov_r11_gs_qword_28(asm)
    return ac.sync(asm)
  end if
  vals = [0x65, 0x4C, 0x8B, 0x1C, 0x25, 0x28, 0, 0, 0]
  for i = 0 to len(vals) - 1 asm = _emit8(asm, vals[i]) end for
  return asm
end function

/// Encode or manage mov r10 gs qword 28 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_r10_gs_qword_28(asm)
  if asm.arch == "arm64" then
    ac.mov_r10_gs_qword_28(asm)
    return ac.sync(asm)
  end if
  vals = [0x65, 0x4C, 0x8B, 0x14, 0x25, 0x28, 0, 0, 0]
  for i = 0 to len(vals) - 1 asm = _emit8(asm, vals[i]) end for
  return asm
end function

/// Encode or manage mov gs qword 28 rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_gs_qword_28_rax(asm)
  if asm.arch == "arm64" then
    ac.mov_gs_qword_28_rax(asm)
    return ac.sync(asm)
  end if
  vals = [0x65, 0x48, 0x89, 0x04, 0x25, 0x28, 0, 0, 0]
  for i = 0 to len(vals) - 1 asm = _emit8(asm, vals[i]) end for
  return asm
end function

/// Encode or manage gc tmp context offset in the native x64 assembler.
/// @internal
function _gc_tmp_context_offset(label)
  if label == "gc_tmp0" then return 56 end if
  if label == "gc_tmp1" then return 64 end if
  if label == "gc_tmp2" then return 72 end if
  if label == "gc_tmp3" then return 80 end if
  if label == "gc_tmp4" then return 88 end if
  if label == "gc_tmp5" then return 96 end if
  if label == "gc_tmp6" then return 104 end if
  if label == "gc_tmp7" then return 112 end if
  return -1
end function

/// Shorten the last unresolved local forward branch, moving at most 127 bytes.
/// Rebase labels and unresolved call/RIP fixups; encoded back-edges are barriers.
/// @param asm Assembler with at most one eligible unresolved forward branch.
/// @param name Label being defined at the current stream boundary.
function _relax_forward_branch(asm, name)
  candidate = asm.forward_branch
  if typeof(candidate) != "array" or len(candidate) != 4 then return asm end if
  start = candidate[0]
  patch = candidate[1]
  opcode = candidate[2]
  width = candidate[3]
  distance = asm.size - (start + width)
  if distance < 0 or distance > 127 then asm.forward_branch = []; return asm end if
  if patch.target != name then return asm end if
  asm.forward_branch = []
  // Verify that peephole removal has not consumed the remembered relocation.
  count = t.arr_chunked_count(asm.patches_chunks, asm.patches_tail, 256)
  found = -1
  index = count - 1
  while index >= 0
    p = t.arr_chunked_get(asm.patches_chunks, asm.patches_tail, index, 256, 0)
    if p.pos == patch.pos then found = index; break end if
    if p.pos < patch.pos then break end if
    index = index - 1
  end while
  if found < 0 then return asm end if
  cut = width - 2
  if distance == 0 then
    cut = width
  else
    asm = _set_chunk_byte(asm, start, opcode)
    asm = _set_chunk_byte(asm, start + 1, distance)
  end if
  source = start + width
  while source < asm.size
    asm = _set_chunk_byte(asm, source - cut, _byte_at(asm, source))
    source = source + 1
  end while
  // The removable branch need not be the last relocation: retain and rebase
  // intervening calls/RIP loads. Labels inside the span are rebased below.
  trailing = []
  while count - 1 > found
    p = _last_patch(asm)
    p.pos = p.pos - cut
    trailing = trailing + [p]
    asm = _drop_last_patch(asm)
    count = count - 1
  end while
  asm = _drop_last_patch(asm)
  index = len(trailing) - 1
  while index >= 0
    asm = _patch_push(asm, trailing[index])
    index = index - 1
  end while
  index = t.arr_chunked_count(asm.labels_chunks, asm.labels_tail, 256) - 1
  while index >= 0
    label = t.arr_chunked_get(asm.labels_chunks, asm.labels_tail, index, 256, 0)
    if label.pos < start + width then break end if
    label.pos = label.pos - cut
    asm.label_pos_map = t.fastmap_set(asm.label_pos_map, label.name, label.pos)
    index = index - 1
  end while
  return _peephole_trim_tail(asm, cut)
end function

/// Mark a control-flow boundary after bounded local branch relaxation.
/// @param asm Assembler whose current position defines the label.
/// @param name Control-flow label to publish after any permitted relaxation.
function mark(asm, name)
  if asm.arch == "arm64" then
    ac.mark(asm, name)
    return ac.sync(asm)
  end if
  here = pos(asm)
  // Never fold stack operations across a control-flow boundary.
  asm.peephole_last_push = []
  last_jump = []
  if typeof(asm.peephole_last_jump) == "array" then last_jump = asm.peephole_last_jump end if
  if len(last_jump) == 4 then
    start = last_jump[0]
    jend = last_jump[1]
    target = last_jump[2]
    disp_pos = last_jump[3]
    prev = asm.peephole_prev_jump_patch
    // Jcc yes; JMP no; yes: -> J!cc no; yes:. The removed tail has no
    // labels, so earlier offsets and every RIP-relative relocation stay valid.
    if typeof(prev) == "struct" and jend == here and jend - start == 5 then
      if prev.pos + 4 == start and prev.target == name and target != name and _byte_at(asm, start) == 0xE9 then
        last_patch = _last_patch(asm)
        if typeof(last_patch) == "struct" and last_patch.pos == disp_pos and last_patch.target == target then
          asm = _set_chunk_byte(asm, prev.pos - 1, _byte_at(asm, prev.pos - 1) ^ 1)
          prev.target = target
          asm = _drop_last_patch(asm)
          asm = _peephole_trim_tail(asm, 5)
        end if
      end if
    end if
    if target == name and jend == here then
      p = _last_patch(asm)
      if typeof(p) == "struct" and p.pos == disp_pos and p.target == name then
        asm = _drop_last_patch(asm)
      end if
      asm = _peephole_trim_tail(asm, jend - start)
    end if
  end if
  asm.peephole_last_jump = []
  asm.peephole_prev_jump_patch = 0
  asm = _relax_forward_branch(asm, name)
  asm.labels = []
  asm = _label_push(asm, AsmLabel(name, pos(asm)))
  if typeof(asm.label_pos_map) != "struct" then asm.label_pos_map = t.fastmap_new(256) end if
  asm.label_pos_map = t.fastmap_set(asm.label_pos_map, name, pos(asm))
  return asm
end function

/// Keep source positions as labels so local branch relaxation updates offsets.
/// @param asm Assembler state receiving the source-location label.
/// @param filename Original source filename associated with the current instruction.
/// @param line Positive, one-based source line number.
/// @param function_name Source function name recorded with the location.
function mark_debug_location(asm, filename, line, function_name)
  if asm.debug_enabled == false or typeof(filename) != "string" or filename == "" or line <= 0 then return asm end if
  label = "ml_debug_line_" + asm.debug_next_id
  asm.debug_next_id = asm.debug_next_id + 1
  asm = mark(asm, label)
  asm.debug_locations = t.arr_chunk_push(asm.debug_locations, [label, filename, line, function_name])
  return asm
end function

/// Store a source-backed function range after its final return instruction.
/// @param asm Assembler state receiving the function record.
/// @param first Label at the first instruction of the function.
/// @param last Label immediately after the function's instruction range.
/// @param name Function name displayed by debugging tools.
/// @param filename Original source filename for the function.
/// @param line Positive, one-based line number of the source declaration.
/// @param prologue Label at the end of the function prologue.
/// @param frame_size Stack-frame size in bytes, or a negative value when unavailable.
function add_debug_function(asm, first, last, name, filename, line, prologue, frame_size)
  if asm.debug_enabled == false or line <= 0 then return asm end if
  asm.debug_functions = t.arr_chunk_push(asm.debug_functions, [first, last, name, filename, line, prologue, frame_size])
  return asm
end function

/// Encode or manage finalize in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function finalize(asm)
  if asm.arch == "arm64" then return ac.finish(asm, 0, [], []) end if
  labels = get_labels(asm)
  if typeof(labels) != "array" then labels = [] end if
  asm.labels = labels
  label_pos_map = t.fastmap_new((len(labels) * 2) + 64)
  if len(labels) > 0 then
    for li = 0 to len(labels) - 1
      lb = labels[li]
      if typeof(lb) == "struct" and typeof(lb.name) == "string" and typeof(lb.pos) == "int" then
        label_pos_map = t.fastmap_set(label_pos_map, lb.name, lb.pos)
      end if
    end for
  end if
  patches = get_patches(asm)
  if len(patches) > 0 then
    asm = _ensure_capacity(asm, asm.size)
    asm.buf_valid = false
    for i = 0 to len(patches) - 1
      p = patches[i]
      tgt = t.fastmap_get(label_pos_map, p.target, -1)
      if typeof(tgt) != "int" then tgt = -1 end if
      if tgt < 0 then
        return error(1, "Unknown label referenced in patch: " + p.target)
      end if
      disp = tgt -(p.pos + 4)
      b = t.u32(disp)
      if p.pos + 3 < asm.size then
        asm = _set_chunk_byte(asm, p.pos, b[0])
        asm = _set_chunk_byte(asm, p.pos + 1, b[1])
        asm = _set_chunk_byte(asm, p.pos + 2, b[2])
        asm = _set_chunk_byte(asm, p.pos + 3, b[3])
      end if
    end for
  end if
  asm = _materialize_buffer(asm)
  return asm.buf
end function

/// Encode or manage nop in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function nop(asm)
  if asm.arch == "arm64" then
    ac.nop(asm)
    return ac.sync(asm)
  end if
  return _emit8(asm, 0x90)
end function

/// Encode or manage jmp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jmp(asm, label)
  if asm.arch == "arm64" then
    ac.jmp(asm, label)
    return ac.sync(asm)
  end if
  asm.forward_branch = []
  slot = _shared_slot(asm.shared_call_slots, label)
  if slot != "" then return _emit_rip_indirect(asm, 0x25, slot) end if
  target = -1
  if typeof(asm.label_pos_map) == "struct" then
    target = t.fastmap_get(asm.label_pos_map, label, -1)
    if typeof(target) != "int" then target = -1 end if
  end if
  if target >= 0 then
    disp8 = target -(pos(asm) + 2)
    if disp8 >= -128 and disp8 <= 127 then
      asm = _emit8(asm, 0xEB)
      asm = _emit8(asm, disp8)
      return asm
    end if
  end if

  start = pos(asm)
  asm.peephole_prev_jump_patch = 0
  prev = asm.peephole_last_jump
  if typeof(prev) == "array" and len(prev) == 4 then
    if prev[1] == start and prev[1] - prev[0] == 6 then
      op = _byte_at(asm, prev[0] + 1)
      if _byte_at(asm, prev[0]) == 0x0F and op >= 0x80 and op <= 0x8F then
        prev_patch = _last_patch(asm)
        if typeof(prev_patch) == "struct" and prev_patch.pos == prev[3] and prev_patch.target == prev[2] then
          asm.peephole_prev_jump_patch = prev_patch
        end if
      end if
    end if
  end if
  asm = _emit8(asm, 0xE9)
  p = pos(asm)
  asm = _emit32(asm, 0)
  patch = AsmPatch(p, label, "rel32")
  asm = _patch_push(asm, patch)
  if target < 0 then asm.forward_branch = [start, patch, 0xEB, 5] end if
  asm.peephole_last_jump = [start, pos(asm), label, p]
  return asm
end function

/// Encode or manage jmp r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg Value supplied for `reg`.
function jmp_r64(asm, reg)
  if asm.arch == "arm64" then
    ac.jmp_r64(asm, reg)
    return ac.sync(asm)
  end if
  r = _rid_any(reg)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 0, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_modrm(asm, 3, 4, r & 7)
  return asm
end function

/// Encode or manage jcc in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param cc Value supplied for `cc`.
/// @param label Value supplied for `label`.
function jcc(asm, cc, label)
  if asm.arch == "arm64" then
    ac.jcc(asm, cc, label)
    return ac.sync(asm)
  end if
  asm.forward_branch = []
  op = -1
  if cc == "e" or cc == "z" then op = 0x84 end if
  if cc == "ne" or cc == "nz" then op = 0x85 end if
  if cc == "l" then op = 0x8C end if
  if cc == "le" then op = 0x8E end if
  if cc == "g" then op = 0x8F end if
  if cc == "ge" then op = 0x8D end if
  if cc == "b" then op = 0x82 end if
  if cc == "be" then op = 0x86 end if
  if cc == "a" then op = 0x87 end if
  if cc == "ae" then op = 0x83 end if
  if cc == "s" then op = 0x88 end if
  if cc == "ns" then op = 0x89 end if
  if cc == "p" then op = 0x8A end if
  if cc == "np" then op = 0x8B end if
  if cc == "o" then op = 0x80 end if
  if cc == "no" then op = 0x81 end if
  if op < 0 then return asm end if

  slot = _shared_slot(asm.shared_call_slots, label)
  if slot != "" then
    // The inverse short branch skips one indirect JMP without changing flags.
    asm = _emit8(asm, 0x70 | ((op & 15) ^ 1))
    asm = _emit8(asm, 6)
    return _emit_rip_indirect(asm, 0x25, slot)
  end if

  target = -1
  if typeof(asm.label_pos_map) == "struct" then
    target = t.fastmap_get(asm.label_pos_map, label, -1)
    if typeof(target) != "int" then target = -1 end if
  end if
  if target >= 0 then
    disp8 = target -(pos(asm) + 2)
    if disp8 >= -128 and disp8 <= 127 then
      asm = _emit8(asm, 0x70 | (op & 0x0F))
      asm = _emit8(asm, disp8)
      return asm
    end if
  end if

  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, op)
  start = pos(asm) - 2
  p = pos(asm)
  asm = _emit32(asm, 0)
  patch = AsmPatch(p, label, "rel32")
  asm = _patch_push(asm, patch)
  if target < 0 then asm.forward_branch = [start, patch, 0x70 | (op & 15), 6] end if
  asm.peephole_last_jump = [start, pos(asm), label, p]
  return asm
end function

/// Encode or manage je in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function je(asm, label)
  if asm.arch == "arm64" then
    ac.je(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "e", label) end function
/// Encode or manage jz in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jz(asm, label)
  if asm.arch == "arm64" then
    ac.jz(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "z", label) end function
/// Encode or manage jne in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jne(asm, label)
  if asm.arch == "arm64" then
    ac.jne(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "ne", label) end function
/// Encode or manage jnz in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jnz(asm, label)
  if asm.arch == "arm64" then
    ac.jnz(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "nz", label) end function
/// Encode or manage jl in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jl(asm, label)
  if asm.arch == "arm64" then
    ac.jl(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "l", label) end function
/// Encode or manage jle in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jle(asm, label)
  if asm.arch == "arm64" then
    ac.jle(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "le", label) end function
/// Encode or manage jg in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jg(asm, label)
  if asm.arch == "arm64" then
    ac.jg(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "g", label) end function
/// Encode or manage jge in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jge(asm, label)
  if asm.arch == "arm64" then
    ac.jge(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "ge", label) end function
/// Encode or manage jb in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jb(asm, label)
  if asm.arch == "arm64" then
    ac.jb(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "b", label) end function
/// Encode or manage jbe in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jbe(asm, label)
  if asm.arch == "arm64" then
    ac.jbe(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "be", label) end function
/// Encode or manage ja in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function ja(asm, label)
  if asm.arch == "arm64" then
    ac.ja(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "a", label) end function
/// Encode or manage jae in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function jae(asm, label)
  if asm.arch == "arm64" then
    ac.jae(asm, label)
    return ac.sync(asm)
  end if
 return jcc(asm, "ae", label) end function

/// Encode or manage call in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function call(asm, label)
  if asm.arch == "arm64" then
    ac.call(asm, label)
    return ac.sync(asm)
  end if
  asm = _spill_before_call(asm)
  slot = _shared_slot(asm.shared_call_slots, label)
  if slot != "" then
    asm = _emit_rip_indirect(asm, 0x15, slot)
  else
    asm = _emit8(asm, 0xE8)
    p = pos(asm)
    asm = _emit32(asm, 0)
    asm = _patch_push(asm, AsmPatch(p, label, "rel32"))
  end if
  if typeof(label) == "string" then
    if asm.record_calls then asm = _call_push(asm, label) end if
    asm = _track_helper_label(asm, label)
  end if
  return asm
end function

/// Encode or manage call rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function call_rax(asm)
  if asm.arch == "arm64" then
    ac.call_rax(asm)
    return ac.sync(asm)
  end if
  asm = _spill_before_call(asm)
  asm = _emit8(asm, 0xFF)
  asm = _emit8(asm, 0xD0)
  return asm
end function

/// Encode or manage call membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function call_membase_disp(asm, base, disp)
  if asm.arch == "arm64" then
    ac.call_membase_disp(asm, base, disp)
    return ac.sync(asm)
  end if
  asm = _spill_before_call(asm)
  b = _rid_any(base)
  if b < 0 then return asm end if
  asm = _emit_rex(asm, 0, 0, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_mem_tail(asm, 2, b, disp)
  return asm
end function

/// Encode or manage call rip qword in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function call_rip_qword(asm, label)
  if asm.arch == "arm64" then
    ac.call_rip_qword(asm, label)
    return ac.sync(asm)
  end if
  // An explicit indirect call already names a local slot; do not remap it.
  asm = _spill_before_call(asm)
  asm = _emit8(asm, 0xFF)
  asm = _emit8(asm, 0x15)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage ret in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function ret(asm)
  if asm.arch == "arm64" then
    ac.ret(asm)
    return ac.sync(asm)
  end if
  return _emit8(asm, 0xC3)
end function

/// Encode or manage leave in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function leave(asm)
  if asm.arch == "arm64" then
    ac.leave(asm)
    return ac.sync(asm)
  end if
  return _emit8(asm, 0xC9)
end function

/// Encode or manage lea r64 rip in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param label Value supplied for `label`.
function lea_r64_rip(asm, dst, label)
  if asm.arch == "arm64" then
    ac.lea_r64_rip(asm, dst, label)
    return ac.sync(asm)
  end if
  rd = _rid_any(dst)
  if rd < 0 then return asm end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot == "" then slot = _shared_slot(asm.shared_call_slots, label) end if
  if slot != "" then return _emit_rip_pointer(asm, dst, slot) end if
  // LEA r64,[RIP+disp32]: destination is encoded in ModRM.reg => REX.R
  asm = _emit_rex(asm, 1, (rd >> 3) & 1, 0, 0, false)
  asm = _emit8(asm, 0x8D)
  asm = _emit_modrm(asm, 0, rd & 7, 5)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage lea rax rip in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
/// @returns The resulting `struct` value.
function lea_rax_rip(asm as struct, label as string) returns struct
  if asm.arch == "arm64" then
    ac.lea_rax_rip(asm, label)
    return ac.sync(asm)
  end if
  return lea_r64_rip(asm, "rax", label)
end function

/// Encode or manage lea rdx rip in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function lea_rdx_rip(asm, label)
  if asm.arch == "arm64" then
    ac.lea_rdx_rip(asm, label)
    return ac.sync(asm)
  end if
  return lea_r64_rip(asm, "rdx", label)
end function

/// Encode or manage lea r8 rip in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function lea_r8_rip(asm, label)
  if asm.arch == "arm64" then
    ac.lea_r8_rip(asm, label)
    return ac.sync(asm)
  end if
  return lea_r64_rip(asm, "r8", label)
end function

/// Encode or manage lea r9 rip in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function lea_r9_rip(asm, label)
  if asm.arch == "arm64" then
    ac.lea_r9_rip(asm, label)
    return ac.sync(asm)
  end if
  return lea_r64_rip(asm, "r9", label)
end function

/// Encode or manage lea r11 rip in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function lea_r11_rip(asm, label)
  if asm.arch == "arm64" then
    ac.lea_r11_rip(asm, label)
    return ac.sync(asm)
  end if
  return lea_r64_rip(asm, "r11", label)
end function

/// Updates push reg.
/// @param asm Value supplied for `asm`.
/// @param reg Value supplied for `reg`.
function push_reg(asm, reg)
  if asm.arch == "arm64" then
    ac.push_reg(asm, reg)
    return ac.sync(asm)
  end if
  rid = _rid_any(reg)
  if rid < 0 then return asm end if
  push_len = 1
  if rid >= 8 then
    asm = _emit8(asm, 0x41)
    push_len = 2
  end if
  asm = _emit8(asm, 0x50 +(rid & 7))
  asm.peephole_last_push = [asm.size, rid, push_len]
  return asm
end function

/// Encode or manage pop reg in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg Value supplied for `reg`.
function pop_reg(asm, reg)
  if asm.arch == "arm64" then
    ac.pop_reg(asm, reg)
    return ac.sync(asm)
  end if
  rid = _rid_any(reg)
  if rid < 0 then return asm end if
  push_len = 1
  if rid >= 8 then push_len = 2 end if
  last_push = asm.peephole_last_push
  asm.peephole_last_push = []
  if typeof(last_push) == "array" and len(last_push) == 3 and last_push[0] == asm.size and last_push[1] == rid and last_push[2] == push_len and asm.size >= push_len then
    start = asm.size - push_len
    ok = true
    if rid >= 8 and _byte_at(asm, start) != 0x41 then ok = false end if
    if ok and _byte_at(asm, asm.size - 1) != 0x50 +(rid & 7) then ok = false end if
    if ok then
      return _peephole_trim_tail(asm, push_len)
    end if
  end if
  if rid >= 8 then
    asm = _emit8(asm, 0x41)
  end if
  asm = _emit8(asm, 0x58 +(rid & 7))
  return asm
end function

/// Updates push rbx.
/// @param asm Value supplied for `asm`.
function push_rbx(asm)
  if asm.arch == "arm64" then
    ac.push_rbx(asm)
    return ac.sync(asm)
  end if
 return push_reg(asm, "rbx") end function
/// Encode or manage pop rbx in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function pop_rbx(asm)
  if asm.arch == "arm64" then
    ac.pop_rbx(asm)
    return ac.sync(asm)
  end if
 return pop_reg(asm, "rbx") end function
/// Updates push r12.
/// @param asm Value supplied for `asm`.
function push_r12(asm)
  if asm.arch == "arm64" then
    ac.push_r12(asm)
    return ac.sync(asm)
  end if
 return push_reg(asm, "r12") end function
/// Encode or manage pop r12 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function pop_r12(asm)
  if asm.arch == "arm64" then
    ac.pop_r12(asm)
    return ac.sync(asm)
  end if
 return pop_reg(asm, "r12") end function
/// Updates push r13.
/// @param asm Value supplied for `asm`.
function push_r13(asm)
  if asm.arch == "arm64" then
    ac.push_r13(asm)
    return ac.sync(asm)
  end if
 return push_reg(asm, "r13") end function
/// Encode or manage pop r13 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function pop_r13(asm)
  if asm.arch == "arm64" then
    ac.pop_r13(asm)
    return ac.sync(asm)
  end if
 return pop_reg(asm, "r13") end function
/// Updates push r14.
/// @param asm Value supplied for `asm`.
function push_r14(asm)
  if asm.arch == "arm64" then
    ac.push_r14(asm)
    return ac.sync(asm)
  end if
 return push_reg(asm, "r14") end function
/// Encode or manage pop r14 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function pop_r14(asm)
  if asm.arch == "arm64" then
    ac.pop_r14(asm)
    return ac.sync(asm)
  end if
 return pop_reg(asm, "r14") end function
/// Updates push r15.
/// @param asm Value supplied for `asm`.
function push_r15(asm)
  if asm.arch == "arm64" then
    ac.push_r15(asm)
    return ac.sync(asm)
  end if
 return push_reg(asm, "r15") end function
/// Encode or manage pop r15 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function pop_r15(asm)
  if asm.arch == "arm64" then
    ac.pop_r15(asm)
    return ac.sync(asm)
  end if
 return pop_reg(asm, "r15") end function
/// Updates push rbp.
/// @param asm Value supplied for `asm`.
function push_rbp(asm)
  if asm.arch == "arm64" then
    ac.push_rbp(asm)
    return ac.sync(asm)
  end if
 return push_reg(asm, "rbp") end function
/// Encode or manage pop rbp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function pop_rbp(asm)
  if asm.arch == "arm64" then
    ac.pop_rbp(asm)
    return ac.sync(asm)
  end if
 return pop_reg(asm, "rbp") end function

/// Encode or manage mov rbp rsp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rbp_rsp(asm)
  if asm.arch == "arm64" then
    ac.mov_rbp_rsp(asm)
    return ac.sync(asm)
  end if
  return mov_r64_r64(asm, "rbp", "rsp")
end function

/// Encode or manage mov r64 imm64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param imm Value supplied for `imm`.
function mov_r64_imm64(asm, dst, imm)
  if asm.arch == "arm64" then
    ac.mov_r64_imm64(asm, dst, imm)
    return ac.sync(asm)
  end if
  rd = _rid_any(dst)
  if rd < 0 then return asm end if
  rex_b = (rd >> 3) & 1
  imm_v = imm
  imm_u = imm & 0xFFFFFFFFFFFFFFFF
  if imm_v >= 0 and imm_v <= 0xFFFFFFFF then
    asm = _emit_rex(asm, 0, 0, 0, rex_b, false)
    asm = _emit8(asm, 0xB8 +(rd & 7))
    asm = _emit32(asm, imm_u)
    return asm
  end if
  if imm_v < 0 and imm_v >= -2147483648 then
    asm = _emit_rex(asm, 1, 0, 0, rex_b, false)
    asm = _emit8(asm, 0xC7)
    asm = _emit_modrm(asm, 3, 0, rd & 7)
    asm = _emit32(asm, imm_u)
    return asm
  end if
  asm = _emit_rex(asm, 1, 0, 0, rex_b, false)
  asm = _emit8(asm, 0xB8 +(rd & 7))
  asm = _emit64(asm, imm_u)
  return asm
end function

/// Encode or manage mov r32 imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param imm Value supplied for `imm`.
function mov_r32_imm32(asm, dst, imm)
  if asm.arch == "arm64" then
    ac.mov_r32_imm32(asm, dst, imm)
    return ac.sync(asm)
  end if
  rd = _rid_any(dst)
  if rd < 0 then return asm end if
  if rd >= 8 then
    asm = _emit_rex(asm, 0, 0, 0, 1, false)
  end if
  asm = _emit8(asm, 0xB8 +(rd & 7))
  asm = _emit32(asm, imm)
  return asm
end function

/// Encode or manage mov rax imm64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
/// @returns The resulting `struct` value.
function mov_rax_imm64(asm as struct, imm as int) returns struct
  if asm.arch == "arm64" then
    ac.mov_rax_imm64(asm, imm)
    return ac.sync(asm)
  end if
  return mov_r64_imm64(asm, "rax", imm)
end function

/// Encode or manage mov r64 tagged int in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param value Value to process.
function mov_r64_tagged_int(asm, dst, value)
  if asm.arch == "arm64" then
    ac.mov_r64_tagged_int(asm, dst, value)
    return ac.sync(asm)
  end if
  // Shifting a compiler-host integer is only exact while the tagged result
  // still fits MiniLang's own signed-61 payload. Split wider results into
  // two u32 halves so minimum/maximum target integers keep every raw bit.
  if value >= -144115188075855872 and value <= 144115188075855871 then
    return mov_r64_imm64(asm, dst, t.enc_int(value))
  end if
  lo32 = ((value & 0x1FFFFFFF) << 3) | 1
  hi32 = (value >> 29) & 0xFFFFFFFF
  return mov_r64_u64_hi_lo_exact(asm, dst, hi32, lo32)
end function

/// Encode or manage mov rax tagged int in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param value Value to process.
/// @returns The resulting `struct` value.
function mov_rax_tagged_int(asm as struct, value as int) returns struct
  return mov_r64_tagged_int(asm, "rax", value)
end function

/// Encode or manage mov r64 u64 hi lo exact in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param hi32 Value supplied for `hi32`.
/// @param lo32 Value supplied for `lo32`.
function mov_r64_u64_hi_lo_exact(asm, dst, hi32, lo32)
  if asm.arch == "arm64" then
    ac.mov_r64_u64_hi_lo_exact(asm, dst, hi32, lo32)
    return ac.sync(asm)
  end if
  rd = _rid_any(dst)
  if rd < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (rd >> 3) & 1, false)
  asm = _emit8(asm, 0xB8 +(rd & 7))
  asm = _emit32(asm, lo32)
  asm = _emit32(asm, hi32)
  return asm
end function

/// Encode or manage mov rax u64 hi lo exact in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param hi32 Value supplied for `hi32`.
/// @param lo32 Value supplied for `lo32`.
function mov_rax_u64_hi_lo_exact(asm, hi32, lo32)
  return mov_r64_u64_hi_lo_exact(asm, "rax", hi32, lo32)
end function

/// Encode or manage mov rcx imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
/// @returns The resulting `struct` value.
function mov_rcx_imm32(asm as struct, imm as int) returns struct
  if asm.arch == "arm64" then
    ac.mov_rcx_imm32(asm, imm)
    return ac.sync(asm)
  end if
  return mov_r32_imm32(asm, "ecx", imm)
end function

/// Encode or manage mov r8d imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function mov_r8d_imm32(asm, imm)
  if asm.arch == "arm64" then
    ac.mov_r8d_imm32(asm, imm)
    return ac.sync(asm)
  end if
  return mov_r32_imm32(asm, "r8d", imm)
end function

/// Encode or manage mov r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function mov_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.mov_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
  if dst == src then return asm end if
  rd = _rid_any(dst)
  rs = _rid_any(src)
  if rd < 0 or rs < 0 then return asm end if
  asm = _emit_rex(asm, 1, (rd >> 3) & 1, 0, (rs >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_modrm(asm, 3, rd & 7, rs & 7)
  return asm
end function

/// Encode or manage mov r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function mov_r32_r32(asm, dst, src)
  if asm.arch == "arm64" then
    ac.mov_r32_r32(asm, dst, src)
    return ac.sync(asm)
  end if
  if dst == src then return asm end if
  rd = _rid_any(dst)
  rs = _rid_any(src)
  if rd < 0 or rs < 0 then return asm end if
  asm = _emit_rex(asm, 0, (rd >> 3) & 1, 0, (rs >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_modrm(asm, 3, rd & 7, rs & 7)
  return asm
end function

/// Encode or manage mov r8 r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function mov_r8_r8(asm, dst, src)
  if asm.arch == "arm64" then
    ac.mov_r8_r8(asm, dst, src)
    return ac.sync(asm)
  end if
  if dst == src then return asm end if
  rd = _rid_any(dst)
  rs = _rid_any(src)
  if rd < 0 or rs < 0 then return asm end if
  if _is_r8_name(dst) == false or _is_r8_name(src) == false then return error(1, "mov_r8_r8 requires 8-bit registers") end if
  force = _is_force_rex_8(dst) or _is_force_rex_8(src)
  asm = _emit_rex(asm, 0, (rd >> 3) & 1, 0, (rs >> 3) & 1, force)
  asm = _emit8(asm, 0x8A)
  asm = _emit_modrm(asm, 3, rd & 7, rs & 7)
  return asm
end function

/// Encode or manage grp1 imm in the native x64 assembler.
/// @internal
function _grp1_imm(asm, size, subop, rm, imm)
  if size != 8 and size != 32 and size != 64 then return error(1, "Unsupported operand size for grp1") end if
  // AND with a nonnegative signed-32 mask already clears the upper half.
  // The 32-bit form zero-extends the same result and keeps SF/ZF/PF/CF/OF:
  // bit 31 cannot be set. Negative sign-extended masks must stay 64-bit.
  if size == 64 and subop == 4 and imm >= 0 and imm <= 0x7FFFFFFF then size = 32 end if
  rd = -1
  opcode = 0
  imm_bytes = bytes(0)
  w = 0
  if typeof(rm) == "string" then
    rd = _rid_any(rm)
  else
    rd = rm
  end if
  if rd < 0 then return asm end if
  if size == 8 then
    opcode = 0x80
    imm_bytes = _emit_bytes_u8(imm)
    w = 0
  else
    if _fits_i8(imm) then
      opcode = 0x83
      imm_bytes = _emit_bytes_u8(imm)
    else
      opcode = 0x81
      imm_bytes = t.u32(imm)
    end if
    if size == 64 then w = 1 else w = 0 end if
  end if
  // Accumulator immediates omit ModRM; retain the shorter sign-extended
  // imm8 form for 32/64-bit operations whenever that encoding fits.
  if rd == 0 and (size == 8 or _fits_i8(imm) == false) then
    accumulator_opcode = (subop << 3) | 5
    if size == 8 then accumulator_opcode = (subop << 3) | 4 end if
    asm = _emit_rex(asm, w, 0, 0, 0, false)
    asm = _emit8(asm, accumulator_opcode)
    return _emit(asm, imm_bytes)
  end if
  asm = _emit_rex(asm, w, 0, 0, (rd >> 3) & 1, false)
  asm = _emit8(asm, opcode)
  asm = _emit_modrm(asm, 3, subop, rd & 7)
  asm = _emit(asm, imm_bytes)
  return asm
end function

/// Updates add r64 imm.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function add_r64_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.add_r64_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 64, 0, reg_name, imm) end function
/// Encode or manage sub r64 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function sub_r64_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.sub_r64_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 64, 5, reg_name, imm) end function
/// Encode or manage and r64 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function and_r64_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.and_r64_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 64, 4, reg_name, imm) end function
/// Encode or manage or r64 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function or_r64_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.or_r64_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 64, 1, reg_name, imm) end function
/// Encode or manage xor r64 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function xor_r64_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.xor_r64_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 64, 6, reg_name, imm) end function
/// Encode or manage cmp r64 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function cmp_r64_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.cmp_r64_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  if imm == 0 then
    return test_r64_r64(asm, reg_name, reg_name)
  end if
  return _grp1_imm(asm, 64, 7, reg_name, imm)
end function

/// Updates add r64 imm8.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function add_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.add_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  // Be permissive here: large selfhosted builds occasionally route wider
  // immediates through the compact helper path. Fall back to the generic
  // encoder instead of poisoning the asm builder with an error object.
  return add_r64_imm(asm, reg_name, imm)
end function
/// Encode or manage sub r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function sub_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.sub_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  return sub_r64_imm(asm, reg_name, imm)
end function
/// Encode or manage and r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
/// @returns The resulting `struct` value.
function and_r64_imm8(asm as struct, reg_name as string, imm as int) returns struct
  if asm.arch == "arm64" then
    ac.and_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  return and_r64_imm(asm, reg_name, imm)
end function
/// Encode or manage or r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
/// @returns The resulting `struct` value.
function or_r64_imm8(asm as struct, reg_name as string, imm as int) returns struct
  if asm.arch == "arm64" then
    ac.or_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  return or_r64_imm(asm, reg_name, imm)
end function
/// Encode or manage xor r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function xor_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.xor_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  return xor_r64_imm(asm, reg_name, imm)
end function
/// Encode or manage cmp r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
/// @returns The resulting `struct` value.
function cmp_r64_imm8(asm as struct, reg_name as string, imm as int) returns struct
  if asm.arch == "arm64" then
    ac.cmp_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  return cmp_r64_imm(asm, reg_name, imm)
end function

/// Updates add r32 imm.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function add_r32_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.add_r32_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 32, 0, reg_name, imm) end function
/// Encode or manage sub r32 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function sub_r32_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.sub_r32_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 32, 5, reg_name, imm) end function
/// Encode or manage and r32 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function and_r32_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.and_r32_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 32, 4, reg_name, imm) end function
/// Encode or manage or r32 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function or_r32_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.or_r32_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 32, 1, reg_name, imm) end function
/// Encode or manage xor r32 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function xor_r32_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.xor_r32_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _grp1_imm(asm, 32, 6, reg_name, imm) end function
/// Encode or manage cmp r32 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function cmp_r32_imm(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.cmp_r32_imm(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  if imm == 0 then
    return test_r32_r32(asm, reg_name, reg_name)
  end if
  return _grp1_imm(asm, 32, 7, reg_name, imm)
end function
/// Encode or manage cmp r32 imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function cmp_r32_imm32(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.cmp_r32_imm32(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return cmp_r32_imm(asm, reg_name, imm) end function
/// Encode or manage cmp r64 imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function cmp_r64_imm32(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.cmp_r64_imm32(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return cmp_r64_imm(asm, reg_name, imm) end function

/// Encode or manage emit bin rr in the native x64 assembler.
/// @internal
function _emit_bin_rr(asm, op, dst, src, w)
  rd = _rid_any(dst)
  rs = _rid_any(src)
  if rd < 0 or rs < 0 then return asm end if
  asm = _emit_rex(asm, w, (rd >> 3) & 1, 0, (rs >> 3) & 1, false)
  asm = _emit8(asm, op)
  asm = _emit_modrm(asm, 3, rd & 7, rs & 7)
  return asm
end function

/// Updates add r64 r64.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function add_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.add_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x03, dst, src, 1) end function
/// Encode or manage sub r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function sub_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.sub_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x2B, dst, src, 1) end function
/// Updates add r32 r32.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function add_r32_r32(asm, dst, src)
  if asm.arch == "arm64" then
    ac.add_r32_r32(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x03, dst, src, 0) end function
/// Encode or manage sub r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function sub_r32_r32(asm, dst, src)
  if asm.arch == "arm64" then
    ac.sub_r32_r32(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x2B, dst, src, 0) end function
/// Encode or manage xor r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function xor_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.xor_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x33, dst, src, 1) end function
/// Encode or manage xor r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function xor_r32_r32(asm, dst, src)
  if asm.arch == "arm64" then
    ac.xor_r32_r32(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x33, dst, src, 0) end function
/// Encode or manage and r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function and_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.and_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x23, dst, src, 1) end function
/// Encode or manage and r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function and_r32_r32(asm, dst, src)
  if asm.arch == "arm64" then
    ac.and_r32_r32(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x23, dst, src, 0) end function
/// Encode or manage or r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function or_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.or_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x0B, dst, src, 1) end function
/// Encode or manage or r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function or_r32_r32(asm, dst, src)
  if asm.arch == "arm64" then
    ac.or_r32_r32(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x0B, dst, src, 0) end function
/// Encode or manage and r8 r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function and_r8_r8(asm, dst, src)
  if asm.arch == "arm64" then
    ac.and_r8_r8(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x22, dst, src, 0) end function
/// Encode or manage or r8 r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function or_r8_r8(asm, dst, src)
  if asm.arch == "arm64" then
    ac.or_r8_r8(asm, dst, src)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x0A, dst, src, 0) end function

/// Encode or manage cmp r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param left Left input value.
/// @param right Right input value.
function cmp_r64_r64(asm, left, right)
  if asm.arch == "arm64" then
    ac.cmp_r64_r64(asm, left, right)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x3B, left, right, 1) end function
/// Encode or manage cmp r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param left Left input value.
/// @param right Right input value.
function cmp_r32_r32(asm, left, right)
  if asm.arch == "arm64" then
    ac.cmp_r32_r32(asm, left, right)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x3B, left, right, 0) end function
/// Encode or manage test r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param left Left input value.
/// @param right Right input value.
function test_r64_r64(asm, left, right)
  if asm.arch == "arm64" then
    ac.test_r64_r64(asm, left, right)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x85, left, right, 1) end function

/// Emit a conditional move used by typed symbolic inline asm.
/// @param asm Native assembler state.
/// @param cc Condition code, either `e` or `ne`.
/// @param dst Destination 64-bit register.
/// @param src Source 64-bit register.
function cmovcc_r64_r64(asm, cc, dst, src)
  if asm.arch == "arm64" then
    ac.cmovcc_r64_r64(asm, cc, dst, src)
    return ac.sync(asm)
  end if
  opcode = -1
  if cc == "e" then opcode = 0x44 end if
  if cc == "ne" then opcode = 0x45 end if
  if opcode < 0 or _is_r64_name(dst) == false or _is_r64_name(src) == false then
    return error(1, "unsupported cmovcc_r64_r64 operands")
  end if
  d = _rid_any(dst)
  s = _rid_any(src)
  asm = _emit_rex(asm, 1, d >> 3, 0, s >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, opcode)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function
/// Encode or manage test r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param left Left input value.
/// @param right Right input value.
function test_r32_r32(asm, left, right)
  if asm.arch == "arm64" then
    ac.test_r32_r32(asm, left, right)
    return ac.sync(asm)
  end if
 return _emit_bin_rr(asm, 0x85, left, right, 0) end function

/// Encode or manage test r8 r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param left Left input value.
/// @param right Right input value.
function test_r8_r8(asm, left, right)
  if asm.arch == "arm64" then
    ac.test_r8_r8(asm, left, right)
    return ac.sync(asm)
  end if
  if _is_r8_name(left) == false or _is_r8_name(right) == false then return error(1, "test_r8_r8 requires 8-bit regs") end if
  aa = _rid_any(left)
  bb = _rid_any(right)
  force = _is_force_rex_8(left) or _is_force_rex_8(right)
  asm = _emit_rex(asm, 0, (bb >> 3) & 1, 0, (aa >> 3) & 1, force)
  asm = _emit8(asm, 0x84)
  asm = _emit_modrm(asm, 3, bb & 7, aa & 7)
  return asm
end function

/// Updates setcc r8.
/// @param asm Value supplied for `asm`.
/// @param cc Value supplied for `cc`.
/// @param dst8 Value supplied for `dst8`.
function setcc_r8(asm, cc, dst8)
  if asm.arch == "arm64" then
    ac.setcc_r8(asm, dst8, cc)
    return ac.sync(asm)
  end if
  op = -1
  if cc == "e" or cc == "z" then op = 0x94 end if
  if cc == "ne" or cc == "nz" then op = 0x95 end if
  if cc == "l" then op = 0x9C end if
  if cc == "le" then op = 0x9E end if
  if cc == "g" then op = 0x9F end if
  if cc == "ge" then op = 0x9D end if
  if cc == "b" then op = 0x92 end if
  if cc == "be" then op = 0x96 end if
  if cc == "a" then op = 0x97 end if
  if cc == "ae" then op = 0x93 end if
  if cc == "s" then op = 0x98 end if
  if cc == "ns" then op = 0x99 end if
  if cc == "p" then op = 0x9A end if
  if cc == "np" then op = 0x9B end if
  if cc == "o" then op = 0x90 end if
  if cc == "no" then op = 0x91 end if
  if op < 0 then return error(1, "Unknown setcc: " + cc) end if
  if _is_r8_name(dst8) == false then return error(1, "setcc_r8 requires an 8-bit register") end if
  rd = _rid_any(dst8)
  force = _is_force_rex_8(dst8)
  asm = _emit_rex(asm, 0, 0, 0, (rd >> 3) & 1, force)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, op)
  asm = _emit_modrm(asm, 3, 0, rd & 7)
  return asm
end function

/// Updates setcc al.
/// @param asm Value supplied for `asm`.
/// @param cc Value supplied for `cc`.
/// @returns The resulting `struct` value.
function setcc_al(asm as struct, cc as string) returns struct
  if asm.arch == "arm64" then
    ac.setcc_al(asm, cc)
    return ac.sync(asm)
  end if
  return setcc_r8(asm, cc, "al")
end function

/// Encode or manage movzx r32 r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src8 Value supplied for `src8`.
function movzx_r32_r8(asm, dst, src8)
  if asm.arch == "arm64" then
    ac.movzx_r32_r8(asm, dst, src8)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst) == false or _is_r8_name(src8) == false then return error(1, "movzx_r32_r8 requires (r32, r8)") end if
  rd = _rid_any(dst)
  rs = _rid_any(src8)
  force = _is_force_rex_8(src8)
  asm = _emit_rex(asm, 0, (rd >> 3) & 1, 0, (rs >> 3) & 1, force)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xB6)
  asm = _emit_modrm(asm, 3, rd & 7, rs & 7)
  return asm
end function

/// Encode or manage movzx eax al in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @returns The resulting `struct` value.
function movzx_eax_al(asm as struct) returns struct
  if asm.arch == "arm64" then
    ac.movzx_eax_al(asm)
    return ac.sync(asm)
  end if
  return movzx_r32_r8(asm, "eax", "al")
end function

/// Encode or manage mov rbx rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rbx_rax(asm)
  if asm.arch == "arm64" then
    ac.mov_rbx_rax(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "rbx", "rax") end function
/// Encode or manage mov rcx rbx in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rcx_rbx(asm)
  if asm.arch == "arm64" then
    ac.mov_rcx_rbx(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "rcx", "rbx") end function
/// Encode or manage mov rdx rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rdx_rax(asm)
  if asm.arch == "arm64" then
    ac.mov_rdx_rax(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "rdx", "rax") end function
/// Encode or manage mov r10 rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_r10_rax(asm)
  if asm.arch == "arm64" then
    ac.mov_r10_rax(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "r10", "rax") end function
/// Encode or manage mov r11 rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_r11_rax(asm)
  if asm.arch == "arm64" then
    ac.mov_r11_rax(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "r11", "rax") end function
/// Encode or manage mov rax r10 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rax_r10(asm)
  if asm.arch == "arm64" then
    ac.mov_rax_r10(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "rax", "r10") end function
/// Encode or manage mov rax r11 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_rax_r11(asm)
  if asm.arch == "arm64" then
    ac.mov_rax_r11(asm)
    return ac.sync(asm)
  end if
 return mov_r64_r64(asm, "rax", "r11") end function

/// Updates add rax r10.
/// @param asm Value supplied for `asm`.
function add_rax_r10(asm)
  if asm.arch == "arm64" then
    ac.add_rax_r10(asm)
    return ac.sync(asm)
  end if
 return add_r64_r64(asm, "rax", "r10") end function
/// Encode or manage sub rax r11 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function sub_rax_r11(asm)
  if asm.arch == "arm64" then
    ac.sub_rax_r11(asm)
    return ac.sync(asm)
  end if
 return sub_r64_r64(asm, "rax", "r11") end function
/// Updates add rax imm8.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function add_rax_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.add_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
 return add_r64_imm8(asm, "rax", imm) end function
/// Encode or manage sub rax imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function sub_rax_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.sub_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
 return sub_r64_imm8(asm, "rax", imm) end function
/// Encode or manage and rax imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function and_rax_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.and_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
 return and_r64_imm8(asm, "rax", imm) end function
/// Encode or manage or rax imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function or_rax_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.or_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
 return or_r64_imm8(asm, "rax", imm) end function

/// Encode or manage emit shift imm8 in the native x64 assembler.
/// @internal
function _emit_shift_imm8(asm, subop, reg_name, imm, w)
  rd = _rid_any(reg_name)
  if rd < 0 then return asm end if
  asm = _emit_rex(asm, w, 0, 0, (rd >> 3) & 1, false)
  // Only the encoded imm8 value one uses D1. Keep zero/other counts intact,
  // including their defined or undefined status-flag behavior.
  if (imm & 0xFF) == 1 then
    asm = _emit8(asm, 0xD1)
    return _emit_modrm(asm, 3, subop, rd & 7)
  end if
  asm = _emit8(asm, 0xC1)
  asm = _emit_modrm(asm, 3, subop, rd & 7)
  asm = _emit8(asm, imm)
  return asm
end function

/// Encode or manage shl r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function shl_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.shl_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 4, reg_name, imm, 1) end function

/// Rotate a 64-bit register left by an immediate count.
/// @param asm Native assembler state.
/// @param reg_name Register to rotate.
/// @param imm Immediate rotation count.
function rol_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.rol_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 0, reg_name, imm, 1) end function

/// Rotate a 64-bit register right by an immediate count.
/// @param asm Native assembler state.
/// @param reg_name Register to rotate.
/// @param imm Immediate rotation count.
function ror_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.ror_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 1, reg_name, imm, 1) end function
/// Encode or manage shr r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function shr_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.shr_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 5, reg_name, imm, 1) end function
/// Encode or manage sar r64 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function sar_r64_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.sar_r64_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 7, reg_name, imm, 1) end function
/// Encode or manage shl r32 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function shl_r32_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.shl_r32_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 4, reg_name, imm, 0) end function
/// Encode or manage sar r32 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function sar_r32_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.sar_r32_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 7, reg_name, imm, 0) end function
/// Encode or manage shr r32 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function shr_r32_imm8(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.shr_r32_imm8(asm, reg_name, imm)
    return ac.sync(asm)
  end if
 return _emit_shift_imm8(asm, 5, reg_name, imm, 0) end function

/// Encode or manage sar rax imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function sar_rax_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.sar_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
 return sar_r64_imm8(asm, "rax", imm) end function
/// Encode or manage shl rax imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function shl_rax_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.shl_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
 return shl_r64_imm8(asm, "rax", imm) end function

/// Encode or manage neg r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function neg_r64(asm, reg_name)
  if asm.arch == "arm64" then
    ac.neg_r64(asm, reg_name)
    return ac.sync(asm)
  end if
  rd = _rid_any(reg_name)
  if rd < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (rd >> 3) & 1, false)
  asm = _emit8(asm, 0xF7)
  asm = _emit_modrm(asm, 3, 3, rd & 7)
  return asm
end function

/// Encode or manage neg rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function neg_rax(asm)
  if asm.arch == "arm64" then
    ac.neg_rax(asm)
    return ac.sync(asm)
  end if
  return neg_r64(asm, "rax")
end function

/// Encode or manage cmp rax r10 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function cmp_rax_r10(asm)
  if asm.arch == "arm64" then
    ac.cmp_rax_r10(asm)
    return ac.sync(asm)
  end if
  return cmp_r64_r64(asm, "rax", "r10")
end function

/// Encode or manage cmp rax imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
/// @returns The resulting `struct` value.
function cmp_rax_imm8(asm as struct, imm as int) returns struct
  if asm.arch == "arm64" then
    ac.cmp_rax_imm8(asm, imm)
    return ac.sync(asm)
  end if
  return cmp_r64_imm8(asm, "rax", imm)
end function

/// Encode or manage cmp rax imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function cmp_rax_imm32(asm, imm)
  if asm.arch == "arm64" then
    ac.cmp_rax_imm32(asm, imm)
    return ac.sync(asm)
  end if
  return cmp_r64_imm(asm, "rax", imm)
end function

/// Encode or manage test rax imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function test_rax_imm32(asm, imm)
  if asm.arch == "arm64" then
    ac.test_rax_imm32(asm, imm)
    return ac.sync(asm)
  end if
  // Keep the compatibility alias on the same canonical encoding path.
  return test_r64_imm32(asm, "rax", imm)
end function

/// Encode or manage xor ecx ecx in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function xor_ecx_ecx(asm)
  if asm.arch == "arm64" then
    ac.xor_ecx_ecx(asm)
    return ac.sync(asm)
  end if
  return xor_r32_r32(asm, "ecx", "ecx")
end function

/// Encode or manage xor eax eax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function xor_eax_eax(asm)
  if asm.arch == "arm64" then
    ac.xor_eax_eax(asm)
    return ac.sync(asm)
  end if
  return xor_r32_r32(asm, "eax", "eax")
end function

/// Updates add rcx imm8.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function add_rcx_imm8(asm, imm)
  if asm.arch == "arm64" then
    ac.add_rcx_imm8(asm, imm)
    return ac.sync(asm)
  end if
  return add_r64_imm8(asm, "rcx", imm)
end function

/// Updates add rcx imm32.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function add_rcx_imm32(asm, imm)
  if asm.arch == "arm64" then
    ac.add_rcx_imm32(asm, imm)
    return ac.sync(asm)
  end if
  return add_r64_imm(asm, "rcx", imm)
end function

/// Encode or manage sub rsp imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function sub_rsp_imm8(asm, imm)
  if imm == 0 then return asm end if
  return sub_r64_imm(asm, "rsp", imm)
end function

/// Updates add rsp imm8.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function add_rsp_imm8(asm, imm)
  if imm == 0 then return asm end if
  return add_r64_imm(asm, "rsp", imm)
end function

/// Encode or manage sub rsp imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function sub_rsp_imm32(asm, imm)
  return sub_rsp_imm8(asm, imm)
end function

/// Updates add rsp imm32.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function add_rsp_imm32(asm, imm)
  return add_rsp_imm8(asm, imm)
end function

/// Encode or manage mov r64 membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function mov_r64_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.mov_r64_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 1, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage mov membase disp r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function mov_membase_disp_r64(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.mov_membase_disp_r64(asm, base, disp, src)
    return ac.sync(asm)
  end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 1, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x89)
  asm = _emit_mem_tail(asm, sreg & 7, b, disp)
  return asm
end function

/// Encode or manage mov r32 membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function mov_r32_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.mov_r32_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage mov membase disp r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function mov_membase_disp_r32(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.mov_membase_disp_r32(asm, base, disp, src)
    return ac.sync(asm)
  end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x89)
  asm = _emit_mem_tail(asm, sreg & 7, b, disp)
  return asm
end function

/// Emit a 16-bit MOV from base-plus-displacement memory into a general register.
/// Returns the updated assembler, or the unchanged state for invalid registers.
/// @param asm Assembler state receiving the instruction bytes.
/// @param dst Destination general-register identifier.
/// @param base General register holding the base address.
/// @param disp Byte displacement added to the base address.
function mov_r16_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.mov_r16_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  return _emit_mem_tail(asm, d & 7, b, disp)
end function

/// Emit a 16-bit MOV from a general register into base-plus-displacement memory.
/// Returns the updated assembler, or the unchanged state for invalid registers.
/// @param asm Assembler state receiving the instruction bytes.
/// @param base General register holding the destination base address.
/// @param disp Byte displacement added to the base address.
/// @param src Source general-register identifier.
function mov_membase_disp_r16(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.mov_membase_disp_r16(asm, base, disp, src)
    return ac.sync(asm)
  end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, (sreg >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x89)
  return _emit_mem_tail(asm, sreg & 7, b, disp)
end function

/// Encode or manage lock cmpxchg membase disp r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function lock_cmpxchg_membase_disp_r32(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.lock_cmpxchg_membase_disp_r32(asm, base, disp, src)
    return ac.sync(asm)
  end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  asm = _emit8(asm, 0xF0)
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xB1)
  asm = _emit_mem_tail(asm, sreg & 7, b, disp)
  return asm
end function

/// Encode or manage lock cmpxchg membase disp r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function lock_cmpxchg_membase_disp_r64(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.lock_cmpxchg_membase_disp_r64(asm, base, disp, src)
    return ac.sync(asm)
  end if
  // CMPXCHG implicitly compares RAX with the qword destination and returns the
  // observed destination in RAX when the exchange does not occur.
  sreg = _rid_any(src)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  asm = _emit8(asm, 0xF0)
  asm = _emit_rex(asm, 1, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xB1)
  asm = _emit_mem_tail(asm, sreg & 7, b, disp)
  return asm
end function

/// Encode or manage mov r8 membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function mov_r8_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.mov_r8_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  if _is_r8_name(dst) == false then return error(1, "mov_r8_membase_disp requires an 8-bit dst register") end if
  d = _rid_any(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  force = _is_force_rex_8(dst)
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, force)
  asm = _emit8(asm, 0x8A)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage mov membase disp r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function mov_membase_disp_r8(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.mov_membase_disp_r8(asm, base, disp, src)
    return ac.sync(asm)
  end if
  if _is_r8_name(src) == false then return error(1, "mov_membase_disp_r8 requires an 8-bit src register") end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  force = _is_force_rex_8(src)
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, force)
  asm = _emit8(asm, 0x88)
  asm = _emit_mem_tail(asm, sreg & 7, b, disp)
  return asm
end function

/// Encode or manage mov membase disp imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param imm Value supplied for `imm`.
/// @param qword Value supplied for `qword`.
function mov_membase_disp_imm32(asm, base, disp, imm, qword)
  if asm.arch == "arm64" then
    ac.mov_membase_disp_imm32(asm, base, disp, imm, qword)
    return ac.sync(asm)
  end if
  b = _rid_any(base)
  if b < 0 then return asm end if
  w = 0
  if qword then w = 1 end if
  asm = _emit_rex(asm, w, 0, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0xC7)
  asm = _emit_mem_tail(asm, 0, b, disp)
  asm = _emit32(asm, imm)
  return asm
end function

/// Encode or manage mov membase disp imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param imm Value supplied for `imm`.
function mov_membase_disp_imm8(asm, base, disp, imm)
  if asm.arch == "arm64" then
    ac.mov_membase_disp_imm8(asm, base, disp, imm)
    return ac.sync(asm)
  end if
  b = _rid_any(base)
  if b < 0 then return asm end if
  asm = _emit_rex(asm, 0, 0, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0xC6)
  asm = _emit_mem_tail(asm, 0, b, disp)
  asm = _emit8(asm, imm)
  return asm
end function

/// Encode or manage lea r64 membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function lea_r64_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.lea_r64_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 1, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8D)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage mov rax rsp disp8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param disp Value supplied for `disp`.
function mov_rax_rsp_disp8(asm, disp)
  if asm.arch == "arm64" then
    ac.mov_rax_rsp_disp8(asm, disp)
    return ac.sync(asm)
  end if
  return mov_r64_membase_disp(asm, "rax", "rsp", disp)
end function

/// Encode or manage mov rsp disp8 rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param disp Value supplied for `disp`.
function mov_rsp_disp8_rax(asm, disp)
  if asm.arch == "arm64" then
    ac.mov_rsp_disp8_rax(asm, disp)
    return ac.sync(asm)
  end if
  return mov_membase_disp_r64(asm, "rsp", disp, "rax")
end function

/// Encode or manage mov rax rsp disp32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param disp Value supplied for `disp`.
/// @returns The resulting `struct` value.
function mov_rax_rsp_disp32(asm as struct, disp as int) returns struct
  if asm.arch == "arm64" then
    ac.mov_rax_rsp_disp32(asm, disp)
    return ac.sync(asm)
  end if
  return mov_r64_membase_disp(asm, "rax", "rsp", disp)
end function

/// Encode or manage mov rsp disp32 rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param disp Value supplied for `disp`.
/// @returns The resulting `struct` value.
function mov_rsp_disp32_rax(asm as struct, disp as int) returns struct
  if asm.arch == "arm64" then
    ac.mov_rsp_disp32_rax(asm, disp)
    return ac.sync(asm)
  end if
  return mov_membase_disp_r64(asm, "rsp", disp, "rax")
end function

/// Encode or manage grp1 r8 imm8 in the native x64 assembler.
/// @internal
function _grp1_r8_imm8(asm, subop, reg8, imm)
  r = _rid_any(reg8)
  if r < 0 then return asm end if
  // AL's accumulator opcode is one byte shorter than group-1 plus ModRM.
  if r == 0 then
    asm = _emit8(asm, (subop << 3) | 4)
    return _emit8(asm, imm)
  end if
  force = _is_force_rex_8(reg8)
  asm = _emit_rex(asm, 0, 0, 0, (r >> 3) & 1, force)
  asm = _emit8(asm, 0x80)
  asm = _emit_modrm(asm, 3, subop, r & 7)
  asm = _emit8(asm, imm)
  return asm
end function

/// Encode or manage and r8 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param imm Value supplied for `imm`.
function and_r8_imm8(asm, reg8, imm)
  if asm.arch == "arm64" then
    ac.and_r8_imm8(asm, reg8, imm)
    return ac.sync(asm)
  end if
 return _grp1_r8_imm8(asm, 4, reg8, imm) end function
/// Encode or manage or r8 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param imm Value supplied for `imm`.
function or_r8_imm8(asm, reg8, imm)
  if asm.arch == "arm64" then
    ac.or_r8_imm8(asm, reg8, imm)
    return ac.sync(asm)
  end if
 return _grp1_r8_imm8(asm, 1, reg8, imm) end function
/// Encode or manage xor r8 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param imm Value supplied for `imm`.
function xor_r8_imm8(asm, reg8, imm)
  if asm.arch == "arm64" then
    ac.xor_r8_imm8(asm, reg8, imm)
    return ac.sync(asm)
  end if
 return _grp1_r8_imm8(asm, 6, reg8, imm) end function
/// Updates add r8 imm8.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param imm Value supplied for `imm`.
function add_r8_imm8(asm, reg8, imm)
  if asm.arch == "arm64" then
    ac.add_r8_imm8(asm, reg8, imm)
    return ac.sync(asm)
  end if
 return _grp1_r8_imm8(asm, 0, reg8, imm) end function
/// Encode or manage sub r8 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param imm Value supplied for `imm`.
function sub_r8_imm8(asm, reg8, imm)
  if asm.arch == "arm64" then
    ac.sub_r8_imm8(asm, reg8, imm)
    return ac.sync(asm)
  end if
 return _grp1_r8_imm8(asm, 5, reg8, imm) end function

/// Encode or manage cmp r8 imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param imm Value supplied for `imm`.
function cmp_r8_imm8(asm, reg8, imm)
  if asm.arch == "arm64" then
    ac.cmp_r8_imm8(asm, reg8, imm)
    return ac.sync(asm)
  end if
  if imm == 0 then
    return test_r8_r8(asm, reg8, reg8)
  end if
  return _grp1_r8_imm8(asm, 7, reg8, imm)
end function

/// Encode or manage test r64 imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
/// @param imm Value supplied for `imm`.
function test_r64_imm32(asm, reg_name, imm)
  if asm.arch == "arm64" then
    ac.test_r64_imm32(asm, reg_name, imm)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  // The RAX-specific opcode omits ModRM without changing TEST semantics.
  if r == 0 then
    asm = _emit8(asm, 0xA9)
    return _emit32(asm, imm)
  end if
  asm = _emit8(asm, 0xF7)
  asm = _emit_modrm(asm, 3, 0, r & 7)
  asm = _emit32(asm, imm)
  return asm
end function

/// Encode or manage cmp r8 membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg8 Value supplied for `reg8`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function cmp_r8_membase_disp(asm, reg8, base, disp)
  if asm.arch == "arm64" then
    ac.cmp_r8_membase_disp(asm, reg8, base, disp)
    return ac.sync(asm)
  end if
  if _is_r8_name(reg8) == false then return error(1, "cmp_r8_membase_disp requires an 8-bit reg") end if
  r = _rid_any(reg8)
  b = _rid_any(base)
  if r < 0 or b < 0 then return asm end if
  force = _is_force_rex_8(reg8)
  rex_r = 0
  if r >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, force)
  asm = _emit8(asm, 0x3A)
  asm = _emit_mem_tail(asm, r & 7, b, disp)
  return asm
end function

/// Encode or manage cmp membase disp imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param imm Value supplied for `imm`.
function cmp_membase_disp_imm8(asm, base, disp, imm)
  if asm.arch == "arm64" then
    ac.cmp_membase_disp_imm8(asm, base, disp, imm)
    return ac.sync(asm)
  end if
  b = _rid_any(base)
  if b < 0 then return asm end if
  asm = _emit_rex(asm, 0, 0, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x80)
  asm = _emit_mem_tail(asm, 7, b, disp)
  asm = _emit8(asm, imm)
  return asm
end function

/// Encode or manage movzx r32 membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst32 Value supplied for `dst32`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function movzx_r32_membase_disp(asm, dst32, base, disp)
  if asm.arch == "arm64" then
    ac.movzx_r32_membase_disp(asm, dst32, base, disp)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst32) == false then return error(1, "movzx_r32_membase_disp requires 32-bit dst") end if
  d = _rid_any(dst32)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xB6)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage bsf r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst32 Value supplied for `dst32`.
/// @param src32 Value supplied for `src32`.
function bsf_r32_r32(asm, dst32, src32)
  if asm.arch == "arm64" then
    ac.bsf_r32_r32(asm, dst32, src32)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst32) == false or _is_r32_name(src32) == false then return error(1, "bsf_r32_r32 requires (r32, r32)") end if
  d = _rid_any(dst32)
  s = _rid_any(src32)
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  rex_b = 0
  if s >= 8 then rex_b = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, rex_b, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xBC)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Encode or manage bsr r32 r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst32 Value supplied for `dst32`.
/// @param src32 Value supplied for `src32`.
function bsr_r32_r32(asm, dst32, src32)
  if asm.arch == "arm64" then
    ac.bsr_r32_r32(asm, dst32, src32)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst32) == false or _is_r32_name(src32) == false then return error(1, "bsr_r32_r32 requires (r32, r32)") end if
  d = _rid_any(dst32)
  s = _rid_any(src32)
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  rex_b = 0
  if s >= 8 then rex_b = 1 end if
  asm = _emit_rex(asm, 0, rex_r, 0, rex_b, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xBD)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Scan a nonzero 64-bit operand; available on every x86-64 CPU.
/// @param asm Assembler receiving the instruction.
/// @param dst Destination 64-bit register.
/// @param src Nonzero source 64-bit register.
function bsf_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.bsf_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
  if _is_r64_name(dst) == false or _is_r64_name(src) == false then return error(1, "bsf_r64_r64 requires (r64, r64)") end if
  d = _rid_any(dst)
  s = _rid_any(src)
  asm = _emit_rex(asm, 1, d >> 3, 0, s >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xBC)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Scan a nonzero 64-bit operand; available on every x86-64 CPU.
/// @param asm Assembler receiving the instruction.
/// @param dst Destination 64-bit register.
/// @param src Nonzero source 64-bit register.
function bsr_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.bsr_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
  if _is_r64_name(dst) == false or _is_r64_name(src) == false then return error(1, "bsr_r64_r64 requires (r64, r64)") end if
  d = _rid_any(dst)
  s = _rid_any(src)
  asm = _emit_rex(asm, 1, d >> 3, 0, s >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xBD)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Carry-less multiply selected qwords; requires CPUID.PCLMULQDQ.
/// @param asm Assembler receiving the instruction.
/// @param dst XMM destination and first source.
/// @param src XMM second source.
/// @param imm Qword selector (bits 0 and 4), an unsigned byte.
function pclmulqdq_xmm_xmm_imm8(asm, dst, src, imm)
  if asm.arch == "arm64" then
    ac.pclmulqdq_xmm_xmm_imm8(asm, dst, src, imm)
    return ac.sync(asm)
  end if
  if imm < 0 or imm > 255 then return error(1, "PCLMULQDQ selector must fit imm8") end if
  d = _xmm_id(dst)
  s = _xmm_id(src)
  if d < 0 or s < 0 then return error(1, "PCLMULQDQ requires XMM registers") end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, d >> 3, 0, s >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x3A)
  asm = _emit8(asm, 0x44)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  asm = _emit8(asm, imm)
  return asm
end function

/// Bitwise AND two SSE2 vectors.
/// @param asm Assembler receiving the instruction.
/// @param dst XMM destination and first source.
/// @param src XMM second source.
function pand_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.pand_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst)
  s = _xmm_id(src)
  if d < 0 or s < 0 then return error(1, "PAND requires XMM registers") end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, d >> 3, 0, s >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xDB)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Shift an SSE2 vector by bytes with zero fill, not individual lanes.
/// @param asm Assembler receiving the instruction.
/// @param dst XMM register to shift.
/// @param imm Unsigned byte count (16 or more clears the vector).
function psrldq_xmm_imm8(asm, dst, imm)
  if asm.arch == "arm64" then
    ac.psrldq_xmm_imm8(asm, dst, imm)
    return ac.sync(asm)
  end if
  if imm < 0 or imm > 255 then return error(1, "psrldq count must fit imm8") end if
  d = _xmm_id(dst)
  if d < 0 then return error(1, "psrldq requires an XMM register") end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, 0, 0, d >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x73)
  asm = _emit_modrm(asm, 3, 3, d & 7)
  asm = _emit8(asm, imm)
  return asm
end function

/// Shift an SSE2 vector by bytes with zero fill, not individual lanes.
/// @param asm Assembler receiving the instruction.
/// @param dst XMM register to shift.
/// @param imm Unsigned byte count (16 or more clears the vector).
function pslldq_xmm_imm8(asm, dst, imm)
  if asm.arch == "arm64" then
    ac.pslldq_xmm_imm8(asm, dst, imm)
    return ac.sync(asm)
  end if
  if imm < 0 or imm > 255 then return error(1, "pslldq count must fit imm8") end if
  d = _xmm_id(dst)
  if d < 0 then return error(1, "pslldq requires an XMM register") end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, 0, 0, d >> 3, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x73)
  asm = _emit_modrm(asm, 3, 7, d & 7)
  asm = _emit8(asm, imm)
  return asm
end function

/// Emit SSE4.2 CRC32 r64, qword [base+disp]. Callers must dispatch on CPUID.SSE4.2; this instruction implements CRC-32C, not CRC-32/IEEE.
/// @param asm Value supplied for `asm`.
/// @param dst64 Value supplied for `dst64`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function crc32_r64_membase_disp(asm, dst64, base, disp)
  if asm.arch == "arm64" then
    ac.crc32_r64_membase_disp(asm, dst64, base, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst64)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 1, (d >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x38)
  asm = _emit8(asm, 0xF1)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage crc32 r32 membase disp8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst32 Value supplied for `dst32`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function crc32_r32_membase_disp8(asm, dst32, base, disp)
  if asm.arch == "arm64" then
    ac.crc32_r32_membase_disp8(asm, dst32, base, disp)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst32) == false then return error(1, "crc32_r32_membase_disp8 requires a 32-bit destination") end if
  d = _rid_any(dst32)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x38)
  asm = _emit8(asm, 0xF0)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage inc r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function inc_r64(asm, reg_name)
  if asm.arch == "arm64" then
    ac.inc_r64(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_modrm(asm, 3, 0, r & 7)
  return asm
end function

/// Encode or manage dec r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function dec_r64(asm, reg_name)
  if asm.arch == "arm64" then
    ac.dec_r64(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_modrm(asm, 3, 1, r & 7)
  return asm
end function

/// Encode or manage inc r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function inc_r32(asm, reg_name)
  if asm.arch == "arm64" then
    ac.inc_r32(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 0, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_modrm(asm, 3, 0, r & 7)
  return asm
end function

/// Encode or manage dec r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function dec_r32(asm, reg_name)
  if asm.arch == "arm64" then
    ac.dec_r32(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 0, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_modrm(asm, 3, 1, r & 7)
  return asm
end function

/// Encode or manage inc membase disp qword in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function inc_membase_disp_qword(asm, base, disp)
  if asm.arch == "arm64" then
    ac.inc_membase_disp_qword(asm, base, disp)
    return ac.sync(asm)
  end if
  b = _rid_any(base)
  if b < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_mem_tail(asm, 0, b, disp)
  return asm
end function

/// Encode or manage dec membase disp qword in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function dec_membase_disp_qword(asm, base, disp)
  if asm.arch == "arm64" then
    ac.dec_membase_disp_qword(asm, base, disp)
    return ac.sync(asm)
  end if
  b = _rid_any(base)
  if b < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0xFF)
  asm = _emit_mem_tail(asm, 1, b, disp)
  return asm
end function

/// Encode or manage mov r9d imm32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param imm Value supplied for `imm`.
function mov_r9d_imm32(asm, imm)
  if asm.arch == "arm64" then
    ac.mov_r9d_imm32(asm, imm)
    return ac.sync(asm)
  end if
  return mov_r32_imm32(asm, "r9d", imm)
end function

/// Encode or manage mov r8d edx in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_r8d_edx(asm)
  if asm.arch == "arm64" then
    ac.mov_r8d_edx(asm)
    return ac.sync(asm)
  end if
  return mov_r32_r32(asm, "r8d", "edx")
end function

/// Encode or manage mov qword ptr rsp20 rax zero in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function mov_qword_ptr_rsp20_rax_zero(asm)
  if asm.arch == "arm64" then
    ac.mov_qword_ptr_rsp20_rax_zero(asm)
    return ac.sync(asm)
  end if
  asm = xor_r32_r32(asm, "eax", "eax")
  asm = mov_membase_disp_r64(asm, "rsp", 0x20, "rax")
  return asm
end function

/// Look up an optional module-ABI address slot without allocating empty maps.
/// @internal
function _shared_slot(slots, label)
  if typeof(slots) != "struct" then return "" end if
  return t.fastmap_get(slots, label, "")
end function

/// Reference a local function-address slot without recursively remapping it.
/// @internal
function _emit_rip_indirect(asm, modrm, slot)
  asm = _emit8(asm, 0xFF)
  asm = _emit8(asm, modrm)
  p = pos(asm)
  asm = _emit32(asm, 0)
  return _patch_push(asm, AsmPatch(p, slot, "rip32"))
end function

/// Load an address slot, preserving flags and every other register.
/// @internal
function _emit_rip_pointer(asm, dst, slot)
  rd = _rid_any(dst)
  if rd < 0 then return asm end if
  asm = _emit_rex(asm, 1, (rd >> 3) & 1, 0, 0, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_modrm(asm, 0, rd & 7, 5)
  p = pos(asm)
  asm = _emit32(asm, 0)
  return _patch_push(asm, AsmPatch(p, slot, "rip32"))
end function

/// Store through a data-address slot, preserving flags, registers and RSP.
/// No call or safepoint occurs while the saved scratch register is on the stack.
/// @internal
function _emit_shared_store(asm, src, slot, qword)
  scratch = "r10"
  if _rid_any(src) == 10 then scratch = "r11" end if
  asm = push_reg(asm, scratch)
  asm = _emit_rip_pointer(asm, scratch, slot)
  if qword then
    asm = mov_membase_disp_r64(asm, scratch, 0, src)
  else
    asm = mov_membase_disp_r32(asm, scratch, 0, src)
  end if
  return pop_reg(asm, scratch)
end function

/// Encode or manage mov eax rip dword in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_eax_rip_dword(asm, label)
  if asm.arch == "arm64" then
    ac.mov_eax_rip_dword(asm, label)
    return ac.sync(asm)
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then
    asm = _emit_rip_pointer(asm, "rax", slot)
    return mov_r32_membase_disp(asm, "eax", "rax", 0)
  end if
  asm = _emit8(asm, 0x8B)
  asm = _emit8(asm, 0x05)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rip dword eax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rip_dword_eax(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rip_dword_eax(asm, label)
    return ac.sync(asm)
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then return _emit_shared_store(asm, "eax", slot, false) end if
  asm = _emit8(asm, 0x89)
  asm = _emit8(asm, 0x05)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rax rip qword in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rax_rip_qword(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rax_rip_qword(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_r64_membase_disp(asm, "rax", "r10", tmp_off)
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then
    asm = _emit_rip_pointer(asm, "rax", slot)
    return mov_r64_membase_disp(asm, "rax", "rax", 0)
  end if
  asm = _emit_rex(asm, 1, 0, 0, 0, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit8(asm, 0x05)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rdx rip qword in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rdx_rip_qword(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rdx_rip_qword(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_r64_membase_disp(asm, "rdx", "r10", tmp_off)
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then
    asm = _emit_rip_pointer(asm, "rdx", slot)
    return mov_r64_membase_disp(asm, "rdx", "rdx", 0)
  end if
  asm = _emit_rex(asm, 1, 0, 0, 0, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit8(asm, 0x15)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rip qword rax in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rip_qword_rax(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rip_qword_rax(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_membase_disp_r64(asm, "r10", tmp_off, "rax")
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then return _emit_shared_store(asm, "rax", slot, true) end if
  asm = _emit_rex(asm, 1, 0, 0, 0, false)
  asm = _emit8(asm, 0x89)
  asm = _emit8(asm, 0x05)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rip qword rdx in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rip_qword_rdx(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rip_qword_rdx(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_membase_disp_r64(asm, "r10", tmp_off, "rdx")
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then return _emit_shared_store(asm, "rdx", slot, true) end if
  asm = _emit_rex(asm, 1, 0, 0, 0, false)
  asm = _emit8(asm, 0x89)
  asm = _emit8(asm, 0x15)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rip qword r11 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rip_qword_r11(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rip_qword_r11(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_membase_disp_r64(asm, "r10", tmp_off, "r11")
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then return _emit_shared_store(asm, "r11", slot, true) end if
  asm = _emit_rex(asm, 1, 1, 0, 0, false)
  asm = _emit8(asm, 0x89)
  asm = _emit8(asm, 0x1D)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rip qword r8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rip_qword_r8(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rip_qword_r8(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_membase_disp_r64(asm, "r10", tmp_off, "r8")
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then return _emit_shared_store(asm, "r8", slot, true) end if
  asm = _emit_rex(asm, 1, 1, 0, 0, false)
  asm = _emit8(asm, 0x89)
  asm = _emit8(asm, 0x05)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov rip qword r9 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param label Value supplied for `label`.
function mov_rip_qword_r9(asm, label)
  if asm.arch == "arm64" then
    ac.mov_rip_qword_r9(asm, label)
    return ac.sync(asm)
  end if
  tmp_off = _gc_tmp_context_offset(label)
  if tmp_off >= 0 then
    asm = push_reg(asm, "r10")
    asm = mov_r10_gs_qword_28(asm)
    asm = mov_membase_disp_r64(asm, "r10", tmp_off, "r9")
    asm = pop_reg(asm, "r10")
    return asm
  end if
  slot = _shared_slot(asm.shared_data_slots, label)
  if slot != "" then return _emit_shared_store(asm, "r9", slot, true) end if
  asm = _emit_rex(asm, 1, 1, 0, 0, false)
  asm = _emit8(asm, 0x89)
  asm = _emit8(asm, 0x0D)
  p = pos(asm)
  asm = _emit32(asm, 0)
  asm = _patch_push(asm, AsmPatch(p, label, "rip32"))
  return asm
end function

/// Encode or manage mov r64 mem bis in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param index_reg Value supplied for `index_reg`.
/// @param scale Value supplied for `scale`.
/// @param disp Value supplied for `disp`.
function mov_r64_mem_bis(asm, dst, base, index_reg, scale, disp)
  if asm.arch == "arm64" then
    ac.mov_r64_mem_bis(asm, dst, base, index_reg, scale, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  idx = _rid_any(index_reg)
  if d < 0 or b < 0 or idx < 0 then return asm end if
  if (idx & 7) == 4 then return error(1, "SIB index cannot be rsp/r12") end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  // Reject an invalid scale before mutating the instruction stream.
  scale_bits = _scale_bits(scale)
  asm = _emit_rex(asm, 1, rex_r, (idx >> 3) & 1, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_mem_bis_tail(asm, d & 7, b, idx, scale_bits, disp)
  return asm
end function

/// Encode or manage mov mem bis r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param index_reg Value supplied for `index_reg`.
/// @param scale Value supplied for `scale`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function mov_mem_bis_r64(asm, base, index_reg, scale, disp, src)
  if asm.arch == "arm64" then
    ac.mov_mem_bis_r64(asm, base, index_reg, scale, disp, src)
    return ac.sync(asm)
  end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  idx = _rid_any(index_reg)
  if sreg < 0 or b < 0 or idx < 0 then return asm end if
  if (idx & 7) == 4 then return error(1, "SIB index cannot be rsp/r12") end if
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  // Reject an invalid scale before mutating the instruction stream.
  scale_bits = _scale_bits(scale)
  asm = _emit_rex(asm, 1, rex_r, (idx >> 3) & 1, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x89)
  asm = _emit_mem_bis_tail(asm, sreg & 7, b, idx, scale_bits, disp)
  return asm
end function

/// Encode or manage mov r32 mem bis in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param index_reg Value supplied for `index_reg`.
/// @param scale Value supplied for `scale`.
/// @param disp Value supplied for `disp`.
function mov_r32_mem_bis(asm, dst, base, index_reg, scale, disp)
  if asm.arch == "arm64" then
    ac.mov_r32_mem_bis(asm, dst, base, index_reg, scale, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  idx = _rid_any(index_reg)
  if d < 0 or b < 0 or idx < 0 then return asm end if
  if (idx & 7) == 4 then return error(1, "SIB index cannot be rsp/r12") end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  // Reject an invalid scale before mutating the instruction stream.
  scale_bits = _scale_bits(scale)
  asm = _emit_rex(asm, 0, rex_r, (idx >> 3) & 1, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8B)
  asm = _emit_mem_bis_tail(asm, d & 7, b, idx, scale_bits, disp)
  return asm
end function

/// Encode or manage mov mem bis r32 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param index_reg Value supplied for `index_reg`.
/// @param scale Value supplied for `scale`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function mov_mem_bis_r32(asm, base, index_reg, scale, disp, src)
  if asm.arch == "arm64" then
    ac.mov_mem_bis_r32(asm, base, index_reg, scale, disp, src)
    return ac.sync(asm)
  end if
  sreg = _rid_any(src)
  b = _rid_any(base)
  idx = _rid_any(index_reg)
  if sreg < 0 or b < 0 or idx < 0 then return asm end if
  if (idx & 7) == 4 then return error(1, "SIB index cannot be rsp/r12") end if
  rex_r = 0
  if sreg >= 8 then rex_r = 1 end if
  // Reject an invalid scale before mutating the instruction stream.
  scale_bits = _scale_bits(scale)
  asm = _emit_rex(asm, 0, rex_r, (idx >> 3) & 1, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x89)
  asm = _emit_mem_bis_tail(asm, sreg & 7, b, idx, scale_bits, disp)
  return asm
end function

/// Encode or manage lea r64 mem bis in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param index_reg Value supplied for `index_reg`.
/// @param scale Value supplied for `scale`.
/// @param disp Value supplied for `disp`.
function lea_r64_mem_bis(asm, dst, base, index_reg, scale, disp)
  if asm.arch == "arm64" then
    ac.lea_r64_mem_bis(asm, dst, base, index_reg, scale, disp)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  b = _rid_any(base)
  idx = _rid_any(index_reg)
  if d < 0 or b < 0 or idx < 0 then return asm end if
  if (idx & 7) == 4 then return error(1, "SIB index cannot be rsp/r12") end if
  rex_r = 0
  if d >= 8 then rex_r = 1 end if
  // Reject an invalid scale before mutating the instruction stream.
  scale_bits = _scale_bits(scale)
  asm = _emit_rex(asm, 1, rex_r, (idx >> 3) & 1, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x8D)
  asm = _emit_mem_bis_tail(asm, d & 7, b, idx, scale_bits, disp)
  return asm
end function

/// Encode or manage shl r64 cl in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function shl_r64_cl(asm, reg_name)
  if asm.arch == "arm64" then
    ac.shl_r64_cl(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xD3)
  asm = _emit_modrm(asm, 3, 4, r & 7)
  return asm
end function

/// Encode or manage shr r64 cl in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function shr_r64_cl(asm, reg_name)
  if asm.arch == "arm64" then
    ac.shr_r64_cl(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xD3)
  asm = _emit_modrm(asm, 3, 5, r & 7)
  return asm
end function

/// Encode or manage sar r64 cl in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function sar_r64_cl(asm, reg_name)
  if asm.arch == "arm64" then
    ac.sar_r64_cl(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xD3)
  asm = _emit_modrm(asm, 3, 7, r & 7)
  return asm
end function

/// Encode or manage imul r64 r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function imul_r64_r64(asm, dst, src)
  if asm.arch == "arm64" then
    ac.imul_r64_r64(asm, dst, src)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  sreg = _rid_any(src)
  if d < 0 or sreg < 0 then return asm end if
  asm = _emit_rex(asm, 1, (d >> 3) & 1, 0, (sreg >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xAF)
  asm = _emit_modrm(asm, 3, d & 7, sreg & 7)
  return asm
end function

/// Encode or manage imul r64 r64 imm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
/// @param imm Value supplied for `imm`.
function imul_r64_r64_imm(asm, dst, src, imm)
  if asm.arch == "arm64" then
    ac.imul_r64_r64_imm(asm, dst, src, imm)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  sreg = _rid_any(src)
  if d < 0 or sreg < 0 then return asm end if
  asm = _emit_rex(asm, 1, (d >> 3) & 1, 0, (sreg >> 3) & 1, false)
  if imm >= -128 and imm <= 127 then
    asm = _emit8(asm, 0x6B)
    asm = _emit_modrm(asm, 3, d & 7, sreg & 7)
    asm = _emit8(asm, imm)
    return asm
  end if
  asm = _emit8(asm, 0x69)
  asm = _emit_modrm(asm, 3, d & 7, sreg & 7)
  asm = _emit32(asm, imm)
  return asm
end function

/// Encode or manage cqo in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function cqo(asm)
  if asm.arch == "arm64" then
    ac.cqo(asm)
    return ac.sync(asm)
  end if
  asm = _emit_rex(asm, 1, 0, 0, 0, false)
  asm = _emit8(asm, 0x99)
  return asm
end function

/// Encode or manage idiv r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function idiv_r64(asm, reg_name)
  if asm.arch == "arm64" then
    ac.idiv_r64(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xF7)
  asm = _emit_modrm(asm, 3, 7, r & 7)
  return asm
end function

/// Encode or manage div r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param reg_name Value supplied for `reg_name`.
function div_r64(asm, reg_name)
  if asm.arch == "arm64" then
    ac.div_r64(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xF7)
  asm = _emit_modrm(asm, 3, 6, r & 7)
  return asm
end function

/// Set a register bit (index modulo 64); CF receives the previous bit value.
/// @param asm Native assembler state.
/// @param dst Destination qword register.
/// @param index Register containing the bit index, reduced modulo 64.
function bts_r64_r64(asm, dst, index)
  if asm.arch == "arm64" then
    ac.bts_r64_r64(asm, dst, index)
    return ac.sync(asm)
  end if
  d = _rid_any(dst)
  i = _rid_any(index)
  if d < 0 or i < 0 then return asm end if
  asm = _emit_rex(asm, 1, (i >> 3) & 1, 0, (d >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xAB)
  return _emit_modrm(asm, 3, i & 7, d & 7)
end function

/// Read a register bit (index modulo 64) into CF without modifying it.
/// @param asm Native assembler state.
/// @param value Register containing the qword to inspect.
/// @param index Register containing the bit index, reduced modulo 64.
function bt_r64_r64(asm, value, index)
  if asm.arch == "arm64" then
    ac.bt_r64_r64(asm, value, index)
    return ac.sync(asm)
  end if
  v = _rid_any(value)
  i = _rid_any(index)
  if v < 0 or i < 0 then return asm end if
  asm = _emit_rex(asm, 1, (i >> 3) & 1, 0, (v >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xA3)
  return _emit_modrm(asm, 3, i & 7, v & 7)
end function

/// Multiply unsigned RAX by reg_name, returning the full product in RDX:RAX.
/// @param asm Native assembler state.
/// @param reg_name Source register; RAX and RDX are overwritten.
function mul_r64(asm, reg_name)
  if asm.arch == "arm64" then
    ac.mul_r64(asm, reg_name)
    return ac.sync(asm)
  end if
  r = _rid_any(reg_name)
  if r < 0 then return asm end if
  asm = _emit_rex(asm, 1, 0, 0, (r >> 3) & 1, false)
  asm = _emit8(asm, 0xF7)
  asm = _emit_modrm(asm, 3, 4, r & 7)
  return asm
end function

/// Encode or manage rep movsb in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function rep_movsb(asm)
  if asm.arch == "arm64" then
    ac.rep_movsb(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0xF3)
  asm = _emit8(asm, 0xA4)
  return asm
end function

/// Encode or manage rep movsq in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function rep_movsq(asm)
  if asm.arch == "arm64" then
    ac.rep_movsq(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0xF3)
  asm = _emit8(asm, 0x48)
  asm = _emit8(asm, 0xA5)
  return asm
end function

/// Encode or manage rep stosb in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function rep_stosb(asm)
  if asm.arch == "arm64" then
    ac.rep_stosb(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0xF3)
  asm = _emit8(asm, 0xAA)
  return asm
end function

/// Encode or manage rep stosq in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function rep_stosq(asm)
  if asm.arch == "arm64" then
    ac.rep_stosq(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0xF3)
  asm = _emit8(asm, 0x48)
  asm = _emit8(asm, 0xAB)
  return asm
end function

/// Encode or manage repe cmpsb in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function repe_cmpsb(asm)
  if asm.arch == "arm64" then
    ac.repe_cmpsb(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0xF3)
  asm = _emit8(asm, 0xA6)
  return asm
end function

/// Encode or manage cpuid in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function cpuid(asm)
  if asm.arch == "arm64" then
    ac.cpuid(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xA2)
  return asm
end function

/// Encode or manage xgetbv in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function xgetbv(asm)
  if asm.arch == "arm64" then
    ac.xgetbv(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x01)
  asm = _emit8(asm, 0xD0)
  return asm
end function

/// Encode or manage emit sse rr in the native x64 assembler.
/// @internal
function _emit_sse_rr(asm, prefix1, prefix2, opcode, dst_xmm, src_xmm)
  d = _xmm_id(dst_xmm)
  sr = _xmm_id(src_xmm)
  if d < 0 or sr < 0 then return asm end if
  if prefix1 >= 0 then asm = _emit8(asm, prefix1) end if
  if prefix2 >= 0 then asm = _emit8(asm, prefix2) end if
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (sr >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, opcode)
  asm = _emit_modrm(asm, 3, d & 7, sr & 7)
  return asm
end function

/// Encode or manage movsd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
function movsd_xmm_xmm(asm, dst_xmm, src_xmm)
  if asm.arch == "arm64" then
    ac.movsd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0xF2, -1, 0x10, dst_xmm, src_xmm)
end function

/// Updates addsd xmm xmm.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
function addsd_xmm_xmm(asm, dst_xmm, src_xmm)
  if asm.arch == "arm64" then
    ac.addsd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0xF2, -1, 0x58, dst_xmm, src_xmm)
end function

/// Encode or manage subsd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
function subsd_xmm_xmm(asm, dst_xmm, src_xmm)
  if asm.arch == "arm64" then
    ac.subsd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0xF2, -1, 0x5C, dst_xmm, src_xmm)
end function

/// Encode or manage mulsd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
function mulsd_xmm_xmm(asm, dst_xmm, src_xmm)
  if asm.arch == "arm64" then
    ac.mulsd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0xF2, -1, 0x59, dst_xmm, src_xmm)
end function

/// Encode or manage divsd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
function divsd_xmm_xmm(asm, dst_xmm, src_xmm)
  if asm.arch == "arm64" then
    ac.divsd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0xF2, -1, 0x5E, dst_xmm, src_xmm)
end function

/// Encode or manage ucomisd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param left_xmm Value supplied for `left_xmm`.
/// @param right_xmm Value supplied for `right_xmm`.
/// @returns The resulting `struct` value.
function ucomisd_xmm_xmm(asm as struct, left_xmm as string, right_xmm as string) returns struct
  if asm.arch == "arm64" then
    ac.ucomisd_xmm_xmm(asm, left_xmm, right_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0x66, -1, 0x2E, left_xmm, right_xmm)
end function

/// Encode or manage xorpd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
/// @returns The resulting `struct` value.
function xorpd_xmm_xmm(asm as struct, dst_xmm as string, src_xmm as string) returns struct
  if asm.arch == "arm64" then
    ac.xorpd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0x66, -1, 0x57, dst_xmm, src_xmm)
end function

/// Encode or manage movapd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
function movapd_xmm_xmm(asm, dst_xmm, src_xmm)
  if asm.arch == "arm64" then
    ac.movapd_xmm_xmm(asm, dst_xmm, src_xmm)
    return ac.sync(asm)
  end if
  if dst_xmm == src_xmm then return asm end if
  return _emit_sse_rr(asm, 0x66, -1, 0x28, dst_xmm, src_xmm)
end function

/// Encode or manage movsd xmm membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function movsd_xmm_membase_disp(asm, dst_xmm, base, disp)
  if asm.arch == "arm64" then
    ac.movsd_xmm_membase_disp(asm, dst_xmm, base, disp)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst_xmm)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x10)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage movsd membase disp xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src_xmm Value supplied for `src_xmm`.
function movsd_membase_disp_xmm(asm, base, disp, src_xmm)
  if asm.arch == "arm64" then
    ac.movsd_membase_disp_xmm(asm, base, disp, src_xmm)
    return ac.sync(asm)
  end if
  sreg = _xmm_id(src_xmm)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 0, (sreg >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x11)
  asm = _emit_mem_tail(asm, sreg & 7, b, disp)
  return asm
end function

/// Emit a scalar single-precision MOVSS load from memory into an XMM register.
/// Returns the updated assembler, or the unchanged state for invalid registers.
/// @param asm Assembler state receiving the instruction bytes.
/// @param dst_xmm Destination XMM-register identifier.
/// @param base General register holding the source base address.
/// @param disp Byte displacement added to the base address.
function movss_xmm_membase_disp(asm, dst_xmm, base, disp)
  if asm.arch == "arm64" then
    ac.movss_xmm_membase_disp(asm, dst_xmm, base, disp)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst_xmm)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF3)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x10)
  return _emit_mem_tail(asm, d & 7, b, disp)
end function

/// Emit a scalar single-precision MOVSS store from an XMM register into memory.
/// Returns the updated assembler, or the unchanged state for invalid registers.
/// @param asm Assembler state receiving the instruction bytes.
/// @param base General register holding the destination base address.
/// @param disp Byte displacement added to the base address.
/// @param src_xmm Source XMM-register identifier.
function movss_membase_disp_xmm(asm, base, disp, src_xmm)
  if asm.arch == "arm64" then
    ac.movss_membase_disp_xmm(asm, base, disp, src_xmm)
    return ac.sync(asm)
  end if
  sreg = _xmm_id(src_xmm)
  b = _rid_any(base)
  if sreg < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF3)
  asm = _emit_rex(asm, 0, (sreg >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x11)
  return _emit_mem_tail(asm, sreg & 7, b, disp)
end function

/// Encode or manage cvtsi2sd xmm r64 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_reg Value supplied for `src_reg`.
function cvtsi2sd_xmm_r64(asm, dst_xmm, src_reg)
  if asm.arch == "arm64" then
    ac.cvtsi2sd_xmm_r64(asm, dst_xmm, src_reg)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst_xmm)
  sr = _rid_any(src_reg)
  if d < 0 or sr < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 1, (d >> 3) & 1, 0, (sr >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x2A)
  asm = _emit_modrm(asm, 3, d & 7, sr & 7)
  return asm
end function

/// Encode or manage cvttsd2si r64 xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_reg Value supplied for `dst_reg`.
/// @param src_xmm Value supplied for `src_xmm`.
function cvttsd2si_r64_xmm(asm, dst_reg, src_xmm)
  if asm.arch == "arm64" then
    ac.cvttsd2si_r64_xmm(asm, dst_reg, src_xmm)
    return ac.sync(asm)
  end if
  d = _rid_any(dst_reg)
  sr = _xmm_id(src_xmm)
  if d < 0 or sr < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 1, (d >> 3) & 1, 0, (sr >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x2C)
  asm = _emit_modrm(asm, 3, d & 7, sr & 7)
  return asm
end function

/// Encode or manage roundsd xmm xmm imm8 in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_xmm Value supplied for `src_xmm`.
/// @param imm8 Value supplied for `imm8`.
function roundsd_xmm_xmm_imm8(asm, dst_xmm, src_xmm, imm8)
  if asm.arch == "arm64" then
    ac.roundsd_xmm_xmm_imm8(asm, dst_xmm, src_xmm, imm8)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst_xmm)
  sr = _xmm_id(src_xmm)
  if d < 0 or sr < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (sr >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x3A)
  asm = _emit8(asm, 0x0B)
  asm = _emit_modrm(asm, 3, d & 7, sr & 7)
  asm = _emit8(asm, imm8)
  return asm
end function

/// Move one tagged 64-bit value into the low qword of an XMM register.
/// @param asm Value supplied for `asm`.
/// @param dst_xmm Value supplied for `dst_xmm`.
/// @param src_reg Value supplied for `src_reg`.
function movq_xmm_r64(asm, dst_xmm, src_reg)
  if asm.arch == "arm64" then
    ac.movq_xmm_r64(asm, dst_xmm, src_reg)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst_xmm)
  sr = _rid_any(src_reg)
  if d < 0 or sr < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 1, (d >> 3) & 1, 0, (sr >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x6E)
  asm = _emit_modrm(asm, 3, d & 7, sr & 7)
  return asm
end function

/// Restore one tagged 64-bit value from the low qword of an XMM register.
/// @param asm Value supplied for `asm`.
/// @param dst_reg Value supplied for `dst_reg`.
/// @param src_xmm Value supplied for `src_xmm`.
function movq_r64_xmm(asm, dst_reg, src_xmm)
  if asm.arch == "arm64" then
    ac.movq_r64_xmm(asm, dst_reg, src_xmm)
    return ac.sync(asm)
  end if
  d = _rid_any(dst_reg)
  sr = _xmm_id(src_xmm)
  if d < 0 or sr < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 1, (sr >> 3) & 1, 0, (d >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x7E)
  asm = _emit_modrm(asm, 3, sr & 7, d & 7)
  return asm
end function

/// Encode or manage movd r32 xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function movd_r32_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.movd_r32_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst) == false then return error(1, "movd_r32_xmm requires 32-bit dst") end if
  d = _rid_any(dst)
  s = _xmm_id(src)
  if d < 0 or s < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, (s >> 3) & 1, 0, (d >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x7E)
  asm = _emit_modrm(asm, 3, s & 7, d & 7)
  return asm
end function

/// Encode or manage movdqu xmm membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function movdqu_xmm_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.movdqu_xmm_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF3)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x6F)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage movdqu membase disp xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function movdqu_membase_disp_xmm(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.movdqu_membase_disp_xmm(asm, base, disp, src)
    return ac.sync(asm)
  end if
  s = _xmm_id(src)
  b = _rid_any(base)
  if s < 0 or b < 0 then return asm end if
  asm = _emit8(asm, 0xF3)
  asm = _emit_rex(asm, 0, (s >> 3) & 1, 0, (b >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x7F)
  asm = _emit_mem_tail(asm, s & 7, b, disp)
  return asm
end function

/// Encode or manage pxor xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function pxor_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.pxor_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0x66, -1, 0xEF, dst, src)
end function

/// Encode or manage pcmpeqb xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function pcmpeqb_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.pcmpeqb_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0x66, -1, 0x74, dst, src)
end function

/// Encode or manage pcmpeqw xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function pcmpeqw_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.pcmpeqw_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0x66, -1, 0x75, dst, src)
end function

/// Encode or manage pmovmskb r32 xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst32 Value supplied for `dst32`.
/// @param src Value supplied for `src`.
function pmovmskb_r32_xmm(asm, dst32, src)
  if asm.arch == "arm64" then
    ac.pmovmskb_r32_xmm(asm, dst32, src)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst32) == false then return error(1, "pmovmskb_r32_xmm requires 32-bit dst") end if
  d = _rid_any(dst32)
  s = _xmm_id(src)
  if d < 0 or s < 0 then return asm end if
  asm = _emit8(asm, 0x66)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (s >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0xD7)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Encode or manage punpcklqdq xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function punpcklqdq_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.punpcklqdq_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  return _emit_sse_rr(asm, 0x66, -1, 0x6C, dst, src)
end function

/// Encode or manage cvtsd2ss xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function cvtsd2ss_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.cvtsd2ss_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst)
  s = _xmm_id(src)
  if d < 0 or s < 0 then return asm end if
  asm = _emit8(asm, 0xF2)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (s >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x5A)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Encode or manage cvtss2sd xmm xmm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src Value supplied for `src`.
function cvtss2sd_xmm_xmm(asm, dst, src)
  if asm.arch == "arm64" then
    ac.cvtss2sd_xmm_xmm(asm, dst, src)
    return ac.sync(asm)
  end if
  d = _xmm_id(dst)
  s = _xmm_id(src)
  if d < 0 or s < 0 then return asm end if
  asm = _emit8(asm, 0xF3)
  asm = _emit_rex(asm, 0, (d >> 3) & 1, 0, (s >> 3) & 1, false)
  asm = _emit8(asm, 0x0F)
  asm = _emit8(asm, 0x5A)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Encode or manage vmovdqu ymm membase disp in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
function vmovdqu_ymm_membase_disp(asm, dst, base, disp)
  if asm.arch == "arm64" then
    ac.vmovdqu_ymm_membase_disp(asm, dst, base, disp)
    return ac.sync(asm)
  end if
  d = _ymm_id(dst)
  b = _rid_any(base)
  if d < 0 or b < 0 then return asm end if
  asm = _emit(asm, _vex3(1, 0, void, 1, 2, (d >> 3) & 1, 0, (b >> 3) & 1))
  asm = _emit8(asm, 0x6F)
  asm = _emit_mem_tail(asm, d & 7, b, disp)
  return asm
end function

/// Encode or manage vmovdqu membase disp ymm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param base Value supplied for `base`.
/// @param disp Value supplied for `disp`.
/// @param src Value supplied for `src`.
function vmovdqu_membase_disp_ymm(asm, base, disp, src)
  if asm.arch == "arm64" then
    ac.vmovdqu_membase_disp_ymm(asm, base, disp, src)
    return ac.sync(asm)
  end if
  s = _ymm_id(src)
  b = _rid_any(base)
  if s < 0 or b < 0 then return asm end if
  asm = _emit(asm, _vex3(1, 0, void, 1, 2, (s >> 3) & 1, 0, (b >> 3) & 1))
  asm = _emit8(asm, 0x7F)
  asm = _emit_mem_tail(asm, s & 7, b, disp)
  return asm
end function

/// Encode or manage vpcmpeqb ymm ymm ymm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src1 Value supplied for `src1`.
/// @param src2 Value supplied for `src2`.
function vpcmpeqb_ymm_ymm_ymm(asm, dst, src1, src2)
  if asm.arch == "arm64" then
    ac.vpcmpeqb_ymm_ymm_ymm(asm, dst, src1, src2)
    return ac.sync(asm)
  end if
  d = _ymm_id(dst)
  s1 = _ymm_id(src1)
  s2 = _ymm_id(src2)
  if d < 0 or s1 < 0 or s2 < 0 then return asm end if
  asm = _emit(asm, _vex3(1, 0, s1, 1, 1, (d >> 3) & 1, 0, (s2 >> 3) & 1))
  asm = _emit8(asm, 0x74)
  asm = _emit_modrm(asm, 3, d & 7, s2 & 7)
  return asm
end function

/// Encode or manage vpcmpeqw ymm ymm ymm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src1 Value supplied for `src1`.
/// @param src2 Value supplied for `src2`.
function vpcmpeqw_ymm_ymm_ymm(asm, dst, src1, src2)
  if asm.arch == "arm64" then
    ac.vpcmpeqw_ymm_ymm_ymm(asm, dst, src1, src2)
    return ac.sync(asm)
  end if
  d = _ymm_id(dst)
  s1 = _ymm_id(src1)
  s2 = _ymm_id(src2)
  if d < 0 or s1 < 0 or s2 < 0 then return asm end if
  asm = _emit(asm, _vex3(1, 0, s1, 1, 1, (d >> 3) & 1, 0, (s2 >> 3) & 1))
  asm = _emit8(asm, 0x75)
  asm = _emit_modrm(asm, 3, d & 7, s2 & 7)
  return asm
end function

/// Encode or manage vpmovmskb r32 ymm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst32 Value supplied for `dst32`.
/// @param src Value supplied for `src`.
function vpmovmskb_r32_ymm(asm, dst32, src)
  if asm.arch == "arm64" then
    ac.vpmovmskb_r32_ymm(asm, dst32, src)
    return ac.sync(asm)
  end if
  if _is_r32_name(dst32) == false then return error(1, "vpmovmskb_r32_ymm requires 32-bit dst") end if
  d = _rid_any(dst32)
  s = _ymm_id(src)
  if d < 0 or s < 0 then return asm end if
  asm = _emit(asm, _vex3(1, 0, void, 1, 1, (d >> 3) & 1, 0, (s >> 3) & 1))
  asm = _emit8(asm, 0xD7)
  asm = _emit_modrm(asm, 3, d & 7, s & 7)
  return asm
end function

/// Encode or manage vpxor ymm ymm ymm in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param dst Value supplied for `dst`.
/// @param src1 Value supplied for `src1`.
/// @param src2 Value supplied for `src2`.
function vpxor_ymm_ymm_ymm(asm, dst, src1, src2)
  if asm.arch == "arm64" then
    ac.vpxor_ymm_ymm_ymm(asm, dst, src1, src2)
    return ac.sync(asm)
  end if
  d = _ymm_id(dst)
  s1 = _ymm_id(src1)
  s2 = _ymm_id(src2)
  if d < 0 or s1 < 0 or s2 < 0 then return asm end if
  asm = _emit(asm, _vex3(1, 0, s1, 1, 1, (d >> 3) & 1, 0, (s2 >> 3) & 1))
  asm = _emit8(asm, 0xEF)
  asm = _emit_modrm(asm, 3, d & 7, s2 & 7)
  return asm
end function

/// Encode or manage vzeroupper in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function vzeroupper(asm)
  if asm.arch == "arm64" then
    ac.vzeroupper(asm)
    return ac.sync(asm)
  end if
  asm = _emit8(asm, 0xC5)
  asm = _emit8(asm, 0xF8)
  asm = _emit8(asm, 0x77)
  return asm
end function

/// Encode or manage peephole trim tail in the native x64 assembler.
/// @internal
function _peephole_trim_tail(asm, n)
  if typeof(n) != "int" or n <= 0 then return asm end if
  if typeof(asm.size) != "int" or asm.size < n then return asm end if
  asm = _ensure_capacity(asm, asm.size)
  asm.size = asm.size - n
  asm.buf_valid = false
  return asm
end function

/// Encode or manage enable listing in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param path Path to operate on.
/// @param show_addr Value supplied for `show_addr`.
/// @param show_bytes Value supplied for `show_bytes`.
/// @param show_text Value supplied for `show_text`.
function enable_listing(asm, path, show_addr, show_bytes, show_text)
  return asm
end function

/// Encode or manage disable listing in the native x64 assembler.
/// @param asm Value supplied for `asm`.
function disable_listing(asm)
  return asm
end function

/// Encode or manage gpr in the native x64 assembler.
/// @param name Name of the requested item.
function gpr(name)
  if _is_r8_name(name) then
    rid = _rid_any(name)
    return GPR(rid, 8, _is_force_rex_8(name))
  end if
  if _is_r32_name(name) then
    return GPR(_rid_any(name), 32, false)
  end if
  rd = _rid_any(name)
  if rd >= 0 then
    return GPR(rd, 64, false)
  end if
  return error(1, "Unknown register: " + name)
end function

/// Encode or manage rex in the native x64 assembler.
/// @internal
function _rex(w, r, x, b, force)
  if (w | r | x | b) == 0 and force == false then
    return bytes(0)
  end if
  return _emit_bytes_u8(0x40 |((w & 1) << 3) |((r & 1) << 2) |((x & 1) << 1) |(b & 1))
end function

/// Encode or manage modrm in the native x64 assembler.
/// @internal
function _modrm(mod, reg, rm)
  return _emit_bytes_u8(_modrm_byte(mod, reg, rm))
end function

/// Encode or manage sib in the native x64 assembler.
/// @internal
function _sib(scale, index, base)
  return _emit_bytes_u8(_sib_byte(scale, index, base))
end function

/// Encode or manage jcc mnemonic in the native x64 assembler.
/// @internal
function _jcc_mnemonic(cc)
  return cc
end function

/// Encode or manage fmt disp in the native x64 assembler.
/// @internal
function _fmt_disp(disp)
  return ""
end function

/// Encode or manage fmt mem in the native x64 assembler.
/// @internal
function _fmt_mem(base, disp)
  return ""
end function

/// Encode or manage fmt mem sib in the native x64 assembler.
/// @internal
function _fmt_mem_sib(base, index_reg, scale, disp)
  return ""
end function

/// Converts format call.
/// @internal
function _format_call(name, args, kwargs)
  return ""
end function

/// Updates write listing.
/// @param asm Value supplied for `asm`.
/// @param path Path to operate on.
function write_listing(asm, path)
  return asm
end function

/// Encode or manage emit placeholder in the native x64 assembler.
/// @param asm Value supplied for `asm`.
/// @param text Text to process.
function emit_placeholder(asm, text)
  return asm
end function

/// Create a code generator using the complete managed-runtime ARM64 ABI.
function new_arm64()
  return ac.initialize(newCodegenAsmBuilder())
end function

/// Resolve native ARM64 fixups after the final Mach-O virtual layout is known.
function finish_native(asm, text_va, symbol_names, symbol_values)
  if asm.arch != "arm64" then return error(1, "finish_native requires an ARM64 assembler") end if
  return ac.finish(asm, text_va, symbol_names, symbol_values)
end function
