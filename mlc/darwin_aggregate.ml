//! Managed C aggregates with per-invocation native copies and precise roots.
package mlc.darwin_aggregate
import mlc.asm as a
import mlc.arm64 as n
import mlc.darwin_abi as abi
import mlc.codegen.codegen_core as core
import mlc.codegen.codegen_memory as mem
import mlc.constants as c
import mlc.tools as t
import std.string as s

function type_name(param)
  if typeof(param) == "struct" then return "" + param.ty end if
  return "" + param
end function

function is_out(param)
  return typeof(param) == "struct" and typeof(try(param.is_out)) == "bool" and param.is_out
end function

function has_aggregate(state, sig)
  if typeof(abi.aggregate_layout(sig.ret_ty, state.extern_abi_structs)) == "struct" then return true end if
  for each param in sig.params
    if typeof(abi.aggregate_layout(param, state.extern_abi_structs)) == "struct" then return true end if
  end for
  return false
end function

function _depth(ty, layouts)
  layout = abi.aggregate_layout(ty, layouts)
  if typeof(layout) != "struct" then return 0 end if
  deepest = 0
  for each field_type in layout.types
    value = _depth(field_type, layouts)
    if value > deepest then deepest = value end if
  end for
  return deepest + 1
end function

function emit_direct_call(state, args, sig, label, emit_expression)
  given = len(args)
  params = sig.params
  if given > len(params) then
    state.diagnostics = state.diagnostics + ["Extern call arity mismatch: " + sig.qname]
    a.mov_rax_imm64(state.asm, t.enc_void())
    return state
  end if
  index = given
  while index < len(params)
    if not is_out(params[index]) then
      state.diagnostics = state.diagnostics + ["Extern call arity mismatch: " + sig.qname]
      a.mov_rax_imm64(state.asm, t.enc_void())
      return state
    end if
    index = index + 1
  end while
  size = given * 8
  roots = 0
  if size > 0 then roots = core.alloc_expr_temps(state, size) end if
  if given > 0 then
    for index = 0 to given - 1
      state = emit_expression(state, args[index])
      a.mov_membase_disp_r64(state.asm, "rsp", roots + index * 8, "rax")
    end for
  end if
  regs = ["rcx", "rdx", "r8", "r9"]
  if given > 0 then
    for index = 0 to given - 1
      if index < 4 then
        a.mov_r64_membase_disp(state.asm, regs[index], "rsp", roots + index * 8)
      else
        a.mov_r64_membase_disp(state.asm, "rax", "rsp", roots + index * 8)
        a.mov_membase_disp_r64(state.asm, "rsp", 32 + (index - 4) * 8, "rax")
      end if
    end for
  end if
  if given != len(params) then label = label + "_given_" + given end if
  a.call(state.asm, label)
  if size > 0 then core.free_expr_temps(state, size) end if
  return state
end function

struct Conversion
  state
  scratch
  fail
  arg_converter
  ret_converter
  struct_id_get
end struct

function _width(ty)
  if ty == "i8" or ty == "u8" or ty == "bool" then return 1 end if
  if ty == "i16" or ty == "u16" then return 2 end if
  if ty == "i32" or ty == "u32" then return 4 end if
  return 8
end function

function pack(context, ty, source_root, destination, depth)
  state = context.state
  asm = state.asm
  native = asm.native
  layout = abi.aggregate_layout(ty, state.extern_abi_structs)
  if typeof(layout) == "struct" then
    sid = context.struct_id_get(state, ty, 0)
    a.mov_r64_membase_disp(asm, "rax", "rsp", source_root)
    a.test_r64_r64(asm, "rax", "rax")
    a.jcc(asm, "e", context.fail)
    a.mov_r64_r64(asm, "r10", "rax")
    a.and_r64_imm8(asm, "r10", 7)
    a.jcc(asm, "ne", context.fail)
    a.mov_r32_membase_disp(asm, "r10d", "rax", 0)
    a.cmp_r32_imm(asm, "r10d", c.OBJ_STRUCT)
    a.jcc(asm, "ne", context.fail)
    a.mov_r32_membase_disp(asm, "r10d", "rax", 4)
    a.cmp_r32_imm(asm, "r10d", sid)
    a.jcc(asm, "ne", context.fail)
    for index = 0 to len(layout.types) - 1
      a.mov_r64_membase_disp(asm, "rax", "rsp", source_root)
      a.mov_r64_membase_disp(asm, "rax", "rax", 8 + index * 8)
      child_root = context.scratch + depth * 8
      a.mov_membase_disp_r64(asm, "rsp", child_root, "rax")
      pack(context, layout.types[index], child_root, destination + layout.offsets[index], depth + 1)
    end for
    return
  end if
  ty = s.toLowerAscii(ty)
  a.mov_r64_membase_disp(asm, "rax", "rsp", source_root)
  if ty == "double" or ty == "f64" or ty == "f32" then
    state = core.emit_to_double_xmm(state, 0, context.fail)
    width = 8
    if ty == "f32" then
      width = 4
      n.fcvt_s_d(native, 0, 0)
    end if
    n.str_fp(native, 0, 4, destination, width)
  else
    state = context.arg_converter(state, ty, context.fail, 0, source_root, 0)
    n.str(native, 0, 4, destination, _width(ty))
  end if
  context.state = state
end function

function unpack(context, ty, source, depth)
  state = context.state
  asm = state.asm
  native = asm.native
  layout = abi.aggregate_layout(ty, state.extern_abi_structs)
  if typeof(layout) == "struct" then
    root = context.scratch + depth * 8
    a.mov_rcx_imm32(asm, 8 + len(layout.types) * 8)
    a.call(asm, "fn_alloc")
    a.mov_membase_disp_r64(asm, "rsp", root, "rax")
    a.mov_membase_disp_imm32(asm, "rax", 0, c.OBJ_STRUCT, false)
    a.mov_membase_disp_imm32(asm, "rax", 4, context.struct_id_get(state, ty, 0), false)
    for index = 0 to len(layout.types) - 1 a.mov_membase_disp_imm32(asm, "rax", 8 + index * 8, 3, true) end for
    for index = 0 to len(layout.types) - 1
      unpack(context, layout.types[index], source + layout.offsets[index], depth + 1)
      a.mov_r64_membase_disp(asm, "r11", "rsp", root)
      a.mov_membase_disp_r64(asm, "r11", 8 + index * 8, "rax")
    end for
    a.mov_r64_membase_disp(asm, "rax", "rsp", root)
  else
    ty = s.toLowerAscii(ty)
    if ty == "double" or ty == "f64" or ty == "f32" then
      width = 8
      if ty == "f32" then width = 4 end if
      n.ldr_fp(native, 0, 4, source, width)
      if ty == "f32" then n.fcvt_d_s(native, 0, 0) end if
      state = context.ret_converter(state, "double", context.fail, 0)
    else
      n.ldr(native, 0, 4, source, _width(ty))
      state = context.ret_converter(state, ty, context.fail, 0)
    end if
  end if
  context.state = state
end function

function _emit_stub(state, sig, label, given, arg_converter, ret_converter, make_error, struct_id_get, iat)
  asm = state.asm
  params = sig.params
  ret = sig.ret_ty
  ret_layout = abi.aggregate_layout(ret, state.extern_abi_structs)
  count = len(params)
  outgoing = 32 + (count - 4) * 8
  if outgoing < 64 then outgoing = 64 end if
  roots = t.align_up(outgoing, 8)
  result_root = roots + count * 8
  scratch = result_root + 8
  depth = _depth(ret, state.extern_abi_structs)
  for each param in params
    d0 = _depth(type_name(param), state.extern_abi_structs)
    if d0 > depth then depth = d0 end if
  end for
  depth = depth + 2
  root_end = scratch + depth * 8
  record = root_end
  native_args = record + 24
  storage = t.align_up(native_args + count * 8, 8)
  buffers = array(count, 0)
  if count > 0 then
    for index = 0 to count - 1
      layout = abi.aggregate_layout(type_name(params[index]), state.extern_abi_structs)
      if typeof(layout) == "struct" or index >= given then
        buffers[index] = storage
        size = 8
        if typeof(layout) == "struct" then size = t.align_up(layout.size, 8) end if
        if size < 8 then size = 8 end if
        storage = storage + size
      end if
    end for
  end if
  result_buffer = storage
  if typeof(ret_layout) == "struct" then
    size = t.align_up(ret_layout.size, 8)
    if size < 8 then size = 8 end if
    storage = storage + size
  end if
  frame = t.align_up(storage + 8, 16) - 8
  fail = label + "_fail"
  cleanup = label + "_cleanup"
  resolved = label + "_resolved"
  for each helper in ["fn_alloc", "fn_gc_native_enter", "fn_gc_native_leave"] state = core._track_call_label(state, helper) end for
  a.mark(asm, label)
  a.sub_rsp_imm32(asm, frame)
  for offset_index = 0 to ((root_end - roots) div 8) - 1 a.mov_membase_disp_imm32(asm, "rsp", roots + offset_index * 8, 3, true) end for
  regs = ["rcx", "rdx", "r8", "r9"]
  if given > 0 then
    for index = 0 to given - 1
      if index < 4 then
        a.mov_membase_disp_r64(asm, "rsp", roots + index * 8, regs[index])
      else
        a.mov_r64_membase_disp(asm, "rax", "rsp", frame + 40 + (index - 4) * 8)
        a.mov_membase_disp_r64(asm, "rsp", roots + index * 8, "rax")
      end if
    end for
  end if
  native_start = t.align_up(native_args + count * 8, 8)
  for offset_index = 0 to ((storage - native_start) div 8) - 1 a.mov_membase_disp_imm32(asm, "rsp", native_start + offset_index * 8, 0, true) end for
  state = mem.emit_gc_push_root_frame(state, record, roots, root_end)
  context = Conversion(state, scratch, fail, arg_converter, ret_converter, struct_id_get)
  if count > 0 then
    for index = 0 to count - 1
      param = params[index]
      ty = type_name(param)
      layout = abi.aggregate_layout(param, state.extern_abi_structs)
      if index >= given then
        a.lea_r64_membase_disp(asm, "rax", "rsp", buffers[index])
        a.mov_membase_disp_r64(asm, "rsp", native_args + index * 8, "rax")
      else if typeof(layout) == "struct" then
        pack(context, ty, roots + index * 8, buffers[index], 0)
        a.lea_r64_membase_disp(asm, "rax", "rsp", buffers[index])
        a.mov_membase_disp_r64(asm, "rsp", native_args + index * 8, "rax")
      else
        a.mov_r64_membase_disp(asm, "rax", "rsp", roots + index * 8)
        lower = s.toLowerAscii(ty)
        if (lower == "double" or lower == "f32") and not is_out(param) then
          state = core.emit_to_double_xmm(state, 0, fail)
          a.movsd_membase_disp_xmm(asm, "rsp", native_args + index * 8, "xmm0")
        else
          if is_out(param) then ty = "ptr" end if
          state = arg_converter(state, ty, fail, 0, roots + index * 8, 0)
          a.mov_membase_disp_r64(asm, "rsp", native_args + index * 8, "rax")
        end if
      end if
    end for
  end if
  a.call(asm, "fn_gc_native_enter")
  if count > 0 then
    for index = 0 to count - 1
      param = params[index]
      if index < 4 then
        lower = s.toLowerAscii(type_name(param))
        if (lower == "double" or lower == "f32") and not is_out(param) then
          a.movsd_xmm_membase_disp(asm, "xmm" + index, "rsp", native_args + index * 8)
        else
          a.mov_r64_membase_disp(asm, regs[index], "rsp", native_args + index * 8)
        end if
      else
        a.mov_r64_membase_disp(asm, "rax", "rsp", native_args + index * 8)
        a.mov_membase_disp_r64(asm, "rsp", 32 + (index - 4) * 8, "rax")
      end if
    end for
  end if
  if typeof(ret_layout) == "struct" then a.lea_r64_membase_disp(asm, "r10", "rsp", result_buffer) end if
  a.call_rip_qword(asm, iat)
  a.jcc(asm, "ae", resolved)
  a.call(asm, "fn_gc_native_leave")
  state = make_error(state, c.ERR_EXTERN_CONVERSION, "Extern resolution failed: " + sig.qname)
  a.jmp(asm, cleanup)
  a.mark(asm, resolved)
  a.call(asm, "fn_gc_native_leave")
  if given < count then
    if s.toLowerAscii(ret) == "bool" then
      a.test_r64_r64(asm, "rax", "rax")
      a.jcc(asm, "e", fail)
    end if
    if count - given == 1 then
      unpack(context, type_name(params[given]), buffers[given], 0)
    else
      a.mov_rcx_imm32(asm, 8 + (count - given) * 8)
      a.call(asm, "fn_alloc")
      a.mov_membase_disp_r64(asm, "rsp", result_root, "rax")
      a.mov_membase_disp_imm32(asm, "rax", 0, c.OBJ_ARRAY, false)
      a.mov_membase_disp_imm32(asm, "rax", 4, count - given, false)
      for index = 0 to count - given - 1 a.mov_membase_disp_imm32(asm, "rax", 8 + index * 8, 3, true) end for
      for index = given to count - 1
        unpack(context, type_name(params[index]), buffers[index], 0)
        a.mov_r64_membase_disp(asm, "r11", "rsp", result_root)
        a.mov_membase_disp_r64(asm, "r11", 8 + (index - given) * 8, "rax")
      end for
      a.mov_r64_membase_disp(asm, "rax", "rsp", result_root)
    end if
  else if typeof(ret_layout) == "struct" then
    unpack(context, ret, result_buffer, 0)
  else
    state = ret_converter(state, ret, fail, 0)
  end if
  a.jmp(asm, cleanup)
  a.mark(asm, fail)
  state = make_error(state, c.ERR_EXTERN_CONVERSION, "Extern aggregate argument or result conversion failed: " + sig.qname)
  a.mark(asm, cleanup)
  state = mem.emit_gc_pop_root_frame(state, record)
  a.add_rsp_imm32(asm, frame)
  a.ret(asm)
  return state
end function

function emit_stubs(state, sig, label, arg_converter, ret_converter, make_error, struct_id_get, iat)
  params = sig.params
  minimum = len(params)
  while minimum > 0 and is_out(params[minimum - 1]) minimum = minimum - 1 end while
  old_live = state.asm.before_call_live_temps
  state.asm.before_call_live_temps = []
  for given = minimum to len(params)
    actual = label
    if given != len(params) then actual = label + "_given_" + given end if
    state = _emit_stub(state, sig, actual, given, arg_converter, ret_converter, make_error, struct_id_get, iat)
  end for
  state.asm.before_call_live_temps = old_live
  return state
end function

function load_native_scalar(state, stack_off, width)
  n.ldr(state.asm.native, 0, 4, stack_off, width)
end function
