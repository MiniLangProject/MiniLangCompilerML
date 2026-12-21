# `mlc/native_module_metadata.ml`

[Home](README.md) · [Files](Files.md)

Canonical, data-only native import interfaces and compatibility identities.

Package: [`mlc.native_module_metadata`](Package-mlc-native-module-metadata-488215013.md)

Reachable from entry: **yes**

## Imports

- `mlc/library_types.ml` as `native_library_types` → [mlc/library_types.ml](File-mlc-library-types-ml-334292422.md)
- `mlc/minilang_parser.ml` as `parser` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/native_module.ml` as `native_module_wire` → [mlc/native_module.ml](File-mlc-native-module-ml-1030913497.md)
- `mlc/native_module_ast.ml` as `native_module_ast` → [mlc/native_module_ast.ml](File-mlc-native-module-ast-ml-233481180.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/checksum/crc32.ml` as `crc32` → `std/checksum/crc32.ml` — external dependency
- `std/checksum/crc32c.ml` as `crc32c` → `std/checksum/crc32c.ml` — external dependency
- `std/sort.ml` as `native_sort` → `std/sort.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-native-module-metadata-canonical-function-canonical-value-filename-mlc-native-module-metadata-ml-2078517958"></a>
### _canonical

```ml
function _canonical(value, filename)
```

Operate on portable AST data, so compact arena nodes remain untouched.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Portable AST value to canonicalize. |
| `filename` | `dynamic` | — | Synthetic filename written into _filename fields. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L70)

<a id="function-function-mlc-native-module-metadata-declared-names-function-declared-names-value-prefix-known-mlc-native-module-metadata-ml-459663804"></a>
### _declared_names

```ml
function _declared_names(value, prefix, known)
```

Record every name declared by namespace and type declarations into the known map.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Declaration array to walk. |
| `prefix` | `dynamic` | — | Current namespace prefix. |
| `known` | `dynamic` | — | One-element container holding the fastmap of known names. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L312)

<a id="function-function-mlc-native-module-metadata-entry-less-function-entry-less-left-right-mlc-native-module-metadata-ml-987104271"></a>
### _entry_less

```ml
function _entry_less(left, right)
```

Order table entries by comparing only their key fields.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — | First entry whose key drives the comparison. |
| `right` | `dynamic` | — | Second entry whose key drives the comparison. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L269)

<a id="function-function-mlc-native-module-metadata-error-function-error-message-mlc-native-module-metadata-ml-1335202395"></a>
### _error

```ml
function _error(message)
```

Build error 1661 carrying the given validation message.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `message` | `dynamic` | — | Text stored in the returned error value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L16)

<a id="function-function-mlc-native-module-metadata-global-placeholder-function-global-placeholder-value-filename-mlc-native-module-metadata-ml-186861370"></a>
### _global_placeholder

```ml
function _global_placeholder(value, filename)
```

Preserve fixed binding declarations without retaining their initializer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Declaration expression that may carry a fixed-binding guard. |
| `filename` | `dynamic` | — | Synthetic filename for the placeholder node. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L115)

<a id="function-function-mlc-native-module-metadata-hex32-function-hex32-value-mlc-native-module-metadata-ml-2141622025"></a>
### _hex32

```ml
function _hex32(value)
```

Format a value as eight lowercase hexadecimal digits.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Integer to render in base 16. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L28)

<a id="function-function-mlc-native-module-metadata-interface-function-interface-value-filename-declarations-true-mlc-native-module-metadata-ml-315513282"></a>
### _interface

```ml
function _interface(value, filename, declarations = true)
```

Keep callable contracts/defaults and declarations, never user function bodies.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Portable AST value to strip down to its interface. |
| `filename` | `dynamic` | — | Synthetic filename used for placeholder nodes. |
| `declarations` | `dynamic` | <code>true</code> | Whether declaration initializers become placeholders. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L138)

<a id="function-function-mlc-native-module-metadata-projected-field-function-projected-field-node-name-fallback-mlc-native-module-metadata-ml-1912233943"></a>
### _projected_field

```ml
function _projected_field(node, name, fallback)
```

Read one named field from a projected node, falling back when it is absent.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `node` | `dynamic` | — | Projected AST node to inspect. |
| `name` | `dynamic` | — | Field key to look for. |
| `fallback` | `dynamic` | — | Value returned when the field is missing. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L300)

<a id="function-function-mlc-native-module-metadata-source-contracts-function-source-contracts-value-in-interface-false-mlc-native-module-metadata-ml-1071682604"></a>
### _source_contracts

```ml
function _source_contracts(value, in_interface = false)
```

Match Python's parse-time contracts on an independent portable AST copy. The real native parser applies these later, during language lowering.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Portable AST value to contract-check. |
| `in_interface` | `dynamic` | <code>false</code> | True while traversing an interface body without implementations. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L183)

<a id="function-function-mlc-native-module-metadata-string-less-function-string-less-left-right-mlc-native-module-metadata-ml-1592994165"></a>
### _string_less

```ml
function _string_less(left, right)
```

Compare two strings by raw byte order, shorter first on ties.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — | First string. |
| `right` | `dynamic` | — | Second string. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L252)

<a id="function-function-mlc-native-module-metadata-valid-crc-function-valid-crc-value-mlc-native-module-metadata-ml-908044233"></a>
### _valid_crc

```ml
function _valid_crc(value)
```

Accept only integers inside the unsigned 32-bit checksum range.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Candidate checksum value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L63)

<a id="function-function-mlc-native-module-metadata-api-identity-function-api-identity-target-entry-id-records-aliases-dependencies-mlc-native-module-metadata-ml-358836474"></a>
### api_identity

```ml
function api_identity(target, entry_id, records, aliases, dependencies)
```

Checksum the versioned API manifest built from target, entry, records, aliases, and dependencies.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `target` | `dynamic` | — | Compilation target name included in the checksum. |
| `entry_id` | `dynamic` | — | Entry record identifier. |
| `records` | `dynamic` | — | Declaration records reduced to id, package, and interface. |
| `aliases` | `dynamic` | — | Import alias pairs. |
| `dependencies` | `dynamic` | — | Native dependency identities. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L285)

<a id="function-function-mlc-native-module-metadata-canonical-filename-function-canonical-filename-id-mlc-native-module-metadata-ml-1226409395"></a>
### canonical_filename

```ml
function canonical_filename(id)
```

Spell a module record id as the synthetic filename used inside canonical ASTs.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `id` | `dynamic` | — | Module record identifier such as f:name or p:package. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L22)

<a id="function-function-mlc-native-module-metadata-enrich-globals-function-enrich-globals-state-snapshot-mlc-native-module-metadata-ml-1322102145"></a>
### enrich_globals

```ml
function enrich_globals(state, snapshot)
```

Preserve globals created only by directives inside opaque function bodies. Actual probe bindings already implement namespace/package/root resolution.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state whose API checksum may need refreshing. |
| `snapshot` | `dynamic` | — | Metadata snapshot whose records gain synthetic global declarations. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L333)

<a id="function-function-mlc-native-module-metadata-getter-symbol-function-getter-symbol-id-mlc-native-module-metadata-ml-160675011"></a>
### getter_symbol

```ml
function getter_symbol(id)
```

Derive the v1 descriptor getter export name from both checksums of a record id.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `id` | `dynamic` | — | Module record identifier whose checksums build the symbol. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L41)

<a id="function-function-mlc-native-module-metadata-identity-function-identity-value-mlc-native-module-metadata-ml-49579925"></a>
### identity

```ml
function identity(value)
```

Checksum the wire encoding of a value into a CRC32/CRC32C pair, or propagate an encoding error.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Data to encode and checksum. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L48)

<a id="function-function-mlc-native-module-metadata-mark-functions-function-mark-functions-program-prefix-owner-mlc-native-module-metadata-ml-1618613633"></a>
### mark_functions

```ml
function mark_functions(program, prefix, owner)
```

Mark executable declarations only; interface requirements have no entry point.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Declaration program to rewrite. |
| `prefix` | `dynamic` | — | Name prefix applied to generated native keys. |
| `owner` | `dynamic` | — | Owner record attached to every marked function. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L470)

<a id="function-function-mlc-native-module-metadata-same-identity-function-same-identity-left-right-mlc-native-module-metadata-ml-1168542151"></a>
### same_identity

```ml
function same_identity(left, right)
```

Compare two two-element checksum pairs for equality.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — | First checksum pair. |
| `right` | `dynamic` | — | Second checksum pair. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L57)

<a id="function-function-mlc-native-module-metadata-sorted-records-function-sorted-records-records-mlc-native-module-metadata-ml-2037360636"></a>
### sorted_records

```ml
function sorted_records(records)
```

Sort declaration records by identifier for deterministic output.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `records` | `dynamic` | — | Records to order. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L275)

<a id="function-function-mlc-native-module-metadata-source-record-function-source-record-id-package-name-program-mlc-native-module-metadata-ml-419875491"></a>
### source_record

```ml
function source_record(id, package_name, program)
```

Project a module program into one canonical declaration record with content checksums.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `id` | `dynamic` | — | Module record identifier. |
| `package_name` | `dynamic` | — | Package the record belongs to; empty selects the public package. |
| `program` | `dynamic` | — | Projected AST of the module source. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L235)

<a id="function-function-mlc-native-module-metadata-validate-function-validate-metadata-target-mlc-native-module-metadata-ml-15924260"></a>
### validate

```ml
function validate(metadata, target)
```

Validate the envelope before restoring AST records or following dependencies.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `metadata` | `dynamic` | — | Seven-element module envelope to validate. |
| `target` | `dynamic` | — | Expected compilation target name. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L378)

<a id="function-function-mlc-native-module-metadata-validate-interface-function-validate-interface-program-id-package-name-mlc-native-module-metadata-ml-1796504123"></a>
### validate_interface

```ml
function validate_interface(program, id, package_name)
```

Native declarations may contain bindings, but no host-side initialization code.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Declaration array of the native interface. |
| `id` | `dynamic` | — | Module record identifier used for filename checks. |
| `package_name` | `dynamic` | — | Package the interface must declare; void selects the empty package. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module_metadata.ml#L436)
