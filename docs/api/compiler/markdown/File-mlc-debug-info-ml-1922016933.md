# `mlc/debug_info.ml`

[Home](README.md) · [Files](Files.md)

Builds DWARF v2 source-line, function-range, and stack-frame sections from assembler records.

Package: [`mlc.debug_info`](Package-mlc-debug-info-177419849.md)

Reachable from entry: **yes**

## Imports

- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/path.ml` as `path` → `std/path.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-debug-info-abbrev-section-function-abbrev-section-mlc-debug-info-ml-1271167838"></a>
### _abbrev_section

```ml
function _abbrev_section()
```

Encode the compilation-unit and subprogram abbreviation declarations.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L177)

<a id="function-function-mlc-debug-info-cstring-function-cstring-value-mlc-debug-info-ml-911680673"></a>
### _cstring

```ml
function _cstring(value)
```

Encode a string followed by its terminating zero byte.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | String stored in a DWARF record. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L57)

<a id="function-function-mlc-debug-info-files-function-files-rows-functions-mlc-debug-info-ml-1664058540"></a>
### _files

```ml
function _files(rows, functions)
```

Collect source filenames and their one-based DWARF file identifiers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `rows` | `dynamic` | — | Resolved source-line records. |
| `functions` | `dynamic` | — | Resolved function-range records. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L112)

<a id="function-function-mlc-debug-info-frame-section-function-frame-section-functions-text-address-mlc-debug-info-ml-1379849837"></a>
### _frame_section

```ml
function _frame_section(functions, text_address)
```

Build the .debug_frame section: one CIE plus an FDE for every function range.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `functions` | `dynamic` | — | Resolved function ranges with prologue ends and frame sizes. |
| `text_address` | `dynamic` | — | Virtual address of the first emitted code byte. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L220)

<a id="function-function-mlc-debug-info-info-section-function-info-section-rows-functions-files-file-ids-text-address-sequence-end-mlc-debug-info-ml-307902137"></a>
### _info_section

```ml
function _info_section(rows, functions, files, file_ids, text_address, sequence_end)
```

Build the compilation unit and its function-range entries.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `rows` | `dynamic` | — | Nonempty source-line records providing the first code offset. |
| `functions` | `dynamic` | — | Resolved function names, ranges, and declaration locations. |
| `files` | `dynamic` | — | Source filenames; the first names the compilation unit. |
| `file_ids` | `dynamic` | — | Map from source filename to one-based file identifier. |
| `text_address` | `dynamic` | — | Virtual address of the first emitted code byte. |
| `sequence_end` | `dynamic` | — | Code offset at which the compilation unit ends. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L195)

<a id="function-function-mlc-debug-info-line-section-function-line-section-rows-files-file-ids-text-address-sequence-end-mlc-debug-info-ml-1276167876"></a>
### _line_section

```ml
function _line_section(rows, files, file_ids, text_address, sequence_end)
```

Build the DWARF v2 line program for the recorded source locations.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `rows` | `dynamic` | — | Nonempty source-line records in emitted code order. |
| `files` | `dynamic` | — | Source filenames in line-table order. |
| `file_ids` | `dynamic` | — | Map from source filename to one-based file identifier. |
| `text_address` | `dynamic` | — | Virtual address of the first emitted code byte. |
| `sequence_end` | `dynamic` | — | Code offset at which the line sequence ends. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L141)

<a id="function-function-mlc-debug-info-sleb-function-sleb-value-mlc-debug-info-ml-217872595"></a>
### _sleb

```ml
function _sleb(value)
```

Encode a signed integer as signed LEB128.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Signed integer to encode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L41)

<a id="function-function-mlc-debug-info-uleb-function-uleb-value-mlc-debug-info-ml-1849283543"></a>
### _uleb

```ml
function _uleb(value)
```

Encode an unsigned integer as unsigned LEB128 bytes.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Unsigned integer to encode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L26)

<a id="function-function-mlc-debug-info-unit-function-unit-data-mlc-debug-info-ml-283175374"></a>
### _unit

```ml
function _unit(data)
```

Prefix a DWARF unit payload with its 32-bit byte length.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `data` | `dynamic` | — | Unit payload without the length prefix. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L64)

<a id="function-function-mlc-debug-info-build-function-build-asm-text-address-records-void-mlc-debug-info-ml-322662444"></a>
### build

```ml
function build(asm, text_address, records = void)
```

Return section pairs: [[name, bytes], ...].

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `asm` | `dynamic` | — | Assembler with finalized labels and debug metadata. |
| `text_address` | `dynamic` | — | Virtual address corresponding to code offset zero. |
| `records` | `dynamic` | <code>void</code> | Pre-resolved records from collect_records, or void to resolve them from asm. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L247)

<a id="function-function-mlc-debug-info-collect-records-function-collect-records-asm-mlc-debug-info-ml-1524474633"></a>
### collect_records

```ml
function collect_records(asm)
```

Arrays avoid tying the debug format to codegen's internal AST structures. Row: [text offset, filename, line, function]. Function: [name, first offset, end offset, filename, line, prologue end, frame size]. Resolve assembler debug labels to source-line and function-range records.

Returns a pair containing the source-line rows and function ranges.
Invalid ranges and repeated source-line offsets are omitted.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `asm` | `dynamic` | — | Assembler with finalized label positions and collected debug metadata. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/debug_info.ml#L76)
