# `mlc/native_module.ml`

[Home](README.md) · [Files](Files.md)

Versioned data-only module records appended to PE DLL and ELF shared images.

Package: [`mlc.native_module`](Package-mlc-native-module-848523295.md)

Reachable from entry: **yes**

## Imports

- `mlc/cache_codec.ml` as `codec` → [mlc/cache_codec.ml](File-mlc-cache-codec-ml-1019638308.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/checksum/crc32.ml` as `crc32` → `std/checksum/crc32.ml` — external dependency
- `std/checksum/crc32c.ml` as `crc32c` → `std/checksum/crc32c.ml` — external dependency
- `std/io/file.ml` as `fileio` → `std/io/file.ml` — external dependency
- `std/reflect/_module_image.ml` as `module_image` → `std/reflect/_module_image.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-native-module-append-file-open-function-append-file-open-file-payload-mlc-native-module-ml-1390860688"></a>
### _append_file_open

```ml
function _append_file_open(file, payload)
```

Append metadata to a just-written native artifact without rereading it all.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `file` | `dynamic` | — | Open read/write handle of the artifact to extend. |
| `payload` | `dynamic` | — | Already encoded module record without footer. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L126)

<a id="function-function-mlc-native-module-error-function-error-message-mlc-native-module-ml-757590489"></a>
### _error

```ml
function _error(message)
```

Use a distinct compiler diagnostic family for malformed module metadata.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `message` | `dynamic` | — | Diagnostic text embedded in the error value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L25)

<a id="function-function-mlc-native-module-footer-function-footer-payload-mlc-native-module-ml-633363160"></a>
### _footer

```ml
function _footer(payload)
```

Checksums detect corruption; this footer makes no authenticity claim.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `payload` | `dynamic` | — | Exact bytes covered by the footer checksums. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L101)

<a id="function-function-mlc-native-module-write-data-function-write-data-writer-limits-value-depth-mlc-native-module-ml-1320431091"></a>
### _write_data

```ml
function _write_data(writer, limits, value, depth)
```

Preserve cache_codec's wire while enforcing public depth and node limits.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `writer` | `dynamic` | — | Incremental codec writer being filled. |
| `limits` | `dynamic` | — | Mutable node budget shared by the whole encoding. |
| `value` | `dynamic` | — | Primitive value or array to encode. |
| `depth` | `dynamic` | — | Current nesting depth checked against MAX_DEPTH. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L54)

<a id="function-function-mlc-native-module-append-file-function-append-file-path-metadata-mlc-native-module-ml-1654803704"></a>
### append_file

```ml
function append_file(path, metadata)
```

Write a footer after validating all data; restore the old length on failure.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `path` | `dynamic` | — | Path of the native artifact to extend. |
| `metadata` | `dynamic` | — | Data-only metadata record to encode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L146)

<a id="function-function-mlc-native-module-append-module-function-append-module-image-metadata-mlc-native-module-ml-2135222808"></a>
### append_module

```ml
function append_module(image, metadata)
```

Append one module record without changing PE/ELF virtual addresses.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `image` | `dynamic` | — | Existing PE or ELF image bytes. |
| `metadata` | `dynamic` | — | Data-only metadata record to encode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L108)

<a id="function-function-mlc-native-module-decode-data-function-decode-data-raw-mlc-native-module-ml-483174930"></a>
### decode_data

```ml
function decode_data(raw)
```

Delegate wire decoding to the shared module-image decoder.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `raw` | `dynamic` | — | Encoded payload bytes. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L89)

<a id="function-function-mlc-native-module-encode-data-function-encode-data-value-mlc-native-module-ml-621806185"></a>
### encode_data

```ml
function encode_data(value)
```

Encode only bounded portable primitive values; no executable serializer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Root data value to encode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L79)

<a id="function-function-mlc-native-module-image-target-function-image-target-image-mlc-native-module-ml-891703051"></a>
### image_target

```ml
function image_target(image)
```

Read the target identifier stored inside a module image header.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `image` | `dynamic` | — | Raw bytes of a PE DLL or ELF shared image. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L95)

<a id="function-function-mlc-native-module-import-candidates-function-import-candidates-module-name-target-mlc-native-module-ml-2126369525"></a>
### import_candidates

```ml
function import_candidates(module_name, target)
```

Target selection follows the produced program, not the compiler host OS.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `module_name` | `dynamic` | — | Dotted module identifier from the entry declarations. |
| `target` | `dynamic` | — | Compile target such as "windows-x64" or "linux-x64". |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L32)

- [mlc.native_module.Limits](Type-mlc-native-module-limits-44407575.md) — struct
<a id="constant-constant-mlc-native-module-magic-const-magic-mlnmir01-mlc-native-module-ml-1807482969"></a>
### MAGIC

```ml
const MAGIC = "MLNMIR01"
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L12)

<a id="constant-constant-mlc-native-module-max-depth-const-max-depth-128-mlc-native-module-ml-901859768"></a>
### MAX_DEPTH

```ml
const MAX_DEPTH = 128
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L15)

<a id="constant-constant-mlc-native-module-max-nodes-const-max-nodes-2000000-mlc-native-module-ml-393817569"></a>
### MAX_NODES

```ml
const MAX_NODES = 2000000
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L16)

<a id="constant-constant-mlc-native-module-max-payload-const-max-payload-67108864-mlc-native-module-ml-81821113"></a>
### MAX_PAYLOAD

```ml
const MAX_PAYLOAD = 67108864
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L14)

<a id="function-function-mlc-native-module-read-module-function-read-module-path-target-mlc-native-module-ml-1355483511"></a>
### read_module

```ml
function read_module(path, target = "")
```

Read and validate the module record appended to a shared image on disk.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `path` | `dynamic` | — | Path of the PE DLL or ELF shared object. |
| `target` | `dynamic` | <code>&#34;&#34;</code> | Optional expected target identifier used for validation. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L119)

<a id="constant-constant-mlc-native-module-version-const-version-1-mlc-native-module-ml-1666490718"></a>
### VERSION

```ml
const VERSION = 1
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/native_module.ml#L13)
