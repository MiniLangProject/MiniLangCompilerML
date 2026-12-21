# `mlc.codegen.codegen_core.CgState`

[Home](README.md) · [Source file](File-mlc-codegen-codegen-core-ml-528695596.md)

<a id="struct-struct-mlc-codegen-codegen-core-cgstate-struct-cgstate-mlc-codegen-codegen-core-ml-2139355928"></a>
## CgState

```ml
struct CgState
```

Complete mutable state threaded through every backend emission function. Collection fields use indexed/capacity-backed representations on hot paths.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L35)

## Members

<a id="field-field-mlc-codegen-codegen-core-cgstate-cold-block-stack-cold-block-stack-mlc-codegen-codegen-core-ml-993020703"></a>
### _cold_block_stack

```ml
_cold_block_stack
```

Cold block stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L233)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-root-rec-off-current-root-rec-off-mlc-codegen-codegen-core-ml-1076754375"></a>
### _current_root_rec_off

```ml
_current_root_rec_off
```

Current root rec off associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L221)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-root-static-qwords-current-root-static-qwords-mlc-codegen-codegen-core-ml-526326183"></a>
### _current_root_static_qwords

```ml
_current_root_static_qwords
```

Current root static qwords associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L223)

<a id="field-field-mlc-codegen-codegen-core-cgstate-debug-current-function-debug-current-function-mlc-codegen-codegen-core-ml-770057378"></a>
### _debug_current_function

```ml
_debug_current_function = ""
```

Active emitted function; semantic bridges must use their local lowering.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L333)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-reg-live-expr-temp-reg-live-mlc-codegen-codegen-core-ml-1092112787"></a>
### _expr_temp_reg_live

```ml
_expr_temp_reg_live
```

Expr temp reg live associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L227)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-reg-live-by-reg-expr-temp-reg-live-by-reg-mlc-codegen-codegen-core-ml-221282943"></a>
### _expr_temp_reg_live_by_reg

```ml
_expr_temp_reg_live_by_reg
```

Expr temp reg live by reg associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L229)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-reg-order-expr-temp-reg-order-mlc-codegen-codegen-core-ml-604185373"></a>
### _expr_temp_reg_order

```ml
_expr_temp_reg_order
```

Expr temp reg order associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L225)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-reg-reserved-expr-temp-reg-reserved-mlc-codegen-codegen-core-ml-1161986019"></a>
### _expr_temp_reg_reserved

```ml
_expr_temp_reg_reserved
```

Expr temp reg reserved associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L231)

<a id="field-field-mlc-codegen-codegen-core-cgstate-float-loop-disabled-float-loop-disabled-mlc-codegen-codegen-core-ml-497029837"></a>
### _float_loop_disabled

```ml
_float_loop_disabled
```

Suppress the region hook while emitting its ordinary fallback.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L305)

<a id="field-field-mlc-codegen-codegen-core-cgstate-float-loop-raw-base-float-loop-raw-base-mlc-codegen-codegen-core-ml-1988022493"></a>
### _float_loop_raw_base

```ml
_float_loop_raw_base
```

Private raw-number arena beyond every publishable expression root.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L299)

<a id="field-field-mlc-codegen-codegen-core-cgstate-float-loop-raw-size-float-loop-raw-size-mlc-codegen-codegen-core-ml-1133159645"></a>
### _float_loop_raw_size

```ml
_float_loop_raw_size
```

Bytes reserved for bounded transactional float-loop state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L301)

<a id="field-field-mlc-codegen-codegen-core-cgstate-float-loop-sites-float-loop-sites-mlc-codegen-codegen-core-ml-1084166915"></a>
### _float_loop_sites

```ml
_float_loop_sites
```

Supported lexical while sites belonging to the active function frame.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L303)

<a id="field-field-mlc-codegen-codegen-core-cgstate-global-owner-file-global-owner-file-mlc-codegen-codegen-core-ml-1537112657"></a>
### _global_owner_file

```ml
_global_owner_file
```

Global owner file associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L263)

<a id="field-field-mlc-codegen-codegen-core-cgstate-inline-call-stack-inline-call-stack-mlc-codegen-codegen-core-ml-1778522559"></a>
### _inline_call_stack

```ml
_inline_call_stack
```

Inline call stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L237)

<a id="field-field-mlc-codegen-codegen-core-cgstate-inline-emitted-bytes-inline-emitted-bytes-mlc-codegen-codegen-core-ml-29198759"></a>
### _inline_emitted_bytes

```ml
_inline_emitted_bytes
```

Inline emitted bytes associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L239)

<a id="field-field-mlc-codegen-codegen-core-cgstate-inline-param-stack-inline-param-stack-mlc-codegen-codegen-core-ml-48385819"></a>
### _inline_param_stack

```ml
_inline_param_stack
```

Inline param stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L235)

<a id="field-field-mlc-codegen-codegen-core-cgstate-module-init-active-module-init-active-mlc-codegen-codegen-core-ml-1828102383"></a>
### _module_init_active

```ml
_module_init_active
```

Module init active associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L259)

<a id="field-field-mlc-codegen-codegen-core-cgstate-module-init-active-file-module-init-active-file-mlc-codegen-codegen-core-ml-995593119"></a>
### _module_init_active_file

```ml
_module_init_active_file
```

Module init active file associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L261)

<a id="field-field-mlc-codegen-codegen-core-cgstate-module-init-status-labels-module-init-status-labels-mlc-codegen-codegen-core-ml-254256469"></a>
### _module_init_status_labels

```ml
_module_init_status_labels
```

Module init status labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L265)

<a id="field-field-mlc-codegen-codegen-core-cgstate-abstract-classes-abstract-classes-mlc-codegen-codegen-core-ml-1888202573"></a>
### abstract_classes

```ml
abstract_classes
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L292)

<a id="field-field-mlc-codegen-codegen-core-cgstate-analysis-mode-analysis-mode-mlc-codegen-codegen-core-ml-1892412971"></a>
### analysis_mode

```ml
analysis_mode
```

Analysis mode associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L197)

<a id="field-field-mlc-codegen-codegen-core-cgstate-asm-asm-mlc-codegen-codegen-core-ml-1491427983"></a>
### asm

```ml
asm
```

Asm associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L59)

<a id="field-field-mlc-codegen-codegen-core-cgstate-binding-id-binding-id-mlc-codegen-codegen-core-ml-1867614257"></a>
### binding_id

```ml
binding_id
```

Binding id associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L95)

<a id="field-field-mlc-codegen-codegen-core-cgstate-break-stack-break-stack-mlc-codegen-codegen-core-ml-1394174107"></a>
### break_stack

```ml
break_stack
```

Break stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L69)

<a id="field-field-mlc-codegen-codegen-core-cgstate-bss-bss-mlc-codegen-codegen-core-ml-976545931"></a>
### bss

```ml
bss
```

Bss associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L63)

<a id="field-field-mlc-codegen-codegen-core-cgstate-builtin-global-labels-builtin-global-labels-mlc-codegen-codegen-core-ml-248736255"></a>
### builtin_global_labels

```ml
builtin_global_labels
```

Builtin global labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L137)

<a id="field-field-mlc-codegen-codegen-core-cgstate-builtin-specs-builtin-specs-mlc-codegen-codegen-core-ml-329746143"></a>
### builtin_specs

```ml
builtin_specs
```

Builtin specs associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L135)

<a id="field-field-mlc-codegen-codegen-core-cgstate-builtin-static-obj-labels-builtin-static-obj-labels-mlc-codegen-codegen-core-ml-790278303"></a>
### builtin_static_obj_labels

```ml
builtin_static_obj_labels
```

Builtin static obj labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L147)

<a id="field-field-mlc-codegen-codegen-core-cgstate-call-indirect-count-call-indirect-count-mlc-codegen-codegen-core-ml-2119111663"></a>
### call_indirect_count

```ml
call_indirect_count
```

Call indirect count associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L155)

<a id="field-field-mlc-codegen-codegen-core-cgstate-call-profile-call-profile-mlc-codegen-codegen-core-ml-1519264663"></a>
### call_profile

```ml
call_profile
```

Call profile associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L51)

<a id="field-field-mlc-codegen-codegen-core-cgstate-call-temp-base-call-temp-base-mlc-codegen-codegen-core-ml-1215044337"></a>
### call_temp_base

```ml
call_temp_base
```

Call temp base associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L217)

<a id="field-field-mlc-codegen-codegen-core-cgstate-call-total-count-call-total-count-mlc-codegen-codegen-core-ml-715405665"></a>
### call_total_count

```ml
call_total_count
```

Call total count associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L153)

<a id="field-field-mlc-codegen-codegen-core-cgstate-callprof-entries-callprof-entries-mlc-codegen-codegen-core-ml-408289363"></a>
### callprof_entries

```ml
callprof_entries
```

Callprof entries associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L157)

<a id="field-field-mlc-codegen-codegen-core-cgstate-callprof-index-callprof-index-mlc-codegen-codegen-core-ml-1607163355"></a>
### callprof_index

```ml
callprof_index
```

Callprof index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L159)

<a id="field-field-mlc-codegen-codegen-core-cgstate-callprof-n-callprof-n-mlc-codegen-codegen-core-ml-1668446111"></a>
### callprof_n

```ml
callprof_n
```

Callprof n associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L163)

<a id="field-field-mlc-codegen-codegen-core-cgstate-callprof-name-labels-callprof-name-labels-mlc-codegen-codegen-core-ml-1580467261"></a>
### callprof_name_labels

```ml
callprof_name_labels
```

Callprof name labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L161)

<a id="field-field-mlc-codegen-codegen-core-cgstate-class-ancestors-class-ancestors-mlc-codegen-codegen-core-ml-1131106703"></a>
### class_ancestors

```ml
class_ancestors
```

Qualified class name to ancestor names.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L287)

<a id="field-field-mlc-codegen-codegen-core-cgstate-class-bases-class-bases-mlc-codegen-codegen-core-ml-514017107"></a>
### class_bases

```ml
class_bases
```

Qualified class name to direct base class.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L285)

<a id="field-field-mlc-codegen-codegen-core-cgstate-class-constructor-arities-class-constructor-arities-mlc-codegen-codegen-core-ml-1682779607"></a>
### class_constructor_arities

```ml
class_constructor_arities
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L294)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-alias-file-current-alias-file-mlc-codegen-codegen-core-ml-725327736"></a>
### current_alias_file

```ml
current_alias_file = ""
```

Source file whose import-alias scope is active while naming is resolved.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L335)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-env-root-off-current-env-root-off-mlc-codegen-codegen-core-ml-848647703"></a>
### current_env_root_off

```ml
current_env_root_off
```

Current env root off associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L185)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-file-prefix-current-file-prefix-mlc-codegen-codegen-core-ml-1750218151"></a>
### current_file_prefix

```ml
current_file_prefix
```

Current file prefix associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L111)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-fn-boxed-names-current-fn-boxed-names-mlc-codegen-codegen-core-ml-829703319"></a>
### current_fn_boxed_names

```ml
current_fn_boxed_names
```

Current fn boxed names associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L181)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-fn-env-index-current-fn-env-index-mlc-codegen-codegen-core-ml-1832794165"></a>
### current_fn_env_index

```ml
current_fn_env_index
```

Current fn env index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L183)

<a id="field-field-mlc-codegen-codegen-core-cgstate-current-qname-prefix-current-qname-prefix-mlc-codegen-codegen-core-ml-1962095445"></a>
### current_qname_prefix

```ml
current_qname_prefix
```

Current qname prefix associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L109)

<a id="field-field-mlc-codegen-codegen-core-cgstate-data-data-mlc-codegen-codegen-core-ml-1572418539"></a>
### data

```ml
data
```

Backing data owned by `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L61)

<a id="field-field-mlc-codegen-codegen-core-cgstate-dbg-line-starts-dbg-line-starts-mlc-codegen-codegen-core-ml-1365178319"></a>
### dbg_line_starts

```ml
dbg_line_starts
```

Dbg line starts associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L175)

<a id="field-field-mlc-codegen-codegen-core-cgstate-dead-functions-dead-functions-mlc-codegen-codegen-core-ml-1685603823"></a>
### dead_functions

```ml
dead_functions
```

Immutable whole-program proof of source-unreferenced function names.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L283)

<a id="field-field-mlc-codegen-codegen-core-cgstate-decl-site-bindings-decl-site-bindings-mlc-codegen-codegen-core-ml-483045621"></a>
### decl_site_bindings

```ml
decl_site_bindings
```

Decl site bindings associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L255)

<a id="field-field-mlc-codegen-codegen-core-cgstate-diagnostics-diagnostics-mlc-codegen-codegen-core-ml-1739972551"></a>
### diagnostics

```ml
diagnostics
```

Diagnostics associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L151)

<a id="field-field-mlc-codegen-codegen-core-cgstate-emitted-helpers-emitted-helpers-mlc-codegen-codegen-core-ml-583503047"></a>
### emitted_helpers

```ml
emitted_helpers
```

Emitted helpers associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L89)

<a id="field-field-mlc-codegen-codegen-core-cgstate-enum-ids-enum-ids-mlc-codegen-codegen-core-ml-2013339927"></a>
### enum_ids

```ml
enum_ids
```

Enum ids associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L79)

<a id="field-field-mlc-codegen-codegen-core-cgstate-enum-ids-index-enum-ids-index-mlc-codegen-codegen-core-ml-395559953"></a>
### enum_ids_index

```ml
enum_ids_index
```

Enum ids index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L207)

<a id="field-field-mlc-codegen-codegen-core-cgstate-enum-variants-enum-variants-mlc-codegen-codegen-core-ml-1894729303"></a>
### enum_variants

```ml
enum_variants
```

Enum variants associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L77)

<a id="field-field-mlc-codegen-codegen-core-cgstate-enum-variants-index-enum-variants-index-mlc-codegen-codegen-core-ml-1463747807"></a>
### enum_variants_index

```ml
enum_variants_index
```

Enum variants index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L205)

<a id="field-field-mlc-codegen-codegen-core-cgstate-errprop-suppression-errprop-suppression-mlc-codegen-codegen-core-ml-45486431"></a>
### errprop_suppression

```ml
errprop_suppression
```

Errprop suppression associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L171)

<a id="field-field-mlc-codegen-codegen-core-cgstate-errprop-sync-depth-errprop-sync-depth-mlc-codegen-codegen-core-ml-2013591327"></a>
### errprop_sync_depth

```ml
errprop_sync_depth
```

Errprop sync depth associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L173)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-base-expr-temp-base-mlc-codegen-codegen-core-ml-722322695"></a>
### expr_temp_base

```ml
expr_temp_base
```

Expr temp base associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L177)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-max-expr-temp-max-mlc-codegen-codegen-core-ml-35834363"></a>
### expr_temp_max

```ml
expr_temp_max
```

Expr temp max associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L219)

<a id="field-field-mlc-codegen-codegen-core-cgstate-expr-temp-top-expr-temp-top-mlc-codegen-codegen-core-ml-278652735"></a>
### expr_temp_top

```ml
expr_temp_top
```

Expr temp top associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L179)

<a id="field-field-mlc-codegen-codegen-core-cgstate-ext-widebuf-labels-ext-widebuf-labels-mlc-codegen-codegen-core-ml-1345219663"></a>
### ext_widebuf_labels

```ml
ext_widebuf_labels
```

Ext widebuf labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L253)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-abi-structs-extern-abi-structs-mlc-codegen-codegen-core-ml-2012425343"></a>
### extern_abi_structs

```ml
extern_abi_structs
```

Extern abi structs associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L45)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-global-labels-extern-global-labels-mlc-codegen-codegen-core-ml-824226583"></a>
### extern_global_labels

```ml
extern_global_labels
```

Extern global labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L139)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-sig-index-extern-sig-index-mlc-codegen-codegen-core-ml-1164465629"></a>
### extern_sig_index

```ml
extern_sig_index
```

Extern sig index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L213)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-sigs-extern-sigs-mlc-codegen-codegen-core-ml-1205527963"></a>
### extern_sigs

```ml
extern_sigs
```

Extern sigs associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L43)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-static-obj-labels-extern-static-obj-labels-mlc-codegen-codegen-core-ml-1438939129"></a>
### extern_static_obj_labels

```ml
extern_static_obj_labels
```

Extern static obj labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L149)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-structs-extern-structs-mlc-codegen-codegen-core-ml-1793615933"></a>
### extern_structs

```ml
extern_structs
```

Extern structs associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L47)

<a id="field-field-mlc-codegen-codegen-core-cgstate-extern-stub-labels-extern-stub-labels-mlc-codegen-codegen-core-ml-1030537913"></a>
### extern_stub_labels

```ml
extern_stub_labels
```

Extern stub labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L141)

<a id="field-field-mlc-codegen-codegen-core-cgstate-field-write-contracts-field-write-contracts-mlc-codegen-codegen-core-ml-802141587"></a>
### field_write_contracts

```ml
field_write_contracts
```

Validated field stores keyed by member name, and constructors by arity.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L309)

<a id="field-field-mlc-codegen-codegen-core-cgstate-file-prefix-map-file-prefix-map-mlc-codegen-codegen-core-ml-1325618887"></a>
### file_prefix_map

```ml
file_prefix_map
```

File prefix map associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L113)

<a id="field-field-mlc-codegen-codegen-core-cgstate-filename-filename-mlc-codegen-codegen-core-ml-617792241"></a>
### filename

```ml
filename
```

Filename associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L39)

<a id="field-field-mlc-codegen-codegen-core-cgstate-func-frame-size-func-frame-size-mlc-codegen-codegen-core-ml-870841691"></a>
### func_frame_size

```ml
func_frame_size
```

Func frame size associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L169)

<a id="field-field-mlc-codegen-codegen-core-cgstate-func-global-map-func-global-map-mlc-codegen-codegen-core-ml-142341191"></a>
### func_global_map

```ml
func_global_map
```

Func global map associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L105)

<a id="field-field-mlc-codegen-codegen-core-cgstate-func-global-map-index-func-global-map-index-mlc-codegen-codegen-core-ml-433919895"></a>
### func_global_map_index

```ml
func_global_map_index
```

Func global map index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L191)

<a id="field-field-mlc-codegen-codegen-core-cgstate-func-globals-func-globals-mlc-codegen-codegen-core-ml-1995370697"></a>
### func_globals

```ml
func_globals
```

Func globals associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L103)

<a id="field-field-mlc-codegen-codegen-core-cgstate-func-ret-label-func-ret-label-mlc-codegen-codegen-core-ml-1949570421"></a>
### func_ret_label

```ml
func_ret_label
```

Func ret label associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L167)

<a id="field-field-mlc-codegen-codegen-core-cgstate-function-codegen-name-map-function-codegen-name-map-mlc-codegen-codegen-core-ml-652813071"></a>
### function_codegen_name_map

```ml
function_codegen_name_map
```

Function codegen name map associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L195)

<a id="field-field-mlc-codegen-codegen-core-cgstate-function-global-labels-function-global-labels-mlc-codegen-codegen-core-ml-991344963"></a>
### function_global_labels

```ml
function_global_labels
```

Function global labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L131)

<a id="field-field-mlc-codegen-codegen-core-cgstate-function-local-ids-function-local-ids-mlc-codegen-codegen-core-ml-1896792313"></a>
### function_local_ids

```ml
function_local_ids
```

Function local ids associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L257)

<a id="field-field-mlc-codegen-codegen-core-cgstate-function-locals-function-locals-mlc-codegen-codegen-core-ml-1481375079"></a>
### function_locals

```ml
function_locals
```

Function locals associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L107)

<a id="field-field-mlc-codegen-codegen-core-cgstate-function-static-obj-labels-function-static-obj-labels-mlc-codegen-codegen-core-ml-382208033"></a>
### function_static_obj_labels

```ml
function_static_obj_labels
```

Function static obj labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L143)

<a id="field-field-mlc-codegen-codegen-core-cgstate-global-binding-contracts-global-binding-contracts-mlc-codegen-codegen-core-ml-1769159777"></a>
### global_binding_contracts

```ml
global_binding_contracts
```

Type contracts indexed by qualified module storage name.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L307)

<a id="field-field-mlc-codegen-codegen-core-cgstate-global-slots-global-slots-mlc-codegen-codegen-core-ml-978148893"></a>
### global_slots

```ml
global_slots
```

Global slots associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L97)

<a id="field-field-mlc-codegen-codegen-core-cgstate-globals-globals-mlc-codegen-codegen-core-ml-177096271"></a>
### globals

```ml
globals
```

Globals associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L99)

<a id="field-field-mlc-codegen-codegen-core-cgstate-heap-config-heap-config-mlc-codegen-codegen-core-ml-644603631"></a>
### heap_config

```ml
heap_config
```

Heap config associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L49)

<a id="field-field-mlc-codegen-codegen-core-cgstate-import-alias-index-import-alias-index-mlc-codegen-codegen-core-ml-631561985"></a>
### import_alias_index

```ml
import_alias_index
```

Import alias index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L215)

<a id="field-field-mlc-codegen-codegen-core-cgstate-import-aliases-import-aliases-mlc-codegen-codegen-core-ml-188295167"></a>
### import_aliases

```ml
import_aliases
```

Import aliases associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L41)

<a id="field-field-mlc-codegen-codegen-core-cgstate-imports-imports-mlc-codegen-codegen-core-ml-853271119"></a>
### imports

```ml
imports
```

Imports associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L57)

<a id="field-field-mlc-codegen-codegen-core-cgstate-in-function-in-function-mlc-codegen-codegen-core-ml-2100415467"></a>
### in_function

```ml
in_function
```

In function associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L101)

<a id="field-field-mlc-codegen-codegen-core-cgstate-indirect-struct-contracts-indirect-struct-contracts-mlc-codegen-codegen-core-ml-775092095"></a>
### indirect_struct_contracts

```ml
indirect_struct_contracts
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L310)

<a id="field-field-mlc-codegen-codegen-core-cgstate-inline-only-functions-inline-only-functions-mlc-codegen-codegen-core-ml-860078815"></a>
### inline_only_functions

```ml
inline_only_functions
```

Inline only functions associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L249)

<a id="field-field-mlc-codegen-codegen-core-cgstate-interface-implementers-interface-implementers-mlc-codegen-codegen-core-ml-1997267129"></a>
### interface_implementers

```ml
interface_implementers
```

Qualified interface name to implementing struct/class names.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L289)

<a id="field-field-mlc-codegen-codegen-core-cgstate-interface-names-interface-names-mlc-codegen-codegen-core-ml-336076171"></a>
### interface_names

```ml
interface_names
```

Declared interface names, including interfaces with no implementers.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L291)

<a id="field-field-mlc-codegen-codegen-core-cgstate-is-elf-target-is-elf-target-mlc-codegen-codegen-core-ml-583036047"></a>
### is_elf_target

```ml
is_elf_target
```

Whether `CgState.is_elf_target` indicates linux target.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L273)

<a id="field-field-mlc-codegen-codegen-core-cgstate-is-windows-subsystem-is-windows-subsystem-mlc-codegen-codegen-core-ml-772601695"></a>
### is_windows_subsystem

```ml
is_windows_subsystem
```

Whether `CgState.is_windows_subsystem` indicates windows subsystem.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L165)

<a id="field-field-mlc-codegen-codegen-core-cgstate-known-int-names-known-int-names-mlc-codegen-codegen-core-ml-2091869711"></a>
### known_int_names

```ml
known_int_names
```

Known int names associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L243)

<a id="field-field-mlc-codegen-codegen-core-cgstate-known-numeric-value-types-known-numeric-value-types-mlc-codegen-codegen-core-ml-1688349927"></a>
### known_numeric_value_types

```ml
known_numeric_value_types
```

Stronger facts consumed explicitly by new numeric lowering only.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L297)

<a id="field-field-mlc-codegen-codegen-core-cgstate-known-value-types-known-value-types-mlc-codegen-codegen-core-ml-1246710971"></a>
### known_value_types

```ml
known_value_types
```

Known value types associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L245)

<a id="field-field-mlc-codegen-codegen-core-cgstate-label-id-label-id-mlc-codegen-codegen-core-ml-895800375"></a>
### label_id

```ml
label_id
```

Label id associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L85)

<a id="field-field-mlc-codegen-codegen-core-cgstate-library-exports-library-exports-mlc-codegen-codegen-core-ml-2107177771"></a>
### library_exports

```ml
library_exports
```

Native export records: public symbol, generated text label, code size.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L314)

<a id="field-field-mlc-codegen-codegen-core-cgstate-library-mode-library-mode-mlc-codegen-codegen-core-ml-1930077921"></a>
### library_mode

```ml
library_mode
```

Whether this image is a loadable library with a returning initialization entry.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L312)

<a id="field-field-mlc-codegen-codegen-core-cgstate-library-specs-library-specs-mlc-codegen-codegen-core-ml-1489386555"></a>
### library_specs

```ml
library_specs
```

Source and ABI metadata retained for native wrappers and the C header.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L316)

<a id="field-field-mlc-codegen-codegen-core-cgstate-loop-index-fast-stack-loop-index-fast-stack-mlc-codegen-codegen-core-ml-1315654287"></a>
### loop_index_fast_stack

```ml
loop_index_fast_stack
```

Loop index fast stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L247)

<a id="field-field-mlc-codegen-codegen-core-cgstate-max-inline-call-args-global-max-inline-call-args-global-mlc-codegen-codegen-core-ml-2023219859"></a>
### max_inline_call_args_global

```ml
max_inline_call_args_global
```

Max inline call args global associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L241)

<a id="field-field-mlc-codegen-codegen-core-cgstate-mem-probe-mem-probe-mlc-codegen-codegen-core-ml-270436295"></a>
### mem_probe

```ml
mem_probe
```

Mem probe associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L55)

<a id="field-field-mlc-codegen-codegen-core-cgstate-method-candidates-method-candidates-mlc-codegen-codegen-core-ml-1047193299"></a>
### method_candidates

```ml
method_candidates
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L295)

<a id="field-field-mlc-codegen-codegen-core-cgstate-mutable-user-functions-mutable-user-functions-mlc-codegen-codegen-core-ml-1597689279"></a>
### mutable_user_functions

```ml
mutable_user_functions
```

Callable globals that can be rebound; their original return contracts are not stable.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L277)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-call-symbols-native-call-symbols-mlc-codegen-codegen-core-ml-1489655423"></a>
### native_call_symbols

```ml
native_call_symbols
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L320)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-data-symbols-native-data-symbols-mlc-codegen-codegen-core-ml-1115507423"></a>
### native_data_symbols

```ml
native_data_symbols
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L319)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-descriptor-imports-native-descriptor-imports-mlc-codegen-codegen-core-ml-339582639"></a>
### native_descriptor_imports

```ml
native_descriptor_imports
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L329)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-dynamic-imports-native-dynamic-imports-mlc-codegen-codegen-core-ml-919800279"></a>
### native_dynamic_imports

```ml
native_dynamic_imports
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L330)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-function-bindings-native-function-bindings-mlc-codegen-codegen-core-ml-443918441"></a>
### native_function_bindings

```ml
native_function_bindings
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L328)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-host-helpers-emitted-native-host-helpers-emitted-mlc-codegen-codegen-core-ml-469639307"></a>
### native_host_helpers_emitted

```ml
native_host_helpers_emitted
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L326)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-host-mode-native-host-mode-mlc-codegen-codegen-core-ml-2030643903"></a>
### native_host_mode

```ml
native_host_mode
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L325)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-imports-native-imports-mlc-codegen-codegen-core-ml-390347023"></a>
### native_imports

```ml
native_imports
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L327)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-module-config-native-module-config-mlc-codegen-codegen-core-ml-1703961393"></a>
### native_module_config

```ml
native_module_config
```

Native module binding metadata; ordinary programs retain empty values.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L318)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-module-mode-native-module-mode-mlc-codegen-codegen-core-ml-878826207"></a>
### native_module_mode

```ml
native_module_mode
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L323)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-semantic-catalog-native-semantic-catalog-mlc-codegen-codegen-core-ml-1190583055"></a>
### native_semantic_catalog

```ml
native_semantic_catalog
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L331)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-semantic-host-native-semantic-host-mlc-codegen-codegen-core-ml-1536669617"></a>
### native_semantic_host

```ml
native_semantic_host
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L324)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-semantic-requests-native-semantic-requests-mlc-codegen-codegen-core-ml-2030327669"></a>
### native_semantic_requests

```ml
native_semantic_requests
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L322)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-threads-possible-native-threads-possible-mlc-codegen-codegen-core-ml-878101539"></a>
### native_threads_possible

```ml
native_threads_possible
```

Native threads possible associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L267)

<a id="field-field-mlc-codegen-codegen-core-cgstate-native-type-slots-native-type-slots-mlc-codegen-codegen-core-ml-1120273375"></a>
### native_type_slots

```ml
native_type_slots
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L321)

<a id="field-field-mlc-codegen-codegen-core-cgstate-nested-user-functions-nested-user-functions-mlc-codegen-codegen-core-ml-238506555"></a>
### nested_user_functions

```ml
nested_user_functions
```

Nested user functions associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L125)

<a id="field-field-mlc-codegen-codegen-core-cgstate-operator-overloads-present-operator-overloads-present-mlc-codegen-codegen-core-ml-1063939867"></a>
### operator_overloads_present

```ml
operator_overloads_present
```

Whether the program declares any user-defined operators.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L275)

<a id="field-field-mlc-codegen-codegen-core-cgstate-polymorphic-classes-polymorphic-classes-mlc-codegen-codegen-core-ml-243090299"></a>
### polymorphic_classes

```ml
polymorphic_classes
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L293)

<a id="field-field-mlc-codegen-codegen-core-cgstate-pruned-inline-functions-pruned-inline-functions-mlc-codegen-codegen-core-ml-1773356663"></a>
### pruned_inline_functions

```ml
pruned_inline_functions
```

Pruned inline functions associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L251)

<a id="field-field-mlc-codegen-codegen-core-cgstate-qualify-cache-qualify-cache-mlc-codegen-codegen-core-ml-475979343"></a>
### qualify_cache

```ml
qualify_cache
```

Qualify cache associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L199)

<a id="field-field-mlc-codegen-codegen-core-cgstate-rdata-rdata-mlc-codegen-codegen-core-ml-1750247495"></a>
### rdata

```ml
rdata
```

Rdata associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L65)

<a id="field-field-mlc-codegen-codegen-core-cgstate-reserved-identifiers-reserved-identifiers-mlc-codegen-codegen-core-ml-922563053"></a>
### reserved_identifiers

```ml
reserved_identifiers
```

Reserved identifiers associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L83)

<a id="field-field-mlc-codegen-codegen-core-cgstate-scalar-structs-scalar-structs-mlc-codegen-codegen-core-ml-933891025"></a>
### scalar_structs

```ml
scalar_structs
```

Proven nonescaping local structs represented by rooted field slots.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L281)

<a id="field-field-mlc-codegen-codegen-core-cgstate-scope-declared-scope-declared-mlc-codegen-codegen-core-ml-1007634773"></a>
### scope_declared

```ml
scope_declared
```

Scope declared associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L93)

<a id="field-field-mlc-codegen-codegen-core-cgstate-scope-declared-index-stack-scope-declared-index-stack-mlc-codegen-codegen-core-ml-1221869181"></a>
### scope_declared_index_stack

```ml
scope_declared_index_stack
```

Scope declared index stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L189)

<a id="field-field-mlc-codegen-codegen-core-cgstate-scope-index-stack-scope-index-stack-mlc-codegen-codegen-core-ml-1962602531"></a>
### scope_index_stack

```ml
scope_index_stack
```

Scope index stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L187)

<a id="field-field-mlc-codegen-codegen-core-cgstate-scope-stack-scope-stack-mlc-codegen-codegen-core-ml-1039237223"></a>
### scope_stack

```ml
scope_stack
```

Scope stack associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L91)

<a id="field-field-mlc-codegen-codegen-core-cgstate-source-source-mlc-codegen-codegen-core-ml-872290225"></a>
### source

```ml
source
```

Source associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L37)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-field-types-struct-field-types-mlc-codegen-codegen-core-ml-984046423"></a>
### struct_field_types

```ml
struct_field_types
```

Struct field types associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L73)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-fields-struct-fields-mlc-codegen-codegen-core-ml-769295967"></a>
### struct_fields

```ml
struct_fields
```

Struct fields associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L71)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-fields-index-struct-fields-index-mlc-codegen-codegen-core-ml-964953815"></a>
### struct_fields_index

```ml
struct_fields_index
```

Struct fields index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L201)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-global-labels-struct-global-labels-mlc-codegen-codegen-core-ml-566087665"></a>
### struct_global_labels

```ml
struct_global_labels
```

Struct global labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L133)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-ids-struct-ids-mlc-codegen-codegen-core-ml-1178253487"></a>
### struct_ids

```ml
struct_ids
```

Struct ids associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L75)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-ids-index-struct-ids-index-mlc-codegen-codegen-core-ml-650404925"></a>
### struct_ids_index

```ml
struct_ids_index
```

Struct ids index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L203)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-methods-struct-methods-mlc-codegen-codegen-core-ml-1433170811"></a>
### struct_methods

```ml
struct_methods
```

Struct methods associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L127)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-methods-index-struct-methods-index-mlc-codegen-codegen-core-ml-1418923049"></a>
### struct_methods_index

```ml
struct_methods_index
```

Struct methods index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L209)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-static-methods-struct-static-methods-mlc-codegen-codegen-core-ml-1756916723"></a>
### struct_static_methods

```ml
struct_static_methods
```

Struct static methods associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L129)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-static-methods-index-struct-static-methods-index-mlc-codegen-codegen-core-ml-113557655"></a>
### struct_static_methods_index

```ml
struct_static_methods_index
```

Struct static methods index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L211)

<a id="field-field-mlc-codegen-codegen-core-cgstate-struct-static-obj-labels-struct-static-obj-labels-mlc-codegen-codegen-core-ml-724662519"></a>
### struct_static_obj_labels

```ml
struct_static_obj_labels
```

Struct static obj labels associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L145)

<a id="field-field-mlc-codegen-codegen-core-cgstate-synchronized-globals-synchronized-globals-mlc-codegen-codegen-core-ml-408175677"></a>
### synchronized_globals

```ml
synchronized_globals
```

Synchronized globals associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L269)

<a id="field-field-mlc-codegen-codegen-core-cgstate-target-target-mlc-codegen-codegen-core-ml-69228077"></a>
### target

```ml
target
```

Target associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L271)

<a id="field-field-mlc-codegen-codegen-core-cgstate-trace-calls-trace-calls-mlc-codegen-codegen-core-ml-507625855"></a>
### trace_calls

```ml
trace_calls
```

Trace calls associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L53)

<a id="field-field-mlc-codegen-codegen-core-cgstate-typeflow-function-typeflow-function-mlc-codegen-codegen-core-ml-190233387"></a>
### typeflow_function

```ml
typeflow_function
```

Function being analyzed before lexical bindings exist, or void during emission.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L279)

<a id="field-field-mlc-codegen-codegen-core-cgstate-typename-enum-by-id-typename-enum-by-id-mlc-codegen-codegen-core-ml-442694963"></a>
### typename_enum_by_id

```ml
typename_enum_by_id
```

Typename enum by id associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L119)

<a id="field-field-mlc-codegen-codegen-core-cgstate-typename-enum-by-qname-typename-enum-by-qname-mlc-codegen-codegen-core-ml-378078007"></a>
### typename_enum_by_qname

```ml
typename_enum_by_qname
```

Typename enum by qname associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L121)

<a id="field-field-mlc-codegen-codegen-core-cgstate-typename-struct-by-id-typename-struct-by-id-mlc-codegen-codegen-core-ml-364376455"></a>
### typename_struct_by_id

```ml
typename_struct_by_id
```

Typename struct by id associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L115)

<a id="field-field-mlc-codegen-codegen-core-cgstate-typename-struct-by-qname-typename-struct-by-qname-mlc-codegen-codegen-core-ml-1749066743"></a>
### typename_struct_by_qname

```ml
typename_struct_by_qname
```

Typename struct by qname associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L117)

<a id="field-field-mlc-codegen-codegen-core-cgstate-used-helpers-used-helpers-mlc-codegen-codegen-core-ml-331095105"></a>
### used_helpers

```ml
used_helpers
```

Used helpers associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L87)

<a id="field-field-mlc-codegen-codegen-core-cgstate-user-function-index-user-function-index-mlc-codegen-codegen-core-ml-1128188351"></a>
### user_function_index

```ml
user_function_index
```

User function index associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L193)

<a id="field-field-mlc-codegen-codegen-core-cgstate-user-functions-user-functions-mlc-codegen-codegen-core-ml-603078413"></a>
### user_functions

```ml
user_functions
```

User functions associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L123)

<a id="field-field-mlc-codegen-codegen-core-cgstate-value-enum-values-value-enum-values-mlc-codegen-codegen-core-ml-1996817439"></a>
### value_enum_values

```ml
value_enum_values
```

Value enum values associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L81)

<a id="field-field-mlc-codegen-codegen-core-cgstate-var-slots-var-slots-mlc-codegen-codegen-core-ml-851708719"></a>
### var_slots

```ml
var_slots
```

Var slots associated with `CgState`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_core.ml#L67)
