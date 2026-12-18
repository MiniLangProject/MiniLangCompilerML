# Package `mlc.pe`

[Home](README.md) · [Packages](Packages.md)

## Files

- [mlc/pe.ml](File-mlc-pe-ml-319201864.md)

## Symbols

- [`mlc.pe._bytes_from_array`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-from-array-function-bytes-from-array-arr-mlc-pe-ml-1077762051) — function
- [`mlc.pe._bytes_ljust`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-ljust-function-bytes-ljust-b-size-mlc-pe-ml-1363468897) — function
- [`mlc.pe._bytes_pad_to`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-pad-to-function-bytes-pad-to-b-size-mlc-pe-ml-863210917) — function
- [`mlc.pe._bytes_write_at`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-write-at-function-bytes-write-at-dst-offset-src-mlc-pe-ml-671643854) — function
- [`mlc.pe._export_name_before`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-export-name-before-function-export-name-before-left-right-mlc-pe-ml-995279669) — function
- [`mlc.pe._exports`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-exports-function-exports-name-exports-text-rva-base-rva-mlc-pe-ml-2115250716) — function
- [`mlc.pe._find_section_by_name`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-find-section-by-name-function-find-section-by-name-pe-name-mlc-pe-ml-696213732) — function
- [`mlc.pe._imports_get_funcs`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-imports-get-funcs-function-imports-get-funcs-imports-dll-mlc-pe-ml-734763102) — function
- [`mlc.pe._named_get`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-named-get-function-named-get-arr-name-default-value-mlc-pe-ml-1950578045) — function
- [`mlc.pe._named_set`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-named-set-function-named-set-arr-name-value-mlc-pe-ml-2095775155) — function
- [`mlc.pe._next_section_raw_addr`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-next-section-raw-addr-function-next-section-raw-addr-pe-mlc-pe-ml-1712410717) — function
- [`mlc.pe._relocation_before`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-relocation-before-function-relocation-before-left-right-mlc-pe-ml-823989583) — function
- [`mlc.pe._section_name_bytes`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-section-name-bytes-function-section-name-bytes-name-mlc-pe-ml-427745929) — function
- [`mlc.pe._utf16z`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-utf16z-function-utf16z-text-mlc-pe-ml-1643414387) — function
- [`mlc.pe._version_block`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-version-block-function-version-block-name-kind-value-children-mlc-pe-ml-464841191) — function
- [`mlc.pe._version_parts`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-version-parts-function-version-parts-version-mlc-pe-ml-817334308) — function
- [`mlc.pe.add_base_relocations`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-add-base-relocations-function-add-base-relocations-pe-relocations-mlc-pe-ml-1311838606) — function
- [`mlc.pe.add_section`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-add-section-function-add-section-pe-name-data-characteristics-mlc-pe-ml-1626907056) — function
- [`mlc.pe.add_version_resource`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-add-version-resource-function-add-version-resource-pe-metadata-mlc-pe-ml-991609342) — function
- [`mlc.pe.build`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-function-build-pe-mlc-pe-ml-176955077) — function
- [`mlc.pe.build_base_relocations`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-base-relocations-function-build-base-relocations-relocations-mlc-pe-ml-1693923785) — function
- [`mlc.pe.build_dll`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-dll-function-build-dll-text-name-exports-mlc-pe-ml-1148334479) — function
- [`mlc.pe.build_exports`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-exports-function-build-exports-name-exports-text-rva-base-rva-mlc-pe-ml-1725913524) — function
- [`mlc.pe.build_idata`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-idata-function-build-idata-imports-base-rva-mlc-pe-ml-121533309) — function
- [`mlc.pe.IatSymbol`](Type-mlc-pe-iatsymbol-1842609754.md) — struct
- [`mlc.pe.IdataResult`](Type-mlc-pe-idataresult-1462108830.md) — struct
- [`mlc.pe.IMAGE_SCN_CNT_CODE`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-image-scn-cnt-code-const-image-scn-cnt-code-32-mlc-pe-ml-233951744) — constant
- [`mlc.pe.IMAGE_SCN_CNT_INITIALIZED_DATA`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-image-scn-cnt-initialized-data-const-image-scn-cnt-initialized-data-64-mlc-pe-ml-277886275) — constant
- [`mlc.pe.IMAGE_SCN_CNT_UNINITIALIZED_DATA`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-image-scn-cnt-uninitialized-data-const-image-scn-cnt-uninitialized-data-128-mlc-pe-ml-841836798) — constant
- [`mlc.pe.ImportDll`](Type-mlc-pe-importdll-591723743.md) — struct
- [`mlc.pe.KERNEL32`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-kernel32-const-kernel32-kernel32-dll-mlc-pe-ml-177326679) — constant
- [`mlc.pe.layout`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-layout-function-layout-pe-mlc-pe-ml-1996787905) — function
- [`mlc.pe.MSVCRT`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-msvcrt-const-msvcrt-msvcrt-dll-mlc-pe-ml-1991403726) — constant
- [`mlc.pe.NamedInt`](Type-mlc-pe-namedint-1783969514.md) — struct
- [`mlc.pe.newPEBuilder`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-newpebuilder-function-newpebuilder-mlc-pe-ml-1520997444) — function
- [`mlc.pe.PEBuilder`](Type-mlc-pe-pebuilder-621220002.md) — struct
- [`mlc.pe.PESection`](Type-mlc-pe-pesection-1478081814.md) — struct
- [`mlc.pe.VERSION_RESOURCE_DATA_ENTRY`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-version-resource-data-entry-const-version-resource-data-entry-72-mlc-pe-ml-502270498) — constant
- [`mlc.pe.VERSION_RESOURCE_PAYLOAD`](File-mlc-pe-ml-319201864.md#constant-constant-mlc-pe-version-resource-payload-const-version-resource-payload-version-resource-data-entry-16-mlc-pe-ml-1946952806) — constant
