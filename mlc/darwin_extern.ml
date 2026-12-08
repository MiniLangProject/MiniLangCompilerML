/* Copyright 2026 Nils Kopal.
Licensed under the Apache License, Version 2.0.
https://www.apache.org/licenses/LICENSE-2.0 */
// Native MiniLang-to-Darwin extern thunks; all operations emit direct A64.
package mlc.darwin_extern
import mlc.asm as a
import mlc.tools as t
import mlc.darwin_abi as darwinabi
import std.string as s

/// Represents dynamic import.
struct DynamicImport
  /// Library associated with `DynamicImport`.
  library,
  /// Symbol name associated with `DynamicImport`.
  symbol_name,
  /// Slot offset associated with `DynamicImport`.
  slot_offset,
end struct

/// Represents dynamic imports result.
struct DynamicImportsResult
  /// State associated with `DynamicImportsResult`.
  state,
  /// Imports associated with `DynamicImportsResult`.
  imports,
end struct

/// Represents thunk destination.
struct ThunkDestination
  /// Kind associated with `ThunkDestination`.
  kind,
  /// Value associated with `ThunkDestination`.
  value,
end struct

/// Emit extern param type for the Linux x64 runtime.
/// @internal
function _extern_param_type(param)
  if typeof(param) == "struct" then
    if typeof(try(param.is_out)) == "bool" and param.is_out then return "pointer" end if
    value = "" + try(param.ty)
    if value == "" then value = "" + try(param.type) end if
    if value == "" then value = "" + try(param.abi_ty) end if
    return s.toLowerAscii(s.trim(value))
  end if
  return s.toLowerAscii(s.trim("" + param))
end function

/// Emit array has for the Linux x64 runtime.
/// @internal
function _array_has(values, wanted)
  if len(values) <= 0 then return false end if
  for i = 0 to len(values) - 1
    if values[i] == wanted then return true end if
  end for
  return false
end function

/// Marshal MiniLang arguments into the private source layout for Darwin C calls.
/// @internal
function emit_extern_thunks(state, eager = false)
  asm = state.asm
  win_regs = ["rcx", "rdx", "r8", "r9"]
  sysv_regs = ["rdi", "rsi", "rdx", "rcx", "r8", "r9"]
  sysv_xregs = ["xmm0", "xmm1", "xmm2", "xmm3", "xmm4", "xmm5", "xmm6", "xmm7"]
  emitted = []
  xs = state.extern_sigs
  if typeof(xs) != "array" or len(xs) <= 0 then return state end if

  for xi = 0 to len(xs) - 1
    sig = xs[xi]
    if typeof(sig) != "struct" then continue end if
    library = "" + try(sig.dll)
    sym = "" + try(sig.symbol_name)
    if sym == "" then sym = "" + try(sig.name) end if
    if library == "" or sym == "" then continue end if
    iat_label = darwinabi.iat_label(library, sym, sig)
    thunk_label = "linux_extern_thunk_" + s.substr(iat_label, 4, len(iat_label) - 4)
    if _array_has(emitted, thunk_label) then continue end if
    emitted = emitted + [thunk_label]
    loader_label = "elfiat_" + s.substr(iat_label, 4, len(iat_label) - 4)
    suffix = s.substr(iat_label, 4, len(iat_label) - 4)
    library_label = "linux_extern_library_" + suffix
    symbol_label = "linux_extern_symbol_" + suffix
    params = try(sig.params)
    if typeof(params) != "array" then params = [] end if

    int_index = 0
    xmm_index = 0
    destinations = []
    stack_count = 0
    if len(params) > 0 then
      for i = 0 to len(params) - 1
        is_double = _extern_param_type(params[i]) == "double" or _extern_param_type(params[i]) == "f32"
        if is_double and xmm_index < len(sysv_xregs) then
          destinations = destinations + [ThunkDestination("xmm", sysv_xregs[xmm_index])]
          xmm_index = xmm_index + 1
        else if is_double == false and int_index < len(sysv_regs) then
          destinations = destinations + [ThunkDestination("reg", sysv_regs[int_index])]
          int_index = int_index + 1
        else
          destinations = destinations + [ThunkDestination("stack", stack_count)]
          stack_count = stack_count + 1
        end if
      end for
    end if

    native_base = stack_count * 8
    xmm_save_base = native_base + len(params) * 8
    loader_handle_offset = xmm_save_base + 10 * 16
    aggregate_return = typeof(darwinabi.aggregate_layout(sig.ret_ty, state.extern_abi_structs)) == "struct"
    result_pointer_offset = loader_handle_offset + 8
    frame_min = result_pointer_offset
    if aggregate_return then frame_min = frame_min + 8 end if
    frame = frame_min
    while frame % 16 != 8 frame = frame + 1 end while

    asm = a.mark(asm, thunk_label)
    asm = a.push_reg(asm, "rdi")
    asm = a.push_reg(asm, "rsi")
    if frame <= 0x7F then
      asm = a.sub_rsp_imm8(asm, frame)
    else
      asm = a.sub_rsp_imm32(asm, frame)
    end if

    if aggregate_return then a.mov_membase_disp_r64(asm, "rsp", result_pointer_offset, "r10") end if

    if len(params) > 0 then
      for i = 0 to len(params) - 1
        destination = native_base + i * 8
        if i < 4 then
          if _extern_param_type(params[i]) == "double" or _extern_param_type(params[i]) == "f32" then
            asm = a.movsd_membase_disp_xmm(asm, "rsp", destination, "xmm" + i)
          else
            asm = a.mov_membase_disp_r64(asm, "rsp", destination, win_regs[i])
          end if
        else
          original_stack = frame + 0x38 + (i - 4) * 8
          asm = a.mov_r64_membase_disp(asm, "rax", "rsp", original_stack)
          asm = a.mov_membase_disp_r64(asm, "rsp", destination, "rax")
        end if
      end for
    end if

    for i = 6 to 15
      asm = a.movdqu_membase_disp_xmm(asm, "rsp", xmm_save_base + (i - 6) * 16, "xmm" + i)
    end for

    resolve_retry_label = thunk_label + "_resolve_retry"
    resolve_claim_label = thunk_label + "_resolve_claim"
    resolve_wait_label = thunk_label + "_resolve_wait"
    resolve_symbol_failed_label = thunk_label + "_resolve_symbol_failed"
    resolve_publish_failed_label = thunk_label + "_resolve_publish_failed"
    resolved_label = thunk_label + "_resolved"
    resolve_failed_label = thunk_label + "_resolve_failed"
    epilogue_label = thunk_label + "_epilogue"
    if eager == false then
      // Resolve through the declared library's handle. ELF symbol relocations
      // alone use one process-global namespace and cannot distinguish duplicate
      // symbol names from different shared libraries. The shared slot uses
      // 0=unresolved, 1=resolving, 2=failed and any other value as the pointer;
      // one atomic owner performs libdl work while concurrent callers wait.
      asm = a.mark(asm, resolve_retry_label)
      asm = a.mov_rax_rip_qword(asm, loader_label)
      asm = a.test_r64_r64(asm, "rax", "rax")
      asm = a.jcc(asm, "e", resolve_claim_label)
      asm = a.cmp_r64_imm(asm, "rax", 1)
      asm = a.jcc(asm, "e", resolve_wait_label)
      asm = a.cmp_r64_imm(asm, "rax", 2)
      asm = a.jcc(asm, "e", resolve_failed_label)
      asm = a.jmp(asm, resolved_label)
      asm = a.mark(asm, resolve_wait_label)
      asm = a.emit(asm, bytes([0xF3, 0x90]))
      asm = a.jmp(asm, resolve_retry_label)
      asm = a.mark(asm, resolve_claim_label)
      asm = a.lea_r11_rip(asm, loader_label)
      asm = a.mov_r32_imm32(asm, "edx", 1)
      asm = a.lock_cmpxchg_membase_disp_r64(asm, "r11", 0, "rdx")
      asm = a.jcc(asm, "ne", resolve_retry_label)
      asm = a.lea_rax_rip(asm, library_label)
      asm = a.mov_r64_r64(asm, "rdi", "rax")
      asm = a.mov_r32_imm32(asm, "esi", 2)
      asm = a.call_rip_qword(asm, "elfiat_runtime_dlopen")
      asm = a.test_r64_r64(asm, "rax", "rax")
      asm = a.jcc(asm, "e", resolve_publish_failed_label)
      asm = a.mov_membase_disp_r64(asm, "rsp", loader_handle_offset, "rax")
      asm = a.mov_r64_r64(asm, "rdi", "rax")
      asm = a.lea_rax_rip(asm, symbol_label)
      asm = a.mov_r64_r64(asm, "rsi", "rax")
      asm = a.call_rip_qword(asm, "elfiat_runtime_dlsym")
      asm = a.test_r64_r64(asm, "rax", "rax")
      asm = a.jcc(asm, "e", resolve_symbol_failed_label)
      asm = a.mov_rip_qword_rax(asm, loader_label)
      asm = a.mark(asm, resolved_label)

    end if

    if len(destinations) > 0 then
      for i = 0 to len(destinations) - 1
        item = destinations[i]
        source = native_base + i * 8
        if item.kind == "xmm" then
          asm = a.movsd_xmm_membase_disp(asm, "" + item.value, "rsp", source)
        else if item.kind == "reg" then
          asm = a.mov_r64_membase_disp(asm, "" + item.value, "rsp", source)
        else
          asm = a.mov_r64_membase_disp(asm, "rax", "rsp", source)
          asm = a.mov_membase_disp_r64(asm, "rsp", item.value * 8, "rax")
        end if
      end for
    end if
    asm = a.mov_r32_imm32(asm, "eax", xmm_index)
    // The target bridge marshals the private source layout into Apple C ABI.
    if aggregate_return then a.mov_r64_membase_disp(asm, "r10", "rsp", result_pointer_offset) end if
    asm = a.call(asm, "__darwin_extern_" + suffix)
    // Carry resolution failure to the caller in CF while retaining the native
    // result in RAX/XMM0. The common epilogue performs the flag-setting shift.
    asm = a.mov_r32_imm32(asm, "r11d", 0)
    if eager == false then
      asm = a.jmp(asm, epilogue_label)
      asm = a.mark(asm, resolve_symbol_failed_label)
      asm = a.mov_r64_membase_disp(asm, "rdi", "rsp", loader_handle_offset)
      asm = a.call_rip_qword(asm, "elfiat_runtime_dlclose")
      asm = a.mark(asm, resolve_publish_failed_label)
      asm = a.mov_r32_imm32(asm, "eax", 2)
      asm = a.mov_rip_qword_rax(asm, loader_label)
      asm = a.jmp(asm, resolve_failed_label)
      asm = a.mark(asm, resolve_failed_label)
      asm = a.mov_r32_imm32(asm, "r11d", 1)
      asm = a.mark(asm, epilogue_label)

    end if

    for i = 6 to 15
      asm = a.movdqu_xmm_membase_disp(asm, "xmm" + i, "rsp", xmm_save_base + (i - 6) * 16)
    end for
    if frame <= 0x7F then
      asm = a.add_rsp_imm8(asm, frame)
    else
      asm = a.add_rsp_imm32(asm, frame)
    end if
    asm = a.pop_reg(asm, "rsi")
    asm = a.pop_reg(asm, "rdi")
    asm = a.shr_r32_imm8(asm, "r11d", 1)
    asm = a.ret(asm)

  end for
  state.asm = asm
  return state
end function
