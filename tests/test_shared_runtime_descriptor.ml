import mlc.asm as a
import mlc.data as d
import mlc.tools as t
import mlc.shared_runtime as shared

struct DescriptorProbe
  asm, data, rdata, bss, heap_config, used_helpers,
  native_module_config, native_module_mode, native_threads_possible,
  native_data_symbols, native_call_symbols, native_type_slots, native_semantic_requests,
  native_host_mode, native_host_helpers_emitted,
  user_functions, scope_stack, struct_ids, enum_ids, struct_static_obj_labels,
  _module_init_status_labels, global_slots, library_exports,
end struct
struct ProbeFunction
  _ml_native_key,
end struct
struct ProbeBinding
  name, kind, label,
end struct

function main(args)
  state = DescriptorProbe(a.newAsmBuilder(), d.newDataBuilder(), d.newRDataBuilder(), d.newBssBuilder(), [], [], void, false, false, [], [], t.fastmap_new(8), t.fastmap_new(8), false, false, [], [[]], [], [], [], t.fastmap_new(8), [], [])
  config = shared.ModuleConfig("__test_get_module", 123, 456, t.fastmap_set(0, "probe.ml", "<native:p:probe>"), "p:probe", [])
  state = shared.prepare_module(state, config)
  for each label in ["heap_base", "g_counter", "ml_library_init_state", "modinit_done_1", "modinit_status_1"]
    state.data = d.data_add_u64(state.data, label, 0)
  end for
  state.data = d.data_add_u64(state.data, "ml_library_init_error", t.enc_void())
  state.native_type_slots = t.fastmap_set(state.native_type_slots, "native_type_counter", ["struct", "probe.Counter", 4])
  state.native_semantic_requests = t.fastmap_set(state.native_semantic_requests, "get:value", ["fn_user___ml_native_semantic_probe", 1])
  state._module_init_status_labels = t.fastmap_set(state._module_init_status_labels, "probe.ml", "modinit_status_1")
  state.struct_ids = [["probe.Counter", 4]]
  state.struct_static_obj_labels = [["probe.Counter", "obj_counter_type"]]
  state.rdata = d.rdata_add_bytes(state.rdata, "obj_counter_type", bytes(16, 0))
  state.user_functions = [["probe.identity", ProbeFunction(void)]]
  state.scope_stack = [[ProbeBinding("probe.counter", "global", "g_counter")]]
  state.global_slots = ["g_counter"]
  for each label in ["__ml_entry", "fn_alloc", "fn_make_error_const", "fn_user_probe.identity", "fn_user___ml_native_semantic_probe"]
    state.asm = a.mark(state.asm, label)
    state.asm = a.ret(state.asm)
  end for
  state = shared.prepare_module(state, config, state)
  result = shared.finalize_module(state)
  state = result[0]
  abi = result[1]
  if len(abi) != 6 or abi[0] != config.get_symbol or abi[1] != 123 or abi[2] != 456 then return 1 end if
  if len(abi[5]) != 1 or abi[5][0] != "get:value" then return 2 end if
  if len(state.library_exports) != 1 or state.library_exports[0][0] != config.get_symbol then return 3 end if
  for each label in ["ml_native_inputs", "ml_native_outputs", "ml_native_roots", "ml_native_descriptor", "ml_native_root_addresses", "native_type_counter"]
    if d.data_has_label(state.data, label) == false then return 4 end if
  end for
  for each patch in d.data_get_patches(state.data)
    found = d.data_has_label(state.data, patch.target) or d.rdata_has_label(state.rdata, patch.target)
    if found == false and t.fastmap_get(state.asm.label_pos_map, patch.target, -1) < 0 then
      print "unresolved: " + patch.target
      return 5
    end if
  end for
  if t.fastmap_get(state.asm.shared_data_slots, "native_type_counter", "") != "" then return 6 end if
  if t.fastmap_get(state.asm.shared_data_slots, "obj_counter_type", "") == "" then return 7 end if
  if t.fastmap_get(state.asm.shared_call_slots, "fn_user___ml_native_semantic_probe", "") == "" then return 8 end if
  print "OK: shared runtime descriptor, slots and root metadata"
  return 0
end function
