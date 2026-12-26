# `mlc/codegen/codegen_threads.ml`

[Home](README.md) · [Files](Files.md)

Provides the mlc codegen codegen_threads package.

Package: [`mlc.codegen.codegen_threads`](Package-mlc-codegen-codegen-threads-258920687.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_memory.ml` as `mem` → [mlc/codegen/codegen_memory.ml](File-mlc-codegen-codegen-memory-ml-2136639668.md)
- `mlc/constants.ml` as `c` → [mlc/constants.ml](File-mlc-constants-ml-1024884042.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)

## Declarations

<a id="function-function-mlc-codegen-codegen-threads-append-unique-function-append-unique-values-value-mlc-codegen-codegen-threads-ml-1480911850"></a>
### _append_unique

```ml
function _append_unique(values, value)
```

Updates append unique.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `values` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L116)

<a id="function-function-mlc-codegen-codegen-threads-concurrent-context-extra-function-concurrent-context-extra-state-mlc-codegen-codegen-threads-ml-539628742"></a>
### _concurrent_context_extra

```ml
function _concurrent_context_extra(state)
```

Reserve one extra depth field only when the background collector is enabled.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L134)

<a id="function-function-mlc-codegen-codegen-threads-emit-managed-thread-count-delta-function-emit-managed-thread-count-delta-state-delta-mlc-codegen-codegen-threads-ml-956712758"></a>
### _emit_managed_thread_count_delta

```ml
function _emit_managed_thread_count_delta(state, delta)
```

Emit emit managed thread count delta in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `delta` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L331)

<a id="function-function-mlc-codegen-codegen-threads-has-label-function-has-label-labels-name-mlc-codegen-codegen-threads-ml-923041515"></a>
### _has_label

```ml
function _has_label(labels, name)
```

Reports whether has label.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `labels` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L106)

<a id="function-function-mlc-codegen-codegen-threads-new-label-id-function-new-label-id-state-mlc-codegen-codegen-threads-ml-1951519124"></a>
### _new_label_id

```ml
function _new_label_id(state)
```

Creates new label id.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L127)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-managed-exit-function-function-emit-gc-managed-exit-function-state-mlc-codegen-codegen-threads-ml-363662000"></a>
### emit_gc_managed_exit_function

```ml
function emit_gc_managed_exit_function(state)
```

Remove a terminating managed worker from collector participation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L498)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-native-enter-function-function-emit-gc-native-enter-function-state-mlc-codegen-codegen-threads-ml-1448965312"></a>
### emit_gc_native_enter_function

```ml
function emit_gc_native_enter_function(state)
```

Mark the current thread native so the collector does not wait for a poll.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L414)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-native-leave-function-function-emit-gc-native-leave-function-state-mlc-codegen-codegen-threads-ml-2055070818"></a>
### emit_gc_native_leave_function

```ml
function emit_gc_native_leave_function(state)
```

Rejoin managed execution, parking first when a collection is active.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L450)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-safepoint-function-function-emit-gc-safepoint-function-state-mlc-codegen-codegen-threads-ml-380093628"></a>
### emit_gc_safepoint_function

```ml
function emit_gc_safepoint_function(state)
```

Emit the slow path that publishes a parked state until GC resumes the world.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L350)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-safepoint-poll-function-emit-gc-safepoint-poll-state-mlc-codegen-codegen-threads-ml-330151080"></a>
### emit_gc_safepoint_poll

```ml
function emit_gc_safepoint_poll(state)
```

Emit a cheap conditional call that parks when collection was requested.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L293)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-world-resume-function-function-emit-gc-world-resume-function-state-mlc-codegen-codegen-threads-ml-1826587852"></a>
### emit_gc_world_resume_function

```ml
function emit_gc_world_resume_function(state)
```

Clear the collection request and make parked threads runnable again.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L727)

<a id="function-function-mlc-codegen-codegen-threads-emit-gc-world-stop-function-function-emit-gc-world-stop-function-state-mlc-codegen-codegen-threads-ml-1429773454"></a>
### emit_gc_world_stop_function

```ml
function emit_gc_world_stop_function(state)
```

Request collection and wait until every other managed thread is safe.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L663)

<a id="function-function-mlc-codegen-codegen-threads-emit-heap-enter-function-function-emit-heap-enter-function-state-mlc-codegen-codegen-threads-ml-1367045632"></a>
### emit_heap_enter_function

```ml
function emit_heap_enter_function(state)
```

Serialize heap mutation while preserving re-entrant allocation depth.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L529)

<a id="function-function-mlc-codegen-codegen-threads-emit-heap-leave-function-function-emit-heap-leave-function-state-mlc-codegen-codegen-threads-ml-1998760952"></a>
### emit_heap_leave_function

```ml
function emit_heap_leave_function(state)
```

Release the heap monitor at the outermost allocation depth.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L629)

<a id="function-function-mlc-codegen-codegen-threads-emit-sync-enter-function-function-emit-sync-enter-function-state-mlc-codegen-codegen-threads-ml-1105104072"></a>
### emit_sync_enter_function

```ml
function emit_sync_enter_function(state)
```

Enter the process-wide monitor used by synchronized language constructs.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L750)

<a id="function-function-mlc-codegen-codegen-threads-emit-sync-init-function-emit-sync-init-state-mlc-codegen-codegen-threads-ml-304841148"></a>
### emit_sync_init

```ml
function emit_sync_init(state)
```

Initialize the main thread context and all process-wide critical sections.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L173)

<a id="function-function-mlc-codegen-codegen-threads-emit-sync-leave-function-function-emit-sync-leave-function-state-mlc-codegen-codegen-threads-ml-88544024"></a>
### emit_sync_leave_function

```ml
function emit_sync_leave_function(state)
```

Leave the process-wide synchronized monitor.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L769)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-alive-function-function-emit-thread-alive-function-state-mlc-codegen-codegen-threads-ml-2003955440"></a>
### emit_thread_alive_function

```ml
function emit_thread_alive_function(state)
```

Emit emit thread alive function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1066)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-alloc-function-function-emit-thread-alloc-function-state-mlc-codegen-codegen-threads-ml-1525487468"></a>
### emit_thread_alloc_function

```ml
function emit_thread_alloc_function(state)
```

Emit emit thread alloc function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1313)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-cancellation-poll-function-emit-thread-cancellation-poll-state-mlc-codegen-codegen-threads-ml-1629970156"></a>
### emit_thread_cancellation_poll

```ml
function emit_thread_cancellation_poll(state)
```

Cooperatively turn a stop request into an early function return.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L308)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-close-function-function-emit-thread-close-function-state-mlc-codegen-codegen-threads-ml-1564354248"></a>
### emit_thread_close_function

```ml
function emit_thread_close_function(state)
```

Emit emit thread close function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1186)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-current-logical-id-function-function-emit-thread-current-logical-id-function-state-mlc-codegen-codegen-threads-ml-710568386"></a>
### emit_thread_current_logical_id_function

```ml
function emit_thread_current_logical_id_function(state)
```

Emit emit thread current logical id function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1142)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-entry-function-function-emit-thread-entry-function-state-mlc-codegen-codegen-threads-ml-411978532"></a>
### emit_thread_entry_function

```ml
function emit_thread_entry_function(state)
```

Bridge the target's native worker entrypoint to managed code and publish its result.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1322)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-id-function-function-emit-thread-id-function-state-mlc-codegen-codegen-threads-ml-460353190"></a>
### emit_thread_id_function

```ml
function emit_thread_id_function(state)
```

Emit emit thread id function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1089)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-join-function-function-emit-thread-join-function-state-mlc-codegen-codegen-threads-ml-168611108"></a>
### emit_thread_join_function

```ml
function emit_thread_join_function(state)
```

Emit emit thread join function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L970)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-logical-id-function-function-emit-thread-logical-id-function-state-mlc-codegen-codegen-threads-ml-2085745974"></a>
### emit_thread_logical_id_function

```ml
function emit_thread_logical_id_function(state)
```

Emit emit thread logical id function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1100)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-new-function-function-emit-thread-new-function-state-mlc-codegen-codegen-threads-ml-855205780"></a>
### emit_thread_new_function

```ml
function emit_thread_new_function(state)
```

Allocate a GC-owned Thread and register a weak lifecycle link.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L786)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-result-function-function-emit-thread-result-function-state-mlc-codegen-codegen-threads-ml-991759054"></a>
### emit_thread_result_function

```ml
function emit_thread_result_function(state)
```

Emit emit thread result function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1133)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-set-logical-id-function-function-emit-thread-set-logical-id-function-state-mlc-codegen-codegen-threads-ml-149940160"></a>
### emit_thread_set_logical_id_function

```ml
function emit_thread_set_logical_id_function(state)
```

Emit emit thread set logical id function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1109)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-start-function-function-emit-thread-start-function-state-mlc-codegen-codegen-threads-ml-1457904124"></a>
### emit_thread_start_function

```ml
function emit_thread_start_function(state)
```

Publish the argument and create the native worker exactly once.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L862)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-status-function-function-emit-thread-status-function-state-mlc-codegen-codegen-threads-ml-1292778052"></a>
### emit_thread_status_function

```ml
function emit_thread_status_function(state)
```

Emit emit thread status function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1152)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-stop-function-function-emit-thread-stop-function-state-mlc-codegen-codegen-threads-ml-1794962392"></a>
### emit_thread_stop_function

```ml
function emit_thread_stop_function(state)
```

Emit emit thread stop function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L932)

<a id="function-function-mlc-codegen-codegen-threads-emit-thread-stop-requested-function-function-emit-thread-stop-requested-function-state-mlc-codegen-codegen-threads-ml-1119595898"></a>
### emit_thread_stop_requested_function

```ml
function emit_thread_stop_requested_function(state)
```

Emit emit thread stop requested function in the native threading runtime.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L1290)

<a id="function-function-mlc-codegen-codegen-threads-emit-win-host-callback-enter-function-emit-win-host-callback-enter-state-frame-failed-running-mlc-codegen-codegen-threads-ml-1950113819"></a>
### emit_win_host_callback_enter

```ml
function emit_win_host_callback_enter(state, frame, failed, running)
```

Find this runtime's context even while a DLL owns the GS slot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state for the Windows callback bridge. |
| `frame` | `dynamic` | — | Stack offset for the interrupted context and previous GC state. |
| `failed` | `dynamic` | — | Label reached when the host runtime has no thread context. |
| `running` | `dynamic` | — | Label reached after the host context is ready to run managed code. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L254)

<a id="function-function-mlc-codegen-codegen-threads-emit-win-host-callback-leave-function-emit-win-host-callback-leave-state-frame-restored-mlc-codegen-codegen-threads-ml-308637951"></a>
### emit_win_host_callback_leave

```ml
function emit_win_host_callback_leave(state, frame, restored)
```

Restore the interrupted runtime and GC state after a Windows callback.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state for the Windows callback bridge. |
| `frame` | `dynamic` | — | Stack offset for the saved context, GC state and return value. |
| `restored` | `dynamic` | — | Label reached once any previous native GC state is restored. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L278)

<a id="function-function-mlc-codegen-codegen-threads-ensure-thread-data-function-ensure-thread-data-state-mlc-codegen-codegen-threads-ml-14057176"></a>
### ensure_thread_data

```ml
function ensure_thread_data(state)
```

Materialize global monitors, the main context and coordination counters once.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving shared thread data. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L142)

<a id="constant-constant-mlc-codegen-codegen-threads-gc-thread-collector-const-gc-thread-collector-4-mlc-codegen-codegen-threads-ml-1010319348"></a>
### GC_THREAD_COLLECTOR

```ml
const GC_THREAD_COLLECTOR = 4
```

Track gc thread collector.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L102)

<a id="constant-constant-mlc-codegen-codegen-threads-gc-thread-inactive-const-gc-thread-inactive-3-mlc-codegen-codegen-threads-ml-272758931"></a>
### GC_THREAD_INACTIVE

```ml
const GC_THREAD_INACTIVE = 3
```

Track gc thread inactive.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L100)

<a id="constant-constant-mlc-codegen-codegen-threads-gc-thread-native-const-gc-thread-native-2-mlc-codegen-codegen-threads-ml-788931986"></a>
### GC_THREAD_NATIVE

```ml
const GC_THREAD_NATIVE = 2
```

Track gc thread native.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L98)

<a id="constant-constant-mlc-codegen-codegen-threads-gc-thread-parked-const-gc-thread-parked-1-mlc-codegen-codegen-threads-ml-367300213"></a>
### GC_THREAD_PARKED

```ml
const GC_THREAD_PARKED = 1
```

Track gc thread parked.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L96)

<a id="constant-constant-mlc-codegen-codegen-threads-gc-thread-running-const-gc-thread-running-0-mlc-codegen-codegen-threads-ml-898647272"></a>
### GC_THREAD_RUNNING

```ml
const GC_THREAD_RUNNING = 0
```

Collector-facing states used by cooperative stop-the-world coordination.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L94)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-alloc-cursor-const-thread-alloc-cursor-thread-handoff-cursor-mlc-codegen-codegen-threads-ml-6837516"></a>
### THREAD_ALLOC_CURSOR

```ml
const THREAD_ALLOC_CURSOR = THREAD_HANDOFF_CURSOR
```

Track thread alloc cursor.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L52)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-arg-const-thread-arg-144-mlc-codegen-codegen-threads-ml-1838539437"></a>
### THREAD_ARG

```ml
const THREAD_ARG = 144
```

Track thread arg.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L54)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-arity-const-thread-arity-160-mlc-codegen-codegen-threads-ml-2025374685"></a>
### THREAD_ARITY

```ml
const THREAD_ARITY = 160
```

Track thread arity.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L58)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-code-const-thread-code-24-mlc-codegen-codegen-threads-ml-1735192876"></a>
### THREAD_CODE

```ml
const THREAD_CODE = 24
```

Track thread code.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L36)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-completed-const-thread-completed-3-mlc-codegen-codegen-threads-ml-1426983449"></a>
### THREAD_COMPLETED

```ml
const THREAD_COMPLETED = 3
```

Track thread completed.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L83)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-configuring-const-thread-configuring-7-mlc-codegen-codegen-threads-ml-45006421"></a>
### THREAD_CONFIGURING

```ml
const THREAD_CONFIGURING = 7
```

Track thread configuring.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L91)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-context-size-const-thread-context-size-208-mlc-codegen-codegen-threads-ml-599108086"></a>
### THREAD_CONTEXT_SIZE

```ml
const THREAD_CONTEXT_SIZE = 208
```

Track thread context size.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L70)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-created-const-thread-created-0-mlc-codegen-codegen-threads-ml-1374504008"></a>
### THREAD_CREATED

```ml
const THREAD_CREATED = 0
```

Public lifecycle states stored in THREAD_STATUS.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L77)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-failed-const-thread-failed-5-mlc-codegen-codegen-threads-ml-78784233"></a>
### THREAD_FAILED

```ml
const THREAD_FAILED = 5
```

Track thread failed.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L87)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-gc-state-const-thread-gc-state-128-mlc-codegen-codegen-threads-ml-1088683627"></a>
### THREAD_GC_STATE

```ml
const THREAD_GC_STATE = 128
```

Track thread gc state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L48)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-handle-const-thread-handle-8-mlc-codegen-codegen-threads-ml-566563596"></a>
### THREAD_HANDLE

```ml
const THREAD_HANDLE = 8
```

Track thread handle.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L32)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-handle-users-const-thread-handle-users-200-mlc-codegen-codegen-threads-ml-1900942902"></a>
### THREAD_HANDLE_USERS

```ml
const THREAD_HANDLE_USERS = 200
```

Active Join() operations retain THREAD_HANDLE until their native wait ends.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L68)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-handoff-cursor-const-thread-handoff-cursor-136-mlc-codegen-codegen-threads-ml-1497024434"></a>
### THREAD_HANDOFF_CURSOR

```ml
const THREAD_HANDOFF_CURSOR = 136
```

Cursor for the four allocation-handoff roots at THREAD_TMP0+32.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L50)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-heap-bypass-depth-const-thread-heap-bypass-depth-168-mlc-codegen-codegen-threads-ml-2065440141"></a>
### THREAD_HEAP_BYPASS_DEPTH

```ml
const THREAD_HEAP_BYPASS_DEPTH = 168
```

Track thread heap bypass depth.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L60)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-heap-lock-depth-const-thread-heap-lock-depth-208-mlc-codegen-codegen-threads-ml-1491840370"></a>
### THREAD_HEAP_LOCK_DEPTH

```ml
const THREAD_HEAP_LOCK_DEPTH = 208
```

Present only in concurrent-GC images; counts real recursive heap locks.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L72)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-heap-profile-kind-const-thread-heap-profile-kind-216-mlc-codegen-codegen-threads-ml-1511805601"></a>
### THREAD_HEAP_PROFILE_KIND

```ml
const THREAD_HEAP_PROFILE_KIND = 216
```

Optional lock-profile category for the current central allocation.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L74)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-id-const-thread-id-16-mlc-codegen-codegen-threads-ml-1008940095"></a>
### THREAD_ID

```ml
const THREAD_ID = 16
```

Track thread id.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L34)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-logical-id-const-thread-logical-id-152-mlc-codegen-codegen-threads-ml-213743944"></a>
### THREAD_LOGICAL_ID

```ml
const THREAD_LOGICAL_ID = 152
```

Track thread logical id.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L56)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-next-const-thread-next-120-mlc-codegen-codegen-threads-ml-1436166595"></a>
### THREAD_NEXT

```ml
const THREAD_NEXT = 120
```

Track thread next.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L46)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-result-const-thread-result-40-mlc-codegen-codegen-threads-ml-1609688882"></a>
### THREAD_RESULT

```ml
const THREAD_RESULT = 40
```

Track thread result.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L40)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-roots-const-thread-roots-48-mlc-codegen-codegen-threads-ml-2086099880"></a>
### THREAD_ROOTS

```ml
const THREAD_ROOTS = 48
```

Track thread roots.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L42)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-running-const-thread-running-1-mlc-codegen-codegen-threads-ml-850239583"></a>
### THREAD_RUNNING

```ml
const THREAD_RUNNING = 1
```

Track thread running.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L79)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-starting-const-thread-starting-6-mlc-codegen-codegen-threads-ml-1357765630"></a>
### THREAD_STARTING

```ml
const THREAD_STARTING = 6
```

Private states used while publishing a native worker/configuration update. Status() maps them to stable public strings rather than exposing new states.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L89)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-status-const-thread-status-4-mlc-codegen-codegen-threads-ml-1311542868"></a>
### THREAD_STATUS

```ml
const THREAD_STATUS = 4
```

Track thread status.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L30)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-stop-const-thread-stop-32-mlc-codegen-codegen-threads-ml-811565457"></a>
### THREAD_STOP

```ml
const THREAD_STOP = 32
```

Track thread stop.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L38)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-stop-requested-const-thread-stop-requested-2-mlc-codegen-codegen-threads-ml-981688830"></a>
### THREAD_STOP_REQUESTED

```ml
const THREAD_STOP_REQUESTED = 2
```

Track thread stop requested.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L81)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-stopped-const-thread-stopped-4-mlc-codegen-codegen-threads-ml-1019797446"></a>
### THREAD_STOPPED

```ml
const THREAD_STOPPED = 4
```

Track thread stopped.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L85)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-tlab-cursor-const-thread-tlab-cursor-184-mlc-codegen-codegen-threads-ml-1074270817"></a>
### THREAD_TLAB_CURSOR

```ml
const THREAD_TLAB_CURSOR = 184
```

Track thread tlab cursor.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L64)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-tlab-end-const-thread-tlab-end-192-mlc-codegen-codegen-threads-ml-351329260"></a>
### THREAD_TLAB_END

```ml
const THREAD_TLAB_END = 192
```

Track thread tlab end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L66)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-tlab-start-const-thread-tlab-start-176-mlc-codegen-codegen-threads-ml-626405522"></a>
### THREAD_TLAB_START

```ml
const THREAD_TLAB_START = 176
```

Per-thread allocation ranges carved from the shared process heap.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L62)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-tmp0-const-thread-tmp0-56-mlc-codegen-codegen-threads-ml-379722647"></a>
### THREAD_TMP0

```ml
const THREAD_TMP0 = 56
```

Track thread tmp0.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L44)

<a id="constant-constant-mlc-codegen-codegen-threads-thread-type-const-thread-type-0-mlc-codegen-codegen-threads-ml-102616968"></a>
### THREAD_TYPE

```ml
const THREAD_TYPE = 0
```

Native thread-context layout. Tagged managed values occupy qword fields and are scanned as GC roots; status and counters use native integer fields.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L28)

<a id="function-function-mlc-codegen-codegen-threads-uses-win-host-tls-function-uses-win-host-tls-state-mlc-codegen-codegen-threads-ml-746064764"></a>
### uses_win_host_tls

```ml
function uses_win_host_tls(state)
```

Whether executable callbacks require a private Windows TLS slot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state describing the target and output mode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_threads.ml#L245)
