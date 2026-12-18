# `mlc/library_boundary.ml`

[Home](README.md) · [Files](Files.md)

GC-aware host entrances for native shared-library exports.

Package: [`mlc.library_boundary`](Package-mlc-library-boundary-1252254931.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_memory.ml` as `memory` → [mlc/codegen/codegen_memory.ml](File-mlc-codegen-codegen-memory-ml-2136639668.md)
- `mlc/codegen/codegen_threads.ml` as `threads` → [mlc/codegen/codegen_threads.ml](File-mlc-codegen-codegen-threads-ml-1261658982.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)

## Declarations

<a id="function-function-mlc-library-boundary-append-unique-function-append-unique-values-value-mlc-library-boundary-ml-221778763"></a>
### _append_unique

```ml
function _append_unique(values, value)
```

Append a value to a slot list only when the list does not contain it yet.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `values` | `dynamic` | — | Existing vector or array of names. |
| `value` | `dynamic` | — | Name to add when it is still missing. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L23)

<a id="function-function-mlc-library-boundary-coord-function-coord-state-operation-mlc-library-boundary-ml-78106346"></a>
### _coord

```ml
function _coord(state, operation)
```

Enter or leave the GC coordination critical section through its imported API.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the call instructions. |
| `operation` | `dynamic` | — | "Enter" or "Leave" selecting the critical-section API. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L90)

<a id="function-function-mlc-library-boundary-emit-shutdown-finish-function-emit-shutdown-finish-state-mlc-library-boundary-ml-381690583"></a>
### _emit_shutdown_finish

```ml
function _emit_shutdown_finish(state)
```

Emit ml_library_shutdown_finish, which frees heap and mark-bit mappings and clears the runtime globals.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the helper instructions. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L464)

<a id="function-function-mlc-library-boundary-emit-shutdown-prepare-function-emit-shutdown-prepare-state-mlc-library-boundary-ml-1620056257"></a>
### _emit_shutdown_prepare

```ml
function _emit_shutdown_prepare(state)
```

Emit ml_library_shutdown_prepare, which validates quiescence before committing the closed state.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the helper instructions. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L381)

<a id="function-function-mlc-library-boundary-epilogue-function-epilogue-state-local-size-mlc-library-boundary-ml-1983788680"></a>
### _epilogue

```ml
function _epilogue(state, local_size)
```

Release the prologue's stack area, restore its registers and return from the wrapper.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the instructions. |
| `local_size` | `dynamic` | — | Stack bytes previously reserved by `_prologue`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L78)

<a id="function-function-mlc-library-boundary-prologue-function-prologue-state-local-size-mlc-library-boundary-ml-83659966"></a>
### _prologue

```ml
function _prologue(state, local_size)
```

Save caller-saved registers and reserve the wrapper's local stack area.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the instructions. |
| `local_size` | `dynamic` | — | Stack bytes to reserve below the saved registers. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L66)

<a id="function-function-mlc-library-boundary-restore-tls-function-restore-tls-state-windows-mlc-library-boundary-ml-1136408326"></a>
### _restore_tls

```ml
function _restore_tls(state, windows)
```

Write the saved thread-local value back after a nested native call.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the instructions. |
| `windows` | `dynamic` | — | True to restore through the GS register, false via the set_threadarea syscall. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L99)

<a id="function-function-mlc-library-boundary-emit-enter-function-emit-enter-state-mlc-library-boundary-ml-2100376417"></a>
### emit_enter

```ml
function emit_enter(state)
```

Emit the ml_library_enter and ml_library_try_enter helpers that install a managed context for a native call.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the helper instructions. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L114)

<a id="function-function-mlc-library-boundary-emit-helpers-function-emit-helpers-state-mlc-library-boundary-ml-2036918873"></a>
### emit_helpers

```ml
function emit_helpers(state)
```

Emit enter/leave once; ENTER failure already restores TLS and its lock.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the entrance helpers. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L607)

<a id="function-function-mlc-library-boundary-emit-leave-function-emit-leave-state-mlc-library-boundary-ml-856123805"></a>
### emit_leave

```ml
function emit_leave(state)
```

Emit the ml_library_leave helper that restores GC state, TLS and the entrance lock after a native call.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the helper instructions. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L351)

<a id="function-function-mlc-library-boundary-emit-lifecycle-function-emit-lifecycle-state-live-slot-label-mlc-library-boundary-ml-1860444983"></a>
### emit_lifecycle

```ml
function emit_lifecycle(state, live_slot_label)
```

Emit the ml_library_status and ml_library_shutdown exports plus the shutdown prepare and finish helpers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the lifecycle instructions. |
| `live_slot_label` | `dynamic` | — | Label of the global slot tracking live library values. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L527)

<a id="constant-constant-mlc-library-boundary-frame-size-const-frame-size-64-mlc-library-boundary-ml-1919643541"></a>
### FRAME_SIZE

```ml
const FRAME_SIZE = 64
```

Keep the emission order paired with the Python reference module. A wrapper-owned 64-byte frame stores: previous TLS +0, entrance kind +8, managed context +16, previous GC state +24, OS thread ID +32, error status +40, TLS changed +48, nonblocking request +56.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L18)

<a id="function-function-mlc-library-boundary-prepare-function-prepare-state-mlc-library-boundary-ml-1085622691"></a>
### prepare

```ml
function prepare(state)
```

Materialize native entrance state and the persistent initialization root.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving thread data, data labels and helper registrations. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_boundary.ml#L41)
