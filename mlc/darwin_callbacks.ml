//! Typed C callbacks and temporary attachment of foreign pthreads.
// Callback code is immutable A64 text; no executable heap or FFI library.
package mlc.darwin_callbacks
import mlc.asm as a
import mlc.arm64 as n
import mlc.arm64_compat as ac
import mlc.darwin_runtime as darwinrt
import mlc.codegen.codegen_core as core
import mlc.codegen.codegen_memory as mem
import mlc.codegen.codegen_threads as th
import mlc.data as d
import mlc.constants as c
import mlc.tools as t
import std.string as s

function _scalar(ty)
  return ty == "int" or ty == "i64" or ty == "u64" or ty == "i32" or ty == "u32" or ty == "i16" or ty == "u16" or ty == "i8" or ty == "u8" or ty == "bool" or ty == "ptr" or ty == "pointer" or ty == "double" or ty == "f32"
end function

function parse_signature(mode)
  if typeof(mode) != "string" or s.startsWith(mode, "c:") == false then
    return error(1, "C callback signature must be c:TYPE,...->TYPE")
  end if
  halves = s.split(s.substr(mode, 2, len(mode) - 2), "->")
  if len(halves) != 2 then return error(1, "C callback signature must be c:TYPE,...->TYPE") end if
  params = []
  arguments = s.trim(halves[0])
  if arguments != "" then
    for each item in s.split(arguments, ",") params = params + [s.trim(item)] end for
  end if
  result = s.trim(halves[1])
  for each param in params
    if _scalar(param) == false then return error(1, "C callbacks support scalar integers, bool, ptr, double, f32 and a void return") end if
  end for
  if _scalar(result) == false and result != "void" then return error(1, "C callbacks support scalar integers, bool, ptr, double, f32 and a void return") end if
  return [params, result]
end function

/// Converter functions are supplied by codegen_expr to avoid a module cycle.
function emit_callback(state, function_name, mode, node, fn, ret_converter, arg_converter, context_index = -1)
  parsed = try(parse_signature(mode))
  if typeof(parsed) == "error" then
    state.diagnostics = state.diagnostics + [parsed.message]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  params = parsed[0]
  result = parsed[1]
  if context_index < 0 and (typeof(fn) != "struct" or len(fn.params) != len(params)) then
    state.diagnostics = state.diagnostics + ["nativeCallback: C signature must match the MiniLang function arity"]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  asm = state.asm
  native = asm.native
  label = "__darwin_callback_" + core.new_label_id(state)
  after = label + "_after"
  converted = label + "_converted"
  retire_done = label + "_retire_done"
  for each helper in ["fn_gc_native_enter", "fn_gc_native_leave", "fn_alloc"]
    state = core._track_call_label(state, helper)
  end for
  // The callback owns a separate stack; creator temporaries must not be spilled
  // into it while this embedded function body is emitted.
  old_live = asm.before_call_live_temps
  a.lea_rax_rip(asm, label)
  a.shl_rax_imm8(asm, 3)
  a.or_rax_imm8(asm, 1)
  a.jmp(asm, after)
  asm.before_call_live_temps = []
  stack_arguments = len(params) - 4
  if stack_arguments < 0 then stack_arguments = 0 end if
  outgoing = 32 + stack_arguments * 8
  roots = darwinrt._align(outgoing, 8)
  record = roots + (len(params) + 1) * 8
  owner = record + 24
  native_result = owner + 8
  saved_args = darwinrt._align(native_result + 8, 16)
  saved_nonvolatile = saved_args + 64
  saved_vectors = darwinrt._align(saved_nonvolatile + 80, 16)
  frame = darwinrt._align(saved_vectors + 16 * 16, 16)
  a.mark(asm, label)
  n.stp_pre(native, 29, 30, 31, -16)
  n.mov_reg(native, 29, 31)
  darwinrt._sp_adjust(native, frame, true)
  for reg = 0 to 7 n.str(native, reg, 31, saved_args + reg * 8) end for
  for reg = 19 to 28 n.str(native, reg, 31, saved_nonvolatile + (reg - 19) * 8) end for
  for reg = 0 to 15 darwinrt._qmem(native, false, reg, 31, saved_vectors + reg * 16) end for
  n.mov_reg(native, 4, 31)
  a.call(asm, "__darwin_callback_attach")
  a.mov_membase_disp_r64(asm, "rsp", owner, "rax")
  a.call(asm, "fn_gc_native_leave")
  for index = 0 to len(params)
    a.mov_membase_disp_imm32(asm, "rsp", roots + index * 8, 3, true)
  end for
  state = mem.emit_gc_push_root_frame(state, record, roots, record)
  native_planning = darwinrt.argument_plan(params)
  native_plan = native_planning[0]
  index = 0
  while index < len(native_plan)
    item = native_plan[index]
    destination = item[1]
    ty = item[2]
    width = item[3]
    kind = destination[0]
    position = destination[1]
    if kind == "reg" then
      n.ldr(native, 0, 31, saved_args + position * 8)
    else if kind == "fp" then
      n.ldr_fp(native, 0, 31, saved_vectors + position * 16, width)
    else
      n.ldr(native, 0, 29, 16 + position, width)
      if ty == "double" then n.fmov_d_x(native, 0, 0) end if
      if ty == "f32" then n.fmov_s_w(native, 0, 0) end if
    end if
    if ty == "f32" then n.fcvt_d_s(native, 0, 0) end if
    if index != context_index then state = ret_converter(state, ty, "__darwin_callback_failed", t.ast_pos(node)) end if
    a.mov_membase_disp_r64(asm, "rsp", roots + index * 8, "rax")
    index = index + 1
  end while
  registers = ["rcx", "rdx", "r8", "r9"]
  index = 0
  managed_index = 0
  while index < len(params)
    if index != context_index then
      if managed_index < 4 then
        a.mov_r64_membase_disp(asm, registers[managed_index], "rsp", roots + index * 8)
      else
        a.mov_r64_membase_disp(asm, "rax", "rsp", roots + index * 8)
        a.mov_membase_disp_r64(asm, "rsp", 32 + (managed_index - 4) * 8, "rax")
      end if
      managed_index = managed_index + 1
    end if
    index = index + 1
  end while
  a.mov_r64_imm64(asm, "rbx", 1)
  if context_index < 0 then
    a.mov_r64_imm64(asm, "r10", 3)
    a.call(asm, "fn_user_" + function_name)
  else
    a.mov_r64_membase_disp(asm, "r11", "rsp", roots + context_index * 8)
    _validate_callable(asm, "r11", len(params) - 1, "__darwin_callback_failed", label + "_callable")
    closure = label + "_closure"
    invoke = label + "_invoke"
    a.mov_r32_membase_disp(asm, "r10d", "r11", 0)
    a.cmp_r32_imm(asm, "r10d", c.OBJ_CLOSURE)
    a.jcc(asm, "e", closure)
    a.mov_r64_imm64(asm, "r10", 3)
    a.jmp(asm, invoke)
    a.mark(asm, closure)
    a.mov_r64_membase_disp(asm, "r10", "r11", 16)
    a.mark(asm, invoke)
    a.call_membase_disp(asm, "r11", 8)
  end if
  a.mov_membase_disp_r64(asm, "rsp", roots + len(params) * 8, "rax")
  if result == "void" then
    ignored = label + "_void_result"
    a.mov_r64_r64(asm, "r10", "rax")
    a.and_r64_imm(asm, "r10", 7)
    a.test_r64_r64(asm, "r10", "r10")
    a.jcc(asm, "ne", ignored)
    a.test_r64_r64(asm, "rax", "rax")
    a.jcc(asm, "e", ignored)
    a.mov_r32_membase_disp(asm, "r10d", "rax", 0)
    a.cmp_r32_imm(asm, "r10d", c.OBJ_STRUCT)
    a.jcc(asm, "ne", ignored)
    a.mov_r32_membase_disp(asm, "r10d", "rax", 4)
    a.cmp_r32_imm(asm, "r10d", c.ERROR_STRUCT_ID)
    a.jcc(asm, "e", "__darwin_callback_failed")
    a.mark(asm, ignored)
    a.mov_r64_imm64(asm, "rax", 0)
  else if result == "double" or result == "f32" then
    state = core.emit_to_double_xmm(state, 0, "__darwin_callback_failed")
    a.movq_r64_xmm(asm, "rax", "xmm0")
  else
    state = arg_converter(state, result, "__darwin_callback_failed", t.ast_pos(node), 0, 0)
  end if
  a.mov_membase_disp_r64(asm, "rsp", native_result, "rax")
  a.mov_r64_membase_disp(asm, "rax", "rsp", owner)
  a.test_r64_r64(asm, "rax", "rax")
  a.jcc(asm, "e", retire_done)
  a.call(asm, "tlab_retire_internal")
  a.mark(asm, retire_done)
  state = mem.emit_gc_pop_root_frame(state, record)
  a.call(asm, "fn_gc_native_enter")
  a.mov_r64_membase_disp(asm, "rax", "rsp", owner)
  a.test_r64_r64(asm, "rax", "rax")
  a.jcc(asm, "e", converted)
  a.call(asm, "__darwin_callback_detach")
  a.mark(asm, converted)
  n.ldr(native, 0, 31, native_result)
  if result == "double" or result == "f32" then
    n.fmov_d_x(native, 0, 0)
    if result == "f32" then n.fcvt_s_d(native, 0, 0) end if
  else
    result_info = darwinrt._type_info(result)
    if result_info[1] < 8 then
      word = 0xD3400000
      if result_info[2] then word = 0x93400000 end if
      n.emit_u32(native, word | ((result_info[1] * 8 - 1) << 10))
    end if
  end if
  for reg = 8 to 15 darwinrt._qmem(native, true, reg, 31, saved_vectors + reg * 16) end for
  for reg = 19 to 28 n.ldr(native, reg, 31, saved_nonvolatile + (reg - 19) * 8) end for
  darwinrt._sp_adjust(native, frame, false)
  n.ldp_post(native, 29, 30, 31, 16)
  n.ret(native)
  a.mark(asm, after)
  asm.before_call_live_temps = old_live
  state.asm = ac.sync(asm)
  return state
end function

function _emit_registry_unlock(state)
  a.lea_r64_rip(state.asm, "rcx", "gc_coord_monitor")
  a.call(state.asm, "linux_LeaveCriticalSection")
  return state
end function

function _emit_registry_lock(state, label)
  asm = state.asm
  a.mark(asm, label + "_retry")
  a.lea_r64_rip(asm, "rcx", "gc_coord_monitor")
  a.call(asm, "linux_EnterCriticalSection")
  a.mov_rax_rip_qword(asm, "gc_requested")
  a.test_r64_r64(asm, "rax", "rax")
  a.jcc(asm, "e", label + "_locked")
  state = _emit_registry_unlock(state)
  a.call(asm, "__darwin_sched_yield")
  a.jmp(asm, label + "_retry")
  a.mark(asm, label + "_locked")
  return state
end function

/// Registry changes wait for collection to finish under its coordination lock.
function emit_attachment_runtime(state)
  if mem._heap_cfg_get_bool(state, "darwin_callbacks", false) == false then return state end if
  asm = state.asm
  native = asm.native
  a.mark(asm, "__darwin_callback_attach")
  a.push_reg(asm, "r12")
  a.sub_rsp_imm8(asm, 32)
  a.mov_rax_rip_qword(asm, "darwin_tls_key")
  a.mov_r64_r64(asm, "rdi", "rax")
  a.call(asm, "__darwin_pthread_getspecific")
  a.test_r64_r64(asm, "rax", "rax")
  a.jcc(asm, "e", "__darwin_callback_attach_new")
  n.mov_reg(native, 27, 0)
  a.mov_r64_imm64(asm, "rax", 0)
  a.jmp(asm, "__darwin_callback_attach_return")
  a.mark(asm, "__darwin_callback_attach_new")
  a.mov_r64_imm64(asm, "rdi", 1)
  a.mov_r64_imm64(asm, "rsi", 64 + 224)
  a.call(asm, "__darwin_calloc")
  a.test_r64_r64(asm, "rax", "rax")
  a.jcc(asm, "e", "__darwin_callback_failed")
  n.mov_reg(native, 27, 0)
  a.lea_r64_membase_disp(asm, "r12", "rax", 64)
  a.mov_membase_disp_r64(asm, "rax", 40, "r12")
  for each offset in [40, 56, 64, 72, 80, 88, 96, 104, 112, 144, 152]
    a.mov_membase_disp_imm32(asm, "r12", offset, 3, true)
  end for
  a.mov_membase_disp_imm32(asm, "r12", 128, 2, false)
  state = _emit_registry_lock(state, "__darwin_callback_register")
  a.mov_rax_rip_qword(asm, "thread_contexts_head")
  a.mov_membase_disp_r64(asm, "r12", 120, "rax")
  a.mov_r64_r64(asm, "rax", "r12")
  a.mov_rip_qword_rax(asm, "thread_contexts_head")
  state = th._emit_managed_thread_count_delta(state, 1)
  state = _emit_registry_unlock(state)
  a.mov_rax_rip_qword(asm, "darwin_tls_key")
  a.mov_r64_r64(asm, "rdi", "rax")
  n.mov_reg(native, 6, 27)
  a.call(asm, "__darwin_pthread_setspecific")
  a.test_r32_r32(asm, "eax", "eax")
  a.jcc(asm, "ne", "__darwin_callback_failed")
  a.mov_r64_imm64(asm, "rax", 1)
  a.mark(asm, "__darwin_callback_attach_return")
  a.add_rsp_imm8(asm, 32)
  a.pop_reg(asm, "r12")
  a.ret(asm)

  a.mark(asm, "__darwin_callback_detach")
  a.push_reg(asm, "r12")
  a.sub_rsp_imm8(asm, 32)
  a.mov_r11_gs_qword_28(asm)
  a.mov_r64_r64(asm, "r12", "r11")
  state = _emit_registry_lock(state, "__darwin_callback_unregister")
  a.lea_r11_rip(asm, "thread_contexts_head")
  a.mark(asm, "__darwin_callback_unlink_next")
  a.mov_r64_membase_disp(asm, "rax", "r11", 0)
  a.test_r64_r64(asm, "rax", "rax")
  a.jcc(asm, "e", "__darwin_callback_failed")
  a.cmp_r64_r64(asm, "rax", "r12")
  a.jcc(asm, "e", "__darwin_callback_unlink_found")
  a.lea_r64_membase_disp(asm, "r11", "rax", 120)
  a.jmp(asm, "__darwin_callback_unlink_next")
  a.mark(asm, "__darwin_callback_unlink_found")
  a.mov_r64_membase_disp(asm, "rax", "r12", 120)
  a.mov_membase_disp_r64(asm, "r11", 0, "rax")
  state = th._emit_managed_thread_count_delta(state, -1)
  state = _emit_registry_unlock(state)
  a.mov_rax_rip_qword(asm, "darwin_tls_key")
  a.mov_r64_r64(asm, "rdi", "rax")
  a.mov_r64_imm64(asm, "rsi", 0)
  a.call(asm, "__darwin_pthread_setspecific")
  n.mov_reg(native, 7, 27)
  a.call(asm, "__darwin_free")
  n.mov_imm(native, 27, 0)
  a.add_rsp_imm8(asm, 32)
  a.pop_reg(asm, "r12")
  a.ret(asm)
  a.mark(asm, "__darwin_callback_failed")
  message = bytes("MiniLang: native callback failed (type, arity or thread context)\n")
  state.rdata = d.rdata_add_bytes(state.rdata, "darwin_callback_failure_message", message)
  a.mov_r64_imm64(asm, "rdi", 2)
  a.lea_r64_rip(asm, "rsi", "darwin_callback_failure_message")
  a.mov_r64_imm64(asm, "rdx", len(message))
  a.call(asm, "__darwin_write")
  a.mov_r32_imm32(asm, "edi", 127)
  a.call(asm, "__darwin_exit")
  n.emit_u32(native, 0xD4200000)
  state.asm = ac.sync(asm)
  return state
end function

/// Invoke an explicit scalar C signature through a per-call native pointer.
/// The function pointer is kept in the current frame; no shared dispatch slot.
function emit_indirect_call(state, call_args, mode, emit_expression, arg_converter, ret_converter, make_error)
  parsed = try(parse_signature(mode))
  if typeof(parsed) == "error" then
    state.diagnostics = state.diagnostics + ["nativeCall requires a constant scalar C signature"]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  params = parsed[0]
  result = parsed[1]
  if len(call_args) - 2 != len(params) then
    state.diagnostics = state.diagnostics + ["nativeCall: C signature must match the argument count"]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  asm = state.asm
  label = "__darwin_indirect_" + core.new_label_id(state)
  fail = label + "_fail"
  done = label + "_done"
  root_size = (len(params) + 1) * 8
  roots = core.alloc_expr_temps(state, root_size)
  raw = core.alloc_expr_temps(state, root_size)
  for each helper in ["fn_gc_native_enter", "fn_gc_native_leave"]
    state = core._track_call_label(state, helper)
  end for
  expressions = [call_args[0]]
  index = 2
  while index < len(call_args)
    expressions = expressions + [call_args[index]]
    index = index + 1
  end while
  index = 0
  while index < len(expressions)
    state = emit_expression(state, expressions[index])
    a.mov_membase_disp_r64(asm, "rsp", roots + index * 8, "rax")
    index = index + 1
  end while
  types = ["ptr"] + params
  index = 0
  while index < len(types)
    ty = types[index]
    a.mov_r64_membase_disp(asm, "rax", "rsp", roots + index * 8)
    if ty == "double" or ty == "f32" then
      state = core.emit_to_double_xmm(state, 0, fail)
      a.movsd_membase_disp_xmm(asm, "rsp", raw + index * 8, "xmm0")
    else
      state = arg_converter(state, ty, fail, 0, roots + index * 8, 0)
      if index == 0 then
        a.test_r64_r64(asm, "rax", "rax")
        a.jcc(asm, "e", fail)
      end if
      a.mov_membase_disp_r64(asm, "rsp", raw + index * 8, "rax")
    end if
    index = index + 1
  end while
  state = mem.emit_gc_release_handoffs(state)
  a.call(asm, "fn_gc_native_enter")
  planning = darwinrt.argument_plan(params)
  plan = planning[0]
  logical_regs = ["rax", "rcx", "rdx", "rbx", "rsp", "rbp", "rsi", "rdi", "r8", "r9"]
  index = 0
  while index < len(plan)
    source = plan[index][0]
    kind = source[0]
    position = source[1]
    offset = raw + (index + 1) * 8
    if kind == "fp" then
      a.movsd_xmm_membase_disp(asm, "xmm" + position, "rsp", offset)
    else if kind == "reg" then
      a.mov_r64_membase_disp(asm, logical_regs[position], "rsp", offset)
    else
      a.mov_r64_membase_disp(asm, "rax", "rsp", offset)
      a.mov_membase_disp_r64(asm, "rsp", position, "rax")
    end if
    index = index + 1
  end while
  a.mov_r64_membase_disp(asm, "r10", "rsp", raw)
  a.call(asm, label)
  a.call(asm, "fn_gc_native_leave")
  state = ret_converter(state, result, fail, 0)
  a.jmp(asm, done)
  a.mark(asm, fail)
  state = make_error(state, c.ERR_EXTERN_CONVERSION, "nativeCall: invalid pointer or argument type")
  a.jmp(asm, done)
  old_live = asm.before_call_live_temps
  asm.before_call_live_temps = []
  state = darwinrt.emit_c_bridge(state, label, "", params, result, -1, "", false, true)
  asm.before_call_live_temps = old_live
  a.mark(asm, done)
  core.free_expr_temps(state, root_size)
  core.free_expr_temps(state, root_size)
  return state
end function

function _validate_callable(asm, reg, arity, fail, valid)
  a.test_r64_r64(asm, reg, reg)
  a.jcc(asm, "e", fail)
  a.mov_r64_r64(asm, "r10", reg)
  a.and_r64_imm8(asm, "r10", 7)
  a.jcc(asm, "ne", fail)
  a.mov_r32_membase_disp(asm, "r10d", reg, 0)
  a.cmp_r32_imm(asm, "r10d", c.OBJ_FUNCTION)
  a.jcc(asm, "e", valid)
  a.cmp_r32_imm(asm, "r10d", c.OBJ_CLOSURE)
  a.jcc(asm, "ne", fail)
  a.mark(asm, valid)
  a.mov_r32_membase_disp(asm, "r10d", reg, 4)
  a.cmp_r32_imm(asm, "r10d", arity)
  a.jcc(asm, "ne", fail)
end function

/// Return [C pointer, retained callable userdata]. Keep this binding reachable
/// until C unregisters it and all in-flight callbacks have completed.
function emit_context_callback(state, expression, mode, context_index, emit_expression, arg_converter, ret_converter, make_error)
  parsed = try(parse_signature(mode))
  if typeof(parsed) == "error" then
    state.diagnostics = state.diagnostics + ["nativeCallbackWithContext requires a constant C signature"]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  params = parsed[0]
  if context_index < 0 or context_index >= len(params) or (params[context_index] != "ptr" and params[context_index] != "pointer") then
    state.diagnostics = state.diagnostics + ["nativeCallbackWithContext context index must name a ptr argument"]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  asm = state.asm
  temp = core.alloc_expr_temps(state, 16)
  state = emit_expression(state, expression)
  a.mov_membase_disp_r64(asm, "rsp", temp, "rax")
  suffix = "__darwin_context_create_" + core.new_label_id(state)
  fail = suffix + "_fail"
  done = suffix + "_done"
  _validate_callable(asm, "rax", len(params) - 1, fail, suffix + "_valid")
  state = emit_callback(state, "", mode, expression, void, ret_converter, arg_converter, context_index)
  a.mov_membase_disp_r64(asm, "rsp", temp + 8, "rax")
  a.mov_rcx_imm32(asm, 24)
  a.call(asm, "fn_alloc")
  a.mov_membase_disp_imm32(asm, "rax", 0, c.OBJ_ARRAY, false)
  a.mov_membase_disp_imm32(asm, "rax", 4, 2, false)
  a.mov_r64_membase_disp(asm, "r10", "rsp", temp + 8)
  a.mov_membase_disp_r64(asm, "rax", 8, "r10")
  a.mov_r64_membase_disp(asm, "r10", "rsp", temp)
  a.mov_membase_disp_r64(asm, "rax", 16, "r10")
  a.jmp(asm, done)
  a.mark(asm, fail)
  state = make_error(state, c.ERR_EXTERN_CONVERSION, "nativeCallbackWithContext: callable type or arity mismatch")
  a.mark(asm, done)
  core.free_expr_temps(state, 16)
  return state
end function
