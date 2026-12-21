# `mlc/native_link.ml`

[Home](README.md) · [Files](Files.md)

Package: [`mlc.native_link`](Package-mlc-native-link-1427356535.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_core.ml` as `core` → [mlc/codegen/codegen_core.ml](File-mlc-codegen-codegen-core-ml-528695596.md)
- `mlc/codegen/codegen_expr.ml` as `native_link_expr` → [mlc/codegen/codegen_expr.ml](File-mlc-codegen-codegen-expr-ml-59843844.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/shared_runtime.ml` as `native_shared` → [mlc/shared_runtime.ml](File-mlc-shared-runtime-ml-786874011.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/sort.ml` as `native_link_sort` → `std/sort.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-native-link-binding-slot-function-binding-slot-state-fn-mlc-native-link-ml-63795903"></a>
### binding_slot

```ml
function binding_slot(state, fn)
```

Return the 8-byte pointer slot that caches the resolved address of one native function binding, creating it on first use.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state holding the binding cache and the data section. |
| `fn` | `dynamic` | — | Native function AST whose `_ml_native_key` and `_ml_native_owner` identify the binding. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L64)

<a id="function-function-mlc-native-link-emit-function-function-emit-function-state-fn-code-name-mlc-native-link-ml-723048238"></a>
### emit_function

```ml
function emit_function(state, fn, code_name)
```

Emit one 16-byte-aligned indirect jump through the function's binding slot, forming its trampoline.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the trampoline instructions. |
| `fn` | `dynamic` | — | Native function AST used to look up the binding slot. |
| `code_name` | `dynamic` | — | Emitted symbol name used for the `fn_user_` mark. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L91)

<a id="function-function-mlc-native-link-emit-startup-function-emit-startup-state-mlc-native-link-ml-2071523831"></a>
### emit_startup

```ml
function emit_startup(state)
```

Emit the startup sequence that resolves every native import, fills the binding slots and attaches each host library.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state holding sorted bindings, descriptor labels and the asm buffer. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L104)

<a id="function-function-mlc-native-link-finalize-function-finalize-state-mlc-native-link-ml-587883311"></a>
### finalize

```ml
function finalize(state)
```

Emit the host symbol table listing managed functions plus loaded module identities, then the shared host helpers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state holding user functions, imported libraries and the emitted assembly. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L153)

<a id="constant-constant-mlc-native-link-host-table-const-host-table-ml-native-host-symbols-mlc-native-link-ml-459210103"></a>
### HOST_TABLE

```ml
const HOST_TABLE = "ml_native_host_symbols"
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L13)

<a id="function-function-mlc-native-link-plan-function-plan-state-mlc-native-link-ml-1142314827"></a>
### plan

```ml
function plan(state)
```

Reserve binding slots for every user function so emission can reference them without new allocations.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state whose user functions are scanned for native keys. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L80)

<a id="function-function-mlc-native-link-prepare-function-prepare-state-imports-canonical-file-map-mlc-native-link-ml-380539075"></a>
### prepare

```ml
function prepare(state, imports, canonical_file_map)
```

Initialize the per-compilation native import tables, merge the canonical file map into the module config and reserve one descriptor label per imported symbol.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the native import tables and data-section labels. |
| `imports` | `dynamic` | — | Parsed native import declarations from the frontend. |
| `canonical_file_map` | `dynamic` | — | Existing canonical file map merged into the module config. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_link.ml#L19)
