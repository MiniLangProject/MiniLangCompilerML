// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
// Managed ABI trampolines and application-side DLL/SO attachment.
package mlc.native_link
import std.string as s
import std.sort as native_link_sort
import mlc.asm as a
import mlc.data as d
import mlc.tools as t
import mlc.shared_runtime as native_shared
import mlc.codegen.codegen_core as core
import mlc.codegen.codegen_expr as native_link_expr

const HOST_TABLE = "ml_native_host_symbols"

/// Initialize the per-compilation native import tables, merge the canonical file map into the module config and reserve one descriptor label per imported symbol.
/// @param state Compiler state receiving the native import tables and data-section labels.
/// @param imports Parsed native import declarations from the frontend.
/// @param canonical_file_map Existing canonical file map merged into the module config.
function prepare(state, imports, canonical_file_map)
  state.native_imports = imports
  state.native_function_bindings = t.fastmap_new(64)
  state.native_descriptor_imports = t.fastmap_new(16)
  state.native_dynamic_imports = []
  state.native_type_slots = t.fastmap_new(64)
  state.native_semantic_requests = t.fastmap_new(64)
  config = state.native_module_config
  if typeof(config) != "struct" then
    config = native_shared.ModuleConfig("", 0, 0, t.fastmap_new(64), "", [])
  end if
  for each pair in t.fastmap_items(canonical_file_map)
    config.canonical_file_map = t.fastmap_set(config.canonical_file_map, pair[0], pair[1])
  end for
  for each item in imports
    for each id in item.modules
      filename = "<native:" + id + ">"
      config.canonical_file_map = t.fastmap_set(config.canonical_file_map, filename, filename)
    end for
  end for
  state.native_module_config = config
  if len(imports) == 0 then return state end if
  state = native_shared.prepare_host(state)
  for each item in imports
    path = s.replaceAll(item.path, "\\", "/")
    parts = s.split(path, "/")
    library_name = parts[len(parts) - 1]
    label = ""
    if state.target == "windows-x64" then
      state = core.add_import_symbol(state, library_name, item.get_symbol)
      label = native_link_expr._extern_iat_label(library_name, item.get_symbol, false)
    else
      label = "elfiat_native_" + item.get_symbol
      state.data = d.data_pad_align(state.data, 8)
      state.data = d.data_add_u64(state.data, label, 0)
      state.native_dynamic_imports = state.native_dynamic_imports + [[library_name, item.get_symbol, label]]
    end if
    state.native_descriptor_imports = t.fastmap_set(state.native_descriptor_imports, item.get_symbol, label)
  end for
  return state
end function

/// Return the 8-byte pointer slot that caches the resolved address of one native function binding, creating it on first use.
/// @param state Compiler state holding the binding cache and the data section.
/// @param fn Native function AST whose `_ml_native_key` and `_ml_native_owner` identify the binding.
function binding_slot(state, fn)
  key = fn._ml_native_key
  owner = fn._ml_native_owner
  if typeof(key) != "string" or key == "" or typeof(owner) != "string" or owner == "" then return "" end if
  identity = owner + ":" + key
  record = t.fastmap_get(state.native_function_bindings, identity, void)
  if typeof(record) == "array" then return record[2] end if
  label = "ml_native_fn_" + hex(bytes(identity))
  state.data = d.data_pad_align(state.data, 8)
  state.data = d.data_add_u64(state.data, label, 0)
  state.native_function_bindings = t.fastmap_set(state.native_function_bindings, identity, [owner, key, label])
  return label
end function

/// Reserve binding slots for every user function so emission can reference them without new allocations.
/// @param state Compiler state whose user functions are scanned for native keys.
function plan(state)
  for each pair in state.user_functions
    binding_slot(state, pair[1])
  end for
  return state
end function

/// Emit one 16-byte-aligned indirect jump through the function's binding slot, forming its trampoline.
/// @param state Compiler state receiving the trampoline instructions.
/// @param fn Native function AST used to look up the binding slot.
/// @param code_name Emitted symbol name used for the `fn_user_` mark.
function emit_function(state, fn, code_name)
  slot = binding_slot(state, fn)
  if slot == "" then return state end if
  while (a.pos(state.asm) & 15) != 0
    state.asm = a.nop(state.asm)
  end while
  state.asm = a.mark(state.asm, "fn_user_" + code_name)
  state.asm = a._emit_rip_indirect(state.asm, 0x25, slot)
  return state
end function

/// Emit the startup sequence that resolves every native import, fills the binding slots and attaches each host library.
/// @param state Compiler state holding sorted bindings, descriptor labels and the asm buffer.
function emit_startup(state)
  if len(state.native_imports) == 0 then return state end if
  state.label_id = state.label_id + 1
  done = "ml_native_import_startup_done_" + state.label_id
  if state.native_module_mode then
    state.asm = a.mov_rax_rip_qword(state.asm, native_shared.ATTACHED)
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", done)
  end if
  bindings = native_link_sort.sortBy(t.fastmap_items(state.native_function_bindings), native_shared._record_less)
  for each pair in bindings
    item = pair[1]
    owner = item[0]
    key = item[1]
    slot = item[2]
    descriptor = t.fastmap_get(state.native_descriptor_imports, owner, "")
    state.asm = a.call_rip_qword(state.asm, descriptor)
    state.asm = a.mov_r64_membase_disp(state.asm, "rcx", "rax", 48)
    key_label = "ml_native_key_" + hex(bytes("f:" + key))
    if not d.rdata_has_label(state.rdata, key_label) then
      state.rdata = d.rdata_add_bytes(state.rdata, key_label, bytes("f:" + key) + bytes(1, 0))
    end if
    state.asm = a.lea_rdx_rip(state.asm, key_label)
    state.asm = a.call(state.asm, native_shared.LOOKUP_LABEL)
    state.label_id = state.label_id + 1
    found = "ml_native_function_found_" + state.label_id
    state.asm = a.test_r64_r64(state.asm, "rax", "rax")
    state.asm = a.jcc(state.asm, "ne", found)
    state = native_link_expr._emit_make_error_const(state, 1981, "Native MiniLang library is missing function " + key)
    state = native_link_expr._emit_auto_errprop(state)
    state.asm = a.mark(state.asm, found)
    state.asm = a.mov_rip_qword_rax(state.asm, slot)
  end for
  for each item in state.native_imports
    descriptor = t.fastmap_get(state.native_descriptor_imports, item.get_symbol, "")
    state = native_shared.emit_host_attach(state, descriptor, item.api_crc32, item.api_crc32c, HOST_TABLE)
    state = native_link_expr._emit_auto_errprop(state)
  end for
  for each item in state.native_imports
    descriptor = t.fastmap_get(state.native_descriptor_imports, item.get_symbol, "")
    state = native_shared.emit_host_init(state, descriptor)
    state = native_link_expr._emit_auto_errprop(state)
  end for
  state.asm = a.mark(state.asm, done)
  return state
end function

/// Emit the host symbol table listing managed functions plus loaded module identities, then the shared host helpers.
/// @param state Compiler state holding user functions, imported libraries and the emitted assembly.
function finalize(state)
  if len(state.native_imports) == 0 then return state end if
  records = t.fastmap_new(256)
  for each item in native_shared.symbol_records(state)
    records = t.fastmap_set(records, item[0], item)
  end for
  for each pair in state.user_functions
    name = pair[0]
    if s.startsWith(name, "__ml_lib_") or s.startsWith(name, "__ml_native_semantic_") then continue end if
    label = "fn_user_" + name
    if t.fastmap_get(state.asm.label_pos_map, label, -1) >= 0 then
      records = t.fastmap_set(records, "f:" + name, ["f:" + name, label, false])
    end if
  end for
  if d.data_has_label(state.data, "ml_dynamic_managed_seen") then
    for each item in state.native_imports
      key = "m:" + item.metadata[3] + ":" + item.api_crc32 + ":" + item.api_crc32c
      records = t.fastmap_set(records, key, [key, 1, true])
    end for
    for each pair in t.fastmap_items(state.native_module_config.canonical_file_map)
      name = pair[1]
      if s.startsWith(name, "<native:") and s.endsWith(name, ">") then
        identity = "n:" + s.substr(name, 8, len(name) - 9)
        records = t.fastmap_set(records, identity, [identity, 1, true])
      end if
    end for
  end if
  values = []
  for each pair in t.fastmap_items(records)
    values = values + [pair[1]]
  end for
  values = native_link_sort.sortBy(values, native_shared._record_less)
  state = native_shared.emit_symbol_table(state, HOST_TABLE, values)
  state = native_shared.emit_host_helpers(state)
  return state
end function
