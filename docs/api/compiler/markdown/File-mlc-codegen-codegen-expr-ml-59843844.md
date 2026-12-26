# `mlc/codegen/codegen_expr.ml`

[Home](README.md) · [Files](Files.md)

Provides the mlc codegen codegen_expr package.

Package: [`mlc.codegen.codegen_expr`](Package-mlc-codegen-codegen-expr-1165427189.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_core.ml` as `core` → [mlc/codegen/codegen_core.ml](File-mlc-codegen-codegen-core-ml-528695596.md)
- `mlc/codegen/codegen_memory.ml` as `mem` → [mlc/codegen/codegen_memory.ml](File-mlc-codegen-codegen-memory-ml-2136639668.md)
- `mlc/codegen/codegen_opt.ml` as `opt` → [mlc/codegen/codegen_opt.ml](File-mlc-codegen-codegen-opt-ml-1574478370.md)
- `mlc/codegen/codegen_runtime.ml` as `rt` → [mlc/codegen/codegen_runtime.ml](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- `mlc/codegen/codegen_scope.ml` as `scope` → [mlc/codegen/codegen_scope.ml](File-mlc-codegen-codegen-scope-ml-1124416197.md)
- `mlc/codegen/codegen_threads.ml` as `th` → [mlc/codegen/codegen_threads.ml](File-mlc-codegen-codegen-threads-ml-1261658982.md)
- `mlc/constants.ml` as `c` → [mlc/constants.ml](File-mlc-constants-ml-1024884042.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/minilang_parser.ml` as `ml` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/native_semantics.ml` as `native_semantics` → [mlc/native_semantics.ml](File-mlc-native-semantics-ml-395883774.md)
- `mlc/shared_runtime.ml` as `shared_runtime` → [mlc/shared_runtime.ml](File-mlc-shared-runtime-ml-786874011.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-codegen-codegen-expr-abi-param-is-double-function-abi-param-is-double-abi-ty-mlc-codegen-codegen-expr-ml-1010111637"></a>
### _abi_param_is_double

```ml
function _abi_param_is_double(abi_ty)
```

Out parameters always carry an address, even when their pointee is double. Keep that pointer in the integer ABI class on every target.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `abi_ty` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12620)

<a id="function-function-mlc-codegen-codegen-expr-abi-param-is-wide-function-abi-param-is-wide-param-mlc-codegen-codegen-expr-ml-1328510296"></a>
### _abi_param_is_wide

```ml
function _abi_param_is_wide(param)
```

Whether an input parameter needs a converted UTF-16 buffer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `param` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13168)

<a id="function-function-mlc-codegen-codegen-expr-abi-ty-to-str-function-abi-ty-to-str-abi-ty-mlc-codegen-codegen-expr-ml-673719793"></a>
### _abi_ty_to_str

```ml
function _abi_ty_to_str(abi_ty)
```

Compatibility wrappers (Python CodegenExpr parity).

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `abi_ty` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12083)

<a id="function-function-mlc-codegen-codegen-expr-alias-lookup-inline-function-alias-lookup-alias-map-key-mlc-codegen-codegen-expr-ml-837732516"></a>
### _alias_lookup

```ml
inline function _alias_lookup(alias_map, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `alias_map` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1292)

<a id="function-function-mlc-codegen-codegen-expr-alias-lookup-array-exact-inline-function-alias-lookup-array-exact-alias-map-key-mlc-codegen-codegen-expr-ml-108088364"></a>
### _alias_lookup_array_exact

```ml
inline function _alias_lookup_array_exact(alias_map, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `alias_map` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1310)

<a id="function-function-mlc-codegen-codegen-expr-alias-target-for-base-function-alias-target-for-base-state-base-mlc-codegen-codegen-expr-ml-677820043"></a>
### _alias_target_for_base

```ml
function _alias_target_for_base(state, base)
```

Lower alias target for base expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1380)

<a id="function-function-mlc-codegen-codegen-expr-apply-import-alias-function-apply-import-alias-state-qname-mlc-codegen-codegen-expr-ml-318875280"></a>
### _apply_import_alias

```ml
function _apply_import_alias(state, qname)
```

Lower apply import alias expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1323)

<a id="function-function-mlc-codegen-codegen-expr-arr-has-str-inline-function-arr-has-str-arr-value-mlc-codegen-codegen-expr-ml-1249794348"></a>
### _arr_has_str

```ml
inline function _arr_has_str(arr, value)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1359)

<a id="function-function-mlc-codegen-codegen-expr-binary-field-bits-function-binary-field-bits-typ-mlc-codegen-codegen-expr-ml-1934594296"></a>
### _binary_field_bits

```ml
function _binary_field_bits(typ)
```

Map fixed-width integer storage names to their bit width, defaulting to 64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `typ` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2119)

<a id="function-function-mlc-codegen-codegen-expr-builtin-label-inline-function-builtin-label-name-mlc-codegen-codegen-expr-ml-1717663613"></a>
### _builtin_label

```ml
inline function _builtin_label(name)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L739)

<a id="function-function-mlc-codegen-codegen-expr-call-args-have-stack-variadic-function-call-args-have-stack-variadic-args-mlc-codegen-codegen-expr-ml-1023336562"></a>
### _call_args_have_stack_variadic

```ml
function _call_args_have_stack_variadic(args)
```

Lower call args have stack variadic expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `args` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13778)

<a id="function-function-mlc-codegen-codegen-expr-cg-expr-try-const-value-function-cg-expr-try-const-value-state-expr-preserve-unary-float-mlc-codegen-codegen-expr-ml-27667210"></a>
### _cg_expr_try_const_value

```ml
function _cg_expr_try_const_value(state, expr, preserve_unary_float)
```

Lower cg expr try const value expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `preserve_unary_float` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1824)

<a id="function-function-mlc-codegen-codegen-expr-coerce-name-inline-function-coerce-name-v-mlc-codegen-codegen-expr-ml-2073764020"></a>
### _coerce_name

```ml
inline function _coerce_name(v)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `v` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L451)

<a id="function-function-mlc-codegen-codegen-expr-compile-symbol-has-inline-function-compile-symbol-has-state-key-mlc-codegen-codegen-expr-ml-1426967752"></a>
### _compile_symbol_has

```ml
inline function _compile_symbol_has(state, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L728)

<a id="function-function-mlc-codegen-codegen-expr-concat-leaf-is-pure-function-concat-leaf-is-pure-state-expr-mlc-codegen-codegen-expr-ml-1384263449"></a>
### _concat_leaf_is_pure

```ml
function _concat_leaf_is_pure(state, expr)
```

Keep a fused concat limited to side-effect-free leaves. A guard miss uses the ordinary two calls, including their exact conversion/error behavior.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5684)

<a id="function-function-mlc-codegen-codegen-expr-contains-nested-fn-function-contains-nested-fn-node-mlc-codegen-codegen-expr-ml-757988883"></a>
### _contains_nested_fn

```ml
function _contains_nested_fn(node)
```

Reports whether contains nested fn.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12569)

<a id="function-function-mlc-codegen-codegen-expr-declared-default-expr-function-declared-default-expr-expr-qname-filename-mlc-codegen-codegen-expr-ml-1053162090"></a>
### _declared_default_expr

```ml
function _declared_default_expr(expr, qname, filename = "")
```

Keep inserted defaults independent of the caller's lexical bindings.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |
| `filename` | `dynamic` | <code>&#34;&#34;</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L137)

<a id="function-function-mlc-codegen-codegen-expr-direct-user-call-enabled-function-direct-user-call-enabled-state-qname-mlc-codegen-codegen-expr-ml-954144962"></a>
### _direct_user_call_enabled

```ml
function _direct_user_call_enabled(state, qname)
```

Lower direct user call enabled expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L10978)

<a id="function-function-mlc-codegen-codegen-expr-emit-auto-errprop-function-emit-auto-errprop-state-mlc-codegen-codegen-expr-ml-1427208816"></a>
### _emit_auto_errprop

```ml
function _emit_auto_errprop(state)
```

Lower emit auto errprop expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12652)

<a id="function-function-mlc-codegen-codegen-expr-emit-auto-errprop-cold-block-function-emit-auto-errprop-cold-block-state-mlc-codegen-codegen-expr-ml-2016839500"></a>
### _emit_auto_errprop_cold_block

```ml
function _emit_auto_errprop_cold_block(state)
```

Lower emit auto errprop cold block expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12714)

<a id="function-function-mlc-codegen-codegen-expr-emit-call-args-eval-recursive-function-emit-call-args-eval-recursive-state-call-args-idx-nargs-base-off-mlc-codegen-codegen-expr-ml-103569979"></a>
### _emit_call_args_eval_recursive

```ml
function _emit_call_args_eval_recursive(state, call_args, idx, nargs, base_off)
```

Lower emit call args eval recursive expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `idx` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |
| `base_off` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14141)

<a id="function-function-mlc-codegen-codegen-expr-emit-concat-strings-function-emit-concat-strings-state-operands-mlc-codegen-codegen-expr-ml-2068311186"></a>
### _emit_concat_strings

```ml
function _emit_concat_strings(state, operands)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `operands` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5712)

<a id="function-function-mlc-codegen-codegen-expr-emit-declared-default-function-emit-declared-default-state-expr-mlc-codegen-codegen-expr-ml-1951193"></a>
### _emit_declared_default

```ml
function _emit_declared_default(state, expr)
```

Borrow the caller's frame and error boundary without its name/type scope.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L147)

<a id="function-function-mlc-codegen-codegen-expr-emit-direct-struct-constructor-function-emit-direct-struct-constructor-state-scallee-sid-call-args-nargs-raw-class-constructor-mlc-codegen-codegen-expr-ml-961718066"></a>
### _emit_direct_struct_constructor

```ml
function _emit_direct_struct_constructor(state, scallee, sid, call_args, nargs, raw_class_constructor)
```

Emit a statically resolved struct construction while preserving field guards.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `scallee` | `dynamic` | — |  |
| `sid` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |
| `raw_class_constructor` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L11149)

<a id="function-function-mlc-codegen-codegen-expr-emit-direct-user-call-function-emit-direct-user-call-state-direct-user-name-call-args-nargs-mlc-codegen-codegen-expr-ml-265201574"></a>
### _emit_direct_user_call

```ml
function _emit_direct_user_call(state, direct_user_name, call_args, nargs)
```

Emit an unguarded direct call selected by the explicit compiler fast-path option.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `direct_user_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L11273)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-array-lit-function-emit-expr-array-lit-state-expr-mlc-codegen-codegen-expr-ml-1916635897"></a>
### _emit_expr_array_lit

```ml
function _emit_expr_array_lit(state, expr)
```

Lower emit expr array lit expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L11977)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-bin-function-emit-expr-bin-state-expr-allow-float-box-elision-allow-float-tree-elision-mlc-codegen-codegen-expr-ml-2141209482"></a>
### _emit_expr_bin

```ml
function _emit_expr_bin(state, expr, allow_float_box_elision, allow_float_tree_elision)
```

Emit binary operators, preserving left-to-right effects and routing dynamic type/error cases through the same helpers used by the reference compiler.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `allow_float_box_elision` | `dynamic` | — |  |
| `allow_float_tree_elision` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L6113)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-bool-function-emit-expr-bool-state-expr-mlc-codegen-codegen-expr-ml-1473250299"></a>
### _emit_expr_bool

```ml
function _emit_expr_bool(state, expr)
```

Lower emit expr bool expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3395)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-call-function-emit-expr-call-state-expr-skip-thread-method-false-mlc-codegen-codegen-expr-ml-813044451"></a>
### _emit_expr_call

```ml
function _emit_expr_call(state, expr, skip_thread_method = false)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `skip_thread_method` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L7505)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-call-early-builtins-function-emit-expr-call-early-builtins-state-callee-raw-name-call-args-nargs-mlc-codegen-codegen-expr-ml-1199270435"></a>
### _emit_expr_call_early_builtins

```ml
function _emit_expr_call_early_builtins(state, callee, raw_name, call_args, nargs)
```

Emit direct native builtin calls before trying generic dispatch.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `raw_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L8429)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-call-generic-function-emit-expr-call-generic-state-cal-callee-raw-name-call-args-nargs-member-runtime-raw-class-constructor-mlc-codegen-codegen-expr-ml-1900961708"></a>
### _emit_expr_call_generic

```ml
function _emit_expr_call_generic(state, cal, callee, raw_name, call_args, nargs, member_runtime, raw_class_constructor)
```

Select constructor, direct-call, extern, or indirect-call lowering for a generic call.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `cal` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `raw_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |
| `member_runtime` | `dynamic` | — |  |
| `raw_class_constructor` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L10987)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-coalesce-function-emit-expr-coalesce-state-expr-mlc-codegen-codegen-expr-ml-825042161"></a>
### _emit_expr_coalesce

```ml
function _emit_expr_coalesce(state, expr)
```

Lower emit expr coalesce expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2980)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-index-function-emit-expr-index-state-expr-mlc-codegen-codegen-expr-ml-871640929"></a>
### _emit_expr_index

```ml
function _emit_expr_index(state, expr)
```

Lower emit expr index expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3979)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-inline-asm-function-emit-expr-inline-asm-state-expr-mlc-codegen-codegen-expr-ml-335182089"></a>
### _emit_expr_inline_asm

```ml
function _emit_expr_inline_asm(state, expr)
```

Lower a typed symbolic x64 block into the shared native instruction emitter.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2649)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-is-type-function-emit-expr-is-type-state-expr-mlc-codegen-codegen-expr-ml-359244241"></a>
### _emit_expr_is_type

```ml
function _emit_expr_is_type(state, expr)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3426)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-member-function-emit-expr-member-state-expr-mlc-codegen-codegen-expr-ml-911124331"></a>
### _emit_expr_member

```ml
function _emit_expr_member(state, expr)
```

Lower emit expr member expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3729)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-num-function-emit-expr-num-state-expr-mlc-codegen-codegen-expr-ml-1983028885"></a>
### _emit_expr_num

```ml
function _emit_expr_num(state, expr)
```

Lower emit expr num expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3372)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-safe-call-function-emit-expr-safe-call-state-expr-mlc-codegen-codegen-expr-ml-1000404641"></a>
### _emit_expr_safe_call

```ml
function _emit_expr_safe_call(state, expr)
```

Lower emit expr safe call expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3015)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-safe-member-function-emit-expr-safe-member-state-expr-mlc-codegen-codegen-expr-ml-1807199021"></a>
### _emit_expr_safe_member

```ml
function _emit_expr_safe_member(state, expr)
```

Lower emit expr safe member expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2993)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-str-function-emit-expr-str-state-expr-mlc-codegen-codegen-expr-ml-1516643885"></a>
### _emit_expr_str

```ml
function _emit_expr_str(state, expr)
```

Lower emit expr str expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3402)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-type-guard-function-emit-expr-type-guard-state-expr-failure-mlc-codegen-codegen-expr-ml-2074418190"></a>
### _emit_expr_type_guard

```ml
function _emit_expr_type_guard(state, expr, failure = "")
```

Emit a type contract, optionally skipping a pending store on mismatch.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `failure` | `dynamic` | <code>&#34;&#34;</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3269)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-unary-function-emit-expr-unary-state-expr-mlc-codegen-codegen-expr-ml-1385790597"></a>
### _emit_expr_unary

```ml
function _emit_expr_unary(state, expr)
```

Lower emit expr unary expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4148)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-unsupported-function-emit-expr-unsupported-state-expr-k-mlc-codegen-codegen-expr-ml-1192983288"></a>
### _emit_expr_unsupported

```ml
function _emit_expr_unsupported(state, expr, k)
```

Lower emit expr unsupported expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `k` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12050)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-var-function-emit-expr-var-state-expr-mlc-codegen-codegen-expr-ml-1466870729"></a>
### _emit_expr_var

```ml
function _emit_expr_var(state, expr)
```

Lower emit expr var expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3712)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-voidlit-function-emit-expr-voidlit-state-expr-mlc-codegen-codegen-expr-ml-950400181"></a>
### _emit_expr_voidlit

```ml
function _emit_expr_voidlit(state, expr)
```

Lower emit expr voidlit expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3411)

<a id="function-function-mlc-codegen-codegen-expr-emit-extern-arg-to-native-function-emit-extern-arg-to-native-state-abi-ty-fail-label-pos-source-off-buffer-off-mlc-codegen-codegen-expr-ml-715350886"></a>
### _emit_extern_arg_to_native

```ml
function _emit_extern_arg_to_native(state, abi_ty, fail_label, pos, source_off, buffer_off)
```

Lower emit extern arg to native expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `abi_ty` | `dynamic` | — |  |
| `fail_label` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |
| `source_off` | `dynamic` | — |  |
| `buffer_off` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12726)

<a id="function-function-mlc-codegen-codegen-expr-emit-extern-call-function-emit-extern-call-state-call-node-args-out-kind-out-name-pos-mlc-codegen-codegen-expr-ml-14918519"></a>
### _emit_extern_call

```ml
function _emit_extern_call(state, call_node, args, out_kind, out_name, pos)
```

Marshal one MiniLang call frame to the declared native ABI. Managed roots remain published across the call and out-values are normalized on return.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `call_node` | `dynamic` | — |  |
| `args` | `dynamic` | — |  |
| `out_kind` | `dynamic` | — |  |
| `out_name` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13176)

<a id="function-function-mlc-codegen-codegen-expr-emit-extern-out-from-stack-function-emit-extern-out-from-stack-state-abi-ty-stack-off-pos-mlc-codegen-codegen-expr-ml-1941186936"></a>
### _emit_extern_out_from_stack

```ml
function _emit_extern_out_from_stack(state, abi_ty, stack_off, pos)
```

Lower emit extern out from stack expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `abi_ty` | `dynamic` | — |  |
| `stack_off` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13115)

<a id="function-function-mlc-codegen-codegen-expr-emit-extern-ret-from-native-function-emit-extern-ret-from-native-state-abi-ty-fail-label-pos-mlc-codegen-codegen-expr-ml-1961782407"></a>
### _emit_extern_ret_from_native

```ml
function _emit_extern_ret_from_native(state, abi_ty, fail_label, pos)
```

Lower emit extern ret from native expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `abi_ty` | `dynamic` | — |  |
| `fail_label` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12892)

<a id="function-function-mlc-codegen-codegen-expr-emit-float-parent-without-child-box-function-emit-float-parent-without-child-box-state-expr-mlc-codegen-codegen-expr-ml-248070417"></a>
### _emit_float_parent_without_child_box

```ml
function _emit_float_parent_without_child_box(state, expr)
```

Elide one numeric child's box for an actual-float parent operand. Deeper operands keep ordinary rooted evaluation. Raw XMM0 exists only after that boundary and until parent materialization; it never crosses a call.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5535)

<a id="function-function-mlc-codegen-codegen-expr-emit-float-tree-function-emit-float-tree-state-expr-mlc-codegen-codegen-expr-ml-1721941701"></a>
### _emit_float_tree

```ml
function _emit_float_tree(state, expr)
```

Materialize once at a bounded arithmetic root, or compare its raw operands. Every local leaf must be an actual float. Any leaf or intermediate miss uses the existing expression path, including its integer, Error and GC behavior.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5400)

<a id="function-function-mlc-codegen-codegen-expr-emit-float-tree-normalize-function-emit-float-tree-normalize-state-l-slow-mlc-codegen-codegen-expr-ml-1905399404"></a>
### _emit_float_tree_normalize

```ml
function _emit_float_tree_normalize(state, l_slow)
```

Keep an intermediate raw only if normal materialization would remain float. Exact integers restart the original pure expression before bits are lost. Unordered results remain floats, just as they do in the scalar normalizer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `l_slow` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5346)

<a id="function-function-mlc-codegen-codegen-expr-emit-float-tree-raw-function-emit-float-tree-raw-state-expr-save-depth-l-slow-normalize-mlc-codegen-codegen-expr-ml-43741181"></a>
### _emit_float_tree_raw

```ml
function _emit_float_tree_raw(state, expr, save_depth, l_slow, normalize)
```

Evaluate an accepted tree in XMM0, preserving source order and parentheses. Only XMM4/5 hold pending left results. No raw value enters a stack root or survives a call; ordinary leaf loads and conversions cannot allocate.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `save_depth` | `dynamic` | — |  |
| `l_slow` | `dynamic` | — |  |
| `normalize` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5371)

<a id="function-function-mlc-codegen-codegen-expr-emit-generic-call-builtin-cases-function-emit-generic-call-builtin-cases-state-callee-raw-name-call-args-nargs-call-args-base-mlc-codegen-codegen-expr-ml-88256487"></a>
### _emit_generic_call_builtin_cases

```ml
function _emit_generic_call_builtin_cases(state, callee, raw_name, call_args, nargs, call_args_base)
```

Lower emit generic call builtin cases expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `raw_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |
| `call_args_base` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L9974)

<a id="function-function-mlc-codegen-codegen-expr-emit-indirect-callable-call-function-emit-indirect-callable-call-state-cal-callee-raw-name-call-args-nargs-call-args-base-skip-call-args-eval-mlc-codegen-codegen-expr-ml-1902005148"></a>
### _emit_indirect_callable_call

```ml
function _emit_indirect_callable_call(state, cal, callee, raw_name, call_args, nargs, call_args_base, skip_call_args_eval)
```

Emit the runtime-tag dispatch shared by first-class and member callables.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `cal` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `raw_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |
| `call_args_base` | `dynamic` | — |  |
| `skip_call_args_eval` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L11362)

<a id="function-function-mlc-codegen-codegen-expr-emit-indirect-struct-guards-function-emit-indirect-struct-guards-state-nargs-base-failure-node-mlc-codegen-codegen-expr-ml-408604516"></a>
### _emit_indirect_struct_guards

```ml
function _emit_indirect_struct_guards(state, nargs, base, failure, node)
```

Validate the arguments of a first-class struct constructor.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |
| `failure` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3229)

<a id="function-function-mlc-codegen-codegen-expr-emit-inline-call-function-emit-inline-call-state-callee-args-mlc-codegen-codegen-expr-ml-2085079347"></a>
### _emit_inline_call

```ml
function _emit_inline_call(state, callee, args)
```

Lower emit inline call expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `args` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13822)

<a id="function-function-mlc-codegen-codegen-expr-emit-known-float-binop-function-emit-known-float-binop-state-expr-mlc-codegen-codegen-expr-ml-840624601"></a>
### _emit_known_float_binop

```ml
function _emit_known_float_binop(state, expr)
```

Lower emit known float binop expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5207)

<a id="function-function-mlc-codegen-codegen-expr-emit-known-int-binop-function-emit-known-int-binop-state-op-lhs-ok-lhs-const-rhs-ok-rhs-const-mlc-codegen-codegen-expr-ml-1410301729"></a>
### _emit_known_int_binop

```ml
function _emit_known_int_binop(state, op, lhs_ok, lhs_const, rhs_ok, rhs_const)
```

Lower emit known int binop expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `op` | `dynamic` | — |  |
| `lhs_ok` | `dynamic` | — |  |
| `lhs_const` | `dynamic` | — |  |
| `rhs_ok` | `dynamic` | — |  |
| `rhs_const` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4945)

<a id="function-function-mlc-codegen-codegen-expr-emit-make-error-const-function-emit-make-error-const-state-code-message-mlc-codegen-codegen-expr-ml-556272336"></a>
### _emit_make_error_const

```ml
function _emit_make_error_const(state, code, message)
```

Lower emit make error const expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `code` | `dynamic` | — |  |
| `message` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12635)

<a id="function-function-mlc-codegen-codegen-expr-emit-method-candidate-search-function-emit-method-candidate-search-state-candidates-first-last-fid-fail-label-mlc-codegen-codegen-expr-ml-110727952"></a>
### _emit_method_candidate_search

```ml
function _emit_method_candidate_search(state, candidates, first, last, fid, fail_label)
```

Lower emit expr call expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `candidates` | `dynamic` | — |  |
| `first` | `dynamic` | — |  |
| `last` | `dynamic` | — |  |
| `fid` | `dynamic` | — |  |
| `fail_label` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L7482)

<a id="function-function-mlc-codegen-codegen-expr-emit-native-call-function-emit-native-call-state-args-pos-mlc-codegen-codegen-expr-ml-247957701"></a>
### _emit_native_call

```ml
function _emit_native_call(state, args, pos)
```

Emit an indirect call while retaining the original managed argument roots.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state for the call site. |
| `args` | `dynamic` | — | AST arguments containing the address, signature and native arguments. |
| `pos` | `dynamic` | — | Source offset used when reporting argument conversion failures. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L877)

<a id="function-function-mlc-codegen-codegen-expr-emit-native-callback-ret-lresult-function-emit-native-callback-ret-lresult-state-l-zero-l-done-mlc-codegen-codegen-expr-ml-1354735082"></a>
### _emit_native_callback_ret_lresult

```ml
function _emit_native_callback_ret_lresult(state, l_zero, l_done)
```

Lower emit native callback ret lresult expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `l_zero` | `dynamic` | — |  |
| `l_done` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1025)

<a id="function-function-mlc-codegen-codegen-expr-emit-native-callback-wndproc-function-emit-native-callback-wndproc-state-fn-qn-mlc-codegen-codegen-expr-ml-1808900834"></a>
### _emit_native_callback_wndproc

```ml
function _emit_native_callback_wndproc(state, fn_qn)
```

Emit a Windows window-procedure bridge for a managed callback.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state for the bridge. |
| `fn_qn` | `dynamic` | — | Qualified name of the managed callback. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1183)

<a id="function-function-mlc-codegen-codegen-expr-emit-native-scalar-check-function-emit-native-scalar-check-state-ty-invalid-mlc-codegen-codegen-expr-ml-512704934"></a>
### _emit_native_scalar_check

```ml
function _emit_native_scalar_check(state, ty, invalid)
```

Validate that a native scalar fits the declared ABI and MiniLang representation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state with the converted scalar in RAX. |
| `ty` | `dynamic` | — | Scalar ABI type declared by the native signature. |
| `invalid` | `dynamic` | — | Label reached when the scalar is outside the supported range. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L852)

<a id="function-function-mlc-codegen-codegen-expr-emit-native-value-helper-call-function-emit-native-value-helper-call-state-callee-raw-name-call-args-nargs-mlc-codegen-codegen-expr-ml-1858423327"></a>
### _emit_native_value_helper_call

```ml
function _emit_native_value_helper_call(state, callee, raw_name, call_args, nargs)
```

Lower emit native value helper call expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `raw_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L10839)

<a id="function-function-mlc-codegen-codegen-expr-emit-operator-overload-function-emit-operator-overload-state-op-symbol-operands-node-mlc-codegen-codegen-expr-ml-1607236390"></a>
### _emit_operator_overload

```ml
function _emit_operator_overload(state, op_symbol, operands, node)
```

Emit a resolved operator through the ordinary direct-call/inlining path.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `op_symbol` | `dynamic` | — |  |
| `operands` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4556)

<a id="function-function-mlc-codegen-codegen-expr-emit-packed-i32-access-function-emit-packed-i32-access-state-args-store-mlc-codegen-codegen-expr-ml-817048640"></a>
### _emit_packed_i32_access

```ml
function _emit_packed_i32_access(state, args, store)
```

Lower emit expr call early builtins expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `args` | `dynamic` | — |  |
| `store` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L8347)

<a id="function-function-mlc-codegen-codegen-expr-emit-std-math-roundlike-intrinsic-function-emit-std-math-roundlike-intrinsic-state-callee-name-arg-mlc-codegen-codegen-expr-ml-983075872"></a>
### _emit_std_math_roundlike_intrinsic

```ml
function _emit_std_math_roundlike_intrinsic(state, callee_name, arg)
```

Lower emit std math roundlike intrinsic expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `callee_name` | `dynamic` | — |  |
| `arg` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1996)

<a id="function-function-mlc-codegen-codegen-expr-emit-struct-field-index-dispatch-function-emit-struct-field-index-dispatch-state-field-struct-id-reg-out-reg-ok-label-fail-label-tag-mlc-codegen-codegen-expr-ml-1144660167"></a>
### _emit_struct_field_index_dispatch

```ml
function _emit_struct_field_index_dispatch(state, field, struct_id_reg, out_reg, ok_label, fail_label, tag)
```

Lower emit struct field index dispatch expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `field` | `dynamic` | — |  |
| `struct_id_reg` | `dynamic` | — |  |
| `out_reg` | `dynamic` | — |  |
| `ok_label` | `dynamic` | — |  |
| `fail_label` | `dynamic` | — |  |
| `tag` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1650)

<a id="function-function-mlc-codegen-codegen-expr-emit-typed-array-copy-function-emit-typed-array-copy-state-value-code-typ-mlc-codegen-codegen-expr-ml-2028900231"></a>
### _emit_typed_array_copy

```ml
function _emit_typed_array_copy(state, value, code, typ)
```

Copy a source array into an independently checked typed array.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |
| `code` | `dynamic` | — |  |
| `typ` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3172)

<a id="function-function-mlc-codegen-codegen-expr-emit-typed-array-test-function-emit-typed-array-test-state-value-code-negated-false-mlc-codegen-codegen-expr-ml-579147686"></a>
### _emit_typed_array_test

```ml
function _emit_typed_array_test(state, value, code, negated = false)
```

Test the invariant element contract stored in the object's header.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |
| `code` | `dynamic` | — |  |
| `negated` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3148)

<a id="function-function-mlc-codegen-codegen-expr-emit-typed-native-callback-function-emit-typed-native-callback-state-fn-qn-sig-mlc-codegen-codegen-expr-ml-24252467"></a>
### _emit_typed_native_callback

```ml
function _emit_typed_native_callback(state, fn_qn, sig)
```

Lower emit native callback wndproc expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `fn_qn` | `dynamic` | — |  |
| `sig` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1048)

<a id="function-function-mlc-codegen-codegen-expr-emit-typeof-literal-check-function-emit-typeof-literal-check-state-arg-lit-mlc-codegen-codegen-expr-ml-639357807"></a>
### _emit_typeof_literal_check

```ml
function _emit_typeof_literal_check(state, arg, lit)
```

Emit a direct `typeof(<arg>) == "<lit>"` check: value tag and, for pointer types, object-type checks replace the fn_typeof call and the generic equality cascade.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |
| `arg` | `dynamic` | — | Value supplied for `arg`. |
| `lit` | `dynamic` | — | Value supplied for `lit`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L6018)

<a id="function-function-mlc-codegen-codegen-expr-expr-has-this-function-expr-has-this-ex-mlc-codegen-codegen-expr-ml-920096598"></a>
### _expr_has_this

```ml
function _expr_has_this(ex)
```

Lower expr has this expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12352)

<a id="function-function-mlc-codegen-codegen-expr-expr-heap-cfg-bool-function-expr-heap-cfg-bool-state-key-defaultv-mlc-codegen-codegen-expr-ml-1543416824"></a>
### _expr_heap_cfg_bool

```ml
function _expr_heap_cfg_bool(state, key, defaultv)
```

Lower expr heap cfg bool expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |
| `defaultv` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L10964)

<a id="function-function-mlc-codegen-codegen-expr-expr-to-qualname-function-expr-to-qualname-state-expr-mlc-codegen-codegen-expr-ml-757175447"></a>
### _expr_to_qualname

```ml
function _expr_to_qualname(state, expr)
```

Lower expr to qualname expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1602)

<a id="function-function-mlc-codegen-codegen-expr-extern-dll-base-function-extern-dll-base-dll-is-linux-mlc-codegen-codegen-expr-ml-205980928"></a>
### _extern_dll_base

```ml
function _extern_dll_base(dll, is_linux)
```

Lower extern dll base expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `dll` | `dynamic` | — |  |
| `is_linux` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12612)

<a id="function-function-mlc-codegen-codegen-expr-extern-iat-label-function-extern-iat-label-dll-sym-is-linux-mlc-codegen-codegen-expr-ml-590011265"></a>
### _extern_iat_label

```ml
function _extern_iat_label(dll, sym, is_linux)
```

Lower extern iat label expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `dll` | `dynamic` | — |  |
| `sym` | `dynamic` | — |  |
| `is_linux` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12629)

<a id="function-function-mlc-codegen-codegen-expr-extern-sig-get-function-extern-sig-get-state-qname-mlc-codegen-codegen-expr-ml-218103376"></a>
### _extern_sig_get

```ml
function _extern_sig_get(state, qname)
```

Lower extern sig get expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1630)

<a id="function-function-mlc-codegen-codegen-expr-extern-struct-get-function-extern-struct-get-state-qname-mlc-codegen-codegen-expr-ml-689162256"></a>
### _extern_struct_get

```ml
function _extern_struct_get(state, qname)
```

Lower extern struct get expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2092)

<a id="function-function-mlc-codegen-codegen-expr-filter-expr-list-separator-artifacts-function-filter-expr-list-separator-artifacts-items-mlc-codegen-codegen-expr-ml-1341294507"></a>
### _filter_expr_list_separator_artifacts

```ml
function _filter_expr_list_separator_artifacts(items)
```

Lower filter expr list separator artifacts expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2292)

<a id="function-function-mlc-codegen-codegen-expr-float-child-local-leaves-function-float-child-local-leaves-state-expr-depth-mlc-codegen-codegen-expr-ml-1885696922"></a>
### _float_child_local_leaves

```ml
function _float_child_local_leaves(state, expr, depth)
```

Collect bounded, call-free numeric candidates for runtime guards. A number? fact permits void and is not a numeric guarantee. Every collected local is checked before evaluating the guarded expression.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `depth` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5493)

<a id="function-function-mlc-codegen-codegen-expr-float-tree-plan-function-float-tree-plan-state-expr-depth-mlc-codegen-codegen-expr-ml-567425388"></a>
### _float_tree_plan

```ml
function _float_tree_plan(state, expr, depth)
```

Plan a bounded float-only tree without changing the ordinary type facts. Returns [unique locals, arithmetic node count, pending right-subtree saves], or 0 when the tree cannot use the guarded, call-free expression path.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `depth` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5297)

<a id="function-function-mlc-codegen-codegen-expr-fn-uses-this-function-fn-uses-this-fn-node-mlc-codegen-codegen-expr-ml-1106344302"></a>
### _fn_uses_this

```ml
function _fn_uses_this(fn_node)
```

Lower fn uses this expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn_node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12551)

<a id="function-function-mlc-codegen-codegen-expr-function-wants-inline-function-function-wants-inline-fn-operator-overloads-present-false-mlc-codegen-codegen-expr-ml-2126380097"></a>
### _function_wants_inline

```ml
function _function_wants_inline(fn, operator_overloads_present = false)
```

Lower function wants inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |
| `operator_overloads_present` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13714)

<a id="function-function-mlc-codegen-codegen-expr-has-any-global-prefix-function-has-any-global-prefix-state-base-mlc-codegen-codegen-expr-ml-1707511383"></a>
### _has_any_global_prefix

```ml
function _has_any_global_prefix(state, base)
```

Reports whether has any global prefix.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L633)

<a id="function-function-mlc-codegen-codegen-expr-has-global-prefix-function-has-global-prefix-state-name-mlc-codegen-codegen-expr-ml-237481325"></a>
### _has_global_prefix

```ml
function _has_global_prefix(state, name)
```

Reports whether has global prefix.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12301)

<a id="function-function-mlc-codegen-codegen-expr-ia-byte-store-function-ia-byte-store-text-mlc-codegen-codegen-expr-ml-1580041532"></a>
### _ia_byte_store

```ml
function _ia_byte_store(text)
```

Decode byte[buffer.data+index] in unsafe assembly.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2446)

<a id="function-function-mlc-codegen-codegen-expr-ia-dword-memory-function-ia-dword-memory-text-mlc-codegen-codegen-expr-ml-529139988"></a>
### _ia_dword_memory

```ml
function _ia_dword_memory(text)
```

Parse a typed inline-assembly dword memory operand.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2456)

<a id="function-function-mlc-codegen-codegen-expr-ia-emit-value-function-ia-emit-value-state-ty-optional-off-mlc-codegen-codegen-expr-ml-1909150380"></a>
### _ia_emit_value

```ml
function _ia_emit_value(state, ty, optional, off)
```

Convert a scratch slot back into a MiniLang value in RAX.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ty` | `dynamic` | — |  |
| `optional` | `dynamic` | — |  |
| `off` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2513)

<a id="function-function-mlc-codegen-codegen-expr-ia-error-function-ia-error-state-message-mlc-codegen-codegen-expr-ml-1261189309"></a>
### _ia_error

```ml
function _ia_error(state, message)
```

Report an inline-asm contract error without leaving a partial result.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `message` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2402)

<a id="function-function-mlc-codegen-codegen-expr-ia-has-flow-state-function-ia-has-flow-state-states-pos-written-mlc-codegen-codegen-expr-ml-910225504"></a>
### _ia_has_flow_state

```ml
function _ia_has_flow_state(states, pos, written)
```

Check whether assembly control-flow analysis has visited this state.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `states` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |
| `written` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2577)

<a id="function-function-mlc-codegen-codegen-expr-ia-has-text-function-ia-has-text-items-value-mlc-codegen-codegen-expr-ml-1265583398"></a>
### _ia_has_text

```ml
function _ia_has_text(items, value)
```

Test membership in the small inline-assembly label lists.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2536)

<a id="function-function-mlc-codegen-codegen-expr-ia-imm-function-ia-imm-text-mlc-codegen-codegen-expr-ml-669304714"></a>
### _ia_imm

```ml
function _ia_imm(text)
```

Parse an immediate only when the entire operand is an integer literal.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2433)

<a id="function-function-mlc-codegen-codegen-expr-ia-is-jump-function-ia-is-jump-op-mlc-codegen-codegen-expr-ml-128960198"></a>
### _ia_is_jump

```ml
function _ia_is_jump(op)
```

Recognize supported block-local jumps.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2556)

<a id="function-function-mlc-codegen-codegen-expr-ia-is-setcc-function-ia-is-setcc-op-mlc-codegen-codegen-expr-ml-2109267828"></a>
### _ia_is_setcc

```ml
function _ia_is_setcc(op)
```

Recognize inline-assembly conditional set instructions.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2570)

<a id="function-function-mlc-codegen-codegen-expr-ia-jump-cc-function-ia-jump-cc-op-mlc-codegen-codegen-expr-ml-200644450"></a>
### _ia_jump_cc

```ml
function _ia_jump_cc(op)
```

Translate a conditional source jump to an assembler condition code.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2562)

<a id="function-function-mlc-codegen-codegen-expr-ia-kind-function-ia-kind-ty-optional-mlc-codegen-codegen-expr-ml-1047621968"></a>
### _ia_kind

```ml
function _ia_kind(ty, optional)
```

Classify the machine representation of a typed operand.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ty` | `dynamic` | — |  |
| `optional` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2410)

<a id="function-function-mlc-codegen-codegen-expr-ia-label-index-function-ia-label-index-expr-name-mlc-codegen-codegen-expr-ml-1932470055"></a>
### _ia_label_index

```ml
function _ia_label_index(expr, name)
```

Return the instruction position of a block-local label.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2545)

<a id="function-function-mlc-codegen-codegen-expr-ia-load-gpr-function-ia-load-gpr-state-expr-base-name-reg-pinned-mlc-codegen-codegen-expr-ml-367075265"></a>
### _ia_load_gpr

```ml
function _ia_load_gpr(state, expr, base, name, reg, pinned)
```

Load a symbolic integer/value operand into a scratch GPR.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `reg` | `dynamic` | — |  |
| `pinned` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2475)

<a id="function-function-mlc-codegen-codegen-expr-ia-pinned-reg-function-ia-pinned-reg-pinned-name-mlc-codegen-codegen-expr-ml-595192422"></a>
### _ia_pinned_reg

```ml
function _ia_pinned_reg(pinned, name)
```

Find the register pinned to an inline-assembly operand.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pinned` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2466)

<a id="function-function-mlc-codegen-codegen-expr-ia-reload-pinned-function-ia-reload-pinned-state-expr-base-pinned-mlc-codegen-codegen-expr-ml-961722352"></a>
### _ia_reload_pinned

```ml
function _ia_reload_pinned(state, expr, base, pinned)
```

Reload pinned registers after a cooperative safepoint.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |
| `pinned` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2503)

<a id="function-function-mlc-codegen-codegen-expr-ia-result-flow-error-function-ia-result-flow-error-expr-mlc-codegen-codegen-expr-ml-1731704118"></a>
### _ia_result_flow_error

```ml
function _ia_result_flow_error(expr)
```

Check that result is initialized on every reachable path through the block.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2586)

<a id="function-function-mlc-codegen-codegen-expr-ia-store-gpr-function-ia-store-gpr-state-expr-base-name-reg-pinned-mlc-codegen-codegen-expr-ml-1758818295"></a>
### _ia_store_gpr

```ml
function _ia_store_gpr(state, expr, base, name, reg, pinned)
```

Store a symbolic output from a scratch GPR.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `reg` | `dynamic` | — |  |
| `pinned` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2493)

<a id="function-function-mlc-codegen-codegen-expr-ia-sym-function-ia-sym-expr-name-mlc-codegen-codegen-expr-ml-370942007"></a>
### _ia_sym

```ml
function _ia_sym(expr, name)
```

Return [index, type, optional, mode] for a symbolic asm operand.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2419)

<a id="function-function-mlc-codegen-codegen-expr-inline-call-eligible-function-inline-call-eligible-fn-mlc-codegen-codegen-expr-ml-1842661879"></a>
### _inline_call_eligible

```ml
function _inline_call_eligible(fn)
```

Lower inline call eligible expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13805)

<a id="function-function-mlc-codegen-codegen-expr-inline-collect-expr-stats-function-inline-collect-expr-stats-ex-stats-mlc-codegen-codegen-expr-ml-986013263"></a>
### _inline_collect_expr_stats

```ml
function _inline_collect_expr_stats(ex, stats)
```

Lower inline collect expr stats expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ex` | `dynamic` | — |  |
| `stats` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13493)

<a id="function-function-mlc-codegen-codegen-expr-inline-collect-stmt-list-stats-function-inline-collect-stmt-list-stats-stmts-stats-mlc-codegen-codegen-expr-ml-2145714289"></a>
### _inline_collect_stmt_list_stats

```ml
function _inline_collect_stmt_list_stats(stmts, stats)
```

Lower inline collect stmt list stats expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `stmts` | `dynamic` | — |  |
| `stats` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13537)

<a id="function-function-mlc-codegen-codegen-expr-inline-collect-stmt-stats-function-inline-collect-stmt-stats-st-stats-mlc-codegen-codegen-expr-ml-217400541"></a>
### _inline_collect_stmt_stats

```ml
function _inline_collect_stmt_stats(st, stats)
```

Lower inline collect stmt stats expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |
| `stats` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13548)

<a id="function-function-mlc-codegen-codegen-expr-inline-declared-type-fact-function-inline-declared-type-fact-state-raw-type-fn-mlc-codegen-codegen-expr-ml-2142444005"></a>
### _inline_declared_type_fact

```ml
function _inline_declared_type_fact(state, raw_type, fn)
```

Lower inline declared type fact expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `raw_type` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13789)

<a id="function-function-mlc-codegen-codegen-expr-inline-float-leaf-function-inline-float-leaf-leaf-params-mlc-codegen-codegen-expr-ml-1047303187"></a>
### _inline_float_leaf

```ml
function _inline_float_leaf(leaf, params)
```

Report whether a leaf is a float literal or a declared float parameter.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `leaf` | `dynamic` | — |  |
| `params` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13655)

<a id="function-function-mlc-codegen-codegen-expr-inline-float-temporary-return-function-inline-float-temporary-return-fn-operator-overloads-present-mlc-codegen-codegen-expr-ml-1104912705"></a>
### _inline_float_temporary_return

```ml
function _inline_float_temporary_return(fn, operator_overloads_present)
```

Fuse one private float temporary into a guarded two-operation return tree. The shared float-tree emitter validates tags and replays Value operations when an intermediate result normalizes to an integer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |
| `operator_overloads_present` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13665)

<a id="function-function-mlc-codegen-codegen-expr-inline-numeric-bin-function-inline-numeric-bin-expr-names-mlc-codegen-codegen-expr-ml-243823476"></a>
### _inline_numeric_bin

```ml
function _inline_numeric_bin(expr, names)
```

Recognize a pure two-leaf integer expression in a typed inline helper.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `names` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L13630)

<a id="function-function-mlc-codegen-codegen-expr-intflow-name-has-function-intflow-name-has-arr-name-mlc-codegen-codegen-expr-ml-326076909"></a>
### _intflow_name_has

```ml
function _intflow_name_has(arr, name)
```

Lower intflow name has expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4274)

<a id="function-function-mlc-codegen-codegen-expr-is-current-localish-name-function-is-current-localish-name-state-name-mlc-codegen-codegen-expr-ml-1422143"></a>
### _is_current_localish_name

```ml
function _is_current_localish_name(state, name)
```

Reports whether is current localish name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1369)

<a id="function-function-mlc-codegen-codegen-expr-is-expr-list-separator-artifact-function-is-expr-list-separator-artifact-ex-mlc-codegen-codegen-expr-ml-1185540350"></a>
### _is_expr_list_separator_artifact

```ml
function _is_expr_list_separator_artifact(ex)
```

Reports whether is expr list separator artifact.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2280)

<a id="function-function-mlc-codegen-codegen-expr-is-instance-method-qname-function-is-instance-method-qname-state-qname-mlc-codegen-codegen-expr-ml-1989414416"></a>
### _is_instance_method_qname

```ml
function _is_instance_method_qname(state, qname)
```

Reports whether is instance method qname.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12311)

<a id="function-function-mlc-codegen-codegen-expr-is-int-no-bool-inline-function-is-int-no-bool-v-mlc-codegen-codegen-expr-ml-1740716338"></a>
### _is_int_no_bool

```ml
inline function _is_int_no_bool(v)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `v` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L445)

<a id="function-function-mlc-codegen-codegen-expr-is-number-no-bool-inline-function-is-number-no-bool-v-mlc-codegen-codegen-expr-ml-617520384"></a>
### _is_number_no_bool

```ml
inline function _is_number_no_bool(v)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `v` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L437)

<a id="function-function-mlc-codegen-codegen-expr-member-base-shadowed-function-member-base-shadowed-state-expr-mlc-codegen-codegen-expr-ml-645740863"></a>
### _member_base_shadowed

```ml
function _member_base_shadowed(state, expr)
```

Keep member reads dynamic when a local or parameter shadows a declaration.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1398)

<a id="function-function-mlc-codegen-codegen-expr-method-map-get-inline-function-method-map-get-map-arr-method-name-mlc-codegen-codegen-expr-ml-1123945021"></a>
### _method_map_get

```ml
inline function _method_map_get(map_arr, method_name)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `map_arr` | `dynamic` | — |  |
| `method_name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L583)

<a id="function-function-mlc-codegen-codegen-expr-modern-constructor-block-function-modern-constructor-block-state-body-shadows-global-names-in-function-namespace-prefix-mlc-codegen-codegen-expr-ml-551704391"></a>
### _modern_constructor_block

```ml
function _modern_constructor_block(state, body, shadows, global_names, in_function, namespace_prefix)
```

Track lexical bindings while validating constructor expressions in statement blocks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `body` | `dynamic` | — |  |
| `shadows` | `dynamic` | — |  |
| `global_names` | `dynamic` | — |  |
| `in_function` | `dynamic` | — |  |
| `namespace_prefix` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14458)

<a id="function-function-mlc-codegen-codegen-expr-modern-constructor-children-function-modern-constructor-children-node-mlc-codegen-codegen-expr-ml-17051045"></a>
### _modern_constructor_children

```ml
function _modern_constructor_children(node)
```

The Modern constructor marker must be checked before dead branches and short-circuit operands are discarded. The traversal only tracks lexical name shadowing; the established resolver still chooses the actual type.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14359)

<a id="function-function-mlc-codegen-codegen-expr-modern-constructor-expression-function-modern-constructor-expression-state-node-shadows-mlc-codegen-codegen-expr-ml-1711782255"></a>
### _modern_constructor_expression

```ml
function _modern_constructor_expression(state, node, shadows)
```

Validate and clear Modern constructor markers while walking an expression tree.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |
| `shadows` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14380)

<a id="function-function-mlc-codegen-codegen-expr-modern-constructor-function-function-modern-constructor-function-state-fn-shadows-mlc-codegen-codegen-expr-ml-419586071"></a>
### _modern_constructor_function

```ml
function _modern_constructor_function(state, fn, shadows)
```

Check constructor expressions with a callable's namespace, parameters and global bindings.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |
| `shadows` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14426)

<a id="function-function-mlc-codegen-codegen-expr-modern-constructor-globals-function-modern-constructor-globals-body-names-mlc-codegen-codegen-expr-ml-1380222727"></a>
### _modern_constructor_globals

```ml
function _modern_constructor_globals(body, names)
```

Collect explicit global declarations through a callable's nested control-flow blocks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `names` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14401)

<a id="function-function-mlc-codegen-codegen-expr-named-array-get-inline-function-named-array-get-arr-key-mlc-codegen-codegen-expr-ml-1881086926"></a>
### _named_array_get

```ml
inline function _named_array_get(arr, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L467)

<a id="function-function-mlc-codegen-codegen-expr-named-int-get-inline-function-named-int-get-arr-key-defaultv-mlc-codegen-codegen-expr-ml-696397625"></a>
### _named_int_get

```ml
inline function _named_int_get(arr, key, defaultv)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |
| `defaultv` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L483)

<a id="function-function-mlc-codegen-codegen-expr-native-callback-resolve-user-fn-function-native-callback-resolve-user-fn-state-ex-mlc-codegen-codegen-expr-ml-2104517683"></a>
### _native_callback_resolve_user_fn

```ml
function _native_callback_resolve_user_fn(state, ex)
```

Resolve a callback expression to a qualified user-function name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code-generation state with the current namespace and import aliases. |
| `ex` | `dynamic` | — | AST expression naming the callback function. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1007)

<a id="function-function-mlc-codegen-codegen-expr-native-signature-function-native-signature-expr-callback-mlc-codegen-codegen-expr-ml-469551863"></a>
### _native_signature

```ml
function _native_signature(expr, callback)
```

Lower native callback resolve user fn expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `callback` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L828)

<a id="function-function-mlc-codegen-codegen-expr-next-lid-inline-function-next-lid-state-mlc-codegen-codegen-expr-ml-1245044263"></a>
### _next_lid

```ml
inline function _next_lid(state)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L799)

<a id="function-function-mlc-codegen-codegen-expr-normalize-declared-call-args-function-normalize-declared-call-args-expr-fn-implicit-mlc-codegen-codegen-expr-ml-715104241"></a>
### _normalize_declared_call_args

```ml
function _normalize_declared_call_args(expr, fn, implicit)
```

Lower normalize declared call args expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |
| `implicit` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L337)

<a id="function-function-mlc-codegen-codegen-expr-oop-arr-has-function-oop-arr-has-items-wanted-mlc-codegen-codegen-expr-ml-1678777066"></a>
### _oop_arr_has

```ml
function _oop_arr_has(items, wanted)
```

Lower emit expr is type expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |
| `wanted` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3418)

<a id="function-function-mlc-codegen-codegen-expr-operator-declared-type-fact-function-operator-declared-type-fact-state-raw-type-owner-qname-node-mlc-codegen-codegen-expr-ml-573527031"></a>
### _operator_declared_type_fact

```ml
function _operator_declared_type_fact(state, raw_type, owner_qname, node)
```

Resolve a signature type in its declaration's namespace, including calls and inline expansions emitted in a different package.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `raw_type` | `dynamic` | — |  |
| `owner_qname` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4442)

<a id="function-function-mlc-codegen-codegen-expr-opt-builtin-name-is-direct-function-opt-builtin-name-is-direct-state-name-mlc-codegen-codegen-expr-ml-306695367"></a>
### _opt_builtin_name_is_direct

```ml
function _opt_builtin_name_is_direct(state, name)
```

Identify a builtin without callable/name rebinding. Function-wide analysis runs before local bindings exist, so consult its owning function as well.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4571)

<a id="function-function-mlc-codegen-codegen-expr-opt-builtin-tofloat-arg-function-opt-builtin-tofloat-arg-state-ex-mlc-codegen-codegen-expr-ml-914158551"></a>
### _opt_builtin_tofloat_arg

```ml
function _opt_builtin_tofloat_arg(state, ex)
```

Return a direct toFloat operand without treating captured errors as numbers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4592)

<a id="function-function-mlc-codegen-codegen-expr-opt-const-nonnegative-int-function-opt-const-nonnegative-int-state-ex-mlc-codegen-codegen-expr-ml-1783933275"></a>
### _opt_const_nonnegative_int

```ml
function _opt_const_nonnegative_int(state, ex)
```

Lower opt const nonnegative int expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4294)

<a id="function-function-mlc-codegen-codegen-expr-opt-const-nonzero-number-function-opt-const-nonzero-number-state-ex-ordered-false-mlc-codegen-codegen-expr-ml-1413985738"></a>
### _opt_const_nonzero_number

```ml
function _opt_const_nonzero_number(state, ex, ordered = false)
```

Lower opt const nonzero number expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |
| `ordered` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4285)

<a id="function-function-mlc-codegen-codegen-expr-opt-emit-const-value-function-opt-emit-const-value-state-value-mlc-codegen-codegen-expr-ml-1769433631"></a>
### _opt_emit_const_value

```ml
function _opt_emit_const_value(state, value)
```

Lower opt emit const value expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14108)

<a id="function-function-mlc-codegen-codegen-expr-opt-emit-known-index-function-opt-emit-known-index-state-expr-plan-mlc-codegen-codegen-expr-ml-370978738"></a>
### _opt_emit_known_index

```ml
function _opt_emit_known_index(state, expr, plan)
```

Lower opt emit known index expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `plan` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4845)

<a id="function-function-mlc-codegen-codegen-expr-opt-expr-known-int-function-opt-expr-known-int-state-ex-mlc-codegen-codegen-expr-ml-1139113643"></a>
### _opt_expr_known_int

```ml
function _opt_expr_known_int(state, ex)
```

Lower opt expr known int expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4301)

<a id="function-function-mlc-codegen-codegen-expr-opt-expr-known-type-function-opt-expr-known-type-state-ex-extended-false-mlc-codegen-codegen-expr-ml-1647576928"></a>
### _opt_expr_known_type

```ml
function _opt_expr_known_type(state, ex, extended = false)
```

Lower opt expr known type expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |
| `extended` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4633)

<a id="function-function-mlc-codegen-codegen-expr-opt-fixed-binding-copy-is-redundant-function-opt-fixed-binding-copy-is-redundant-state-guard-mlc-codegen-codegen-expr-ml-1151148559"></a>
### _opt_fixed_binding_copy_is_redundant

```ml
function _opt_fixed_binding_copy_is_redundant(state, guard)
```

Reuse the checked declaration of an already visible local.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `guard` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L6003)

<a id="function-function-mlc-codegen-codegen-expr-opt-known-index-plan-function-opt-known-index-plan-state-ex-mlc-codegen-codegen-expr-ml-274133085"></a>
### _opt_known_index_plan

```ml
function _opt_known_index_plan(state, ex)
```

Lower opt known index plan expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4771)

<a id="function-function-mlc-codegen-codegen-expr-opt-literal-expr-function-opt-literal-expr-expr-mlc-codegen-codegen-expr-ml-1190746532"></a>
### _opt_literal_expr

```ml
function _opt_literal_expr(expr)
```

Recognize primitive literal trees without consulting any type-flow facts. Names, calls and nested guards are excluded so a declaration cannot prove its own initializer guard; parameter entry contracts remain effective.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5940)

<a id="function-function-mlc-codegen-codegen-expr-opt-literal-guard-is-redundant-function-opt-literal-guard-is-redundant-state-expr-mlc-codegen-codegen-expr-ml-765203703"></a>
### _opt_literal_guard_is_redundant

```ml
function _opt_literal_guard_is_redundant(state, expr)
```

Prove a primitive guard from the same constant value its RHS will emit.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5952)

<a id="function-function-mlc-codegen-codegen-expr-opt-numeric-arg-is-pure-function-opt-numeric-arg-is-pure-state-ex-known-void-mlc-codegen-codegen-expr-ml-1110673933"></a>
### _opt_numeric_arg_is_pure

```ml
function _opt_numeric_arg_is_pure(state, ex, known = void)
```

Limit new builtin facts to numeric leaves and primitive arithmetic.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |
| `known` | `dynamic` | <code>void</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4609)

<a id="function-function-mlc-codegen-codegen-expr-opt-project-temporary-struct-function-opt-project-temporary-struct-state-member-mlc-codegen-codegen-expr-ml-182006130"></a>
### _opt_project_temporary_struct

```ml
function _opt_project_temporary_struct(state, member)
```

Elide an immediately projected temporary struct with only total integer arguments. Full positional arity and absent/int contracts preserve observable evaluations and guard failures; all other constructors retain allocation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `member` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4379)

<a id="function-function-mlc-codegen-codegen-expr-opt-proven-int-bin-guard-is-redundant-function-opt-proven-int-bin-guard-is-redundant-state-guard-mlc-codegen-codegen-expr-ml-1528716679"></a>
### _opt_proven_int_bin_guard_is_redundant

```ml
function _opt_proven_int_bin_guard_is_redundant(state, guard)
```

Prove a pure integer result from checked parameters or locals. Entry guards are bare variables and remain mandatory for dynamic calls.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `guard` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5978)

<a id="function-function-mlc-codegen-codegen-expr-opt-same-local-int-expr-function-opt-same-local-int-expr-state-left-right-depth-mlc-codegen-codegen-expr-ml-273427298"></a>
### _opt_same_local_int_expr

```ml
function _opt_same_local_int_expr(state, left, right, depth)
```

Compare bounded, pure local integer trees without allocating analysis maps. Calls, heap reads, captures and potentially failing operations are excluded.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `left` | `dynamic` | — |  |
| `right` | `dynamic` | — |  |
| `depth` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4421)

<a id="function-function-mlc-codegen-codegen-expr-opt-static-user-fn-function-opt-static-user-fn-state-ex-mlc-codegen-codegen-expr-ml-1867971247"></a>
### _opt_static_user_fn

```ml
function _opt_static_user_fn(state, ex)
```

Resolve return contracts only for an unshadowed, immutable callable. A function declaration does not constrain later values stored in its global slot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L807)

<a id="function-function-mlc-codegen-codegen-expr-opt-truthy-inline-function-opt-truthy-v-mlc-codegen-codegen-expr-ml-510391714"></a>
### _opt_truthy

```ml
inline function _opt_truthy(v)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `v` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L424)

<a id="function-function-mlc-codegen-codegen-expr-opt-try-const-immediate-encoded-function-opt-try-const-immediate-encoded-state-expr-mlc-codegen-codegen-expr-ml-2129065573"></a>
### _opt_try_const_immediate_encoded

```ml
function _opt_try_const_immediate_encoded(state, expr)
```

Lower opt try const immediate encoded expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1899)

<a id="function-function-mlc-codegen-codegen-expr-opt-try-const-value-function-opt-try-const-value-state-ex-mlc-codegen-codegen-expr-ml-2030503603"></a>
### _opt_try_const_value

```ml
function _opt_try_const_value(state, ex)
```

Lower opt try const value expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14102)

<a id="function-function-mlc-codegen-codegen-expr-opt-try-known-type-label-function-opt-try-known-type-label-state-expr-detailed-mlc-codegen-codegen-expr-ml-385000701"></a>
### _opt_try_known_type_label

```ml
function _opt_try_known_type_label(state, expr, detailed)
```

Lower opt try known type label expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |
| `detailed` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1931)

<a id="function-function-mlc-codegen-codegen-expr-opt-try-pure-const-array-len-function-opt-try-pure-const-array-len-state-expr-mlc-codegen-codegen-expr-ml-2032552391"></a>
### _opt_try_pure_const_array_len

```ml
function _opt_try_pure_const_array_len(state, expr)
```

Lower opt try pure const array len expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1916)

<a id="function-function-mlc-codegen-codegen-expr-opt-type-base-inline-function-opt-type-base-type-name-mlc-codegen-codegen-expr-ml-347057446"></a>
### _opt_type_base

```ml
inline function _opt_type_base(type_name)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `type_name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4336)

<a id="function-function-mlc-codegen-codegen-expr-opt-type-exact-length-function-opt-type-exact-length-type-name-mlc-codegen-codegen-expr-ml-513702245"></a>
### _opt_type_exact_length

```ml
function _opt_type_exact_length(type_name)
```

Lower opt type exact length expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `type_name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4346)

<a id="function-function-mlc-codegen-codegen-expr-opt-type-fact-get-function-opt-type-fact-get-items-name-mlc-codegen-codegen-expr-ml-857455814"></a>
### _opt_type_fact_get

```ml
function _opt_type_fact_get(items, name)
```

Lower opt type fact get expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4363)

<a id="function-function-mlc-codegen-codegen-expr-opt-type-query-can-elide-evaluation-function-opt-type-query-can-elide-evaluation-ex-mlc-codegen-codegen-expr-ml-81004822"></a>
### _opt_type_query_can_elide_evaluation

```ml
function _opt_type_query_can_elide_evaluation(ex)
```

Lower opt type query can elide evaluation expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4763)

<a id="function-function-mlc-codegen-codegen-expr-pgo-inline-budget-function-pgo-inline-budget-state-name-mlc-codegen-codegen-expr-ml-1828531833"></a>
### _pgo_inline_budget

```ml
function _pgo_inline_budget(state, name)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5696)

<a id="function-function-mlc-codegen-codegen-expr-pool-collect-suffix-function-pool-collect-suffix-pool-prefix-suffix-matches-mlc-codegen-codegen-expr-ml-241897643"></a>
### _pool_collect_suffix

```ml
function _pool_collect_suffix(pool, prefix, suffix, matches)
```

Append unique qualified names whose package prefix and final component match.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pool` | `dynamic` | — | Static symbol pool containing `[qualifiedName, value]` entries. |
| `prefix` | `dynamic` | — | Required package prefix. |
| `suffix` | `dynamic` | — | Required dotted final component. |
| `matches` | `dynamic` | — | Matches already collected from preceding pools. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1437)

<a id="function-function-mlc-codegen-codegen-expr-pool-has-key-function-pool-has-key-pool-key-mlc-codegen-codegen-expr-ml-1833225956"></a>
### _pool_has_key

```ml
function _pool_has_key(pool, key)
```

Lower pool has key expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pool` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1420)

<a id="function-function-mlc-codegen-codegen-expr-positive-power-of-two-shift-function-positive-power-of-two-shift-value-mlc-codegen-codegen-expr-ml-1591859408"></a>
### _positive_power_of_two_shift

```ml
function _positive_power_of_two_shift(value)
```

Return log2(value), or -1 when value is not a positive power of two.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4931)

<a id="function-function-mlc-codegen-codegen-expr-proved-contract-type-function-proved-contract-type-state-value-follow-call-true-mlc-codegen-codegen-expr-ml-395321732"></a>
### _proved_contract_type

```ml
function _proved_contract_type(state, value, follow_call = true)
```

Lower emit expr type guard expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |
| `follow_call` | `dynamic` | <code>true</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3039)

<a id="function-function-mlc-codegen-codegen-expr-proved-direct-leaf-type-function-proved-direct-leaf-type-state-fn-mlc-codegen-codegen-expr-ml-1321369788"></a>
### _proved_direct_leaf_type

```ml
function _proved_direct_leaf_type(state, fn)
```

Summarize the successful return of a literal leaf function.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3062)

<a id="function-function-mlc-codegen-codegen-expr-qname-exists-function-qname-exists-state-qname-mlc-codegen-codegen-expr-ml-11489112"></a>
### _qname_exists

```ml
function _qname_exists(state, qname)
```

Lower qname exists expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12279)

<a id="function-function-mlc-codegen-codegen-expr-qname-of-function-qname-of-state-ex-call-arity-1-mlc-codegen-codegen-expr-ml-1102361672"></a>
### _qname_of

```ml
function _qname_of(state, ex, call_arity = -1)
```

Lower qname of expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |
| `call_arity` | `dynamic` | <code>&#45;1</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12103)

<a id="function-function-mlc-codegen-codegen-expr-qname-parts-function-qname-parts-state-ex-mlc-codegen-codegen-expr-ml-617631291"></a>
### _qname_parts

```ml
function _qname_parts(state, ex)
```

Lower qname parts expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12095)

<a id="function-function-mlc-codegen-codegen-expr-qname-parts-any-function-qname-parts-any-expr-mlc-codegen-codegen-expr-ml-1463872372"></a>
### _qname_parts_any

```ml
function _qname_parts_any(expr)
```

Lower qname parts any expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1972)

<a id="function-function-mlc-codegen-codegen-expr-qname-with-prefixes-function-qname-with-prefixes-state-qname-mlc-codegen-codegen-expr-ml-130025352"></a>
### _qname_with_prefixes

```ml
function _qname_with_prefixes(state, qname)
```

Lower qname with prefixes expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12238)

<a id="function-function-mlc-codegen-codegen-expr-qualify-dotted-function-qualify-dotted-state-name-mlc-codegen-codegen-expr-ml-2130487099"></a>
### _qualify_dotted

```ml
function _qualify_dotted(state, name)
```

Lower qualify dotted expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12273)

<a id="function-function-mlc-codegen-codegen-expr-qualify-identifier-function-qualify-identifier-state-name-mlc-codegen-codegen-expr-ml-1704406085"></a>
### _qualify_identifier

```ml
function _qualify_identifier(state, name)
```

Resolve a source identifier against lexical bindings, aliases and static symbol pools.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Current code-generation state and qualification caches. |
| `name` | `dynamic` | — | Source identifier to qualify. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1465)

<a id="function-function-mlc-codegen-codegen-expr-resolve-const-value-function-resolve-const-value-state-name-mlc-codegen-codegen-expr-ml-1736193677"></a>
### _resolve_const_value

```ml
function _resolve_const_value(state, name)
```

Lower resolve const value expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1720)

<a id="function-function-mlc-codegen-codegen-expr-resolve-operator-overload-function-resolve-operator-overload-state-op-symbol-operands-node-strict-mlc-codegen-codegen-expr-ml-1017853369"></a>
### _resolve_operator_overload

```ml
function _resolve_operator_overload(state, op_symbol, operands, node, strict)
```

Resolve an operator using the emission-time facts for its operand ASTs.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `op_symbol` | `dynamic` | — |  |
| `operands` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |
| `strict` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4545)

<a id="function-function-mlc-codegen-codegen-expr-resolve-operator-overload-facts-function-resolve-operator-overload-facts-state-op-symbol-facts-node-strict-mlc-codegen-codegen-expr-ml-737130842"></a>
### _resolve_operator_overload_facts

```ml
function _resolve_operator_overload_facts(state, op_symbol, facts, node, strict)
```

Resolve a statically typed struct operator from precomputed flow facts.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `op_symbol` | `dynamic` | — |  |
| `facts` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |
| `strict` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4489)

<a id="function-function-mlc-codegen-codegen-expr-state-enum-id-get-inline-function-state-enum-id-get-state-key-defaultv-mlc-codegen-codegen-expr-ml-1848184787"></a>
### _state_enum_id_get

```ml
inline function _state_enum_id_get(state, key, defaultv)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |
| `defaultv` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L511)

<a id="function-function-mlc-codegen-codegen-expr-state-enum-variants-get-inline-function-state-enum-variants-get-state-key-mlc-codegen-codegen-expr-ml-562053330"></a>
### _state_enum_variants_get

```ml
inline function _state_enum_variants_get(state, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L548)

<a id="function-function-mlc-codegen-codegen-expr-state-named-array-get-inline-function-state-named-array-get-index-map-arr-key-mlc-codegen-codegen-expr-ml-1817475941"></a>
### _state_named_array_get

```ml
inline function _state_named_array_get(index_map, arr, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `index_map` | `dynamic` | — |  |
| `arr` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L521)

<a id="function-function-mlc-codegen-codegen-expr-state-struct-field-types-get-inline-function-state-struct-field-types-get-state-key-mlc-codegen-codegen-expr-ml-1860069308"></a>
### _state_struct_field_types_get

```ml
inline function _state_struct_field_types_get(state, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L536)

<a id="function-function-mlc-codegen-codegen-expr-state-struct-fields-get-inline-function-state-struct-fields-get-state-key-mlc-codegen-codegen-expr-ml-1661443136"></a>
### _state_struct_fields_get

```ml
inline function _state_struct_fields_get(state, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L530)

<a id="function-function-mlc-codegen-codegen-expr-state-struct-id-get-inline-function-state-struct-id-get-state-key-defaultv-mlc-codegen-codegen-expr-ml-607185971"></a>
### _state_struct_id_get

```ml
inline function _state_struct_id_get(state, key, defaultv)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |
| `defaultv` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L501)

<a id="function-function-mlc-codegen-codegen-expr-state-struct-methods-get-inline-function-state-struct-methods-get-state-key-mlc-codegen-codegen-expr-ml-1640907056"></a>
### _state_struct_methods_get

```ml
inline function _state_struct_methods_get(state, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L542)

<a id="function-function-mlc-codegen-codegen-expr-state-struct-static-methods-get-inline-function-state-struct-static-methods-get-state-key-mlc-codegen-codegen-expr-ml-644259028"></a>
### _state_struct_static_methods_get

```ml
inline function _state_struct_static_methods_get(state, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L554)

<a id="function-function-mlc-codegen-codegen-expr-stmt-has-this-function-stmt-has-this-st-mlc-codegen-codegen-expr-ml-1440660948"></a>
### _stmt_has_this

```ml
function _stmt_has_this(st)
```

Lower stmt has this expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L12409)

<a id="function-function-mlc-codegen-codegen-expr-strict-check-call-function-strict-check-call-state-call-fn-args-implicit-mlc-codegen-codegen-expr-ml-799139262"></a>
### _strict_check_call

```ml
function _strict_check_call(state, call, fn, args, implicit)
```

Check a statically resolved argument list after named/default normalization.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `call` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |
| `args` | `dynamic` | — |  |
| `implicit` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3108)

<a id="function-function-mlc-codegen-codegen-expr-strict-contract-check-function-strict-contract-check-state-value-expected-optional-description-node-mlc-codegen-codegen-expr-ml-1653769343"></a>
### _strict_contract_check

```ml
function _strict_contract_check(state, value, expected, optional, description, node)
```

Diagnose a provable mismatch while retaining dynamic checks for unknown values.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |
| `expected` | `dynamic` | — |  |
| `optional` | `dynamic` | — |  |
| `description` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3091)

<a id="function-function-mlc-codegen-codegen-expr-strict-primitive-or-array-function-strict-primitive-or-array-typ-mlc-codegen-codegen-expr-ml-82222520"></a>
### _strict_primitive_or_array

```ml
function _strict_primitive_or_array(typ)
```

Only diagnose concrete primitive contracts with disjoint results.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `typ` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3085)

<a id="function-function-mlc-codegen-codegen-expr-strpair-get-inline-function-strpair-get-arr-key-mlc-codegen-codegen-expr-ml-1442572622"></a>
### _strpair_get

```ml
inline function _strpair_get(arr, key)
```

Lower inline expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `key` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L560)

<a id="function-function-mlc-codegen-codegen-expr-try-const-bin-function-try-const-bin-op-lv-rv-mlc-codegen-codegen-expr-ml-847450350"></a>
### _try_const_bin

```ml
function _try_const_bin(op, lv, rv)
```

Lower try const bin expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op` | `dynamic` | — |  |
| `lv` | `dynamic` | — |  |
| `rv` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L1736)

<a id="function-function-mlc-codegen-codegen-expr-try-emit-direct-extern-call-function-try-emit-direct-extern-call-state-cal-callee-raw-name-call-args-nargs-mlc-codegen-codegen-expr-ml-1409846107"></a>
### _try_emit_direct_extern_call

```ml
function _try_emit_direct_extern_call(state, cal, callee, raw_name, call_args, nargs)
```

Try the shortened extern-call form that supplies omitted trailing `out` arguments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `cal` | `dynamic` | — |  |
| `callee` | `dynamic` | — |  |
| `raw_name` | `dynamic` | — |  |
| `call_args` | `dynamic` | — |  |
| `nargs` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L11322)

<a id="function-function-mlc-codegen-codegen-expr-try-emit-left-string-concat-chain-function-try-emit-left-string-concat-chain-state-expr-mlc-codegen-codegen-expr-ml-45654953"></a>
### _try_emit_left_string_concat_chain

```ml
function _try_emit_left_string_concat_chain(state, expr)
```

Lower a statically string-starting left `+` spine iteratively. This preserves left-to-right semantics while avoiding deep compiler recursion and repeated dynamic add dispatch for serializer-style chains.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5803)

<a id="function-function-mlc-codegen-codegen-expr-type-query-qname-function-type-query-qname-state-expr-mlc-codegen-codegen-expr-ml-2022805707"></a>
### _type_query_qname

```ml
function _type_query_qname(state, expr)
```

Resolve type identifiers through the call resolver, preserving runtime shadowing.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Current code-generation and lexical-scope state. |
| `expr` | `dynamic` | — | Argument of typeof/typeName or its direct comparison optimization. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5865)

<a id="function-function-mlc-codegen-codegen-expr-typed-array-header-function-typed-array-header-code-mlc-codegen-codegen-expr-ml-1156739788"></a>
### _typed_array_header

```ml
function _typed_array_header(code)
```

Compute the fixed-size object header used by a typed array.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3140)

<a id="function-function-mlc-codegen-codegen-expr-typed-store-check-plan-function-typed-store-check-plan-state-stmt-mlc-codegen-codegen-expr-ml-1833914186"></a>
### _typed_store_check_plan

```ml
function _typed_store_check_plan(state, stmt)
```

Return whether to check an element and whether the store is immediate-only.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `stmt` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L3123)

<a id="function-function-mlc-codegen-codegen-expr-typeof-fold-arg-function-typeof-fold-arg-state-expr-mlc-codegen-codegen-expr-ml-251084117"></a>
### _typeof_fold_arg

```ml
function _typeof_fold_arg(state, expr)
```

Report the argument of a direct one-argument builtin typeof call whose lowering takes the generic runtime path. Calls whose argument has a compile-time known type, or names a struct/enum type identifier, keep the builtin fast paths and must not be folded into value tag checks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5878)

<a id="function-function-mlc-codegen-codegen-expr-typeof-fold-literal-function-typeof-fold-literal-expr-mlc-codegen-codegen-expr-ml-832375348"></a>
### _typeof_fold_literal

```ml
function _typeof_fold_literal(expr)
```

Report the primitive type name when an expression is a string literal that runtime typeof can return through tag or object-type checks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L5927)

<a id="function-function-mlc-codegen-codegen-expr-user-function-get-function-user-function-get-state-qname-mlc-codegen-codegen-expr-ml-1226066976"></a>
### _user_function_get

```ml
function _user_function_get(state, qname)
```

Lower user function get expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L604)

<a id="function-function-mlc-codegen-codegen-expr-validate-statically-known-index-function-validate-statically-known-index-state-ex-mlc-codegen-codegen-expr-ml-1396725563"></a>
### _validate_statically_known_index

```ml
function _validate_statically_known_index(state, ex)
```

Diagnose index failures that local type and length facts prove in advance. Unknown values retain the normal catchable runtime checks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `ex` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L4820)

<a id="function-function-mlc-codegen-codegen-expr-variadic-expr-safe-function-variadic-expr-safe-ex-name-allow-direct-mlc-codegen-codegen-expr-ml-1955139858"></a>
### _variadic_expr_safe

```ml
function _variadic_expr_safe(ex, name, allow_direct)
```

Lower variadic expr safe expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ex` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `allow_direct` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L224)

<a id="function-function-mlc-codegen-codegen-expr-variadic-is-direct-var-function-variadic-is-direct-var-ex-name-mlc-codegen-codegen-expr-ml-1449843501"></a>
### _variadic_is_direct_var

```ml
function _variadic_is_direct_var(ex, name)
```

Lower variadic is direct var expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ex` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L218)

<a id="function-function-mlc-codegen-codegen-expr-variadic-param-stack-safe-function-variadic-param-stack-safe-fn-mlc-codegen-codegen-expr-ml-1579967441"></a>
### _variadic_param_stack_safe

```ml
function _variadic_param_stack_safe(fn)
```

Lower variadic param stack safe expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L320)

<a id="function-function-mlc-codegen-codegen-expr-variadic-stmts-safe-function-variadic-stmts-safe-body-name-mlc-codegen-codegen-expr-ml-547146716"></a>
### _variadic_stmts_safe

```ml
function _variadic_stmts_safe(body, name)
```

Lower variadic stmts safe expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L273)

- [mlc.codegen.codegen_expr.ArgNormalizeResult](Type-mlc-codegen-codegen-expr-argnormalizeresult-1648891655.md) — struct
<a id="function-function-mlc-codegen-codegen-expr-binary-field-layout-function-binary-field-layout-state-qname-field-mlc-codegen-codegen-expr-ml-980681866"></a>
### binary_field_layout

```ml
function binary_field_layout(state, qname, field)
```

Look up a binary field's storage type and object-relative byte offset.

Returns [type, offset], including the eight-byte object header, or zero when absent.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state containing the registered binary layouts. |
| `qname` | `dynamic` | — | Qualified name of the binary struct or class. |
| `field` | `dynamic` | — | Field name to find in that layout. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2108)

<a id="function-function-mlc-codegen-codegen-expr-cg-emit-expr-function-cg-emit-expr-state-expr-mlc-codegen-codegen-expr-ml-1314099505"></a>
### cg_emit_expr

```ml
function cg_emit_expr(state, expr)
```

Lower cg emit expr expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |
| `expr` | `dynamic` | — | Value supplied for `expr`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2312)

<a id="function-function-mlc-codegen-codegen-expr-cg-expr-try-const-decl-value-function-cg-expr-try-const-decl-value-state-expr-mlc-codegen-codegen-expr-ml-579064845"></a>
### cg_expr_try_const_decl_value

```ml
function cg_expr_try_const_decl_value(state, expr)
```

Lower cg expr try const decl value expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |
| `expr` | `dynamic` | — | Value supplied for `expr`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2085)

<a id="function-function-mlc-codegen-codegen-expr-cg-expr-try-const-value-function-cg-expr-try-const-value-state-expr-mlc-codegen-codegen-expr-ml-300093649"></a>
### cg_expr_try_const_value

```ml
function cg_expr_try_const_value(state, expr)
```

Lower cg expr try const value expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |
| `expr` | `dynamic` | — | Value supplied for `expr`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2077)

- [mlc.codegen.codegen_expr.ConstEvalResult](Type-mlc-codegen-codegen-expr-constevalresult-1651772175.md) — struct
- [mlc.codegen.codegen_expr.DeclaredDefault](Type-mlc-codegen-codegen-expr-declareddefault-1607873696.md) — struct
<a id="function-function-mlc-codegen-codegen-expr-dynamic-dispatch-enabled-function-dynamic-dispatch-enabled-state-mlc-codegen-codegen-expr-ml-1576647580"></a>
### dynamic_dispatch_enabled

```ml
function dynamic_dispatch_enabled(state)
```

Report whether shared-library dynamic dispatch must be linked into the image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state with native imports and known functions. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L625)

<a id="function-function-mlc-codegen-codegen-expr-emit-binary-field-load-function-emit-binary-field-load-state-typ-base-disp-mlc-codegen-codegen-expr-ml-1500463912"></a>
### emit_binary_field_load

```ml
function emit_binary_field_load(state, typ, base, disp)
```

Emit a binary field load and convert its storage representation to a MiniLang value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the load and value-conversion instructions. |
| `typ` | `dynamic` | — | Lowercase field storage type, including managed reference types. |
| `base` | `dynamic` | — | Register containing the field's base address. |
| `disp` | `dynamic` | — | Byte displacement from the base register to the field. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2144)

<a id="function-function-mlc-codegen-codegen-expr-emit-binary-field-store-function-emit-binary-field-store-state-typ-base-disp-failure-mlc-codegen-codegen-expr-ml-589153681"></a>
### emit_binary_field_store

```ml
function emit_binary_field_store(state, typ, base, disp, failure = "")
```

Emit conversion and storage of the MiniLang value in RAX into a binary field.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving conversion checks and store instructions. |
| `typ` | `dynamic` | — | Lowercase destination storage type or managed reference contract. |
| `base` | `dynamic` | — | Register containing the field's base address. |
| `disp` | `dynamic` | — | Byte displacement from the base register to the destination field. |
| `failure` | `dynamic` | <code>&#34;&#34;</code> | Optional branch label for failed conversion; empty uses the local error path. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2185)

<a id="function-function-mlc-codegen-codegen-expr-emit-binary-zero-payload-function-emit-binary-zero-payload-state-base-size-mlc-codegen-codegen-expr-ml-233659460"></a>
### emit_binary_zero_payload

```ml
function emit_binary_zero_payload(state, base, size)
```

Emit eight-byte zero stores into a binary object's payload after its header.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state receiving the initialization instructions. |
| `base` | `dynamic` | — | Register containing the binary object's header address. |
| `size` | `dynamic` | — | Payload byte count to initialize in eight-byte chunks. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L2130)

<a id="function-function-mlc-codegen-codegen-expr-emit-expr-function-emit-expr-state-ex-mlc-codegen-codegen-expr-ml-1588049625"></a>
### emit_expr

```ml
function emit_expr(state, ex)
```

Lower emit expr expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |
| `ex` | `dynamic` | — | Value supplied for `ex`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14161)

<a id="function-function-mlc-codegen-codegen-expr-emit-extern-stubs-function-emit-extern-stubs-state-mlc-codegen-codegen-expr-ml-162750204"></a>
### emit_extern_stubs

```ml
function emit_extern_stubs(state)
```

Lower emit extern stubs expression behavior to native x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Value supplied for `state`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14167)

<a id="function-function-mlc-codegen-codegen-expr-emit-native-semantic-call-function-emit-native-semantic-call-state-key-arguments-node-mlc-codegen-codegen-expr-ml-1801753501"></a>
### emit_native_semantic_call

```ml
function emit_native_semantic_call(state, key, arguments, node)
```

Emit a regular managed call with left-to-right GC-rooted arguments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state threaded through expression lowering. |
| `key` | `dynamic` | — | Native semantic key identifying the bridge function. |
| `arguments` | `dynamic` | — | Lowered argument expression nodes. |
| `node` | `dynamic` | — | Call-site AST node, currently unused by this emitter. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L47)

- [mlc.codegen.codegen_expr.InlineStats](Type-mlc-codegen-codegen-expr-inlinestats-1176616483.md) — struct
<a id="function-function-mlc-codegen-codegen-expr-native-semantics-active-function-native-semantics-active-state-mlc-codegen-codegen-expr-ml-408558900"></a>
### native_semantics_active

```ml
function native_semantics_active(state)
```

Report whether native semantic bridges apply to this compilation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Code generation state. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L38)

<a id="function-function-mlc-codegen-codegen-expr-validate-modern-constructors-function-validate-modern-constructors-state-program-mlc-codegen-codegen-expr-ml-1046539024"></a>
### validate_modern_constructors

```ml
function validate_modern_constructors(state, program)
```

Validate Modern new-expressions before optimization can discard their source nodes.

Returns the backend state with constructor diagnostics and restored lookup context.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Backend state containing resolved types, namespaces and diagnostics. |
| `program` | `dynamic` | — | Parsed statement array to inspect for Modern constructor markers. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/codegen/codegen_expr.ml#L14553)
