# `mlc.asm.AsmBuilder`

[Home](README.md) · [Source file](File-mlc-asm-ml-1368648960.md)

<a id="struct-struct-mlc-asm-asmbuilder-struct-asmbuilder-mlc-asm-ml-58495319"></a>
## AsmBuilder

```ml
struct AsmBuilder
```

Paged instruction stream plus chunked labels, patches and call metadata.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L42)

## Members

<a id="field-field-mlc-asm-asmbuilder-active-chunk-active-chunk-mlc-asm-ml-1925196109"></a>
### active_chunk

```ml
active_chunk
```

Active chunk associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L88)

<a id="field-field-mlc-asm-asmbuilder-active-chunk-index-active-chunk-index-mlc-asm-ml-1386766115"></a>
### active_chunk_index

```ml
active_chunk_index
```

Active chunk index associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L90)

<a id="field-field-mlc-asm-asmbuilder-before-call-live-temps-before-call-live-temps-mlc-asm-ml-408406967"></a>
### before_call_live_temps

```ml
before_call_live_temps
```

Before call live temps associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L74)

<a id="field-field-mlc-asm-asmbuilder-buf-buf-mlc-asm-ml-1512533089"></a>
### buf

```ml
buf
```

Buf associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L44)

<a id="field-field-mlc-asm-asmbuilder-buf-valid-buf-valid-mlc-asm-ml-571993529"></a>
### buf_valid

```ml
buf_valid
```

Buf valid associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L72)

<a id="field-field-mlc-asm-asmbuilder-calls-chunks-calls-chunks-mlc-asm-ml-749416697"></a>
### calls_chunks

```ml
calls_chunks
```

Calls chunks associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L62)

<a id="field-field-mlc-asm-asmbuilder-calls-tail-calls-tail-mlc-asm-ml-1808364553"></a>
### calls_tail

```ml
calls_tail
```

Calls tail associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L64)

<a id="field-field-mlc-asm-asmbuilder-chunk-pages-chunk-pages-mlc-asm-ml-1108671849"></a>
### chunk_pages

```ml
chunk_pages
```

Chunk pages associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L66)

<a id="field-field-mlc-asm-asmbuilder-chunk-size-chunk-size-mlc-asm-ml-1581864071"></a>
### chunk_size

```ml
chunk_size
```

Chunk size associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L70)

<a id="field-field-mlc-asm-asmbuilder-chunk-tail-chunk-tail-mlc-asm-ml-450546197"></a>
### chunk_tail

```ml
chunk_tail
```

Chunk tail associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L68)

<a id="field-field-mlc-asm-asmbuilder-debug-enabled-debug-enabled-mlc-asm-ml-1130606185"></a>
### debug_enabled

```ml
debug_enabled
```

Source locations are recorded only for explicitly requested debug builds.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L96)

<a id="field-field-mlc-asm-asmbuilder-debug-functions-debug-functions-mlc-asm-ml-1198903505"></a>
### debug_functions

```ml
debug_functions
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L98)

<a id="field-field-mlc-asm-asmbuilder-debug-locations-debug-locations-mlc-asm-ml-1129547417"></a>
### debug_locations

```ml
debug_locations
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L97)

<a id="field-field-mlc-asm-asmbuilder-debug-next-id-debug-next-id-mlc-asm-ml-130170305"></a>
### debug_next_id

```ml
debug_next_id
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L99)

<a id="field-field-mlc-asm-asmbuilder-deferred-patches-chunks-deferred-patches-chunks-mlc-asm-ml-2075829621"></a>
### deferred_patches_chunks

```ml
deferred_patches_chunks
```

Deferred patches chunks associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L58)

<a id="field-field-mlc-asm-asmbuilder-deferred-patches-tail-deferred-patches-tail-mlc-asm-ml-1377104573"></a>
### deferred_patches_tail

```ml
deferred_patches_tail
```

Deferred patches tail associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L60)

<a id="field-field-mlc-asm-asmbuilder-forward-branch-forward-branch-mlc-asm-ml-131640329"></a>
### forward_branch

```ml
forward_branch
```

Last forward branch in the current unlabelled straight-line span.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L94)

<a id="field-field-mlc-asm-asmbuilder-label-pos-map-label-pos-map-mlc-asm-ml-1962644617"></a>
### label_pos_map

```ml
label_pos_map
```

Label pos map associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L78)

<a id="field-field-mlc-asm-asmbuilder-labels-labels-mlc-asm-ml-843981347"></a>
### labels

```ml
labels
```

Labels associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L48)

<a id="field-field-mlc-asm-asmbuilder-labels-chunks-labels-chunks-mlc-asm-ml-2019547049"></a>
### labels_chunks

```ml
labels_chunks
```

Labels chunks associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L50)

<a id="field-field-mlc-asm-asmbuilder-labels-tail-labels-tail-mlc-asm-ml-1461714185"></a>
### labels_tail

```ml
labels_tail
```

Labels tail associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L52)

<a id="field-field-mlc-asm-asmbuilder-patches-chunks-patches-chunks-mlc-asm-ml-225921227"></a>
### patches_chunks

```ml
patches_chunks
```

Patches chunks associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L54)

<a id="field-field-mlc-asm-asmbuilder-patches-tail-patches-tail-mlc-asm-ml-179515267"></a>
### patches_tail

```ml
patches_tail
```

Patches tail associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L56)

<a id="field-field-mlc-asm-asmbuilder-peephole-last-jump-peephole-last-jump-mlc-asm-ml-366573497"></a>
### peephole_last_jump

```ml
peephole_last_jump
```

Peephole last jump associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L80)

<a id="field-field-mlc-asm-asmbuilder-peephole-last-push-peephole-last-push-mlc-asm-ml-1049860393"></a>
### peephole_last_push

```ml
peephole_last_push
```

Peephole last push associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L82)

<a id="field-field-mlc-asm-asmbuilder-peephole-prev-jump-patch-peephole-prev-jump-patch-mlc-asm-ml-574724637"></a>
### peephole_prev_jump_patch

```ml
peephole_prev_jump_patch
```

Conditional relocation immediately before an unlabelled near JMP.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L92)

<a id="field-field-mlc-asm-asmbuilder-record-calls-record-calls-mlc-asm-ml-1704893651"></a>
### record_calls

```ml
record_calls
```

Record calls associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L84)

<a id="field-field-mlc-asm-asmbuilder-shared-call-slots-shared-call-slots-mlc-asm-ml-269606753"></a>
### shared_call_slots

```ml
shared_call_slots
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L103)

<a id="field-field-mlc-asm-asmbuilder-shared-data-slots-shared-data-slots-mlc-asm-ml-654110589"></a>
### shared_data_slots

```ml
shared_data_slots
```

Optional FastMaps from data/code labels to local address slots (0 = empty). The module binder owns these qword slots; ordinary encodings stay unchanged.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L102)

<a id="field-field-mlc-asm-asmbuilder-size-size-mlc-asm-ml-648870399"></a>
### size

```ml
size
```

Current logical size of `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L46)

<a id="field-field-mlc-asm-asmbuilder-tracked-helper-map-tracked-helper-map-mlc-asm-ml-615846337"></a>
### tracked_helper_map

```ml
tracked_helper_map
```

Tracked helper map associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L86)

<a id="field-field-mlc-asm-asmbuilder-tracked-helpers-tracked-helpers-mlc-asm-ml-1908449057"></a>
### tracked_helpers

```ml
tracked_helpers
```

Tracked helpers associated with `AsmBuilder`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/asm.ml#L76)
