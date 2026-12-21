# `mlc/native_module_ast.ml`

[Home](README.md) · [Files](Files.md)

Portable data-only raw AST records for MiniLang module metadata.

Package: [`mlc.native_module_ast`](Package-mlc-native-module-ast-845035420.md)

Reachable from entry: **yes**

## Imports

- `mlc/cache_codec.ml` as `codec` → [mlc/cache_codec.ml](File-mlc-cache-codec-ml-1019638308.md)
- `mlc/minilang_parser.ml` as `parser` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/native_module.ml` as `native_module_wire` → [mlc/native_module.ml](File-mlc-native-module-ml-1030913497.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)

## Declarations

<a id="function-function-mlc-native-module-ast-check-fields-function-check-fields-state-fields-names-mlc-native-module-ast-ml-1777354324"></a>
### _check_fields

```ml
function _check_fields(state, fields, names)
```

Check the exact ordered schema before allocating a parser node.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal recording the first schema violation. |
| `fields` | `dynamic` | — | Ordered `[name, value]` pairs decoded from the record. |
| `names` | `dynamic` | — | Expected field names in exact order. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L141)

<a id="function-function-mlc-native-module-ast-enter-function-enter-state-depth-mlc-native-module-ast-ml-487104168"></a>
### _enter

```ml
function _enter(state, depth)
```

Charge the same nesting and node budgets used by the primitive reader.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal carrying the remaining node budget. |
| `depth` | `dynamic` | — | Current nesting depth checked against MAX_DEPTH. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L39)

<a id="function-function-mlc-native-module-ast-fail-function-fail-state-message-mlc-native-module-ast-ml-325602100"></a>
### _fail

```ml
function _fail(state, message)
```

Set the first useful diagnostic without throwing during recursive work.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal whose first failure is recorded. |
| `message` | `dynamic` | — | Diagnostic text stored when the traversal is still valid. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L30)

<a id="function-function-mlc-native-module-ast-pack-float-function-pack-float-value-mlc-native-module-ast-ml-1995775865"></a>
### _pack_float

```ml
function _pack_float(value)
```

Copy a checked float into a portable little-endian payload on x64.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Float whose IEEE bits are preserved. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L49)

<a id="function-function-mlc-native-module-ast-project-function-project-state-value-depth-ast-context-allow-float-false-zero-is-void-false-mlc-native-module-ast-ml-499764663"></a>
### _project

```ml
function _project(state, value, depth, ast_context, allow_float = false, zero_is_void = false)
```

Project a field without mistaking negative scalar values for arena handles.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal carrying the node budget and first diagnostic. |
| `value` | `dynamic` | — | Field value to project. |
| `depth` | `dynamic` | — | Current nesting depth for the budget check. |
| `ast_context` | `dynamic` | — | Whether child values may contain parser AST nodes. |
| `allow_float` | `dynamic` | <code>false</code> | Whether float leaves are encoded as tagged records. |
| `zero_is_void` | `dynamic` | <code>false</code> | Whether integer zero encodes as an absent child. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L71)

<a id="function-function-mlc-native-module-ast-project-node-function-project-node-state-node-kind-depth-mlc-native-module-ast-ml-126450752"></a>
### _project_node

```ml
function _project_node(state, node, kind, depth)
```

Explicit field projection, including arena-backed leaf and binary nodes.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal carrying the node budget and first diagnostic. |
| `node` | `dynamic` | — | Parser AST node to project. |
| `kind` | `dynamic` | — | Node kind dispatched by the generated allowlist. |
| `depth` | `dynamic` | — | Current nesting depth for the budget check. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L196)

<a id="function-function-mlc-native-module-ast-restore-function-restore-state-value-depth-ast-context-allow-float-false-mlc-native-module-ast-ml-1586968201"></a>
### _restore

```ml
function _restore(state, value, depth, ast_context, allow_float = false)
```

Reconstruct only explicit tagged records and known parser constructors.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal carrying the node budget and first diagnostic. |
| `value` | `dynamic` | — | Tagged record or plain scalar to restore. |
| `depth` | `dynamic` | — | Current nesting depth for the budget check. |
| `ast_context` | `dynamic` | — | Whether node records may be reconstructed. |
| `allow_float` | `dynamic` | <code>false</code> | Whether float records are accepted. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L101)

<a id="function-function-mlc-native-module-ast-restore-node-function-restore-node-state-kind-fields-depth-mlc-native-module-ast-ml-835049169"></a>
### _restore_node

```ml
function _restore_node(state, kind, fields, depth)
```

Decode only the generated allowlist; analysis state is reset locally.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Traversal carrying the node budget and first diagnostic. |
| `kind` | `dynamic` | — | Node kind selected from the generated allowlist. |
| `fields` | `dynamic` | — | Ordered field pairs validated by `_check_fields`. |
| `depth` | `dynamic` | — | Current nesting depth for the budget check. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L895)

<a id="function-function-mlc-native-module-ast-unpack-float-function-unpack-float-raw-mlc-native-module-ast-ml-2118653984"></a>
### _unpack_float

```ml
function _unpack_float(raw)
```

Copy eight validated bytes into an ordinary managed float carrier.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — | Exactly eight bytes produced by `_pack_float`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L58)

<a id="function-function-mlc-native-module-ast-decode-function-decode-raw-mlc-native-module-ast-ml-267326576"></a>
### decode

```ml
function decode(raw)
```

Decode a whole wire payload; truncation and trailing bytes are rejected.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — | Wire payload produced by `encode`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L184)

<a id="function-function-mlc-native-module-ast-encode-function-encode-program-mlc-native-module-ast-ml-1062327014"></a>
### encode

```ml
function encode(program)
```

Encode a complete raw AST using the shared bounded primitive wire codec.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Parser AST to encode end to end. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L174)

- [mlc.native_module_ast.Float64Bits](Type-mlc-native-module-ast-float64bits-712824558.md) — struct
<a id="constant-constant-mlc-native-module-ast-max-bytes-const-max-bytes-67108864-mlc-native-module-ast-ml-480915035"></a>
### MAX_BYTES

```ml
const MAX_BYTES = 67108864
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L11)

<a id="constant-constant-mlc-native-module-ast-max-depth-const-max-depth-128-mlc-native-module-ast-ml-174829448"></a>
### MAX_DEPTH

```ml
const MAX_DEPTH = 128
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L12)

<a id="constant-constant-mlc-native-module-ast-max-nodes-const-max-nodes-2000000-mlc-native-module-ast-ml-1355189941"></a>
### MAX_NODES

```ml
const MAX_NODES = 2000000
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L13)

<a id="function-function-mlc-native-module-ast-project-function-project-program-mlc-native-module-ast-ml-1634996396"></a>
### project

```ml
function project(program)
```

Return data records without evaluating source or loading a native image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Parser AST to project into raw records. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L156)

<a id="function-function-mlc-native-module-ast-restore-function-restore-projected-mlc-native-module-ast-ml-532780086"></a>
### restore

```ml
function restore(projected)
```

Validate data records and restore an independent, ordinary parser AST.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `projected` | `dynamic` | — | Raw record tree produced by `project`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L165)

<a id="constant-constant-mlc-native-module-ast-schema-version-const-schema-version-1-mlc-native-module-ast-ml-940242016"></a>
### SCHEMA_VERSION

```ml
const SCHEMA_VERSION = 1
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_ast.ml#L10)

- [mlc.native_module_ast.Traversal](Type-mlc-native-module-ast-traversal-1470089916.md) — struct
