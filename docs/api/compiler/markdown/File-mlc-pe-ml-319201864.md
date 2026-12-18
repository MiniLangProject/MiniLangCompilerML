# `mlc/pe.ml`

[Home](README.md) · [Files](Files.md)

Provides the mlc pe package.

Package: [`mlc.pe`](Package-mlc-pe-1521258410.md)

Reachable from entry: **yes**

## Imports

- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/sort.ml` as `sort` → `std/sort.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-pe-bytes-from-array-function-bytes-from-array-arr-mlc-pe-ml-1077762051"></a>
### _bytes_from_array

```ml
function _bytes_from_array(arr)
```

Emit bytes from array in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L122)

<a id="function-function-mlc-pe-bytes-ljust-function-bytes-ljust-b-size-mlc-pe-ml-1363468897"></a>
### _bytes_ljust

```ml
function _bytes_ljust(b, size)
```

Emit bytes ljust in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `b` | `dynamic` | — |  |
| `size` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L140)

<a id="function-function-mlc-pe-bytes-pad-to-function-bytes-pad-to-b-size-mlc-pe-ml-863210917"></a>
### _bytes_pad_to

```ml
function _bytes_pad_to(b, size)
```

Emit bytes pad to in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `b` | `dynamic` | — |  |
| `size` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L133)

<a id="function-function-mlc-pe-bytes-write-at-function-bytes-write-at-dst-offset-src-mlc-pe-ml-671643854"></a>
### _bytes_write_at

```ml
function _bytes_write_at(dst, offset, src)
```

Emit bytes write at in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `dst` | `dynamic` | — |  |
| `offset` | `dynamic` | — |  |
| `src` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L146)

<a id="function-function-mlc-pe-export-name-before-function-export-name-before-left-right-mlc-pe-ml-995279669"></a>
### _export_name_before

```ml
function _export_name_before(left, right)
```

Compare two export entries by their bytewise symbol-name ordering.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — | Export entry whose first element contains its symbol name. |
| `right` | `dynamic` | — | Export entry to compare with the left entry. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L745)

<a id="function-function-mlc-pe-exports-function-exports-name-exports-text-rva-base-rva-mlc-pe-ml-2115250716"></a>
### _exports

```ml
function _exports(name, exports, text_rva, base_rva)
```

Serialize the PE export directory, address tables, ordinals, and name strings.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | DLL filename written to the export directory's name string. |
| `exports` | `dynamic` | — | Name-sorted entries containing symbol names and text-relative offsets. |
| `text_rva` | `dynamic` | — | Relative virtual address of the executable text section. |
| `base_rva` | `dynamic` | — | Relative virtual address of the export directory section. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L755)

<a id="function-function-mlc-pe-find-section-by-name-function-find-section-by-name-pe-name-mlc-pe-ml-696213732"></a>
### _find_section_by_name

```ml
function _find_section_by_name(pe, name)
```

Returns find section by name.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L217)

<a id="function-function-mlc-pe-imports-get-funcs-function-imports-get-funcs-imports-dll-mlc-pe-ml-734763102"></a>
### _imports_get_funcs

```ml
function _imports_get_funcs(imports, dll)
```

Emit imports get funcs in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — |  |
| `dll` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L185)

<a id="function-function-mlc-pe-named-get-function-named-get-arr-name-default-value-mlc-pe-ml-1950578045"></a>
### _named_get

```ml
function _named_get(arr, name, default_value)
```

Emit named get in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `default_value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L154)

<a id="function-function-mlc-pe-named-set-function-named-set-arr-name-value-mlc-pe-ml-2095775155"></a>
### _named_set

```ml
function _named_set(arr, name, value)
```

Emit named set in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `arr` | `dynamic` | — |  |
| `name` | `dynamic` | — |  |
| `value` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L167)

<a id="function-function-mlc-pe-next-section-raw-addr-function-next-section-raw-addr-pe-mlc-pe-ml-1712410717"></a>
### _next_section_raw_addr

```ml
function _next_section_raw_addr(pe)
```

Emit next section raw addr in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L207)

<a id="function-function-mlc-pe-relocation-before-function-relocation-before-left-right-mlc-pe-ml-823989583"></a>
### _relocation_before

```ml
function _relocation_before(left, right)
```

Compare two absolute relocation RVAs.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — |  |
| `right` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L814)

<a id="function-function-mlc-pe-section-name-bytes-function-section-name-bytes-name-mlc-pe-ml-427745929"></a>
### _section_name_bytes

```ml
function _section_name_bytes(name)
```

Emit section name bytes in the Windows PE image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L197)

<a id="function-function-mlc-pe-utf16z-function-utf16z-text-mlc-pe-ml-1643414387"></a>
### _utf16z

```ml
function _utf16z(text)
```

VERSIONINFO strings always use little-endian UTF-16, even for cross-builds. Encode text as little-endian UTF-16 with a terminating zero code unit.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | ASCII or UTF-8 source string. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L259)

<a id="function-function-mlc-pe-version-block-function-version-block-name-kind-value-children-mlc-pe-ml-464841191"></a>
### _version_block

```ml
function _version_block(name, kind, value, children)
```

Build one VERSIONINFO resource block with a UTF-16 key and 4-byte aligned body.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Block key, such as a string-file entry name. |
| `kind` | `dynamic` | — | Resource data type: 0 for binary values, 1 for strings. |
| `value` | `dynamic` | — | Block payload bytes. |
| `children` | `dynamic` | — | Nested blocks appended after the payload. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L316)

<a id="function-function-mlc-pe-version-parts-function-version-parts-version-mlc-pe-ml-817334308"></a>
### _version_parts

```ml
function _version_parts(version)
```

Split a dotted version string into up to four 16-bit components.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `version` | `dynamic` | — | Dotted decimal version such as "1.2.3"; an empty string yields all zeros. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L330)

<a id="function-function-mlc-pe-add-base-relocations-function-add-base-relocations-pe-relocations-mlc-pe-ml-1311838606"></a>
### add_base_relocations

```ml
function add_base_relocations(pe, relocations)
```

Append the relocation directory after imports and optional exports.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — | PE image with its code and data RVAs already assigned. |
| `relocations` | `dynamic` | — | Absolute pointer RVAs in the final data sections. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L821)

<a id="function-function-mlc-pe-add-section-function-add-section-pe-name-data-characteristics-mlc-pe-ml-1626907056"></a>
### add_section

```ml
function add_section(pe, name, data, characteristics)
```

Append one section; layout() assigns its addresses later.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — | Value supplied for `pe`. |
| `name` | `dynamic` | — | Name of the requested item. |
| `data` | `dynamic` | — | Data to process. |
| `characteristics` | `dynamic` | — | Value supplied for `characteristics`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L249)

<a id="function-function-mlc-pe-add-version-resource-function-add-version-resource-pe-metadata-mlc-pe-ml-991609342"></a>
### add_version_resource

```ml
function add_version_resource(pe, metadata)
```

Add a read-only resource section before laying out the image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — | PE image under construction. |
| `metadata` | `dynamic` | — | Version fields as [key, value] pairs; empty leaves the image unchanged. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L357)

<a id="function-function-mlc-pe-build-function-build-pe-mlc-pe-ml-176955077"></a>
### build

```ml
function build(pe)
```

Serialize headers and aligned section payloads into the final PE bytes.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — | Value supplied for `pe`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L428)

<a id="function-function-mlc-pe-build-base-relocations-function-build-base-relocations-relocations-mlc-pe-ml-1693923785"></a>
### build_base_relocations

```ml
function build_base_relocations(relocations)
```

Serialize page-grouped DIR64 fixups for absolute pointers in EXEs and DLLs.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `relocations` | `dynamic` | — | RVAs of 64-bit pointers requiring loader rebasing. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L833)

<a id="function-function-mlc-pe-build-dll-function-build-dll-text-name-exports-mlc-pe-ml-1148334479"></a>
### build_dll

```ml
function build_dll(text, name, exports)
```

Build a relocatable PE DLL containing position-independent leaf functions.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Position-independent machine-code bytes for the exported functions. |
| `name` | `dynamic` | — | DLL filename recorded in its export directory. |
| `exports` | `dynamic` | — | Entries containing each exported name and text-relative function offset. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L781)

<a id="function-function-mlc-pe-build-exports-function-build-exports-name-exports-text-rva-base-rva-mlc-pe-ml-1725913524"></a>
### build_exports

```ml
function build_exports(name, exports, text_rva, base_rva)
```

Serialize named entry points for a full-runtime DLL.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | DLL basename recorded in the export directory. |
| `exports` | `dynamic` | — | Entries containing name, text-relative offset and code size. |
| `text_rva` | `dynamic` | — | RVA of the executable section. |
| `base_rva` | `dynamic` | — | RVA of the export directory. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L808)

<a id="function-function-mlc-pe-build-idata-function-build-idata-imports-base-rva-mlc-pe-ml-121533309"></a>
### build_idata

```ml
function build_idata(imports, base_rva)
```

Build a deterministic .idata section and resolved IAT symbol table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — | Value supplied for `imports`. |
| `base_rva` | `dynamic` | — | Value supplied for `base_rva`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L621)

- [mlc.pe.IatSymbol](Type-mlc-pe-iatsymbol-1842609754.md) — struct
- [mlc.pe.IdataResult](Type-mlc-pe-idataresult-1462108830.md) — struct
<a id="constant-constant-mlc-pe-image-scn-cnt-code-const-image-scn-cnt-code-32-mlc-pe-ml-233951744"></a>
### IMAGE_SCN_CNT_CODE

```ml
const IMAGE_SCN_CNT_CODE = 32
```

Track image scn cnt code.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L31)

<a id="constant-constant-mlc-pe-image-scn-cnt-initialized-data-const-image-scn-cnt-initialized-data-64-mlc-pe-ml-277886275"></a>
### IMAGE_SCN_CNT_INITIALIZED_DATA

```ml
const IMAGE_SCN_CNT_INITIALIZED_DATA = 64
```

Track image scn cnt initialized data.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L33)

<a id="constant-constant-mlc-pe-image-scn-cnt-uninitialized-data-const-image-scn-cnt-uninitialized-data-128-mlc-pe-ml-841836798"></a>
### IMAGE_SCN_CNT_UNINITIALIZED_DATA

```ml
const IMAGE_SCN_CNT_UNINITIALIZED_DATA = 128
```

Track image scn cnt uninitialized data.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L35)

- [mlc.pe.ImportDll](Type-mlc-pe-importdll-591723743.md) — struct
<a id="constant-constant-mlc-pe-kernel32-const-kernel32-kernel32-dll-mlc-pe-ml-177326679"></a>
### KERNEL32

```ml
const KERNEL32 = "kernel32.dll"
```

Track kernel32.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L26)

<a id="function-function-mlc-pe-layout-function-layout-pe-mlc-pe-ml-1996787905"></a>
### layout

```ml
function layout(pe)
```

Assign deterministic virtual and file offsets to every section.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pe` | `dynamic` | — | Value supplied for `pe`. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L397)

<a id="constant-constant-mlc-pe-msvcrt-const-msvcrt-msvcrt-dll-mlc-pe-ml-1991403726"></a>
### MSVCRT

```ml
const MSVCRT = "msvcrt.dll"
```

Track msvcrt.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L28)

- [mlc.pe.NamedInt](Type-mlc-pe-namedint-1783969514.md) — struct
<a id="function-function-mlc-pe-newpebuilder-function-newpebuilder-mlc-pe-ml-1520997444"></a>
### newPEBuilder

```ml
function newPEBuilder()
```

Create a Windows x64 image plan with stable alignment defaults.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L228)

- [mlc.pe.PEBuilder](Type-mlc-pe-pebuilder-621220002.md) — struct
- [mlc.pe.PESection](Type-mlc-pe-pesection-1478081814.md) — struct
<a id="constant-constant-mlc-pe-version-resource-data-entry-const-version-resource-data-entry-72-mlc-pe-ml-502270498"></a>
### VERSION_RESOURCE_DATA_ENTRY

```ml
const VERSION_RESOURCE_DATA_ENTRY = 72
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L351)

<a id="constant-constant-mlc-pe-version-resource-payload-const-version-resource-payload-version-resource-data-entry-16-mlc-pe-ml-1946952806"></a>
### VERSION_RESOURCE_PAYLOAD

```ml
const VERSION_RESOURCE_PAYLOAD = VERSION_RESOURCE_DATA_ENTRY + 16
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/pe.ml#L352)
