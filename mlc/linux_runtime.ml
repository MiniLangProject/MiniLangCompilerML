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

// Linux-x64 startup and syscall-backed native runtime thunks.
//! Provides the mlc linux_runtime package.

package mlc.linux_runtime
import mlc.asm as a
import mlc.sysv_runtime as sysv
import mlc.darwin_abi as darwinabi
import mlc.data as d
import mlc.tools as t
import std.string as s

/// Represents runtime label.
struct RuntimeLabel
  /// Name associated with `RuntimeLabel`.
  name,
  /// Offset associated with `RuntimeLabel`.
  offset,
end struct

/// Stable boundaries inside the checked-in syscall blob. The legacy thread implementation is excluded as one named range and replaced below; keeping these values together prevents unrelated slice/relocation magic numbers.
const RUNTIME_EXIT_SYSCALL_OFFSET = 113
/// Track runtime legacy thread start.
const RUNTIME_LEGACY_THREAD_START = 526
/// Track runtime legacy thread end.
const RUNTIME_LEGACY_THREAD_END = 1390
/// Track runtime pthread create patch.
const RUNTIME_PTHREAD_CREATE_PATCH = 720
/// Track runtime pthread wait patch.
const RUNTIME_PTHREAD_WAIT_PATCH = 1189
/// Track runtime pthread close patch.
const RUNTIME_PTHREAD_CLOSE_PATCH = 1470
/// Track runtime snprintf patch.
const RUNTIME_SNPRINTF_PATCH = 1720

/// Emit extern dll base for the Linux x64 runtime.
/// @internal
function _extern_dll_base(dll)
  return t.extern_library_label_token(dll)
end function

/// Allocate writable slots that the Linux dynamic loader fills for externs.
/// @param state Value supplied for `state`.
function prepare_dynamic_imports(state)
  imports = []
  // Runtime-created workers must go through pthreads so every worker owns the
  // libc TLS needed by malloc, recursive mutexes, OpenSSL and other providers.
  runtime_libraries = ["libpthread.so.0", "libpthread.so.0", "libdl.so.2", "libdl.so.2", "libdl.so.2", "libc.so.6"]
  runtime_symbols = ["pthread_create", "pthread_join", "dlopen", "dlsym", "dlclose", "snprintf"]
  runtime_labels = ["elfiat_runtime_pthread_create", "elfiat_runtime_pthread_join", "elfiat_runtime_dlopen", "elfiat_runtime_dlsym", "elfiat_runtime_dlclose", "elfiat_runtime_snprintf"]
  if state.library_mode then
    // Foreign libraries can hide this worker's GS; identify its own context.
    runtime_libraries = runtime_libraries + ["libpthread.so.0"]
    runtime_symbols = runtime_symbols + ["pthread_self"]
    runtime_labels = runtime_labels + ["elfiat_runtime_pthread_self"]
  end if
  for i = 0 to len(runtime_symbols) - 1
    loader_label = runtime_labels[i]
    if d.data_has_label(state.data, loader_label) == false then
      state.data = d.data_pad_align(state.data, 8)
      state.data = d.data_add_u64(state.data, loader_label, 0)
    end if
    rec = d.data_label_record(state.data, loader_label)
    imports = imports + [sysv.DynamicImport(runtime_libraries[i], runtime_symbols[i], rec.offset)]
  end for
  for each item in state.native_dynamic_imports
    loader_label = item[2]
    if d.data_has_label(state.data, loader_label) == false then
      state.data = d.data_pad_align(state.data, 8)
      state.data = d.data_add_u64(state.data, loader_label, 0)
    end if
    rec = d.data_label_record(state.data, loader_label)
    imports = imports + [sysv.DynamicImport(item[0], item[1], rec.offset)]
  end for
  xs = state.extern_sigs
  if typeof(xs) != "array" or len(xs) <= 0 then return sysv.DynamicImportsResult(state, imports) end if
  for i = 0 to len(xs) - 1
    sig = xs[i]
    if typeof(sig) != "struct" then continue end if
    library = "" + try(sig.dll)
    sym = "" + try(sig.symbol_name)
    if sym == "" then sym = "" + try(sig.name) end if
    if library == "" or sym == "" then continue end if
    label = "iat_" + _extern_dll_base(library) + "_" + sym
    if state.target == "macos-arm64" then label = darwinabi.iat_label(library, sym, sig) end if
    if d.data_has_label(state.data, label) == false then
      state.data = d.data_pad_align(state.data, 8)
      patch_offset = state.data.used
      state.data = d.data_add_u64(state.data, label, 0)
      state.data = d.data_add_abs64_patch(state.data, patch_offset, "linux_extern_thunk_" + s.substr(label, 4, len(label) - 4))
    end if
    loader_label = "elfiat_" + s.substr(label, 4, len(label) - 4)
    if d.data_has_label(state.data, loader_label) == false then
      state.data = d.data_pad_align(state.data, 8)
      state.data = d.data_add_u64(state.data, loader_label, 0)
    end if
    suffix = s.substr(label, 4, len(label) - 4)
    library_label = "linux_extern_library_" + suffix
    symbol_label = "linux_extern_symbol_" + suffix
    if d.rdata_has_label(state.rdata, library_label) == false then
      state.rdata = d.rdata_add_bytes(state.rdata, library_label, bytes(library + "\0"))
    end if
    if d.rdata_has_label(state.rdata, symbol_label) == false then
      state.rdata = d.rdata_add_bytes(state.rdata, symbol_label, bytes(sym + "\0"))
    end if
  end for
  return sysv.DynamicImportsResult(state, imports)
end function

/// Emit emit startup for the Linux x64 runtime.
/// @param state Value supplied for `state`.
function emit_startup(state)
  if d.data_has_label(state.data, "linux_sigpipe_action") == false then
    // Linux kernel_sigaction: handler=SIG_IGN, flags/restorer/mask=0.
    state.data = d.data_add_bytes(state.data, "linux_sigpipe_action", fromHex("0100000000000000000000000000000000000000000000000000000000000000"))
  end if
  state.asm = a.mark(state.asm, "_start")
  state.asm = a.mov_r64_membase_disp(state.asm, "rax", "rsp", 0)
  state.asm = a.mov_rip_dword_eax(state.asm, "ml_argc")
  state.asm = a.lea_r64_membase_disp(state.asm, "rax", "rsp", 8)
  state.asm = a.mov_rip_qword_rax(state.asm, "ml_argvw")
  state.asm = a.mov_r64_r64(state.asm, "r11", "rsp")
  state.asm = a.mov_rip_qword_r11(state.asm, "linux_initial_rsp")
  // Convert peer-closed socket writes into EPIPE instead of terminating the
  // process with SIGPIPE. This covers both std.net and native TLS providers.
  state.asm = a.mov_r32_imm32(state.asm, "edi", 13)
  state.asm = a.lea_rax_rip(state.asm, "linux_sigpipe_action")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "rax")
  state.asm = a.xor_r32_r32(state.asm, "edx", "edx")
  state.asm = a.mov_r32_imm32(state.asm, "r10d", 8)
  state.asm = a.mov_r32_imm32(state.asm, "eax", 13)
  state.asm = a.emit(state.asm, bytes([0x0F, 0x05]))
  state.asm = a.mov_r32_imm32(state.asm, "edi", 0x1001)
  state.asm = a.lea_rax_rip(state.asm, "linux_gs_area")
  state.asm = a.mov_r64_r64(state.asm, "rsi", "rax")
  state.asm = a.mov_r32_imm32(state.asm, "eax", 158)
  state.asm = a.emit(state.asm, bytes([0x0F, 0x05]))
  state.asm = a.test_r64_r64(state.asm, "rax", "rax")
  state.asm = a.jcc(state.asm, "e", "linux_gs_ready")
  state.asm = a.mov_r32_imm32(state.asm, "eax", 60)
  state.asm = a.mov_r32_imm32(state.asm, "edi", 127)
  state.asm = a.emit(state.asm, bytes([0x0F, 0x05, 0x0F, 0x0B]))
  state.asm = a.mark(state.asm, "linux_gs_ready")
  state.asm = a.sub_rsp_imm8(state.asm, 8)
  state.asm = a.jmp(state.asm, "linux_program_entry")
  state.asm = a.mark(state.asm, "linux_program_entry")
  return state
end function

/// Emit runtime labels for the Linux x64 runtime.
/// @internal
function _runtime_labels()
  return [
    RuntimeLabel("linux_GetStdHandle", 0), RuntimeLabel("linux_std_in", 20), RuntimeLabel("linux_std_out", 23),
    RuntimeLabel("linux_WriteFile", 29), RuntimeLabel("linux_write_fail", 66), RuntimeLabel("linux_write_done", 68),
    RuntimeLabel("linux_ReadFile", 71), RuntimeLabel("linux_read_fail", 105), RuntimeLabel("linux_read_done", 107),
    RuntimeLabel("linux_ExitProcess", 110), RuntimeLabel("linux_VirtualAlloc", 121), RuntimeLabel("linux_valloc_res_prot", 181),
    RuntimeLabel("linux_valloc_commit", 225), RuntimeLabel("linux_valloc_fail", 259), RuntimeLabel("linux_valloc_reset", 262),
    RuntimeLabel("linux_valloc_reset_done", 290), RuntimeLabel("linux_VirtualFree", 301), RuntimeLabel("linux_vfree_done", 335),
    RuntimeLabel("linux_Sleep", 347), RuntimeLabel("linux_sleep_poll", 366), RuntimeLabel("linux_sleep_done", 379),
    RuntimeLabel("linux_InitializeCriticalSection", 382), RuntimeLabel("linux_EnterCriticalSection", 389), RuntimeLabel("linux_cs_lock_loop", 422),
    RuntimeLabel("linux_cs_lock_done", 451), RuntimeLabel("linux_LeaveCriticalSection", 464), RuntimeLabel("linux_cs_leave_release", 502),
    RuntimeLabel("linux_cs_leave_done", 525), RuntimeLabel("linux_CreateThread", 526), RuntimeLabel("linux_pthread_start", 837),
    RuntimeLabel("linux_thread_create_cleanup", 897), RuntimeLabel("linux_thread_create_fail", 912), RuntimeLabel("linux_WaitForSingleObject", 1006),
    RuntimeLabel("linux_thread_wait_loop", 1100), RuntimeLabel("linux_thread_wait_join", 1143), RuntimeLabel("linux_thread_wait_join_claim", 1143),
    RuntimeLabel("linux_thread_wait_join_owned", 1215), RuntimeLabel("linux_thread_wait_join_release", 1227), RuntimeLabel("linux_thread_wait_ok", 1241),
    RuntimeLabel("linux_thread_wait_failed", 1248), RuntimeLabel("linux_thread_wait_timeout", 1255), RuntimeLabel("linux_thread_wait_done", 1260),
    RuntimeLabel("linux_CloseHandle", 1349), RuntimeLabel("linux_thread_close_unmap", 1482), RuntimeLabel("linux_thread_close_fail", 1513),
    RuntimeLabel("linux_thread_close_done", 1515), RuntimeLabel("linux_fmod", 1600), RuntimeLabel("linux__gcvt", 1623),
    RuntimeLabel("linux_gcvt_find_e", 1736), RuntimeLabel("linux_gcvt_exp_found", 1761), RuntimeLabel("linux_gcvt_exp_plus", 1804),
    RuntimeLabel("linux_gcvt_exp_digits", 1812), RuntimeLabel("linux_gcvt_exp_done", 1838), RuntimeLabel("linux_gcvt_exp_nonnegative", 1845),
    RuntimeLabel("linux_gcvt_digits_start", 1866), RuntimeLabel("linux_gcvt_digits_copy", 1888), RuntimeLabel("linux_gcvt_round17", 1927),
    RuntimeLabel("linux_gcvt_round17_zero", 1961), RuntimeLabel("linux_gcvt_round17_digit", 1981), RuntimeLabel("linux_gcvt_round17_done", 1987),
    RuntimeLabel("linux_gcvt_round", 2009), RuntimeLabel("linux_gcvt_round_zero", 2043), RuntimeLabel("linux_gcvt_round_digit", 2063),
    RuntimeLabel("linux_gcvt_round_done", 2069), RuntimeLabel("linux_gcvt_sign_done", 2087), RuntimeLabel("linux_gcvt_fixed_int", 2143),
    RuntimeLabel("linux_gcvt_fixed_zero", 2177), RuntimeLabel("linux_gcvt_fixed_int_done", 2183), RuntimeLabel("linux_gcvt_fixed_frac", 2217),
    RuntimeLabel("linux_gcvt_fixed_pad", 2233), RuntimeLabel("linux_gcvt_fixed_pad_loop", 2251), RuntimeLabel("linux_gcvt_fixed_trim", 2262),
    RuntimeLabel("linux_gcvt_fixed_trim_loop", 2268), RuntimeLabel("linux_gcvt_fixed_trim_done", 2286), RuntimeLabel("linux_gcvt_exponential", 2297),
    RuntimeLabel("linux_gcvt_exp_trim", 2302), RuntimeLabel("linux_gcvt_exp_trim_done", 2323), RuntimeLabel("linux_gcvt_exp_copy", 2353),
    RuntimeLabel("linux_gcvt_exp_digits_done", 2369), RuntimeLabel("linux_gcvt_exp_signed", 2404), RuntimeLabel("linux_gcvt_exp_sign_done", 2410),
    RuntimeLabel("linux_gcvt_special", 2465), RuntimeLabel("linux_gcvt_not_inf", 2500), RuntimeLabel("linux_gcvt_indefinite", 2568),
    RuntimeLabel("linux_gcvt_special_copy", 2589), RuntimeLabel("linux_gcvt_special_store", 2608), RuntimeLabel("linux_gcvt_done", 2613),
    RuntimeLabel("linux_gcvt_return", 2616), RuntimeLabel("linux_SetConsoleOutputCP", 2635), RuntimeLabel("linux_FreeConsole", 2641),
    RuntimeLabel("linux_LocalFree", 2647), RuntimeLabel("linux_GetCommandLineW", 2653), RuntimeLabel("linux_CommandLineToArgvW", 2656),
    RuntimeLabel("linux_WriteConsoleW", 2659), RuntimeLabel("linux_MultiByteToWideChar", 2662), RuntimeLabel("linux_WideCharToMultiByte", 2665)
  ]
end function

/// Emit runtime blob raw for the Linux x64 runtime.
/// @internal
function _runtime_blob_raw()
  // Stable base blob for the syscall helpers surrounding the thread runtime.
  // emit_runtime replaces its legacy raw-clone thread range with the pthread
  // implementation below. Sleep(0) and contended runtime-monitor acquisition
  // use sched_yield so a collector cannot starve the mutator whose safepoint or
  // monitor release it is awaiting.
  return fromHex("83f9f60f840b00000083f9f57409b802000000c333c0c3b801000000c35756488bf9488bf2418bd0b8010000000f054885c00f880a000000418901b801000000eb0233c05e5fc35756488bf9488bf2418bd033c00f054885c00f880a000000418901b801000000eb0233c05e5fc38bf9b83c0000000f050f0b49f7c0000008000f85800000004585c0418bc025002000000f844a0000005756488bf9488bf2418bc02500100000ba0000000085c07405ba0300000041ba2200000049c7c0ffffffff4533c9b8090000000f054c8bd85e5f498bc3483d01f0ffff0f8323000000c35756488bf9488bf2ba03000000b80a0000000f054c8bd85e5f4d85db7504488bc1c333c0c35756488bf9488bf2ba04000000b81c0000000f054885c07503488bc75e5f483d01f0ffff73d7c35756488bf9488bf2ba04000000b81c0000000f054885c0750933d2b80a0000000f055e5f4885c00f94c00fb6c0c3575685c90f8509000000b8180000000f05eb0d33ff33f68bd1b8070000000f055e5fc3c70100000000c34c8bd1b8ba0000000f05448bc8418b4204413bc1750b418b4208ffc041894208c333c0ba01000000f0410fb1120f840b000000f390b8180000000f05ebe345894a0441c7420801000000c34c8bd1b8ba0000000f05418b52043bd00f8527000000418b520883fa017e07ffca41895208c341c742080000000041c742040000000041c70200000000c3415441554156415757564d8be84d8bf14c8b7c246033ffbe00001000ba0300000041ba2200000049c7c0ffffffff4533c9b8090000000f054881f801f0ffff0f83800000004c8be0498db42400001000bf000f3501498bd44d8bd44533c0b8380000000f054885c00f841d0000004885c00f883f0000004189074d8bdc5e5f415f415e415d415c498bc3c3498d442440488bf0bf01100000b89e0000000f054883ec20498bce498bc5ffd0b83c00000033ff0f050f0b498bfcbe00001000b80b0000000f055e5f415f415e415d415c33c0c3415441554c8be1448bea418b042485c00f841e0000004585ed0f841c000000b901000000e847feffff4183fdff74db41ffcdebd633c0e905000000b802010000415d415cc35756488bf9be00001000b80b0000000f055e5f4833c04885c0b801000000c34154415541564881eca0000000f30f7f3424f30f7f7c2410f3440f7f442420f3440f7f4c2430f3440f7f542440f3440f7f5c2450f3440f7f642460f3440f7f6c2470f3440f7fb42480000000f3440f7fbc24900000004c8be1448bea418b44240885c00f841e0000004585ed0f8450000000b901000000e8e5fcffff4183fdff74da41ffcdebd5418b44242085c00f851d000000498b3c2433f6ff150000000085c00f851000000041c74424200100000033c0e90f000000b8ffffffffe905000000b802010000f30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4a0000000415e415d415cc3415457564881eca0000000f30f7f3424f30f7f7c2410f3440f7f442420f3440f7f4c2430f3440f7f542440f3440f7f4c2430f3440f7f542440f3440f7f5c2450f3440f7f642460f3440f7f6c2470f3440f7fb42480000000f3440f7fbc24900000004c8be1418b44240885c00f8543000000418b44242085c00f8514000000498b3c2433f6ff150000000085c00f8522000000498bfcbe00100000b80b0000000f054885c00f850a000000b801000000e90200000033c0f30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4a00000005e5f415cc3f20f10d0f20f5ed1660f3a0bd203f20f59d1f20f5cc2c353415441554156415756574883ec404d8be0448beaf20f11042466480f7ec0488bd848d1e348d1eb4c8bd349c1ea344981faff0700000f840e030000b8252e2a654889442428498bcd4883c105498bfcbe40000000488d542428b801000000ff1500000000498bf483f8400f836d0300000fb60683f8650f840d00000085c00f845903000048ffc6ebe74c8bfe4d2bfd4983ef0548ffc64533f633db0fb60683f82d0f850d000000bb0100000048ffc6e90800000083f82b750348ffc60fb60685c00f840f0000004d6bf60a83e8304c03f048ffc6ebe685db740349f7de49ffc64533c04d8bd4410fb60283f82d750349ffc24d8bdf4c8d7c2410418a024188074d8bd3bb10000000418a024188470149ffc249ffc7ffcb75ef4983ef10410fb60283f8350f8c41000000bb100000004d8d1c1f410fb60383f8390f852500000041c60330ffcb79e741c60731bb010000004d8d1c1f41c60330ffc383fb117cf149ffc0eb0683c0014188034d8d5f0f410fb60383f8350f8c41000000bb0e0000004d8d1c1f410fb60383f8390f852500000041c60330ffcb79e741c60731bb010000004d8d1c1f41c60330ffc383fb0f7cf149ffc0eb0683c001418803498bf4488b04244885c07906c6062d48ffc64d85f60f88c90000004d3bf50f8fc0000000498bdd492bde4d8bd64d03d04d85d20f84330000004d8bdf498bfa4883ff0f7e05bf0f000000418a03880649ffc348ffc648ffcf75f04983fa0f0f8e0e000000c6063048ffc6eb06c6063048ffc64885db0f84a5010000c6062e48ffc64f8d1c17498bfd492bfa4885ff0f8410000000418a03880649ffc348ffc648ffcf75f0488bfb4903fa492bfd4885ff0f840b000000c6063048ffc648ffcf75f54c8bde49ffcb410fb60383f8300f850500000049ffcbebee49ffc3498bf3e93c010000bb0e0000004d8d1c1f410fb60383f8300f8504000000ffcb79eb418a07880648ffc6c6062e48ffc6488bfb4885ff0f84140000004d8d5f01418a03880649ffc348ffc648ffcf75f04d8bd64d03d049ffcac6066548ffc64d85d20f890b000000c6062d48ffc649f7daeb06c6062b48ffc6498bc24899bb6400000048f7f383c030880648ffc6488bc24899bb0a00000048f7f383c030880648ffc680c230881648ffc6e9940000004c8bdb49c1e30c49c1eb0c4d85db0f850f00000048ba312e23494e460000e95900000066490f7ec248b8000000000000f8ff4c3bd00f842c00000048ba312e23534e414e00498bc348c1e83348a9010000000f842400000048ba312e23514e414e00e91500000048ba2d312e23494e4400498bf4488916e91b000000498bf466490f7ec24d85d27906c6062d48ffc6488916eb03c60600498bc44883c4405f5e415f415e415d415c5bc3b801000000c3b801000000c3b801000000c333c0c333c0c333c0c333c0c333c0c3")
end function

/// Split the stable non-thread helpers around the complete superseded native thread range. emit_runtime inserts the canonical pthread block between them.
/// @internal
function _runtime_non_thread_parts()
  raw = _runtime_blob_raw()
  prefix = slice(raw, 0, RUNTIME_LEGACY_THREAD_START)
  suffix = slice(raw, RUNTIME_LEGACY_THREAD_END, len(raw) - RUNTIME_LEGACY_THREAD_END)
  return [prefix, suffix]
end function

/// Generated pthread-backed replacement for the legacy CreateThread through CloseHandle portion of _runtime_blob. Internal branches are pre-resolved; the three dynamic pthread calls are registered as RIP patches by emit_runtime.
/// @internal
function _pthread_runtime_blob()
  return fromHex("53415441554156415757564881eca0000000f30f7f3424f30f7f7c2410f3440f7f442420f3440f7f4c2430f3440f7f542440f3440f7f5c2450f3440f7f642460f3440f7f6c2470f3440f7fb42480000000f3440f7fbc24900000004d8be84d8bf14c8bbc240801000033ffbe00100000ba0300000041ba2200000049c7c0ffffffff4533c9b8090000000f05483d01f0ffff0f83ea0000004c8be041c7442408010000004d896c24104d89742418498bfc33f6488d057d000000488bd0498bccff150000000085c00f85a5000000498b04244189074d8bdcf30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4a00000005e5f415f415e415d415c5b498bc3c341544883ec204c8be7498d442440488bf0bf01100000b89e0000000f05498b4c2418498b442410ffd041c7442408000000004833c04883c420415cc3498bfcbe00100000b80b0000000f05f30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4a00000005e5f415f415e415d415c5b33c0c357564154415541564881eca0000000f30f7f3424f30f7f7c2410f3440f7f442420f3440f7f4c2430f3440f7f542440f3440f7f5c2450f3440f7f642460f3440f7f6c2470f3440f7fb42480000000f3440f7fbc24900000004c8be1448bea418b44240885c00f841e0000004585ed0f8485000000b901000000e8effcffff4183fdff74da41ffcdebd5418b44242083f8020f845400000085c00f853200000033c0ba01000000f0410fb154242075da498b3c2433f6ff150000000085c00f851a00000041c744242002000000e91a000000b901000000e892fcffffebac41c744242000000000e90700000033c0e90c000000b8ffffffffeb05b802010000f30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4a0000000415e415d415c5e5fc3415457564881eca0000000f30f7f3424f30f7f7c2410f3440f7f442420f3440f7f4c2430f3440f7f542440f3440f7f5c2450f3440f7f642460f3440f7f6c2470f3440f7fb42480000000f3440f7fbc24900000004c8be1418b44240885c00f8540000000418b44242085c00f8514000000498b3c2433f6ff150000000085c00f851f000000498bfcbe00100000b80b0000000f054885c00f8507000000b801000000eb0233c0f30f6f3424f30f6f7c2410f3440f6f442420f3440f6f4c2430f3440f6f542440f3440f6f5c2450f3440f6f642460f3440f6f6c2470f3440f6fb42480000000f3440f6fbc24900000004881c4a00000005e5f415cc3")
end function


/// Emit emit runtime for the Linux x64 runtime.
/// @param state Value supplied for `state`.
function emit_runtime(state)
  names = ["GetStdHandle", "ReadFile", "WriteFile", "WriteConsoleW", "MultiByteToWideChar", "SetConsoleOutputCP", "FreeConsole", "ExitProcess", "VirtualAlloc", "VirtualFree", "GetCommandLineW", "LocalFree", "WideCharToMultiByte", "CreateThread", "WaitForSingleObject", "CloseHandle", "Sleep", "InitializeCriticalSection", "EnterCriticalSection", "LeaveCriticalSection", "_gcvt", "fmod", "CommandLineToArgvW"]
  for i = 0 to len(names) - 1
    slot = "iat_" + names[i]
    if d.data_has_label(state.data, slot) then continue end if
    state.data = d.data_pad_align(state.data, 8)
    off = state.data.used
    state.data = d.data_add_u64(state.data, slot, 0)
    state.data = d.data_add_abs64_patch(state.data, off, "linux_" + names[i])
  end for
  prepared = prepare_dynamic_imports(state)
  state = prepared.state

  runtime_parts = _runtime_non_thread_parts()
  prefix = runtime_parts[0]
  suffix = runtime_parts[1]
  // Patch ExitProcess from exit(60) to exit_group(231), then insert the one
  // pthread implementation between the named non-thread portions.
  blob = slice(prefix, 0, RUNTIME_EXIT_SYSCALL_OFFSET) + fromHex("e7000000")
  blob = blob + slice(prefix, RUNTIME_EXIT_SYSCALL_OFFSET + 4, len(prefix) - RUNTIME_EXIT_SYSCALL_OFFSET - 4)
  blob = blob + _pthread_runtime_blob() + suffix
  labels = _runtime_labels()
  blob_base = a.pos(state.asm)
  cursor = 0
  for i = 0 to len(labels) - 1
    item = labels[i]
    if item.offset > cursor then
      state.asm = a.emit(state.asm, slice(blob, cursor, item.offset - cursor))
    end if
    state.asm = a.mark(state.asm, item.name)
    cursor = item.offset
  end for
  if cursor < len(blob) then state.asm = a.emit(state.asm, slice(blob, cursor, len(blob) - cursor)) end if
  // These RIP-relative slots are resolved after the ELF data layout is known.
  state.asm = a.add_patch(state.asm, blob_base + RUNTIME_PTHREAD_CREATE_PATCH, "elfiat_runtime_pthread_create", "rip32")
  state.asm = a.add_patch(state.asm, blob_base + RUNTIME_PTHREAD_WAIT_PATCH, "elfiat_runtime_pthread_join", "rip32")
  state.asm = a.add_patch(state.asm, blob_base + RUNTIME_PTHREAD_CLOSE_PATCH, "elfiat_runtime_pthread_join", "rip32")
  state.asm = a.add_patch(state.asm, blob_base + RUNTIME_SNPRINTF_PATCH, "elfiat_runtime_snprintf", "rip32")
  state = sysv.emit_extern_thunks(state, false)
  return state
end function
