# `mlc/elf.ml`

[Home](README.md) · [Files](Files.md)

Provides the mlc elf package.

Package: [`mlc.elf`](Package-mlc-elf-485226986.md)

Reachable from entry: **yes**

## Imports

- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-elf-array-has-function-array-has-values-wanted-mlc-elf-ml-1543624131"></a>
### _array_has

```ml
function _array_has(values, wanted)
```

Emit array has in the Linux ELF image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `values` | `dynamic` | — |  |
| `wanted` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L81)

<a id="function-function-mlc-elf-debug-section-header-function-debug-section-header-name-off-kind-flags-address-offset-size-alignment-mlc-elf-ml-2132575623"></a>
### _debug_section_header

```ml
function _debug_section_header(name_off, kind, flags, address, offset, size, alignment)
```

Serialize an ELF64 section header for an ordinary or debug-data section.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name_off` | `dynamic` | — | Offset of the section name within the section-name string table. |
| `kind` | `dynamic` | — | ELF section-type value. |
| `flags` | `dynamic` | — | ELF section-flag bitmask. |
| `address` | `dynamic` | — | Virtual address of the section, or zero for non-loadable debug data. |
| `offset` | `dynamic` | — | File offset of the section payload. |
| `size` | `dynamic` | — | Payload size in bytes. |
| `alignment` | `dynamic` | — | Required section alignment in bytes. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L300)

<a id="function-function-mlc-elf-dynamic-blob-function-dynamic-blob-imports-image-base-data-off-blob-off-target-mlc-elf-ml-27897697"></a>
### _dynamic_blob

```ml
function _dynamic_blob(imports, image_base, data_off, blob_off, target)
```

Serialize PT_INTERP contents, SysV symbol/hash tables, RELA relocations and the DT_* vector as one deterministic data-segment blob. Import order remains significant because it is part of Python/self-hosted binary parity.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — |  |
| `image_base` | `dynamic` | — |  |
| `data_off` | `dynamic` | — |  |
| `blob_off` | `dynamic` | — |  |
| `target` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L126)

<a id="function-function-mlc-elf-pad-blob-function-pad-blob-blob-alignment-mlc-elf-ml-405074902"></a>
### _pad_blob

```ml
function _pad_blob(blob, alignment)
```

Extend a serialized metadata blob to the alignment required by ELF64 words.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `blob` | `dynamic` | — |  |
| `alignment` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L101)

<a id="function-function-mlc-elf-ph-function-ph-kind-flags-off-filesz-memsz-base-alignment-mlc-elf-ml-1707200603"></a>
### _ph

```ml
function _ph(kind, flags, off, filesz, memsz, base, alignment)
```

Encode one ELF64 program header. File and virtual offsets intentionally use the same fixed-address layout so no section-header table is required.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `kind` | `dynamic` | — |  |
| `flags` | `dynamic` | — |  |
| `off` | `dynamic` | — |  |
| `filesz` | `dynamic` | — |  |
| `memsz` | `dynamic` | — |  |
| `base` | `dynamic` | — |  |
| `alignment` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L216)

<a id="function-function-mlc-elf-shared-section-function-shared-section-names-name-kind-flags-off-size-alignment-link-info-entsize-mlc-elf-ml-1678331909"></a>
### _shared_section

```ml
function _shared_section(names, name, kind, flags, off, size, alignment, link, info, entsize)
```

Serialize one ELF64 shared-object section header using the common name table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `names` | `dynamic` | — | Null-separated section-name string table. |
| `name` | `dynamic` | — | Name of the section to locate in that table. |
| `kind` | `dynamic` | — | ELF section-type value. |
| `flags` | `dynamic` | — | Section flags; nonzero flags also select the file offset as its address. |
| `off` | `dynamic` | — | Section payload offset within the shared image. |
| `size` | `dynamic` | — | Section payload size in bytes. |
| `alignment` | `dynamic` | — | Required section alignment in bytes. |
| `link` | `dynamic` | — | Related section-table index stored in the link field. |
| `info` | `dynamic` | — | Section-specific information value. |
| `entsize` | `dynamic` | — | Fixed entry size for table sections, or zero otherwise. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L373)

<a id="function-function-mlc-elf-string-offset-function-string-offset-offsets-wanted-mlc-elf-ml-1708932397"></a>
### _string_offset

```ml
function _string_offset(offsets, wanted)
```

Resolve one already-interned dynamic string without allocating a map for the normally small Linux import surface.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `offsets` | `dynamic` | — |  |
| `wanted` | `dynamic` | — |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L91)

<a id="function-function-mlc-elf-sysv-hash-function-sysv-hash-symbol-count-mlc-elf-ml-1718071482"></a>
### _sysv_hash

```ml
function _sysv_hash(symbol_count)
```

One SysV hash bucket forms a compact valid chain for every symbol.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `symbol_count` | `dynamic` | — | Number of dynamic symbols excluding the initial null symbol. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L110)

<a id="function-function-mlc-elf-attach-debug-function-attach-debug-image-sections-text-size-rdata-size-data-size-target-mlc-elf-ml-1200545419"></a>
### attach_debug

```ml
function attach_debug(image, sections, text_size, rdata_size, data_size, target)
```

Add non-loadable DWARF sections without changing executable segment bytes.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `image` | `dynamic` | — | Existing executable image bytes. |
| `sections` | `dynamic` | — | Debug sections represented as name-and-byte-payload pairs. |
| `text_size` | `dynamic` | — | Size of the existing executable text segment in bytes. |
| `rdata_size` | `dynamic` | — | Size of the existing read-only data segment in bytes. |
| `data_size` | `dynamic` | — | Size of the existing initialized writable data in bytes. |
| `target` | `dynamic` | — | Target identifier selecting the Linux or MinUX image layout. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L313)

<a id="function-function-mlc-elf-build-function-build-text-rdata-data-bss-size-entry-offset-imports-mlc-elf-ml-1364924151"></a>
### build

```ml
function build(text, rdata, data, bss_size, entry_offset, imports)
```

Assemble a Linux ELF image using the compatibility entry point.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Executable text bytes. |
| `rdata` | `dynamic` | — | Read-only data bytes. |
| `data` | `dynamic` | — | Initialized writable data bytes. |
| `bss_size` | `dynamic` | — | Uninitialized storage length. |
| `entry_offset` | `dynamic` | — | Entry offset within text. |
| `imports` | `dynamic` | — | Native symbols to import. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L287)

<a id="function-function-mlc-elf-build-for-target-function-build-for-target-text-rdata-data-bss-size-entry-offset-imports-target-mlc-elf-ml-1002357110"></a>
### build_for_target

```ml
function build_for_target(text, rdata, data, bss_size, entry_offset, imports, target)
```

Assemble a minimal deterministic ET_EXEC image with RX text, read-only data, RW initialized/BSS storage and optional dynamic-loader metadata.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Text to process. |
| `rdata` | `dynamic` | — | Value supplied for `rdata`. |
| `data` | `dynamic` | — | Data to process. |
| `bss_size` | `dynamic` | — | Value supplied for `bss_size`. |
| `entry_offset` | `dynamic` | — | Value supplied for `entry_offset`. |
| `imports` | `dynamic` | — | Value supplied for `imports`. |
| `target` | `dynamic` | — | ELF platform, linux-x64 or minux-x64. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L229)

<a id="function-function-mlc-elf-build-shared-elf64-function-build-shared-elf64-text-name-exports-mlc-elf-ml-1821409249"></a>
### build_shared_elf64

```ml
function build_shared_elf64(text, name, exports)
```

Build a dependency-free SysV ELF64 shared object for Linux and MinUX.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Position-independent machine-code bytes for the exported functions. |
| `name` | `dynamic` | — | Library filename stored as the shared object's SONAME. |
| `exports` | `dynamic` | — | Entries containing each symbol name, text-relative offset, and code size. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L385)

<a id="function-function-mlc-elf-dynamic-size-function-dynamic-size-imports-mlc-elf-ml-265787200"></a>
### dynamic_size

```ml
function dynamic_size(imports)
```

Measure dynamic-loader metadata for a Linux ELF image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — | Native symbols to import. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L277)

<a id="function-function-mlc-elf-dynamic-size-for-target-function-dynamic-size-for-target-imports-target-mlc-elf-ml-1490428907"></a>
### dynamic_size_for_target

```ml
function dynamic_size_for_target(imports, target)
```

Measure the exact metadata payload with the same serializer used by build().

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — | Value supplied for `imports`. |
| `target` | `dynamic` | — | ELF platform, linux-x64 or minux-x64. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L209)

- [mlc.elf.DynamicBlob](Type-mlc-elf-dynamicblob-658310402.md) — struct
- [mlc.elf.ELFLayout](Type-mlc-elf-elflayout-1439135715.md) — struct
<a id="function-function-mlc-elf-plan-function-plan-text-size-rdata-size-data-size-dynamic-size-mlc-elf-ml-825164840"></a>
### plan

```ml
function plan(text_size, rdata_size, data_size, dynamic_size)
```

Lay out a Linux ELF image using the compatibility entry point.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text_size` | `dynamic` | — | Length of executable text. |
| `rdata_size` | `dynamic` | — | Length of read-only data. |
| `data_size` | `dynamic` | — | Length of initialized writable data. |
| `dynamic_size` | `dynamic` | — | Length of dynamic-loader metadata. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L272)

<a id="function-function-mlc-elf-plan-for-target-function-plan-for-target-text-size-rdata-size-data-size-dynamic-size-target-mlc-elf-ml-513833887"></a>
### plan_for_target

```ml
function plan_for_target(text_size, rdata_size, data_size, dynamic_size, target)
```

Lay out page-aligned load segments and keep the dynamic table adjacent to initialized data. Offsets are RVAs relative to the fixed image base.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text_size` | `dynamic` | — | Value supplied for `text_size`. |
| `rdata_size` | `dynamic` | — | Value supplied for `rdata_size`. |
| `data_size` | `dynamic` | — | Value supplied for `data_size`. |
| `dynamic_size` | `dynamic` | — | Value supplied for `dynamic_size`. |
| `target` | `dynamic` | — | ELF platform, linux-x64 or minux-x64. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L68)

- [mlc.elf.StringOffset](Type-mlc-elf-stringoffset-806023362.md) — struct
