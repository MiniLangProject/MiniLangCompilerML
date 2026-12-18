// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
// Shared runtime descriptor v1 and allocation-free address-slot binding.
package mlc.shared_runtime
import mlc.asm as a
import mlc.data as d
import mlc.tools as t
import std.sort as native_runtime_sort

/// Configuration describing the descriptor identity of one native module.
struct ModuleConfig
  /// Export name of the module's descriptor getter function.
  get_symbol,
  /// CRC32 checksum of the module's public API identity.
  api_crc32,
  /// CRC32C checksum of the module's public API identity.
  api_crc32c,
  /// Map from source file paths to their canonical native filenames.
  canonical_file_map,
  /// Identifier of the module's entry record.
  module_id,
  /// Native dependency identities with their ABI checksums.
  dependencies,
end struct

/// Magic word written at the start of the 96-byte native module descriptor.
const MAGIC = 0x4D4C4E41544956
/// Descriptor format version accepted by the host binder.
const VERSION = 1
/// Label of the module's fixed-layout descriptor record.
const DESCRIPTOR = "ml_native_descriptor"
/// Label of the pointer to the host runtime currently attached to this module.
const ATTACHED = "ml_native_attached_host"
/// Head of the chain through which modules publish GC root blocks.
const ROOTS_HEAD = "ml_native_roots_head"
/// Host helper that resolves a symbol key inside a symbol table.
const LOOKUP_LABEL = "ml_native_lookup_symbol"
/// Host helper that validates a descriptor and binds it to a host runtime.
const BIND_LABEL = "ml_native_bind_descriptor"
/// Label of the generated one-time module initializer entry.
const INIT_LABEL = "ml_native_initialize"
/// First type ID reserved for dynamically bound modules.
const DYNAMIC_TYPE_FIRST = 0x40000000
/// Exclusive upper bound of the dynamic type ID range.
const DYNAMIC_TYPE_LIMIT = 0x60000000
/// Head of the chain describing dynamically registered modules.
const DYNAMIC_HEAD = "ml_native_dynamic_head"
/// Label of the dispatch record exported for dynamic bindings.
const DYNAMIC_RECORD = "ml_native_dynamic_record"
/// Host helper that resolves a type ID inside a dynamic module range.
const DYNAMIC_LOOKUP = "ml_native_lookup_dynamic"

/// List every runtime helper entry name that a shared module may bind to.
function runtime_helpers()
  return ["fn_add_array", "fn_add_bytes", "fn_add_string", "fn_alloc", "fn_box_float", "fn_build_args", "fn_builtin_copyArray", "fn_builtin_copyBytes", "fn_builtin_copyStringBytes", "fn_builtin_fillBytes", "fn_builtin_gc_collect", "fn_builtin_gc_collect_async", "fn_builtin_gc_frame_step", "fn_builtin_gc_set_limit", "fn_builtin_input", "fn_builtin_len", "fn_bytes_alloc", "fn_bytes_compare", "fn_bytes_constant_time_eq", "fn_bytes_endswith", "fn_bytes_eq", "fn_bytes_hash", "fn_bytes_indexof", "fn_bytes_lastindexof", "fn_bytes_startswith", "fn_callStats", "fn_copy_bytes", "fn_cpu_init", "fn_crc32_update_raw", "fn_crc32c_update_raw", "fn_decode", "fn_decode16Z", "fn_decodeZ", "fn_decode_slice", "fn_decref", "fn_fill_bytes", "fn_fill_qwords", "fn_find_byte_forward", "fn_find_byte_reverse", "fn_fromHex", "fn_gc_coalesce_end", "fn_gc_collect", "fn_gc_concurrent_cycle", "fn_gc_concurrent_request", "fn_gc_concurrent_worker", "fn_gc_frame_gate", "fn_gc_free_flatten", "fn_gc_free_index_update", "fn_gc_free_merge", "fn_gc_free_push", "fn_gc_free_stats", "fn_gc_free_take", "fn_gc_lock_profile_clock", "fn_gc_lock_profile_record", "fn_gc_lock_stat", "fn_gc_managed_exit", "fn_gc_native_enter", "fn_gc_native_leave", "fn_gc_reuse_end", "fn_gc_reuse_publish", "fn_gc_reuse_snapshot", "fn_gc_safepoint", "fn_gc_satb_pop", "fn_gc_satb_record", "fn_gc_stage_flush", "fn_gc_stage_push", "fn_gc_stat", "fn_gc_world_resume", "fn_gc_world_stop", "fn_heap_bytes_committed", "fn_heap_bytes_reserved", "fn_heap_bytes_used", "fn_heap_count", "fn_heap_enter", "fn_heap_free_blocks", "fn_heap_free_bytes", "fn_heap_grow", "fn_heap_leave", "fn_hex", "fn_incref", "fn_init_argvw", "fn_input", "fn_int_to_dec", "fn_make_error_const", "fn_mem_eq_bytes", "fn_mem_indexof", "fn_mem_lastindexof", "fn_move_bytes", "fn_native_crc32", "fn_native_crc32c", "fn_runtime_cpu_active_features", "fn_runtime_cpu_features", "fn_runtime_cpu_set_mask", "fn_scan_byte2_bytes", "fn_scan_nul_bytes", "fn_scan_nul_wchars", "fn_slice", "fn_str_eq", "fn_string_endswith", "fn_string_eq_ignore_case_ascii", "fn_string_hash", "fn_string_indexof", "fn_string_is_blank_ascii", "fn_string_join", "fn_string_lastindexof", "fn_string_ltrim_ascii", "fn_string_repeat", "fn_string_reverse", "fn_string_rtrim_ascii", "fn_string_slice", "fn_string_startswith", "fn_string_to_lower_ascii", "fn_string_to_upper_ascii", "fn_string_trim_ascii", "fn_strlen", "fn_sync_enter", "fn_sync_leave", "fn_thread_alive", "fn_thread_alloc", "fn_thread_close", "fn_thread_current_logical_id", "fn_thread_entry", "fn_thread_id", "fn_thread_join", "fn_thread_logical_id", "fn_thread_new", "fn_thread_result", "fn_thread_set_logical_id", "fn_thread_start", "fn_thread_status", "fn_thread_stop", "fn_thread_stop_requested", "fn_toFloat", "fn_toNumber", "fn_typeName", "fn_typed_array_element", "fn_typeof", "fn_unhandled_error_exit", "fn_val_eq", "fn_value_to_string"]
end function

/// Read one boolean heap configuration option from the compilation state.
/// @param state Compiler state holding the heap configuration array.
/// @param name Option name to look for.
function _heap_flag(state, name)
  if typeof(state.heap_config) != "array" then return false end if
  for each item in state.heap_config
    if typeof(item) == "array" and len(item) >= 2 and item[0] == name then return item[1] == true end if
  end for
  return false
end function

/// Encode the concurrent-GC and lock-profiling heap flags into the descriptor configuration word.
/// @param state Compiler state whose heap configuration is encoded.
function config_bits(state)
  result = 0
  if _heap_flag(state, "gc_concurrent") then result = result | 1 end if
  if _heap_flag(state, "gc_lock_profile") then result = result | 2 end if
  return result
end function

/// Test whether a string begins with a given prefix.
/// @param text String to inspect.
/// @param prefix Required leading substring.
function _starts(text, prefix)
  if len(text) < len(prefix) then return false end if
  return stringSlice(text, 0, len(prefix)) == prefix
end function

/// Build the address-slot label for one symbol key from its hex-encoded bytes.
/// @param key Symbol key that identifies the slot.
function _slot(key)
  return "ml_native_slot_" + hex(bytes(key))
end function

/// Recognize compiler-generated helper names that stay out of the module symbol table.
/// @param name Function or binding name to classify.
function _private(name)
  return _starts(name, "__ml_lib_") or _starts(name, "__ml_native_semantic_")
end function

/// Append a value to a list only when no equal entry exists yet.
/// @param values Existing list of entries.
/// @param value Candidate entry to append.
function _append_unique(values, value)
  for each existing in values
    if existing == value then return values end if
  end for
  return values + [value]
end function

/// Normalize fastmap, array, or record entries into plain key/value pairs.
/// @param values Container whose entries should be normalized.
function _pairs(values)
  if typeof(values) == "struct" then return t.fastmap_items(values) end if
  result = []
  if typeof(values) != "array" then return result end if
  for each item in values
    if typeof(item) == "array" and len(item) >= 2 then
      result = result + [item]
    else
      if typeof(item) == "struct" then result = result + [[item.key, item.value]] end if
    end if
  end for
  return result
end function

/// Order two symbol records by the bytes of their keys, shorter first on ties.
/// @param left First record whose key drives the comparison.
/// @param right Second record whose key drives the comparison.
function _record_less(left, right)
  first = bytes(left[0])
  second = bytes(right[0])
  count = len(first)
  if len(second) < count then count = len(second) end if
  if count > 0 then
    for index = 0 to count - 1
      if first[index] < second[index] then return true end if
      if first[index] > second[index] then return false end if
    end for
  end if
  return len(first) < len(second)
end function

/// Add an eight-byte-aligned u64 entry for a label unless it already exists.
/// @param state Compiler state whose data section is extended.
/// @param label Data label to guarantee.
/// @param value Initial u64 payload written for a new entry.
function _ensure_data(state, label, value = 0)
  if d.data_has_label(state.data, label) == false then
    state.data = d.data_pad_align(state.data, 8)
    state.data = d.data_add_u64(state.data, label, value)
  end if
  return state
end function

/// Report whether a list already contains an equal entry.
/// @param values List to search.
/// @param value Entry to look for.
function _contains(values, value)
  for each existing in values
    if existing == value then return true end if
  end for
  return false
end function

/// Switch the compilation to host mode and mark every supported runtime helper as used.
/// @param state Compiler state to update.
function prepare_host(state)
  state.native_host_mode = true
  state.native_threads_possible = true
  state = _ensure_data(state, ROOTS_HEAD)
  for each helper in supported_runtime_helpers(state)
    state.used_helpers = _append_unique(state.used_helpers, helper)
  end for
  return state
end function

/// Emit a dynamic type resolution call for one symbol key through the host lookup helper.
/// @param state Compiler state receiving the emitted instructions.
/// @param key Symbol key to resolve dynamically.
/// @param type_register Register holding the caller's type identifier.
function emit_dynamic_lookup(state, key, type_register)
  key_label = "ml_native_key_" + hex(bytes(key))
  if not d.rdata_has_label(state.rdata, key_label) then
    state.rdata = d.rdata_add_bytes(state.rdata, key_label, bytes(key + "\0"))
  end if
  state.asm = a.mov_r64_r64(state.asm, "rcx", type_register)
  state.asm = a.lea_r64_rip(state.asm, "rdx", key_label)
  state.asm = a.call(state.asm, DYNAMIC_LOOKUP)
  return state
end function

/// Collect bindable data, function, type, and initialization symbols into sorted table records.
/// @param state Compiler state to scan for exported symbols.
function symbol_records(state)
  records = t.fastmap_new(256)
  data_names = ["thread_contexts_head", "main_thread_context", "managed_thread_count", "sync_monitor", "ml_argc", "ml_argvw", "linux_initial_rsp", "obj_empty_bytes", "bytesRead", "bytesWritten", "printSrcPtr", "printSrcLen", "intbuf", "intbuf_end", "floatbuf", "widebuf", "widebuf1", "widebuf2", "widebuf3", "inbuf", ROOTS_HEAD]
  labels = d.data_get_labels(state.data) + state.bss.labels
  for each item in labels
    label = item.name
    if _starts(label, "gc_tmp") and len(label) == 7 then continue end if
    if _starts(label, "gc_") or _starts(label, "heap_") or _starts(label, "cpu_") or _starts(label, "dbg_loc_") or _contains(data_names, label) then
      key = "d:" + label
      records = t.fastmap_set(records, key, [key, label, false])
    end if
  end for
  for each label in runtime_helpers()
    if t.fastmap_get(state.asm.label_pos_map, label, -1) >= 0 then
      key = "r:" + label
      records = t.fastmap_set(records, key, [key, label, false])
    end if
  end for
  for each pair in _pairs(state.user_functions)
    name = pair[0]
    fn = pair[1]
    imported = try(fn._ml_native_key)
    if _private(name) or (typeof(imported) == "string" and imported != "") then continue end if
    label = "fn_user_" + name
    if t.fastmap_get(state.asm.label_pos_map, label, -1) >= 0 then
      key = "f:" + name
      records = t.fastmap_set(records, key, [key, label, false])
    end if
  end for
  root = state.scope_stack[0]
  if t.arr_vec_is(root) then root = t.arr_vec_finish(root) end if
  for each binding in root
    if _private(binding.name) or binding.kind != "global" then continue end if
    if d.data_has_label(state.data, binding.label) then
      key = "g:" + binding.name
      records = t.fastmap_set(records, key, [key, binding.label, false])
    end if
  end for
  for each kind in ["struct", "enum"]
    values = state.struct_ids
    if kind == "enum" then values = state.enum_ids end if
    for each pair in _pairs(values)
      key = "t:" + kind + ":" + pair[0]
      records = t.fastmap_set(records, key, [key, pair[1], true])
    end for
  end for
  for each pair in _pairs(state.struct_static_obj_labels)
    key = "o:struct:" + pair[0]
    records = t.fastmap_set(records, key, [key, pair[1], false])
  end for
  for each pair in _pairs(state.native_semantic_requests)
    key = "s:" + pair[0]
    request = pair[1]
    records = t.fastmap_set(records, key, [key, request[0], false])
  end for
  config = state.native_module_config
  if typeof(config) == "struct" then
    for each pair in _pairs(state._module_init_status_labels)
      canonical = t.fastmap_get(config.canonical_file_map, pair[0], "")
      if canonical == "" then continue end if
      for each suffix in ["status", "done"]
        label = pair[1]
        if suffix == "done" then label = "modinit_done_" + stringSlice(label, len("modinit_status_"), len(label) - len("modinit_status_")) end if
        key = "i:" + canonical + ":" + suffix
        records = t.fastmap_set(records, key, [key, label, false])
      end for
    end for
  end if
  result = []
  for each pair in t.fastmap_items(records)
    result = result + [pair[1]]
  end for
  return native_runtime_sort.sortBy(result, _record_less)
end function

/// Enter module export mode by merging file maps and classifying symbol records into data and call slots.
/// @param state Compiler state to switch into module mode.
/// @param config Module configuration describing the descriptor identity.
/// @param probe Probe state whose inherited file map is merged; ignored unless a struct.
function prepare_module(state, config, probe = void)
  state.native_module_config = config
  state.native_module_mode = true
  state.native_threads_possible = true
  state = _ensure_data(state, ROOTS_HEAD)
  state = _ensure_data(state, ATTACHED)
  if typeof(probe) != "struct" then return state end if
  files = t.fastmap_new(64)
  inherited = probe.native_module_config
  if typeof(inherited) == "struct" then
    for each pair in _pairs(inherited.canonical_file_map)
      files = t.fastmap_set(files, pair[0], pair[1])
    end for
  end if
  for each pair in _pairs(config.canonical_file_map)
    files = t.fastmap_set(files, pair[0], pair[1])
  end for
  merged = ModuleConfig(config.get_symbol, config.api_crc32, config.api_crc32c, files, config.module_id, config.dependencies)
  probe.native_module_config = merged
  state.native_module_config = merged
  state.native_data_symbols = []
  state.native_call_symbols = []
  records = symbol_records(probe)
  existing = t.fastmap_new(128)
  for each item in records
    existing = t.fastmap_set(existing, item[0], true)
  end for
  for each pair in _pairs(probe.user_functions)
    key = "f:" + pair[0]
    label = "fn_user_" + pair[0]
    if _private(pair[0]) == false and t.fastmap_get(existing, key, false) == false and t.fastmap_get(probe.asm.label_pos_map, label, -1) >= 0 then
      records = records + [[key, label, false]]
    end if
  end for
  for each item in records
    kind = stringSlice(item[0], 0, 1)
    if _contains(["d", "g", "o", "i"], kind) then
      state.native_data_symbols = state.native_data_symbols + [item]
      state.asm.shared_data_slots = t.fastmap_set(state.asm.shared_data_slots, item[1], _slot(item[0]))
    end if
    if _contains(["r", "f", "s"], kind) then
      state.native_call_symbols = state.native_call_symbols + [item]
      state.asm.shared_call_slots = t.fastmap_set(state.asm.shared_call_slots, item[1], _slot(item[0]))
    end if
  end for
  return state
end function

/// Write the eight little-endian bytes of a u64 into a raw data buffer.
/// @param data Raw buffer receiving the encoded value.
/// @param offset Byte offset of the write.
/// @param value Integer to encode into eight bytes.
function _put_u64(data, offset, value)
  raw = t.u64(value)
  for index = 0 to 7
    data[offset + index] = raw[index]
  end for
  return data
end function

/// Emit a symbol table of 16-byte key/address records under one label.
/// @param state Compiler state receiving the data section.
/// @param label Label of the emitted table.
/// @param records Symbol records to serialize.
function emit_symbol_table(state, label, records)
  state.data = d.data_pad_align(state.data, 8)
  start = state.data.used
  state.data = d.data_add_bytes(state.data, label, bytes(16 * (len(records) + 1), 0))
  index = 0
  for each item in records
    key_label = "ml_native_key_" + hex(bytes(item[0]))
    if d.rdata_has_label(state.rdata, key_label) == false then
      state.rdata = d.rdata_add_bytes(state.rdata, key_label, bytes(item[0]) + bytes(1, 0))
    end if
    offset = start + index * 16
    state.data = d.data_add_abs64_patch(state.data, offset, key_label)
    if item[2] then
      state.data.data = _put_u64(state.data.data, offset + 8, item[1])
    else
      state.data = d.data_add_abs64_patch(state.data, offset + 8, item[1])
    end if
    index = index + 1
  end for
  return state
end function

/// Emit the finished module descriptor with input, output, and root tables plus its getter export.
/// @param state Compiler state finalized into a native module.
function finalize_module(state)
  config = state.native_module_config
  inputs = []
  redirected = t.fastmap_new(32)
  for each section_name in ["rdata", "data"]
    patches = d.rdata_get_patches(state.rdata)
    if section_name == "data" then patches = d.data_get_patches(state.data) end if
    updated = []
    for each patch in patches
      target = patch.target
      slot = t.fastmap_get(state.asm.shared_call_slots, target, "")
      if slot != "" then
        thunk = "ml_native_thunk_" + hex(bytes(target))
        redirected = t.fastmap_set(redirected, thunk, slot)
        target = thunk
      end if
      updated = updated + [d.DataPatch(patch.offset, target, patch.kind)]
    end for
    if section_name == "data" then
      state.data = d.data_set_patches(state.data, updated)
    else
      state.rdata = d.rdata_set_patches(state.rdata, updated)
    end if
  end for
  for each pair in native_runtime_sort.sortBy(t.fastmap_items(redirected), _record_less)
    state.asm = a.mark(state.asm, pair[0])
    state.asm = a._emit_rip_indirect(state.asm, 0x25, pair[1])
  end for
  for each item in state.native_data_symbols + state.native_call_symbols
    slot = _slot(item[0])
    state = _ensure_data(state, slot)
    slot_record = d.data_label_record(state.data, slot)
    state.data = d.data_add_abs64_patch(state.data, slot_record.offset, item[1])
    inputs = inputs + [[item[0], slot, false]]
  end for
  for each pair in _pairs(state.native_type_slots)
    info = pair[1]
    state = _ensure_data(state, pair[0], info[2])
    inputs = inputs + [["t:" + info[0] + ":" + info[1], pair[0], false]]
  end for
  state = emit_symbol_table(state, "ml_native_inputs", native_runtime_sort.sortBy(inputs, _record_less))
  outputs = symbol_records(state)
  slots = _pairs(state.native_type_slots)
  if len(slots) > 0 then
    state.data = d.data_pad_align(state.data, 8)
    offset = state.data.used
    state.data = d.data_add_bytes(state.data, DYNAMIC_RECORD, bytes(32, 0))
    state.data = d.data_add_abs64_patch(state.data, offset + 24, "ml_native_outputs")
    outputs = outputs + [["x:dispatch", DYNAMIC_RECORD, false]]
  end if
  for each pair in slots
    kind = pair[1][0]
    name = pair[1][1]
    outputs = outputs + [["v:" + kind + ":" + name, pair[0], false]]
  end for
  state = emit_symbol_table(state, "ml_native_outputs", native_runtime_sort.sortBy(outputs, _record_less))
  roots = []
  for each label in state.global_slots
    roots = _append_unique(roots, label)
  end for
  roots = _append_unique(roots, "ml_library_init_error")
  state.data = d.data_pad_align(state.data, 8)
  start = state.data.used
  state.data = d.data_add_bytes(state.data, "ml_native_root_addresses", bytes(8 * len(roots), 0))
  index = 0
  for each label in roots
    state.data = d.data_add_abs64_patch(state.data, start + index * 8, label)
    index = index + 1
  end for
  record = state.data.used
  state.data = d.data_add_bytes(state.data, "ml_native_roots", bytes(24, 0))
  state.data = d.data_add_abs64_patch(state.data, record + 8, "ml_native_root_addresses")
  state.data.data = _put_u64(state.data.data, record + 16, len(roots))
  state = _emit_module_init(state)
  state.data = d.data_pad_align(state.data, 8)
  base = state.data.used
  values = [MAGIC, VERSION, config_bits(state), config.api_crc32, config.api_crc32c, 0, 0, 0, 0, 0, 0, 0]
  descriptor = bytes(96, 0)
  for index = 0 to 11
    descriptor = _put_u64(descriptor, index * 8, values[index])
  end for
  state.data = d.data_add_bytes(state.data, DESCRIPTOR, descriptor)
  for each pair in [[5, "ml_native_inputs"], [6, "ml_native_outputs"], [7, "ml_native_roots"], [8, INIT_LABEL], [9, ATTACHED], [10, "ml_library_init_state"]]
    state.data = d.data_add_abs64_patch(state.data, base + pair[0] * 8, pair[1])
  end for
  start = a.pos(state.asm)
  state.asm = a.mark(state.asm, config.get_symbol)
  state.asm = a.lea_rax_rip(state.asm, DESCRIPTOR)
  state.asm = a.ret(state.asm)
  state.library_exports = state.library_exports + [[config.get_symbol, config.get_symbol, a.pos(state.asm) - start]]
  keys = []
  for each pair in native_runtime_sort.sortBy(_pairs(state.native_semantic_requests), _record_less)
    keys = keys + [pair[0]]
  end for
  return [state, [config.get_symbol, config.api_crc32, config.api_crc32c, config_bits(state), config.dependencies, keys]]
end function

/// Emit code that builds a runtime error constant from a message string and error number.
/// @param state Compiler state receiving the error construction.
/// @param label Read-only label of the message string.
/// @param message Text stored with the error.
/// @param number Error number loaded into rcx.
function _error(state, label, message, number = 1981)
  state.rdata = d.rdata_add_obj_string(state.rdata, label, message)
  state.asm = a.mov_r64_imm64(state.asm, "rcx", t.enc_int(number))
  state.asm = a.lea_rdx_rip(state.asm, label)
  state.asm = a.call(state.asm, "fn_make_error_const")
  state.used_helpers = _append_unique(state.used_helpers, "fn_make_error_const")
  return state
end function

/// Emit the module initializer that runs __ml_entry once and caches success or error state.
/// @param state Compiler state receiving the initializer code.
function _emit_module_init(state)
  state.asm = a.mark(state.asm, INIT_LABEL)
  state.asm = a.sub_rsp_imm8(state.asm, 40)
  state.asm = a.mov_rax_rip_qword(state.asm, ATTACHED)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_native_init_invalid")
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_state")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 2)
  state.asm = a.jcc(state.asm, "e", "ml_native_init_ok")
  state.asm = a.cmp_r64_imm(state.asm, "rax", 3)
  state.asm = a.jcc(state.asm, "e", "ml_native_init_failed")
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_native_init_invalid")
  state.asm = a.mov_rax_imm64(state.asm, 1)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_state")
  state.asm = a.call(state.asm, "__ml_entry")
  state.asm = a.cmp_r64_imm(state.asm, "rax", t.enc_void())
  state.asm = a.jcc(state.asm, "ne", "ml_native_init_save_error")
  state.asm = a.mov_r64_imm64(state.asm, "rdx", 2)
  state.asm = a.mov_rip_qword_rdx(state.asm, "ml_library_init_state")
  state.asm = a.jmp(state.asm, "ml_native_init_done")
  state.asm = a.mark(state.asm, "ml_native_init_save_error")
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_library_init_error")
  state.asm = a.mov_r64_imm64(state.asm, "rdx", 3)
  state.asm = a.mov_rip_qword_rdx(state.asm, "ml_library_init_state")
  state.asm = a.jmp(state.asm, "ml_native_init_done")
  state.asm = a.mark(state.asm, "ml_native_init_failed")
  state.asm = a.mov_rax_rip_qword(state.asm, "ml_library_init_error")
  state.asm = a.jmp(state.asm, "ml_native_init_done")
  state.asm = a.mark(state.asm, "ml_native_init_invalid")
  state = _error(state, "ml_native_init_error_text", "Native MiniLang module initialization is cyclic or has no attached runtime")
  state.asm = a.jmp(state.asm, "ml_native_init_done")
  state.asm = a.mark(state.asm, "ml_native_init_ok")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.mark(state.asm, "ml_native_init_done")
  state.asm = a.add_rsp_imm8(state.asm, 40)
  state.asm = a.ret(state.asm)
  return state
end function

/// Emit a symbol-table lookup call for one key against the given table.
/// @param state Compiler state receiving the emitted instructions.
/// @param table_label Label of the symbol table to search.
/// @param key Symbol key to look up.
function emit_lookup(state, table_label, key)
  key_label = ("ml_native_key_" + hex(bytes(key)))
  if d.rdata_has_label(state.rdata, key_label) == false then
    state.rdata = d.rdata_add_bytes(state.rdata, key_label, (bytes(key) + fromHex("00")))
  end if
  state.asm = a.lea_r64_rip(state.asm, "rcx", table_label)
  state.asm = a.lea_rdx_rip(state.asm, key_label)
  state.asm = a.call(state.asm, LOOKUP_LABEL)
  return state
end function

/// Emit the sequence that fetches a descriptor and binds it to the host symbol table.
/// @param state Compiler state receiving the attach sequence.
/// @param descriptor_import_label Import label calling the module's descriptor getter.
/// @param expected_crc32 CRC32 the module API must present.
/// @param expected_crc32c CRC32C the module API must present.
/// @param host_table_label Label of the host symbol table.
function emit_host_attach(state, descriptor_import_label, expected_crc32, expected_crc32c, host_table_label)
  state.asm = a.call_rip_qword(state.asm, descriptor_import_label)
  state.asm = a.mov_r64_r64(state.asm, "rcx", "rax")
  state.asm = a.lea_rdx_rip(state.asm, host_table_label)
  state.asm = a.mov_r64_imm64(state.asm, "r8", expected_crc32)
  state.asm = a.mov_r64_imm64(state.asm, "r9", expected_crc32c)
  state.asm = a.call(state.asm, BIND_LABEL)
  return state
end function

/// Emit the call that fetches and invokes the descriptor's initialization entry.
/// @param state Compiler state receiving the initialization call.
/// @param descriptor_import_label Import label calling the module's descriptor getter.
function emit_host_init(state, descriptor_import_label)
  state.asm = a.call_rip_qword(state.asm, descriptor_import_label)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 64)
  state.asm = a.call_rax(state.asm)
  return state
end function

/// Emit the host-side symbol lookup and descriptor binding helpers once per compilation.
/// @param state Compiler state receiving the helper code.
function emit_host_helpers(state)
  if state.native_host_helpers_emitted then
    return state
  end if
  state.native_host_helpers_emitted = true
  state = _ensure_data(state, ROOTS_HEAD)
  state.asm = a.mark(state.asm, LOOKUP_LABEL)
  state.asm = a.mov_r64_r64(state.asm, "r8", "rcx")
  state.asm = a.mark(state.asm, "ml_native_lookup_record")
  state.asm = a.mov_r64_membase_disp(state.asm, "r9", "r8", 0)
  state.asm = a.test_r64_r64(state.asm, "r9", "r9")
  state.asm = a.jcc(state.asm, "e", "ml_native_lookup_missing")
  state.asm = a.mov_r64_r64(state.asm, "r10", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r11", "r9")
  state.asm = a.mark(state.asm, "ml_native_lookup_character")
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "ecx", "r11", 0)
  state.asm = a.cmp_r32_r32(state.asm, "eax", "ecx")
  state.asm = a.jcc(state.asm, "ne", "ml_native_lookup_next")
  state.asm = a.test_r32_r32(state.asm, "eax", "eax")
  state.asm = a.jcc(state.asm, "e", "ml_native_lookup_found")
  state.asm = a.inc_r64(state.asm, "r10")
  state.asm = a.inc_r64(state.asm, "r11")
  state.asm = a.jmp(state.asm, "ml_native_lookup_character")
  state.asm = a.mark(state.asm, "ml_native_lookup_next")
  state.asm = a.add_r64_imm(state.asm, "r8", 16)
  state.asm = a.jmp(state.asm, "ml_native_lookup_record")
  state.asm = a.mark(state.asm, "ml_native_lookup_found")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r8", 8)
  state.asm = a.ret(state.asm)
  state.asm = a.mark(state.asm, "ml_native_lookup_missing")
  state.asm = a.xor_r32_r32(state.asm, "eax", "eax")
  state.asm = a.ret(state.asm)
  dynamic_binding = d.data_has_label(state.data, "ml_dynamic_managed_seen")
  if dynamic_binding then
    state = _ensure_data(state, "ml_native_next_dynamic_type", DYNAMIC_TYPE_FIRST)
    state = _ensure_data(state, DYNAMIC_HEAD)
    state.asm = a.mark(state.asm, DYNAMIC_LOOKUP)
    state.asm = a.mov_rax_rip_qword(state.asm, DYNAMIC_HEAD)
    state.asm = a.mark(state.asm, "ml_native_dynamic_scan")
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_native_dynamic_missing")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rax", 8)
    state.asm = a.cmp_r64_r64(state.asm, "rcx", "r8")
    state.asm = a.jcc(state.asm, "b", "ml_native_dynamic_next")
    state.asm = a.mov_r64_membase_disp(state.asm, "r8", "rax", 16)
    state.asm = a.cmp_r64_r64(state.asm, "rcx", "r8")
    state.asm = a.jcc(state.asm, "ae", "ml_native_dynamic_missing")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rax", 24)
    state.asm = a.jmp(state.asm, LOOKUP_LABEL)
    state.asm = a.mark(state.asm, "ml_native_dynamic_next")
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 0)
    state.asm = a.jmp(state.asm, "ml_native_dynamic_scan")
    state.asm = a.mark(state.asm, "ml_native_dynamic_missing")
    state.asm = a.ret(state.asm)
    state.asm = a.mark(state.asm, "ml_native_bind_dynamic_descriptor")
    state.asm = a.mov_r64_imm64(state.asm, "r11", 1)
    state.asm = a.jmp(state.asm, "ml_native_bind_entry")
  end if
  state.asm = a.mark(state.asm, BIND_LABEL)
  if dynamic_binding then
    state.asm = a.xor_r32_r32(state.asm, "r11d", "r11d")
    state.asm = a.mark(state.asm, "ml_native_bind_entry")
  end if
  saved = ["rbx", "rbp", "rsi", "rdi", "r12", "r13", "r14", "r15"]
  for each register in saved
    state.asm = a.push_reg(state.asm, register)
  end for
  frame = 40
  if dynamic_binding then frame = 56 end if
  state.asm = a.sub_rsp_imm8(state.asm, frame)
  if dynamic_binding then
    state.asm = a.mov_membase_disp_r64(state.asm, "rsp", 32, "r11")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 40, 0, true)
  end if
  state.asm = a.mov_r64_r64(state.asm, "r12", "rcx")
  state.asm = a.mov_r64_r64(state.asm, "r13", "rdx")
  state.asm = a.mov_r64_r64(state.asm, "r14", "r8")
  state.asm = a.mov_r64_r64(state.asm, "r15", "r9")
  state.asm = a.test_r64_r64(state.asm, "r12", "r12")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_bad_abi")
  state.asm = a.test_r64_r64(state.asm, "r13", "r13")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_bad_abi")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 0)
  state.asm = a.mov_r64_imm64(state.asm, "r10", MAGIC)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r10")
  state.asm = a.jcc(state.asm, "ne", "ml_native_bind_bad_abi")
  for each pair0 in [[8, VERSION], [16, config_bits(state)], [88, 0]]
    offset = pair0[0]
    expected = pair0[1]
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", offset)
    state.asm = a.cmp_r64_imm(state.asm, "rax", expected)
    state.asm = a.jcc(state.asm, "ne", "ml_native_bind_bad_abi")
  end for
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 24)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r14")
  state.asm = a.jcc(state.asm, "ne", "ml_native_bind_bad_abi")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 32)
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r15")
  state.asm = a.jcc(state.asm, "ne", "ml_native_bind_bad_abi")
  for each offset in [40, 48, 56, 64, 72, 80]
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", offset)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_bad_abi")
  end for
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 72)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 0)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_unattached")
  state.asm = a.cmp_r64_r64(state.asm, "rax", "r13")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_ok")
  state.asm = a.jmp(state.asm, "ml_native_bind_bad_state")
  state.asm = a.mark(state.asm, "ml_native_bind_unattached")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "r12", 80)
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rax", 0)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_native_bind_bad_state")
  state.asm = a.xor_r32_r32(state.asm, "ebx", "ebx")
  state.asm = a.mark(state.asm, "ml_native_bind_pass")
  if dynamic_binding then
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_next_dynamic_type")
    state.asm = a.mov_r64_r64(state.asm, "rbp", "rax")
  end if
  state.asm = a.mov_r64_membase_disp(state.asm, "rdi", "r12", 40)
  state.asm = a.mark(state.asm, "ml_native_bind_input")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "rdi", 0)
  state.asm = a.test_r64_r64(state.asm, "rdx", "rdx")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_pass_done")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rdi", 8)
  state.asm = a.test_r64_r64(state.asm, "r10", "r10")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_bad_abi")
  if dynamic_binding then
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 40)
    state.asm = a.test_r64_r64(state.asm, "r11", "r11")
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_lookup_input")
    // Local semantic bridges know the plugin's classes.
    state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "rdx", 0)
    state.asm = a.cmp_r32_imm(state.asm, "eax", 115)
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_next")
    state.asm = a.mark(state.asm, "ml_native_bind_lookup_input")
  end if
  state.asm = a.mov_r64_r64(state.asm, "rcx", "r13")
  state.asm = a.call(state.asm, LOOKUP_LABEL)
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "ne", "ml_native_bind_found")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rdi", 0)
  state.asm = a.movzx_r32_membase_disp(state.asm, "eax", "r10", 0)
  state.asm = a.cmp_r32_imm(state.asm, "eax", 102)
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_next")
  state.asm = a.cmp_r32_imm(state.asm, "eax", 103)
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_next")
  if dynamic_binding then
    state.asm = a.mov_r64_membase_disp(state.asm, "r11", "rsp", 32)
    state.asm = a.test_r64_r64(state.asm, "r11", "r11")
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_missing")
    // Local initializer state and constructor objects keep their defaults.
    for each category in [105, 111, 115]
      state.asm = a.cmp_r32_imm(state.asm, "eax", category)
      state.asm = a.jcc(state.asm, "e", "ml_native_bind_next")
    end for
    state.asm = a.cmp_r32_imm(state.asm, "eax", 116)
    state.asm = a.jcc(state.asm, "ne", "ml_native_bind_missing")
    state.asm = a.movzx_r32_membase_disp(state.asm, "ecx", "r10", 2)
    state.asm = a.cmp_r32_imm(state.asm, "ecx", 115)
    state.asm = a.jcc(state.asm, "ne", "ml_native_bind_missing")
    // Reserve IDs on validation and write slots only on the second pass.
    state.asm = a.cmp_r64_imm(state.asm, "rbp", DYNAMIC_TYPE_LIMIT)
    state.asm = a.jcc(state.asm, "ae", "ml_native_bind_missing")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rbp")
    state.asm = a.inc_r64(state.asm, "rbp")
    state.asm = a.jmp(state.asm, "ml_native_bind_found")
  end if
  state.asm = a.jmp(state.asm, "ml_native_bind_missing")
  state.asm = a.mark(state.asm, "ml_native_bind_found")
  state.asm = a.test_r64_r64(state.asm, "rbx", "rbx")
  state.asm = a.jcc(state.asm, "e", "ml_native_bind_next")
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "rdi", 8)
  state.asm = a.mov_membase_disp_r64(state.asm, "r10", 0, "rax")
  state.asm = a.mark(state.asm, "ml_native_bind_next")
  state.asm = a.add_r64_imm(state.asm, "rdi", 16)
  state.asm = a.jmp(state.asm, "ml_native_bind_input")
  state.asm = a.mark(state.asm, "ml_native_bind_pass_done")
  state.asm = a.test_r64_r64(state.asm, "rbx", "rbx")
  state.asm = a.jcc(state.asm, "ne", "ml_native_bind_publish")
  if dynamic_binding then
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_next_dynamic_type")
    state.asm = a.cmp_r64_r64(state.asm, "rbp", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_second_pass")
    state.asm = a.mov_membase_disp_imm32(state.asm, "rsp", 40, 1, true)
    state.asm = a.mark(state.asm, "ml_native_bind_second_pass")
  end if
  state.asm = a.mov_r64_imm64(state.asm, "rbx", 1)
  state.asm = a.jmp(state.asm, "ml_native_bind_pass")
  state.asm = a.mark(state.asm, "ml_native_bind_publish")
  if dynamic_binding then
    state.rdata = d.rdata_add_bytes(state.rdata, "ml_native_dynamic_key", bytes("x:dispatch\0"))
    state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 40)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_no_dispatch")
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "r12", 48)
    state.asm = a.lea_r64_rip(state.asm, "rdx", "ml_native_dynamic_key")
    state.asm = a.call(state.asm, LOOKUP_LABEL)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "e", "ml_native_bind_no_dispatch")
    state.asm = a.mov_r64_r64(state.asm, "rdx", "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, DYNAMIC_HEAD)
    state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "rax")
    state.asm = a.mov_rax_rip_qword(state.asm, "ml_native_next_dynamic_type")
    state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 8, "rax")
    state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 16, "rbp")
    state.asm = a.mov_rip_qword_rdx(state.asm, DYNAMIC_HEAD)
    state.asm = a.mark(state.asm, "ml_native_bind_no_dispatch")
    state.asm = a.mov_r64_r64(state.asm, "rax", "rbp")
    state.asm = a.mov_rip_qword_rax(state.asm, "ml_native_next_dynamic_type")
  end if
  state.asm = a.mov_r64_membase_disp(state.asm, "r10", "r12", 72)
  state.asm = a.mov_membase_disp_r64(state.asm, "r10", 0, "r13")
  state.asm = a.mov_r64_membase_disp(state.asm, "rdx", "r12", 56)
  state.asm = a.mov_rax_rip_qword(state.asm, ROOTS_HEAD)
  state.asm = a.mov_membase_disp_r64(state.asm, "rdx", 0, "rax")
  state.asm = a.mov_rip_qword_rdx(state.asm, ROOTS_HEAD)
  state.asm = a.mark(state.asm, "ml_native_bind_ok")
  state.asm = a.mov_rax_imm64(state.asm, t.enc_void())
  state.asm = a.jmp(state.asm, "ml_native_bind_return")
  state.asm = a.mark(state.asm, "ml_native_bind_bad_abi")
  state = _error(state, "ml_native_bad_abi_text", "Native MiniLang module API, runtime version or GC configuration is incompatible")
  state.asm = a.jmp(state.asm, "ml_native_bind_return")
  state.asm = a.mark(state.asm, "ml_native_bind_bad_state")
  state = _error(state, "ml_native_bad_state_text", "Native MiniLang module is already initialized with another runtime")
  state.asm = a.jmp(state.asm, "ml_native_bind_return")
  state.asm = a.mark(state.asm, "ml_native_bind_missing")
  state = _error(state, "ml_native_missing_text", "Native MiniLang module requires a symbol absent from the host runtime")
  state.asm = a.mark(state.asm, "ml_native_bind_return")
  state.asm = a.add_rsp_imm8(state.asm, frame)
  for each register in ["r15", "r14", "r13", "r12", "rdi", "rsi", "rbp", "rbx"]
    state.asm = a.pop_reg(state.asm, register)
  end for
  state.asm = a.ret(state.asm)
  return state
end function

/// Filter the runtime helper list down to the helpers enabled by the heap configuration.
/// @param state Compiler state whose heap configuration selects helpers.
function supported_runtime_helpers(state)
  concurrent_helpers = ["fn_gc_coalesce_end", "fn_gc_concurrent_cycle", "fn_gc_concurrent_request", "fn_gc_concurrent_worker", "fn_gc_frame_gate", "fn_gc_free_flatten", "fn_gc_free_index_update", "fn_gc_free_merge", "fn_gc_free_push", "fn_gc_free_stats", "fn_gc_free_take", "fn_gc_reuse_end", "fn_gc_reuse_publish", "fn_gc_reuse_snapshot", "fn_gc_satb_pop", "fn_gc_satb_record", "fn_gc_stage_flush", "fn_gc_stage_push"]
  result = []
  for each name in runtime_helpers()
    if _heap_flag(state, "gc_concurrent") == false and _contains(concurrent_helpers, name) then continue end if
    if _heap_flag(state, "gc_lock_profile") == false and (name == "fn_gc_lock_profile_clock" or name == "fn_gc_lock_profile_record") then continue end if
    result = result + [name]
  end for
  return result
end function
