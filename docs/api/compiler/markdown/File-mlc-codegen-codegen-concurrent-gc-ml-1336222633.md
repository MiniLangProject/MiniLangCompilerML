# `mlc/codegen/codegen_concurrent_gc.ml`

[Home](README.md) · [Files](Files.md)

Optional Windows SATB collector. The worker never executes managed code.

Package: [`mlc.codegen.codegen_concurrent_gc`](Package-mlc-codegen-codegen-concurrent-gc-197838730.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_memory.ml` as `mem` → [mlc/codegen/codegen_memory.ml](File-mlc-codegen-codegen-memory-ml-2136639668.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)

## Declarations

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-coalesce-end-function-emit-coalesce-end-state-mlc-codegen-codegen-concurrent-gc-ml-461936730"></a>
### emit_coalesce_end

```ml
function emit_coalesce_end(state)
```

Emit the bitmap scan that finds the end of a deferred coalescing run.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the coalescing-boundary helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L571)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-collect-function-emit-collect-state-mlc-codegen-codegen-concurrent-gc-ml-1862035436"></a>
### emit_collect

```ml
function emit_collect(state)
```

Keep gc_collect synchronous while other managed threads continue running. Emergency waiters release all recursive heap locks and restore the original depth.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the completion-wait helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L1320)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-frame-gate-function-emit-frame-gate-state-mlc-codegen-codegen-concurrent-gc-ml-2005127370"></a>
### emit_frame_gate

```ml
function emit_frame_gate(state)
```

Park the native worker between frame grants without holding the heap lock.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the worker gate. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L1167)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-frame-tick-function-emit-frame-tick-state-mlc-codegen-codegen-concurrent-gc-ml-828392070"></a>
### emit_frame_tick

```ml
function emit_frame_tick(state)
```

Check the frame deadline once every 64 mark/sweep iterations.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the inline check. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L1205)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-free-flatten-function-emit-free-flatten-state-mlc-codegen-codegen-concurrent-gc-ml-765104454"></a>
### emit_free_flatten

```ml
function emit_free_flatten(state)
```

Detach all bins into gc_free_head only while preparing a snapshot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native allocator helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L235)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-free-index-update-function-emit-free-index-update-state-mlc-codegen-codegen-concurrent-gc-ml-1194294184"></a>
### emit_free_index_update

```ml
function emit_free_index_update(state)
```

Maintain the active free-range bitmap while holding the heap monitor. RCX is a block header, RDX its byte size, R8D selects set or clear.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native index helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L342)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-free-merge-function-emit-free-merge-state-mlc-codegen-codegen-concurrent-gc-ml-585741254"></a>
### emit_free_merge

```ml
function emit_free_merge(state)
```

Move a detached list at RAX into size bins under the heap monitor.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native allocator helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L215)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-free-push-function-emit-free-push-state-mlc-codegen-codegen-concurrent-gc-ml-779324812"></a>
### emit_free_push

```ml
function emit_free_push(state)
```

Insert free header RAX by floor(log2(size)); preserve all registers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native allocator helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L180)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-free-stats-function-emit-free-stats-state-mlc-codegen-codegen-concurrent-gc-ml-1705844124"></a>
### emit_free_stats

```ml
function emit_free_stats(state)
```

Return validated bin count RAX, byte sum RDX and largest block RCX.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native allocator helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L433)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-free-take-function-emit-free-take-state-mlc-codegen-codegen-concurrent-gc-ml-50248700"></a>
### emit_free_take

```ml
function emit_free_take(state)
```

Pop the smallest suitable size class; allow >=4 KiB partial TLABs.

RCX is desired size, RDX is the TLAB flag. Return header R8 (or zero),
block size RDX and actual request RCX. Caller holds the heap monitor.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native allocator helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L271)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-heap-free-stat-function-emit-heap-free-stat-state-byte-sum-mlc-codegen-codegen-concurrent-gc-ml-1943389042"></a>
### emit_heap_free_stat

```ml
function emit_heap_free_stat(state, byte_sum)
```

Emit the public free-byte/count query over all size bins.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the native allocator helper. |
| `byte_sum` | `dynamic` | — | Select the sum of free bytes instead of the free block count. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L508)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-request-function-emit-request-state-mlc-codegen-codegen-concurrent-gc-ml-1529982796"></a>
### emit_request

```ml
function emit_request(state)
```

Return the completion sequence to wait for, coalescing already-active requests. Initialization and publication use the reentrant heap monitor, including fn_alloc calls.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the asynchronous request helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L1248)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-reuse-end-function-emit-reuse-end-state-mlc-codegen-codegen-concurrent-gc-ml-1043991100"></a>
### emit_reuse_end

```ml
function emit_reuse_end(state)
```

Return the end of the protected run containing header RAX (leaf).

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the snapshot reuse helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L534)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-reuse-publish-function-emit-reuse-publish-state-mlc-codegen-codegen-concurrent-gc-ml-803921096"></a>
### emit_reuse_publish

```ml
function emit_reuse_publish(state)
```

Emit deferred coalescing and publication of snapshot-era reusable ranges.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving bitmap traversal and staged reuse helpers. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L679)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-reuse-snapshot-function-emit-reuse-snapshot-state-mlc-codegen-codegen-concurrent-gc-ml-2082369434"></a>
### emit_reuse_snapshot

```ml
function emit_reuse_snapshot(state)
```

Freeze free ranges; defer coalescing of small indexed ranges until after roots.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the snapshot reuse helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L784)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-satb-pop-function-emit-satb-pop-state-mlc-codegen-codegen-concurrent-gc-ml-2098694756"></a>
### emit_satb_pop

```ml
function emit_satb_pop(state)
```

The worker consumes one logged value at a time without holding the heap lock. Pop a logged reference under the spinlock, or return zero when empty.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the collector-only pop helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L153)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-satb-record-function-emit-satb-record-state-mlc-codegen-codegen-concurrent-gc-ml-1227143900"></a>
### emit_satb_record

```ml
function emit_satb_record(state)
```

Record RAX as an overwritten tagged value while preserving all registers. No allocation, OS call or safepoint may separate logging from the managed store.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the SATB leaf helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L72)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-stage-flush-function-emit-stage-flush-state-mlc-codegen-codegen-concurrent-gc-ml-1758857640"></a>
### emit_stage_flush

```ml
function emit_stage_flush(state)
```

Emit publication of staged free-block chains while holding the heap monitor.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the staged-bin publication helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L639)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-stage-push-function-emit-stage-push-state-mlc-codegen-codegen-concurrent-gc-ml-1028927650"></a>
### emit_stage_push

```ml
function emit_stage_push(state)
```

Emit insertion of a reclaimed block into its temporary size-class bin.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the staged free-block insertion helper. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L606)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-emit-worker-function-emit-worker-state-mlc-codegen-codegen-concurrent-gc-ml-1044421100"></a>
### emit_worker

```ml
function emit_worker(state)
```

Emit a persistent native worker waiting on an auto-reset event between cycles.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the private worker loop. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L1225)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-enabled-function-enabled-state-mlc-codegen-codegen-concurrent-gc-ml-1973447018"></a>
### enabled

```ml
function enabled(state)
```

Test whether this image uses the optional Windows background collector.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state containing the target heap configuration. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L35)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-ensure-data-function-ensure-data-state-mlc-codegen-codegen-concurrent-gc-ml-2106950210"></a>
### ensure_data

```ml
function ensure_data(state)
```

Materialize the private collector context, event handles and deletion-log storage once.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving data and BSS labels. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L41)

<a id="constant-constant-mlc-codegen-codegen-concurrent-gc-heap-lock-depth-const-heap-lock-depth-208-mlc-codegen-codegen-concurrent-gc-ml-313737406"></a>
### HEAP_LOCK_DEPTH

```ml
const HEAP_LOCK_DEPTH = 208
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L13)

<a id="constant-constant-mlc-codegen-codegen-concurrent-gc-satb-capacity-const-satb-capacity-1048576-mlc-codegen-codegen-concurrent-gc-ml-35798459"></a>
### SATB_CAPACITY

```ml
const SATB_CAPACITY = 1048576
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L12)

<a id="function-function-mlc-codegen-codegen-concurrent-gc-satb-capacity-function-satb-capacity-state-mlc-codegen-codegen-concurrent-gc-ml-2026097214"></a>
### satb_capacity

```ml
function satb_capacity(state)
```

Return deletion-log capacity in qwords, clamped before byte-to-entry conversion.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state containing the optional diagnostic byte limit. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_concurrent_gc.ml#L17)
