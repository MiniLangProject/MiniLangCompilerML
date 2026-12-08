//! Darwin/libSystem bridges for the complete managed MiniLang runtime.
// Every OS boundary is an ordinary Apple ARM64 C call. Linux-shaped private
// service numbers are dispatched locally and never reach the Darwin kernel.
package mlc.darwin_runtime
import mlc.asm as a
import mlc.arm64 as n
import mlc.arm64_compat as ac
import mlc.data as d
import mlc.tools as t
import mlc.macho as macho
import mlc.debug_info as debug_info
import mlc.darwin_common as darwin_common
import mlc.darwin_extern as external
import mlc.darwin_write as output
import mlc.darwin_gc as gcdriver
import mlc.darwin_abi as darwinabi
import mlc.sysv_runtime as signatures
import std.string as s

function imports()
  return ["read", "write", "poll", "mmap", "mprotect", "munmap", "madvise", "sched_yield", "pthread_self", "pthread_mach_thread_np", "clock_gettime", "exit", "__error", "signal", "memset", "pthread_create", "pthread_join", "dlopen", "dlsym", "dlclose", "pthread_key_create", "pthread_getspecific", "pthread_setspecific", "calloc", "free", "snprintf"] + gcdriver.imports()
end function

function _align(value, alignment)
  return (value + alignment - 1) & ~(alignment - 1)
end function

function _qmem(native, load, reg, base, offset)
  if offset % 16 != 0 or offset < 0 or offset >= 65536 then
    n._fail(native, "Invalid bridge vector stack offset")
    return
  end if
  opcode = 0x3D800000
  if load then opcode = 0x3DC00000 end if
  n.emit_u32(native, opcode | ((offset div 16) << 10) | (base << 5) | reg)
end function

function _sp_adjust(native, size, subtract)
  if size <= 4095 then
    if subtract then n.sub_imm(native, 31, 31, size) else n.add_imm(native, 31, 31, size) end if
  else
    n.mov_reg(native, 17, 31)
    n.mov_imm(native, 16, size)
    if subtract then n.sub_reg(native, 17, 17, 16) else n.add_reg(native, 17, 17, 16) end if
    n.mov_reg(native, 31, 17)
  end if
end function

function _type_info(param)
  ty = signatures._extern_param_type(param)
  if ty == "double" then return [ty, 8, false] end if
  if ty == "f32" then return [ty, 4, false] end if
  if ty == "i32" or ty == "u32" then return [ty, 4, ty == "i32"] end if
  if ty == "i16" or ty == "u16" then return [ty, 2, ty == "i16"] end if
  if ty == "i8" or ty == "u8" then return [ty, 1, ty == "i8"] end if
  if ty == "bool" then return [ty, 1, false] end if
  return [ty, 8, ty == "int" or ty == "i64"]
end function

/// Plan private SysV sources and exact Apple C destinations. Apple fixed
/// stack parameters use natural widths; variadic parameters use promoted slots.
function argument_plan(params, variadic_fixed = -1, layouts = void)
  sysv_regs = [7, 6, 2, 1, 8, 9]
  si = 0
  sf = 0
  ss = 0
  di = 0
  df = 0
  ds = 0
  result = []
  index = 0
  while index < len(params)
    layout = darwinabi.aggregate_layout(params[index], layouts)
    info = _type_info(params[index])
    ty = info[0]
    width = info[1]
    signed = info[2]
    if typeof(layout) == "struct" then
      ty = "aggregate"
      width = layout.size
      signed = false
    end if
    floating = ty == "double" or ty == "f32"
    source = []
    if floating and sf < 8 then
      source = ["fp", sf]
      sf = sf + 1
    else if floating == false and si < 6 then
      source = ["reg", sysv_regs[si]]
      si = si + 1
    else
      source = ["stack", ss]
      ss = ss + 8
    end if
    variadic = variadic_fixed >= 0 and index >= variadic_fixed
    dest = []
    if typeof(layout) == "struct" then
      members = darwinabi.hfa_fields(layout, layouts)
      words = (width + 7) div 8
      if len(members) > 0 and not variadic and df + len(members) <= 8 then
        dest = ["hfa", [df, members]]
        df = df + len(members)
      else if len(members) > 0 and not variadic then
        df = 8
        ds = _align(ds, layout.align)
        dest = ["stack_aggregate", ds]
        ds = ds + width
      else if len(members) == 0 and width > 16 then
        ty = "aggregate_indirect"
        width = 8
        if not variadic and di < 8 then
          dest = ["reg", di]
          di = di + 1
        else
          ds = _align(ds, 8)
          dest = ["stack", ds]
          ds = ds + 8
        end if
      else if not variadic and di + words <= 8 then
        dest = ["gpr_aggregate", [di, words]]
        di = di + words
      else
        if not variadic then di = 8 end if
        slot_align = layout.align
        slot_size = width
        if variadic then
          slot_align = 8
          slot_size = _align(width, 8)
        end if
        ds = _align(ds, slot_align)
        dest = ["stack_aggregate", ds]
        ds = ds + slot_size
      end if
    else if variadic == false and floating and df < 8 then
      dest = ["fp", df]
      df = df + 1
    else if variadic == false and floating == false and di < 8 then
      dest = ["reg", di]
      di = di + 1
    else
      slot_width = width
      if variadic then slot_width = 8 end if
      ds = _align(ds, slot_width)
      dest = ["stack", ds]
      ds = ds + slot_width
    end if
    result = result + [[source, dest, ty, width, signed]]
    index = index + 1
  end while
  return [result, _align(ds, 16)]
end function

/// Preserve all logical registers/vector roots except the declared C result.
function emit_c_bridge(state, label, symbol_name, params, ret = "i64", variadic_fixed = -1, loader_label = "", errno_result = false, indirect = false, layouts = void)
  asm = state.asm
  native = asm.native
  ret_layout = darwinabi.aggregate_layout(ret, layouts)
  planning = argument_plan(params, variadic_fixed, layouts)
  plan = planning[0]
  outgoing = planning[1]
  saved_regs = outgoing
  saved_vectors = _align(saved_regs + 16 * 8, 16)
  saved_flags = saved_vectors + 32 * 16
  frame = _align(saved_flags + 16, 16)
  a.mark(asm, label)
  n.stp_pre(native, 29, 30, 31, -16)
  n.mov_reg(native, 29, 31)
  _sp_adjust(native, frame, true)
  for reg = 0 to 15 n.str(native, reg, 31, saved_regs + reg * 8) end for
  for reg = 0 to 31 _qmem(native, false, reg, 31, saved_vectors + reg * 16) end for
  n.mrs_nzcv(native, 16)
  n.str(native, 16, 31, saved_flags)
  argument_index = 0
  while argument_index < len(plan)
    item = plan[argument_index]
    source = item[0]
    dest = item[1]
    ty = item[2]
    width = item[3]
    signed = item[4]
    kind = source[0]
    index = source[1]
    if kind == "reg" then
      n.ldr(native, 16, 31, saved_regs + index * 8)
    else if kind == "fp" then
      n.ldr(native, 16, 31, saved_vectors + index * 16)
    else
      n.ldr(native, 17, 31, saved_regs + 4 * 8)
      n.ldr(native, 16, 17, 8 + index)
    end if
    variadic = variadic_fixed >= 0 and argument_index >= variadic_fixed
    if ty == "f32" then
      // Round the declared float first, then apply C's variadic promotion.
      n.fmov_d_x(native, 31, 16)
      n.fcvt_s_d(native, 31, 31)
      if variadic then
        n.fcvt_d_s(native, 31, 31)
        n.fmov_x_d(native, 16, 31)
      else
        n.fmov_w_s(native, 16, 31)
      end if
    else if width == 4 and ty != "aggregate" then
      word = 0xD3407C00
      if signed then word = 0x93407C00 end if
      n.emit_u32(native, word | (16 << 5) | 16)
    else if width == 2 and ty != "aggregate" then
      word = 0xD3403C00
      if signed then word = 0x93403C00 end if
      n.emit_u32(native, word | (16 << 5) | 16)
    else if width == 1 and ty != "aggregate" then
      word = 0xD3401C00
      if signed then word = 0x93401C00 end if
      n.emit_u32(native, word | (16 << 5) | 16)
    end if
    kind = dest[0]
    index = dest[1]
    if kind == "hfa" then
      first = index[0]
      members = index[1]
      for member_index = 0 to len(members) - 1
        member = members[member_index]
        n.ldr_fp(native, first + member_index, 16, member[1], member[0])
      end for
    else if kind == "gpr_aggregate" then
      first = index[0]
      words = index[1]
      for word_index = 0 to words - 1 n.ldr(native, first + word_index, 16, word_index * 8) end for
    else if kind == "stack_aggregate" then
      offset = 0
      while offset < width
        remaining = width - offset
        chunk = 1
        if remaining >= 8 then chunk = 8 else if remaining >= 4 then chunk = 4 else if remaining >= 2 then chunk = 2 end if
        n.ldr(native, 17, 16, offset, chunk)
        n.str(native, 17, 31, index + offset, chunk)
        offset = offset + chunk
      end while
    else if kind == "reg" then
      n.mov_reg(native, index, 16)
    else if kind == "fp" then
      if ty == "f32" then n.fmov_s_w(native, index, 16) else n.fmov_d_x(native, index, 16) end if
    else
      stored_width = width
      if variadic_fixed >= 0 and argument_index >= variadic_fixed then stored_width = 8 end if
      n.str(native, 16, 31, index, stored_width)
    end if
    argument_index = argument_index + 1
  end while
  import_label = loader_label
  if import_label == "" then import_label = "__darwin_got_" + symbol_name end if
  if typeof(ret_layout) == "struct" and ret_layout.size > 16 and len(darwinabi.hfa_fields(ret_layout, layouts)) == 0 then
    n.ldr(native, 8, 31, saved_regs + 10 * 8)
  end if
  if indirect then
    n.ldr(native, 16, 31, saved_regs + 10 * 8)
  else
    n.load_address(native, 16, import_label)
  end if
  n.blr(native, 16)
  if typeof(ret_layout) == "struct" then
    n.ldr(native, 17, 31, saved_regs + 10 * 8)
    members = darwinabi.hfa_fields(ret_layout, layouts)
    if len(members) > 0 then
      for member_index = 0 to len(members) - 1
        member = members[member_index]
        n.str_fp(native, member_index, 17, member[1], member[0])
      end for
    else if ret_layout.size <= 16 then
      for word_index = 0 to ((ret_layout.size + 7) div 8) - 1 n.str(native, word_index, 17, word_index * 8) end for
    end if
    n.mov_reg(native, 0, 17)
  end if
  // C integer results narrower than x0 need canonical extension before -1.
  if ret == "i32" then
    n.emit_u32(native, 0x93407C00)
  else if ret == "u32" then
    n.emit_u32(native, 0xD3407C00)
  else if ret == "i16" then
    n.emit_u32(native, 0x93403C00)
  else if ret == "u16" then
    n.emit_u32(native, 0xD3403C00)
  else if ret == "i8" then
    n.emit_u32(native, 0x93401C00)
  else if ret == "u8" or ret == "bool" then
    n.emit_u32(native, 0xD3401C00)
  else if ret == "f32" then
    n.fcvt_d_s(native, 0, 0)
  else if ret == "void" then
    n.mov_imm(native, 0, 0)
  end if
  if errno_result then
    result_info = _type_info(ret)
    sentinel = -1
    if result_info[1] < 8 and result_info[2] == false then sentinel = (1 << (result_info[1] * 8)) - 1 end if
    n.mov_imm(native, 16, sentinel)
    n.cmp_reg(native, 0, 16)
    ok = label + "_success"
    n.b_cond(native, "ne", ok)
    n.load_address(native, 16, "__darwin_got___error")
    n.blr(native, 16)
    n.ldr(native, 0, 0, 0, 4)
    n.neg(native, 0, 0)
    n.mark(native, ok)
  end if
  n.str(native, 0, 31, saved_regs)
  for reg = 0 to 15 n.ldr(native, reg, 31, saved_regs + reg * 8) end for
  first_vector = 0
  if ret == "double" or ret == "f32" then first_vector = 1 end if
  for reg = first_vector to 31 _qmem(native, true, reg, 31, saved_vectors + reg * 16) end for
  n.ldr(native, 16, 31, saved_flags)
  n.msr_nzcv(native, 16)
  _sp_adjust(native, frame, false)
  n.ldp_post(native, 29, 30, 31, 16)
  a.ret(asm)
  state.asm = ac.sync(asm)
  return state
end function

/// LC_MAIN receives C main(argc, argv), not a kernel initial stack.
function emit_startup(state)
  asm = state.asm
  native = asm.native
  state.data = d.data_pad_align(state.data, 8)
  state.data = d.data_add_u64(state.data, "darwin_tls_key", 0)
  a.mark(asm, "_start")
  n.stp_pre(native, 29, 30, 31, -16)
  n.mov_reg(native, 29, 31)
  n.address(native, 16, "ml_argc")
  n.str(native, 0, 16, 0, 4)
  n.address(native, 16, "ml_argvw")
  n.str(native, 1, 16)
  n.mov_reg(native, 4, 31)
  n.address(native, 27, "linux_gs_area")
  a.mov_r32_imm32(asm, "edi", 13)
  a.mov_r32_imm32(asm, "esi", 1)
  a.call(asm, "__darwin_signal")
  a.lea_r64_rip(asm, "rdi", "darwin_tls_key")
  a.mov_r64_imm64(asm, "rsi", 0)
  a.call(asm, "__darwin_pthread_key_create")
  a.test_r32_r32(asm, "eax", "eax")
  a.jcc(asm, "ne", "__darwin_startup_failed")
  n.mov_reg(native, 6, 27)
  a.mov_rax_rip_qword(asm, "darwin_tls_key")
  a.mov_r64_r64(asm, "rdi", "rax")
  a.call(asm, "__darwin_pthread_setspecific")
  a.test_r32_r32(asm, "eax", "eax")
  a.jcc(asm, "ne", "__darwin_startup_failed")
  a.sub_rsp_imm8(asm, 8)
  a.jmp(asm, "linux_program_entry")
  a.mark(asm, "__darwin_startup_failed")
  a.mov_r32_imm32(asm, "edi", 127)
  a.call(asm, "__darwin_exit")
  n.emit_u32(native, 0xD4200000)
  a.mark(asm, "linux_program_entry")
  state.asm = ac.sync(asm)
  return state
end function

function _emit_pthread_entry(state)
  asm = state.asm
  native = asm.native
  a.mark(asm, "__darwin_pthread_entry")
  n.stp_pre(native, 29, 30, 31, -16)
  n.mov_reg(native, 29, 31)
  n.sub_imm(native, 31, 31, 224)
  for reg = 19 to 28 n.str(native, reg, 31, (reg - 19) * 8) end for
  for reg = 8 to 15 _qmem(native, false, reg, 31, 96 + (reg - 8) * 16) end for
  n.mov_reg(native, 4, 31)
  n.mov_reg(native, 7, 0)
  a.call(asm, "linux_pthread_start")
  for reg = 8 to 15 _qmem(native, true, reg, 31, 96 + (reg - 8) * 16) end for
  for reg = 19 to 28 n.ldr(native, reg, 31, (reg - 19) * 8) end for
  n.add_imm(native, 31, 31, 224)
  n.ldp_post(native, 29, 30, 31, 16)
  n.ret(native)
  state.asm = ac.sync(asm)
  return state
end function

function emit_runtime(state)
  state = darwin_common.emit_runtime(state)
  state = external.emit_extern_thunks(state)
  // Preserve the private _gcvt shape while libc handles exponents/NaN/Inf.
  state.rdata = d.rdata_add_bytes(state.rdata, "darwin_float_format", bytes("%.15g") + bytes([0]))
  for each patch in d.data_get_patches(state.data)
    if patch.target == "linux__gcvt" then patch.target = "__darwin_gcvt" end if
  end for
  state = emit_c_bridge(state, "__darwin_snprintf_float", "snprintf", ["ptr", "u64", "cstr", "double"], "i32", 3)
  a.mark(state.asm, "__darwin_gcvt")
  a.push_reg(state.asm, "rdi")
  a.push_reg(state.asm, "rsi")
  a.push_reg(state.asm, "r12")
  a.mov_r64_r64(state.asm, "r12", "r8")
  a.mov_r64_r64(state.asm, "rdi", "r12")
  a.mov_r32_imm32(state.asm, "esi", 64)
  a.lea_r64_rip(state.asm, "rdx", "darwin_float_format")
  a.call(state.asm, "__darwin_snprintf_float")
  a.mov_r64_r64(state.asm, "rax", "r12")
  a.pop_reg(state.asm, "r12")
  a.pop_reg(state.asm, "rsi")
  a.pop_reg(state.asm, "rdi")
  a.ret(state.asm)
  specs = [
    ["read", ["i32", "ptr", "u64"], "i64", true],
    ["write", ["i32", "ptr", "u64"], "i64", true],
    ["poll", ["ptr", "u32", "i32"], "i32", true],
    ["mmap", ["ptr", "u64", "i32", "i32", "i32", "i64"], "ptr", true],
    ["mprotect", ["ptr", "u64", "i32"], "i32", true],
    ["munmap", ["ptr", "u64"], "i32", true],
    ["madvise", ["ptr", "u64", "i32"], "i32", true],
    ["sched_yield", [], "i32", true], ["pthread_self", [], "ptr", false],
    ["pthread_mach_thread_np", ["ptr"], "u32", false],
    ["clock_gettime", ["i32", "ptr"], "i32", true],
    ["exit", ["i32"], "void", false], ["signal", ["i32", "ptr"], "ptr", false],
    ["memset", ["ptr", "i32", "u64"], "ptr", false],
    ["pthread_create", ["ptr", "ptr", "ptr", "ptr"], "i32", false],
    ["pthread_join", ["ptr", "ptr"], "i32", false],
    ["dlopen", ["cstr", "i32"], "ptr", false], ["dlsym", ["ptr", "cstr"], "ptr", false],
    ["dlclose", ["ptr"], "i32", false], ["pthread_key_create", ["ptr", "ptr"], "i32", false],
    ["pthread_getspecific", ["u64"], "ptr", false], ["pthread_setspecific", ["u64", "ptr"], "i32", false],
    ["calloc", ["u64", "u64"], "ptr", false], ["free", ["ptr"], "void", false]]
  specs = specs + gcdriver.specs()
  for each spec in specs
    bridge_name = spec[0]
    if bridge_name == "write" then bridge_name = "write_once" end if
    state = emit_c_bridge(state, "__darwin_" + bridge_name, spec[0], spec[1], spec[2], -1, "", spec[3])
  end for
  state = output.emit_write_all(state)
  state = _emit_pthread_entry(state)
  state = gcdriver.emit_runtime(state)
  asm = state.asm
  native = asm.native
  for each sig in state.extern_sigs
    symbol_name = sig.symbol_name
    if symbol_name == "" then symbol_name = sig.name end if
    iat_name = darwinabi.iat_label(sig.dll, symbol_name, sig)
    suffix = s.substr(iat_name, 4, len(iat_name) - 4)
    bridge = "__darwin_extern_" + suffix
    if t.fastmap_has(native.label_map, bridge) then continue end if
    state = emit_c_bridge(state, bridge, "", sig.params, sig.ret_ty, sig.variadic_fixed, "elfiat_" + suffix, false, false, state.extern_abi_structs)
  end for
  a.mark(asm, "__darwin_syscall")
  services = [[0, "read"], [1, "write"], [7, "poll"], [9, "sys_mmap"], [10, "mprotect"], [11, "munmap"], [24, "sched_yield"], [28, "sys_discard"], [158, "sys_tls"], [186, "sys_tid"], [228, "sys_clock"], [231, "exit"], [60, "exit"]]
  for each service in services
    a.cmp_r32_imm32(asm, "eax", service[0])
    a.jcc(asm, "e", "__darwin_" + service[1])
  end for
  a.mov_r64_imm64(asm, "rax", -78)
  a.ret(asm)
  a.mark(asm, "__darwin_sys_mmap")
  a.push_reg(asm, "rcx")
  a.mov_r32_imm32(asm, "ecx", 0x1002)
  a.call(asm, "__darwin_mmap")
  a.pop_reg(asm, "rcx")
  a.ret(asm)
  a.mark(asm, "__darwin_sys_tls")
  n.mov_reg(native, 27, 6)
  a.push_reg(asm, "rdi")
  a.mov_rax_rip_qword(asm, "darwin_tls_key")
  a.mov_r64_r64(asm, "rdi", "rax")
  a.call(asm, "__darwin_pthread_setspecific")
  a.pop_reg(asm, "rdi")
  a.ret(asm)
  a.mark(asm, "__darwin_sys_tid")
  a.push_reg(asm, "rdi")
  a.call(asm, "__darwin_pthread_self")
  a.mov_r64_r64(asm, "rdi", "rax")
  a.call(asm, "__darwin_pthread_mach_thread_np")
  a.pop_reg(asm, "rdi")
  a.ret(asm)
  a.mark(asm, "__darwin_sys_clock")
  a.push_reg(asm, "rdi")
  a.mov_r32_imm32(asm, "edi", 6)
  a.call(asm, "__darwin_clock_gettime")
  a.pop_reg(asm, "rdi")
  a.ret(asm)
  a.mark(asm, "__darwin_sys_discard")
  a.push_reg(asm, "rsi")
  a.push_reg(asm, "rdx")
  a.mov_r64_r64(asm, "rdx", "rsi")
  a.mov_r32_imm32(asm, "esi", 0)
  a.call(asm, "__darwin_memset")
  a.pop_reg(asm, "rdx")
  a.pop_reg(asm, "rsi")
  a.jmp(asm, "__darwin_madvise")
  state.asm = ac.sync(asm)
  return state
end function

/// Resolve managed constants/data to a writable non-executable Mach-O segment.
function build_image(state)
  native = state.asm.native
  if native.error_message != "" then return error(1, native.error_message) end if
  rdata_size = state.rdata.used
  data_offset = _align(rdata_size, 16)
  bss_offset = _align(data_offset + state.data.used, 16)
  data = bytes(bss_offset + state.bss.size, 0)
  copyBytes(data, 0, state.rdata.data, 0, rdata_size)
  copyBytes(data, data_offset, state.data.data, 0, state.data.used)
  import_names = imports()
  layout = macho.plan_macho_arm64(native.size, 0, len(data), len(import_names))
  if typeof(layout) == "error" then return layout end if
  symbols = t.fastmap_new(native.label_count * 2 + 256)
  index = 0
  while index < native.label_count
    symbols = t.fastmap_set(symbols, native.label_names[index], layout.text_va + native.label_offsets[index])
    index = index + 1
  end while
  names = t.arr_chunk_new(256)
  values = t.arr_chunk_new(256)
  groups = [[d.rdata_get_labels(state.rdata), 0], [d.data_get_labels(state.data), data_offset], [state.bss.labels, bss_offset]]
  for each group in groups
    for each record in group[0]
      value = layout.data_va + group[1] + record.offset
      symbols = t.fastmap_set(symbols, record.name, value)
      names = t.arr_chunk_push(names, record.name)
      values = t.arr_chunk_push(values, value)
    end for
  end for
  index = 0
  while index < len(import_names)
    name = "__darwin_got_" + import_names[index]
    value = layout.got_va + index * 8
    symbols = t.fastmap_set(symbols, name, value)
    names = t.arr_chunk_push(names, name)
    values = t.arr_chunk_push(values, value)
    index = index + 1
  end while
  rebases = t.arr_chunk_new(256)
  patch_groups = [[0, d.rdata_get_patches(state.rdata)], [data_offset, d.data_get_patches(state.data)]]
  for each group in patch_groups
    for each patch in group[1]
      if patch.kind != "abs64" or t.fastmap_has(symbols, patch.target) == false then
        return error(1, "Unknown macOS data relocation: " + patch.target)
      end if
      offset = group[0] + patch.offset
      value = t.fastmap_get(symbols, patch.target, 0)
      copyBytes(data, offset, t.u64(value), 0, 8)
      rebases = t.arr_chunk_push(rebases, offset)
    end for
  end for
  text = a.finish_native(state.asm, layout.text_va, t.arr_chunk_finish(names), t.arr_chunk_finish(values))
  if typeof(text) == "error" then return text end if
  start_index = t.fastmap_get(native.label_map, "_start", -1)
  if start_index < 0 then return error(1, "Missing macOS entry point") end if
  debug_sections = []
  if state.asm.debug_enabled then debug_sections = debug_info.build(state.asm, layout.text_va) end if
  return macho.build_macho_arm64(text, bytes(0), data, native.label_offsets[start_index], import_names, [], t.arr_chunk_finish(rebases), debug_sections)
end function
