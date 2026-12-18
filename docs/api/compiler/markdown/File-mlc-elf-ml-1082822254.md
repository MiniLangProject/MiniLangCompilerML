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

<a id="function-function-mlc-elf-attach-debug-function-attach-debug-image-layout-dynamic-has-dynamic-text-size-rdata-size-data-size-bss-size-sections-functions-mlc-elf-ml-386390282"></a>
### _attach_debug

```ml
function _attach_debug(image, layout, dynamic, has_dynamic, text_size, rdata_size, data_size, bss_size, sections, functions)
```

Add DWARF and function symbols after the loadable segments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `image` | `dynamic` | — | Loadable ELF image without a section-header table. |
| `layout` | `dynamic` | — | Section layout produced by plan_for_target. |
| `dynamic` | `dynamic` | — | Serialized dynamic-loader metadata blob. |
| `has_dynamic` | `dynamic` | — | Whether the image carries a PT_DYNAMIC segment. |
| `text_size` | `dynamic` | — | Length of the executable text. |
| `rdata_size` | `dynamic` | — | Length of the read-only data. |
| `data_size` | `dynamic` | — | Length of the initialized writable data. |
| `bss_size` | `dynamic` | — | Length of the zero-initialized storage. |
| `sections` | `dynamic` | — | Extra debug sections as [name, bytes] pairs. |
| `functions` | `dynamic` | — | Function symbols with text offsets and sizes. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L335)

<a id="function-function-mlc-elf-debug-section-header-function-debug-section-header-names-name-kind-flags-address-offset-size-alignment-1-link-0-info-0-entry-size-0-mlc-elf-ml-1919920686"></a>
### _debug_section_header

```ml
function _debug_section_header(names, name, kind, flags, address, offset, size, alignment = 1, link = 0, info = 0, entry_size = 0)
```

Serialize an ELF64 section header for an ordinary or debug-data section.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `names` | `dynamic` | — | Section-name string table searched for the section name. |
| `name` | `dynamic` | — | Section name whose offset is stored in the header. |
| `kind` | `dynamic` | — | ELF section-type value. |
| `flags` | `dynamic` | — | ELF section-flag bitmask. |
| `address` | `dynamic` | — | Virtual address of the section, or zero for non-loadable debug data. |
| `offset` | `dynamic` | — | File offset of the section payload. |
| `size` | `dynamic` | — | Payload size in bytes. |
| `alignment` | `dynamic` | <code>1</code> | Required section alignment in bytes. |
| `link` | `dynamic` | <code>0</code> | Section-header index linked to this section. |
| `info` | `dynamic` | <code>0</code> | Auxiliary section info, such as a hash-table bucket count. |
| `entry_size` | `dynamic` | <code>0</code> | Size of each entry for symbol or dynamic tables. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L317)

<a id="function-function-mlc-elf-dynamic-blob-function-dynamic-blob-imports-image-base-data-off-blob-off-target-runpath-mlc-elf-ml-1635772790"></a>
### _dynamic_blob

```ml
function _dynamic_blob(imports, image_base, data_off, blob_off, target, runpath = "")
```

Serialize PT_INTERP contents, SysV symbol/hash tables, RELA relocations and the DT_* vector as one deterministic data-segment blob. Import order remains significant because it is part of Python/self-hosted binary parity.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — |  |
| `image_base` | `dynamic` | — |  |
| `data_off` | `dynamic` | — |  |
| `blob_off` | `dynamic` | — |  |
| `target` | `dynamic` | — |  |
| `runpath` | `dynamic` | <code>&#34;&#34;</code> |  |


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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L223)

<a id="function-function-mlc-elf-shared-dynamic-blob-function-shared-dynamic-blob-name-exports-imports-relative-relocations-text-off-data-off-blob-off-init-offset-runpath-mlc-elf-ml-1195943243"></a>
### _shared_dynamic_blob

```ml
function _shared_dynamic_blob(name, exports, imports, relative_relocations, text_off, data_off, blob_off, init_offset, runpath = "")
```

Serialize shared-library exports, native imports and relative pointer fixups.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — |  |
| `exports` | `dynamic` | — |  |
| `imports` | `dynamic` | — |  |
| `relative_relocations` | `dynamic` | — |  |
| `text_off` | `dynamic` | — |  |
| `data_off` | `dynamic` | — |  |
| `blob_off` | `dynamic` | — |  |
| `init_offset` | `dynamic` | — |  |
| `runpath` | `dynamic` | <code>&#34;&#34;</code> |  |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L511)

<a id="function-function-mlc-elf-shared-section-function-shared-section-names-name-kind-flags-off-size-alignment-link-info-entsize-mlc-elf-ml-1678331909"></a>
### _shared_section

```ml
function _shared_section(names, name, kind, flags, off, size, alignment, link, info, entsize)
```

Serialize one shared-object section header; the flags decide whether the address equals the file offset.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `names` | `dynamic` | — | Section-name string table searched for the section name. |
| `name` | `dynamic` | — | Section name whose offset is stored in the header. |
| `kind` | `dynamic` | — | ELF section-type value. |
| `flags` | `dynamic` | — | ELF section-flag bitmask. |
| `off` | `dynamic` | — | File offset of the section payload. |
| `size` | `dynamic` | — | Payload size in bytes. |
| `alignment` | `dynamic` | — | Required section alignment in bytes. |
| `link` | `dynamic` | — | Section-header index linked to this section. |
| `info` | `dynamic` | — | Auxiliary section info value. |
| `entsize` | `dynamic` | — | Size of each entry for symbol or dynamic tables. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L412)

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L300)

<a id="function-function-mlc-elf-build-for-target-function-build-for-target-text-rdata-data-bss-size-entry-offset-imports-target-runpath-debug-sections-debug-functions-mlc-elf-ml-1427897808"></a>
### build_for_target

```ml
function build_for_target(text, rdata, data, bss_size, entry_offset, imports, target, runpath = "", debug_sections = [], debug_functions = [])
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
| `runpath` | `dynamic` | <code>&#34;&#34;</code> | Optional DT_RUNPATH string embedded by the dynamic blob. |
| `debug_sections` | `dynamic` | <code>&#91;&#93;</code> | Optional [name, bytes] DWARF sections appended after the loadable segments. |
| `debug_functions` | `dynamic` | <code>&#91;&#93;</code> | Optional function symbols added to the appended symbol table. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L239)

<a id="function-function-mlc-elf-build-runtime-shared-elf64-function-build-runtime-shared-elf64-text-rdata-data-bss-size-name-exports-imports-relative-relocations-init-offset-1-runpath-mlc-elf-ml-1091596709"></a>
### build_runtime_shared_elf64

```ml
function build_runtime_shared_elf64(text, rdata, data, bss_size, name, exports, imports, relative_relocations, init_offset = -1, runpath = "")
```

Build an ET_DYN library with imports, exports, full runtime data and loader rebasing. Executable code stays RX. Constants are RW only until PT_GNU_RELRO applies after the loader has initialized absolute pointers; no text relocation is used.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | Position-independent executable code. |
| `rdata` | `dynamic` | — | Constants and constant pointer tables. |
| `data` | `dynamic` | — | Initialized writable storage. |
| `bss_size` | `dynamic` | — | Zero-initialized storage size. |
| `name` | `dynamic` | — | Shared-object basename. |
| `exports` | `dynamic` | — | Entries containing name, text-relative offset and size. |
| `imports` | `dynamic` | — | Native imports with initialized-data slot offsets. |
| `relative_relocations` | `dynamic` | — | Pairs of pointer RVA and target RVA. |
| `init_offset` | `dynamic` | <code>&#45;1</code> | Optional native initializer offset, or -1. |
| `runpath` | `dynamic` | <code>&#34;&#34;</code> | Optional DT_RUNPATH string recorded in the dynamic section. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L627)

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L424)

<a id="function-function-mlc-elf-dynamic-size-function-dynamic-size-imports-mlc-elf-ml-265787200"></a>
### dynamic_size

```ml
function dynamic_size(imports)
```

Measure dynamic-loader metadata for a Linux ELF image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — | Native symbols to import. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L290)

<a id="function-function-mlc-elf-dynamic-size-for-target-function-dynamic-size-for-target-imports-target-runpath-mlc-elf-ml-1901562544"></a>
### dynamic_size_for_target

```ml
function dynamic_size_for_target(imports, target, runpath = "")
```

Measure the exact metadata payload with the same serializer used by build().

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `imports` | `dynamic` | — | Value supplied for `imports`. |
| `target` | `dynamic` | — | ELF platform, linux-x64 or minux-x64. |
| `runpath` | `dynamic` | <code>&#34;&#34;</code> | Optional DT_RUNPATH string measured for the target platform. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L216)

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L285)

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

<a id="function-function-mlc-elf-plan-shared-elf64-function-plan-shared-elf64-text-size-rdata-size-data-size-dynamic-size-mlc-elf-ml-988360394"></a>
### plan_shared_elf64

```ml
function plan_shared_elf64(text_size, rdata_size, data_size, dynamic_size)
```

Plan a shared image with image-relative addresses and the normal section order.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text_size` | `dynamic` | — | Size of executable code. |
| `rdata_size` | `dynamic` | — | Size of constants and constant pointer tables. |
| `data_size` | `dynamic` | — | Size of initialized writable data. |
| `dynamic_size` | `dynamic` | — | Size of loader metadata. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L503)

<a id="function-function-mlc-elf-shared-dynamic-size-function-shared-dynamic-size-name-exports-imports-relative-count-init-offset-1-runpath-mlc-elf-ml-955860528"></a>
### shared_dynamic_size

```ml
function shared_dynamic_size(name, exports, imports, relative_count, init_offset = -1, runpath = "")
```

Measure loader metadata before section RVAs and pointer addends are known.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Shared-object basename. |
| `exports` | `dynamic` | — | Export entries with name, text-relative offset and code size. |
| `imports` | `dynamic` | — | Dynamic imports using initialized-data pointer slots. |
| `relative_count` | `dynamic` | — | Number of absolute pointers in initialized data. |
| `init_offset` | `dynamic` | <code>&#45;1</code> | Optional no-argument native initializer, or -1. |
| `runpath` | `dynamic` | <code>&#34;&#34;</code> | Optional DT_RUNPATH string included in the measured metadata. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/elf.ml#L605)

- [mlc.elf.SharedDynamicBlob](Type-mlc-elf-shareddynamicblob-1641249353.md) — struct
- [mlc.elf.StringOffset](Type-mlc-elf-stringoffset-806023362.md) — struct
