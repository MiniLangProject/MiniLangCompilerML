# `mlc/pdb_info.ml`

[Home](README.md) · [Files](Files.md)

Builds native COFF/CodeView companions and matching Windows PDB references.

Package: [`mlc.pdb_info`](Package-mlc-pdb-info-1320925254.md)

Reachable from entry: **yes**

## Imports

- `mlc/debug_info.ml` as `debug_info` → [mlc/debug_info.ml](File-mlc-debug-info-ml-1922016933.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/fs.ml` as `fs` → `std/fs.ml` — external dependency
- `std/path.ml` as `path` → `std/path.ml` — external dependency
- `std/process.ml` as `process` → `std/process.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-pdb-info-codeview-function-codeview-asm-mlc-pdb-info-ml-948339967"></a>
### _codeview

```ml
function _codeview(asm)
```

Returns [CodeView bytes, COFF relocations, COFF symbols]. Build CodeView bytes and their COFF relocation and symbol records.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `asm` | `dynamic` | — | Assembler with finalized code labels and source debug records. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L70)

<a id="function-function-mlc-pdb-info-coff-object-function-coff-object-text-cv-relocations-symbols-mlc-pdb-info-ml-1112696162"></a>
### _coff_object

```ml
function _coff_object(text, cv, relocations, symbols)
```

Build the AMD64 COFF object containing code and CodeView data.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Emitted native machine-code bytes. |
| `cv` | `dynamic` | — | Encoded CodeView debug subsection bytes. |
| `relocations` | `dynamic` | — | CodeView relocation tuples: offset, symbol index, and relocation type. |
| `symbols` | `dynamic` | — | Native symbol tuples containing name and code offset. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L189)

<a id="function-function-mlc-pdb-info-coff-section-function-coff-section-name-size-data-at-reloc-at-reloc-count-characteristics-mlc-pdb-info-ml-1203178122"></a>
### _coff_section

```ml
function _coff_section(name, size, data_at, reloc_at, reloc_count, characteristics)
```

Encode a COFF section-table entry for companion-object data.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Exactly eight encoded section-name bytes. |
| `size` | `dynamic` | — | Number of raw section bytes. |
| `data_at` | `dynamic` | — | File offset of the raw section data. |
| `reloc_at` | `dynamic` | — | File offset of the section relocation table. |
| `reloc_count` | `dynamic` | — | Number of section relocation records. |
| `characteristics` | `dynamic` | — | COFF section characteristic flags. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L178)

<a id="function-function-mlc-pdb-info-companion-rsds-function-companion-rsds-image-text-expected-rva-mlc-pdb-info-ml-682311378"></a>
### _companion_rsds

```ml
function _companion_rsds(image, text, expected_rva)
```

Validate the companion code section and extract its CodeView RSDS record.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `image` | `dynamic` | — | Linked PE companion image. |
| `text` | `dynamic` | — | Machine-code bytes that the companion must preserve. |
| `expected_rva` | `dynamic` | — | Required relative virtual address of the companion code section. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L254)

<a id="function-function-mlc-pdb-info-cstr-function-cstr-value-mlc-pdb-info-ml-1785730293"></a>
### _cstr

```ml
function _cstr(value)
```

Encode a CodeView string with a terminating zero byte.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | String to encode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L36)

<a id="function-function-mlc-pdb-info-find-linker-function-find-linker-mlc-pdb-info-ml-482964180"></a>
### _find_linker

```ml
function _find_linker()
```

Locate MSVC link.exe through overrides, installed toolsets, or PATH.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L294)

<a id="function-function-mlc-pdb-info-pad4-function-pad4-value-mlc-pdb-info-ml-161810563"></a>
### _pad4

```ml
function _pad4(value)
```

Round a byte count up to the next four-byte boundary.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Unaligned byte count or offset. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L29)

<a id="function-function-mlc-pdb-info-record-function-record-kind-payload-mlc-pdb-info-ml-1749263252"></a>
### _record

```ml
function _record(kind, payload)
```

Create a padded CodeView symbol record with a 16-bit length prefix.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — | CodeView symbol-record kind. |
| `payload` | `dynamic` | — | Record data after the kind field. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L44)

<a id="function-function-mlc-pdb-info-subsection-function-subsection-data-kind-payload-mlc-pdb-info-ml-990973616"></a>
### _subsection

```ml
function _subsection(data, kind, payload)
```

Append a padded CodeView subsection to a byte-page builder.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `data` | `dynamic` | — | Byte-page builder receiving the subsection. |
| `kind` | `dynamic` | — | CodeView subsection kind. |
| `payload` | `dynamic` | — | Subsection bytes without its header. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L58)

<a id="function-function-mlc-pdb-info-u16-at-function-u16-at-data-at-mlc-pdb-info-ml-865220381"></a>
### _u16_at

```ml
function _u16_at(data, at)
```

Read a little-endian 16-bit value, or return -1 for an invalid range.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `data` | `dynamic` | — | Input byte buffer. |
| `at` | `dynamic` | — | Byte offset of the value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L235)

<a id="function-function-mlc-pdb-info-u32-at-function-u32-at-data-at-mlc-pdb-info-ml-1296340401"></a>
### _u32_at

```ml
function _u32_at(data, at)
```

Read a little-endian 32-bit value, or return -1 for an invalid range.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `data` | `dynamic` | — | Input byte buffer. |
| `at` | `dynamic` | — | Byte offset of the value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L244)

<a id="function-function-mlc-pdb-info-build-function-build-asm-text-output-exe-text-rva-reference-path-runner-mlc-pdb-info-ml-695991590"></a>
### build

```ml
function build(asm, text, output_exe, text_rva, reference_path, runner)
```

Write the matching PDB and return RSDS bytes for the real PE debug directory. Returns the RSDS record with the requested PDB reference, or an error value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `asm` | `dynamic` | — | Assembler containing finalized source and function debug records. |
| `text` | `dynamic` | — | Exact machine-code bytes included in the companion image. |
| `output_exe` | `dynamic` | — | Output executable path used to derive PDB and temporary filenames. |
| `text_rva` | `dynamic` | — | Required relative virtual address of the code section. |
| `reference_path` | `dynamic` | — | PDB path stored in the RSDS record; an empty string uses the generated PDB path. |
| `runner` | `dynamic` | — | Callback invoked with the linker path and argument array, returning its exit code. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pdb_info.ml#L336)
