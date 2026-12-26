# `mlc/native_semantics.ml`

[Home](README.md) · [Files](Files.md)

Ordinary managed bridges for shared module fields, methods and type identities.

Package: [`mlc.native_semantics`](Package-mlc-native-semantics-1728380144.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/constants.ml` as `c` → [mlc/constants.ml](File-mlc-constants-ml-1024884042.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/minilang_parser.ml` as `ml` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/sort.ml` as `sorting` → `std/sort.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-native-semantics-add-function-add-keys-key-mlc-native-semantics-ml-1454271433"></a>
### _add

```ml
function _add(keys, key)
```

Insert a semantic key into the one-element fastmap container.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `keys` | `dynamic` | — | Container holding the key set. |
| `key` | `dynamic` | — | Semantic key to add. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L152)

<a id="function-function-mlc-native-semantics-arity-function-arity-text-mlc-native-semantics-ml-323774585"></a>
### _arity

```ml
function _arity(text)
```

Parse a decimal arity suffix, rejecting empty, non-digit, oversized, or non-canonical text.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Digits to convert into an argument count. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L72)

<a id="function-function-mlc-native-semantics-declarations-function-declarations-body-prefix-inherited-file-packages-keys-mlc-native-semantics-ml-502785560"></a>
### _declarations

```ml
function _declarations(body, prefix, inherited_file, packages, keys)
```

Collect replacement-compatible keys from every declaration in the type graph.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `body` | `dynamic` | — | Declaration nodes to walk. |
| `prefix` | `dynamic` | — | Namespace prefix inherited from enclosing scopes. |
| `inherited_file` | `dynamic` | — | Filename inherited across file switches. |
| `packages` | `dynamic` | — | Container mapping filenames to package prefixes. |
| `keys` | `dynamic` | — | Container collecting the discovered semantic keys. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L162)

<a id="function-function-mlc-native-semantics-identifier-function-identifier-name-qualified-mlc-native-semantics-ml-1693018541"></a>
### _identifier

```ml
function _identifier(name, qualified)
```

Validate an identifier, optionally allowing dot-separated qualified segments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Candidate identifier text. |
| `qualified` | `dynamic` | — | Whether dots may separate identifier segments. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L53)

<a id="function-function-mlc-native-semantics-key-less-function-key-less-left-right-mlc-native-semantics-ml-2022460707"></a>
### _key_less

```ml
function _key_less(left, right)
```

Semantic keys are ASCII; compare their bytes consistently across compilers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — | First key to compare. |
| `right` | `dynamic` | — | Second key to compare. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L309)

<a id="function-function-mlc-native-semantics-member-name-function-member-name-name-mlc-native-semantics-ml-1889230801"></a>
### _member_name

```ml
function _member_name(name)
```

Accept plain identifiers and __ml_hidden qualified member spellings.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Candidate member name. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L86)

<a id="function-function-mlc-native-semantics-overload-internal-function-overload-internal-name-mlc-native-semantics-ml-1796724985"></a>
### _overload_internal

```ml
function _overload_internal(name)
```

Keep compiler-generated overload slots out of the native module ABI.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Lowered method name to check for an internal overload slot. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L95)

<a id="function-function-mlc-native-semantics-type-name-function-type-name-state-kind-local-id-mlc-native-semantics-ml-1468442"></a>
### _type_name

```ml
function _type_name(state, kind, local_id)
```

Find the qualified name of a struct or enum by its local compiler id.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state holding the type id tables. |
| `kind` | `dynamic` | — | Type kind selecting the struct or enum table. |
| `local_id` | `dynamic` | — | Local numeric type id to resolve. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L413)

<a id="function-function-mlc-native-semantics-uses-function-uses-node-keys-mlc-native-semantics-ml-1318646986"></a>
### _uses

```ml
function _uses(node, keys)
```

Walk expressions and defaults without depending on compiler-internal fields.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `node` | `dynamic` | — | AST node whose subexpressions should be scanned. |
| `keys` | `dynamic` | — | Container collecting the semantic keys used by the node. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L235)

<a id="function-function-mlc-native-semantics-active-function-active-state-type-slot-only-false-mlc-native-semantics-ml-1146202675"></a>
### active

```ml
function active(state, type_slot_only = false)
```

Bridges themselves use the complete local type plan and must not recurse.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state inspected for module mode and the current function. |
| `type_slot_only` | `dynamic` | <code>false</code> | Restrict activation to type-slot emission without bridge recursion. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L38)

<a id="function-function-mlc-native-semantics-binary-builtin-function-binary-builtin-operation-mlc-native-semantics-ml-965539567"></a>
### binary_builtin

```ml
function binary_builtin(operation)
```

Validate data-only metadata before generating a helper declaration.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `operation` | `dynamic` | — | Binary operation name to map onto a builtin. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L101)

<a id="function-function-mlc-native-semantics-describe-key-function-describe-key-key-mlc-native-semantics-ml-853091485"></a>
### describe_key

```ml
function describe_key(key)
```

Split a semantic key into kind, member, and arity, or return error 1662.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `key` | `dynamic` | — | Semantic key such as get:field or call:2. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L111)

<a id="function-function-mlc-native-semantics-emit-enum-function-emit-enum-state-qname-local-id-variant-mlc-native-semantics-ml-750233655"></a>
### emit_enum

```ml
function emit_enum(state, qname, local_id, variant)
```

Emit an enum value tag, combining the shared type slot with the variant payload when available.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the enum encoding. |
| `qname` | `dynamic` | — | Qualified enum name for the type slot. |
| `local_id` | `dynamic` | — | Local numeric enum id. |
| `variant` | `dynamic` | — | Enum variant payload encoded into the tag. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L502)

<a id="function-function-mlc-native-semantics-encoded-key-function-encoded-key-key-mlc-native-semantics-ml-193156305"></a>
### encoded_key

```ml
function encoded_key(key)
```

Use the same portable UTF-8 symbol spelling as the Python compiler.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `key` | `dynamic` | — | Symbol key to encode as lowercase hexadecimal. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L19)

<a id="function-function-mlc-native-semantics-function-name-function-function-name-key-mlc-native-semantics-ml-1893593553"></a>
### function_name

```ml
function function_name(key)
```

Build the generated bridge function name for one semantic key.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `key` | `dynamic` | — | Semantic key behind the bridge. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L31)

<a id="constant-constant-mlc-native-semantics-prefix-const-prefix-ml-native-semantic-mlc-native-semantics-ml-1391361602"></a>
### PREFIX

```ml
const PREFIX = "__ml_native_semantic_"
```

Name prefix shared by all generated semantic bridge functions.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L13)

<a id="function-function-mlc-native-semantics-prepare-function-prepare-program-requested-keys-mlc-native-semantics-ml-101771876"></a>
### prepare

```ml
function prepare(program, requested_keys = [])
```

Append helpers after language lowering; catalog is [[key, functionName], ...].

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Lowered program to extend with bridge functions. |
| `requested_keys` | `dynamic` | <code>&#91;&#93;</code> | Explicit keys to generate in addition to the discovered ones. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L326)

<a id="function-function-mlc-native-semantics-request-function-request-state-key-mlc-native-semantics-ml-2085558634"></a>
### request

```ml
function request(state, key)
```

Register a semantic key for bridge generation and return its function label.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the request map. |
| `key` | `dynamic` | — | Semantic key to register. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L140)

<a id="constant-constant-mlc-native-semantics-source-name-const-source-name-ml-native-semantics-mlc-native-semantics-ml-1159762222"></a>
### SOURCE_NAME

```ml
const SOURCE_NAME = "__ml_native_semantics__"
```

Synthetic source filename attributed to generated bridge AST nodes.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L15)

<a id="function-function-mlc-native-semantics-type-cmp-function-type-cmp-state-register-kind-local-id-qname-width-32-mlc-native-semantics-ml-1040599590"></a>
### type_cmp

```ml
function type_cmp(state, register, kind, local_id, qname = "", width = 32)
```

Compare a register against a type id, routing through the shared slot when one exists.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the compare instructions. |
| `register` | `dynamic` | — | Register holding the runtime type id. |
| `kind` | `dynamic` | — | Type kind of the compared id. |
| `local_id` | `dynamic` | — | Expected local type id. |
| `qname` | `dynamic` | <code>&#34;&#34;</code> | Qualified type name passed to the slot lookup. |
| `width` | `dynamic` | <code>32</code> | Compare width in bits, either 32 or 64. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L449)

<a id="function-function-mlc-native-semantics-type-slot-function-type-slot-state-kind-local-id-qname-mlc-native-semantics-ml-297579359"></a>
### type_slot

```ml
function type_slot(state, kind, local_id, qname = "")
```

The binder writes the host ID directly into this module-owned uint64 slot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the data slot. |
| `kind` | `dynamic` | — | Type kind whose slot is emitted. |
| `local_id` | `dynamic` | — | Local numeric type id stored in the slot. |
| `qname` | `dynamic` | <code>&#34;&#34;</code> | Qualified type name; resolved from state when empty. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L428)

<a id="function-function-mlc-native-semantics-type-store-function-type-store-state-base-offset-kind-local-id-qname-mlc-native-semantics-ml-2023068911"></a>
### type_store

```ml
function type_store(state, base, offset, kind, local_id, qname = "")
```

Store a type id at a memory operand, using the shared slot when one exists.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the store instructions. |
| `base` | `dynamic` | — | Base register of the destination operand. |
| `offset` | `dynamic` | — | Byte offset of the destination field. |
| `kind` | `dynamic` | — | Type kind of the stored id. |
| `local_id` | `dynamic` | — | Local numeric type id to store. |
| `qname` | `dynamic` | <code>&#34;&#34;</code> | Qualified type name passed to the slot lookup. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_semantics.ml#L481)
