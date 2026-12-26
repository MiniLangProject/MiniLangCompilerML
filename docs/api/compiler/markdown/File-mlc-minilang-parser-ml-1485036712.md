# `mlc/minilang_parser.ml`

[Home](README.md) · [Files](Files.md)

Provides the mlc minilang_parser package.

Package: [`mlc.minilang_parser`](Package-mlc-minilang-parser-1725130264.md)

Reachable from entry: **yes**

## Imports

- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/string.ml` as `s` → `std/string.ml` — external dependency
- `std/string_builder.ml` as `sb` → `std/string_builder.ml` — external dependency

## Declarations

<a id="function-function-mlc-minilang-parser-advance-function-advance-mlc-minilang-parser-ml-854342850"></a>
### _advance

```ml
function _advance()
```

Parse or represent advance in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2032)

<a id="function-function-mlc-minilang-parser-attribute-literal-function-attribute-literal-mlc-minilang-parser-ml-2121679298"></a>
### _attribute_literal

```ml
function _attribute_literal()
```

Returns parse stmt.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3452)

<a id="function-function-mlc-minilang-parser-attributed-function-function-attributed-function-start-mlc-minilang-parser-ml-1413893714"></a>
### _attributed_function

```ml
function _attributed_function(start)
```

Parse attribute clauses followed by the function declaration they annotate.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — | Token position of the leading `@`, used for error reporting. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3520)

<a id="function-function-mlc-minilang-parser-binding-in-frames-function-binding-in-frames-frames-name-mlc-minilang-parser-ml-452084247"></a>
### _binding_in_frames

```ml
function _binding_in_frames(frames, name)
```

Resolve a local assignment in the current lexical frame chain. Frames carry an untyped sentinel so shadowing also masks a contract.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `frames` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6503)

<a id="function-function-mlc-minilang-parser-binding-walk-function-binding-walk-body-frames-global-names-nested-consume-declarations-module-scope-mlc-minilang-parser-ml-17858362"></a>
### _binding_walk

```ml
function _binding_walk(body, frames, global_names, nested, consume_declarations, module_scope)
```

Lower explicit and subsequent writes to source bindings.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `frames` | `dynamic` | — |  |
| `global_names` | `dynamic` | — |  |
| `nested` | `dynamic` | — |  |
| `consume_declarations` | `dynamic` | — |  |
| `module_scope` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6513)

<a id="function-function-mlc-minilang-parser-build-overload-family-function-build-overload-family-item-raw-graph-own-cache-static-method-mlc-minilang-parser-ml-772869557"></a>
### _build_overload_family

```ml
function _build_overload_family(item, raw, graph, own, cache, static_method)
```

Build dispatchers from inherited signature slots, in declaration order.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `item` | `dynamic` | — |  |
| `raw` | `dynamic` | — |  |
| `graph` | `dynamic` | — |  |
| `own` | `dynamic` | — |  |
| `cache` | `dynamic` | — |  |
| `static_method` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7513)

<a id="function-function-mlc-minilang-parser-canonical-type-name-function-canonical-type-name-raw-ty-mlc-minilang-parser-ml-248541986"></a>
### _canonical_type_name

```ml
function _canonical_type_name(raw_ty)
```

Reports whether canonical type name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw_ty` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2932)

<a id="function-function-mlc-minilang-parser-charcode-function-charcode-ch-mlc-minilang-parser-ml-121231781"></a>
### _charCode

```ml
function _charCode(ch)
```

Parse or represent char code in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1016)

<a id="function-function-mlc-minilang-parser-charfromcode-function-charfromcode-v-mlc-minilang-parser-ml-1255810508"></a>
### _charFromCode

```ml
function _charFromCode(v)
```

Parse or represent char from code in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `v` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2103)

<a id="function-function-mlc-minilang-parser-chunked-finish-function-chunked-finish-chunks-tail-mlc-minilang-parser-ml-1957454160"></a>
### _chunked_finish

```ml
function _chunked_finish(chunks, tail)
```

Parse or represent chunked finish in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `chunks` | `dynamic` | — |  |
| `tail` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1287)

<a id="function-function-mlc-minilang-parser-chunked-merge-balanced-function-chunked-merge-balanced-chunks-mlc-minilang-parser-ml-1612726450"></a>
### _chunked_merge_balanced

```ml
function _chunked_merge_balanced(chunks)
```

Parse or represent chunked merge balanced in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `chunks` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1223)

<a id="function-function-mlc-minilang-parser-chunked-merge-with-tail-function-chunked-merge-with-tail-chunks-tail-arr-mlc-minilang-parser-ml-1736823946"></a>
### _chunked_merge_with_tail

```ml
function _chunked_merge_with_tail(chunks, tail_arr)
```

Parse or represent chunked merge with tail in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `chunks` | `dynamic` | — |  |
| `tail_arr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1255)

<a id="function-function-mlc-minilang-parser-chunked-push-function-chunked-push-chunks-tail-value-cap-mlc-minilang-parser-ml-859819469"></a>
### _chunked_push

```ml
function _chunked_push(chunks, tail, value, cap)
```

Parse or represent chunked push in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `chunks` | `dynamic` | — |  |
| `tail` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |
| `cap` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1197)

<a id="function-function-mlc-minilang-parser-clear-error-function-clear-error-mlc-minilang-parser-ml-595574162"></a>
### _clear_error

```ml
function _clear_error()
```

Releases or resets clear error.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1964)

<a id="global-global-mlc-minilang-parser-collect-errors-collect-errors-mlc-minilang-parser-ml-878934478"></a>
### _collect_errors

```ml
_collect_errors
```

Track collect errors compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1896)

<a id="function-function-mlc-minilang-parser-compile-argument-pos-function-compile-argument-pos-line-argument-line-start-hash-col-mlc-minilang-parser-ml-1844994201"></a>
### _compile_argument_pos

```ml
function _compile_argument_pos(line, argument, line_start, hash_col)
```

Parse or represent compile argument pos in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `line` | `dynamic` | — |  |
| `argument` | `dynamic` | — |  |
| `line_start` | `dynamic` | — |  |
| `hash_col` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5453)

<a id="function-function-mlc-minilang-parser-compile-env-find-function-compile-env-find-env-name-mlc-minilang-parser-ml-1948646458"></a>
### _compile_env_find

```ml
function _compile_env_find(env, name)
```

Parse or represent compile env find in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `env` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5081)

<a id="function-function-mlc-minilang-parser-compile-env-get-function-compile-env-get-env-name-mlc-minilang-parser-ml-910740190"></a>
### _compile_env_get

```ml
function _compile_env_get(env, name)
```

Parse or represent compile env get in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `env` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5097)

<a id="function-function-mlc-minilang-parser-compile-env-has-function-compile-env-has-env-name-mlc-minilang-parser-ml-1596409926"></a>
### _compile_env_has

```ml
function _compile_env_has(env, name)
```

Parse or represent compile env has in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `env` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5091)

<a id="function-function-mlc-minilang-parser-compile-env-set-function-compile-env-set-env-name-value-mlc-minilang-parser-ml-323738911"></a>
### _compile_env_set

```ml
function _compile_env_set(env, name, value)
```

Parse or represent compile env set in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `env` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5105)

<a id="function-function-mlc-minilang-parser-compile-eval-function-compile-eval-text-env-filename-base-pos-modern-false-mlc-minilang-parser-ml-1776786816"></a>
### _compile_eval

```ml
function _compile_eval(text, env, filename, base_pos, modern = false)
```

Parse or represent compile eval in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |
| `env` | `dynamic` | — |  |
| `filename` | `dynamic` | — |  |
| `base_pos` | `dynamic` | — |  |
| `modern` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5290)

<a id="function-function-mlc-minilang-parser-compile-eval-node-function-compile-eval-node-expr-env-filename-base-pos-mlc-minilang-parser-ml-307143249"></a>
### _compile_eval_node

```ml
function _compile_eval_node(expr, env, filename, base_pos)
```

Parse or represent compile eval node in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `env` | `dynamic` | — |  |
| `filename` | `dynamic` | — |  |
| `base_pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5186)

<a id="function-function-mlc-minilang-parser-compile-external-has-function-compile-external-has-name-mlc-minilang-parser-ml-1852269799"></a>
### _compile_external_has

```ml
function _compile_external_has(name)
```

Parse or represent compile external has in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5363)

<a id="global-global-mlc-minilang-parser-compile-external-values-compile-external-values-mlc-minilang-parser-ml-679147876"></a>
### _compile_external_values

```ml
_compile_external_values
```

Track compile external values compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L966)

<a id="function-function-mlc-minilang-parser-compile-frames-active-function-compile-frames-active-frames-mlc-minilang-parser-ml-1694676040"></a>
### _compile_frames_active

```ml
function _compile_frames_active(frames)
```

Parse or represent compile frames active in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `frames` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5435)

<a id="function-function-mlc-minilang-parser-compile-frames-pop-function-compile-frames-pop-frames-mlc-minilang-parser-ml-326002130"></a>
### _compile_frames_pop

```ml
function _compile_frames_pop(frames)
```

Parse or represent compile frames pop in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `frames` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5442)

<a id="function-function-mlc-minilang-parser-compile-is-error-function-compile-is-error-value-mlc-minilang-parser-ml-1836513363"></a>
### _compile_is_error

```ml
function _compile_is_error(value)
```

Parse or represent compile is error in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5049)

<a id="function-function-mlc-minilang-parser-compile-is-predefined-function-compile-is-predefined-name-mlc-minilang-parser-ml-1217994489"></a>
### _compile_is_predefined

```ml
function _compile_is_predefined(name)
```

Parse or represent compile is predefined in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5075)

<a id="function-function-mlc-minilang-parser-compile-lexical-state-function-compile-lexical-state-line-previous-mlc-minilang-parser-ml-670880133"></a>
### _compile_lexical_state

```ml
function _compile_lexical_state(line, previous)
```

Parse or represent compile block comment state in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `line` | `dynamic` | — |  |
| `previous` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5392)

<a id="function-function-mlc-minilang-parser-compile-ltrim-index-function-compile-ltrim-index-line-mlc-minilang-parser-ml-1908960260"></a>
### _compile_ltrim_index

```ml
function _compile_ltrim_index(line)
```

Parse or represent compile ltrim index in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `line` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5369)

<a id="function-function-mlc-minilang-parser-compile-maybe-has-directive-function-compile-maybe-has-directive-code-mlc-minilang-parser-ml-1924446191"></a>
### _compile_maybe_has_directive

```ml
function _compile_maybe_has_directive(code)
```

Parse or represent compile maybe has directive in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5484)

<a id="function-function-mlc-minilang-parser-compile-node-pos-function-compile-node-pos-expr-base-pos-mlc-minilang-parser-ml-1928481161"></a>
### _compile_node_pos

```ml
function _compile_node_pos(expr, base_pos)
```

Parse or represent compile node pos in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `base_pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5160)

<a id="function-function-mlc-minilang-parser-compile-numeric-text-function-compile-numeric-text-raw-mlc-minilang-parser-ml-1435050776"></a>
### _compile_numeric_text

```ml
function _compile_numeric_text(raw)
```

Parse or represent compile numeric text in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5301)

<a id="function-function-mlc-minilang-parser-compile-option-parts-function-compile-option-parts-argument-filename-argument-pos-modern-false-mlc-minilang-parser-ml-1470557575"></a>
### _compile_option_parts

```ml
function _compile_option_parts(argument, filename, argument_pos, modern = false)
```

Parse or represent compile option parts in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `argument` | `dynamic` | — |  |
| `filename` | `dynamic` | — |  |
| `argument_pos` | `dynamic` | — |  |
| `modern` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5462)

<a id="function-function-mlc-minilang-parser-compile-parse-cli-value-function-compile-parse-cli-value-raw-mlc-minilang-parser-ml-1275912900"></a>
### _compile_parse_cli_value

```ml
function _compile_parse_cli_value(raw)
```

Parse or represent compile parse cli value in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5313)

<a id="function-function-mlc-minilang-parser-compile-predefined-values-function-compile-predefined-values-mlc-minilang-parser-ml-758642802"></a>
### _compile_predefined_values

```ml
function _compile_predefined_values()
```

Parse or represent compile predefined values in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5118)

<a id="function-function-mlc-minilang-parser-compile-split-command-function-compile-split-command-body-mlc-minilang-parser-ml-203604230"></a>
### _compile_split_command

```ml
function _compile_split_command(body)
```

Parse or represent compile split command in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5380)

<a id="function-function-mlc-minilang-parser-compile-string-compare-function-compile-string-compare-left-right-mlc-minilang-parser-ml-1113506839"></a>
### _compile_string_compare

```ml
function _compile_string_compare(left, right)
```

Parse or represent compile string compare in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — |  |
| `right` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5168)

<a id="global-global-mlc-minilang-parser-compile-target-abi-compile-target-abi-mlc-minilang-parser-ml-1281193878"></a>
### _compile_target_abi

```ml
_compile_target_abi
```

Track compile target abi compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L970)

<a id="global-global-mlc-minilang-parser-compile-target-format-compile-target-format-mlc-minilang-parser-ml-1012778146"></a>
### _compile_target_format

```ml
_compile_target_format
```

Track compile target format compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L972)

<a id="global-global-mlc-minilang-parser-compile-target-os-compile-target-os-mlc-minilang-parser-ml-172422456"></a>
### _compile_target_os

```ml
_compile_target_os
```

Track compile target os compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L968)

<a id="function-function-mlc-minilang-parser-compile-valid-name-function-compile-valid-name-name-mlc-minilang-parser-ml-1605972099"></a>
### _compile_valid_name

```ml
function _compile_valid_name(name)
```

Parse or represent compile valid name in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5055)

<a id="function-function-mlc-minilang-parser-compile-value-type-function-compile-value-type-value-mlc-minilang-parser-ml-995657421"></a>
### _compile_value_type

```ml
function _compile_value_type(value)
```

Parse or represent compile value type in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5067)

<a id="function-function-mlc-minilang-parser-compound-assignment-base-function-compound-assignment-base-op-symbol-mlc-minilang-parser-ml-1157181954"></a>
### _compound_assignment_base

```ml
function _compound_assignment_base(op_symbol)
```

Returns the binary operator represented by a compound assignment token.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op_symbol` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2320)

<a id="function-function-mlc-minilang-parser-constructor-name-function-constructor-name-owner-visibility-index-mlc-minilang-parser-ml-1337303613"></a>
### _constructor_name

```ml
function _constructor_name(owner, visibility, index)
```

Keep overloaded constructor bodies distinct in the shared method AST.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `owner` | `dynamic` | — |  |
| `visibility` | `dynamic` | — |  |
| `index` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8003)

<a id="function-function-mlc-minilang-parser-contains-function-contains-arr-value-mlc-minilang-parser-ml-2103954146"></a>
### _contains

```ml
function _contains(arr, value)
```

Reports whether contains.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3336)

<a id="function-function-mlc-minilang-parser-containsdot-function-containsdot-text-mlc-minilang-parser-ml-1728333545"></a>
### _containsDot

```ml
function _containsDot(text)
```

Reports whether contains dot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2818)

<a id="function-function-mlc-minilang-parser-ctor-assign-function-ctor-assign-name-value-mlc-minilang-parser-ml-426607946"></a>
### _ctor_assign

```ml
function _ctor_assign(name, value)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8263)

<a id="function-function-mlc-minilang-parser-ctor-choice-function-ctor-choice-index-mlc-minilang-parser-ml-845099234"></a>
### _ctor_choice

```ml
function _ctor_choice(index)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `index` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8268)

<a id="function-function-mlc-minilang-parser-ctor-default-function-ctor-default-ty-optional-mlc-minilang-parser-ml-694589155"></a>
### _ctor_default

```ml
function _ctor_default(ty, optional)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ty` | `dynamic` | — |  |
| `optional` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8246)

<a id="function-function-mlc-minilang-parser-ctor-dispatch-function-ctor-dispatch-qname-st-methods-arity-access-mlc-minilang-parser-ml-1764945944"></a>
### _ctor_dispatch

```ml
function _ctor_dispatch(qname, st, methods, arity, access)
```

Class values and dynamic calls evaluate arguments once before type selection.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `st` | `dynamic` | — |  |
| `methods` | `dynamic` | — |  |
| `arity` | `dynamic` | — |  |
| `access` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8274)

<a id="function-function-mlc-minilang-parser-ctor-error-function-ctor-error-message-mlc-minilang-parser-ml-1389070165"></a>
### _ctor_error

```ml
function _ctor_error(message)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `message` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8257)

<a id="function-function-mlc-minilang-parser-ctor-literal-type-function-ctor-literal-type-expr-context-mlc-minilang-parser-ml-1821521596"></a>
### _ctor_literal_type

```ml
function _ctor_literal_type(expr, context)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `context` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8037)

<a id="function-function-mlc-minilang-parser-ctor-rank-function-ctor-rank-method-indices-mlc-minilang-parser-ml-1552945244"></a>
### _ctor_rank

```ml
function _ctor_rank(method, indices)
```

Typed parameters beat dynamic ones. Prefer fewer defaults on a tie.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `method` | `dynamic` | — |  |
| `indices` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8055)

<a id="function-function-mlc-minilang-parser-decode-string-raw-function-decode-string-raw-raw-pos-mlc-minilang-parser-ml-1493201470"></a>
### _decode_string_raw

```ml
function _decode_string_raw(raw, pos)
```

Returns decode string raw.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2135)

<a id="function-function-mlc-minilang-parser-decode-string-token-function-decode-string-token-tok-mlc-minilang-parser-ml-445520760"></a>
### _decode_string_token

```ml
function _decode_string_token(tok)
```

Returns decode string token.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2229)

<a id="global-global-mlc-minilang-parser-errors-errors-mlc-minilang-parser-ml-1686618474"></a>
### _errors

```ml
_errors
```

Track errors compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1900)

<a id="function-function-mlc-minilang-parser-event-members-function-event-members-name-parsed-pos-mlc-minilang-parser-ml-2069179310"></a>
### _event_members

```ml
function _event_members(name, parsed, pos)
```

Back an event with copy-on-write subscriptions and a private emitter.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Event name used to derive the private slot and helper names. |
| `parsed` | `dynamic` | — | Parsed signature of the event declaration. |
| `pos` | `dynamic` | — | Token position reported for invalid event signatures. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3537)

<a id="function-function-mlc-minilang-parser-expect-block-nl-function-expect-block-nl-mlc-minilang-parser-ml-1670597970"></a>
### _expect_block_nl

```ml
function _expect_block_nl()
```

Parse or represent expect block nl in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3067)

<a id="function-function-mlc-minilang-parser-expect-end-of-function-expect-end-of-what-mlc-minilang-parser-ml-804933884"></a>
### _expect_end_of

```ml
function _expect_end_of(what)
```

Parse or represent expect end of in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `what` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3083)

<a id="function-function-mlc-minilang-parser-expect-kind-function-expect-kind-kind-mlc-minilang-parser-ml-1844846740"></a>
### _expect_kind

```ml
function _expect_kind(kind)
```

Parse or represent expect kind in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2064)

<a id="function-function-mlc-minilang-parser-expect-value-function-expect-value-kind-value-mlc-minilang-parser-ml-731699205"></a>
### _expect_value

```ml
function _expect_value(kind, value)
```

Parse or represent expect value in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2075)

<a id="global-global-mlc-minilang-parser-filename-filename-mlc-minilang-parser-ml-1544493118"></a>
### _filename

```ml
_filename
```

Track filename compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1876)

<a id="global-global-mlc-minilang-parser-func-depth-func-depth-mlc-minilang-parser-ml-1324726842"></a>
### _func_depth

```ml
_func_depth
```

Track func depth compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1882)

<a id="function-function-mlc-minilang-parser-function-attributes-function-function-attributes-mlc-minilang-parser-ml-243105206"></a>
### _function_attributes

```ml
function _function_attributes()
```

Parse a run of consecutive `@name[literal, ...]` attribute clauses.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3488)

<a id="function-function-mlc-minilang-parser-has-error-function-has-error-mlc-minilang-parser-ml-1971325894"></a>
### _has_error

```ml
function _has_error()
```

Reports whether has error.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1974)

<a id="global-global-mlc-minilang-parser-has-last-error-has-last-error-mlc-minilang-parser-ml-2092681210"></a>
### _has_last_error

```ml
_has_last_error
```

Track has last error compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1880)

<a id="function-function-mlc-minilang-parser-hex-value-function-hex-value-ch-mlc-minilang-parser-ml-1017679913"></a>
### _hex_value

```ml
function _hex_value(ch)
```

Parse or represent hex value in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2093)

<a id="global-global-mlc-minilang-parser-i-i-mlc-minilang-parser-ml-828257026"></a>
### _i

```ml
_i
```

Track i compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1872)

<a id="function-function-mlc-minilang-parser-is-allowed-type-name-function-is-allowed-type-name-ty-mlc-minilang-parser-ml-162027275"></a>
### _is_allowed_type_name

```ml
function _is_allowed_type_name(ty)
```

Reports whether is allowed type name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ty` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2941)

<a id="function-function-mlc-minilang-parser-is-case-value-continuation-start-function-is-case-value-continuation-start-tok-mlc-minilang-parser-ml-68020650"></a>
### _is_case_value_continuation_start

```ml
function _is_case_value_continuation_start(tok)
```

Reports whether is case value continuation start.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3395)

<a id="function-function-mlc-minilang-parser-is-end-of-function-is-end-of-what-mlc-minilang-parser-ml-1035425624"></a>
### _is_end_of

```ml
function _is_end_of(what)
```

Reports whether is end of.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `what` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3076)

<a id="function-function-mlc-minilang-parser-is-float-literal-function-is-float-literal-text-mlc-minilang-parser-ml-678204817"></a>
### _is_float_literal

```ml
function _is_float_literal(text)
```

Parse or represent match number has dot in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2806)

<a id="function-function-mlc-minilang-parser-isalpha-function-isalpha-ch-mlc-minilang-parser-ml-393200357"></a>
### _isAlpha

```ml
function _isAlpha(ch)
```

Reports whether is alpha.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1038)

<a id="function-function-mlc-minilang-parser-isdigit-function-isdigit-ch-mlc-minilang-parser-ml-110395897"></a>
### _isDigit

```ml
function _isDigit(ch)
```

Reports whether is digit.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1024)

<a id="function-function-mlc-minilang-parser-ishexdigit-function-ishexdigit-ch-mlc-minilang-parser-ml-9886191"></a>
### _isHexDigit

```ml
function _isHexDigit(ch)
```

Reports whether is hex digit.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1031)

<a id="function-function-mlc-minilang-parser-isidentpart-function-isidentpart-ch-as-string-returns-bool-mlc-minilang-parser-ml-51937513"></a>
### _isIdentPart

```ml
function _isIdentPart(ch as string) returns bool
```

Reports whether is ident part.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `string` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1051)

<a id="function-function-mlc-minilang-parser-isidentstart-function-isidentstart-ch-as-string-returns-bool-mlc-minilang-parser-ml-121077475"></a>
### _isIdentStart

```ml
function _isIdentStart(ch as string) returns bool
```

Reports whether is ident start.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ch` | `string` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1045)

<a id="function-function-mlc-minilang-parser-iskeyword-function-iskeyword-word-mlc-minilang-parser-ml-228355970"></a>
### _isKeyword

```ml
function _isKeyword(word)
```

Reports whether is keyword.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `word` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1057)

<a id="global-global-mlc-minilang-parser-keywords-keywords-mlc-minilang-parser-ml-717974546"></a>
### _keywords

```ml
_keywords
```

Track keywords compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L975)

<a id="function-function-mlc-minilang-parser-lang-access-name-function-lang-access-name-qname-raw-mlc-minilang-parser-ml-1520633300"></a>
### _lang_access_name

```ml
function _lang_access_name(qname, raw)
```

Map member access from a class body to its hidden physical name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7055)

<a id="function-function-mlc-minilang-parser-lang-access-typed-name-function-lang-access-typed-name-current-receiver-raw-mlc-minilang-parser-ml-744902934"></a>
### _lang_access_typed_name

```ml
function _lang_access_typed_name(current, receiver, raw)
```

Resolve nonpublic access against the declaring class and its ancestors.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `current` | `dynamic` | — |  |
| `receiver` | `dynamic` | — |  |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7190)

<a id="function-function-mlc-minilang-parser-lang-add-unique-function-lang-add-unique-items-value-mlc-minilang-parser-ml-1937050863"></a>
### _lang_add_unique

```ml
function _lang_add_unique(items, value)
```

Parse or represent lang add unique in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6082)

<a id="function-function-mlc-minilang-parser-lang-apply-contracts-function-lang-apply-contracts-fn-mlc-minilang-parser-ml-1085961450"></a>
### _lang_apply_contracts

```ml
function _lang_apply_contracts(fn)
```

Parse or represent lang apply contracts in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5791)

<a id="function-function-mlc-minilang-parser-lang-apply-parameter-contracts-function-lang-apply-parameter-contracts-fn-mlc-minilang-parser-ml-975369642"></a>
### _lang_apply_parameter_contracts

```ml
function _lang_apply_parameter_contracts(fn)
```

Parse or represent lang apply parameter contracts in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5767)

<a id="function-function-mlc-minilang-parser-lang-arr-has-function-lang-arr-has-items-wanted-mlc-minilang-parser-ml-12505773"></a>
### _lang_arr_has

```ml
function _lang_arr_has(items, wanted)
```

Membership helper for declaration names.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |
| `wanted` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6913)

<a id="function-function-mlc-minilang-parser-lang-await-helper-function-lang-await-helper-mlc-minilang-parser-ml-1301921598"></a>
### _lang_await_helper

```ml
function _lang_await_helper()
```

Parse or represent lang await helper in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6671)

<a id="function-function-mlc-minilang-parser-lang-call-function-lang-call-name-args-node-mlc-minilang-parser-ml-1883001620"></a>
### _lang_call

```ml
function _lang_call(name, args, node)
```

Parse or represent lang call in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |
| `args` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5705)

<a id="function-function-mlc-minilang-parser-lang-class-find-method-function-lang-class-find-method-qname-method-name-mlc-minilang-parser-ml-585007063"></a>
### _lang_class_find_method

```ml
function _lang_class_find_method(qname, method_name)
```

Find an effective method in a class hierarchy.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `method_name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7001)

<a id="function-function-mlc-minilang-parser-lang-class-find-method-owner-function-lang-class-find-method-owner-qname-method-name-mlc-minilang-parser-ml-1376119467"></a>
### _lang_class_find_method_owner

```ml
function _lang_class_find_method_owner(qname, method_name)
```

Return the class that originally declared an effective method.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `method_name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7016)

<a id="function-function-mlc-minilang-parser-lang-class-method-hidden-function-lang-class-method-hidden-st-name-mlc-minilang-parser-ml-316330768"></a>
### _lang_class_method_hidden

```ml
function _lang_class_method_hidden(st, name)
```

Physical dispatch name used for a source method.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7043)

<a id="function-function-mlc-minilang-parser-lang-class-method-visibility-function-lang-class-method-visibility-st-name-mlc-minilang-parser-ml-712050468"></a>
### _lang_class_method_visibility

```ml
function _lang_class_method_visibility(st, name)
```

Lookup source visibility for a method declared by this class.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7031)

<a id="function-function-mlc-minilang-parser-lang-collect-contracts-function-lang-collect-contracts-body-prefix-packages-void-nested-false-mlc-minilang-parser-ml-1205690289"></a>
### _lang_collect_contracts

```ml
function _lang_collect_contracts(body, prefix, packages = void, nested = false)
```

Parse or represent lang collect contracts in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `prefix` | `dynamic` | — |  |
| `packages` | `dynamic` | <code>void</code> |  |
| `nested` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6923)

<a id="function-function-mlc-minilang-parser-lang-expand-class-function-lang-expand-class-item-visiting-mlc-minilang-parser-ml-1865848904"></a>
### _lang_expand_class

```ml
function _lang_expand_class(item, visiting)
```

Resolve a class before contracts are checked and ordinary structs are collected.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `item` | `dynamic` | — |  |
| `visiting` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7317)

<a id="function-function-mlc-minilang-parser-lang-expand-classes-function-lang-expand-classes-program-mlc-minilang-parser-ml-501731874"></a>
### _lang_expand_classes

```ml
function _lang_expand_classes(program)
```

Resolve all class hierarchies before interface validation and codegen.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7683)

<a id="function-function-mlc-minilang-parser-lang-expand-interface-function-lang-expand-interface-qname-path-mlc-minilang-parser-ml-592850977"></a>
### _lang_expand_interface

```ml
function _lang_expand_interface(qname, path)
```

Expand inherited interface requirements and reject cycles or conflicts.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `path` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7838)

<a id="function-function-mlc-minilang-parser-lang-fail-function-lang-fail-message-mlc-minilang-parser-ml-1582786325"></a>
### _lang_fail

```ml
function _lang_fail(message)
```

Parse or represent lang fail in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `message` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5668)

<a id="function-function-mlc-minilang-parser-lang-find-interface-function-lang-find-interface-raw-name-prefix-mlc-minilang-parser-ml-339764222"></a>
### _lang_find_interface

```ml
function _lang_find_interface(raw_name, prefix)
```

Parse or represent lang find interface in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw_name` | `dynamic` | — |  |
| `prefix` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7738)

<a id="function-function-mlc-minilang-parser-lang-find-struct-item-function-lang-find-struct-item-raw-name-prefix-mlc-minilang-parser-ml-412005014"></a>
### _lang_find_struct_item

```ml
function _lang_find_struct_item(raw_name, prefix)
```

Find a class or struct declaration using the same namespace preference as interfaces.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw_name` | `dynamic` | — |  |
| `prefix` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6974)

<a id="function-function-mlc-minilang-parser-lang-fresh-function-lang-fresh-stem-mlc-minilang-parser-ml-625788787"></a>
### _lang_fresh

```ml
function _lang_fresh(stem)
```

Parse or represent lang fresh in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `stem` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5677)

<a id="function-function-mlc-minilang-parser-lang-guard-returns-function-lang-guard-returns-body-return-type-return-optional-mlc-minilang-parser-ml-24790194"></a>
### _lang_guard_returns

```ml
function _lang_guard_returns(body, return_type, return_optional)
```

Parse or represent lang guard returns in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `return_type` | `dynamic` | — |  |
| `return_optional` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5714)

<a id="function-function-mlc-minilang-parser-lang-interface-qname-function-lang-interface-qname-raw-name-prefix-mlc-minilang-parser-ml-818476150"></a>
### _lang_interface_qname

```ml
function _lang_interface_qname(raw_name, prefix)
```

Resolve an interface reference to its qualified declaration name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw_name` | `dynamic` | — |  |
| `prefix` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7765)

<a id="function-function-mlc-minilang-parser-lang-interface-signature-matches-function-lang-interface-signature-matches-required-actual-mlc-minilang-parser-ml-1141437533"></a>
### _lang_interface_signature_matches

```ml
function _lang_interface_signature_matches(required, actual)
```

Parse or represent lang interface signature matches in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `required` | `dynamic` | — |  |
| `actual` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7814)

<a id="function-function-mlc-minilang-parser-lang-iterator-append-function-lang-iterator-append-yield-stmt-fn-names-mlc-minilang-parser-ml-1781774224"></a>
### _lang_iterator_append

```ml
function _lang_iterator_append(yield_stmt, fn, names)
```

Parse or represent lang iterator append in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `yield_stmt` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |
| `names` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5969)

<a id="function-function-mlc-minilang-parser-lang-lazy-collect-names-function-lang-lazy-collect-names-state-body-mlc-minilang-parser-ml-1375518483"></a>
### _lang_lazy_collect_names

```ml
function _lang_lazy_collect_names(state, body)
```

Parse or represent lang lazy collect names in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `body` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6187)

<a id="function-function-mlc-minilang-parser-lang-lazy-compile-seq-function-lang-lazy-compile-seq-state-body-cont-break-target-continue-target-mlc-minilang-parser-ml-1854624785"></a>
### _lang_lazy_compile_seq

```ml
function _lang_lazy_compile_seq(state, body, cont, break_target, continue_target)
```

Parse or represent lang lazy compile seq in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `body` | `dynamic` | — |  |
| `cont` | `dynamic` | — |  |
| `break_target` | `dynamic` | — |  |
| `continue_target` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6233)

<a id="function-function-mlc-minilang-parser-lang-lazy-contains-yield-function-lang-lazy-contains-yield-st-mlc-minilang-parser-ml-940831165"></a>
### _lang_lazy_contains_yield

```ml
function _lang_lazy_contains_yield(st)
```

Parse or represent lang lazy contains yield in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6131)

<a id="function-function-mlc-minilang-parser-lang-lazy-jump-function-lang-lazy-jump-state-target-node-mlc-minilang-parser-ml-46189424"></a>
### _lang_lazy_jump

```ml
function _lang_lazy_jump(state, target, node)
```

Parse or represent lang lazy jump in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |
| `target` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6122)

<a id="function-function-mlc-minilang-parser-lang-lazy-reserve-function-lang-lazy-reserve-state-mlc-minilang-parser-ml-79448599"></a>
### _lang_lazy_reserve

```ml
function _lang_lazy_reserve(state)
```

Parse or represent lang lazy reserve in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6115)

<a id="function-function-mlc-minilang-parser-lang-lower-async-function-lang-lower-async-fn-mlc-minilang-parser-ml-1610227462"></a>
### _lang_lower_async

```ml
function _lang_lower_async(fn)
```

Parse or represent lang lower async in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6634)

<a id="function-function-mlc-minilang-parser-lang-lower-block-function-lang-lower-block-body-function-depth-mlc-minilang-parser-ml-809020114"></a>
### _lang_lower_block

```ml
function _lang_lower_block(body, function_depth)
```

Parse or represent lang lower block in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `function_depth` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6880)

<a id="function-function-mlc-minilang-parser-lang-lower-expr-function-lang-lower-expr-expr-prelude-mlc-minilang-parser-ml-824621110"></a>
### _lang_lower_expr

```ml
function _lang_lower_expr(expr, prelude)
```

Parse or represent lang lower expr in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `prelude` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5801)

<a id="function-function-mlc-minilang-parser-lang-lower-iterator-function-lang-lower-iterator-fn-mlc-minilang-parser-ml-1990187370"></a>
### _lang_lower_iterator

```ml
function _lang_lower_iterator(fn)
```

Parse or represent lang lower iterator in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6043)

<a id="function-function-mlc-minilang-parser-lang-lower-lazy-iterator-function-lang-lower-lazy-iterator-fn-mlc-minilang-parser-ml-1036584840"></a>
### _lang_lower_lazy_iterator

```ml
function _lang_lower_lazy_iterator(fn)
```

Parse or represent lang lower lazy iterator in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6408)

<a id="function-function-mlc-minilang-parser-lang-lower-method-overloads-function-lang-lower-method-overloads-mlc-minilang-parser-ml-1890346586"></a>
### _lang_lower_method_overloads

```ml
function _lang_lower_method_overloads()
```

Lower overloaded instance methods before ordinary inheritance validation.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7568)

<a id="function-function-mlc-minilang-parser-lang-lower-stmt-function-lang-lower-stmt-st-function-depth-mlc-minilang-parser-ml-1800530555"></a>
### _lang_lower_stmt

```ml
function _lang_lower_stmt(st, function_depth)
```

Parse or represent lang lower stmt in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |
| `function_depth` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6722)

<a id="function-function-mlc-minilang-parser-lang-make-class-factories-function-lang-make-class-factories-mlc-minilang-parser-ml-1743427430"></a>
### _lang_make_class_factories

```ml
function _lang_make_class_factories()
```

Generate one constructor body and fixed-arity entry points for class values.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8421)

<a id="function-function-mlc-minilang-parser-lang-mangle-classes-function-lang-mangle-classes-mlc-minilang-parser-ml-25771846"></a>
### _lang_mangle_classes

```ml
function _lang_mangle_classes()
```

Hide nonpublic class members after lexical access has been resolved.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7973)

<a id="function-function-mlc-minilang-parser-lang-member-qname-function-lang-member-qname-expr-mlc-minilang-parser-ml-77403697"></a>
### _lang_member_qname

```ml
function _lang_member_qname(expr)
```

Read a qualified class name from a member chain.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7233)

<a id="function-function-mlc-minilang-parser-lang-method-receivers-function-lang-method-receivers-method-current-has-this-true-mlc-minilang-parser-ml-2114660154"></a>
### _lang_method_receivers

```ml
function _lang_method_receivers(method, current, has_this = true)
```

Infer stable class references from method parameters and local aliases.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `method` | `dynamic` | — |  |
| `current` | `dynamic` | — |  |
| `has_this` | `dynamic` | <code>true</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7148)

<a id="function-function-mlc-minilang-parser-lang-method-writes-function-lang-method-writes-body-mlc-minilang-parser-ml-1626532918"></a>
### _lang_method_writes

```ml
function _lang_method_writes(body)
```

Collect writes to method locals so aliases are accepted only when stable.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7122)

<a id="function-function-mlc-minilang-parser-lang-normalize-super-args-function-lang-normalize-super-args-expr-method-mlc-minilang-parser-ml-736283508"></a>
### _lang_normalize_super_args

```ml
function _lang_normalize_super_args(expr, method)
```

Normalize a super call against the inherited source signature.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `expr` | `dynamic` | — |  |
| `method` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7257)

<a id="function-function-mlc-minilang-parser-lang-num-function-lang-num-value-node-mlc-minilang-parser-ml-448227959"></a>
### _lang_num

```ml
function _lang_num(value, node)
```

Parse or represent lang num in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5693)

<a id="function-function-mlc-minilang-parser-lang-receiver-get-function-lang-receiver-get-pairs-name-mlc-minilang-parser-ml-229832680"></a>
### _lang_receiver_get

```ml
function _lang_receiver_get(pairs, name)
```

Lookup a statically known instance receiver in the current method.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pairs` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7097)

<a id="function-function-mlc-minilang-parser-lang-receiver-set-function-lang-receiver-set-pairs-name-qname-mlc-minilang-parser-ml-2012244876"></a>
### _lang_receiver_set

```ml
function _lang_receiver_set(pairs, name, qname)
```

Record a receiver type without creating duplicate names.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pairs` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7111)

<a id="function-function-mlc-minilang-parser-lang-receiver-type-function-lang-receiver-type-name-mlc-minilang-parser-ml-1144396101"></a>
### _lang_receiver_type

```ml
function _lang_receiver_type(name)
```

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7105)

<a id="function-function-mlc-minilang-parser-lang-remove-interfaces-function-lang-remove-interfaces-body-mlc-minilang-parser-ml-1622339556"></a>
### _lang_remove_interfaces

```ml
function _lang_remove_interfaces(body)
```

Parse or represent lang remove interfaces in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8537)

<a id="function-function-mlc-minilang-parser-lang-resolve-class-type-function-lang-resolve-class-type-raw-current-mlc-minilang-parser-ml-1961496897"></a>
### _lang_resolve_class_type

```ml
function _lang_resolve_class_type(raw, current)
```

Resolve a source class name using the current namespace.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |
| `current` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7083)

<a id="function-function-mlc-minilang-parser-lang-resolve-import-alias-function-lang-resolve-import-alias-name-mlc-minilang-parser-ml-2119537265"></a>
### _lang_resolve_import_alias

```ml
function _lang_resolve_import_alias(name)
```

Resolve declaration aliases with the same bounded expansion as codegen.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6955)

<a id="function-function-mlc-minilang-parser-lang-rewrite-yields-function-lang-rewrite-yields-body-fn-names-mlc-minilang-parser-ml-1323349854"></a>
### _lang_rewrite_yields

```ml
function _lang_rewrite_yields(body, fn, names)
```

Parse or represent lang rewrite yields in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — |  |
| `fn` | `dynamic` | — |  |
| `names` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5998)

<a id="function-function-mlc-minilang-parser-lang-select-helper-function-lang-select-helper-mlc-minilang-parser-ml-1613669244"></a>
### _lang_select_helper

```ml
function _lang_select_helper()
```

Parse or represent lang select helper in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6691)

<a id="function-function-mlc-minilang-parser-lang-sort-strings-function-lang-sort-strings-items-mlc-minilang-parser-ml-356175926"></a>
### _lang_sort_strings

```ml
function _lang_sort_strings(items)
```

Parse or represent lang sort strings in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `items` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6089)

<a id="function-function-mlc-minilang-parser-lang-static-access-name-function-lang-static-access-name-qname-receiver-raw-mlc-minilang-parser-ml-748377603"></a>
### _lang_static_access_name

```ml
function _lang_static_access_name(qname, receiver, raw)
```

Resolve a private or protected static call made from its declaring class.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `receiver` | `dynamic` | — |  |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7245)

<a id="function-function-mlc-minilang-parser-lang-validate-interfaces-function-lang-validate-interfaces-program-mlc-minilang-parser-ml-171382428"></a>
### _lang_validate_interfaces

```ml
function _lang_validate_interfaces(program)
```

Parse or represent lang validate interfaces in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7903)

<a id="function-function-mlc-minilang-parser-lang-var-function-lang-var-name-node-mlc-minilang-parser-ml-172090983"></a>
### _lang_var

```ml
function _lang_var(name, node)
```

Parse or represent lang var in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5687)

<a id="function-function-mlc-minilang-parser-lang-void-function-lang-void-node-mlc-minilang-parser-ml-1408191438"></a>
### _lang_void

```ml
function _lang_void(node)
```

Parse or represent lang void in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `node` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5699)

<a id="global-global-mlc-minilang-parser-language-async-pool-name-language-async-pool-name-mlc-minilang-parser-ml-535461006"></a>
### _language_async_pool_name

```ml
_language_async_pool_name
```

Track language async pool name compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5654)

<a id="global-global-mlc-minilang-parser-language-await-file-language-await-file-mlc-minilang-parser-ml-1159632028"></a>
### _language_await_file

```ml
_language_await_file
```

Track language await file compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5658)

<a id="global-global-mlc-minilang-parser-language-await-pos-language-await-pos-mlc-minilang-parser-ml-1335344342"></a>
### _language_await_pos

```ml
_language_await_pos
```

Track language await pos compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5656)

<a id="global-global-mlc-minilang-parser-language-current-base-language-current-base-mlc-minilang-parser-ml-1381151328"></a>
### _language_current_base

```ml
_language_current_base
```

Base class for the method currently passing through expression lowering.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6904)

<a id="global-global-mlc-minilang-parser-language-current-class-language-current-class-mlc-minilang-parser-ml-329781242"></a>
### _language_current_class

```ml
_language_current_class
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6905)

<a id="global-global-mlc-minilang-parser-language-current-receiver-types-language-current-receiver-types-mlc-minilang-parser-ml-57594748"></a>
### _language_current_receiver_types

```ml
_language_current_receiver_types
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6906)

<a id="global-global-mlc-minilang-parser-language-expanded-classes-language-expanded-classes-mlc-minilang-parser-ml-548209562"></a>
### _language_expanded_classes

```ml
_language_expanded_classes
```

Names of classes whose inheritance has been resolved.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6902)

<a id="global-global-mlc-minilang-parser-language-failure-language-failure-mlc-minilang-parser-ml-1700825578"></a>
### _language_failure

```ml
_language_failure
```

Track language failure compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5664)

<a id="global-global-mlc-minilang-parser-language-has-method-overloads-language-has-method-overloads-mlc-minilang-parser-ml-1273703018"></a>
### _language_has_method_overloads

```ml
_language_has_method_overloads
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6907)

<a id="global-global-mlc-minilang-parser-language-import-aliases-language-import-aliases-mlc-minilang-parser-ml-1604768414"></a>
### _language_import_aliases

```ml
_language_import_aliases
```

Import aliases used while resolving class and interface declarations.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6909)

<a id="global-global-mlc-minilang-parser-language-interfaces-language-interfaces-mlc-minilang-parser-ml-2141610586"></a>
### _language_interfaces

```ml
_language_interfaces
```

Track language interfaces compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6898)

<a id="global-global-mlc-minilang-parser-language-needs-async-pool-language-needs-async-pool-mlc-minilang-parser-ml-1338149912"></a>
### _language_needs_async_pool

```ml
_language_needs_async_pool
```

Track language needs async pool compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5652)

<a id="global-global-mlc-minilang-parser-language-needs-await-language-needs-await-mlc-minilang-parser-ml-1576626934"></a>
### _language_needs_await

```ml
_language_needs_await
```

Track language needs await compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5648)

<a id="global-global-mlc-minilang-parser-language-needs-select-language-needs-select-mlc-minilang-parser-ml-432760030"></a>
### _language_needs_select

```ml
_language_needs_select
```

Track language needs select compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5650)

<a id="global-global-mlc-minilang-parser-language-select-file-language-select-file-mlc-minilang-parser-ml-1251553414"></a>
### _language_select_file

```ml
_language_select_file
```

Track language select file compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5662)

<a id="global-global-mlc-minilang-parser-language-select-pos-language-select-pos-mlc-minilang-parser-ml-1275235008"></a>
### _language_select_pos

```ml
_language_select_pos
```

Track language select pos compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5660)

<a id="global-global-mlc-minilang-parser-language-serial-language-serial-mlc-minilang-parser-ml-1058830922"></a>
### _language_serial

```ml
_language_serial
```

Track language serial compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5646)

<a id="global-global-mlc-minilang-parser-language-structs-language-structs-mlc-minilang-parser-ml-201932106"></a>
### _language_structs

```ml
_language_structs
```

Track language structs compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6900)

<a id="global-global-mlc-minilang-parser-last-error-last-error-mlc-minilang-parser-ml-1321459950"></a>
### _last_error

```ml
_last_error
```

Track last error compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1878)

<a id="function-function-mlc-minilang-parser-line-col-function-line-col-source-pos-mlc-minilang-parser-ml-36477455"></a>
### _line_col

```ml
function _line_col(source, pos)
```

Parse or represent line col in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1802)

<a id="function-function-mlc-minilang-parser-match-kind-function-match-kind-kind-mlc-minilang-parser-ml-1282613646"></a>
### _match_kind

```ml
function _match_kind(kind)
```

Parse or represent match kind in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2045)

<a id="function-function-mlc-minilang-parser-match-value-function-match-value-kind-value-mlc-minilang-parser-ml-1343077697"></a>
### _match_value

```ml
function _match_value(kind, value)
```

Parse or represent match value in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2054)

<a id="global-global-mlc-minilang-parser-max-errors-max-errors-mlc-minilang-parser-ml-1741374078"></a>
### _max_errors

```ml
_max_errors
```

Track max errors compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1898)

<a id="function-function-mlc-minilang-parser-method-dispatch-function-method-dispatch-name-methods-arity-direct-origin-static-method-mlc-minilang-parser-ml-1080617385"></a>
### _method_dispatch

```ml
function _method_dispatch(name, methods, arity, direct, origin, static_method)
```

Build an arity-specific dispatcher with virtual or base-only calls.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |
| `methods` | `dynamic` | — |  |
| `arity` | `dynamic` | — |  |
| `direct` | `dynamic` | — |  |
| `origin` | `dynamic` | — |  |
| `static_method` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7425)

<a id="function-function-mlc-minilang-parser-modern-abi-type-function-modern-abi-type-mlc-minilang-parser-ml-665602246"></a>
### _modern_abi_type

```ml
function _modern_abi_type()
```

Read an identifier or keyword spelling for a foreign-function ABI type.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9756)

<a id="function-function-mlc-minilang-parser-modern-assignment-function-modern-assignment-start-require-semicolon-true-mlc-minilang-parser-ml-1780987808"></a>
### _modern_assignment

```ml
function _modern_assignment(start, require_semicolon = true)
```

Parse assignments, calls and increments with an optional statement terminator.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |
| `require_semicolon` | `dynamic` | <code>true</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9055)

<a id="function-function-mlc-minilang-parser-modern-binding-function-modern-binding-start-result-marker-require-semicolon-true-mlc-minilang-parser-ml-300635479"></a>
### _modern_binding

```ml
function _modern_binding(start, result, marker, require_semicolon = true)
```

Build an assignment carrying its one-write or persistent type-contract marker.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |
| `result` | `dynamic` | — |  |
| `marker` | `dynamic` | — |  |
| `require_semicolon` | `dynamic` | <code>true</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9022)

<a id="function-function-mlc-minilang-parser-modern-body-function-modern-body-namespace-body-false-mlc-minilang-parser-ml-1214526966"></a>
### _modern_body

```ml
function _modern_body(namespace_body = false)
```

Collect brace-delimited statements, enforcing namespace restrictions and recovery.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `namespace_body` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8900)

<a id="function-function-mlc-minilang-parser-modern-cfor-function-modern-cfor-start-mlc-minilang-parser-ml-909737994"></a>
### _modern_cfor

```ml
function _modern_cfor(start)
```

A three-clause loop is lowered directly to existing scoped If/While nodes. The first-pass flag puts updates at the next iteration's entry: continue reaches them once, while break/return/error propagation leave without them. If(cond) preserves MiniLang truthiness (including overloaded ! being inert) and gives the user body its own scope, separate from initializer/update names. Lower a three-clause loop to scoped If and While nodes with continue-safe updates.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9172)

<a id="function-function-mlc-minilang-parser-modern-condition-function-modern-condition-mlc-minilang-parser-ml-566486430"></a>
### _modern_condition

```ml
function _modern_condition()
```

Parse an expression enclosed by the required condition parentheses.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8877)

<a id="global-global-mlc-minilang-parser-modern-constructor-syntax-seen-modern-constructor-syntax-seen-mlc-minilang-parser-ml-871604098"></a>
### _modern_constructor_syntax_seen

```ml
_modern_constructor_syntax_seen
```

Whether Modern constructor syntax has been encountered for later validation.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1868)

<a id="function-function-mlc-minilang-parser-modern-contract-function-modern-contract-mlc-minilang-parser-ml-1531463886"></a>
### _modern_contract

```ml
function _modern_contract()
```

Parse a type contract or map dynamic to an unconstrained binding.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8726)

<a id="function-function-mlc-minilang-parser-modern-enum-function-modern-enum-start-mlc-minilang-parser-ml-141295858"></a>
### _modern_enum

```ml
function _modern_enum(start)
```

Preserve enum variant names and explicit value expressions in an EnumDef node.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9720)

<a id="function-function-mlc-minilang-parser-modern-extern-function-modern-extern-start-mlc-minilang-parser-ml-1592257506"></a>
### _modern_extern

```ml
function _modern_extern(start)
```

Parse foreign function signatures or native struct field layouts.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9764)

<a id="global-global-mlc-minilang-parser-modern-for-id-modern-for-id-mlc-minilang-parser-ml-791953762"></a>
### _modern_for_id

```ml
_modern_for_id
```

Per-source hygienic names for three-clause for lowering.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1870)

<a id="function-function-mlc-minilang-parser-modern-for-initializers-function-modern-for-initializers-mlc-minilang-parser-ml-2108464918"></a>
### _modern_for_initializers

```ml
function _modern_for_initializers()
```

Read a loop initializer as shared-contract declarations or ordinary header statements.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9126)

<a id="function-function-mlc-minilang-parser-modern-for-statements-function-modern-for-statements-terminator-mlc-minilang-parser-ml-1446634419"></a>
### _modern_for_statements

```ml
function _modern_for_statements(terminator)
```

Header clauses share ordinary MiniLang assignments/calls; a comma sequences complete statements here, never a new value-producing comma expression. Read ordered comma-separated assignment, call or increment statements in a loop header.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `terminator` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9107)

<a id="function-function-mlc-minilang-parser-modern-function-function-modern-function-start-modifiers-result-name-method-false-signature-false-constructor-false-mlc-minilang-parser-ml-2038666409"></a>
### _modern_function

```ml
function _modern_function(start, modifiers, result, name, method = false, signature = false, constructor = false)
```

Build function or method declarations with parameter contracts and modifier checks.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |
| `modifiers` | `dynamic` | — |  |
| `result` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `method` | `dynamic` | <code>false</code> |  |
| `signature` | `dynamic` | <code>false</code> |  |
| `constructor` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8961)

<a id="function-function-mlc-minilang-parser-modern-increment-function-modern-increment-start-target-op-symbol-mlc-minilang-parser-ml-1925761041"></a>
### _modern_increment

```ml
function _modern_increment(start, target, op_symbol)
```

Lower variable-only increment and decrement statements to ordinary assignments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |
| `target` | `dynamic` | — |  |
| `op_symbol` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9041)

<a id="function-function-mlc-minilang-parser-modern-interface-function-modern-interface-start-mlc-minilang-parser-ml-2006378178"></a>
### _modern_interface

```ml
function _modern_interface(start)
```

Parse inherited interfaces and type-first method signatures at declaration scope.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9461)

<a id="function-function-mlc-minilang-parser-modern-lambda-ahead-function-modern-lambda-ahead-mlc-minilang-parser-ml-1366284062"></a>
### _modern_lambda_ahead

```ml
function _modern_lambda_ahead()
```

Distinguish typed lambda headers from ordinary parenthesized expressions.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8760)

<a id="function-function-mlc-minilang-parser-modern-lazy-modifier-ahead-function-modern-lazy-modifier-ahead-mlc-minilang-parser-ml-1430030776"></a>
### _modern_lazy_modifier_ahead

```ml
function _modern_lazy_modifier_ahead()
```

Check whether following modifiers establish a lazy iterator declaration.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8933)

<a id="function-function-mlc-minilang-parser-modern-match-ahead-function-modern-match-ahead-mlc-minilang-parser-ml-1806936702"></a>
### _modern_match_ahead

```ml
function _modern_match_ahead()
```

Distinguish a match statement from a call by its following brace-delimited body.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9394)

<a id="global-global-mlc-minilang-parser-modern-mode-modern-mode-mlc-minilang-parser-ml-863382338"></a>
### _modern_mode

```ml
_modern_mode
```

Current surface grammar; every parse entry resets this state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1859)

<a id="function-function-mlc-minilang-parser-modern-modifiers-function-modern-modifiers-mlc-minilang-parser-ml-2060850424"></a>
### _modern_modifiers

```ml
function _modern_modifiers()
```

Collect unescaped declaration modifiers and reject duplicate spellings.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8946)

<a id="function-function-mlc-minilang-parser-modern-operator-function-modern-operator-start-owner-result-modifiers-methods-mlc-minilang-parser-ml-1546793476"></a>
### _modern_operator

```ml
function _modern_operator(start, owner, result, modifiers, methods)
```

Validate typed operator signatures and create uniquely named static method nodes.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |
| `owner` | `dynamic` | — |  |
| `result` | `dynamic` | — |  |
| `modifiers` | `dynamic` | — |  |
| `methods` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9673)

<a id="function-function-mlc-minilang-parser-modern-option-parts-function-modern-option-parts-argument-filename-pos-mlc-minilang-parser-ml-2015819594"></a>
### _modern_option_parts

```ml
function _modern_option_parts(argument, filename, pos)
```

Split a type-first compile option into its name, declared type and default expression.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `argument` | `dynamic` | — |  |
| `filename` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9907)

<a id="function-function-mlc-minilang-parser-modern-parameters-function-modern-parameters-mlc-minilang-parser-ml-191178134"></a>
### _modern_parameters

```ml
function _modern_parameters()
```

Collect type-first parameters and enforce default and variadic ordering.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8781)

<a id="function-function-mlc-minilang-parser-modern-parse-asm-function-modern-parse-asm-mlc-minilang-parser-ml-1162466462"></a>
### _modern_parse_asm

```ml
function _modern_parse_asm()
```

Collect Modern x64 assembly operands, result contracts and instruction records.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9831)

<a id="function-function-mlc-minilang-parser-modern-parse-lambda-function-modern-parse-lambda-mlc-minilang-parser-ml-593359406"></a>
### _modern_parse_lambda

```ml
function _modern_parse_lambda()
```

Build a shared Lambda node from a Modern expression-bodied declaration.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8826)

<a id="function-function-mlc-minilang-parser-modern-parse-new-function-modern-parse-new-mlc-minilang-parser-ml-1764988748"></a>
### _modern_parse_new

```ml
function _modern_parse_new()
```

Mark a qualified constructor call for later static constructor validation.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8848)

<a id="global-global-mlc-minilang-parser-modern-pending-close-modern-pending-close-mlc-minilang-parser-ml-1479680190"></a>
### _modern_pending_close

```ml
_modern_pending_close
```

Whether one virtual closing angle bracket remains from a nested type token.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1862)

<a id="function-function-mlc-minilang-parser-modern-require-type-close-function-modern-require-type-close-mlc-minilang-parser-ml-1876476170"></a>
### _modern_require_type_close

```ml
function _modern_require_type_close()
```

Require a closing angle bracket and report its source position when missing.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8711)

<a id="function-function-mlc-minilang-parser-modern-semicolon-function-modern-semicolon-mlc-minilang-parser-ml-1541512414"></a>
### _modern_semicolon

```ml
function _modern_semicolon()
```

Require the statement terminator used by the Modern grammar.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8871)

<a id="global-global-mlc-minilang-parser-modern-split-index-modern-split-index-mlc-minilang-parser-ml-1244046666"></a>
### _modern_split_index

```ml
_modern_split_index
```

Token index whose >> spelling is exposed as the remaining virtual >.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1865)

<a id="function-function-mlc-minilang-parser-modern-statement-function-modern-statement-mlc-minilang-parser-ml-977746794"></a>
### _modern_statement

```ml
function _modern_statement()
```

Dispatch Modern declarations and control flow into the shared statement AST.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9205)

<a id="function-function-mlc-minilang-parser-modern-struct-function-modern-struct-start-mlc-minilang-parser-ml-1756732170"></a>
### _modern_struct

```ml
function _modern_struct(start)
```

Collect struct or class members, inheritance, layout and visibility metadata.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9498)

<a id="function-function-mlc-minilang-parser-modern-switch-function-modern-switch-start-mlc-minilang-parser-ml-606865418"></a>
### _modern_switch

```ml
function _modern_switch(start)
```

Collect value or inclusive-range cases and a default block into a Switch node.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9410)

<a id="function-function-mlc-minilang-parser-modern-sync-function-modern-sync-mlc-minilang-parser-ml-288040106"></a>
### _modern_sync

```ml
function _modern_sync()
```

Skip an invalid statement to a semicolon or enclosing brace boundary.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8888)

<a id="function-function-mlc-minilang-parser-modern-type-close-function-modern-type-close-mlc-minilang-parser-ml-1399011766"></a>
### _modern_type_close

```ml
function _modern_type_close()
```

Consume a type-closing angle bracket, virtually splitting a nested >> token.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8695)

<a id="function-function-mlc-minilang-parser-modern-type-end-function-modern-type-end-index-mlc-minilang-parser-ml-28286022"></a>
### _modern_type_end

```ml
function _modern_type_end(index)
```

Pure, non-mutating lookahead. No op_symbol table or speculative AST is needed. Look ahead to the token after a type without advancing the parser cursor.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `index` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8737)

<a id="function-function-mlc-minilang-parser-modern-type-token-function-modern-type-token-tok-mlc-minilang-parser-ml-459620868"></a>
### _modern_type_token

```ml
function _modern_type_token(tok)
```

Recognize identifier and keyword tokens accepted as Modern type names.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8717)

<a id="function-function-mlc-minilang-parser-modern-word-function-modern-word-word-mlc-minilang-parser-ml-1853648918"></a>
### _modern_word

```ml
function _modern_word(word)
```

Modern surface grammar. These routines create the same AST nodes as the Classic parser; all binding, type, lowering and runtime passes stay shared. Recognize a contextual word while excluding escaped identifiers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `word` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8686)

<a id="function-function-mlc-minilang-parser-named-factories-function-named-factories-qname-st-methods-mlc-minilang-parser-ml-415379877"></a>
### _named_factories

```ml
function _named_factories(qname, st, methods)
```

Construct the raw instance once, then invoke the selected body.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `qname` | `dynamic` | — |  |
| `st` | `dynamic` | — |  |
| `methods` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8354)

<a id="function-function-mlc-minilang-parser-new-function-node-function-new-function-node-name-params-body-is-static-is-inline-is-synchronized-param-types-param-optional-param-defaults-variadic-index-return-type-return-optional-is-async-is-iterator-pos-filename-mlc-minilang-parser-ml-1740795503"></a>
### _new_function_node

```ml
function _new_function_node(name, params, body, is_static, is_inline, is_synchronized, param_types, param_optional, param_defaults, variadic_index, return_type, return_optional, is_async, is_iterator, pos, filename)
```

Keep compiler-internal closure fields centralized when surface syntax creates ordinary, lambda, iterator or async functions.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |
| `params` | `dynamic` | — |  |
| `body` | `dynamic` | — |  |
| `is_static` | `dynamic` | — |  |
| `is_inline` | `dynamic` | — |  |
| `is_synchronized` | `dynamic` | — |  |
| `param_types` | `dynamic` | — |  |
| `param_optional` | `dynamic` | — |  |
| `param_defaults` | `dynamic` | — |  |
| `variadic_index` | `dynamic` | — |  |
| `return_type` | `dynamic` | — |  |
| `return_optional` | `dynamic` | — |  |
| `is_async` | `dynamic` | — |  |
| `is_iterator` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |
| `filename` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1001)

<a id="global-global-mlc-minilang-parser-ns-depth-ns-depth-mlc-minilang-parser-ml-736680906"></a>
### _ns_depth

```ml
_ns_depth
```

Track ns depth compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1884)

<a id="function-function-mlc-minilang-parser-overload-signature-function-overload-signature-method-mlc-minilang-parser-ml-613189595"></a>
### _overload_signature

```ml
function _overload_signature(method)
```

Parameter signatures identify implementation slots independently of return types.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `method` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7410)

<a id="function-function-mlc-minilang-parser-parse-array-type-suffix-function-parse-array-type-suffix-name-mlc-minilang-parser-ml-685424973"></a>
### _parse_array_type_suffix

```ml
function _parse_array_type_suffix(name)
```

Read the element contract without consuming an outer optional marker.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2628)

<a id="function-function-mlc-minilang-parser-parse-asm-expr-function-parse-asm-expr-mlc-minilang-parser-ml-2137069054"></a>
### _parse_asm_expr

```ml
function _parse_asm_expr()
```

Parse a typed symbolic inline x64 block.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2511)

<a id="function-function-mlc-minilang-parser-parse-base-int-function-parse-base-int-raw-start-index-base-mlc-minilang-parser-ml-17195282"></a>
### _parse_base_int

```ml
function _parse_base_int(raw, start_index, base)
```

Returns parse base int.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |
| `start_index` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2241)

<a id="function-function-mlc-minilang-parser-parse-block-until-function-parse-block-until-stop-keywords-end-type-start-pos-mlc-minilang-parser-ml-2139376230"></a>
### _parse_block_until

```ml
function _parse_block_until(stop_keywords, end_type, start_pos)
```

Returns parse block until.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `stop_keywords` | `dynamic` | — |  |
| `end_type` | `dynamic` | — |  |
| `start_pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3410)

<a id="function-function-mlc-minilang-parser-parse-block-until-end-function-parse-block-until-end-end-type-start-pos-mlc-minilang-parser-ml-1915823777"></a>
### _parse_block_until_end

```ml
function _parse_block_until_end(end_type, start_pos)
```

Returns parse block until end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `end_type` | `dynamic` | — |  |
| `start_pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3301)

<a id="function-function-mlc-minilang-parser-parse-call-arguments-function-parse-call-arguments-mlc-minilang-parser-ml-684252158"></a>
### _parse_call_arguments

```ml
function _parse_call_arguments()
```

Returns parse call arguments.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2763)

<a id="function-function-mlc-minilang-parser-parse-dotted-name-function-parse-dotted-name-mlc-minilang-parser-ml-475088762"></a>
### _parse_dotted_name

```ml
function _parse_dotted_name()
```

Returns parse dotted name.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3097)

<a id="function-function-mlc-minilang-parser-parse-expr-function-parse-expr-min-prec-mlc-minilang-parser-ml-1451801121"></a>
### _parse_expr

```ml
function _parse_expr(min_prec)
```

Returns parse expr.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `min_prec` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2947)

<a id="function-function-mlc-minilang-parser-parse-expr-list-function-parse-expr-list-end-kind-mlc-minilang-parser-ml-471735646"></a>
### _parse_expr_list

```ml
function _parse_expr_list(end_kind)
```

Returns parse expr list.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `end_kind` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2336)

<a id="function-function-mlc-minilang-parser-parse-extern-param-function-parse-extern-param-mlc-minilang-parser-ml-1936636852"></a>
### _parse_extern_param

```ml
function _parse_extern_param()
```

Returns parse extern param.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3127)

<a id="function-function-mlc-minilang-parser-parse-extern-param-list-function-parse-extern-param-list-end-kind-mlc-minilang-parser-ml-889062222"></a>
### _parse_extern_param_list

```ml
function _parse_extern_param_list(end_kind)
```

Returns parse extern param list.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `end_kind` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3154)

<a id="function-function-mlc-minilang-parser-parse-float-literal-function-parse-float-literal-raw-mlc-minilang-parser-ml-1448544044"></a>
### _parse_float_literal

```ml
function _parse_float_literal(raw)
```

Returns parse float literal.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2265)

<a id="function-function-mlc-minilang-parser-parse-ident-list-function-parse-ident-list-end-kind-mlc-minilang-parser-ml-791848414"></a>
### _parse_ident_list

```ml
function _parse_ident_list(end_kind)
```

Returns parse ident list.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `end_kind` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3031)

<a id="function-function-mlc-minilang-parser-parse-int-literal-function-parse-int-literal-raw-mlc-minilang-parser-ml-1603272168"></a>
### _parse_int_literal

```ml
function _parse_int_literal(raw)
```

Returns parse int literal.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2253)

<a id="function-function-mlc-minilang-parser-parse-namespace-def-function-parse-namespace-def-start-pos-mlc-minilang-parser-ml-467393215"></a>
### _parse_namespace_def

```ml
function _parse_namespace_def(start_pos)
```

Returns parse namespace def.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3180)

<a id="function-function-mlc-minilang-parser-parse-parameter-list-function-parse-parameter-list-mlc-minilang-parser-ml-351279608"></a>
### _parse_parameter_list

```ml
function _parse_parameter_list()
```

Returns parse parameter list.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2681)

<a id="function-function-mlc-minilang-parser-parse-postfix-function-parse-postfix-mlc-minilang-parser-ml-956530126"></a>
### _parse_postfix

```ml
function _parse_postfix()
```

Returns parse postfix.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2828)

<a id="function-function-mlc-minilang-parser-parse-primary-function-parse-primary-mlc-minilang-parser-ml-186727750"></a>
### _parse_primary

```ml
function _parse_primary()
```

Returns parse primary.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2362)

<a id="function-function-mlc-minilang-parser-parse-stmt-function-parse-stmt-mlc-minilang-parser-ml-1644404112"></a>
### _parse_stmt

```ml
function _parse_stmt()
```

Parse one statement, delegating to the modern parser when modern mode is active.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3585)

<a id="function-function-mlc-minilang-parser-parse-stmt-break-function-parse-stmt-break-start-pos-t-mlc-minilang-parser-ml-1876806755"></a>
### _parse_stmt_break

```ml
function _parse_stmt_break(start_pos, t)
```

Returns parse stmt break.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3823)

<a id="function-function-mlc-minilang-parser-parse-stmt-const-function-parse-stmt-const-start-pos-t-mlc-minilang-parser-ml-1610490731"></a>
### _parse_stmt_const

```ml
function _parse_stmt_const(start_pos, t)
```

Returns parse stmt const.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3767)

<a id="function-function-mlc-minilang-parser-parse-stmt-continue-function-parse-stmt-continue-start-pos-t-mlc-minilang-parser-ml-1042039421"></a>
### _parse_stmt_continue

```ml
function _parse_stmt_continue(start_pos, t)
```

Returns parse stmt continue.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3840)

<a id="function-function-mlc-minilang-parser-parse-stmt-defer-function-parse-stmt-defer-start-pos-t-mlc-minilang-parser-ml-999751397"></a>
### _parse_stmt_defer

```ml
function _parse_stmt_defer(start_pos, t)
```

Returns parse stmt defer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3920)

<a id="function-function-mlc-minilang-parser-parse-stmt-enum-function-parse-stmt-enum-start-pos-t-mlc-minilang-parser-ml-817767041"></a>
### _parse_stmt_enum

```ml
function _parse_stmt_enum(start_pos, t)
```

Returns parse stmt enum.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4534)

<a id="function-function-mlc-minilang-parser-parse-stmt-extern-function-parse-stmt-extern-start-pos-t-mlc-minilang-parser-ml-403281573"></a>
### _parse_stmt_extern

```ml
function _parse_stmt_extern(start_pos, t)
```

Returns parse stmt extern.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3940)

<a id="function-function-mlc-minilang-parser-parse-stmt-for-function-parse-stmt-for-start-pos-t-mlc-minilang-parser-ml-1144812571"></a>
### _parse_stmt_for

```ml
function _parse_stmt_for(start_pos, t)
```

Returns parse stmt for.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4874)

<a id="function-function-mlc-minilang-parser-parse-stmt-function-function-parse-stmt-function-start-pos-t-mlc-minilang-parser-ml-95524909"></a>
### _parse_stmt_function

```ml
function _parse_stmt_function(start_pos, t)
```

Returns parse stmt function.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4609)

<a id="function-function-mlc-minilang-parser-parse-stmt-global-function-parse-stmt-global-start-pos-t-mlc-minilang-parser-ml-2138045605"></a>
### _parse_stmt_global

```ml
function _parse_stmt_global(start_pos, t)
```

Returns parse stmt global.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3850)

<a id="function-function-mlc-minilang-parser-parse-stmt-ident-function-parse-stmt-ident-start-pos-first-tok-mlc-minilang-parser-ml-1453814254"></a>
### _parse_stmt_ident

```ml
function _parse_stmt_ident(start_pos, first_tok)
```

Returns parse stmt ident.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `first_tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4914)

<a id="function-function-mlc-minilang-parser-parse-stmt-if-function-parse-stmt-if-start-pos-t-mlc-minilang-parser-ml-1322990389"></a>
### _parse_stmt_if

```ml
function _parse_stmt_if(start_pos, t)
```

Returns parse stmt if.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4815)

<a id="function-function-mlc-minilang-parser-parse-stmt-import-function-parse-stmt-import-start-pos-t-mlc-minilang-parser-ml-662978865"></a>
### _parse_stmt_import

```ml
function _parse_stmt_import(start_pos, t)
```

Returns parse stmt import.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3735)

<a id="function-function-mlc-minilang-parser-parse-stmt-interface-function-parse-stmt-interface-start-pos-tok-mlc-minilang-parser-ml-1030662077"></a>
### _parse_stmt_interface

```ml
function _parse_stmt_interface(start_pos, tok)
```

Returns parse stmt interface.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4034)

<a id="function-function-mlc-minilang-parser-parse-stmt-loop-function-parse-stmt-loop-start-pos-t-mlc-minilang-parser-ml-117125565"></a>
### _parse_stmt_loop

```ml
function _parse_stmt_loop(start_pos, t)
```

Returns parse stmt loop.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4667)

<a id="function-function-mlc-minilang-parser-parse-stmt-namespace-function-parse-stmt-namespace-start-pos-t-mlc-minilang-parser-ml-1071847403"></a>
### _parse_stmt_namespace

```ml
function _parse_stmt_namespace(start_pos, t)
```

Returns parse stmt namespace.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3726)

<a id="function-function-mlc-minilang-parser-parse-stmt-package-function-parse-stmt-package-start-pos-t-mlc-minilang-parser-ml-421259793"></a>
### _parse_stmt_package

```ml
function _parse_stmt_package(start_pos, t)
```

Returns parse stmt package.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3701)

<a id="function-function-mlc-minilang-parser-parse-stmt-print-function-parse-stmt-print-start-pos-t-mlc-minilang-parser-ml-256477979"></a>
### _parse_stmt_print

```ml
function _parse_stmt_print(start_pos, t)
```

Returns parse stmt print.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3811)

<a id="function-function-mlc-minilang-parser-parse-stmt-recover-function-parse-stmt-recover-stop-keywords-end-type-mlc-minilang-parser-ml-1546652525"></a>
### _parse_stmt_recover

```ml
function _parse_stmt_recover(stop_keywords, end_type)
```

Returns parse stmt recover.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `stop_keywords` | `dynamic` | — |  |
| `end_type` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4988)

<a id="function-function-mlc-minilang-parser-parse-stmt-return-function-parse-stmt-return-start-pos-t-mlc-minilang-parser-ml-86255477"></a>
### _parse_stmt_return

```ml
function _parse_stmt_return(start_pos, t)
```

Returns parse stmt return.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3881)

<a id="function-function-mlc-minilang-parser-parse-stmt-struct-function-parse-stmt-struct-start-pos-t-mlc-minilang-parser-ml-1886394821"></a>
### _parse_stmt_struct

```ml
function _parse_stmt_struct(start_pos, t)
```

Returns parse stmt struct.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4098)

<a id="function-function-mlc-minilang-parser-parse-stmt-switch-function-parse-stmt-switch-start-pos-t-mlc-minilang-parser-ml-1183801933"></a>
### _parse_stmt_switch

```ml
function _parse_stmt_switch(start_pos, t)
```

Returns parse stmt switch.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4720)

<a id="function-function-mlc-minilang-parser-parse-stmt-synchronized-function-parse-stmt-synchronized-start-pos-t-mlc-minilang-parser-ml-2088041877"></a>
### _parse_stmt_synchronized

```ml
function _parse_stmt_synchronized(start_pos, t)
```

Returns parse stmt synchronized.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3783)

<a id="function-function-mlc-minilang-parser-parse-stmt-while-function-parse-stmt-while-start-pos-t-mlc-minilang-parser-ml-272909159"></a>
### _parse_stmt_while

```ml
function _parse_stmt_while(start_pos, t)
```

Returns parse stmt while.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `t` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L4857)

<a id="function-function-mlc-minilang-parser-parse-stmt-yield-function-parse-stmt-yield-start-pos-tok-mlc-minilang-parser-ml-1674674669"></a>
### _parse_stmt_yield

```ml
function _parse_stmt_yield(start_pos, tok)
```

Returns parse stmt yield.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `start_pos` | `dynamic` | — |  |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3900)

<a id="extern_function-extern-function-mlc-minilang-parser-parse-strtod-extern-function-parse-strtod-text-as-cstr-endptr-as-ptr-from-msvcrt-dll-symbol-strtod-returns-double-mlc-minilang-parser-ml-2007867238"></a>
### _parse_strtod

```ml
extern function _parse_strtod(text as cstr, endptr as ptr) from "msvcrt.dll" symbol "strtod" returns double
```

Returns parse strtod.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `cstr` | — |  |
| `endptr` | `ptr` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L28)

<a id="function-function-mlc-minilang-parser-parse-type-ref-function-parse-type-ref-mlc-minilang-parser-ml-430222728"></a>
### _parse_type_ref

```ml
function _parse_type_ref()
```

Returns parse type ref.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2603)

<a id="function-function-mlc-minilang-parser-parse-unary-function-parse-unary-mlc-minilang-parser-ml-704063402"></a>
### _parse_unary

```ml
function _parse_unary()
```

Returns parse unary.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2880)

<a id="function-function-mlc-minilang-parser-parser-chunk-tail-from-array-function-parser-chunk-tail-from-array-arr-cap-mlc-minilang-parser-ml-1785272287"></a>
### _parser_chunk_tail_from_array

```ml
function _parser_chunk_tail_from_array(arr, cap)
```

Returns parser chunk tail from array.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `cap` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1134)

<a id="function-function-mlc-minilang-parser-parser-chunk-tail-len-function-parser-chunk-tail-len-tail-mlc-minilang-parser-ml-1487200976"></a>
### _parser_chunk_tail_len

```ml
function _parser_chunk_tail_len(tail)
```

Returns parser chunk tail len.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tail` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1148)

<a id="function-function-mlc-minilang-parser-parser-chunk-tail-new-function-parser-chunk-tail-new-cap-mlc-minilang-parser-ml-299071438"></a>
### _parser_chunk_tail_new

```ml
function _parser_chunk_tail_new(cap)
```

Returns parser chunk tail new.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `cap` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1126)

<a id="function-function-mlc-minilang-parser-parser-chunk-tail-to-array-function-parser-chunk-tail-to-array-tail-mlc-minilang-parser-ml-974082346"></a>
### _parser_chunk_tail_to_array

```ml
function _parser_chunk_tail_to_array(tail)
```

Returns parser chunk tail to array.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tail` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1161)

<a id="function-function-mlc-minilang-parser-parser-chunk-unwrap-value-function-parser-chunk-unwrap-value-value-mlc-minilang-parser-ml-257964935"></a>
### _parser_chunk_unwrap_value

```ml
function _parser_chunk_unwrap_value(value)
```

Returns parser chunk unwrap value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1114)

<a id="global-global-mlc-minilang-parser-parser-chunk-void-sentinel-parser-chunk-void-sentinel-mlc-minilang-parser-ml-745592910"></a>
### _parser_chunk_void_sentinel

```ml
_parser_chunk_void_sentinel
```

Track parser chunk void sentinel compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1101)

<a id="function-function-mlc-minilang-parser-parser-chunk-wrap-value-function-parser-chunk-wrap-value-value-mlc-minilang-parser-ml-1167373083"></a>
### _parser_chunk_wrap_value

```ml
function _parser_chunk_wrap_value(value)
```

Returns parser chunk wrap value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1105)

<a id="function-function-mlc-minilang-parser-peek-function-peek-mlc-minilang-parser-ml-336315198"></a>
### _peek

```ml
function _peek()
```

Parse or represent peek in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2008)

<a id="function-function-mlc-minilang-parser-peek2-function-peek2-mlc-minilang-parser-ml-947026934"></a>
### _peek2

```ml
function _peek2()
```

Parse or represent peek2 in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2020)

<a id="function-function-mlc-minilang-parser-peek3-function-peek3-mlc-minilang-parser-ml-1307291770"></a>
### _peek3

```ml
function _peek3()
```

Parse or represent peek3 in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2217)

<a id="function-function-mlc-minilang-parser-peek-non-nl-function-peek-non-nl-mlc-minilang-parser-ml-267832150"></a>
### _peek_non_nl

```ml
function _peek_non_nl()
```

Parse or represent peek non nl in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3111)

<a id="function-function-mlc-minilang-parser-precedence-function-precedence-op-mlc-minilang-parser-ml-311473671"></a>
### _precedence

```ml
function _precedence(op)
```

Parse or represent precedence in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2273)

<a id="function-function-mlc-minilang-parser-prepare-constructor-chains-function-prepare-constructor-chains-st-qname-base-mlc-minilang-parser-ml-292714434"></a>
### _prepare_constructor_chains

```ml
function _prepare_constructor_chains(st, qname, base)
```

Bind delegation before ordinary super/member resolution. Constructors call another body on the same instance and never allocate a second receiver.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |
| `qname` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8132)

<a id="function-function-mlc-minilang-parser-record-error-function-record-error-err-mlc-minilang-parser-ml-104933803"></a>
### _record_error

```ml
function _record_error(err)
```

Parse or represent record error in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `err` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3346)

<a id="function-function-mlc-minilang-parser-repeat-function-repeat-text-n-mlc-minilang-parser-ml-457637029"></a>
### _repeat

```ml
function _repeat(text, n)
```

Parse or represent repeat in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |
| `n` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1788)

<a id="function-function-mlc-minilang-parser-replacedotswithslash-function-replacedotswithslash-name-mlc-minilang-parser-ml-1287845457"></a>
### _replaceDotsWithSlash

```ml
function _replaceDotsWithSlash(name)
```

Parse or represent replace dots with slash in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5009)

<a id="function-function-mlc-minilang-parser-reset-function-reset-tokens-source-filename-collect-errors-max-errors-mlc-minilang-parser-ml-1225112460"></a>
### _reset

```ml
function _reset(tokens, source, filename, collect_errors, max_errors)
```

Releases or resets reset.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tokens` | `dynamic` | — |  |
| `source` | `dynamic` | — |  |
| `filename` | `dynamic` | — |  |
| `collect_errors` | `dynamic` | — |  |
| `max_errors` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1983)

<a id="global-global-mlc-minilang-parser-seen-nonpackage-toplevel-stmt-seen-nonpackage-toplevel-stmt-mlc-minilang-parser-ml-2079644968"></a>
### _seen_nonpackage_toplevel_stmt

```ml
_seen_nonpackage_toplevel_stmt
```

Track seen nonpackage toplevel stmt compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1888)

<a id="global-global-mlc-minilang-parser-seen-package-seen-package-mlc-minilang-parser-ml-153827270"></a>
### _seen_package

```ml
_seen_package
```

Track seen package compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1886)

<a id="function-function-mlc-minilang-parser-set-error-function-set-error-message-pos-mlc-minilang-parser-ml-1563176001"></a>
### _set_error

```ml
function _set_error(message, pos)
```

Updates set error.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `message` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1953)

<a id="function-function-mlc-minilang-parser-skip-newlines-function-skip-newlines-mlc-minilang-parser-ml-1349351774"></a>
### _skip_newlines

```ml
function _skip_newlines()
```

Parse or represent skip newlines in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2086)

<a id="function-function-mlc-minilang-parser-skip-stmt-seps-function-skip-stmt-seps-mlc-minilang-parser-ml-447601712"></a>
### _skip_stmt_seps

```ml
function _skip_stmt_seps()
```

Parse or represent skip stmt seps in the MiniLang front end.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3057)

<a id="global-global-mlc-minilang-parser-source-source-mlc-minilang-parser-ml-434310726"></a>
### _source

```ml
_source
```

Track source compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1874)

<a id="function-function-mlc-minilang-parser-substr-function-substr-text-start-length-mlc-minilang-parser-ml-1655674179"></a>
### _substr

```ml
function _substr(text, start, length)
```

Parse or represent substr in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — |  |
| `start` | `dynamic` | — |  |
| `length` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1007)

<a id="function-function-mlc-minilang-parser-sync-stmt-function-sync-stmt-stop-keywords-end-type-mlc-minilang-parser-ml-1693418281"></a>
### _sync_stmt

```ml
function _sync_stmt(stop_keywords, end_type)
```

Parse or represent sync stmt in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `stop_keywords` | `dynamic` | — |  |
| `end_type` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L3357)

<a id="function-function-mlc-minilang-parser-tok-desc-function-tok-desc-tok-mlc-minilang-parser-ml-353689570"></a>
### _tok_desc

```ml
function _tok_desc(tok)
```

Converts tok desc.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L91)

<a id="function-function-mlc-minilang-parser-tok-kind-function-tok-kind-tok-mlc-minilang-parser-ml-830102320"></a>
### _tok_kind

```ml
function _tok_kind(tok)
```

Converts tok kind.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1920)

<a id="function-function-mlc-minilang-parser-tok-kind-id-inline-function-tok-kind-id-tok-mlc-minilang-parser-ml-940568509"></a>
### _tok_kind_id

```ml
inline function _tok_kind_id(tok)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1910)

<a id="function-function-mlc-minilang-parser-tok-pos-inline-function-tok-pos-tok-mlc-minilang-parser-ml-1463903453"></a>
### _tok_pos

```ml
inline function _tok_pos(tok)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1942)

<a id="function-function-mlc-minilang-parser-tok-text-part-function-tok-text-part-v-mlc-minilang-parser-ml-396664280"></a>
### _tok_text_part

```ml
function _tok_text_part(v)
```

Converts tok text part.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `v` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L79)

<a id="function-function-mlc-minilang-parser-tok-value-inline-function-tok-value-tok-mlc-minilang-parser-ml-1239632543"></a>
### _tok_value

```ml
inline function _tok_value(tok)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tok` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1926)

<a id="function-function-mlc-minilang-parser-token-arena-grow-function-token-arena-grow-arena-mlc-minilang-parser-ml-2029556189"></a>
### _token_arena_grow

```ml
function _token_arena_grow(arena)
```

Converts token arena grow.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arena` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1396)

<a id="function-function-mlc-minilang-parser-token-arena-new-function-token-arena-new-source-len-mlc-minilang-parser-ml-349777331"></a>
### _token_arena_new

```ml
function _token_arena_new(source_len)
```

Converts token arena new.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source_len` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1318)

<a id="function-function-mlc-minilang-parser-token-count-inline-function-token-count-tokens-mlc-minilang-parser-ml-93148851"></a>
### _token_count

```ml
inline function _token_count(tokens)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tokens` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1904)

<a id="function-function-mlc-minilang-parser-token-fixed-value-inline-function-token-fixed-value-kind-mlc-minilang-parser-ml-1959595933"></a>
### _token_fixed_value

```ml
inline function _token_fixed_value(kind)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1382)

<a id="function-function-mlc-minilang-parser-token-kind-name-function-token-kind-name-kind-id-mlc-minilang-parser-ml-1488996580"></a>
### _token_kind_name

```ml
function _token_kind_name(kind_id)
```

Converts token kind name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind_id` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1298)

<a id="function-function-mlc-minilang-parser-token-pos-read-inline-function-token-pos-read-buf-index-mlc-minilang-parser-ml-680922676"></a>
### _token_pos_read

```ml
inline function _token_pos_read(buf, index)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `buf` | `dynamic` | — |  |
| `index` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1354)

<a id="function-function-mlc-minilang-parser-token-pos-write-function-token-pos-write-buf-index-value-mlc-minilang-parser-ml-800373794"></a>
### _token_pos_write

```ml
function _token_pos_write(buf, index, value)
```

Converts token pos write.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `buf` | `dynamic` | — |  |
| `index` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1348)

<a id="function-function-mlc-minilang-parser-token-push-function-token-push-arena-tail-kind-value-pos-mlc-minilang-parser-ml-55978270"></a>
### _token_push

```ml
function _token_push(arena, tail, kind, value, pos)
```

Converts token push.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arena` | `dynamic` | — |  |
| `tail` | `dynamic` | — |  |
| `kind` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1415)

<a id="function-function-mlc-minilang-parser-token-text-store-function-token-text-store-arena-kind-value-mlc-minilang-parser-ml-1527974076"></a>
### _token_text_store

```ml
function _token_text_store(arena, kind, value)
```

Converts token text store.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arena` | `dynamic` | — |  |
| `kind` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1360)

<a id="function-function-mlc-minilang-parser-token-u32-read-inline-function-token-u32-read-buf-index-mlc-minilang-parser-ml-1385632836"></a>
### _token_u32_read

```ml
inline function _token_u32_read(buf, index)
```

Parse or represent inline in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `buf` | `dynamic` | — |  |
| `index` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1339)

<a id="function-function-mlc-minilang-parser-token-u32-write-function-token-u32-write-buf-index-value-mlc-minilang-parser-ml-1588777074"></a>
### _token_u32_write

```ml
function _token_u32_write(buf, index, value)
```

Converts token u32 write.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `buf` | `dynamic` | — |  |
| `index` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1329)

<a id="function-function-mlc-minilang-parser-tokenize-surface-function-tokenize-surface-code-modern-mlc-minilang-parser-ml-1201107296"></a>
### _tokenize_surface

```ml
function _tokenize_surface(code, modern)
```

Build positioned tokens for the selected Classic or Modern source grammar.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — |  |
| `modern` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1445)

<a id="global-global-mlc-minilang-parser-tokens-tokens-mlc-minilang-parser-ml-2015272622"></a>
### _tokens

```ml
_tokens
```

Track tokens compiler state.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1857)

<a id="function-function-mlc-minilang-parser-typed-array-element-code-function-typed-array-element-code-name-mlc-minilang-parser-ml-1428387169"></a>
### _typed_array_element_code

```ml
function _typed_array_element_code(name)
```

Encode the primitive element type in the typed array header.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2651)

<a id="global-global-mlc-minilang-parser-typed-array-syntax-seen-typed-array-syntax-seen-mlc-minilang-parser-ml-31856924"></a>
### _typed_array_syntax_seen

```ml
_typed_array_syntax_seen
```

Whether this compilation uses typed-array headers.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1894)

<a id="global-global-mlc-minilang-parser-typed-binding-declarations-seen-typed-binding-declarations-seen-mlc-minilang-parser-ml-835688296"></a>
### _typed_binding_declarations_seen

```ml
_typed_binding_declarations_seen
```

Whether this compilation has parsed a fixed variable declaration.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1891)

<a id="function-function-mlc-minilang-parser-unknownchar-function-unknownchar-code-pos-mlc-minilang-parser-ml-1408950211"></a>
### _unknownChar

```ml
function _unknownChar(code, pos)
```

Parse or represent unknown char in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — |  |
| `pos` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1068)

<a id="function-function-mlc-minilang-parser-apply-local-binding-contracts-function-apply-local-binding-contracts-fn-inherited-consume-declarations-false-mlc-minilang-parser-ml-1761458815"></a>
### apply_local_binding_contracts

```ml
function apply_local_binding_contracts(fn, inherited = [], consume_declarations = false)
```

Resolve lexical writes before codegen makes copies for inlining.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — |  |
| `inherited` | `dynamic` | <code>&#91;&#93;</code> |  |
| `consume_declarations` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6585)

<a id="function-function-mlc-minilang-parser-apply-module-binding-contracts-function-apply-module-binding-contracts-program-mlc-minilang-parser-ml-420962422"></a>
### apply_module_binding_contracts

```ml
function apply_module_binding_contracts(program)
```

Apply contracts to variables scoped to a module initializer block.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6628)

- [mlc.minilang_parser.ArrayLit](Type-mlc-minilang-parser-arraylit-656474808.md) — struct
- [mlc.minilang_parser.AsmExpr](Type-mlc-minilang-parser-asmexpr-44308314.md) — struct
- [mlc.minilang_parser.Assign](Type-mlc-minilang-parser-assign-1007761259.md) — struct
- [mlc.minilang_parser.Bin](Type-mlc-minilang-parser-bin-1998589439.md) — struct
<a id="function-function-mlc-minilang-parser-binding-type-key-function-binding-type-key-name-mlc-minilang-parser-ml-1828433865"></a>
### binding_type_key

```ml
function binding_type_key(name)
```

Normalize primitive spellings while preserving qualified type names.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6457)

- [mlc.minilang_parser.Bool](Type-mlc-minilang-parser-bool-603315534.md) — struct
- [mlc.minilang_parser.Break](Type-mlc-minilang-parser-break-1655790281.md) — struct
- [mlc.minilang_parser.Call](Type-mlc-minilang-parser-call-1897501670.md) — struct
- [mlc.minilang_parser.CallArguments](Type-mlc-minilang-parser-callarguments-1742386262.md) — struct
- [mlc.minilang_parser.Coalesce](Type-mlc-minilang-parser-coalesce-494772053.md) — struct
- [mlc.minilang_parser.CompileFrame](Type-mlc-minilang-parser-compileframe-374349488.md) — struct
- [mlc.minilang_parser.CompileValue](Type-mlc-minilang-parser-compilevalue-2038743176.md) — struct
- [mlc.minilang_parser.ConstDecl](Type-mlc-minilang-parser-constdecl-754746585.md) — struct
<a id="function-function-mlc-minilang-parser-constructor-access-function-constructor-access-method-mlc-minilang-parser-ml-883899099"></a>
### constructor_access

```ml
function constructor_access(method)
```

Visibility level required to select the constructor body.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `method` | `dynamic` | — | Lowered constructor method with its encoded visibility. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8030)

<a id="function-function-mlc-minilang-parser-constructor-signatures-function-constructor-signatures-st-mlc-minilang-parser-ml-18804333"></a>
### constructor_signatures

```ml
function constructor_signatures(st)
```

Preserve source signatures before codegen hoists methods and inserts this.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — | Class declaration whose constructor signatures are copied. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8019)

- [mlc.minilang_parser.Continue](Type-mlc-minilang-parser-continue-985699467.md) — struct
<a id="function-function-mlc-minilang-parser-declares-binding-type-function-declares-binding-type-st-mlc-minilang-parser-ml-319379957"></a>
### declares_binding_type

```ml
function declares_binding_type(st)
```

Distinguish fixed declarations from the original single-write contracts.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6496)

- [mlc.minilang_parser.Defer](Type-mlc-minilang-parser-defer-1019681826.md) — struct
- [mlc.minilang_parser.DeferredCapture](Type-mlc-minilang-parser-deferredcapture-1728292781.md) — struct
- [mlc.minilang_parser.DoWhile](Type-mlc-minilang-parser-dowhile-251897496.md) — struct
<a id="function-function-mlc-minilang-parser-enable-native-import-contracts-function-enable-native-import-contracts-mlc-minilang-parser-ml-1072900902"></a>
### enable_native_import_contracts

```ml
function enable_native_import_contracts()
```

Metadata imports replace parser visits, so retain their runtime contracts.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6619)

- [mlc.minilang_parser.EnumDef](Type-mlc-minilang-parser-enumdef-15919810.md) — struct
- [mlc.minilang_parser.ExprStmt](Type-mlc-minilang-parser-exprstmt-450737835.md) — struct
- [mlc.minilang_parser.ExternFunctionDef](Type-mlc-minilang-parser-externfunctiondef-1997863891.md) — struct
- [mlc.minilang_parser.ExternParam](Type-mlc-minilang-parser-externparam-1182507013.md) — struct
- [mlc.minilang_parser.For](Type-mlc-minilang-parser-for-1070243377.md) — struct
- [mlc.minilang_parser.ForEach](Type-mlc-minilang-parser-foreach-1349937804.md) — struct
<a id="function-function-mlc-minilang-parser-format-error-function-format-error-source-filename-pos-message-kind-mlc-minilang-parser-ml-307693077"></a>
### format_error

```ml
function format_error(source, filename, pos, message, kind)
```

Converts format error.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Source value to process. |
| `filename` | `dynamic` | — | Value supplied for `filename`. |
| `pos` | `dynamic` | — | Value supplied for `pos`. |
| `message` | `dynamic` | — | Value supplied for `message`. |
| `kind` | `dynamic` | — | Value supplied for `kind`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1826)

- [mlc.minilang_parser.FunctionDef](Type-mlc-minilang-parser-functiondef-216648509.md) — struct
- [mlc.minilang_parser.GlobalDecl](Type-mlc-minilang-parser-globaldecl-403376821.md) — struct
<a id="function-function-mlc-minilang-parser-guard-binding-write-function-guard-binding-write-st-contract-qualify-false-mlc-minilang-parser-ml-1182567172"></a>
### guard_binding_write

```ml
function guard_binding_write(st, contract, qualify = false)
```

Keep an established type contract on a write before its store.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — |  |
| `contract` | `dynamic` | — |  |
| `qualify` | `dynamic` | <code>false</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6471)

<a id="function-function-mlc-minilang-parser-has-modern-constructors-function-has-modern-constructors-mlc-minilang-parser-ml-1352751710"></a>
### has_modern_constructors

```ml
function has_modern_constructors()
```

Report constructor syntax requiring validation before optimization.

Returns whether Modern new syntax has been encountered by the parser.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9973)

<a id="function-function-mlc-minilang-parser-has-typed-arrays-function-has-typed-arrays-mlc-minilang-parser-ml-524225278"></a>
### has_typed_arrays

```ml
function has_typed_arrays()
```

Report whether generated stores must recognize typed array contracts.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2675)

<a id="function-function-mlc-minilang-parser-has-typed-binding-declarations-function-has-typed-binding-declarations-mlc-minilang-parser-ml-1142996226"></a>
### has_typed_binding_declarations

```ml
function has_typed_binding_declarations()
```

Avoid an extra AST walk for programs using only the original syntax.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L6614)

- [mlc.minilang_parser.If](Type-mlc-minilang-parser-if-362822741.md) — struct
- [mlc.minilang_parser.Import](Type-mlc-minilang-parser-import-1360417695.md) — struct
- [mlc.minilang_parser.Index](Type-mlc-minilang-parser-index-874095030.md) — struct
- [mlc.minilang_parser.InterfaceDef](Type-mlc-minilang-parser-interfacedef-539778880.md) — struct
<a id="function-function-mlc-minilang-parser-is-interface-method-function-is-interface-method-name-arity-mlc-minilang-parser-ml-1656279802"></a>
### is_interface_method

```ml
function is_interface_method(name, arity)
```

Check whether a late plugin can supply an interface method missing in the host.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Method name to look for. |
| `arity` | `dynamic` | — | Number of declared parameters the candidate method must accept. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7803)

- [mlc.minilang_parser.IsType](Type-mlc-minilang-parser-istype-489143510.md) — struct
- [mlc.minilang_parser.Lambda](Type-mlc-minilang-parser-lambda-1603308297.md) — struct
<a id="function-function-mlc-minilang-parser-language-interface-names-function-language-interface-names-mlc-minilang-parser-ml-1521223754"></a>
### language_interface_names

```ml
function language_interface_names()
```

Names retained for runtime interface type checks after declarations are lowered.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L7790)

- [mlc.minilang_parser.LazyIteratorState](Type-mlc-minilang-parser-lazyiteratorstate-395155783.md) — struct
- [mlc.minilang_parser.Member](Type-mlc-minilang-parser-member-2130365468.md) — struct
<a id="function-function-mlc-minilang-parser-named-constructors-function-named-constructors-st-mlc-minilang-parser-ml-1472659625"></a>
### named_constructors

```ml
function named_constructors(st)
```

Collect only constructors declared on this class, excluding inherited methods.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `st` | `dynamic` | — | Class declaration whose own constructors are collected. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8009)

- [mlc.minilang_parser.NamespaceDecl](Type-mlc-minilang-parser-namespacedecl-283089097.md) — struct
- [mlc.minilang_parser.NamespaceDef](Type-mlc-minilang-parser-namespacedef-1316150784.md) — struct
<a id="function-function-mlc-minilang-parser-newparseerror-function-newparseerror-message-pos-filename-mlc-minilang-parser-ml-282004966"></a>
### newParseError

```ml
function newParseError(message, pos, filename)
```

Creates new parse error.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `message` | `dynamic` | — | Value supplied for `message`. |
| `pos` | `dynamic` | — | Value supplied for `pos`. |
| `filename` | `dynamic` | — | Value supplied for `filename`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L995)

<a id="function-function-mlc-minilang-parser-newtoken-function-newtoken-kind-value-pos-mlc-minilang-parser-ml-1173034097"></a>
### newToken

```ml
function newToken(kind, value, pos)
```

Creates new token.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — | Value supplied for `kind`. |
| `value` | `dynamic` | — | Value to process. |
| `pos` | `dynamic` | — | Value supplied for `pos`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L987)

- [mlc.minilang_parser.Num](Type-mlc-minilang-parser-num-328799274.md) — struct
<a id="function-function-mlc-minilang-parser-operator-method-name-function-operator-method-name-op-symbol-arity-mlc-minilang-parser-ml-311626071"></a>
### operator_method_name

```ml
function operator_method_name(op_symbol, arity)
```

Maps one supported source operator and arity to its reserved static method.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `op_symbol` | `dynamic` | — |  |
| `arity` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2290)

- [mlc.minilang_parser.ParameterList](Type-mlc-minilang-parser-parameterlist-241020273.md) — struct
<a id="function-function-mlc-minilang-parser-parse-expression-function-parse-expression-source-filename-modern-false-mlc-minilang-parser-ml-92800041"></a>
### parse_expression

```ml
function parse_expression(source, filename, modern = false)
```

Returns parse expression.

Returns one expression AST node, or a ParseError for invalid or trailing tokens.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Source value to process. |
| `filename` | `dynamic` | — | Value supplied for `filename`. |
| `modern` | `dynamic` | <code>false</code> | Select Modern spelling when true; otherwise use Classic grammar. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5028)

<a id="function-function-mlc-minilang-parser-parse-modern-program-tokens-function-parse-modern-program-tokens-source-filename-tokens-collect-errors-false-max-errors-50-mlc-minilang-parser-ml-1110898046"></a>
### parse_modern_program_tokens

```ml
function parse_modern_program_tokens(source, filename, tokens, collect_errors = false, max_errors = 50)
```

Parse positioned Modern tokens into shared program statements with optional recovery.

Returns a statement array or first ParseError, or a ParseKeepResult in recovery mode.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Original source text corresponding to the supplied tokens. |
| `filename` | `dynamic` | — | Source filename attached to AST nodes and diagnostics. |
| `tokens` | `dynamic` | — | TokenArena from the Modern lexer, or its ParseError result. |
| `collect_errors` | `dynamic` | <code>false</code> | Recover after syntax errors and return a ParseKeepResult when true. |
| `max_errors` | `dynamic` | <code>50</code> | Diagnostic limit in recovery mode; invalid or non-positive values use 50. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L9930)

<a id="function-function-mlc-minilang-parser-parse-program-function-parse-program-source-filename-mlc-minilang-parser-ml-1849808790"></a>
### parse_program

```ml
function parse_program(source, filename)
```

Returns parse program.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Source value to process. |
| `filename` | `dynamic` | — | Value supplied for `filename`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8604)

<a id="function-function-mlc-minilang-parser-parse-program-keepgoing-function-parse-program-keepgoing-source-filename-max-errors-mlc-minilang-parser-ml-2140012046"></a>
### parse_program_keepgoing

```ml
function parse_program_keepgoing(source, filename, max_errors)
```

Returns parse program keepgoing.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Source value to process. |
| `filename` | `dynamic` | — | Value supplied for `filename`. |
| `max_errors` | `dynamic` | — | Value supplied for `max_errors`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8640)

<a id="function-function-mlc-minilang-parser-parse-program-tokens-function-parse-program-tokens-source-filename-toks-mlc-minilang-parser-ml-957410717"></a>
### parse_program_tokens

```ml
function parse_program_tokens(source, filename, toks)
```

Parse caller-supplied tokens, used by the persistent lexer cache.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Original source text. |
| `filename` | `dynamic` | — | Source filename for diagnostics. |
| `toks` | `dynamic` | — | Token arena supplied by the lexer cache. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8613)

- [mlc.minilang_parser.ParseError](Type-mlc-minilang-parser-parseerror-782081393.md) — struct
- [mlc.minilang_parser.ParseKeepResult](Type-mlc-minilang-parser-parsekeepresult-1025636913.md) — struct
- [mlc.minilang_parser.ParserChunkTail](Type-mlc-minilang-parser-parserchunktail-1446198500.md) — struct
- [mlc.minilang_parser.ParserChunkVoidSentinel](Type-mlc-minilang-parser-parserchunkvoidsentinel-1142311564.md) — struct
<a id="function-function-mlc-minilang-parser-prepare-language-features-function-prepare-language-features-program-import-aliases-void-mlc-minilang-parser-ml-2023055255"></a>
### prepare_language_features

```ml
function prepare_language_features(program, import_aliases = void)
```

Parse or represent prepare language features in the MiniLang front end.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Value supplied for `program`. |
| `import_aliases` | `dynamic` | <code>void</code> | Alias entries mapping import prefixes to their real targets. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8552)

<a id="function-function-mlc-minilang-parser-preprocess-compile-directives-function-preprocess-compile-directives-code-filename-modern-false-mlc-minilang-parser-ml-110797123"></a>
### preprocess_compile_directives

```ml
function preprocess_compile_directives(code, filename, modern = false)
```

Evaluate line-oriented directives and retain every original byte offset.

Returns source with directives and inactive lines blanked to preserve offsets, or a ParseError.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — | Source code to process. |
| `filename` | `dynamic` | — | Value supplied for `filename`. |
| `modern` | `dynamic` | <code>false</code> | Select Modern directive expression and option syntax when true. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5506)

- [mlc.minilang_parser.Print](Type-mlc-minilang-parser-print-631789685.md) — struct
<a id="function-function-mlc-minilang-parser-resolve-constructor-function-resolve-constructor-methods-call-access-context-void-mlc-minilang-parser-ml-394862574"></a>
### resolve_constructor

```ml
function resolve_constructor(methods, call, access, context = void)
```

Match arguments without evaluating them. A void target with no diagnostic requests the fixed-arity runtime dispatcher for dynamic arguments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `methods` | `dynamic` | — | Candidate constructor signatures. |
| `call` | `dynamic` | — | Constructor call AST with positional and named arguments. |
| `access` | `dynamic` | — | Maximum visibility level available to the caller. |
| `context` | `dynamic` | <code>void</code> | Optional class context used to resolve the types of member arguments. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L8072)

- [mlc.minilang_parser.Return](Type-mlc-minilang-parser-return-1467374892.md) — struct
- [mlc.minilang_parser.SafeMember](Type-mlc-minilang-parser-safemember-1978010909.md) — struct
<a id="function-function-mlc-minilang-parser-set-compile-defines-function-set-compile-defines-specs-mlc-minilang-parser-ml-651058748"></a>
### set_compile_defines

```ml
function set_compile_defines(specs)
```

Install command-line/project values. Later -D occurrences override earlier ones.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `specs` | `dynamic` | — | Value supplied for `specs`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5331)

<a id="function-function-mlc-minilang-parser-set-compile-target-function-set-compile-target-target-mlc-minilang-parser-ml-1786509371"></a>
### set_compile_target

```ml
function set_compile_target(target)
```

Select immutable values for subsequent source parses.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `target` | `dynamic` | — | Value supplied for `target`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L5131)

- [mlc.minilang_parser.SetIndex](Type-mlc-minilang-parser-setindex-553174214.md) — struct
- [mlc.minilang_parser.SetMember](Type-mlc-minilang-parser-setmember-1055617036.md) — struct
- [mlc.minilang_parser.Str](Type-mlc-minilang-parser-str-1070175973.md) — struct
- [mlc.minilang_parser.StructDef](Type-mlc-minilang-parser-structdef-1454499606.md) — struct
- [mlc.minilang_parser.Switch](Type-mlc-minilang-parser-switch-1024024746.md) — struct
- [mlc.minilang_parser.SwitchCase](Type-mlc-minilang-parser-switchcase-1317797750.md) — struct
- [mlc.minilang_parser.SynchronizedBlock](Type-mlc-minilang-parser-synchronizedblock-142144157.md) — struct
- [mlc.minilang_parser.SynchronizedDecl](Type-mlc-minilang-parser-synchronizeddecl-462840584.md) — struct
<a id="constant-constant-mlc-minilang-parser-tk-comma-const-tk-comma-12-mlc-minilang-parser-ml-499748098"></a>
### TK_COMMA

```ml
const TK_COMMA = 12
```

Track tk comma.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1095)

<a id="constant-constant-mlc-minilang-parser-tk-dot-const-tk-dot-7-mlc-minilang-parser-ml-490268796"></a>
### TK_DOT

```ml
const TK_DOT = 7
```

Track tk dot.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1085)

<a id="constant-constant-mlc-minilang-parser-tk-eof-const-tk-eof-14-mlc-minilang-parser-ml-605410542"></a>
### TK_EOF

```ml
const TK_EOF = 14
```

Track tk eof.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1099)

<a id="constant-constant-mlc-minilang-parser-tk-ident-const-tk-ident-5-mlc-minilang-parser-ml-1806349288"></a>
### TK_IDENT

```ml
const TK_IDENT = 5
```

Track tk ident.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1081)

<a id="constant-constant-mlc-minilang-parser-tk-kw-const-tk-kw-4-mlc-minilang-parser-ml-628864999"></a>
### TK_KW

```ml
const TK_KW = 4
```

Track tk kw.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1079)

<a id="constant-constant-mlc-minilang-parser-tk-lbrack-const-tk-lbrack-10-mlc-minilang-parser-ml-1186816136"></a>
### TK_LBRACK

```ml
const TK_LBRACK = 10
```

Track tk lbrack.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1091)

<a id="constant-constant-mlc-minilang-parser-tk-lparen-const-tk-lparen-8-mlc-minilang-parser-ml-1975969363"></a>
### TK_LPAREN

```ml
const TK_LPAREN = 8
```

Track tk lparen.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1087)

<a id="constant-constant-mlc-minilang-parser-tk-nl-const-tk-nl-1-mlc-minilang-parser-ml-1302957582"></a>
### TK_NL

```ml
const TK_NL = 1
```

Compact discriminants stored in the token arena's byte kind column.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1073)

<a id="constant-constant-mlc-minilang-parser-tk-number-const-tk-number-2-mlc-minilang-parser-ml-1801718313"></a>
### TK_NUMBER

```ml
const TK_NUMBER = 2
```

Track tk number.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1075)

<a id="constant-constant-mlc-minilang-parser-tk-op-const-tk-op-6-mlc-minilang-parser-ml-381245417"></a>
### TK_OP

```ml
const TK_OP = 6
```

Track tk op.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1083)

<a id="constant-constant-mlc-minilang-parser-tk-rbrack-const-tk-rbrack-11-mlc-minilang-parser-ml-2101395197"></a>
### TK_RBRACK

```ml
const TK_RBRACK = 11
```

Track tk rbrack.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1093)

<a id="constant-constant-mlc-minilang-parser-tk-rparen-const-tk-rparen-9-mlc-minilang-parser-ml-1884949334"></a>
### TK_RPAREN

```ml
const TK_RPAREN = 9
```

Track tk rparen.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1089)

<a id="constant-constant-mlc-minilang-parser-tk-semi-const-tk-semi-13-mlc-minilang-parser-ml-1445543147"></a>
### TK_SEMI

```ml
const TK_SEMI = 13
```

Track tk semi.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1097)

<a id="constant-constant-mlc-minilang-parser-tk-string-const-tk-string-3-mlc-minilang-parser-ml-1919192320"></a>
### TK_STRING

```ml
const TK_STRING = 3
```

Track tk string.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1077)

- [mlc.minilang_parser.Token](Type-mlc-minilang-parser-token-1078023415.md) — struct
<a id="function-function-mlc-minilang-parser-token-cache-export-function-token-cache-export-tokens-mlc-minilang-parser-ml-586210556"></a>
### token_cache_export

```ml
function token_cache_export(tokens)
```

Export packed lexer columns without retaining spare arena capacity.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `tokens` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1761)

<a id="function-function-mlc-minilang-parser-token-cache-import-function-token-cache-import-record-mlc-minilang-parser-ml-1828139495"></a>
### token_cache_import

```ml
function token_cache_import(record)
```

Rebuild a bounded, data-only lexer arena from a validated cache record.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `record` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1770)

- [mlc.minilang_parser.TokenArena](Type-mlc-minilang-parser-tokenarena-1905929590.md) — struct
<a id="function-function-mlc-minilang-parser-tokenize-function-tokenize-code-mlc-minilang-parser-ml-697094663"></a>
### tokenize

```ml
function tokenize(code)
```

Converts tokenize.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — | Source code to process. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1431)

<a id="function-function-mlc-minilang-parser-tokenize-modern-function-tokenize-modern-code-mlc-minilang-parser-ml-1596435561"></a>
### tokenize_modern

```ml
function tokenize_modern(code)
```

Tokenize modern spelling directly, preserving every original source offset.

Returns a TokenArena, or a ParseError describing a lexical failure.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `code` | `dynamic` | — | Modern source text to scan. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L1439)

<a id="function-function-mlc-minilang-parser-typed-array-code-function-typed-array-code-name-mlc-minilang-parser-ml-808062801"></a>
### typed_array_code

```ml
function typed_array_code(name)
```

Return the array contract byte, including the optional-element bit.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L2662)

- [mlc.minilang_parser.TypeGuard](Type-mlc-minilang-parser-typeguard-538254235.md) — struct
- [mlc.minilang_parser.Unary](Type-mlc-minilang-parser-unary-1983916477.md) — struct
- [mlc.minilang_parser.Var](Type-mlc-minilang-parser-var-95406095.md) — struct
- [mlc.minilang_parser.VoidLit](Type-mlc-minilang-parser-voidlit-556229069.md) — struct
- [mlc.minilang_parser.While](Type-mlc-minilang-parser-while-1382365767.md) — struct
- [mlc.minilang_parser.Yield](Type-mlc-minilang-parser-yield-794322735.md) — struct
