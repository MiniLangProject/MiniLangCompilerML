# `mlc.shared_runtime.ModuleConfig`

[Home](README.md) · [Source file](File-mlc-shared-runtime-ml-786874011.md)

<a id="struct-struct-mlc-shared-runtime-moduleconfig-struct-moduleconfig-mlc-shared-runtime-ml-722378925"></a>
## ModuleConfig

```ml
struct ModuleConfig
```

Configuration describing the descriptor identity of one native module.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L10)

## Members

<a id="field-field-mlc-shared-runtime-moduleconfig-api-crc32-api-crc32-mlc-shared-runtime-ml-1990165413"></a>
### api_crc32

```ml
api_crc32
```

CRC32 checksum of the module's public API identity.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L14)

<a id="field-field-mlc-shared-runtime-moduleconfig-api-crc32c-api-crc32c-mlc-shared-runtime-ml-72470519"></a>
### api_crc32c

```ml
api_crc32c
```

CRC32C checksum of the module's public API identity.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L16)

<a id="field-field-mlc-shared-runtime-moduleconfig-canonical-file-map-canonical-file-map-mlc-shared-runtime-ml-1641468653"></a>
### canonical_file_map

```ml
canonical_file_map
```

Map from source file paths to their canonical native filenames.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L18)

<a id="field-field-mlc-shared-runtime-moduleconfig-dependencies-dependencies-mlc-shared-runtime-ml-1843726927"></a>
### dependencies

```ml
dependencies
```

Native dependency identities with their ABI checksums.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L22)

<a id="field-field-mlc-shared-runtime-moduleconfig-get-symbol-get-symbol-mlc-shared-runtime-ml-634645367"></a>
### get_symbol

```ml
get_symbol
```

Export name of the module's descriptor getter function.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L12)

<a id="field-field-mlc-shared-runtime-moduleconfig-module-id-module-id-mlc-shared-runtime-ml-766123485"></a>
### module_id

```ml
module_id
```

Identifier of the module's entry record.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L20)
