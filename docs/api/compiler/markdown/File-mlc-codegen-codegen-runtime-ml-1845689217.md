# `mlc/codegen/codegen_runtime.ml`

[Home](README.md) · [Files](Files.md)

Provides the mlc codegen codegen_runtime package.

Package: [`mlc.codegen.codegen_runtime`](Package-mlc-codegen-codegen-runtime-776404906.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_concurrent_gc.ml` as `cgc` → [mlc/codegen/codegen_concurrent_gc.ml](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- `mlc/codegen/codegen_memory.ml` as `mem` → [mlc/codegen/codegen_memory.ml](File-mlc-codegen-codegen-memory-ml-2136639668.md)
- `mlc/constants.ml` as `c` → [mlc/constants.ml](File-mlc-constants-ml-1024884042.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)

## Declarations

<a id="function-function-mlc-codegen-codegen-runtime-emit-build-args-linux-function-emit-build-args-linux-state-mlc-codegen-codegen-runtime-ml-745727140"></a>
### _emit_build_args_linux

```ml
function _emit_build_args_linux(state)
```

Emit emit build args linux in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4005)

<a id="function-function-mlc-codegen-codegen-runtime-emit-byte-scan-loop-header-function-emit-byte-scan-loop-header-state-target-mlc-codegen-codegen-runtime-ml-829747533"></a>
### _emit_byte_scan_loop_header

```ml
function _emit_byte_scan_loop_header(state, target)
```

Emit the cache-line-aligned header that starts a byte scan loop.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state whose assembly stream receives the header. |
| `target` | `dynamic` | — | Label marking the first loop iteration. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L575)

<a id="function-function-mlc-codegen-codegen-runtime-emit-float-integer-range-guard-function-emit-float-integer-range-guard-state-fallback-mlc-codegen-codegen-runtime-ml-1373943774"></a>
### _emit_float_integer_range_guard

```ml
function _emit_float_integer_range_guard(state, fallback)
```

Allow retagging only when the truncated integer fits in signed 61 bits.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Runtime code-generation state with the truncated integer in RAX. |
| `fallback` | `dynamic` | — | Label reached when the integer cannot be retagged. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L146)

<a id="function-function-mlc-codegen-codegen-runtime-emit-force-xmm0-to-float-value-function-emit-force-xmm0-to-float-value-state-mlc-codegen-codegen-runtime-ml-26923332"></a>
### _emit_force_xmm0_to_float_value

```ml
function _emit_force_xmm0_to_float_value(state)
```

Emit emit force xmm0 to float value in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L199)

<a id="function-function-mlc-codegen-codegen-runtime-emit-maximal-suffix-function-emit-maximal-suffix-state-reverse-opposite-order-mlc-codegen-codegen-runtime-ml-2093704362"></a>
### _emit_maximal_suffix

```ml
function _emit_maximal_suffix(state, reverse, opposite_order)
```

Emit the maximal-suffix preprocessing that seeds the two-way search factorization.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state whose assembly stream receives the loop. |
| `reverse` | `dynamic` | — | Scan the needle from its end instead of its start. |
| `opposite_order` | `dynamic` | — | Invert the candidate comparison for reversed scans. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L786)

<a id="function-function-mlc-codegen-codegen-runtime-emit-mov-rax-i64-max-function-emit-mov-rax-i64-max-state-mlc-codegen-codegen-runtime-ml-2102702944"></a>
### _emit_mov_rax_i64_max

```ml
function _emit_mov_rax_i64_max(state)
```

RAX = 0x7FFFFFFFFFFFFFFF without using an out-of-range source literal.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L75)

<a id="function-function-mlc-codegen-codegen-runtime-emit-mov-rax-u64-hi-lo-function-emit-mov-rax-u64-hi-lo-state-hi32-lo32-mlc-codegen-codegen-runtime-ml-1071085340"></a>
### _emit_mov_rax_u64_hi_lo

```ml
function _emit_mov_rax_u64_hi_lo(state, hi32, lo32)
```

Build an exact 64-bit immediate in RAX from two 32-bit halves. This avoids out-of-range MiniLang integer literals in compiler source.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `hi32` | `dynamic` | — |  |
| `lo32` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L63)

<a id="function-function-mlc-codegen-codegen-runtime-emit-native-crc-wrapper-function-emit-native-crc-wrapper-state-label-raw-label-mlc-codegen-codegen-runtime-ml-65970373"></a>
### _emit_native_crc_wrapper

```ml
function _emit_native_crc_wrapper(state, label, raw_label)
```

Validate tagged arguments once before entering a raw CRC hot loop.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `label` | `dynamic` | — |  |
| `raw_label` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1337)

<a id="function-function-mlc-codegen-codegen-runtime-emit-normalize-xmm0-to-value-function-emit-normalize-xmm0-to-value-state-mlc-codegen-codegen-runtime-ml-2037712558"></a>
### _emit_normalize_xmm0_to_value

```ml
function _emit_normalize_xmm0_to_value(state)
```

Emit emit normalize xmm0 to value in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L157)

<a id="function-function-mlc-codegen-codegen-runtime-emit-search-budget-function-emit-search-budget-state-mlc-codegen-codegen-runtime-ml-1155602374"></a>
### _emit_search_budget

```ml
function _emit_search_budget(state)
```

Store the comparison budget that bounds full compares inside the search loop.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state whose assembly stream receives the computation. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1001)

<a id="function-function-mlc-codegen-codegen-runtime-emit-search-byte-function-emit-search-byte-state-reg-byte-reg-base-reverse-mlc-codegen-codegen-runtime-ml-1772616314"></a>
### _emit_search_byte

```ml
function _emit_search_byte(state, reg, byte_reg, base, reverse)
```

Address one needle byte and zero-extend it into the comparison register.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state whose assembly stream receives the load. |
| `reg` | `dynamic` | — | 64-bit register holding the offset into the needle. |
| `byte_reg` | `dynamic` | — | Destination register receiving the zero-extended byte. |
| `base` | `dynamic` | — | Register holding the needle origin address. |
| `reverse` | `dynamic` | — | Negate the offset for backward searches. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L772)

<a id="function-function-mlc-codegen-codegen-runtime-emit-to-double-xmm-function-emit-to-double-xmm-state-xmm-fail-label-mlc-codegen-codegen-runtime-ml-1880184763"></a>
### _emit_to_double_xmm

```ml
function _emit_to_double_xmm(state, xmm, fail_label)
```

Emit emit to double xmm in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `xmm` | `dynamic` | — |  |
| `fail_label` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L89)

<a id="function-function-mlc-codegen-codegen-runtime-emit-two-way-search-function-emit-two-way-search-state-reverse-l-miss-l-return-mlc-codegen-codegen-runtime-ml-113347494"></a>
### _emit_two_way_search

```ml
function _emit_two_way_search(state, reverse, l_miss, l_return)
```

Emit the two-way verification loop that confirms candidates of the string search.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state whose assembly stream receives the loop. |
| `reverse` | `dynamic` | — | Translate the found offset back for reversed searches. |
| `l_miss` | `dynamic` | — | Label jumped to when no occurrence exists. |
| `l_return` | `dynamic` | — | Label jumped to with the match offset in eax. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L848)

<a id="function-function-mlc-codegen-codegen-runtime-ensure-byte-search-table-function-ensure-byte-search-table-state-mlc-codegen-codegen-runtime-ml-19967732"></a>
### _ensure_byte_search_table

```ml
function _ensure_byte_search_table(state)
```

Emit ensure byte search table in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L559)

<a id="function-function-mlc-codegen-codegen-runtime-ensure-crc-tables-function-ensure-crc-tables-state-mlc-codegen-codegen-runtime-ml-1516024476"></a>
### _ensure_crc_tables

```ml
function _ensure_crc_tables(state)
```

Emit ensure crc tables in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1179)

<a id="function-function-mlc-codegen-codegen-runtime-make-crc-table-function-make-crc-table-poly-mlc-codegen-codegen-runtime-ml-672147517"></a>
### _make_crc_table

```ml
function _make_crc_table(poly)
```

Creates make crc table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `poly` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1161)

<a id="function-function-mlc-codegen-codegen-runtime-cg-runtime-init-function-cg-runtime-init-state-mlc-codegen-codegen-runtime-ml-2039830360"></a>
### cg_runtime_init

```ml
function cg_runtime_init(state)
```

Initialize runtime code generation without retaining additional state.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Active code-generation state, returned unchanged. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L57)

<a id="function-function-mlc-codegen-codegen-runtime-emit-build-args-function-function-emit-build-args-function-state-mlc-codegen-codegen-runtime-ml-534829940"></a>
### emit_build_args_function

```ml
function emit_build_args_function(state)
```

Emit emit build args function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4093)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-copyarray-function-function-emit-builtin-copyarray-function-state-mlc-codegen-codegen-runtime-ml-1370754338"></a>
### emit_builtin_copyArray_function

```ml
function emit_builtin_copyArray_function(state)
```

Emit the runtime helper for copying between checked array buffers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Current code-generation state and x64 assembler stream. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4442)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-copybytes-function-function-emit-builtin-copybytes-function-state-mlc-codegen-codegen-runtime-ml-367431250"></a>
### emit_builtin_copyBytes_function

```ml
function emit_builtin_copyBytes_function(state)
```

Emit emit builtin copy bytes function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4265)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-copystringbytes-function-function-emit-builtin-copystringbytes-function-state-mlc-codegen-codegen-runtime-ml-1181575084"></a>
### emit_builtin_copyStringBytes_function

```ml
function emit_builtin_copyStringBytes_function(state)
```

Emit emit builtin copy string bytes function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2139)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-fillbytes-function-function-emit-builtin-fillbytes-function-state-mlc-codegen-codegen-runtime-ml-1031161770"></a>
### emit_builtin_fillBytes_function

```ml
function emit_builtin_fillBytes_function(state)
```

Emit emit builtin fill bytes function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4573)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-collect-async-function-function-emit-builtin-gc-collect-async-function-state-mlc-codegen-codegen-runtime-ml-1097920536"></a>
### emit_builtin_gc_collect_async_function

```ml
function emit_builtin_gc_collect_async_function(state)
```

Emit first-class gc_collect_async, falling back to synchronous collection by default.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4721)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-collect-function-function-emit-builtin-gc-collect-function-state-mlc-codegen-codegen-runtime-ml-1836857400"></a>
### emit_builtin_gc_collect_function

```ml
function emit_builtin_gc_collect_function(state)
```

Emit first-class gc_collect with aligned shadow space for native callbacks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the synchronous builtin wrapper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4804)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-frame-step-function-function-emit-builtin-gc-frame-step-function-state-mlc-codegen-codegen-runtime-ml-1613549632"></a>
### emit_builtin_gc_frame_step_function

```ml
function emit_builtin_gc_frame_step_function(state)
```

Grant the Windows concurrent worker a soft microsecond budget for this frame.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the first-class frame builtin. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4736)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-set-limit-function-function-emit-builtin-gc-set-limit-function-state-mlc-codegen-codegen-runtime-ml-1019220532"></a>
### emit_builtin_gc_set_limit_function

```ml
function emit_builtin_gc_set_limit_function(state)
```

Emit emit builtin gc set limit function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4819)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-input-function-function-emit-builtin-input-function-state-mlc-codegen-codegen-runtime-ml-1368324302"></a>
### emit_builtin_input_function

```ml
function emit_builtin_input_function(state)
```

Emit emit builtin input function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4695)

<a id="function-function-mlc-codegen-codegen-runtime-emit-builtin-len-function-function-emit-builtin-len-function-state-mlc-codegen-codegen-runtime-ml-919784296"></a>
### emit_builtin_len_function

```ml
function emit_builtin_len_function(state)
```

Emit emit builtin len function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4654)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-compare-function-function-emit-bytes-compare-function-state-mlc-codegen-codegen-runtime-ml-170599544"></a>
### emit_bytes_compare_function

```ml
function emit_bytes_compare_function(state)
```

Emit emit bytes compare function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2061)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-constant-time-eq-function-function-emit-bytes-constant-time-eq-function-state-mlc-codegen-codegen-runtime-ml-1957626140"></a>
### emit_bytes_constant_time_eq_function

```ml
function emit_bytes_constant_time_eq_function(state)
```

Compare byte buffers without value-dependent early exits.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L503)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-endswith-function-function-emit-bytes-endswith-function-state-mlc-codegen-codegen-runtime-ml-619147724"></a>
### emit_bytes_endswith_function

```ml
function emit_bytes_endswith_function(state)
```

Emit emit bytes endswith function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1839)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-hash-function-function-emit-bytes-hash-function-state-mlc-codegen-codegen-runtime-ml-1093074800"></a>
### emit_bytes_hash_function

```ml
function emit_bytes_hash_function(state)
```

Emit emit bytes hash function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1695)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-indexof-function-function-emit-bytes-indexof-function-state-mlc-codegen-codegen-runtime-ml-2096478812"></a>
### emit_bytes_indexof_function

```ml
function emit_bytes_indexof_function(state)
```

Emit emit bytes indexof function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1898)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-lastindexof-function-function-emit-bytes-lastindexof-function-state-mlc-codegen-codegen-runtime-ml-1410025644"></a>
### emit_bytes_lastindexof_function

```ml
function emit_bytes_lastindexof_function(state)
```

Emit emit bytes lastindexof function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1991)

<a id="function-function-mlc-codegen-codegen-runtime-emit-bytes-startswith-function-function-emit-bytes-startswith-function-state-mlc-codegen-codegen-runtime-ml-1583047876"></a>
### emit_bytes_startswith_function

```ml
function emit_bytes_startswith_function(state)
```

Emit emit bytes startswith function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1783)

<a id="function-function-mlc-codegen-codegen-runtime-emit-callstats-function-function-emit-callstats-function-state-mlc-codegen-codegen-runtime-ml-1296788652"></a>
### emit_callStats_function

```ml
function emit_callStats_function(state)
```

Emit emit call stats function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4885)

<a id="function-function-mlc-codegen-codegen-runtime-emit-copy-bytes-function-function-emit-copy-bytes-function-state-mlc-codegen-codegen-runtime-ml-710271692"></a>
### emit_copy_bytes_function

```ml
function emit_copy_bytes_function(state)
```

Copy non-overlapping ranges with bounded small loads, vectors, and ERMS from 64 KiB. FSRM alone does not select short REP, which regresses unaligned Zen copies.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2251)

<a id="function-function-mlc-codegen-codegen-runtime-emit-cpu-init-function-function-emit-cpu-init-function-state-mlc-codegen-codegen-runtime-ml-156433868"></a>
### emit_cpu_init_function

```ml
function emit_cpu_init_function(state)
```

Emit emit cpu init function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L224)

<a id="function-function-mlc-codegen-codegen-runtime-emit-crc32-update-raw-function-function-emit-crc32-update-raw-function-state-mlc-codegen-codegen-runtime-ml-549775004"></a>
### emit_crc32_update_raw_function

```ml
function emit_crc32_update_raw_function(state)
```

Emit IEEE CRC32 with PCLMUL folding for at least 64 bytes and an exact table tail. Folding/reduction adapted from Intel ISA-L; see THIRD_PARTY_NOTICES.md. Uses only volatile XMM registers, no overreads or allocation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1248)

<a id="function-function-mlc-codegen-codegen-runtime-emit-crc32c-update-raw-function-function-emit-crc32c-update-raw-function-state-mlc-codegen-codegen-runtime-ml-1330212860"></a>
### emit_crc32c_update_raw_function

```ml
function emit_crc32c_update_raw_function(state)
```

Emit emit crc32c update raw function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1191)

<a id="function-function-mlc-codegen-codegen-runtime-emit-fill-bytes-function-function-emit-fill-bytes-function-state-mlc-codegen-codegen-runtime-ml-665054572"></a>
### emit_fill_bytes_function

```ml
function emit_fill_bytes_function(state)
```

Fill bounded ranges with SSE2 through 256 bytes, then the established REP STOSB path. Avoid dispatch loads and unnecessary vector setup for large fills; FSRM is not a store capability.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2507)

<a id="function-function-mlc-codegen-codegen-runtime-emit-fill-qwords-function-function-emit-fill-qwords-function-state-mlc-codegen-codegen-runtime-ml-1398510114"></a>
### emit_fill_qwords_function

```ml
function emit_fill_qwords_function(state)
```

Emit emit fill qwords function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2612)

<a id="function-function-mlc-codegen-codegen-runtime-emit-find-byte-forward-function-function-emit-find-byte-forward-function-state-mlc-codegen-codegen-runtime-ml-948367850"></a>
### emit_find_byte_forward_function

```ml
function emit_find_byte_forward_function(state)
```

Raw dynamic byte search with AVX2, SSE2, and scalar dispatch.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L589)

<a id="function-function-mlc-codegen-codegen-runtime-emit-find-byte-reverse-function-function-emit-find-byte-reverse-function-state-mlc-codegen-codegen-runtime-ml-1832090052"></a>
### emit_find_byte_reverse_function

```ml
function emit_find_byte_reverse_function(state)
```

Emit emit find byte reverse function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L679)

<a id="function-function-mlc-codegen-codegen-runtime-emit-init-argvw-function-function-emit-init-argvw-function-state-mlc-codegen-codegen-runtime-ml-1233742276"></a>
### emit_init_argvw_function

```ml
function emit_init_argvw_function(state)
```

Emit emit init argvw function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3970)

<a id="function-function-mlc-codegen-codegen-runtime-emit-int-to-dec-function-function-emit-int-to-dec-function-state-mlc-codegen-codegen-runtime-ml-1742139360"></a>
### emit_int_to_dec_function

```ml
function emit_int_to_dec_function(state)
```

Emit emit int to dec function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2659)

<a id="function-function-mlc-codegen-codegen-runtime-emit-make-error-const-function-function-emit-make-error-const-function-state-mlc-codegen-codegen-runtime-ml-2096214464"></a>
### emit_make_error_const_function

```ml
function emit_make_error_const_function(state)
```

Construct a cold runtime error from a tagged code and immortal rdata text. Saves arguments outside call shadow space; no managed argument is hidden from the GC. Captures the caller's current debug location after allocation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L30)

<a id="function-function-mlc-codegen-codegen-runtime-emit-mem-eq-bytes-function-function-emit-mem-eq-bytes-function-state-mlc-codegen-codegen-runtime-ml-261482808"></a>
### emit_mem_eq_bytes_function

```ml
function emit_mem_eq_bytes_function(state)
```

Emit emit mem eq bytes function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L402)

<a id="function-function-mlc-codegen-codegen-runtime-emit-mem-indexof-function-function-emit-mem-indexof-function-state-mlc-codegen-codegen-runtime-ml-148236232"></a>
### emit_mem_indexof_function

```ml
function emit_mem_indexof_function(state)
```

Raw substring search built on SIMD first-byte candidate discovery.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1020)

<a id="function-function-mlc-codegen-codegen-runtime-emit-mem-lastindexof-function-function-emit-mem-lastindexof-function-state-mlc-codegen-codegen-runtime-ml-263126932"></a>
### emit_mem_lastindexof_function

```ml
function emit_mem_lastindexof_function(state)
```

Emit emit mem lastindexof function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1095)

<a id="function-function-mlc-codegen-codegen-runtime-emit-move-bytes-function-function-emit-move-bytes-function-state-mlc-codegen-codegen-runtime-ml-435740628"></a>
### emit_move_bytes_function

```ml
function emit_move_bytes_function(state)
```

Move RCX/RDX/R8D bytes safely across overlapping source and destination. Disjoint intervals retain the optimized copy helper. Directional qword copies keep aligned array cells intact while concurrent GC scans their tagged values.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2397)

<a id="function-function-mlc-codegen-codegen-runtime-emit-native-crc32-function-function-emit-native-crc32-function-state-mlc-codegen-codegen-runtime-ml-296402724"></a>
### emit_native_crc32_function

```ml
function emit_native_crc32_function(state)
```

Emit emit native crc32 function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1407)

<a id="function-function-mlc-codegen-codegen-runtime-emit-native-crc32c-function-function-emit-native-crc32c-function-state-mlc-codegen-codegen-runtime-ml-581375542"></a>
### emit_native_crc32c_function

```ml
function emit_native_crc32c_function(state)
```

Emit emit native crc32c function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1401)

<a id="function-function-mlc-codegen-codegen-runtime-emit-runtime-cpu-active-features-function-function-emit-runtime-cpu-active-features-function-state-mlc-codegen-codegen-runtime-ml-698579582"></a>
### emit_runtime_cpu_active_features_function

```ml
function emit_runtime_cpu_active_features_function(state)
```

Emit emit runtime cpu active features function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L351)

<a id="function-function-mlc-codegen-codegen-runtime-emit-runtime-cpu-features-function-function-emit-runtime-cpu-features-function-state-mlc-codegen-codegen-runtime-ml-1281190268"></a>
### emit_runtime_cpu_features_function

```ml
function emit_runtime_cpu_features_function(state)
```

Emit emit runtime cpu features function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L340)

<a id="function-function-mlc-codegen-codegen-runtime-emit-runtime-cpu-set-mask-function-function-emit-runtime-cpu-set-mask-function-state-mlc-codegen-codegen-runtime-ml-1204335896"></a>
### emit_runtime_cpu_set_mask_function

```ml
function emit_runtime_cpu_set_mask_function(state)
```

Limit dispatch to detected features. A negative mask restores all features.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L362)

<a id="function-function-mlc-codegen-codegen-runtime-emit-scan-byte2-bytes-function-function-emit-scan-byte2-bytes-function-state-mlc-codegen-codegen-runtime-ml-339157064"></a>
### emit_scan_byte2_bytes_function

```ml
function emit_scan_byte2_bytes_function(state)
```

Emit emit scan byte2 bytes function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1506)

<a id="function-function-mlc-codegen-codegen-runtime-emit-scan-nul-bytes-function-function-emit-scan-nul-bytes-function-state-mlc-codegen-codegen-runtime-ml-1043760700"></a>
### emit_scan_nul_bytes_function

```ml
function emit_scan_nul_bytes_function(state)
```

Emit emit scan nul bytes function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1413)

<a id="function-function-mlc-codegen-codegen-runtime-emit-scan-nul-wchars-function-function-emit-scan-nul-wchars-function-state-mlc-codegen-codegen-runtime-ml-831721098"></a>
### emit_scan_nul_wchars_function

```ml
function emit_scan_nul_wchars_function(state)
```

Emit emit scan nul wchars function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1595)

<a id="function-function-mlc-codegen-codegen-runtime-emit-string-eq-function-function-emit-string-eq-function-state-mlc-codegen-codegen-runtime-ml-2116402438"></a>
### emit_string_eq_function

```ml
function emit_string_eq_function(state)
```

Emit emit string eq function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3296)

<a id="function-function-mlc-codegen-codegen-runtime-emit-string-hash-function-function-emit-string-hash-function-state-mlc-codegen-codegen-runtime-ml-325949198"></a>
### emit_string_hash_function

```ml
function emit_string_hash_function(state)
```

Emit emit string hash function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L1739)

<a id="function-function-mlc-codegen-codegen-runtime-emit-strlen-function-function-emit-strlen-function-state-mlc-codegen-codegen-runtime-ml-1167218460"></a>
### emit_strlen_function

```ml
function emit_strlen_function(state)
```

Emit emit strlen function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3275)

<a id="function-function-mlc-codegen-codegen-runtime-emit-tofloat-function-function-emit-tofloat-function-state-mlc-codegen-codegen-runtime-ml-1619213004"></a>
### emit_toFloat_function

```ml
function emit_toFloat_function(state)
```

Emit emit to float function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2915)

<a id="function-function-mlc-codegen-codegen-runtime-emit-tonumber-function-function-emit-tonumber-function-state-mlc-codegen-codegen-runtime-ml-612955968"></a>
### emit_toNumber_function

```ml
function emit_toNumber_function(state)
```

Emit emit to number function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2720)

<a id="function-function-mlc-codegen-codegen-runtime-emit-typed-array-element-function-function-emit-typed-array-element-function-state-mlc-codegen-codegen-runtime-ml-1819255596"></a>
### emit_typed_array_element_function

```ml
function emit_typed_array_element_function(state)
```

Copy tagged array cells in one native bulk operation. Bounds and type handling deliberately match copyBytes(): invalid inputs are a no-op and the requested length is clipped to both remaining array tails.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. Check R10 against the contract byte in EDX, preserving store inputs. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L4373)

<a id="function-function-mlc-codegen-codegen-runtime-emit-typename-function-function-emit-typename-function-state-mlc-codegen-codegen-runtime-ml-604461264"></a>
### emit_typeName_function

```ml
function emit_typeName_function(state)
```

Emit emit type name function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3076)

<a id="function-function-mlc-codegen-codegen-runtime-emit-typeof-function-function-emit-typeof-function-state-mlc-codegen-codegen-runtime-ml-884885964"></a>
### emit_typeof_function

```ml
function emit_typeof_function(state)
```

Emit emit typeof function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L2943)

<a id="function-function-mlc-codegen-codegen-runtime-emit-unhandled-error-exit-function-function-emit-unhandled-error-exit-function-state-mlc-codegen-codegen-runtime-ml-856176908"></a>
### emit_unhandled_error_exit_function

```ml
function emit_unhandled_error_exit_function(state)
```

Emit emit unhandled error exit function in the native runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3814)

<a id="nested_function-nested-function-mlc-codegen-codegen-runtime-emit-unhandled-error-exit-function-local-emit-writefile-function-emit-writefile-state2-lbl-ln-mlc-codegen-codegen-runtime-ml-54962409"></a>
### _emit_writefile

```ml
function _emit_writefile(state2, lbl, ln)
```

Emit native x64 code for writefile.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state2` | `dynamic` | — |  |
| `lbl` | `dynamic` | — |  |
| `ln` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3831)

<a id="nested_function-nested-function-mlc-codegen-codegen-runtime-emit-unhandled-error-exit-function-local-emit-writefile-ptr-len-function-emit-writefile-ptr-len-state2-mlc-codegen-codegen-runtime-ml-338525475"></a>
### _emit_writefile_ptr_len

```ml
function _emit_writefile_ptr_len(state2)
```

Emit native x64 code for writefile ptr len.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state2` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3820)

<a id="function-function-mlc-codegen-codegen-runtime-emit-value-eq-function-function-emit-value-eq-function-state-mlc-codegen-codegen-runtime-ml-183796344"></a>
### emit_value_eq_function

```ml
function emit_value_eq_function(state)
```

Compare values with streamed array continuations and an exact pair memo. Flat arrays use constant inline space; nested graphs grow a traced workspace only after 32 distinct pairs. Memo collisions compare both array pointers; cycles terminate and shared DAG nodes are visited once per ordered pair.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state, returned with the helper emitted. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_runtime.ml#L3338)
