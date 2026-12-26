# Metrics

[Home](README.md)

Static metrics are calculated from target-specific preprocessed MiniLang files inside the configured source roots. External imported modules, generated documentation, and excluded paths are not measured.

## Project summary

| Metric | Value |
| --- | ---: |
| Blank lines | 5929 |
| Clone groups | 1326 |
| Cognitive complexity | 34631 (maximum per function: 849) |
| Comment lines | 9814 |
| Cyclomatic complexity | 23184 (average: 9.61, maximum: 450) |
| Documentation coverage | 96.16% (4432 of 4609 documentation items) |
| Duplicated lines | 7546 (10.6%) |
| Files | 51 |
| Functions | 2412 |
| Maintainability index | 0.56 / 100 |
| Physical lines | 86932 |
| Source lines | 71199 |
| Statements | 64336 |

## Documentation coverage

Coverage is split by documentation contract so strong API summaries cannot hide undocumented parameters or data members.

| Category | Documented | Total | Coverage |
| --- | ---: | ---: | ---: |
| API declarations | 1210 | 1212 | 99.83% |
| Constants | 179 | 200 | 89.5% |
| Enum variants | 0 | 0 | 100% |
| Fields | 823 | 929 | 88.59% |
| Globals | 87 | 107 | 81.31% |
| Overall | 4432 | 4609 | 96.16% |
| Parameters | 2133 | 2161 | 98.7% |

## Halstead metrics

| Distinct operators | Distinct operands | Total operators | Total operands | Vocabulary | Length | Volume | Difficulty | Effort | Estimated defects |
| ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| 61 | 13567 | 398172 | 316479 | 13628 | 714651 | 9815221.39 | 711.48 | 6983305022.06 | 3271.74 |

## Files

| File | SLOC | Functions | Cyclomatic total / avg / max | Cognitive total / max | Duplication | Halstead volume | MI |
| --- | ---: | ---: | --- | --- | --- | ---: | ---: |
| [`mlc/__init__.ml`](File-mlc-init-ml-1795718751.md) | 2 | 0 | 0 / 0. / 0 | 0 / 0 | 0 (0%) | 24 | 83.77 |
| [`mlc/asm.ml`](File-mlc-asm-ml-1368648960.md) | 2811 | 347 | 1039 / 2.99 / 53 | 855 / 92 | 225 (8%) | 242062.16 | 0 |
| [`mlc/cache_codec.ml`](File-mlc-cache-codec-ml-1019638308.md) | 151 | 13 | 65 / 5 / 21 | 64 / 29 | 0 (0%) | 8316.47 | 16.28 |
| [`mlc/codegen/__init__.ml`](File-mlc-codegen-init-ml-1019260381.md) | 2 | 0 | 0 / 0. / 0 | 0 / 0 | 0 (0%) | 31.7 | 82.92 |
| [`mlc/codegen/codegen.ml`](File-mlc-codegen-codegen-ml-1154886880.md) | 470 | 38 | 124 / 3.26 / 11 | 99 / 12 | 6 (1.28%) | 31555.16 | 0 |
| [`mlc/codegen/codegen_builtins_alloc.ml`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md) | 2579 | 36 | 89 / 2.47 / 18 | 106 / 41 | 579 (22.45%) | 342653.02 | 0 |
| [`mlc/codegen/codegen_concurrent_gc.ml`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md) | 1290 | 23 | 69 / 3 / 13 | 52 / 17 | 148 (11.47%) | 158783.64 | 0 |
| [`mlc/codegen/codegen_core.ml`](File-mlc-codegen-codegen-core-ml-528695596.md) | 1894 | 89 | 757 / 8.51 / 141 | 845 / 140 | 165 (8.71%) | 157294.76 | 0 |
| [`mlc/codegen/codegen_expr.ml`](File-mlc-codegen-codegen-expr-ml-59843844.md) | 12736 | 217 | 4268 / 19.67 / 274 | 6833 / 643 | 1360 (10.68%) | 1613612.48 | 0 |
| [`mlc/codegen/codegen_memory.ml`](File-mlc-codegen-codegen-memory-ml-2136639668.md) | 2966 | 49 | 275 / 5.61 / 83 | 303 / 134 | 325 (10.96%) | 373587.12 | 0 |
| [`mlc/codegen/codegen_opt.ml`](File-mlc-codegen-codegen-opt-ml-1574478370.md) | 173 | 7 | 124 / 17.71 / 32 | 182 / 58 | 0 (0%) | 14312.26 | 5.4 |
| [`mlc/codegen/codegen_runtime.ml`](File-mlc-codegen-codegen-runtime-ml-1845689217.md) | 4172 | 71 | 145 / 2.04 / 37 | 148 / 102 | 658 (15.77%) | 588880.09 | 0 |
| [`mlc/codegen/codegen_scope.ml`](File-mlc-codegen-codegen-scope-ml-1124416197.md) | 1460 | 69 | 660 / 9.57 / 53 | 814 / 73 | 250 (17.12%) | 106757.73 | 0 |
| [`mlc/codegen/codegen_stmt.ml`](File-mlc-codegen-codegen-stmt-ml-1158291323.md) | 10989 | 291 | 4574 / 15.72 / 183 | 8017 / 476 | 1038 (9.45%) | 1158904.13 | 0 |
| [`mlc/codegen/codegen_threads.ml`](File-mlc-codegen-codegen-threads-ml-1261658982.md) | 1196 | 37 | 81 / 2.19 / 11 | 53 / 16 | 170 (14.21%) | 135630.59 | 0 |
| [`mlc/compiler.ml`](File-mlc-compiler-ml-344018962.md) | 7649 | 268 | 2898 / 10.81 / 225 | 4505 / 411 | 728 (9.52%) | 664309.89 | 0 |
| [`mlc/constants.ml`](File-mlc-constants-ml-1024884042.md) | 50 | 0 | 0 / 0. / 0 | 0 / 0 | 0 (0%) | 1324.03 | 41.08 |
| [`mlc/context.ml`](File-mlc-context-ml-1162383972.md) | 35 | 3 | 9 / 3 / 7 | 6 / 6 | 0 (0%) | 927.48 | 44.33 |
| [`mlc/data.ml`](File-mlc-data-ml-557434521.md) | 605 | 61 | 251 / 4.11 / 24 | 251 / 46 | 69 (11.4%) | 39926.16 | 0 |
| [`mlc/debug_info.ml`](File-mlc-debug-info-ml-1922016933.md) | 189 | 11 | 59 / 5.36 / 17 | 78 / 26 | 0 (0%) | 14873.34 | 13.19 |
| [`mlc/elf.ml`](File-mlc-elf-ml-1082822254.md) | 510 | 20 | 117 / 5.85 / 28 | 143 / 45 | 7 (1.37%) | 51305.48 | 0 |
| [`mlc/errors.ml`](File-mlc-errors-ml-1747911852.md) | 25 | 3 | 3 / 1 / 1 | 0 / 0 | 0 (0%) | 425.21 | 50.7 |
| [`mlc/frontend.ml`](File-mlc-frontend-ml-1929241497.md) | 260 | 12 | 91 / 7.58 / 38 | 112 / 63 | 36 (13.85%) | 12470.41 | 6.4 |
| [`mlc/incremental.ml`](File-mlc-incremental-ml-857733037.md) | 454 | 24 | 216 / 9 / 75 | 265 / 99 | 16 (3.52%) | 41392.06 | 0 |
| [`mlc/incremental_ast.ml`](File-mlc-incremental-ast-ml-368481696.md) | 334 | 3 | 62 / 20.67 / 58 | 62 / 60 | 12 (3.59%) | 18099.87 | 6.8 |
| [`mlc/library.ml`](File-mlc-library-ml-1834799180.md) | 704 | 19 | 230 / 12.11 / 44 | 289 / 66 | 0 (0%) | 61152.84 | 0 |
| [`mlc/library_boundary.ml`](File-mlc-library-boundary-ml-1668453795.md) | 554 | 12 | 45 / 3.75 / 8 | 48 / 13 | 0 (0%) | 59070.44 | 0.69 |
| [`mlc/library_support.ml`](File-mlc-library-support-ml-1654113476.md) | 4 | 1 | 1 / 1 / 1 | 0 / 0 | 0 (0%) | 41.51 | 75.4 |
| [`mlc/library_support_source.ml`](File-mlc-library-support-source-ml-392014762.md) | 194 | 28 | 76 / 2.71 / 7 | 57 / 10 | 0 (0%) | 9345.67 | 12.07 |
| [`mlc/library_types.ml`](File-mlc-library-types-ml-334292422.md) | 117 | 4 | 67 / 16.75 / 50 | 69 / 55 | 0 (0%) | 6511.41 | 19.17 |
| [`mlc/linux_runtime.ml`](File-mlc-linux-runtime-ml-1485387394.md) | 200 | 8 | 30 / 3.75 / 17 | 33 / 25 | 15 (7.5%) | 21142.07 | 15.49 |
| [`mlc/minilang_parser.ml`](File-mlc-minilang-parser-ml-1485036712.md) | 8236 | 285 | 3391 / 11.9 / 162 | 5596 / 365 | 546 (6.63%) | 724318.53 | 0 |
| [`mlc/minux_blob.ml`](File-mlc-minux-blob-ml-360269822.md) | 19 | 6 | 6 / 1 / 1 | 0 / 0 | 0 (0%) | 2233.29 | 47.85 |
| [`mlc/minux_runtime.ml`](File-mlc-minux-runtime-ml-1510058519.md) | 141 | 5 | 56 / 11.2 / 26 | 104 / 52 | 15 (10.64%) | 11244.9 | 17.22 |
| [`mlc/modern_lexer.ml`](File-mlc-modern-lexer-ml-1095984895.md) | 5 | 1 | 1 / 1 / 1 | 0 / 0 | 0 (0%) | 96 | 70.74 |
| [`mlc/modern_parser.ml`](File-mlc-modern-parser-ml-1030129192.md) | 18 | 5 | 5 / 1 / 1 | 0 / 0 | 0 (0%) | 644.19 | 52.28 |
| [`mlc/native_link.ml`](File-mlc-native-link-ml-1314072885.md) | 162 | 6 | 39 / 6.5 / 13 | 42 / 18 | 0 (0%) | 11472.2 | 18.13 |
| [`mlc/native_module.ml`](File-mlc-native-module-ml-1030913497.md) | 110 | 11 | 37 / 3.36 / 11 | 33 / 16 | 0 (0%) | 6418.67 | 23.83 |
| [`mlc/native_module_ast.ml`](File-mlc-native-module-ast-ml-233481180.md) | 1722 | 13 | 821 / 63.15 / 450 | 1481 / 849 | 972 (56.45%) | 220047.11 | 0 |
| [`mlc/native_module_metadata.ml`](File-mlc-native-module-metadata-ml-610307673.md) | 401 | 22 | 237 / 10.77 / 82 | 323 / 96 | 36 (8.98%) | 31911.73 | 0 |
| [`mlc/native_packing.ml`](File-mlc-native-packing-ml-215987304.md) | 644 | 23 | 361 / 15.7 / 106 | 486 / 150 | 16 (2.48%) | 65225.34 | 0 |
| [`mlc/native_semantics.ml`](File-mlc-native-semantics-ml-395883774.md) | 421 | 20 | 212 / 10.6 / 57 | 318 / 102 | 0 (0%) | 36004.99 | 0 |
| [`mlc/pack_loader_bytes.ml`](File-mlc-pack-loader-bytes-ml-1442657874.md) | 13 | 4 | 4 / 1 / 1 | 0 / 0 | 0 (0%) | 200.16 | 59.05 |
| [`mlc/packing.ml`](File-mlc-packing-ml-1689146092.md) | 228 | 10 | 120 / 12 / 46 | 160 / 62 | 0 (0%) | 19715.3 | 2.35 |
| [`mlc/pdb_info.ml`](File-mlc-pdb-info-ml-193292112.md) | 279 | 12 | 86 / 7.17 / 22 | 129 / 46 | 12 (4.3%) | 24973.26 | 4.29 |
| [`mlc/pe.ml`](File-mlc-pe-ml-319201864.md) | 642 | 26 | 148 / 5.69 / 35 | 208 / 58 | 6 (0.93%) | 44104.75 | 0 |
| [`mlc/project.ml`](File-mlc-project-ml-1332928426.md) | 967 | 53 | 476 / 8.98 / 74 | 632 / 134 | 7 (0.72%) | 78874.91 | 0 |
| [`mlc/shared_runtime.ml`](File-mlc-shared-runtime-ml-786874011.md) | 680 | 25 | 135 / 5.4 / 32 | 152 / 48 | 10 (1.47%) | 72064.53 | 0 |
| [`mlc/sysv_runtime.ml`](File-mlc-sysv-runtime-ml-545176255.md) | 231 | 3 | 43 / 14.33 / 33 | 87 / 75 | 7 (3.03%) | 16628.77 | 13.1 |
| [`mlc/tools.ml`](File-mlc-tools-ml-988451276.md) | 1498 | 116 | 579 / 4.99 / 24 | 591 / 40 | 112 (7.48%) | 97214.16 | 0 |
| [`mlc_win64.ml`](File-mlc-win64-ml-1630996773.md) | 7 | 2 | 2 / 1 / 1 | 0 / 0 | 0 (0%) | 121.84 | 66.69 |

## Functions

| Function | Location | LOC | Statements | Cyclomatic | Cognitive | Max nesting | Halstead volume | MI |
| --- | --- | ---: | ---: | ---: | ---: | ---: | ---: | ---: |
| [`__ml_lib_arguments`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-arguments-function-ml-lib-arguments-pointer-count-mlc-library-support-source-ml-29782279) | `mlc/library_support_source.ml:260` | 18 | 16 | 6 | 7 | 2 | 683.71 | 51.96 |
| [`__ml_lib_array`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-array-function-ml-lib-array-count-mlc-library-support-source-ml-630401816) | `mlc/library_support_source.ml:236` | 4 | 3 | 3 | 2 | 1 | 138.3 | 71.47 |
| [`__ml_lib_array_get`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-array-get-function-ml-lib-array-get-value-as-array-index-mlc-library-support-source-ml-651535307) | `mlc/library_support_source.ml:244` | 3 | 1 | 1 | 0 | 0 | 72.34 | 76.44 |
| [`__ml_lib_array_set`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-array-set-function-ml-lib-array-set-value-as-array-index-item-mlc-library-support-source-ml-303720198) | `mlc/library_support_source.ml:252` | 4 | 2 | 1 | 0 | 0 | 98.1 | 72.79 |
| [`__ml_lib_bool`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-bool-function-ml-lib-bool-value-as-bool-returns-bool-mlc-library-support-source-ml-1422678281) | `mlc/library_support_source.ml:160` | 3 | 1 | 1 | 0 | 0 | 43.19 | 78.01 |
| [`__ml_lib_bytes`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-bytes-function-ml-lib-bytes-pointer-count-mlc-library-support-source-ml-1326111007) | `mlc/library_support_source.ml:201` | 6 | 6 | 6 | 5 | 1 | 296.13 | 64.91 |
| [`__ml_lib_call`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-call-function-ml-lib-call-callable-count-arguments-mlc-library-support-source-ml-556299184) | `mlc/library_support_source.ml:294` | 4 | 2 | 1 | 0 | 0 | 113.3 | 72.35 |
| [`__ml_lib_clear_error`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-clear-error-synchronized-function-ml-lib-clear-error-thread-mlc-library-support-source-ml-243672227) | `mlc/library_support_source.ml:132` | 4 | 2 | 1 | 0 | 0 | 55.35 | 74.53 |
| [`__ml_lib_copy_bytes`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-copy-bytes-function-ml-lib-copy-bytes-value-as-bytes-pointer-capacity-mlc-library-support-source-ml-659495132) | `mlc/library_support_source.ml:219` | 6 | 6 | 5 | 4 | 1 | 302.86 | 64.98 |
| [`__ml_lib_copy_utf8`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-copy-utf8-function-ml-lib-copy-utf8-value-as-string-pointer-capacity-mlc-library-support-source-ml-1629459712) | `mlc/library_support_source.ml:230` | 3 | 1 | 1 | 0 | 0 | 95.18 | 75.6 |
| [`__ml_lib_error_code`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-error-code-function-ml-lib-error-code-value-mlc-library-support-source-ml-980991410) | `mlc/library_support_source.ml:186` | 4 | 3 | 2 | 1 | 1 | 76.15 | 73.42 |
| [`__ml_lib_error_message`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-error-message-function-ml-lib-error-message-value-mlc-library-support-source-ml-1212640274) | `mlc/library_support_source.ml:193` | 4 | 3 | 2 | 1 | 1 | 76.15 | 73.42 |
| [`__ml_lib_float`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-float-function-ml-lib-float-value-mlc-library-support-source-ml-1192450202) | `mlc/library_support_source.ml:152` | 4 | 3 | 3 | 2 | 1 | 137.61 | 71.49 |
| [`__ml_lib_get`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-get-synchronized-function-ml-lib-get-handle-mlc-library-support-source-ml-998853449) | `mlc/library_support_source.ml:32` | 5 | 5 | 3 | 2 | 1 | 199.69 | 68.24 |
| [`__ml_lib_identity`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-identity-function-ml-lib-identity-value-mlc-library-support-source-ml-327077362) | `mlc/library_support_source.ml:139` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`__ml_lib_integer`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-integer-function-ml-lib-integer-value-as-int-returns-int-mlc-library-support-source-ml-1930753415) | `mlc/library_support_source.ml:146` | 3 | 1 | 1 | 0 | 0 | 43.19 | 78.01 |
| [`__ml_lib_invoke`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-invoke-function-ml-lib-invoke-pointer-count-arguments-mlc-library-support-source-ml-935451465) | `mlc/library_support_source.ml:283` | 6 | 5 | 2 | 1 | 1 | 250.77 | 65.96 |
| [`__ml_lib_is_error`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-is-error-function-ml-lib-is-error-value-mlc-library-support-source-ml-120338440) | `mlc/library_support_source.ml:180` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`__ml_lib_last_error`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-last-error-synchronized-function-ml-lib-last-error-thread-mlc-library-support-source-ml-1751509655) | `mlc/library_support_source.ml:121` | 8 | 6 | 3 | 3 | 2 | 233.83 | 63.31 |
| [`__ml_lib_pin`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-pin-synchronized-function-ml-lib-pin-value-mlc-library-support-source-ml-1209885876) | `mlc/library_support_source.ml:40` | 22 | 20 | 5 | 6 | 2 | 894.82 | 49.38 |
| [`__ml_lib_release`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-release-synchronized-function-ml-lib-release-handle-mlc-library-support-source-ml-1179856667) | `mlc/library_support_source.ml:65` | 15 | 13 | 4 | 3 | 1 | 444.61 | 55.27 |
| [`__ml_lib_retain`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-retain-synchronized-function-ml-lib-retain-handle-mlc-library-support-source-ml-1113649473) | `mlc/library_support_source.ml:84` | 5 | 4 | 2 | 1 | 1 | 180.09 | 68.69 |
| [`__ml_lib_set_error`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-set-error-synchronized-function-ml-lib-set-error-thread-value-mlc-library-support-source-ml-2102482140) | `mlc/library_support_source.ml:93` | 25 | 20 | 7 | 10 | 3 | 742.77 | 48.46 |
| [`__ml_lib_size`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-size-function-ml-lib-size-value-mlc-library-support-source-ml-403823892) | `mlc/library_support_source.ml:166` | 5 | 4 | 4 | 3 | 1 | 178.38 | 68.45 |
| [`__ml_lib_start`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-start-function-ml-lib-start-mlc-library-support-source-ml-59381175) | `mlc/library_support_source.ml:11` | 7 | 4 | 2 | 1 | 1 | 108.42 | 67.05 |
| [`__ml_lib_string`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-string-function-ml-lib-string-pointer-count-mlc-library-support-source-ml-1716926085) | `mlc/library_support_source.ml:211` | 3 | 1 | 1 | 0 | 0 | 65.73 | 76.73 |
| [`__ml_lib_type`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-type-function-ml-lib-type-value-mlc-library-support-source-ml-1605210642) | `mlc/library_support_source.ml:174` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`__ml_lib_valid`](File-mlc-library-support-source-ml-392014762.md#function-function-ml-lib-valid-synchronized-function-ml-lib-valid-handle-mlc-library-support-source-ml-510943669) | `mlc/library_support_source.ml:22` | 7 | 8 | 6 | 5 | 1 | 374.44 | 62.74 |
| [`main`](File-mlc-win64-ml-1630996773.md#function-function-main-function-main-args-mlc-win64-ml-1802758867) | `mlc_win64.ml:29` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.asm._alloc_zero_bytes_keepalive`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-alloc-zero-bytes-keepalive-function-alloc-zero-bytes-keepalive-keepalive-size-mlc-asm-ml-1846823705) | `mlc/asm.ml:160` | 3 | 1 | 1 | 0 | 0 | 55.35 | 77.25 |
| [`mlc.asm._array_contains_text`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-array-contains-text-function-array-contains-text-arr-value-mlc-asm-ml-1782568426) | `mlc/asm.ml:144` | 7 | 6 | 5 | 5 | 2 | 267.19 | 63.9 |
| [`mlc.asm._byte_at`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-byte-at-function-byte-at-asm-idx-mlc-asm-ml-1250101900) | `mlc/asm.ml:537` | 31 | 25 | 24 | 41 | 5 | 1714.96 | 41.59 |
| [`mlc.asm._call_push`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-call-push-function-call-push-asm-label-mlc-asm-ml-613941761) | `mlc/asm.ml:373` | 6 | 4 | 1 | 0 | 0 | 197.65 | 66.82 |
| [`mlc.asm._chunk_count`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-chunk-count-function-chunk-count-asm-mlc-asm-ml-1851627509) | `mlc/asm.ml:618` | 6 | 5 | 2 | 1 | 1 | 229.25 | 66.23 |
| [`mlc.asm._chunk_get`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-chunk-get-function-chunk-get-asm-idx-mlc-asm-ml-1612250432) | `mlc/asm.ml:627` | 27 | 19 | 15 | 18 | 3 | 1276.9 | 45.01 |
| [`mlc.asm._chunk_push`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-chunk-push-function-chunk-push-asm-chunk-mlc-asm-ml-606385708) | `mlc/asm.ml:675` | 6 | 4 | 1 | 0 | 0 | 197.65 | 66.82 |
| [`mlc.asm._chunk_set`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-chunk-set-function-chunk-set-asm-idx-chunk-mlc-asm-ml-1543979153) | `mlc/asm.ml:657` | 15 | 12 | 2 | 1 | 1 | 503.66 | 55.16 |
| [`mlc.asm._drop_last_patch`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-drop-last-patch-function-drop-last-patch-asm-mlc-asm-ml-1532661093) | `mlc/asm.ml:609` | 6 | 4 | 1 | 0 | 0 | 177.2 | 67.15 |
| [`mlc.asm._emit`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-function-emit-asm-b-mlc-asm-ml-1930020033) | `mlc/asm.ml:800` | 25 | 23 | 6 | 7 | 2 | 925.59 | 47.93 |
| [`mlc.asm._emit32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit32-function-emit32-asm-x-mlc-asm-ml-1113740717) | `mlc/asm.ml:870` | 21 | 16 | 2 | 1 | 1 | 876.84 | 50.28 |
| [`mlc.asm._emit64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit64-function-emit64-asm-x-mlc-asm-ml-1860428419) | `mlc/asm.ml:903` | 26 | 22 | 3 | 2 | 1 | 1191.41 | 47.19 |
| [`mlc.asm._emit8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit8-function-emit8-asm-x-mlc-asm-ml-1284744155) | `mlc/asm.ml:841` | 20 | 16 | 5 | 4 | 1 | 617.34 | 51.41 |
| [`mlc.asm._emit_bin_rr`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-bin-rr-function-emit-bin-rr-asm-op-dst-src-w-mlc-asm-ml-1848370970) | `mlc/asm.ml:2149` | 9 | 8 | 3 | 2 | 1 | 461.25 | 60.13 |
| [`mlc.asm._emit_bytes_u8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-bytes-u8-function-emit-bytes-u8-v-mlc-asm-ml-1443579904) | `mlc/asm.ml:974` | 5 | 3 | 1 | 0 | 0 | 102.19 | 70.55 |
| [`mlc.asm._emit_mem_bis_tail`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-mem-bis-tail-function-emit-mem-bis-tail-asm-reg-field-base-id-index-id-scale-bits-disp-mlc-asm-ml-1836722182) | `mlc/asm.ml:1055` | 13 | 13 | 6 | 6 | 2 | 575.06 | 55.57 |
| [`mlc.asm._emit_mem_tail`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-mem-tail-function-emit-mem-tail-asm-reg-field-base-id-disp-mlc-asm-ml-1397587825) | `mlc/asm.ml:984` | 15 | 14 | 7 | 7 | 2 | 569.73 | 54.11 |
| [`mlc.asm._emit_modrm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-modrm-function-emit-modrm-asm-mod-reg-rm-mlc-asm-ml-1252926862) | `mlc/asm.ml:949` | 4 | 2 | 1 | 0 | 0 | 203.13 | 70.57 |
| [`mlc.asm._emit_rex`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-rex-function-emit-rex-asm-w-r-x-b-force-mlc-asm-ml-1575744541) | `mlc/asm.ml:939` | 7 | 4 | 3 | 2 | 1 | 408.07 | 62.88 |
| [`mlc.asm._emit_rip_indirect`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-rip-indirect-function-emit-rip-indirect-asm-modrm-slot-mlc-asm-ml-1619240550) | `mlc/asm.ml:3223` | 7 | 5 | 1 | 0 | 0 | 237.71 | 64.79 |
| [`mlc.asm._emit_rip_pointer`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-rip-pointer-function-emit-rip-pointer-asm-dst-slot-mlc-asm-ml-384219260) | `mlc/asm.ml:3233` | 10 | 9 | 2 | 1 | 1 | 498.57 | 59.03 |
| [`mlc.asm._emit_shared_store`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-shared-store-function-emit-shared-store-asm-src-slot-qword-mlc-asm-ml-566669900) | `mlc/asm.ml:3247` | 12 | 9 | 3 | 2 | 1 | 399.41 | 57.84 |
| [`mlc.asm._emit_shift_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-shift-imm8-function-emit-shift-imm8-asm-subop-reg-name-imm-w-mlc-asm-ml-2024202764) | `mlc/asm.ml:2388` | 13 | 11 | 3 | 2 | 1 | 580 | 55.95 |
| [`mlc.asm._emit_sse_rr`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-sse-rr-function-emit-sse-rr-asm-prefix1-prefix2-opcode-dst-xmm-src-xmm-mlc-asm-ml-877527765) | `mlc/asm.ml:3779` | 12 | 13 | 5 | 4 | 1 | 675.95 | 55.97 |
| [`mlc.asm._encode_mem`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-encode-mem-function-encode-mem-reg-field-base-id-disp-mlc-asm-ml-809964036) | `mlc/asm.ml:1002` | 35 | 28 | 9 | 9 | 2 | 1066.48 | 43.91 |
| [`mlc.asm._encode_mem_bis`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-encode-mem-bis-function-encode-mem-bis-reg-field-base-id-index-id-scale-disp-mlc-asm-ml-25078216) | `mlc/asm.ml:1071` | 32 | 26 | 9 | 9 | 2 | 1044.11 | 44.82 |
| [`mlc.asm._ensure_capacity`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-ensure-capacity-function-ensure-capacity-asm-need-mlc-asm-ml-710290421) | `mlc/asm.ml:713` | 17 | 18 | 10 | 9 | 1 | 803.09 | 51.47 |
| [`mlc.asm._fits_i8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-fits-i8-function-fits-i8-x-as-int-returns-bool-mlc-asm-ml-581218552) | `mlc/asm.ml:968` | 3 | 1 | 1 | 0 | 0 | 81.75 | 76.07 |
| [`mlc.asm._fmt_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-fmt-disp-function-fmt-disp-disp-mlc-asm-ml-615676156) | `mlc/asm.ml:4317` | 3 | 1 | 1 | 0 | 0 | 27 | 79.44 |
| [`mlc.asm._fmt_mem`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-fmt-mem-function-fmt-mem-base-disp-mlc-asm-ml-455923723) | `mlc/asm.ml:4323` | 3 | 1 | 1 | 0 | 0 | 36.54 | 78.52 |
| [`mlc.asm._fmt_mem_sib`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-fmt-mem-sib-function-fmt-mem-sib-base-index-reg-scale-disp-mlc-asm-ml-1478242070) | `mlc/asm.ml:4329` | 3 | 1 | 1 | 0 | 0 | 53.77 | 77.34 |
| [`mlc.asm._fold_materialized_patch_set`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-fold-materialized-patch-set-function-fold-materialized-patch-set-asm-patch-chunks-patch-tail-out-b-mlc-asm-ml-337632046) | `mlc/asm.ml:200` | 35 | 29 | 18 | 46 | 7 | 2005.5 | 40.77 |
| [`mlc.asm._format_call`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-format-call-function-format-call-name-args-kwargs-mlc-asm-ml-1522458895) | `mlc/asm.ml:4335` | 3 | 1 | 1 | 0 | 0 | 44.97 | 77.88 |
| [`mlc.asm._gc_tmp_context_offset`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-gc-tmp-context-offset-function-gc-tmp-context-offset-label-mlc-asm-ml-492348028) | `mlc/asm.ml:1233` | 11 | 17 | 9 | 8 | 1 | 394.2 | 57.9 |
| [`mlc.asm._grp1_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-grp1-imm-function-grp1-imm-asm-size-subop-rm-imm-mlc-asm-ml-1131576307) | `mlc/asm.ml:1970` | 40 | 37 | 17 | 19 | 2 | 1768.4 | 40.03 |
| [`mlc.asm._grp1_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-grp1-r8-imm8-function-grp1-r8-imm8-asm-subop-reg8-imm-mlc-asm-ml-817252349) | `mlc/asm.ml:2819` | 14 | 12 | 3 | 2 | 1 | 585.15 | 55.22 |
| [`mlc.asm._is_force_rex_8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-is-force-rex-8-inline-function-is-force-rex-8-name-as-string-returns-bool-mlc-asm-ml-1267375670) | `mlc/asm.ml:531` | 3 | 1 | 1 | 0 | 0 | 116.76 | 74.98 |
| [`mlc.asm._is_r32_name`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-is-r32-name-inline-function-is-r32-name-name-as-string-returns-bool-mlc-asm-ml-1621878838) | `mlc/asm.ml:519` | 3 | 1 | 1 | 0 | 0 | 372.92 | 71.45 |
| [`mlc.asm._is_r64_name`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-is-r64-name-inline-function-is-r64-name-name-as-string-returns-bool-mlc-asm-ml-1297484928) | `mlc/asm.ml:525` | 3 | 1 | 1 | 0 | 0 | 131.69 | 74.62 |
| [`mlc.asm._is_r8_name`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-is-r8-name-inline-function-is-r8-name-name-as-string-returns-bool-mlc-asm-ml-443070226) | `mlc/asm.ml:513` | 3 | 1 | 1 | 0 | 0 | 372.92 | 71.45 |
| [`mlc.asm._jcc_mnemonic`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jcc-mnemonic-function-jcc-mnemonic-cc-mlc-asm-ml-1301070904) | `mlc/asm.ml:4311` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.asm._keepalive_barrier`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-keepalive-barrier-function-keepalive-barrier-value-mlc-asm-ml-59488951) | `mlc/asm.ml:154` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.asm._label_index`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-label-index-function-label-index-labels-name-mlc-asm-ml-22519306) | `mlc/asm.ml:439` | 7 | 6 | 4 | 4 | 2 | 238.42 | 64.38 |
| [`mlc.asm._label_pos`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-label-pos-function-label-pos-labels-name-mlc-asm-ml-1728841002) | `mlc/asm.ml:449` | 5 | 4 | 2 | 1 | 1 | 151.62 | 69.21 |
| [`mlc.asm._label_push`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-label-push-function-label-push-asm-label-mlc-asm-ml-566373889) | `mlc/asm.ml:430` | 6 | 4 | 1 | 0 | 0 | 197.65 | 66.82 |
| [`mlc.asm._last_patch`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-last-patch-function-last-patch-asm-mlc-asm-ml-1493029077) | `mlc/asm.ml:600` | 6 | 5 | 2 | 1 | 1 | 357.23 | 64.88 |
| [`mlc.asm._materialize_buffer`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-materialize-buffer-function-materialize-buffer-asm-mlc-asm-ml-1600056139) | `mlc/asm.ml:749` | 45 | 42 | 11 | 12 | 2 | 1523.08 | 40.17 |
| [`mlc.asm._modrm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-modrm-function-modrm-mod-reg-rm-mlc-asm-ml-786224505) | `mlc/asm.ml:4299` | 3 | 1 | 1 | 0 | 0 | 82.45 | 76.04 |
| [`mlc.asm._modrm_byte`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-modrm-byte-function-modrm-byte-mod-as-int-reg-as-int-rm-as-int-returns-int-mlc-asm-ml-51179326) | `mlc/asm.ml:956` | 3 | 1 | 1 | 0 | 0 | 191.16 | 73.48 |
| [`mlc.asm._patch_push`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-patch-push-function-patch-push-asm-patch-mlc-asm-ml-1045153109) | `mlc/asm.ml:364` | 6 | 4 | 1 | 0 | 0 | 197.65 | 66.82 |
| [`mlc.asm._patches_replace`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-patches-replace-function-patches-replace-asm-patches-mlc-asm-ml-1863022165) | `mlc/asm.ml:571` | 11 | 9 | 3 | 2 | 1 | 348.39 | 59.08 |
| [`mlc.asm._peephole_trim_tail`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-peephole-trim-tail-function-peephole-trim-tail-asm-n-mlc-asm-ml-1495235887) | `mlc/asm.ml:4246` | 8 | 8 | 5 | 4 | 1 | 329.71 | 62 |
| [`mlc.asm._relax_forward_branch`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-relax-forward-branch-function-relax-forward-branch-asm-name-mlc-asm-ml-1967572062) | `mlc/asm.ml:1249` | 57 | 57 | 16 | 18 | 2 | 2752.05 | 35.46 |
| [`mlc.asm._remove_patch_at`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-remove-patch-at-function-remove-patch-at-asm-idx-mlc-asm-ml-2107070144) | `mlc/asm.ml:585` | 12 | 10 | 6 | 6 | 2 | 420 | 57.28 |
| [`mlc.asm._resolve_patch_set`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-resolve-patch-set-function-resolve-patch-set-asm-patch-chunks-patch-tail-kept-chunks-kept-tail-mlc-asm-ml-1415396307) | `mlc/asm.ml:257` | 32 | 27 | 12 | 20 | 4 | 1750.53 | 42.84 |
| [`mlc.asm._restore_materialized_chunks`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-restore-materialized-chunks-function-restore-materialized-chunks-asm-mlc-asm-ml-1366154781) | `mlc/asm.ml:684` | 25 | 28 | 12 | 12 | 2 | 1197.02 | 46.34 |
| [`mlc.asm._rex`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rex-function-rex-w-r-x-b-force-mlc-asm-ml-1532133820) | `mlc/asm.ml:4290` | 6 | 3 | 3 | 2 | 1 | 380.39 | 64.56 |
| [`mlc.asm._rid_any`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rid-any-inline-function-rid-any-name-mlc-asm-ml-492706552) | `mlc/asm.ml:457` | 53 | 89 | 53 | 92 | 2 | 2862.39 | 31.05 |
| [`mlc.asm._scale_bits`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-scale-bits-function-scale-bits-scale-mlc-asm-ml-1350604720) | `mlc/asm.ml:1044` | 7 | 9 | 5 | 4 | 1 | 224.74 | 64.43 |
| [`mlc.asm._set_chunk_byte`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-set-chunk-byte-function-set-chunk-byte-asm-idx-value-mlc-asm-ml-58383037) | `mlc/asm.ml:736` | 10 | 8 | 1 | 0 | 0 | 307.67 | 60.63 |
| [`mlc.asm._shared_slot`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shared-slot-function-shared-slot-slots-label-mlc-asm-ml-520809263) | `mlc/asm.ml:3216` | 4 | 3 | 2 | 1 | 1 | 133.44 | 71.72 |
| [`mlc.asm._sib`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sib-function-sib-scale-index-base-mlc-asm-ml-719836301) | `mlc/asm.ml:4305` | 3 | 1 | 1 | 0 | 0 | 82.45 | 76.04 |
| [`mlc.asm._sib_byte`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sib-byte-function-sib-byte-scale-as-int-index-as-int-base-as-int-returns-int-mlc-asm-ml-133039292) | `mlc/asm.ml:962` | 3 | 1 | 1 | 0 | 0 | 191.16 | 73.48 |
| [`mlc.asm._spill_before_call`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-spill-before-call-function-spill-before-call-asm-mlc-asm-ml-495611853) | `mlc/asm.ml:414` | 13 | 14 | 9 | 11 | 2 | 653.62 | 54.78 |
| [`mlc.asm._starts_with_text`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-starts-with-text-function-starts-with-text-text-prefix-mlc-asm-ml-634186839) | `mlc/asm.ml:131` | 10 | 12 | 7 | 7 | 2 | 432.66 | 58.79 |
| [`mlc.asm._track_helper_label`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-track-helper-label-function-track-helper-label-asm-label-mlc-asm-ml-656463849) | `mlc/asm.ml:382` | 25 | 25 | 14 | 19 | 4 | 1294.22 | 45.83 |
| [`mlc.asm._vex3`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vex3-function-vex3-m-w-vvvv-l-pp-r-x-b-mlc-asm-ml-1694335052) | `mlc/asm.ml:1109` | 17 | 16 | 5 | 4 | 1 | 856.73 | 51.95 |
| [`mlc.asm._xmm_id`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xmm-id-function-xmm-id-name-mlc-asm-ml-1056018291) | `mlc/asm.ml:1129` | 19 | 33 | 17 | 16 | 1 | 835.64 | 49.36 |
| [`mlc.asm._ymm_id`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-ymm-id-function-ymm-id-name-mlc-asm-ml-446720225) | `mlc/asm.ml:1151` | 19 | 33 | 17 | 16 | 1 | 835.64 | 49.36 |
| [`mlc.asm.add_debug_function`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-debug-function-function-add-debug-function-asm-first-last-name-filename-line-prologue-frame-size-mlc-asm-ml-1902312211) | `mlc/asm.ml:1379` | 5 | 4 | 3 | 2 | 1 | 323.85 | 66.77 |
| [`mlc.asm.add_patch`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-patch-function-add-patch-asm-position-label-kind-mlc-asm-ml-1666246762) | `mlc/asm.ml:897` | 3 | 1 | 1 | 0 | 0 | 99.91 | 75.46 |
| [`mlc.asm.add_r32_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-r32-imm-function-add-r32-imm-asm-reg-name-imm-mlc-asm-ml-1236754780) | `mlc/asm.ml:2105` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.add_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-r32-r32-function-add-r32-r32-asm-dst-src-mlc-asm-ml-441334020) | `mlc/asm.ml:2173` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.add_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-r64-imm-function-add-r64-imm-asm-reg-name-imm-mlc-asm-ml-526115370) | `mlc/asm.ml:2020` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.add_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-r64-imm8-function-add-r64-imm8-asm-reg-name-imm-mlc-asm-ml-1865708626) | `mlc/asm.ml:2056` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.asm.add_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-r64-r64-function-add-r64-r64-asm-dst-src-mlc-asm-ml-606237132) | `mlc/asm.ml:2163` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.add_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-r8-imm8-function-add-r8-imm8-asm-reg8-imm-mlc-asm-ml-1379506176) | `mlc/asm.ml:2854` | 1 | 1 | 1 | 0 | 0 | 78.87 | 86.58 |
| [`mlc.asm.add_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-rax-imm8-function-add-rax-imm8-asm-imm-mlc-asm-ml-1294979934) | `mlc/asm.ml:2372` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.add_rax_r10`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-rax-r10-function-add-rax-r10-asm-mlc-asm-ml-1577336883) | `mlc/asm.ml:2365` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.add_rcx_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-rcx-imm32-function-add-rcx-imm32-asm-imm-mlc-asm-ml-936260126) | `mlc/asm.ml:2525` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.add_rcx_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-rcx-imm8-function-add-rcx-imm8-asm-imm-mlc-asm-ml-1756460366) | `mlc/asm.ml:2518` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.add_rsp_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-rsp-imm32-function-add-rsp-imm32-asm-imm-mlc-asm-ml-1850344526) | `mlc/asm.ml:2555` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.add_rsp_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-add-rsp-imm8-function-add-rsp-imm8-asm-imm-mlc-asm-ml-2144943166) | `mlc/asm.ml:2540` | 4 | 3 | 2 | 1 | 1 | 105.49 | 72.43 |
| [`mlc.asm.addsd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-addsd-xmm-xmm-function-addsd-xmm-xmm-asm-dst-xmm-src-xmm-mlc-asm-ml-579743080) | `mlc/asm.ml:3804` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.align_loop`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-align-loop-function-align-loop-asm-stream-base-alignment-16-mlc-asm-ml-254130494) | `mlc/asm.ml:832` | 6 | 5 | 2 | 1 | 1 | 293.25 | 65.48 |
| [`mlc.asm.and_r32_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r32-imm-function-and-r32-imm-asm-reg-name-imm-mlc-asm-ml-1221207828) | `mlc/asm.ml:2115` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.and_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r32-r32-function-and-r32-r32-asm-dst-src-mlc-asm-ml-458899852) | `mlc/asm.ml:2198` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.and_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r64-imm-function-and-r64-imm-asm-reg-name-imm-mlc-asm-ml-292145406) | `mlc/asm.ml:2030` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.and_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r64-imm8-function-and-r64-imm8-asm-as-struct-reg-name-as-string-imm-as-int-returns-struct-mlc-asm-ml-221705171) | `mlc/asm.ml:2074` | 3 | 1 | 1 | 0 | 0 | 112 | 75.11 |
| [`mlc.asm.and_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r64-r64-function-and-r64-r64-asm-dst-src-mlc-asm-ml-1545923012) | `mlc/asm.ml:2193` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.and_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r8-imm8-function-and-r8-imm8-asm-reg8-imm-mlc-asm-ml-852967172) | `mlc/asm.ml:2839` | 1 | 1 | 1 | 0 | 0 | 78.87 | 86.58 |
| [`mlc.asm.and_r8_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-r8-r8-function-and-r8-r8-asm-dst-src-mlc-asm-ml-1341814340) | `mlc/asm.ml:2213` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.and_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-and-rax-imm8-function-and-rax-imm8-asm-imm-mlc-asm-ml-363316942) | `mlc/asm.ml:2380` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.bsf_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-bsf-r32-r32-function-bsf-r32-r32-asm-dst32-src32-mlc-asm-ml-1189041242) | `mlc/asm.ml:2948` | 14 | 15 | 5 | 4 | 1 | 635.9 | 54.7 |
| [`mlc.asm.bsf_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-bsf-r64-r64-function-bsf-r64-r64-asm-dst-src-mlc-asm-ml-972401228) | `mlc/asm.ml:2986` | 10 | 9 | 3 | 2 | 1 | 509.48 | 58.83 |
| [`mlc.asm.bsr_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-bsr-r32-r32-function-bsr-r32-r32-asm-dst32-src32-mlc-asm-ml-869848634) | `mlc/asm.ml:2967` | 14 | 15 | 5 | 4 | 1 | 635.9 | 54.7 |
| [`mlc.asm.bsr_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-bsr-r64-r64-function-bsr-r64-r64-asm-dst-src-mlc-asm-ml-109314676) | `mlc/asm.ml:3001` | 10 | 9 | 3 | 2 | 1 | 509.48 | 58.83 |
| [`mlc.asm.bt_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-bt-r64-r64-function-bt-r64-r64-asm-value-index-mlc-asm-ml-1825960186) | `mlc/asm.ml:3696` | 9 | 8 | 3 | 2 | 1 | 466.15 | 60.1 |
| [`mlc.asm.bts_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-bts-r64-r64-function-bts-r64-r64-asm-dst-index-mlc-asm-ml-792663558) | `mlc/asm.ml:3682` | 9 | 8 | 3 | 2 | 1 | 466.15 | 60.1 |
| [`mlc.asm.call`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-call-function-call-asm-label-mlc-asm-ml-332714073) | `mlc/asm.ml:1599` | 17 | 13 | 4 | 4 | 2 | 599.09 | 53.17 |
| [`mlc.asm.call_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-call-membase-disp-function-call-membase-disp-asm-base-disp-mlc-asm-ml-677240064) | `mlc/asm.ml:1630` | 9 | 8 | 2 | 1 | 1 | 365.36 | 60.97 |
| [`mlc.asm.call_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-call-rax-function-call-rax-asm-mlc-asm-ml-1240620053) | `mlc/asm.ml:1619` | 6 | 4 | 1 | 0 | 0 | 114.71 | 68.47 |
| [`mlc.asm.call_rip_qword`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-call-rip-qword-function-call-rip-qword-asm-label-mlc-asm-ml-1481692961) | `mlc/asm.ml:1643` | 9 | 7 | 1 | 0 | 0 | 272.32 | 62 |
| [`mlc.asm.clear_calls`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-clear-calls-function-clear-calls-asm-mlc-asm-ml-319950115) | `mlc/asm.ml:342` | 5 | 3 | 1 | 0 | 0 | 77.71 | 71.38 |
| [`mlc.asm.clear_tracked_helpers`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-clear-tracked-helpers-function-clear-tracked-helpers-asm-mlc-asm-ml-805444525) | `mlc/asm.ml:350` | 5 | 3 | 1 | 0 | 0 | 100 | 70.61 |
| [`mlc.asm.cmovcc_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmovcc-r64-r64-function-cmovcc-r64-r64-asm-cc-dst-src-mlc-asm-ml-1177137476) | `mlc/asm.ml:2241` | 15 | 14 | 6 | 5 | 1 | 697.17 | 53.63 |
| [`mlc.asm.cmp_membase_disp_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-membase-disp-imm8-function-cmp-membase-disp-imm8-asm-base-disp-imm-mlc-asm-ml-492106309) | `mlc/asm.ml:2915` | 9 | 8 | 2 | 1 | 1 | 384.59 | 60.81 |
| [`mlc.asm.cmp_r32_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r32-imm-function-cmp-r32-imm-asm-reg-name-imm-mlc-asm-ml-45694778) | `mlc/asm.ml:2130` | 6 | 3 | 2 | 1 | 1 | 166.8 | 67.2 |
| [`mlc.asm.cmp_r32_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r32-imm32-function-cmp-r32-imm32-asm-reg-name-imm-mlc-asm-ml-1636248900) | `mlc/asm.ml:2140` | 1 | 1 | 1 | 0 | 0 | 69.19 | 86.98 |
| [`mlc.asm.cmp_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r32-r32-function-cmp-r32-r32-asm-left-right-mlc-asm-ml-211470546) | `mlc/asm.ml:2229` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.cmp_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r64-imm-function-cmp-r64-imm-asm-reg-name-imm-mlc-asm-ml-1783015044) | `mlc/asm.ml:2045` | 6 | 3 | 2 | 1 | 1 | 166.8 | 67.2 |
| [`mlc.asm.cmp_r64_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r64-imm32-function-cmp-r64-imm32-asm-reg-name-imm-mlc-asm-ml-1486450838) | `mlc/asm.ml:2145` | 1 | 1 | 1 | 0 | 0 | 69.19 | 86.98 |
| [`mlc.asm.cmp_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r64-imm8-function-cmp-r64-imm8-asm-as-struct-reg-name-as-string-imm-as-int-returns-struct-mlc-asm-ml-1127591647) | `mlc/asm.ml:2097` | 3 | 1 | 1 | 0 | 0 | 112 | 75.11 |
| [`mlc.asm.cmp_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r64-r64-function-cmp-r64-r64-asm-left-right-mlc-asm-ml-502250) | `mlc/asm.ml:2224` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.cmp_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r8-imm8-function-cmp-r8-imm8-asm-reg8-imm-mlc-asm-ml-921352058) | `mlc/asm.ml:2865` | 6 | 3 | 2 | 1 | 1 | 155.32 | 67.41 |
| [`mlc.asm.cmp_r8_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-r8-membase-disp-function-cmp-r8-membase-disp-asm-reg8-base-disp-mlc-asm-ml-1368943660) | `mlc/asm.ml:2896` | 13 | 14 | 5 | 4 | 1 | 634.25 | 55.41 |
| [`mlc.asm.cmp_rax_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-rax-imm32-function-cmp-rax-imm32-asm-imm-mlc-asm-ml-819904964) | `mlc/asm.ml:2491` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.cmp_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-rax-imm8-function-cmp-rax-imm8-asm-as-struct-imm-as-int-returns-struct-mlc-asm-ml-1064240996) | `mlc/asm.ml:2484` | 3 | 1 | 1 | 0 | 0 | 93.77 | 75.65 |
| [`mlc.asm.cmp_rax_r10`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cmp-rax-r10-function-cmp-rax-r10-asm-mlc-asm-ml-478965601) | `mlc/asm.ml:2476` | 3 | 1 | 1 | 0 | 0 | 55.35 | 77.25 |
| [`mlc.asm.cpuid`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cpuid-function-cpuid-asm-mlc-asm-ml-960815007) | `mlc/asm.ml:3762` | 5 | 3 | 1 | 0 | 0 | 89.62 | 70.95 |
| [`mlc.asm.cqo`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cqo-function-cqo-asm-mlc-asm-ml-246911879) | `mlc/asm.ml:3648` | 5 | 3 | 1 | 0 | 0 | 128.93 | 69.84 |
| [`mlc.asm.crc32_r32_membase_disp8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-crc32-r32-membase-disp8-function-crc32-r32-membase-disp8-asm-dst32-base-disp-mlc-asm-ml-719330366) | `mlc/asm.ml:3105` | 13 | 13 | 4 | 3 | 1 | 682.44 | 55.32 |
| [`mlc.asm.crc32_r64_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-crc32-r64-membase-disp-function-crc32-r64-membase-disp-asm-dst64-base-disp-mlc-asm-ml-1760457167) | `mlc/asm.ml:3087` | 12 | 11 | 3 | 2 | 1 | 575.06 | 56.73 |
| [`mlc.asm.cvtsd2ss_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cvtsd2ss-xmm-xmm-function-cvtsd2ss-xmm-xmm-asm-dst-src-mlc-asm-ml-302972442) | `mlc/asm.ml:4114` | 11 | 10 | 3 | 2 | 1 | 525.14 | 57.83 |
| [`mlc.asm.cvtsi2sd_xmm_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cvtsi2sd-xmm-r64-function-cvtsi2sd-xmm-r64-asm-dst-xmm-src-reg-mlc-asm-ml-1035364584) | `mlc/asm.ml:3931` | 11 | 10 | 3 | 2 | 1 | 530 | 57.8 |
| [`mlc.asm.cvtss2sd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cvtss2sd-xmm-xmm-function-cvtss2sd-xmm-xmm-asm-dst-src-mlc-asm-ml-977744022) | `mlc/asm.ml:4130` | 11 | 10 | 3 | 2 | 1 | 525.14 | 57.83 |
| [`mlc.asm.cvttsd2si_r64_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-cvttsd2si-r64-xmm-function-cvttsd2si-r64-xmm-asm-dst-reg-src-xmm-mlc-asm-ml-1942516160) | `mlc/asm.ml:3947` | 11 | 10 | 3 | 2 | 1 | 530 | 57.8 |
| [`mlc.asm.dec_membase_disp_qword`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-dec-membase-disp-qword-function-dec-membase-disp-qword-asm-base-disp-mlc-asm-ml-1642462268) | `mlc/asm.ml:3184` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.dec_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-dec-r32-function-dec-r32-asm-reg-name-mlc-asm-ml-1829827573) | `mlc/asm.ml:3158` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.dec_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-dec-r64-function-dec-r64-asm-reg-name-mlc-asm-ml-342211095) | `mlc/asm.ml:3134` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.disable_listing`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-disable-listing-function-disable-listing-asm-mlc-asm-ml-1312507739) | `mlc/asm.ml:4267` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.asm.div_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-div-r64-function-div-r64-asm-reg-name-mlc-asm-ml-806295681) | `mlc/asm.ml:3669` | 8 | 7 | 2 | 1 | 1 | 332.84 | 62.37 |
| [`mlc.asm.divsd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-divsd-xmm-xmm-function-divsd-xmm-xmm-asm-dst-xmm-src-xmm-mlc-asm-ml-788105124) | `mlc/asm.ml:3828` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.emit`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-function-emit-asm-b-mlc-asm-ml-892766301) | `mlc/asm.ml:1174` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.emit32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit32-function-emit32-asm-x-mlc-asm-ml-875885211) | `mlc/asm.ml:1188` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.emit64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit64-function-emit64-asm-x-mlc-asm-ml-1942395999) | `mlc/asm.ml:1195` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.emit8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit8-function-emit8-asm-x-mlc-asm-ml-1396847481) | `mlc/asm.ml:1181` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.emit_placeholder`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-emit-placeholder-function-emit-placeholder-asm-text-mlc-asm-ml-1552718002) | `mlc/asm.ml:4349` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.asm.enable_listing`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-enable-listing-function-enable-listing-asm-path-show-addr-show-bytes-show-text-mlc-asm-ml-429631043) | `mlc/asm.ml:4261` | 3 | 1 | 1 | 0 | 0 | 60.94 | 76.96 |
| [`mlc.asm.finalize`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-finalize-function-finalize-asm-mlc-asm-ml-1223055845) | `mlc/asm.ml:1387` | 37 | 30 | 12 | 21 | 3 | 1969.31 | 41.11 |
| [`mlc.asm.get_calls`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-get-calls-function-get-calls-asm-mlc-asm-ml-1257997533) | `mlc/asm.ml:327` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.asm.get_labels`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-get-labels-function-get-labels-asm-mlc-asm-ml-1671839357) | `mlc/asm.ml:333` | 6 | 3 | 3 | 2 | 1 | 203.56 | 66.46 |
| [`mlc.asm.get_patches`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-get-patches-function-get-patches-asm-mlc-asm-ml-1802592391) | `mlc/asm.ml:181` | 16 | 10 | 5 | 6 | 2 | 722.42 | 53.04 |
| [`mlc.asm.get_tracked_helpers`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-get-tracked-helpers-function-get-tracked-helpers-asm-mlc-asm-ml-233960775) | `mlc/asm.ml:358` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.asm.gpr`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-gpr-function-gpr-name-mlc-asm-ml-897082947) | `mlc/asm.ml:4273` | 14 | 9 | 4 | 3 | 1 | 403.82 | 56.21 |
| [`mlc.asm.idiv_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-idiv-r64-function-idiv-r64-asm-reg-name-mlc-asm-ml-772090109) | `mlc/asm.ml:3657` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.imul_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-imul-r64-r64-function-imul-r64-r64-asm-dst-src-mlc-asm-ml-107696754) | `mlc/asm.ml:3613` | 10 | 9 | 3 | 2 | 1 | 480.88 | 59 |
| [`mlc.asm.imul_r64_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-imul-r64-r64-imm-function-imul-r64-r64-imm-asm-dst-src-imm-mlc-asm-ml-2034570803) | `mlc/asm.ml:3629` | 16 | 14 | 5 | 4 | 1 | 766.2 | 52.86 |
| [`mlc.asm.inc_membase_disp_qword`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-inc-membase-disp-qword-function-inc-membase-disp-qword-asm-base-disp-mlc-asm-ml-2113439912) | `mlc/asm.ml:3171` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.inc_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-inc-r32-function-inc-r32-asm-reg-name-mlc-asm-ml-1991958713) | `mlc/asm.ml:3146` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.inc_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-inc-r64-function-inc-r64-asm-reg-name-mlc-asm-ml-1857234975) | `mlc/asm.ml:3122` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.ja`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-ja-function-ja-asm-label-mlc-asm-ml-1629144245) | `mlc/asm.ml:1590` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jae`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jae-function-jae-asm-label-mlc-asm-ml-103205741) | `mlc/asm.ml:1594` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jb`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jb-function-jb-asm-label-mlc-asm-ml-328316909) | `mlc/asm.ml:1582` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jbe`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jbe-function-jbe-asm-label-mlc-asm-ml-180839243) | `mlc/asm.ml:1586` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jcc`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jcc-function-jcc-asm-cc-label-mlc-asm-ml-225047267) | `mlc/asm.ml:1492` | 50 | 63 | 27 | 28 | 2 | 2969.96 | 34.99 |
| [`mlc.asm.je`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-je-function-je-asm-label-mlc-asm-ml-604694101) | `mlc/asm.ml:1550` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jg`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jg-function-jg-asm-label-mlc-asm-ml-783503489) | `mlc/asm.ml:1574` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jge`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jge-function-jge-asm-label-mlc-asm-ml-761932241) | `mlc/asm.ml:1578` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jl`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jl-function-jl-asm-label-mlc-asm-ml-481496257) | `mlc/asm.ml:1566` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jle`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jle-function-jle-asm-label-mlc-asm-ml-257641171) | `mlc/asm.ml:1570` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jmp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jmp-function-jmp-asm-label-mlc-asm-ml-1247247907) | `mlc/asm.ml:1434` | 40 | 34 | 18 | 25 | 4 | 2102.34 | 39.37 |
| [`mlc.asm.jmp_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jmp-r64-function-jmp-r64-asm-reg-mlc-asm-ml-1944190845) | `mlc/asm.ml:1479` | 8 | 7 | 2 | 1 | 1 | 332.84 | 62.37 |
| [`mlc.asm.jne`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jne-function-jne-asm-label-mlc-asm-ml-532552035) | `mlc/asm.ml:1558` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jnz`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jnz-function-jnz-asm-label-mlc-asm-ml-1967950889) | `mlc/asm.ml:1562` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.jz`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-jz-function-jz-asm-label-mlc-asm-ml-201224317) | `mlc/asm.ml:1554` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.lea_r11_rip`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-r11-rip-function-lea-r11-rip-asm-label-mlc-asm-ml-1655740875) | `mlc/asm.ml:1718` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.lea_r64_mem_bis`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-r64-mem-bis-function-lea-r64-mem-bis-asm-dst-base-index-reg-scale-disp-mlc-asm-ml-26051556) | `mlc/asm.ml:3557` | 14 | 15 | 6 | 5 | 1 | 781.89 | 53.93 |
| [`mlc.asm.lea_r64_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-r64-membase-disp-function-lea-r64-membase-disp-asm-dst-base-disp-mlc-asm-ml-613633253) | `mlc/asm.ml:2775` | 11 | 11 | 4 | 3 | 1 | 489.31 | 57.91 |
| [`mlc.asm.lea_r64_rip`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-r64-rip-function-lea-r64-rip-asm-dst-label-mlc-asm-ml-859437180) | `mlc/asm.ml:1670` | 14 | 15 | 4 | 3 | 1 | 781.38 | 54.2 |
| [`mlc.asm.lea_r8_rip`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-r8-rip-function-lea-r8-rip-asm-label-mlc-asm-ml-524136109) | `mlc/asm.ml:1704` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.lea_r9_rip`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-r9-rip-function-lea-r9-rip-asm-label-mlc-asm-ml-1511291985) | `mlc/asm.ml:1711` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.lea_rax_rip`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-rax-rip-function-lea-rax-rip-asm-as-struct-label-as-string-returns-struct-mlc-asm-ml-1441810659) | `mlc/asm.ml:1690` | 3 | 1 | 1 | 0 | 0 | 93.77 | 75.65 |
| [`mlc.asm.lea_rdx_rip`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lea-rdx-rip-function-lea-rdx-rip-asm-label-mlc-asm-ml-2075327575) | `mlc/asm.ml:1697` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.leave`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-leave-function-leave-asm-mlc-asm-ml-1220138275) | `mlc/asm.ml:1662` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.asm.lock_cmpxchg_membase_disp_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lock-cmpxchg-membase-disp-r32-function-lock-cmpxchg-membase-disp-r32-asm-base-disp-src-mlc-asm-ml-2099308470) | `mlc/asm.ml:2664` | 13 | 13 | 4 | 3 | 1 | 579.61 | 55.81 |
| [`mlc.asm.lock_cmpxchg_membase_disp_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-lock-cmpxchg-membase-disp-r64-function-lock-cmpxchg-membase-disp-r64-asm-base-disp-src-mlc-asm-ml-1265994932) | `mlc/asm.ml:2683` | 13 | 13 | 4 | 3 | 1 | 579.61 | 55.81 |
| [`mlc.asm.mark`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mark-function-mark-asm-name-mlc-asm-ml-1003268770) | `mlc/asm.ml:1313` | 39 | 33 | 19 | 27 | 4 | 2011.86 | 39.61 |
| [`mlc.asm.mark_debug_location`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mark-debug-location-function-mark-debug-location-asm-filename-line-function-name-mlc-asm-ml-1071586746) | `mlc/asm.ml:1361` | 8 | 7 | 5 | 4 | 1 | 449.78 | 61.05 |
| [`mlc.asm.materialize`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-materialize-function-materialize-asm-mlc-asm-ml-1305979579) | `mlc/asm.ml:864` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.asm.materialize_and_fold_local_patches`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-materialize-and-fold-local-patches-function-materialize-and-fold-local-patches-asm-mlc-asm-ml-1626421277) | `mlc/asm.ml:238` | 14 | 12 | 1 | 0 | 0 | 532.55 | 55.77 |
| [`mlc.asm.mov_eax_rip_dword`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-eax-rip-dword-function-mov-eax-rip-dword-asm-label-mlc-asm-ml-628017397) | `mlc/asm.ml:3263` | 13 | 10 | 2 | 1 | 1 | 470 | 56.72 |
| [`mlc.asm.mov_gs_qword_28_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-gs-qword-28-rax-function-mov-gs-qword-28-rax-asm-mlc-asm-ml-61670697) | `mlc/asm.ml:1225` | 5 | 4 | 2 | 1 | 1 | 253.82 | 67.65 |
| [`mlc.asm.mov_mem_bis_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-mem-bis-r32-function-mov-mem-bis-r32-asm-base-index-reg-scale-disp-src-mlc-asm-ml-1479592515) | `mlc/asm.ml:3534` | 14 | 15 | 6 | 5 | 1 | 781.89 | 53.93 |
| [`mlc.asm.mov_mem_bis_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-mem-bis-r64-function-mov-mem-bis-r64-asm-base-index-reg-scale-disp-src-mlc-asm-ml-1183844457) | `mlc/asm.ml:3488` | 14 | 15 | 6 | 5 | 1 | 781.89 | 53.93 |
| [`mlc.asm.mov_membase_disp_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-membase-disp-imm32-function-mov-membase-disp-imm32-asm-base-disp-imm-qword-mlc-asm-ml-1249385460) | `mlc/asm.ml:2743` | 11 | 11 | 3 | 2 | 1 | 456.34 | 58.26 |
| [`mlc.asm.mov_membase_disp_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-membase-disp-imm8-function-mov-membase-disp-imm8-asm-base-disp-imm-mlc-asm-ml-1208277533) | `mlc/asm.ml:2760` | 9 | 8 | 2 | 1 | 1 | 380.39 | 60.85 |
| [`mlc.asm.mov_membase_disp_r16`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-membase-disp-r16-function-mov-membase-disp-r16-asm-base-disp-src-mlc-asm-ml-1342382338) | `mlc/asm.ml:2649` | 9 | 8 | 3 | 2 | 1 | 470.65 | 60.07 |
| [`mlc.asm.mov_membase_disp_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-membase-disp-r32-function-mov-membase-disp-r32-asm-base-disp-src-mlc-asm-ml-685623958) | `mlc/asm.ml:2615` | 11 | 11 | 4 | 3 | 1 | 489.31 | 57.91 |
| [`mlc.asm.mov_membase_disp_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-membase-disp-r64-function-mov-membase-disp-r64-asm-base-disp-src-mlc-asm-ml-458693250) | `mlc/asm.ml:2581` | 11 | 11 | 4 | 3 | 1 | 489.31 | 57.91 |
| [`mlc.asm.mov_membase_disp_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-membase-disp-r8-function-mov-membase-disp-r8-asm-base-disp-src-mlc-asm-ml-1028143956) | `mlc/asm.ml:2723` | 13 | 14 | 5 | 4 | 1 | 634.25 | 55.41 |
| [`mlc.asm.mov_qword_ptr_rsp20_rax_zero`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-qword-ptr-rsp20-rax-zero-function-mov-qword-ptr-rsp20-rax-zero-asm-mlc-asm-ml-367685549) | `mlc/asm.ml:3208` | 5 | 3 | 1 | 0 | 0 | 121.11 | 70.03 |
| [`mlc.asm.mov_r10_gs_qword_28`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r10-gs-qword-28-function-mov-r10-gs-qword-28-asm-mlc-asm-ml-1215678217) | `mlc/asm.ml:1217` | 5 | 4 | 2 | 1 | 1 | 253.82 | 67.65 |
| [`mlc.asm.mov_r10_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r10-rax-function-mov-r10-rax-asm-mlc-asm-ml-1449439221) | `mlc/asm.ml:2352` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_r11_gs_qword_28`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r11-gs-qword-28-function-mov-r11-gs-qword-28-asm-mlc-asm-ml-1509164471) | `mlc/asm.ml:1209` | 5 | 4 | 2 | 1 | 1 | 253.82 | 67.65 |
| [`mlc.asm.mov_r11_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r11-rax-function-mov-r11-rax-asm-mlc-asm-ml-1397694019) | `mlc/asm.ml:2355` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_r16_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r16-membase-disp-function-mov-r16-membase-disp-asm-dst-base-disp-mlc-asm-ml-270433701) | `mlc/asm.ml:2633` | 9 | 8 | 3 | 2 | 1 | 470.65 | 60.07 |
| [`mlc.asm.mov_r32_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r32-imm32-function-mov-r32-imm32-asm-dst-imm-mlc-asm-ml-169497319) | `mlc/asm.ml:1840` | 10 | 8 | 3 | 2 | 1 | 350.94 | 59.96 |
| [`mlc.asm.mov_r32_mem_bis`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r32-mem-bis-function-mov-r32-mem-bis-asm-dst-base-index-reg-scale-disp-mlc-asm-ml-1049579638) | `mlc/asm.ml:3511` | 14 | 15 | 6 | 5 | 1 | 781.89 | 53.93 |
| [`mlc.asm.mov_r32_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r32-membase-disp-function-mov-r32-membase-disp-asm-dst-base-disp-mlc-asm-ml-1325186121) | `mlc/asm.ml:2598` | 11 | 11 | 4 | 3 | 1 | 489.31 | 57.91 |
| [`mlc.asm.mov_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r32-r32-function-mov-r32-r32-asm-dst-src-mlc-asm-ml-1598840574) | `mlc/asm.ml:1940` | 10 | 10 | 4 | 3 | 1 | 485.78 | 58.84 |
| [`mlc.asm.mov_r64_imm64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r64-imm64-function-mov-r64-imm64-asm-dst-imm-mlc-asm-ml-1310864951) | `mlc/asm.ml:1811` | 24 | 21 | 6 | 5 | 1 | 1039.37 | 47.96 |
| [`mlc.asm.mov_r64_mem_bis`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r64-mem-bis-function-mov-r64-mem-bis-asm-dst-base-index-reg-scale-disp-mlc-asm-ml-142204508) | `mlc/asm.ml:3465` | 14 | 15 | 6 | 5 | 1 | 781.89 | 53.93 |
| [`mlc.asm.mov_r64_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r64-membase-disp-function-mov-r64-membase-disp-asm-dst-base-disp-mlc-asm-ml-1782241665) | `mlc/asm.ml:2564` | 11 | 11 | 4 | 3 | 1 | 489.31 | 57.91 |
| [`mlc.asm.mov_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r64-r64-function-mov-r64-r64-asm-dst-src-mlc-asm-ml-148248406) | `mlc/asm.ml:1925` | 10 | 10 | 4 | 3 | 1 | 485.78 | 58.84 |
| [`mlc.asm.mov_r64_tagged_int`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r64-tagged-int-function-mov-r64-tagged-int-asm-dst-value-mlc-asm-ml-1688631105) | `mlc/asm.ml:1863` | 8 | 5 | 3 | 2 | 1 | 359.05 | 62.01 |
| [`mlc.asm.mov_r64_u64_hi_lo_exact`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r64-u64-hi-lo-exact-function-mov-r64-u64-hi-lo-exact-asm-dst-hi32-lo32-mlc-asm-ml-1052138660) | `mlc/asm.ml:1888` | 9 | 8 | 2 | 1 | 1 | 398.35 | 60.71 |
| [`mlc.asm.mov_r8_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r8-membase-disp-function-mov-r8-membase-disp-asm-dst-base-disp-mlc-asm-ml-738477459) | `mlc/asm.ml:2704` | 13 | 14 | 5 | 4 | 1 | 634.25 | 55.41 |
| [`mlc.asm.mov_r8_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r8-r8-function-mov-r8-r8-asm-dst-src-mlc-asm-ml-414949710) | `mlc/asm.ml:1955` | 12 | 13 | 6 | 5 | 1 | 687.32 | 55.79 |
| [`mlc.asm.mov_r8d_edx`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r8d-edx-function-mov-r8d-edx-asm-mlc-asm-ml-1968024003) | `mlc/asm.ml:3202` | 3 | 1 | 1 | 0 | 0 | 55.35 | 77.25 |
| [`mlc.asm.mov_r8d_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r8d-imm32-function-mov-r8d-imm32-asm-imm-mlc-asm-ml-740310858) | `mlc/asm.ml:1917` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.mov_r9d_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-r9d-imm32-function-mov-r9d-imm32-asm-imm-mlc-asm-ml-1767898340) | `mlc/asm.ml:3196` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.mov_rax_gs_qword_28`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-gs-qword-28-function-mov-rax-gs-qword-28-asm-mlc-asm-ml-142508073) | `mlc/asm.ml:1201` | 5 | 4 | 2 | 1 | 1 | 253.82 | 67.65 |
| [`mlc.asm.mov_rax_imm64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-imm64-function-mov-rax-imm64-asm-as-struct-imm-as-int-returns-struct-mlc-asm-ml-1640675460) | `mlc/asm.ml:1855` | 3 | 1 | 1 | 0 | 0 | 93.77 | 75.65 |
| [`mlc.asm.mov_rax_r10`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-r10-function-mov-rax-r10-asm-mlc-asm-ml-1093562805) | `mlc/asm.ml:2358` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_rax_r11`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-r11-function-mov-rax-r11-asm-mlc-asm-ml-1630066275) | `mlc/asm.ml:2361` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_rax_rip_qword`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-rip-qword-function-mov-rax-rip-qword-asm-label-mlc-asm-ml-1876247681) | `mlc/asm.ml:3294` | 22 | 18 | 3 | 2 | 1 | 851.85 | 49.79 |
| [`mlc.asm.mov_rax_rsp_disp32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-rsp-disp32-function-mov-rax-rsp-disp32-asm-as-struct-disp-as-int-returns-struct-mlc-asm-ml-1973125325) | `mlc/asm.ml:2805` | 3 | 1 | 1 | 0 | 0 | 104 | 75.33 |
| [`mlc.asm.mov_rax_rsp_disp8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-rsp-disp8-function-mov-rax-rsp-disp8-asm-disp-mlc-asm-ml-49401983) | `mlc/asm.ml:2790` | 3 | 1 | 1 | 0 | 0 | 71.7 | 76.47 |
| [`mlc.asm.mov_rax_tagged_int`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-tagged-int-function-mov-rax-tagged-int-asm-as-struct-value-as-int-returns-struct-mlc-asm-ml-1077351336) | `mlc/asm.ml:1879` | 3 | 1 | 1 | 0 | 0 | 93.77 | 75.65 |
| [`mlc.asm.mov_rax_u64_hi_lo_exact`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rax-u64-hi-lo-exact-function-mov-rax-u64-hi-lo-exact-asm-hi32-lo32-mlc-asm-ml-695477375) | `mlc/asm.ml:1902` | 3 | 1 | 1 | 0 | 0 | 78.87 | 76.18 |
| [`mlc.asm.mov_rbp_rsp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rbp-rsp-function-mov-rbp-rsp-asm-mlc-asm-ml-1836418983) | `mlc/asm.ml:1803` | 3 | 1 | 1 | 0 | 0 | 55.35 | 77.25 |
| [`mlc.asm.mov_rbx_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rbx-rax-function-mov-rbx-rax-asm-mlc-asm-ml-1330816591) | `mlc/asm.ml:2343` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_rcx_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rcx-imm32-function-mov-rcx-imm32-asm-as-struct-imm-as-int-returns-struct-mlc-asm-ml-414152510) | `mlc/asm.ml:1910` | 3 | 1 | 1 | 0 | 0 | 93.77 | 75.65 |
| [`mlc.asm.mov_rcx_rbx`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rcx-rbx-function-mov-rcx-rbx-asm-mlc-asm-ml-1629593247) | `mlc/asm.ml:2346` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_rdx_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rdx-rax-function-mov-rdx-rax-asm-mlc-asm-ml-1191991607) | `mlc/asm.ml:2349` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.mov_rdx_rip_qword`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rdx-rip-qword-function-mov-rdx-rip-qword-asm-label-mlc-asm-ml-141231447) | `mlc/asm.ml:3320` | 22 | 18 | 3 | 2 | 1 | 851.85 | 49.79 |
| [`mlc.asm.mov_rip_dword_eax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rip-dword-eax-function-mov-rip-dword-eax-asm-label-mlc-asm-ml-641073653) | `mlc/asm.ml:3280` | 10 | 9 | 2 | 1 | 1 | 416.15 | 59.58 |
| [`mlc.asm.mov_rip_qword_r11`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rip-qword-r11-function-mov-rip-qword-r11-asm-label-mlc-asm-ml-457063355) | `mlc/asm.ml:3392` | 19 | 17 | 3 | 2 | 1 | 803.46 | 51.36 |
| [`mlc.asm.mov_rip_qword_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rip-qword-r8-function-mov-rip-qword-r8-asm-label-mlc-asm-ml-381099973) | `mlc/asm.ml:3415` | 19 | 17 | 3 | 2 | 1 | 803.46 | 51.36 |
| [`mlc.asm.mov_rip_qword_r9`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rip-qword-r9-function-mov-rip-qword-r9-asm-label-mlc-asm-ml-1250695393) | `mlc/asm.ml:3438` | 19 | 17 | 3 | 2 | 1 | 803.46 | 51.36 |
| [`mlc.asm.mov_rip_qword_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rip-qword-rax-function-mov-rip-qword-rax-asm-label-mlc-asm-ml-52223953) | `mlc/asm.ml:3346` | 19 | 17 | 3 | 2 | 1 | 803.46 | 51.36 |
| [`mlc.asm.mov_rip_qword_rdx`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rip-qword-rdx-function-mov-rip-qword-rdx-asm-label-mlc-asm-ml-148857199) | `mlc/asm.ml:3369` | 19 | 17 | 3 | 2 | 1 | 803.46 | 51.36 |
| [`mlc.asm.mov_rsp_disp32_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rsp-disp32-rax-function-mov-rsp-disp32-rax-asm-as-struct-disp-as-int-returns-struct-mlc-asm-ml-1597720757) | `mlc/asm.ml:2813` | 3 | 1 | 1 | 0 | 0 | 104 | 75.33 |
| [`mlc.asm.mov_rsp_disp8_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mov-rsp-disp8-rax-function-mov-rsp-disp8-rax-asm-disp-mlc-asm-ml-1247760079) | `mlc/asm.ml:2797` | 3 | 1 | 1 | 0 | 0 | 71.7 | 76.47 |
| [`mlc.asm.movapd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movapd-xmm-xmm-function-movapd-xmm-xmm-asm-dst-xmm-src-xmm-mlc-asm-ml-979594844) | `mlc/asm.ml:3854` | 4 | 3 | 2 | 1 | 1 | 150.12 | 71.36 |
| [`mlc.asm.movd_r32_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movd-r32-xmm-function-movd-r32-xmm-asm-dst-src-mlc-asm-ml-1735264306) | `mlc/asm.ml:4014` | 12 | 12 | 4 | 3 | 1 | 635.9 | 56.29 |
| [`mlc.asm.movdqu_membase_disp_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movdqu-membase-disp-xmm-function-movdqu-membase-disp-xmm-asm-base-disp-src-mlc-asm-ml-560316024) | `mlc/asm.ml:4049` | 11 | 10 | 3 | 2 | 1 | 534.71 | 57.78 |
| [`mlc.asm.movdqu_xmm_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movdqu-xmm-membase-disp-function-movdqu-xmm-membase-disp-asm-dst-base-disp-mlc-asm-ml-1044452691) | `mlc/asm.ml:4032` | 11 | 10 | 3 | 2 | 1 | 534.71 | 57.78 |
| [`mlc.asm.movq_r64_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movq-r64-xmm-function-movq-r64-xmm-asm-dst-reg-src-xmm-mlc-asm-ml-1852506596) | `mlc/asm.ml:3998` | 11 | 10 | 3 | 2 | 1 | 530 | 57.8 |
| [`mlc.asm.movq_xmm_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movq-xmm-r64-function-movq-xmm-r64-asm-dst-xmm-src-reg-mlc-asm-ml-360973076) | `mlc/asm.ml:3982` | 11 | 10 | 3 | 2 | 1 | 530 | 57.8 |
| [`mlc.asm.movsd_membase_disp_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movsd-membase-disp-xmm-function-movsd-membase-disp-xmm-asm-base-disp-src-xmm-mlc-asm-ml-1171982343) | `mlc/asm.ml:3881` | 11 | 10 | 3 | 2 | 1 | 534.71 | 57.78 |
| [`mlc.asm.movsd_xmm_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movsd-xmm-membase-disp-function-movsd-xmm-membase-disp-asm-dst-xmm-base-disp-mlc-asm-ml-536705176) | `mlc/asm.ml:3864` | 11 | 10 | 3 | 2 | 1 | 534.71 | 57.78 |
| [`mlc.asm.movsd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movsd-xmm-xmm-function-movsd-xmm-xmm-asm-dst-xmm-src-xmm-mlc-asm-ml-510813534) | `mlc/asm.ml:3796` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.movss_membase_disp_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movss-membase-disp-xmm-function-movss-membase-disp-xmm-asm-base-disp-src-xmm-mlc-asm-ml-2031379411) | `mlc/asm.ml:3916` | 10 | 9 | 3 | 2 | 1 | 519.57 | 58.77 |
| [`mlc.asm.movss_xmm_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movss-xmm-membase-disp-function-movss-xmm-membase-disp-asm-dst-xmm-base-disp-mlc-asm-ml-587850792) | `mlc/asm.ml:3899` | 10 | 9 | 3 | 2 | 1 | 519.57 | 58.77 |
| [`mlc.asm.movzx_eax_al`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movzx-eax-al-function-movzx-eax-al-asm-as-struct-returns-struct-mlc-asm-ml-1256030034) | `mlc/asm.ml:2337` | 3 | 1 | 1 | 0 | 0 | 76.15 | 76.28 |
| [`mlc.asm.movzx_r32_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movzx-r32-membase-disp-function-movzx-r32-membase-disp-asm-dst32-base-disp-mlc-asm-ml-1997771456) | `mlc/asm.ml:2930` | 13 | 14 | 5 | 4 | 1 | 640.25 | 55.38 |
| [`mlc.asm.movzx_r32_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-movzx-r32-r8-function-movzx-r32-r8-asm-dst-src8-mlc-asm-ml-1686395618) | `mlc/asm.ml:2322` | 11 | 10 | 3 | 2 | 1 | 594.54 | 57.45 |
| [`mlc.asm.mul_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mul-r64-function-mul-r64-asm-reg-name-mlc-asm-ml-1218474035) | `mlc/asm.ml:3709` | 8 | 7 | 2 | 1 | 1 | 332.84 | 62.37 |
| [`mlc.asm.mulsd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-mulsd-xmm-xmm-function-mulsd-xmm-xmm-asm-dst-xmm-src-xmm-mlc-asm-ml-1083944914) | `mlc/asm.ml:3820` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.neg_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-neg-r64-function-neg-r64-asm-reg-name-mlc-asm-ml-2043155571) | `mlc/asm.ml:2459` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.neg_rax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-neg-rax-function-neg-rax-asm-mlc-asm-ml-1373429613) | `mlc/asm.ml:2470` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.asm.newAsmBuilder`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-newasmbuilder-function-newasmbuilder-mlc-asm-ml-1431619198) | `mlc/asm.ml:165` | 6 | 4 | 1 | 0 | 0 | 589.77 | 63.49 |
| [`mlc.asm.newCodegenAsmBuilder`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-newcodegenasmbuilder-function-newcodegenasmbuilder-mlc-asm-ml-938104422) | `mlc/asm.ml:173` | 5 | 3 | 1 | 0 | 0 | 64.53 | 71.95 |
| [`mlc.asm.nop`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-nop-function-nop-asm-mlc-asm-ml-2087544563) | `mlc/asm.ml:1427` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.asm.or_r32_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r32-imm-function-or-r32-imm-asm-reg-name-imm-mlc-asm-ml-2119945822) | `mlc/asm.ml:2120` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.or_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r32-r32-function-or-r32-r32-asm-dst-src-mlc-asm-ml-524216550) | `mlc/asm.ml:2208` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.or_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r64-imm-function-or-r64-imm-asm-reg-name-imm-mlc-asm-ml-482312102) | `mlc/asm.ml:2035` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.or_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r64-imm8-function-or-r64-imm8-asm-as-struct-reg-name-as-string-imm-as-int-returns-struct-mlc-asm-ml-1883212291) | `mlc/asm.ml:2082` | 3 | 1 | 1 | 0 | 0 | 112 | 75.11 |
| [`mlc.asm.or_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r64-r64-function-or-r64-r64-asm-dst-src-mlc-asm-ml-1307837550) | `mlc/asm.ml:2203` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.or_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r8-imm8-function-or-r8-imm8-asm-reg8-imm-mlc-asm-ml-306939044) | `mlc/asm.ml:2844` | 1 | 1 | 1 | 0 | 0 | 78.87 | 86.58 |
| [`mlc.asm.or_r8_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-r8-r8-function-or-r8-r8-asm-dst-src-mlc-asm-ml-1924097734) | `mlc/asm.ml:2218` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.or_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-or-rax-imm8-function-or-rax-imm8-asm-imm-mlc-asm-ml-1120167116) | `mlc/asm.ml:2384` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.pand_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pand-xmm-xmm-function-pand-xmm-xmm-asm-dst-src-mlc-asm-ml-467700434) | `mlc/asm.ml:3036` | 11 | 10 | 3 | 2 | 1 | 519.57 | 57.86 |
| [`mlc.asm.pclmulqdq_xmm_xmm_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pclmulqdq-xmm-xmm-imm8-function-pclmulqdq-xmm-xmm-imm8-asm-dst-src-imm-mlc-asm-ml-723981587) | `mlc/asm.ml:3017` | 14 | 14 | 5 | 4 | 1 | 729.46 | 54.28 |
| [`mlc.asm.pcmpeqb_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pcmpeqb-xmm-xmm-function-pcmpeqb-xmm-xmm-asm-dst-src-mlc-asm-ml-2108371974) | `mlc/asm.ml:4073` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.pcmpeqw_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pcmpeqw-xmm-xmm-function-pcmpeqw-xmm-xmm-asm-dst-src-mlc-asm-ml-1576300584) | `mlc/asm.ml:4081` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.pmovmskb_r32_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pmovmskb-r32-xmm-function-pmovmskb-r32-xmm-asm-dst32-src-mlc-asm-ml-619996841) | `mlc/asm.ml:4089` | 12 | 12 | 4 | 3 | 1 | 635.9 | 56.29 |
| [`mlc.asm.pop_r12`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-r12-function-pop-r12-asm-mlc-asm-ml-1042614159) | `mlc/asm.ml:1775` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.pop_r13`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-r13-function-pop-r13-asm-mlc-asm-ml-1838337293) | `mlc/asm.ml:1781` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.pop_r14`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-r14-function-pop-r14-asm-mlc-asm-ml-358460295) | `mlc/asm.ml:1787` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.pop_r15`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-r15-function-pop-r15-asm-mlc-asm-ml-2094100481) | `mlc/asm.ml:1793` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.pop_rbp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-rbp-function-pop-rbp-asm-mlc-asm-ml-422139573) | `mlc/asm.ml:1799` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.pop_rbx`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-rbx-function-pop-rbx-asm-mlc-asm-ml-1671558325) | `mlc/asm.ml:1769` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.pop_reg`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pop-reg-function-pop-reg-asm-reg-mlc-asm-ml-1393436341) | `mlc/asm.ml:1741` | 22 | 21 | 15 | 17 | 2 | 1077.9 | 47.46 |
| [`mlc.asm.pos`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pos-function-pos-asm-as-struct-returns-int-mlc-asm-ml-1706267734) | `mlc/asm.ml:933` | 3 | 1 | 1 | 0 | 0 | 55.51 | 77.24 |
| [`mlc.asm.pslldq_xmm_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pslldq-xmm-imm8-function-pslldq-xmm-imm8-asm-dst-imm-mlc-asm-ml-518220479) | `mlc/asm.ml:3069` | 12 | 12 | 4 | 3 | 1 | 589.87 | 56.52 |
| [`mlc.asm.psrldq_xmm_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-psrldq-xmm-imm8-function-psrldq-xmm-imm8-asm-dst-imm-mlc-asm-ml-464795607) | `mlc/asm.ml:3052` | 12 | 12 | 4 | 3 | 1 | 589.87 | 56.52 |
| [`mlc.asm.punpcklqdq_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-punpcklqdq-xmm-xmm-function-punpcklqdq-xmm-xmm-asm-dst-src-mlc-asm-ml-1607809610) | `mlc/asm.ml:4106` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.push_r12`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-r12-function-push-r12-asm-mlc-asm-ml-46261877) | `mlc/asm.ml:1772` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.push_r13`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-r13-function-push-r13-asm-mlc-asm-ml-633460721) | `mlc/asm.ml:1778` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.push_r14`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-r14-function-push-r14-asm-mlc-asm-ml-482627021) | `mlc/asm.ml:1784` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.push_r15`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-r15-function-push-r15-asm-mlc-asm-ml-705463233) | `mlc/asm.ml:1790` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.push_rbp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-rbp-function-push-rbp-asm-mlc-asm-ml-1777877629) | `mlc/asm.ml:1796` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.push_rbx`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-rbx-function-push-rbx-asm-mlc-asm-ml-659445613) | `mlc/asm.ml:1766` | 1 | 1 | 1 | 0 | 0 | 46.51 | 88.19 |
| [`mlc.asm.push_reg`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-push-reg-function-push-reg-asm-reg-mlc-asm-ml-717522433) | `mlc/asm.ml:1725` | 12 | 10 | 3 | 2 | 1 | 370 | 58.07 |
| [`mlc.asm.pxor_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-pxor-xmm-xmm-function-pxor-xmm-xmm-asm-dst-src-mlc-asm-ml-699906910) | `mlc/asm.ml:4065` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.rep_movsb`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rep-movsb-function-rep-movsb-asm-mlc-asm-ml-1261806823) | `mlc/asm.ml:3720` | 5 | 3 | 1 | 0 | 0 | 89.62 | 70.95 |
| [`mlc.asm.rep_movsq`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rep-movsq-function-rep-movsq-asm-mlc-asm-ml-1056503325) | `mlc/asm.ml:3728` | 6 | 4 | 1 | 0 | 0 | 122.11 | 68.28 |
| [`mlc.asm.rep_stosb`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rep-stosb-function-rep-stosb-asm-mlc-asm-ml-1069603535) | `mlc/asm.ml:3737` | 5 | 3 | 1 | 0 | 0 | 89.62 | 70.95 |
| [`mlc.asm.rep_stosq`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rep-stosq-function-rep-stosq-asm-mlc-asm-ml-2133024377) | `mlc/asm.ml:3745` | 6 | 4 | 1 | 0 | 0 | 122.11 | 68.28 |
| [`mlc.asm.repe_cmpsb`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-repe-cmpsb-function-repe-cmpsb-asm-mlc-asm-ml-1180550533) | `mlc/asm.ml:3754` | 5 | 3 | 1 | 0 | 0 | 89.62 | 70.95 |
| [`mlc.asm.resolve_all_defined_patches`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-resolve-all-defined-patches-function-resolve-all-defined-patches-asm-mlc-asm-ml-714751327) | `mlc/asm.ml:309` | 13 | 11 | 1 | 0 | 0 | 476.84 | 56.81 |
| [`mlc.asm.resolve_defined_patches`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-resolve-defined-patches-function-resolve-defined-patches-asm-mlc-asm-ml-480973383) | `mlc/asm.ml:292` | 11 | 9 | 1 | 0 | 0 | 348.46 | 59.35 |
| [`mlc.asm.ret`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-ret-function-ret-asm-mlc-asm-ml-346769639) | `mlc/asm.ml:1656` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.asm.rol_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-rol-r64-imm8-function-rol-r64-imm8-asm-reg-name-imm-mlc-asm-ml-12051750) | `mlc/asm.ml:2414` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.ror_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-ror-r64-imm8-function-ror-r64-imm8-asm-reg-name-imm-mlc-asm-ml-860087178) | `mlc/asm.ml:2420` | 1 | 1 | 1 | 0 | 0 | 86.04 | 86.32 |
| [`mlc.asm.roundsd_xmm_xmm_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-roundsd-xmm-xmm-imm8-function-roundsd-xmm-xmm-imm8-asm-dst-xmm-src-xmm-imm8-mlc-asm-ml-583451099) | `mlc/asm.ml:3964` | 13 | 12 | 3 | 2 | 1 | 625.5 | 55.72 |
| [`mlc.asm.sar_r32_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sar-r32-imm8-function-sar-r32-imm8-asm-reg-name-imm-mlc-asm-ml-847216226) | `mlc/asm.ml:2440` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sar_r64_cl`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sar-r64-cl-function-sar-r64-cl-asm-reg-name-mlc-asm-ml-938518801) | `mlc/asm.ml:3600` | 8 | 7 | 2 | 1 | 1 | 329.03 | 62.41 |
| [`mlc.asm.sar_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sar-r64-imm8-function-sar-r64-imm8-asm-reg-name-imm-mlc-asm-ml-998880162) | `mlc/asm.ml:2430` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sar_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sar-rax-imm8-function-sar-rax-imm8-asm-imm-mlc-asm-ml-1716300758) | `mlc/asm.ml:2450` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.setcc_al`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-setcc-al-function-setcc-al-asm-as-struct-cc-as-string-returns-struct-mlc-asm-ml-492450819) | `mlc/asm.ml:2314` | 3 | 1 | 1 | 0 | 0 | 93.77 | 75.65 |
| [`mlc.asm.setcc_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-setcc-r8-function-setcc-r8-asm-cc-dst8-mlc-asm-ml-1154957978) | `mlc/asm.ml:2281` | 28 | 44 | 21 | 20 | 1 | 1739.92 | 42.92 |
| [`mlc.asm.shl_r32_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shl-r32-imm8-function-shl-r32-imm8-asm-reg-name-imm-mlc-asm-ml-647376018) | `mlc/asm.ml:2435` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.shl_r64_cl`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shl-r64-cl-function-shl-r64-cl-asm-reg-name-mlc-asm-ml-114711749) | `mlc/asm.ml:3576` | 8 | 7 | 2 | 1 | 1 | 332.84 | 62.37 |
| [`mlc.asm.shl_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shl-r64-imm8-function-shl-r64-imm8-asm-reg-name-imm-mlc-asm-ml-1909873058) | `mlc/asm.ml:2408` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.shl_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shl-rax-imm8-function-shl-rax-imm8-asm-imm-mlc-asm-ml-417650282) | `mlc/asm.ml:2454` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.shr_r32_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shr-r32-imm8-function-shr-r32-imm8-asm-reg-name-imm-mlc-asm-ml-753174902) | `mlc/asm.ml:2445` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.shr_r64_cl`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shr-r64-cl-function-shr-r64-cl-asm-reg-name-mlc-asm-ml-2076990297) | `mlc/asm.ml:3588` | 8 | 7 | 2 | 1 | 1 | 332.84 | 62.37 |
| [`mlc.asm.shr_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-shr-r64-imm8-function-shr-r64-imm8-asm-reg-name-imm-mlc-asm-ml-2146344306) | `mlc/asm.ml:2425` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sub_r32_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-r32-imm-function-sub-r32-imm-asm-reg-name-imm-mlc-asm-ml-523102558) | `mlc/asm.ml:2110` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sub_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-r32-r32-function-sub-r32-r32-asm-dst-src-mlc-asm-ml-1020021374) | `mlc/asm.ml:2178` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sub_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-r64-imm-function-sub-r64-imm-asm-reg-name-imm-mlc-asm-ml-488582696) | `mlc/asm.ml:2025` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sub_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-r64-imm8-function-sub-r64-imm8-asm-reg-name-imm-mlc-asm-ml-2039558970) | `mlc/asm.ml:2066` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.asm.sub_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-r64-r64-function-sub-r64-r64-asm-dst-src-mlc-asm-ml-1393772758) | `mlc/asm.ml:2168` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.sub_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-r8-imm8-function-sub-r8-imm8-asm-reg8-imm-mlc-asm-ml-2002575582) | `mlc/asm.ml:2859` | 1 | 1 | 1 | 0 | 0 | 78.87 | 86.58 |
| [`mlc.asm.sub_rax_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-rax-imm8-function-sub-rax-imm8-asm-imm-mlc-asm-ml-1877733982) | `mlc/asm.ml:2376` | 1 | 1 | 1 | 0 | 0 | 62.27 | 87.3 |
| [`mlc.asm.sub_rax_r11`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-rax-r11-function-sub-rax-r11-asm-mlc-asm-ml-2138846559) | `mlc/asm.ml:2368` | 1 | 1 | 1 | 0 | 0 | 55.35 | 87.66 |
| [`mlc.asm.sub_rsp_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-rsp-imm32-function-sub-rsp-imm32-asm-imm-mlc-asm-ml-1228510736) | `mlc/asm.ml:2548` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.sub_rsp_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-sub-rsp-imm8-function-sub-rsp-imm8-asm-imm-mlc-asm-ml-542282190) | `mlc/asm.ml:2532` | 4 | 3 | 2 | 1 | 1 | 105.49 | 72.43 |
| [`mlc.asm.subsd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-subsd-xmm-xmm-function-subsd-xmm-xmm-asm-dst-xmm-src-xmm-mlc-asm-ml-1553390274) | `mlc/asm.ml:3812` | 3 | 1 | 1 | 0 | 0 | 105.49 | 75.29 |
| [`mlc.asm.test_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-test-r32-r32-function-test-r32-r32-asm-left-right-mlc-asm-ml-1179640542) | `mlc/asm.ml:2260` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.test_r64_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-test-r64-imm32-function-test-r64-imm32-asm-reg-name-imm-mlc-asm-ml-1887492770) | `mlc/asm.ml:2876` | 13 | 11 | 3 | 2 | 1 | 500.5 | 56.4 |
| [`mlc.asm.test_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-test-r64-r64-function-test-r64-r64-asm-left-right-mlc-asm-ml-1283886030) | `mlc/asm.ml:2234` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.test_r8_r8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-test-r8-r8-function-test-r8-r8-asm-left-right-mlc-asm-ml-1004369990) | `mlc/asm.ml:2266` | 10 | 9 | 3 | 2 | 1 | 569.8 | 58.49 |
| [`mlc.asm.test_rax_imm32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-test-rax-imm32-function-test-rax-imm32-asm-imm-mlc-asm-ml-616207034) | `mlc/asm.ml:2498` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.asm.ucomisd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-ucomisd-xmm-xmm-function-ucomisd-xmm-xmm-asm-as-struct-left-xmm-as-string-right-xmm-as-string-returns-struct-mlc-asm-ml-1513138393) | `mlc/asm.ml:3837` | 3 | 1 | 1 | 0 | 0 | 148.68 | 74.25 |
| [`mlc.asm.vmovdqu_membase_disp_ymm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vmovdqu-membase-disp-ymm-function-vmovdqu-membase-disp-ymm-asm-base-disp-src-mlc-asm-ml-1709641806) | `mlc/asm.ml:4162` | 9 | 8 | 3 | 2 | 1 | 499.4 | 59.89 |
| [`mlc.asm.vmovdqu_ymm_membase_disp`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vmovdqu-ymm-membase-disp-function-vmovdqu-ymm-membase-disp-asm-dst-base-disp-mlc-asm-ml-1163881377) | `mlc/asm.ml:4147` | 9 | 8 | 3 | 2 | 1 | 499.4 | 59.89 |
| [`mlc.asm.vpcmpeqb_ymm_ymm_ymm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vpcmpeqb-ymm-ymm-ymm-function-vpcmpeqb-ymm-ymm-ymm-asm-dst-src1-src2-mlc-asm-ml-144417041) | `mlc/asm.ml:4177` | 10 | 9 | 4 | 3 | 1 | 549.92 | 58.46 |
| [`mlc.asm.vpcmpeqw_ymm_ymm_ymm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vpcmpeqw-ymm-ymm-ymm-function-vpcmpeqw-ymm-ymm-ymm-asm-dst-src1-src2-mlc-asm-ml-191103173) | `mlc/asm.ml:4193` | 10 | 9 | 4 | 3 | 1 | 549.92 | 58.46 |
| [`mlc.asm.vpmovmskb_r32_ymm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vpmovmskb-r32-ymm-function-vpmovmskb-r32-ymm-asm-dst32-src-mlc-asm-ml-643392095) | `mlc/asm.ml:4208` | 10 | 10 | 4 | 3 | 1 | 599.71 | 58.2 |
| [`mlc.asm.vpxor_ymm_ymm_ymm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vpxor-ymm-ymm-ymm-function-vpxor-ymm-ymm-ymm-asm-dst-src1-src2-mlc-asm-ml-173507307) | `mlc/asm.ml:4224` | 10 | 9 | 4 | 3 | 1 | 549.92 | 58.46 |
| [`mlc.asm.vzeroupper`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-vzeroupper-function-vzeroupper-asm-mlc-asm-ml-1059775613) | `mlc/asm.ml:4237` | 6 | 4 | 1 | 0 | 0 | 122.11 | 68.28 |
| [`mlc.asm.write_listing`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-write-listing-function-write-listing-asm-path-mlc-asm-ml-1316893246) | `mlc/asm.ml:4342` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.asm.xgetbv`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xgetbv-function-xgetbv-asm-mlc-asm-ml-2016278405) | `mlc/asm.ml:3770` | 6 | 4 | 1 | 0 | 0 | 122.11 | 68.28 |
| [`mlc.asm.xor_eax_eax`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-eax-eax-function-xor-eax-eax-asm-mlc-asm-ml-1366683683) | `mlc/asm.ml:2511` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.xor_ecx_ecx`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-ecx-ecx-function-xor-ecx-ecx-asm-mlc-asm-ml-1641165587) | `mlc/asm.ml:2505` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.asm.xor_r32_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-r32-imm-function-xor-r32-imm-asm-reg-name-imm-mlc-asm-ml-264693208) | `mlc/asm.ml:2125` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.xor_r32_r32`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-r32-r32-function-xor-r32-r32-asm-dst-src-mlc-asm-ml-166464732) | `mlc/asm.ml:2188` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.xor_r64_imm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-r64-imm-function-xor-r64-imm-asm-reg-name-imm-mlc-asm-ml-753519682) | `mlc/asm.ml:2040` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.xor_r64_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-r64-imm8-function-xor-r64-imm8-asm-reg-name-imm-mlc-asm-ml-246689566) | `mlc/asm.ml:2089` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.asm.xor_r64_r64`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-r64-r64-function-xor-r64-r64-asm-dst-src-mlc-asm-ml-2140562780) | `mlc/asm.ml:2183` | 1 | 1 | 1 | 0 | 0 | 88.81 | 86.22 |
| [`mlc.asm.xor_r8_imm8`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xor-r8-imm8-function-xor-r8-imm8-asm-reg8-imm-mlc-asm-ml-1404167300) | `mlc/asm.ml:2849` | 1 | 1 | 1 | 0 | 0 | 78.87 | 86.58 |
| [`mlc.asm.xorpd_xmm_xmm`](File-mlc-asm-ml-1368648960.md#function-function-mlc-asm-xorpd-xmm-xmm-function-xorpd-xmm-xmm-asm-as-struct-dst-xmm-as-string-src-xmm-as-string-returns-struct-mlc-asm-ml-681801965) | `mlc/asm.ml:3846` | 3 | 1 | 1 | 0 | 0 | 148.68 | 74.25 |
| [`mlc.cache_codec.appendNumber`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-appendnumber-function-appendnumber-w-value-width-mlc-cache-codec-ml-159849596) | `mlc/cache_codec.ml:59` | 7 | 5 | 3 | 2 | 1 | 327.89 | 63.55 |
| [`mlc.cache_codec.appendPayload`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-appendpayload-function-appendpayload-w-value-mlc-cache-codec-ml-1507493800) | `mlc/cache_codec.ml:70` | 10 | 9 | 4 | 4 | 2 | 431.02 | 59.2 |
| [`mlc.cache_codec.decodeRecord`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-decoderecord-function-decoderecord-data-mlc-cache-codec-ml-946455406) | `mlc/cache_codec.ml:206` | 7 | 7 | 5 | 4 | 1 | 323.85 | 63.32 |
| [`mlc.cache_codec.encode`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-encode-function-encode-value-mlc-cache-codec-ml-1700177987) | `mlc/cache_codec.ml:124` | 5 | 3 | 1 | 0 | 0 | 85.11 | 71.1 |
| [`mlc.cache_codec.ensure`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-ensure-function-ensure-w-additional-mlc-cache-codec-ml-847958730) | `mlc/cache_codec.ml:41` | 13 | 14 | 5 | 4 | 1 | 558.35 | 55.79 |
| [`mlc.cache_codec.finish`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-finish-function-finish-w-mlc-cache-codec-ml-1495014703) | `mlc/cache_codec.ml:117` | 4 | 3 | 2 | 1 | 1 | 125.1 | 71.91 |
| [`mlc.cache_codec.identity`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-identity-function-identity-data-mlc-cache-codec-ml-473877778) | `mlc/cache_codec.ml:132` | 4 | 3 | 2 | 1 | 1 | 231.89 | 70.04 |
| [`mlc.cache_codec.key`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-key-function-key-value-mlc-cache-codec-ml-2075300665) | `mlc/cache_codec.ml:139` | 5 | 4 | 2 | 1 | 1 | 260.06 | 67.57 |
| [`mlc.cache_codec.number`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-number-function-number-rd-width-mlc-cache-codec-ml-1026519852) | `mlc/cache_codec.ml:159` | 9 | 8 | 4 | 3 | 1 | 439.44 | 60.14 |
| [`mlc.cache_codec.read`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-read-function-read-rd-depth-mlc-cache-codec-ml-760660517) | `mlc/cache_codec.ml:172` | 31 | 37 | 21 | 29 | 4 | 1639.33 | 42.13 |
| [`mlc.cache_codec.slice`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-slice-function-slice-data-start-count-mlc-cache-codec-ml-596564237) | `mlc/cache_codec.ml:149` | 6 | 6 | 6 | 5 | 1 | 378.92 | 64.16 |
| [`mlc.cache_codec.write`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-write-function-write-w-value-mlc-cache-codec-ml-721713486) | `mlc/cache_codec.ml:84` | 30 | 21 | 9 | 10 | 2 | 991.15 | 45.59 |
| [`mlc.cache_codec.writer`](File-mlc-cache-codec-ml-1019638308.md#function-function-mlc-cache-codec-writer-function-writer-mlc-cache-codec-ml-416518610) | `mlc/cache_codec.ml:34` | 3 | 1 | 1 | 0 | 0 | 78.87 | 76.18 |
| [`mlc.codegen.codegen.__init__`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-init-function-init-cg-mlc-codegen-codegen-ml-841707717) | `mlc/codegen/codegen.ml:279` | 7 | 5 | 3 | 2 | 1 | 187.65 | 65.24 |
| [`mlc.codegen.codegen._arr_has`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-arr-has-function-arr-has-arr-value-mlc-codegen-codegen-ml-1028508207) | `mlc/codegen/codegen.ml:41` | 7 | 6 | 5 | 5 | 2 | 267.19 | 63.9 |
| [`mlc.codegen.codegen._clone_state_for_object`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-clone-state-for-object-function-clone-state-for-object-base-seed-runtime-mlc-codegen-codegen-ml-970806124) | `mlc/codegen/codegen.ml:304` | 158 | 153 | 3 | 2 | 1 | 8710.39 | 24.05 |
| [`mlc.codegen.codegen._copy_array`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-array-function-copy-array-arr-mlc-codegen-codegen-ml-2074558282) | `mlc/codegen/codegen.ml:108` | 4 | 3 | 2 | 1 | 1 | 97.67 | 72.67 |
| [`mlc.codegen.codegen._copy_bss_builder`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-bss-builder-function-copy-bss-builder-bb-mlc-codegen-codegen-ml-1612033673) | `mlc/codegen/codegen.ml:190` | 7 | 6 | 2 | 1 | 1 | 194.49 | 65.27 |
| [`mlc.codegen.codegen._copy_bytes`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-bytes-function-copy-bytes-buf-mlc-codegen-codegen-ml-1774213728) | `mlc/codegen/codegen.ml:97` | 8 | 6 | 3 | 2 | 1 | 259.32 | 62.99 |
| [`mlc.codegen.codegen._copy_data_builder`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-data-builder-function-copy-data-builder-db-mlc-codegen-codegen-ml-122450253) | `mlc/codegen/codegen.ml:178` | 9 | 8 | 2 | 1 | 1 | 348.29 | 61.12 |
| [`mlc.codegen.codegen._copy_fastmap`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-fastmap-function-copy-fastmap-mapv-mlc-codegen-codegen-ml-1136249237) | `mlc/codegen/codegen.ml:157` | 18 | 19 | 11 | 10 | 1 | 964.31 | 50.24 |
| [`mlc.codegen.codegen._copy_fastmap_stack`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-fastmap-stack-function-copy-fastmap-stack-frames-mlc-codegen-codegen-ml-731968205) | `mlc/codegen/codegen.ml:137` | 17 | 13 | 7 | 9 | 3 | 739.34 | 52.13 |
| [`mlc.codegen.codegen._copy_frame_stack`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-frame-stack-function-copy-frame-stack-frames-mlc-codegen-codegen-ml-1246990299) | `mlc/codegen/codegen.ml:115` | 19 | 14 | 8 | 12 | 3 | 798.29 | 50.71 |
| [`mlc.codegen.codegen._copy_rdata_builder`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-copy-rdata-builder-function-copy-rdata-builder-rb-mlc-codegen-codegen-ml-1574846649) | `mlc/codegen/codegen.ml:200` | 13 | 12 | 2 | 1 | 1 | 564.29 | 56.17 |
| [`mlc.codegen.codegen._named_array_set`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-named-array-set-function-named-array-set-arr-key-values-mlc-codegen-codegen-ml-1981320995) | `mlc/codegen/codegen.ml:51` | 11 | 11 | 5 | 6 | 2 | 465 | 57.93 |
| [`mlc.codegen.codegen._named_int_set`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-named-int-set-function-named-int-set-arr-key-value-mlc-codegen-codegen-ml-1790917330) | `mlc/codegen/codegen.ml:65` | 11 | 11 | 5 | 6 | 2 | 465 | 57.93 |
| [`mlc.codegen.codegen._sparse_data_builder`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-sparse-data-builder-function-sparse-data-builder-base-db-mlc-codegen-codegen-ml-1087127649) | `mlc/codegen/codegen.ml:216` | 7 | 6 | 2 | 1 | 1 | 175.69 | 65.58 |
| [`mlc.codegen.codegen._sparse_rdata_builder`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-sparse-rdata-builder-function-sparse-rdata-builder-base-rb-mlc-codegen-codegen-ml-1887087327) | `mlc/codegen/codegen.ml:228` | 11 | 10 | 2 | 1 | 1 | 388.64 | 58.88 |
| [`mlc.codegen.codegen.all_function_entries`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-all-function-entries-function-all-function-entries-cg-mlc-codegen-codegen-ml-274900665) | `mlc/codegen/codegen.ml:566` | 5 | 5 | 3 | 2 | 1 | 179.85 | 68.56 |
| [`mlc.codegen.codegen.clear_program_function_state`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-clear-program-function-state-function-clear-program-function-state-cg-mlc-codegen-codegen-ml-182666621) | `mlc/codegen/codegen.ml:642` | 6 | 6 | 3 | 2 | 1 | 192.11 | 66.63 |
| [`mlc.codegen.codegen.clone_for_object`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-clone-for-object-function-clone-for-object-cg-seed-runtime-mlc-codegen-codegen-ml-2129459047) | `mlc/codegen/codegen.ml:481` | 5 | 5 | 3 | 2 | 1 | 195.99 | 68.3 |
| [`mlc.codegen.codegen.emit_entry_object`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-entry-object-function-emit-entry-object-cg-module-init-recs-max-call-args-main-main-name-mlc-codegen-codegen-ml-1084668338) | `mlc/codegen/codegen.ml:525` | 7 | 7 | 3 | 2 | 1 | 272.32 | 64.11 |
| [`mlc.codegen.codegen.emit_extern_stubs`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-extern-stubs-function-emit-extern-stubs-cg-mlc-codegen-codegen-ml-59230413) | `mlc/codegen/codegen.ml:624` | 6 | 6 | 3 | 2 | 1 | 188 | 66.7 |
| [`mlc.codegen.codegen.emit_module_function_entries`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-module-function-entries-function-emit-module-function-entries-cg-entries-start-index-count-analysis-scratch-mlc-codegen-codegen-ml-608867126) | `mlc/codegen/codegen.ml:602` | 7 | 7 | 3 | 2 | 1 | 294.32 | 63.87 |
| [`mlc.codegen.codegen.emit_module_functions`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-module-functions-function-emit-module-functions-cg-module-file-mlc-codegen-codegen-ml-1937406640) | `mlc/codegen/codegen.ml:547` | 7 | 7 | 3 | 2 | 1 | 229.39 | 64.63 |
| [`mlc.codegen.codegen.emit_module_init_object`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-module-init-object-function-emit-module-init-object-cg-module-rec-mlc-codegen-codegen-ml-168585754) | `mlc/codegen/codegen.ml:536` | 7 | 7 | 3 | 2 | 1 | 229.39 | 64.63 |
| [`mlc.codegen.codegen.emit_program`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-program-function-emit-program-cg-program-mlc-codegen-codegen-ml-1765725431) | `mlc/codegen/codegen.ml:290` | 9 | 9 | 3 | 2 | 1 | 312.13 | 61.32 |
| [`mlc.codegen.codegen.emit_used_helpers`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-emit-used-helpers-function-emit-used-helpers-cg-mlc-codegen-codegen-ml-858884679) | `mlc/codegen/codegen.ml:633` | 6 | 6 | 3 | 2 | 1 | 188 | 66.7 |
| [`mlc.codegen.codegen.enable_call_profile_metadata`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-enable-call-profile-metadata-function-enable-call-profile-metadata-cg-mlc-codegen-codegen-ml-1239671869) | `mlc/codegen/codegen.ml:79` | 14 | 13 | 6 | 5 | 1 | 773.29 | 53.97 |
| [`mlc.codegen.codegen.function_entry_count`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-function-entry-count-function-function-entry-count-entries-mlc-codegen-codegen-ml-56127929) | `mlc/codegen/codegen.ml:574` | 3 | 1 | 1 | 0 | 0 | 44.38 | 77.92 |
| [`mlc.codegen.codegen.function_entry_name`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-function-entry-name-function-function-entry-name-entries-node-id-mlc-codegen-codegen-ml-1465721125) | `mlc/codegen/codegen.ml:581` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.codegen.codegen.module_function_entries`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-module-function-entries-function-module-function-entries-cg-module-file-mlc-codegen-codegen-ml-22499336) | `mlc/codegen/codegen.ml:558` | 5 | 5 | 3 | 2 | 1 | 203.9 | 68.18 |
| [`mlc.codegen.codegen.new_function_analysis_scratch`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-new-function-analysis-scratch-function-new-function-analysis-scratch-mlc-codegen-codegen-ml-26912121) | `mlc/codegen/codegen.ml:586` | 3 | 1 | 1 | 0 | 0 | 38.04 | 78.39 |
| [`mlc.codegen.codegen.newCodegen`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-newcodegen-function-newcodegen-source-filename-import-aliases-extern-sigs-extern-structs-mlc-codegen-codegen-ml-882947353) | `mlc/codegen/codegen.ml:246` | 5 | 3 | 1 | 0 | 0 | 221.65 | 68.19 |
| [`mlc.codegen.codegen.newCodegenForTarget`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-newcodegenfortarget-function-newcodegenfortarget-source-filename-import-aliases-extern-sigs-extern-structs-target-heap-config-mlc-codegen-codegen-ml-16619175) | `mlc/codegen/codegen.ml:260` | 5 | 3 | 1 | 0 | 0 | 231.89 | 68.06 |
| [`mlc.codegen.codegen.prepare_program_for_objects`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-prepare-program-for-objects-function-prepare-program-for-objects-cg-program-mlc-codegen-codegen-ml-1263654913) | `mlc/codegen/codegen.ml:503` | 13 | 12 | 5 | 4 | 1 | 656.28 | 55.3 |
| [`mlc.codegen.codegen.release_emitted_function_entries`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-release-emitted-function-entries-function-release-emitted-function-entries-cg-entries-start-index-count-mlc-codegen-codegen-ml-1994472837) | `mlc/codegen/codegen.ml:615` | 6 | 6 | 3 | 2 | 1 | 254.99 | 65.77 |
| [`mlc.codegen.codegen.release_function_analysis_scratch`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-release-function-analysis-scratch-function-release-function-analysis-scratch-value-mlc-codegen-codegen-ml-2060943192) | `mlc/codegen/codegen.ml:592` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen.set_target`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-set-target-function-set-target-cg-target-mlc-codegen-codegen-ml-211183960) | `mlc/codegen/codegen.ml:269` | 7 | 6 | 3 | 2 | 1 | 301.85 | 63.8 |
| [`mlc.codegen.codegen.start_object_fragment`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-start-object-fragment-function-start-object-fragment-cg-mlc-codegen-codegen-ml-288289155) | `mlc/codegen/codegen.ml:489` | 10 | 10 | 3 | 2 | 1 | 385.14 | 59.68 |
| [`mlc.codegen.codegen.track_helper`](File-mlc-codegen-codegen-ml-1154886880.md#function-function-mlc-codegen-codegen-track-helper-function-track-helper-cg-label-mlc-codegen-codegen-ml-1967167001) | `mlc/codegen/codegen.ml:652` | 6 | 6 | 3 | 2 | 1 | 216.64 | 66.27 |
| [`mlc.codegen.codegen_builtins_alloc._emit_addstr_error`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-addstr-error-function-emit-addstr-error-state-msg-lbl-mlc-codegen-codegen-builtins-alloc-ml-866812356) | `mlc/codegen/codegen_builtins_alloc.ml:33` | 4 | 2 | 1 | 0 | 0 | 95.18 | 72.88 |
| [`mlc.codegen.codegen_builtins_alloc._emit_slice_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-slice-function-function-emit-slice-function-state-decode-result-mlc-codegen-codegen-builtins-alloc-ml-310782870) | `mlc/codegen/codegen_builtins_alloc.ml:1578` | 108 | 105 | 5 | 4 | 1 | 10639.9 | 26.77 |
| [`mlc.codegen.codegen_builtins_alloc._ensure_enum_obj_strings`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-ensure-enum-obj-strings-function-ensure-enum-obj-strings-state-mlc-codegen-codegen-builtins-alloc-ml-2013020058) | `mlc/codegen/codegen_builtins_alloc.ml:70` | 29 | 29 | 18 | 37 | 4 | 1604.04 | 43.24 |
| [`mlc.codegen.codegen_builtins_alloc._enum_variants_of`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-enum-variants-of-function-enum-variants-of-state-qname-mlc-codegen-codegen-builtins-alloc-ml-1426592110) | `mlc/codegen/codegen_builtins_alloc.ml:51` | 16 | 14 | 11 | 16 | 3 | 708.49 | 52.3 |
| [`mlc.codegen.codegen_builtins_alloc._has_label`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-has-label-function-has-label-labels-name-mlc-codegen-codegen-builtins-alloc-ml-562228589) | `mlc/codegen/codegen_builtins_alloc.ml:40` | 8 | 7 | 6 | 6 | 2 | 337.97 | 61.79 |
| [`mlc.codegen.codegen_builtins_alloc.cg_emit_builtins_alloc`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-cg-emit-builtins-alloc-function-cg-emit-builtins-alloc-state-mlc-codegen-codegen-builtins-alloc-ml-85017614) | `mlc/codegen/codegen_builtins_alloc.ml:3092` | 32 | 30 | 1 | 0 | 0 | 953.33 | 46.17 |
| [`mlc.codegen.codegen_builtins_alloc.emit_array_add_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-array-add-function-function-emit-array-add-function-state-mlc-codegen-codegen-builtins-alloc-ml-404836874) | `mlc/codegen/codegen_builtins_alloc.ml:1311` | 60 | 58 | 1 | 0 | 0 | 5701.01 | 34.78 |
| [`mlc.codegen.codegen_builtins_alloc.emit_box_float_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-box-float-function-function-emit-box-float-function-state-mlc-codegen-codegen-builtins-alloc-ml-1552409924) | `mlc/codegen/codegen_builtins_alloc.ml:838` | 15 | 13 | 1 | 0 | 0 | 1015.84 | 53.16 |
| [`mlc.codegen.codegen_builtins_alloc.emit_bytes_add_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-bytes-add-function-function-emit-bytes-add-function-state-mlc-codegen-codegen-builtins-alloc-ml-671638674) | `mlc/codegen/codegen_builtins_alloc.ml:1428` | 53 | 51 | 1 | 0 | 0 | 4821.27 | 36.46 |
| [`mlc.codegen.codegen_builtins_alloc.emit_bytes_alloc_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-bytes-alloc-function-function-emit-bytes-alloc-function-state-mlc-codegen-codegen-builtins-alloc-ml-1267821362) | `mlc/codegen/codegen_builtins_alloc.ml:1385` | 32 | 30 | 1 | 0 | 0 | 2541.3 | 43.19 |
| [`mlc.codegen.codegen_builtins_alloc.emit_bytes_eq_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-bytes-eq-function-function-emit-bytes-eq-function-state-mlc-codegen-codegen-builtins-alloc-ml-1120651394) | `mlc/codegen/codegen_builtins_alloc.ml:1498` | 52 | 50 | 1 | 0 | 0 | 4537.43 | 36.83 |
| [`mlc.codegen.codegen_builtins_alloc.emit_decode16Z_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-decode16z-function-function-emit-decode16z-function-state-mlc-codegen-codegen-builtins-alloc-ml-788400018) | `mlc/codegen/codegen_builtins_alloc.ml:365` | 80 | 78 | 1 | 0 | 0 | 7959.03 | 31.04 |
| [`mlc.codegen.codegen_builtins_alloc.emit_decode_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-decode-function-function-emit-decode-function-state-mlc-codegen-codegen-builtins-alloc-ml-751969402) | `mlc/codegen/codegen_builtins_alloc.ml:225` | 51 | 49 | 1 | 0 | 0 | 4528.35 | 37.02 |
| [`mlc.codegen.codegen_builtins_alloc.emit_decode_slice_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-decode-slice-function-function-emit-decode-slice-function-state-mlc-codegen-codegen-builtins-alloc-ml-1612352126) | `mlc/codegen/codegen_builtins_alloc.ml:1572` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_builtins_alloc.emit_decodeZ_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-decodez-function-function-emit-decodez-function-state-mlc-codegen-codegen-builtins-alloc-ml-102628784) | `mlc/codegen/codegen_builtins_alloc.ml:293` | 54 | 52 | 1 | 0 | 0 | 4844.23 | 36.27 |
| [`mlc.codegen.codegen_builtins_alloc.emit_fromHex_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-fromhex-function-function-emit-fromhex-function-state-mlc-codegen-codegen-builtins-alloc-ml-2013090778) | `mlc/codegen/codegen_builtins_alloc.ml:580` | 215 | 213 | 1 | 0 | 0 | 22335.16 | 18.53 |
| [`mlc.codegen.codegen_builtins_alloc.emit_hex_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-hex-function-function-emit-hex-function-state-mlc-codegen-codegen-builtins-alloc-ml-2059201050) | `mlc/codegen/codegen_builtins_alloc.ml:467` | 85 | 83 | 1 | 0 | 0 | 8308.98 | 30.33 |
| [`mlc.codegen.codegen_builtins_alloc.emit_input_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-input-function-function-emit-input-function-state-mlc-codegen-codegen-builtins-alloc-ml-858520024) | `mlc/codegen/codegen_builtins_alloc.ml:102` | 98 | 95 | 3 | 2 | 1 | 9186.05 | 28.41 |
| [`mlc.codegen.codegen_builtins_alloc.emit_slice_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-slice-function-function-emit-slice-function-state-mlc-codegen-codegen-builtins-alloc-ml-1961768308) | `mlc/codegen/codegen_builtins_alloc.ml:1566` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_add_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-add-function-function-emit-string-add-function-state-mlc-codegen-codegen-builtins-alloc-ml-732887898) | `mlc/codegen/codegen_builtins_alloc.ml:1107` | 163 | 161 | 1 | 0 | 0 | 17038.31 | 21.98 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_endswith_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-endswith-function-function-emit-string-endswith-function-state-mlc-codegen-codegen-builtins-alloc-ml-655638304) | `mlc/codegen/codegen_builtins_alloc.ml:2057` | 49 | 47 | 1 | 0 | 0 | 4278.24 | 37.57 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_eq_ignore_case_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-eq-ignore-case-ascii-function-function-emit-string-eq-ignore-case-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-2092485688) | `mlc/codegen/codegen_builtins_alloc.ml:2854` | 65 | 63 | 1 | 0 | 0 | 6004.26 | 33.86 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_indexof_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-indexof-function-function-emit-string-indexof-function-state-mlc-codegen-codegen-builtins-alloc-ml-418389098) | `mlc/codegen/codegen_builtins_alloc.ml:1837` | 80 | 78 | 1 | 0 | 0 | 7554.28 | 31.2 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_is_blank_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-is-blank-ascii-function-function-emit-string-is-blank-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-576081770) | `mlc/codegen/codegen_builtins_alloc.ml:2505` | 41 | 39 | 1 | 0 | 0 | 3444 | 39.92 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_join_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-join-function-function-emit-string-join-function-state-mlc-codegen-codegen-builtins-alloc-ml-295930736) | `mlc/codegen/codegen_builtins_alloc.ml:2928` | 146 | 144 | 1 | 0 | 0 | 15643.05 | 23.28 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_lastindexof_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-lastindexof-function-function-emit-string-lastindexof-function-state-mlc-codegen-codegen-builtins-alloc-ml-1650872574) | `mlc/codegen/codegen_builtins_alloc.ml:1930` | 59 | 57 | 1 | 0 | 0 | 5267.17 | 35.18 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_ltrim_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-ltrim-ascii-function-function-emit-string-ltrim-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-1420755194) | `mlc/codegen/codegen_builtins_alloc.ml:2249` | 67 | 65 | 1 | 0 | 0 | 6104.95 | 33.52 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_repeat_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-repeat-function-function-emit-string-repeat-function-state-mlc-codegen-codegen-builtins-alloc-ml-445144794) | `mlc/codegen/codegen_builtins_alloc.ml:2116` | 113 | 111 | 1 | 0 | 0 | 11480.84 | 26.65 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_reverse_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-reverse-function-function-emit-string-reverse-function-state-mlc-codegen-codegen-builtins-alloc-ml-1806498462) | `mlc/codegen/codegen_builtins_alloc.ml:2553` | 74 | 72 | 1 | 0 | 0 | 7262.95 | 32.05 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_rtrim_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-rtrim-ascii-function-function-emit-string-rtrim-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-386542674) | `mlc/codegen/codegen_builtins_alloc.ml:2326` | 64 | 62 | 1 | 0 | 0 | 5807.66 | 34.11 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_slice_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-slice-function-function-emit-string-slice-function-state-mlc-codegen-codegen-builtins-alloc-ml-670650374) | `mlc/codegen/codegen_builtins_alloc.ml:1708` | 114 | 112 | 1 | 0 | 0 | 11388.7 | 26.59 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_startswith_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-startswith-function-function-emit-string-startswith-function-state-mlc-codegen-codegen-builtins-alloc-ml-1295344506) | `mlc/codegen/codegen_builtins_alloc.ml:2000` | 47 | 45 | 1 | 0 | 0 | 4025.57 | 38.15 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_to_lower_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-to-lower-ascii-function-function-emit-string-to-lower-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-1846023914) | `mlc/codegen/codegen_builtins_alloc.ml:2640` | 94 | 92 | 1 | 0 | 0 | 9488.99 | 28.98 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_to_upper_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-to-upper-ascii-function-function-emit-string-to-upper-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-367254172) | `mlc/codegen/codegen_builtins_alloc.ml:2747` | 94 | 92 | 1 | 0 | 0 | 9507.47 | 28.97 |
| [`mlc.codegen.codegen_builtins_alloc.emit_string_trim_ascii_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-string-trim-ascii-function-function-emit-string-trim-ascii-function-state-mlc-codegen-codegen-builtins-alloc-ml-1979931772) | `mlc/codegen/codegen_builtins_alloc.ml:2401` | 91 | 89 | 1 | 0 | 0 | 8697.94 | 29.55 |
| [`mlc.codegen.codegen_builtins_alloc.emit_value_to_string_function`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md#function-function-mlc-codegen-codegen-builtins-alloc-emit-value-to-string-function-function-emit-value-to-string-function-state-mlc-codegen-codegen-builtins-alloc-ml-586077162) | `mlc/codegen/codegen_builtins_alloc.ml:859` | 212 | 210 | 16 | 41 | 5 | 22281.98 | 16.66 |
| [`mlc.codegen.codegen_concurrent_gc.emit_coalesce_end`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-coalesce-end-function-emit-coalesce-end-state-mlc-codegen-codegen-concurrent-gc-ml-461936730) | `mlc/codegen/codegen_concurrent_gc.ml:571` | 32 | 30 | 1 | 0 | 0 | 2586.63 | 43.14 |
| [`mlc.codegen.codegen_concurrent_gc.emit_collect`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-collect-function-emit-collect-state-mlc-codegen-codegen-concurrent-gc-ml-1862035436) | `mlc/codegen/codegen_concurrent_gc.ml:1320` | 88 | 84 | 3 | 2 | 1 | 8154.45 | 29.79 |
| [`mlc.codegen.codegen_concurrent_gc.emit_frame_gate`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-frame-gate-function-emit-frame-gate-state-mlc-codegen-codegen-concurrent-gc-ml-2005127370) | `mlc/codegen/codegen_concurrent_gc.ml:1167` | 35 | 31 | 3 | 2 | 1 | 2692.55 | 41.9 |
| [`mlc.codegen.codegen_concurrent_gc.emit_frame_tick`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-frame-tick-function-emit-frame-tick-state-mlc-codegen-codegen-concurrent-gc-ml-828392070) | `mlc/codegen/codegen_concurrent_gc.ml:1205` | 17 | 15 | 1 | 0 | 0 | 982.29 | 52.07 |
| [`mlc.codegen.codegen_concurrent_gc.emit_free_flatten`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-free-flatten-function-emit-free-flatten-state-mlc-codegen-codegen-concurrent-gc-ml-765104454) | `mlc/codegen/codegen_concurrent_gc.ml:235` | 30 | 28 | 1 | 0 | 0 | 2386.25 | 43.99 |
| [`mlc.codegen.codegen_concurrent_gc.emit_free_index_update`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-free-index-update-function-emit-free-index-update-state-mlc-codegen-codegen-concurrent-gc-ml-1194294184) | `mlc/codegen/codegen_concurrent_gc.ml:342` | 88 | 84 | 3 | 2 | 1 | 8399.03 | 29.7 |
| [`mlc.codegen.codegen_concurrent_gc.emit_free_merge`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-free-merge-function-emit-free-merge-state-mlc-codegen-codegen-concurrent-gc-ml-585741254) | `mlc/codegen/codegen_concurrent_gc.ml:215` | 17 | 15 | 1 | 0 | 0 | 1051.5 | 51.87 |
| [`mlc.codegen.codegen_concurrent_gc.emit_free_push`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-free-push-function-emit-free-push-state-mlc-codegen-codegen-concurrent-gc-ml-779324812) | `mlc/codegen/codegen_concurrent_gc.ml:180` | 32 | 28 | 3 | 2 | 1 | 2531.47 | 42.93 |
| [`mlc.codegen.codegen_concurrent_gc.emit_free_stats`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-free-stats-function-emit-free-stats-state-mlc-codegen-codegen-concurrent-gc-ml-1705844124) | `mlc/codegen/codegen_concurrent_gc.ml:433` | 71 | 67 | 3 | 2 | 1 | 6467.68 | 32.53 |
| [`mlc.codegen.codegen_concurrent_gc.emit_free_take`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-free-take-function-emit-free-take-state-mlc-codegen-codegen-concurrent-gc-ml-50248700) | `mlc/codegen/codegen_concurrent_gc.ml:271` | 62 | 59 | 2 | 1 | 1 | 5559.93 | 34.41 |
| [`mlc.codegen.codegen_concurrent_gc.emit_heap_free_stat`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-heap-free-stat-function-emit-heap-free-stat-state-byte-sum-mlc-codegen-codegen-concurrent-gc-ml-1943389042) | `mlc/codegen/codegen_concurrent_gc.ml:508` | 23 | 19 | 3 | 2 | 1 | 1128.3 | 48.52 |
| [`mlc.codegen.codegen_concurrent_gc.emit_request`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-request-function-emit-request-state-mlc-codegen-codegen-concurrent-gc-ml-1529982796) | `mlc/codegen/codegen_concurrent_gc.ml:1248` | 66 | 65 | 4 | 4 | 2 | 5774.73 | 33.43 |
| [`mlc.codegen.codegen_concurrent_gc.emit_reuse_end`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-reuse-end-function-emit-reuse-end-state-mlc-codegen-codegen-concurrent-gc-ml-1043991100) | `mlc/codegen/codegen_concurrent_gc.ml:534` | 32 | 30 | 1 | 0 | 0 | 2586.63 | 43.14 |
| [`mlc.codegen.codegen_concurrent_gc.emit_reuse_publish`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-reuse-publish-function-emit-reuse-publish-state-mlc-codegen-codegen-concurrent-gc-ml-803921096) | `mlc/codegen/codegen_concurrent_gc.ml:679` | 102 | 97 | 4 | 3 | 1 | 10104.9 | 27.61 |
| [`mlc.codegen.codegen_concurrent_gc.emit_reuse_snapshot`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-reuse-snapshot-function-emit-reuse-snapshot-state-mlc-codegen-codegen-concurrent-gc-ml-2082369434) | `mlc/codegen/codegen_concurrent_gc.ml:784` | 364 | 359 | 4 | 3 | 1 | 40543.92 | 11.33 |
| [`mlc.codegen.codegen_concurrent_gc.emit_satb_pop`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-satb-pop-function-emit-satb-pop-state-mlc-codegen-codegen-concurrent-gc-ml-2098694756) | `mlc/codegen/codegen_concurrent_gc.ml:153` | 24 | 22 | 1 | 0 | 0 | 1821.91 | 46.93 |
| [`mlc.codegen.codegen_concurrent_gc.emit_satb_record`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-satb-record-function-emit-satb-record-state-mlc-codegen-codegen-concurrent-gc-ml-1227143900) | `mlc/codegen/codegen_concurrent_gc.ml:72` | 72 | 70 | 1 | 0 | 0 | 6745.5 | 32.54 |
| [`mlc.codegen.codegen_concurrent_gc.emit_stage_flush`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-stage-flush-function-emit-stage-flush-state-mlc-codegen-codegen-concurrent-gc-ml-1758857640) | `mlc/codegen/codegen_concurrent_gc.ml:639` | 37 | 33 | 3 | 2 | 1 | 3101.78 | 40.94 |
| [`mlc.codegen.codegen_concurrent_gc.emit_stage_push`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-stage-push-function-emit-stage-push-state-mlc-codegen-codegen-concurrent-gc-ml-1028927650) | `mlc/codegen/codegen_concurrent_gc.ml:606` | 30 | 26 | 3 | 2 | 1 | 2393.76 | 43.71 |
| [`mlc.codegen.codegen_concurrent_gc.emit_worker`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-emit-worker-function-emit-worker-state-mlc-codegen-codegen-concurrent-gc-ml-1044421100) | `mlc/codegen/codegen_concurrent_gc.ml:1225` | 19 | 19 | 3 | 2 | 1 | 1369.84 | 49.74 |
| [`mlc.codegen.codegen_concurrent_gc.enabled`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-enabled-function-enabled-state-mlc-codegen-codegen-concurrent-gc-ml-1973447018) | `mlc/codegen/codegen_concurrent_gc.ml:35` | 3 | 1 | 1 | 0 | 0 | 66.61 | 76.69 |
| [`mlc.codegen.codegen_concurrent_gc.ensure_data`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-ensure-data-function-ensure-data-state-mlc-codegen-codegen-concurrent-gc-ml-2106950210) | `mlc/codegen/codegen_concurrent_gc.ml:41` | 27 | 19 | 7 | 6 | 1 | 2024.07 | 44.68 |
| [`mlc.codegen.codegen_concurrent_gc.satb_capacity`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md#function-function-mlc-codegen-codegen-concurrent-gc-satb-capacity-function-satb-capacity-state-mlc-codegen-codegen-concurrent-gc-ml-2026097214) | `mlc/codegen/codegen_concurrent_gc.ml:17` | 13 | 13 | 13 | 17 | 3 | 738.75 | 53.87 |
| [`mlc.codegen.codegen_core.__init__`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-init-function-init-state-mlc-codegen-codegen-core-ml-601790500) | `mlc/codegen/codegen_core.ml:833` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_core._add_extern_imports`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-add-extern-imports-function-add-extern-imports-state-mlc-codegen-codegen-core-ml-1096554156) | `mlc/codegen/codegen_core.ml:967` | 37 | 35 | 21 | 37 | 4 | 1766.75 | 40.23 |
| [`mlc.codegen.codegen_core._alias_scope_lookup`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-alias-scope-lookup-function-alias-scope-lookup-state-alias-mlc-codegen-codegen-core-ml-1477581362) | `mlc/codegen/codegen_core.ml:1093` | 18 | 16 | 10 | 13 | 3 | 813.94 | 50.89 |
| [`mlc.codegen.codegen_core._alias_scoped_key`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-alias-scoped-key-function-alias-scoped-key-filename-alias-mlc-codegen-codegen-core-ml-444913014) | `mlc/codegen/codegen_core.ml:1085` | 5 | 5 | 5 | 4 | 1 | 199.65 | 67.97 |
| [`mlc.codegen.codegen_core._append_unique`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-append-unique-function-append-unique-vals-v-mlc-codegen-codegen-core-ml-2130500377) | `mlc/codegen/codegen_core.ml:374` | 9 | 7 | 5 | 7 | 3 | 304.31 | 61.12 |
| [`mlc.codegen.codegen_core._apply_import_alias`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-apply-import-alias-function-apply-import-alias-state-qname-mlc-codegen-codegen-core-ml-976862152) | `mlc/codegen/codegen_core.ml:1114` | 42 | 32 | 19 | 32 | 4 | 1418.58 | 39.97 |
| [`mlc.codegen.codegen_core._arr_contains`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-arr-contains-function-arr-contains-arr-value-mlc-codegen-codegen-core-ml-1072187305) | `mlc/codegen/codegen_core.ml:1925` | 7 | 6 | 5 | 5 | 2 | 267.19 | 63.9 |
| [`mlc.codegen.codegen_core._cold_block_frame_items`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-cold-block-frame-items-function-cold-block-frame-items-frame-mlc-codegen-codegen-core-ml-257496788) | `mlc/codegen/codegen_core.ml:1467` | 7 | 5 | 4 | 3 | 1 | 207.45 | 64.8 |
| [`mlc.codegen.codegen_core._collect_pending_helpers`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-collect-pending-helpers-function-collect-pending-helpers-state-emitted-index-mlc-codegen-codegen-core-ml-2122030713) | `mlc/codegen/codegen_core.ml:2340` | 29 | 31 | 15 | 32 | 3 | 1369.99 | 44.12 |
| [`mlc.codegen.codegen_core._current_file_package_prefix`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-current-file-package-prefix-function-current-file-package-prefix-state-mlc-codegen-codegen-core-ml-405124012) | `mlc/codegen/codegen_core.ml:1163` | 4 | 3 | 2 | 1 | 1 | 97.67 | 72.67 |
| [`mlc.codegen.codegen_core._current_function_prefix`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-current-function-prefix-function-current-function-prefix-state-mlc-codegen-codegen-core-ml-1933834288) | `mlc/codegen/codegen_core.ml:1170` | 9 | 5 | 4 | 4 | 2 | 319.63 | 61.11 |
| [`mlc.codegen.codegen_core._emit_helper_by_label`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-function-emit-helper-by-label-state-lbl-mlc-codegen-codegen-core-ml-1375139322) | `mlc/codegen/codegen_core.ml:2288` | 11 | 16 | 8 | 7 | 1 | 588.83 | 56.81 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group0`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group0-function-emit-helper-by-label-group0-state-lbl-mlc-codegen-codegen-core-ml-601287338) | `mlc/codegen/codegen_core.ml:2097` | 54 | 99 | 50 | 50 | 2 | 4791.84 | 29.71 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group1`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group1-function-emit-helper-by-label-group1-state-lbl-mlc-codegen-codegen-core-ml-1866673370) | `mlc/codegen/codegen_core.ml:2154` | 13 | 21 | 11 | 10 | 1 | 774.52 | 53.99 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group2`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group2-function-emit-helper-by-label-group2-state-lbl-mlc-codegen-codegen-core-ml-1090914018) | `mlc/codegen/codegen_core.ml:2170` | 13 | 21 | 11 | 10 | 1 | 768.21 | 54.02 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group3`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group3-function-emit-helper-by-label-group3-state-lbl-mlc-codegen-codegen-core-ml-831714354) | `mlc/codegen/codegen_core.ml:2186` | 13 | 21 | 11 | 10 | 1 | 774.52 | 53.99 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group4`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group4-function-emit-helper-by-label-group4-state-lbl-mlc-codegen-codegen-core-ml-1676083794) | `mlc/codegen/codegen_core.ml:2202` | 14 | 23 | 12 | 11 | 1 | 859.56 | 52.84 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group5`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group5-function-emit-helper-by-label-group5-state-lbl-mlc-codegen-codegen-core-ml-1758662258) | `mlc/codegen/codegen_core.ml:2219` | 15 | 25 | 13 | 12 | 1 | 946.09 | 51.76 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_group6`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-group6-function-emit-helper-by-label-group6-state-lbl-mlc-codegen-codegen-core-ml-1657138890) | `mlc/codegen/codegen_core.ml:2237` | 16 | 27 | 14 | 13 | 1 | 1034.01 | 50.74 |
| [`mlc.codegen.codegen_core._emit_helper_by_label_other`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-helper-by-label-other-function-emit-helper-by-label-other-state-lbl-mlc-codegen-codegen-core-ml-2101739024) | `mlc/codegen/codegen_core.ml:2256` | 29 | 53 | 27 | 26 | 1 | 2290.7 | 40.94 |
| [`mlc.codegen.codegen_core._expr_temp_live_by_reg_get`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-live-by-reg-get-function-expr-temp-live-by-reg-get-state-reg-mlc-codegen-codegen-core-ml-1843874942) | `mlc/codegen/codegen_core.ml:426` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.codegen.codegen_core._expr_temp_live_by_reg_remove`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-live-by-reg-remove-function-expr-temp-live-by-reg-remove-state-reg-mlc-codegen-codegen-core-ml-1774523718) | `mlc/codegen/codegen_core.ml:439` | 4 | 2 | 1 | 0 | 0 | 85.11 | 73.22 |
| [`mlc.codegen.codegen_core._expr_temp_live_by_reg_set`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-live-by-reg-set-function-expr-temp-live-by-reg-set-state-reg-tmp-mlc-codegen-codegen-core-ml-1426865513) | `mlc/codegen/codegen_core.ml:432` | 4 | 2 | 1 | 0 | 0 | 102.8 | 72.64 |
| [`mlc.codegen.codegen_core._expr_temp_named_get`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-named-get-function-expr-temp-named-get-entries-key-defaultv-mlc-codegen-codegen-core-ml-411406927) | `mlc/codegen/codegen_core.ml:386` | 8 | 7 | 6 | 6 | 2 | 358.15 | 61.61 |
| [`mlc.codegen.codegen_core._expr_temp_named_remove`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-named-remove-function-expr-temp-named-remove-entries-key-mlc-codegen-codegen-core-ml-555371812) | `mlc/codegen/codegen_core.ml:413` | 10 | 9 | 6 | 6 | 2 | 396.82 | 59.18 |
| [`mlc.codegen.codegen_core._expr_temp_named_set`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-named-set-function-expr-temp-named-set-entries-key-value-mlc-codegen-codegen-core-ml-1101421503) | `mlc/codegen/codegen_core.ml:397` | 13 | 9 | 6 | 8 | 3 | 474.17 | 56.16 |
| [`mlc.codegen.codegen_core._expr_temp_reserved_dec`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-reserved-dec-function-expr-temp-reserved-dec-state-reg-mlc-codegen-codegen-core-ml-2003649144) | `mlc/codegen/codegen_core.ml:459` | 10 | 7 | 3 | 2 | 1 | 319.63 | 60.24 |
| [`mlc.codegen.codegen_core._expr_temp_reserved_get`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-reserved-get-function-expr-temp-reserved-get-state-reg-mlc-codegen-codegen-core-ml-294996296) | `mlc/codegen/codegen_core.ml:446` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.codegen.codegen_core._expr_temp_reserved_set`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-temp-reserved-set-function-expr-temp-reserved-set-state-reg-value-mlc-codegen-codegen-core-ml-24002835) | `mlc/codegen/codegen_core.ml:452` | 4 | 2 | 1 | 0 | 0 | 102.8 | 72.64 |
| [`mlc.codegen.codegen_core._flatten_member_chain_as_qualname`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-flatten-member-chain-as-qualname-function-flatten-member-chain-as-qualname-expr-mlc-codegen-codegen-core-ml-1396342940) | `mlc/codegen/codegen_core.ml:1070` | 12 | 10 | 8 | 8 | 2 | 530.1 | 56.31 |
| [`mlc.codegen.codegen_core._helper_rank`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-helper-rank-function-helper-rank-lbl-mlc-codegen-codegen-core-ml-1240378861) | `mlc/codegen/codegen_core.ml:2303` | 34 | 5 | 3 | 3 | 2 | 1897.98 | 43.23 |
| [`mlc.codegen.codegen_core._helper_supported`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-helper-supported-function-helper-supported-lbl-mlc-codegen-codegen-core-ml-877322769) | `mlc/codegen/codegen_core.ml:1966` | 128 | 251 | 141 | 140 | 1 | 8665.32 | 7.5 |
| [`mlc.codegen.codegen_core._import_pair_gt`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-import-pair-gt-function-import-pair-gt-a-b-mlc-codegen-codegen-core-ml-1977412070) | `mlc/codegen/codegen_core.ml:932` | 14 | 15 | 10 | 9 | 1 | 644.05 | 53.99 |
| [`mlc.codegen.codegen_core._import_string_gt`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-import-string-gt-function-import-string-gt-a-b-mlc-codegen-codegen-core-ml-1926425052) | `mlc/codegen/codegen_core.ml:913` | 16 | 16 | 6 | 6 | 2 | 540.54 | 53.79 |
| [`mlc.codegen.codegen_core._imports_get_funcs`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-imports-get-funcs-function-imports-get-funcs-imports-dll-mlc-codegen-codegen-core-ml-1430142115) | `mlc/codegen/codegen_core.ml:495` | 11 | 9 | 7 | 9 | 3 | 433.82 | 57.88 |
| [`mlc.codegen.codegen_core._imports_set_funcs`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-imports-set-funcs-function-imports-set-funcs-imports-dll-funcs-mlc-codegen-codegen-core-ml-902529964) | `mlc/codegen/codegen_core.ml:509` | 11 | 8 | 5 | 5 | 2 | 423.73 | 58.22 |
| [`mlc.codegen.codegen_core._is_internal_helper_label`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-is-internal-helper-label-function-is-internal-helper-label-lbl-mlc-codegen-codegen-core-ml-214788387) | `mlc/codegen/codegen_core.ml:1955` | 8 | 11 | 6 | 5 | 1 | 301.6 | 62.13 |
| [`mlc.codegen.codegen_core._line_from_pos`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-line-from-pos-function-line-from-pos-state-pos-filename-mlc-codegen-codegen-core-ml-282494713) | `mlc/codegen/codegen_core.ml:1032` | 33 | 34 | 13 | 19 | 3 | 1137.85 | 43.73 |
| [`mlc.codegen.codegen_core._pos`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-pos-function-pos-node-mlc-codegen-codegen-core-ml-339808289) | `mlc/codegen/codegen_core.ml:1007` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_core._pretty_script`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-pretty-script-function-pretty-script-state-p-mlc-codegen-codegen-core-ml-148685144) | `mlc/codegen/codegen_core.ml:839` | 35 | 28 | 16 | 22 | 3 | 1598.09 | 41.73 |
| [`mlc.codegen.codegen_core._qualify_identifier`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-qualify-identifier-function-qualify-identifier-state-name-node-kind-mlc-codegen-codegen-core-ml-2040422059) | `mlc/codegen/codegen_core.ml:1182` | 16 | 13 | 7 | 7 | 2 | 514.3 | 53.81 |
| [`mlc.codegen.codegen_core._seed_data`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-seed-data-function-seed-data-cg-mlc-codegen-codegen-core-ml-907394887) | `mlc/codegen/codegen_core.ml:583` | 37 | 32 | 4 | 3 | 1 | 3281.14 | 40.63 |
| [`mlc.codegen.codegen_core._seed_rdata`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-seed-rdata-function-seed-rdata-cg-mlc-codegen-codegen-core-ml-1559276861) | `mlc/codegen/codegen_core.ml:523` | 53 | 50 | 2 | 1 | 1 | 5451.19 | 35.95 |
| [`mlc.codegen.codegen_core._sort_import_pairs`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-sort-import-pairs-function-sort-import-pairs-pairs-mlc-codegen-codegen-core-ml-150756412) | `mlc/codegen/codegen_core.ml:949` | 15 | 11 | 6 | 8 | 3 | 510 | 54.58 |
| [`mlc.codegen.codegen_core._source_for_dbg_filename`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-source-for-dbg-filename-function-source-for-dbg-filename-state-filename-mlc-codegen-codegen-core-ml-276669219) | `mlc/codegen/codegen_core.ml:1013` | 16 | 11 | 10 | 15 | 4 | 583.46 | 53.02 |
| [`mlc.codegen.codegen_core._spill_live_expr_value_temps`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-spill-live-expr-value-temps-function-spill-live-expr-value-temps-state-mlc-codegen-codegen-core-ml-1066639104) | `mlc/codegen/codegen_core.ml:1284` | 12 | 13 | 9 | 11 | 2 | 706.39 | 55.3 |
| [`mlc.codegen.codegen_core._starts_with`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-starts-with-function-starts-with-text-prefix-mlc-codegen-codegen-core-ml-1683870160) | `mlc/codegen/codegen_core.ml:1912` | 10 | 12 | 7 | 7 | 2 | 432.66 | 58.79 |
| [`mlc.codegen.codegen_core._str_less_ascii`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-str-less-ascii-function-str-less-ascii-a-b-mlc-codegen-codegen-core-ml-181873084) | `mlc/codegen/codegen_core.ml:1935` | 17 | 19 | 7 | 8 | 2 | 629.75 | 52.62 |
| [`mlc.codegen.codegen_core._sync_asm_before_call_live`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-sync-asm-before-call-live-function-sync-asm-before-call-live-state-mlc-codegen-codegen-core-ml-1220244748) | `mlc/codegen/codegen_core.ml:486` | 6 | 3 | 2 | 1 | 1 | 122.62 | 68.13 |
| [`mlc.codegen.codegen_core._sync_expr_temp_root_count`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-sync-expr-temp-root-count-function-sync-expr-temp-root-count-state-mlc-codegen-codegen-core-ml-1801879420) | `mlc/codegen/codegen_core.ml:472` | 11 | 12 | 5 | 4 | 1 | 479.22 | 57.84 |
| [`mlc.codegen.codegen_core._track_call_label`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-track-call-label-function-track-call-label-state-lbl-mlc-codegen-codegen-core-ml-1543685810) | `mlc/codegen/codegen_core.ml:878` | 6 | 6 | 4 | 3 | 1 | 230.7 | 65.94 |
| [`mlc.codegen.codegen_core.add_import_symbol`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-add-import-symbol-function-add-import-symbol-state-dll-sym-mlc-codegen-codegen-core-ml-1069918773) | `mlc/codegen/codegen_core.ml:902` | 8 | 8 | 5 | 4 | 1 | 357.58 | 61.75 |
| [`mlc.codegen.codegen_core.alloc_expr_temps`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-alloc-expr-temps-function-alloc-expr-temps-state-size-mlc-codegen-codegen-core-ml-2015718275) | `mlc/codegen/codegen_core.ml:1202` | 26 | 27 | 8 | 7 | 1 | 999.76 | 47.05 |
| [`mlc.codegen.codegen_core.alloc_expr_value_temp`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-alloc-expr-value-temp-function-alloc-expr-value-temp-state-prefer-reg-mlc-codegen-codegen-core-ml-1136061953) | `mlc/codegen/codegen_core.ml:1347` | 25 | 23 | 13 | 19 | 3 | 1071.68 | 46.54 |
| [`mlc.codegen.codegen_core.cg_core_init`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-cg-core-init-function-cg-core-init-state-mlc-codegen-codegen-core-ml-121868868) | `mlc/codegen/codegen_core.ml:827` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.codegen.codegen_core.cg_core_new`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-cg-core-new-function-cg-core-new-source-filename-import-aliases-extern-sigs-extern-structs-target-heap-config-mlc-codegen-codegen-core-ml-166396853) | `mlc/codegen/codegen_core.ml:638` | 186 | 19 | 13 | 18 | 3 | 5932.71 | 22.32 |
| [`mlc.codegen.codegen_core.core_error`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-core-error-function-core-error-state-msg-node-mlc-codegen-codegen-core-ml-458624551) | `mlc/codegen/codegen_core.ml:1547` | 5 | 4 | 2 | 1 | 1 | 173.92 | 68.8 |
| [`mlc.codegen.codegen_core.defer_cold_block`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-defer-cold-block-function-defer-cold-block-state-label-emitter-mlc-codegen-codegen-core-ml-464817104) | `mlc/codegen/codegen_core.ml:1496` | 18 | 14 | 10 | 12 | 3 | 1010.81 | 50.23 |
| [`mlc.codegen.codegen_core.emit_dbg_line`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-dbg-line-function-emit-dbg-line-state-node-mlc-codegen-codegen-core-ml-1632173688) | `mlc/codegen/codegen_core.ml:1556` | 44 | 40 | 22 | 32 | 3 | 2608.34 | 37.27 |
| [`mlc.codegen.codegen_core.emit_deferred_cold_blocks`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-deferred-cold-blocks-function-emit-deferred-cold-blocks-state-mlc-codegen-codegen-core-ml-348961366) | `mlc/codegen/codegen_core.ml:1517` | 17 | 14 | 8 | 10 | 3 | 808.85 | 51.72 |
| [`mlc.codegen.codegen_core.emit_force_xmm0_to_float_value`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-force-xmm0-to-float-value-function-emit-force-xmm0-to-float-value-state-mlc-codegen-codegen-core-ml-239107252) | `mlc/codegen/codegen_core.ml:1737` | 18 | 16 | 1 | 0 | 0 | 1112.28 | 51.15 |
| [`mlc.codegen.codegen_core.emit_jmp_if_false_rax`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-jmp-if-false-rax-function-emit-jmp-if-false-rax-state-false-label-mlc-codegen-codegen-core-ml-1085469272) | `mlc/codegen/codegen_core.ml:1815` | 61 | 59 | 1 | 0 | 0 | 5149.49 | 34.93 |
| [`mlc.codegen.codegen_core.emit_load_var`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-load-var-function-emit-load-var-state-name-node-mlc-codegen-codegen-core-ml-1640032077) | `mlc/codegen/codegen_core.ml:1607` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.codegen.codegen_core.emit_normalize_xmm0_for_double_consumer`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-normalize-xmm0-for-double-consumer-function-emit-normalize-xmm0-for-double-consumer-state-mlc-codegen-codegen-core-ml-924766702) | `mlc/codegen/codegen_core.ml:1710` | 22 | 20 | 1 | 0 | 0 | 1332.97 | 48.7 |
| [`mlc.codegen.codegen_core.emit_normalize_xmm0_to_value`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-normalize-xmm0-to-value-function-emit-normalize-xmm0-to-value-state-mlc-codegen-codegen-core-ml-1541917136) | `mlc/codegen/codegen_core.ml:1671` | 32 | 30 | 1 | 0 | 0 | 2251.95 | 43.56 |
| [`mlc.codegen.codegen_core.emit_store_var`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-store-var-function-emit-store-var-state-name-node-mlc-codegen-codegen-core-ml-681696745) | `mlc/codegen/codegen_core.ml:1615` | 3 | 1 | 1 | 0 | 0 | 81.41 | 76.08 |
| [`mlc.codegen.codegen_core.emit_struct_field_dispatch`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-struct-field-dispatch-function-emit-struct-field-dispatch-state-field-mlc-codegen-codegen-core-ml-821142380) | `mlc/codegen/codegen_core.ml:1896` | 3 | 1 | 1 | 0 | 0 | 36.54 | 78.52 |
| [`mlc.codegen.codegen_core.emit_struct_field_index_dispatch`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-struct-field-index-dispatch-function-emit-struct-field-index-dispatch-state-field-mlc-codegen-codegen-core-ml-1713913244) | `mlc/codegen/codegen_core.ml:1889` | 3 | 1 | 1 | 0 | 0 | 36.54 | 78.52 |
| [`mlc.codegen.codegen_core.emit_to_double_xmm`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-to-double-xmm-function-emit-to-double-xmm-state-xmm-fail-label-mlc-codegen-codegen-core-ml-1685662773) | `mlc/codegen/codegen_core.ml:1760` | 47 | 39 | 7 | 6 | 1 | 3304.58 | 37.94 |
| [`mlc.codegen.codegen_core.emit_used_helpers`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-used-helpers-function-emit-used-helpers-state-mlc-codegen-codegen-core-ml-1846412650) | `mlc/codegen/codegen_core.ml:2373` | 61 | 49 | 23 | 48 | 5 | 2420.22 | 34.27 |
| [`mlc.codegen.codegen_core.emit_writefile`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-writefile-function-emit-writefile-state-buf-label-length-mlc-codegen-codegen-core-ml-669236840) | `mlc/codegen/codegen_core.ml:1623` | 5 | 3 | 1 | 0 | 0 | 179.85 | 68.83 |
| [`mlc.codegen.codegen_core.emit_writefile_ptr_len`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-writefile-ptr-len-function-emit-writefile-ptr-len-state-mlc-codegen-codegen-core-ml-1259094248) | `mlc/codegen/codegen_core.ml:1631` | 8 | 6 | 1 | 0 | 0 | 338.21 | 62.46 |
| [`mlc.codegen.codegen_core.emit_writefile_ptr_len_stderr`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-writefile-ptr-len-stderr-function-emit-writefile-ptr-len-stderr-state-mlc-codegen-codegen-core-ml-1237776810) | `mlc/codegen/codegen_core.ml:1642` | 15 | 13 | 1 | 0 | 0 | 893.05 | 53.55 |
| [`mlc.codegen.codegen_core.emit_writefile_stderr`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-emit-writefile-stderr-function-emit-writefile-stderr-state-buf-label-length-mlc-codegen-codegen-core-ml-754523848) | `mlc/codegen/codegen_core.ml:1663` | 5 | 3 | 1 | 0 | 0 | 179.85 | 68.83 |
| [`mlc.codegen.codegen_core.ensure_var`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-ensure-var-function-ensure-var-state-name-mlc-codegen-codegen-core-ml-264316497) | `mlc/codegen/codegen_core.ml:1538` | 4 | 3 | 2 | 1 | 1 | 89.86 | 72.92 |
| [`mlc.codegen.codegen_core.expr_value_temp_load`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-value-temp-load-function-expr-value-temp-load-state-dst-tmp-mlc-codegen-codegen-core-ml-53924732) | `mlc/codegen/codegen_core.ml:1408` | 12 | 10 | 6 | 6 | 2 | 510.09 | 56.69 |
| [`mlc.codegen.codegen_core.expr_value_temp_offset`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-value-temp-offset-function-expr-value-temp-offset-state-tmp-mlc-codegen-codegen-core-ml-584030763) | `mlc/codegen/codegen_core.ml:1424` | 8 | 6 | 6 | 5 | 1 | 393.5 | 61.32 |
| [`mlc.codegen.codegen_core.expr_value_temp_store_rax`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-value-temp-store-rax-function-expr-value-temp-store-rax-state-tmp-mlc-codegen-codegen-core-ml-2049784547) | `mlc/codegen/codegen_core.ml:1376` | 10 | 8 | 4 | 3 | 1 | 398.35 | 59.44 |
| [`mlc.codegen.codegen_core.expr_value_temp_store_reg`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-expr-value-temp-store-reg-function-expr-value-temp-store-reg-state-tmp-reg-mlc-codegen-codegen-core-ml-550453229) | `mlc/codegen/codegen_core.ml:1391` | 12 | 12 | 6 | 5 | 1 | 534.38 | 56.55 |
| [`mlc.codegen.codegen_core.free_expr_temps`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-free-expr-temps-function-free-expr-temps-state-size-mlc-codegen-codegen-core-ml-683362087) | `mlc/codegen/codegen_core.ml:1235` | 18 | 20 | 7 | 6 | 1 | 575.34 | 52.35 |
| [`mlc.codegen.codegen_core.free_expr_value_temp`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-free-expr-value-temp-function-free-expr-value-temp-state-tmp-mlc-codegen-codegen-core-ml-1510979115) | `mlc/codegen/codegen_core.ml:1436` | 20 | 17 | 10 | 12 | 3 | 895.17 | 49.61 |
| [`mlc.codegen.codegen_core.in_function`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-in-function-function-in-function-state-mlc-codegen-codegen-core-ml-1199782140) | `mlc/codegen/codegen_core.ml:887` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.codegen.codegen_core.new_label_id`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-new-label-id-function-new-label-id-state-mlc-codegen-codegen-core-ml-995776928) | `mlc/codegen/codegen_core.ml:893` | 4 | 2 | 1 | 0 | 0 | 71.7 | 73.74 |
| [`mlc.codegen.codegen_core.pop_cold_block_scope`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-pop-cold-block-scope-function-pop-cold-block-scope-state-mlc-codegen-codegen-core-ml-880099660) | `mlc/codegen/codegen_core.ml:1477` | 14 | 10 | 5 | 5 | 2 | 530 | 55.25 |
| [`mlc.codegen.codegen_core.push_cold_block_scope`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-push-cold-block-scope-function-push-cold-block-scope-state-mlc-codegen-codegen-core-ml-1356668072) | `mlc/codegen/codegen_core.ml:1459` | 5 | 4 | 2 | 1 | 1 | 188.87 | 68.55 |
| [`mlc.codegen.codegen_core.release_expr_temp_regs`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-release-expr-temp-regs-function-release-expr-temp-regs-state-regs-mlc-codegen-codegen-core-ml-1676246493) | `mlc/codegen/codegen_core.ml:1334` | 9 | 8 | 6 | 6 | 2 | 360 | 60.48 |
| [`mlc.codegen.codegen_core.release_expr_temps`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-release-expr-temps-function-release-expr-temps-state-size-mlc-codegen-codegen-core-ml-1399238923) | `mlc/codegen/codegen_core.ml:1261` | 18 | 20 | 7 | 6 | 1 | 575.34 | 52.35 |
| [`mlc.codegen.codegen_core.reserve_expr_temp_regs`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-reserve-expr-temp-regs-function-reserve-expr-temp-regs-state-regs-mlc-codegen-codegen-core-ml-1262042661) | `mlc/codegen/codegen_core.ml:1300` | 30 | 27 | 16 | 29 | 5 | 1527.33 | 43.33 |
| [`mlc.codegen.codegen_core.reset_helper_tracking`](File-mlc-codegen-codegen-core-ml-528695596.md#function-function-mlc-codegen-codegen-core-reset-helper-tracking-function-reset-helper-tracking-state-mlc-codegen-codegen-core-ml-2008871044) | `mlc/codegen/codegen_core.ml:1902` | 7 | 5 | 1 | 0 | 0 | 183.94 | 65.57 |
| [`mlc.codegen.codegen_expr._abi_param_is_double`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-abi-param-is-double-function-abi-param-is-double-abi-ty-mlc-codegen-codegen-expr-ml-1010111637) | `mlc/codegen/codegen_expr.ml:12608` | 6 | 3 | 4 | 3 | 1 | 235.23 | 65.88 |
| [`mlc.codegen.codegen_expr._abi_param_is_wide`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-abi-param-is-wide-function-abi-param-is-wide-param-mlc-codegen-codegen-expr-ml-1328510296) | `mlc/codegen/codegen_expr.ml:13156` | 5 | 4 | 4 | 3 | 1 | 280.54 | 67.07 |
| [`mlc.codegen.codegen_expr._abi_ty_to_str`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-abi-ty-to-str-function-abi-ty-to-str-abi-ty-mlc-codegen-codegen-expr-ml-673719793) | `mlc/codegen/codegen_expr.ml:12071` | 9 | 10 | 6 | 8 | 2 | 329.42 | 60.75 |
| [`mlc.codegen.codegen_expr._alias_lookup`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-alias-lookup-inline-function-alias-lookup-alias-map-key-mlc-codegen-codegen-expr-ml-837732516) | `mlc/codegen/codegen_expr.ml:1280` | 15 | 13 | 9 | 12 | 3 | 619.26 | 53.59 |
| [`mlc.codegen.codegen_expr._alias_lookup_array_exact`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-alias-lookup-array-exact-inline-function-alias-lookup-array-exact-alias-map-key-mlc-codegen-codegen-expr-ml-108088364) | `mlc/codegen/codegen_expr.ml:1298` | 10 | 8 | 7 | 9 | 3 | 420.6 | 58.87 |
| [`mlc.codegen.codegen_expr._alias_target_for_base`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-alias-target-for-base-function-alias-target-for-base-state-base-mlc-codegen-codegen-expr-ml-677820043) | `mlc/codegen/codegen_expr.ml:1368` | 15 | 15 | 8 | 8 | 2 | 630 | 53.67 |
| [`mlc.codegen.codegen_expr._apply_import_alias`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-apply-import-alias-function-apply-import-alias-state-qname-mlc-codegen-codegen-expr-ml-318875280) | `mlc/codegen/codegen_expr.ml:1311` | 33 | 31 | 14 | 22 | 4 | 1333.9 | 43.11 |
| [`mlc.codegen.codegen_expr._arr_has_str`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-arr-has-str-inline-function-arr-has-str-arr-value-mlc-codegen-codegen-expr-ml-1249794348) | `mlc/codegen/codegen_expr.ml:1347` | 7 | 6 | 5 | 5 | 2 | 274.79 | 63.81 |
| [`mlc.codegen.codegen_expr._binary_field_bits`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-binary-field-bits-function-binary-field-bits-typ-mlc-codegen-codegen-expr-ml-1934594296) | `mlc/codegen/codegen_expr.ml:2107` | 6 | 7 | 7 | 6 | 1 | 210.83 | 65.81 |
| [`mlc.codegen.codegen_expr._builtin_label`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-builtin-label-inline-function-builtin-label-name-mlc-codegen-codegen-expr-ml-1717663613) | `mlc/codegen/codegen_expr.ml:739` | 57 | 108 | 54 | 53 | 1 | 3411 | 29.7 |
| [`mlc.codegen.codegen_expr._call_args_have_stack_variadic`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-call-args-have-stack-variadic-function-call-args-have-stack-variadic-args-mlc-codegen-codegen-expr-ml-1023336562) | `mlc/codegen/codegen_expr.ml:13766` | 8 | 7 | 8 | 8 | 2 | 437.59 | 60.73 |
| [`mlc.codegen.codegen_expr._cg_expr_try_const_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-cg-expr-try-const-value-function-cg-expr-try-const-value-state-expr-preserve-unary-float-mlc-codegen-codegen-expr-ml-27667210) | `mlc/codegen/codegen_expr.ml:1812` | 60 | 56 | 28 | 48 | 4 | 3367.63 | 32.75 |
| [`mlc.codegen.codegen_expr._coerce_name`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-coerce-name-inline-function-coerce-name-v-mlc-codegen-codegen-expr-ml-2073764020) | `mlc/codegen/codegen_expr.ml:451` | 13 | 14 | 8 | 9 | 2 | 447.08 | 56.07 |
| [`mlc.codegen.codegen_expr._compile_symbol_has`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-compile-symbol-has-inline-function-compile-symbol-has-state-key-mlc-codegen-codegen-expr-ml-1426967752) | `mlc/codegen/codegen_expr.ml:728` | 8 | 11 | 7 | 6 | 1 | 471.06 | 60.64 |
| [`mlc.codegen.codegen_expr._concat_leaf_is_pure`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-concat-leaf-is-pure-function-concat-leaf-is-pure-state-expr-mlc-codegen-codegen-expr-ml-1384263449) | `mlc/codegen/codegen_expr.ml:5672` | 10 | 14 | 10 | 9 | 1 | 639.53 | 57.19 |
| [`mlc.codegen.codegen_expr._contains_nested_fn`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-contains-nested-fn-function-contains-nested-fn-node-mlc-codegen-codegen-expr-ml-757988883) | `mlc/codegen/codegen_expr.ml:12557` | 38 | 34 | 23 | 38 | 3 | 1719.77 | 39.79 |
| [`mlc.codegen.codegen_expr._declared_default_expr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-declared-default-expr-function-declared-default-expr-expr-qname-filename-mlc-codegen-codegen-expr-ml-1053162090) | `mlc/codegen/codegen_expr.ml:137` | 7 | 7 | 7 | 6 | 1 | 425 | 62.22 |
| [`mlc.codegen.codegen_expr._direct_user_call_enabled`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-direct-user-call-enabled-function-direct-user-call-enabled-state-qname-mlc-codegen-codegen-expr-ml-954144962) | `mlc/codegen/codegen_expr.ml:10966` | 3 | 1 | 1 | 0 | 0 | 64.53 | 76.79 |
| [`mlc.codegen.codegen_expr._emit_auto_errprop`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-auto-errprop-function-emit-auto-errprop-state-mlc-codegen-codegen-expr-ml-1427208816) | `mlc/codegen/codegen_expr.ml:12640` | 52 | 42 | 21 | 26 | 3 | 3378.01 | 35.03 |
| [`mlc.codegen.codegen_expr._emit_auto_errprop_cold_block`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-auto-errprop-cold-block-function-emit-auto-errprop-cold-block-state-mlc-codegen-codegen-expr-ml-2016839500) | `mlc/codegen/codegen_expr.ml:12702` | 9 | 5 | 5 | 4 | 1 | 416.15 | 60.17 |
| [`mlc.codegen.codegen_expr._emit_call_args_eval_recursive`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-call-args-eval-recursive-function-emit-call-args-eval-recursive-state-call-args-idx-nargs-base-off-mlc-codegen-codegen-expr-ml-103569979) | `mlc/codegen/codegen_expr.ml:14129` | 14 | 14 | 8 | 7 | 1 | 792.67 | 53.62 |
| [`mlc.codegen.codegen_expr._emit_concat_strings`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-concat-strings-function-emit-concat-strings-state-operands-mlc-codegen-codegen-expr-ml-2068311186) | `mlc/codegen/codegen_expr.ml:5700` | 79 | 70 | 10 | 14 | 3 | 6706.22 | 30.47 |
| [`mlc.codegen.codegen_expr._emit_declared_default`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-declared-default-function-emit-declared-default-state-expr-mlc-codegen-codegen-expr-ml-1951193) | `mlc/codegen/codegen_expr.ml:147` | 63 | 67 | 10 | 9 | 1 | 3108.84 | 34.95 |
| [`mlc.codegen.codegen_expr._emit_direct_struct_constructor`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-direct-struct-constructor-function-emit-direct-struct-constructor-state-scallee-sid-call-args-nargs-raw-class-constructor-mlc-codegen-codegen-expr-ml-961718066) | `mlc/codegen/codegen_expr.ml:11137` | 118 | 106 | 39 | 61 | 5 | 9343.63 | 21.76 |
| [`mlc.codegen.codegen_expr._emit_direct_user_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-direct-user-call-function-emit-direct-user-call-state-direct-user-name-call-args-nargs-mlc-codegen-codegen-expr-ml-265201574) | `mlc/codegen/codegen_expr.ml:11261` | 42 | 38 | 15 | 35 | 4 | 2691.71 | 38.56 |
| [`mlc.codegen.codegen_expr._emit_expr_array_lit`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-array-lit-function-emit-expr-array-lit-state-expr-mlc-codegen-codegen-expr-ml-1916635897) | `mlc/codegen/codegen_expr.ml:11965` | 58 | 44 | 14 | 27 | 4 | 2746.91 | 35.57 |
| [`mlc.codegen.codegen_expr._emit_expr_bin`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-bin-function-emit-expr-bin-state-expr-allow-float-box-elision-allow-float-tree-elision-mlc-codegen-codegen-expr-ml-2141209482) | `mlc/codegen/codegen_expr.ml:6101` | 1221 | 1170 | 126 | 190 | 5 | 132191.17 | 0 |
| [`mlc.codegen.codegen_expr._emit_expr_bool`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-bool-function-emit-expr-bool-state-expr-mlc-codegen-codegen-expr-ml-1473250299) | `mlc/codegen/codegen_expr.ml:3383` | 4 | 2 | 1 | 0 | 0 | 143.06 | 71.64 |
| [`mlc.codegen.codegen_expr._emit_expr_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-call-function-emit-expr-call-state-expr-skip-thread-method-false-mlc-codegen-codegen-expr-ml-813044451) | `mlc/codegen/codegen_expr.ml:7493` | 769 | 685 | 257 | 643 | 7 | 67346.69 | 0 |
| [`mlc.codegen.codegen_expr._emit_expr_call_early_builtins`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-call-early-builtins-function-emit-expr-call-early-builtins-state-callee-raw-name-call-args-nargs-mlc-codegen-codegen-expr-ml-1199270435) | `mlc/codegen/codegen_expr.ml:8417` | 1371 | 1271 | 274 | 515 | 7 | 154953.17 | 0 |
| [`mlc.codegen.codegen_expr._emit_expr_call_generic`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-call-generic-function-emit-expr-call-generic-state-cal-callee-raw-name-call-args-nargs-member-runtime-raw-class-constructor-mlc-codegen-codegen-expr-ml-1900961708) | `mlc/codegen/codegen_expr.ml:10975` | 136 | 133 | 109 | 185 | 4 | 8904.75 | 11.14 |
| [`mlc.codegen.codegen_expr._emit_expr_coalesce`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-coalesce-function-emit-expr-coalesce-state-expr-mlc-codegen-codegen-expr-ml-825042161) | `mlc/codegen/codegen_expr.ml:2968` | 10 | 8 | 1 | 0 | 0 | 427.94 | 59.63 |
| [`mlc.codegen.codegen_expr._emit_expr_index`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-index-function-emit-expr-index-state-expr-mlc-codegen-codegen-expr-ml-871640929) | `mlc/codegen/codegen_expr.ml:3967` | 146 | 137 | 12 | 14 | 2 | 12778.7 | 22.42 |
| [`mlc.codegen.codegen_expr._emit_expr_inline_asm`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-inline-asm-function-emit-expr-inline-asm-state-expr-mlc-codegen-codegen-expr-ml-335182089) | `mlc/codegen/codegen_expr.ml:2637` | 323 | 312 | 211 | 363 | 5 | 32195.41 | 0 |
| [`mlc.codegen.codegen_expr._emit_expr_is_type`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-is-type-function-emit-expr-is-type-state-expr-mlc-codegen-codegen-expr-ml-359244241) | `mlc/codegen/codegen_expr.ml:3414` | 259 | 227 | 76 | 162 | 6 | 20252.28 | 6.98 |
| [`mlc.codegen.codegen_expr._emit_expr_member`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-member-function-emit-expr-member-state-expr-mlc-codegen-codegen-expr-ml-911124331) | `mlc/codegen/codegen_expr.ml:3717` | 218 | 189 | 55 | 104 | 5 | 17071.8 | 11.96 |
| [`mlc.codegen.codegen_expr._emit_expr_num`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-num-function-emit-expr-num-state-expr-mlc-codegen-codegen-expr-ml-1983028885) | `mlc/codegen/codegen_expr.ml:3360` | 20 | 14 | 4 | 4 | 2 | 754.81 | 50.93 |
| [`mlc.codegen.codegen_expr._emit_expr_safe_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-safe-call-function-emit-expr-safe-call-state-expr-mlc-codegen-codegen-expr-ml-1000404641) | `mlc/codegen/codegen_expr.ml:3003` | 21 | 19 | 1 | 0 | 0 | 1434.42 | 48.92 |
| [`mlc.codegen.codegen_expr._emit_expr_safe_member`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-safe-member-function-emit-expr-safe-member-state-expr-mlc-codegen-codegen-expr-ml-1807199021) | `mlc/codegen/codegen_expr.ml:2981` | 19 | 17 | 1 | 0 | 0 | 1206.35 | 50.39 |
| [`mlc.codegen.codegen_expr._emit_expr_str`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-str-function-emit-expr-str-state-expr-mlc-codegen-codegen-expr-ml-1516643885) | `mlc/codegen/codegen_expr.ml:3390` | 6 | 4 | 1 | 0 | 0 | 244.27 | 66.17 |
| [`mlc.codegen.codegen_expr._emit_expr_type_guard`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-type-guard-function-emit-expr-type-guard-state-expr-failure-mlc-codegen-codegen-expr-ml-2074418190) | `mlc/codegen/codegen_expr.ml:3257` | 93 | 82 | 41 | 46 | 2 | 7771.79 | 24.3 |
| [`mlc.codegen.codegen_expr._emit_expr_unary`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-unary-function-emit-expr-unary-state-expr-mlc-codegen-codegen-expr-ml-1385790597) | `mlc/codegen/codegen_expr.ml:4136` | 121 | 116 | 6 | 5 | 1 | 9869.71 | 25.79 |
| [`mlc.codegen.codegen_expr._emit_expr_unsupported`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-unsupported-function-emit-expr-unsupported-state-expr-k-mlc-codegen-codegen-expr-ml-1192983288) | `mlc/codegen/codegen_expr.ml:12038` | 29 | 28 | 10 | 10 | 2 | 1661.22 | 44.2 |
| [`mlc.codegen.codegen_expr._emit_expr_var`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-var-function-emit-expr-var-state-expr-mlc-codegen-codegen-expr-ml-1466870729) | `mlc/codegen/codegen_expr.ml:3700` | 11 | 9 | 3 | 2 | 1 | 374.06 | 58.86 |
| [`mlc.codegen.codegen_expr._emit_expr_voidlit`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-voidlit-function-emit-expr-voidlit-state-expr-mlc-codegen-codegen-expr-ml-950400181) | `mlc/codegen/codegen_expr.ml:3399` | 4 | 2 | 1 | 0 | 0 | 116 | 72.28 |
| [`mlc.codegen.codegen_expr._emit_extern_arg_to_native`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-extern-arg-to-native-function-emit-extern-arg-to-native-state-abi-ty-fail-label-pos-source-off-buffer-off-mlc-codegen-codegen-expr-ml-715350886) | `mlc/codegen/codegen_expr.ml:12714` | 147 | 139 | 18 | 18 | 2 | 13272.6 | 21.43 |
| [`mlc.codegen.codegen_expr._emit_extern_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-extern-call-function-emit-extern-call-state-call-node-args-out-kind-out-name-pos-mlc-codegen-codegen-expr-ml-14918519) | `mlc/codegen/codegen_expr.ml:13164` | 296 | 259 | 91 | 163 | 4 | 21974.56 | 3.45 |
| [`mlc.codegen.codegen_expr._emit_extern_out_from_stack`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-extern-out-from-stack-function-emit-extern-out-from-stack-state-abi-ty-stack-off-pos-mlc-codegen-codegen-expr-ml-1941186936) | `mlc/codegen/codegen_expr.ml:13103` | 49 | 40 | 17 | 21 | 3 | 3513.26 | 36.02 |
| [`mlc.codegen.codegen_expr._emit_extern_ret_from_native`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-extern-ret-from-native-function-emit-extern-ret-from-native-state-abi-ty-fail-label-pos-mlc-codegen-codegen-expr-ml-1961782407) | `mlc/codegen/codegen_expr.ml:12880` | 188 | 178 | 17 | 16 | 1 | 18326.86 | 18.25 |
| [`mlc.codegen.codegen_expr._emit_float_parent_without_child_box`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-float-parent-without-child-box-function-emit-float-parent-without-child-box-state-expr-mlc-codegen-codegen-expr-ml-248070417) | `mlc/codegen/codegen_expr.ml:5523` | 126 | 133 | 42 | 47 | 3 | 11492.75 | 20.1 |
| [`mlc.codegen.codegen_expr._emit_float_tree`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-float-tree-function-emit-float-tree-state-expr-mlc-codegen-codegen-expr-ml-1721941701) | `mlc/codegen/codegen_expr.ml:5388` | 87 | 91 | 27 | 50 | 4 | 6932.78 | 27.17 |
| [`mlc.codegen.codegen_expr._emit_float_tree_normalize`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-float-tree-normalize-function-emit-float-tree-normalize-state-l-slow-mlc-codegen-codegen-expr-ml-1905399404) | `mlc/codegen/codegen_expr.ml:5334` | 16 | 14 | 1 | 0 | 0 | 971.95 | 52.68 |
| [`mlc.codegen.codegen_expr._emit_float_tree_raw`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-float-tree-raw-function-emit-float-tree-raw-state-expr-save-depth-l-slow-normalize-mlc-codegen-codegen-expr-ml-43741181) | `mlc/codegen/codegen_expr.ml:5359` | 24 | 23 | 7 | 6 | 1 | 1521.59 | 46.67 |
| [`mlc.codegen.codegen_expr._emit_generic_call_builtin_cases`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-generic-call-builtin-cases-function-emit-generic-call-builtin-cases-state-callee-raw-name-call-args-nargs-call-args-base-mlc-codegen-codegen-expr-ml-88256487) | `mlc/codegen/codegen_expr.ml:9962` | 748 | 691 | 92 | 132 | 3 | 79610.5 | 0 |
| [`mlc.codegen.codegen_expr._emit_indirect_callable_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-indirect-callable-call-function-emit-indirect-callable-call-state-cal-callee-raw-name-call-args-nargs-call-args-base-skip-call-args-eval-mlc-codegen-codegen-expr-ml-1902005148) | `mlc/codegen/codegen_expr.ml:11350` | 564 | 517 | 103 | 321 | 8 | 56819.09 | 0 |
| [`mlc.codegen.codegen_expr._emit_indirect_struct_guards`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-indirect-struct-guards-function-emit-indirect-struct-guards-state-nargs-base-failure-node-mlc-codegen-codegen-expr-ml-408604516) | `mlc/codegen/codegen_expr.ml:3217` | 37 | 35 | 15 | 29 | 4 | 2534.12 | 39.94 |
| [`mlc.codegen.codegen_expr._emit_inline_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-inline-call-function-emit-inline-call-state-callee-args-mlc-codegen-codegen-expr-ml-2085079347) | `mlc/codegen/codegen_expr.ml:13810` | 244 | 236 | 85 | 130 | 4 | 17226.84 | 6.83 |
| [`mlc.codegen.codegen_expr._emit_known_float_binop`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-known-float-binop-function-emit-known-float-binop-state-expr-mlc-codegen-codegen-expr-ml-840624601) | `mlc/codegen/codegen_expr.ml:5195` | 78 | 77 | 25 | 38 | 4 | 6835.87 | 28.51 |
| [`mlc.codegen.codegen_expr._emit_known_int_binop`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-known-int-binop-function-emit-known-int-binop-state-op-lhs-ok-lhs-const-rhs-ok-rhs-const-mlc-codegen-codegen-expr-ml-1410301729) | `mlc/codegen/codegen_expr.ml:4933` | 246 | 208 | 67 | 121 | 4 | 17009.2 | 9.21 |
| [`mlc.codegen.codegen_expr._emit_make_error_const`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-make-error-const-function-emit-make-error-const-state-code-message-mlc-codegen-codegen-expr-ml-556272336) | `mlc/codegen/codegen_expr.ml:12623` | 11 | 10 | 2 | 1 | 1 | 523.19 | 57.98 |
| [`mlc.codegen.codegen_expr._emit_method_candidate_search`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-method-candidate-search-function-emit-method-candidate-search-state-candidates-first-last-fid-fail-label-mlc-codegen-codegen-expr-ml-110727952) | `mlc/codegen/codegen_expr.ml:7470` | 20 | 17 | 4 | 3 | 1 | 1053.67 | 49.92 |
| [`mlc.codegen.codegen_expr._emit_native_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-native-call-function-emit-native-call-state-args-pos-mlc-codegen-codegen-expr-ml-247957701) | `mlc/codegen/codegen_expr.ml:871` | 126 | 115 | 32 | 40 | 2 | 9408.34 | 22.06 |
| [`mlc.codegen.codegen_expr._emit_native_callback_ret_lresult`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-native-callback-ret-lresult-function-emit-native-callback-ret-lresult-state-l-zero-l-done-mlc-codegen-codegen-expr-ml-1354735082) | `mlc/codegen/codegen_expr.ml:1016` | 17 | 15 | 1 | 0 | 0 | 1225.9 | 51.4 |
| [`mlc.codegen.codegen_expr._emit_native_callback_wndproc`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-native-callback-wndproc-function-emit-native-callback-wndproc-state-fn-qn-mlc-codegen-codegen-expr-ml-1808900834) | `mlc/codegen/codegen_expr.ml:1171` | 98 | 83 | 14 | 19 | 2 | 7773.82 | 27.44 |
| [`mlc.codegen.codegen_expr._emit_native_scalar_check`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-native-scalar-check-function-emit-native-scalar-check-state-ty-invalid-mlc-codegen-codegen-expr-ml-512704934) | `mlc/codegen/codegen_expr.ml:849` | 20 | 14 | 5 | 5 | 2 | 1123.06 | 49.59 |
| [`mlc.codegen.codegen_expr._emit_native_value_helper_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-native-value-helper-call-function-emit-native-value-helper-call-state-callee-raw-name-call-args-nargs-mlc-codegen-codegen-expr-ml-1858423327) | `mlc/codegen/codegen_expr.ml:10827` | 118 | 92 | 30 | 29 | 1 | 3675.33 | 25.8 |
| [`mlc.codegen.codegen_expr._emit_operator_overload`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-operator-overload-function-emit-operator-overload-state-op-symbol-operands-node-mlc-codegen-codegen-expr-ml-1607236390) | `mlc/codegen/codegen_expr.ml:4544` | 11 | 9 | 3 | 2 | 1 | 761.1 | 56.7 |
| [`mlc.codegen.codegen_expr._emit_packed_i32_access`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-packed-i32-access-function-emit-packed-i32-access-state-args-store-mlc-codegen-codegen-expr-ml-817048640) | `mlc/codegen/codegen_expr.ml:8335` | 75 | 68 | 5 | 4 | 1 | 6378.53 | 31.78 |
| [`mlc.codegen.codegen_expr._emit_std_math_roundlike_intrinsic`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-std-math-roundlike-intrinsic-function-emit-std-math-roundlike-intrinsic-state-callee-name-arg-mlc-codegen-codegen-expr-ml-983075872) | `mlc/codegen/codegen_expr.ml:1984` | 68 | 61 | 9 | 8 | 1 | 4992.59 | 32.92 |
| [`mlc.codegen.codegen_expr._emit_struct_field_index_dispatch`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-struct-field-index-dispatch-function-emit-struct-field-index-dispatch-state-field-struct-id-reg-out-reg-ok-label-fail-label-tag-mlc-codegen-codegen-expr-ml-1144660167) | `mlc/codegen/codegen_expr.ml:1638` | 60 | 51 | 20 | 38 | 4 | 3131.27 | 34.04 |
| [`mlc.codegen.codegen_expr._emit_typed_array_copy`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-typed-array-copy-function-emit-typed-array-copy-state-value-code-typ-mlc-codegen-codegen-expr-ml-2028900231) | `mlc/codegen/codegen_expr.ml:3160` | 54 | 52 | 1 | 0 | 0 | 4851.03 | 36.27 |
| [`mlc.codegen.codegen_expr._emit_typed_array_test`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-typed-array-test-function-emit-typed-array-test-state-value-code-negated-false-mlc-codegen-codegen-expr-ml-579147686) | `mlc/codegen/codegen_expr.ml:3136` | 21 | 19 | 1 | 0 | 0 | 1516.4 | 48.75 |
| [`mlc.codegen.codegen_expr._emit_typed_native_callback`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-typed-native-callback-function-emit-typed-native-callback-state-fn-qn-sig-mlc-codegen-codegen-expr-ml-24252467) | `mlc/codegen/codegen_expr.ml:1039` | 129 | 105 | 27 | 32 | 2 | 10145.21 | 22.28 |
| [`mlc.codegen.codegen_expr._emit_typeof_literal_check`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-typeof-literal-check-function-emit-typeof-literal-check-state-arg-lit-mlc-codegen-codegen-expr-ml-639357807) | `mlc/codegen/codegen_expr.ml:6006` | 88 | 79 | 18 | 25 | 2 | 7095.2 | 28.2 |
| [`mlc.codegen.codegen_expr._expr_has_this`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-expr-has-this-function-expr-has-this-ex-mlc-codegen-codegen-expr-ml-920096598) | `mlc/codegen/codegen_expr.ml:12340` | 54 | 45 | 29 | 50 | 4 | 2449.39 | 34.58 |
| [`mlc.codegen.codegen_expr._expr_heap_cfg_bool`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-expr-heap-cfg-bool-function-expr-heap-cfg-bool-state-key-defaultv-mlc-codegen-codegen-expr-ml-1543416824) | `mlc/codegen/codegen_expr.ml:10952` | 11 | 9 | 10 | 12 | 3 | 625.13 | 56.36 |
| [`mlc.codegen.codegen_expr._expr_to_qualname`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-expr-to-qualname-function-expr-to-qualname-state-expr-mlc-codegen-codegen-expr-ml-757175447) | `mlc/codegen/codegen_expr.ml:1590` | 25 | 30 | 14 | 20 | 2 | 1448.6 | 45.49 |
| [`mlc.codegen.codegen_expr._extern_dll_base`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-extern-dll-base-function-extern-dll-base-dll-is-linux-mlc-codegen-codegen-expr-ml-205980928) | `mlc/codegen/codegen_expr.ml:12600` | 5 | 4 | 2 | 1 | 1 | 185.47 | 68.6 |
| [`mlc.codegen.codegen_expr._extern_iat_label`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-extern-iat-label-function-extern-iat-label-dll-sym-is-linux-mlc-codegen-codegen-expr-ml-590011265) | `mlc/codegen/codegen_expr.ml:12617` | 3 | 1 | 1 | 0 | 0 | 91.38 | 75.73 |
| [`mlc.codegen.codegen_expr._extern_sig_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-extern-sig-get-function-extern-sig-get-state-qname-mlc-codegen-codegen-expr-ml-218103376) | `mlc/codegen/codegen_expr.ml:1618` | 17 | 19 | 11 | 14 | 2 | 814.24 | 51.3 |
| [`mlc.codegen.codegen_expr._extern_struct_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-extern-struct-get-function-extern-struct-get-state-qname-mlc-codegen-codegen-expr-ml-689162256) | `mlc/codegen/codegen_expr.ml:2080` | 9 | 8 | 6 | 6 | 2 | 400.08 | 60.16 |
| [`mlc.codegen.codegen_expr._filter_expr_list_separator_artifacts`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-filter-expr-list-separator-artifacts-function-filter-expr-list-separator-artifacts-items-mlc-codegen-codegen-expr-ml-1341294507) | `mlc/codegen/codegen_expr.ml:2280` | 16 | 15 | 6 | 6 | 2 | 536.57 | 53.81 |
| [`mlc.codegen.codegen_expr._float_child_local_leaves`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-float-child-local-leaves-function-float-child-local-leaves-state-expr-depth-mlc-codegen-codegen-expr-ml-1885696922) | `mlc/codegen/codegen_expr.ml:5481` | 37 | 44 | 27 | 44 | 4 | 2110.73 | 38.88 |
| [`mlc.codegen.codegen_expr._float_tree_plan`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-float-tree-plan-function-float-tree-plan-state-expr-depth-mlc-codegen-codegen-expr-ml-567425388) | `mlc/codegen/codegen_expr.ml:5285` | 43 | 56 | 30 | 40 | 3 | 2814.89 | 36.18 |
| [`mlc.codegen.codegen_expr._fn_uses_this`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-fn-uses-this-function-fn-uses-this-fn-node-mlc-codegen-codegen-expr-ml-1106344302) | `mlc/codegen/codegen_expr.ml:12539` | 15 | 12 | 7 | 9 | 3 | 505.32 | 54.47 |
| [`mlc.codegen.codegen_expr._function_wants_inline`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-function-wants-inline-function-function-wants-inline-fn-operator-overloads-present-false-mlc-codegen-codegen-expr-ml-2126380097) | `mlc/codegen/codegen_expr.ml:13702` | 58 | 76 | 53 | 61 | 3 | 4849.99 | 28.6 |
| [`mlc.codegen.codegen_expr._has_any_global_prefix`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-has-any-global-prefix-function-has-any-global-prefix-state-base-mlc-codegen-codegen-expr-ml-1707511383) | `mlc/codegen/codegen_expr.ml:633` | 87 | 61 | 41 | 90 | 5 | 3463.53 | 27.39 |
| [`mlc.codegen.codegen_expr._has_global_prefix`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-has-global-prefix-function-has-global-prefix-state-name-mlc-codegen-codegen-expr-ml-237481325) | `mlc/codegen/codegen_expr.ml:12289` | 7 | 8 | 5 | 4 | 1 | 351.75 | 63.06 |
| [`mlc.codegen.codegen_expr._ia_byte_store`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-byte-store-function-ia-byte-store-text-mlc-codegen-codegen-expr-ml-1580041532) | `mlc/codegen/codegen_expr.ml:2434` | 7 | 7 | 6 | 5 | 1 | 470.46 | 62.05 |
| [`mlc.codegen.codegen_expr._ia_dword_memory`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-dword-memory-function-ia-dword-memory-text-mlc-codegen-codegen-expr-ml-529139988) | `mlc/codegen/codegen_expr.ml:2444` | 7 | 7 | 6 | 5 | 1 | 470.46 | 62.05 |
| [`mlc.codegen.codegen_expr._ia_emit_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-emit-value-function-ia-emit-value-state-ty-optional-off-mlc-codegen-codegen-expr-ml-1909150380) | `mlc/codegen/codegen_expr.ml:2501` | 20 | 15 | 4 | 3 | 1 | 1058.12 | 49.9 |
| [`mlc.codegen.codegen_expr._ia_error`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-error-function-ia-error-state-message-mlc-codegen-codegen-expr-ml-1261189309) | `mlc/codegen/codegen_expr.ml:2390` | 5 | 3 | 1 | 0 | 0 | 172.88 | 68.95 |
| [`mlc.codegen.codegen_expr._ia_has_flow_state`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-has-flow-state-function-ia-has-flow-state-states-pos-written-mlc-codegen-codegen-expr-ml-910225504) | `mlc/codegen/codegen_expr.ml:2565` | 6 | 4 | 4 | 4 | 2 | 178.81 | 66.72 |
| [`mlc.codegen.codegen_expr._ia_has_text`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-has-text-function-ia-has-text-items-value-mlc-codegen-codegen-expr-ml-1265583398) | `mlc/codegen/codegen_expr.ml:2524` | 6 | 4 | 3 | 3 | 2 | 112.59 | 68.26 |
| [`mlc.codegen.codegen_expr._ia_imm`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-imm-function-ia-imm-text-mlc-codegen-codegen-expr-ml-669304714) | `mlc/codegen/codegen_expr.ml:2421` | 10 | 13 | 7 | 6 | 1 | 634.25 | 57.62 |
| [`mlc.codegen.codegen_expr._ia_is_jump`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-is-jump-function-ia-is-jump-op-mlc-codegen-codegen-expr-ml-128960198) | `mlc/codegen/codegen_expr.ml:2544` | 3 | 1 | 1 | 0 | 0 | 263.11 | 72.51 |
| [`mlc.codegen.codegen_expr._ia_is_setcc`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-is-setcc-function-ia-is-setcc-op-mlc-codegen-codegen-expr-ml-2109267828) | `mlc/codegen/codegen_expr.ml:2558` | 4 | 3 | 2 | 1 | 1 | 199.04 | 70.5 |
| [`mlc.codegen.codegen_expr._ia_jump_cc`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-jump-cc-function-ia-jump-cc-op-mlc-codegen-codegen-expr-ml-200644450) | `mlc/codegen/codegen_expr.ml:2550` | 5 | 5 | 5 | 4 | 1 | 224.66 | 67.61 |
| [`mlc.codegen.codegen_expr._ia_kind`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-kind-function-ia-kind-ty-optional-mlc-codegen-codegen-expr-ml-1047621968) | `mlc/codegen/codegen_expr.ml:2398` | 6 | 6 | 5 | 4 | 1 | 191.76 | 66.37 |
| [`mlc.codegen.codegen_expr._ia_label_index`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-label-index-function-ia-label-index-expr-name-mlc-codegen-codegen-expr-ml-1932470055) | `mlc/codegen/codegen_expr.ml:2533` | 8 | 6 | 5 | 5 | 2 | 296.34 | 62.32 |
| [`mlc.codegen.codegen_expr._ia_load_gpr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-load-gpr-function-ia-load-gpr-state-expr-base-name-reg-pinned-mlc-codegen-codegen-expr-ml-367075265) | `mlc/codegen/codegen_expr.ml:2463` | 15 | 10 | 4 | 6 | 3 | 717.91 | 53.81 |
| [`mlc.codegen.codegen_expr._ia_pinned_reg`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-pinned-reg-function-ia-pinned-reg-pinned-name-mlc-codegen-codegen-expr-ml-595192422) | `mlc/codegen/codegen_expr.ml:2454` | 6 | 4 | 3 | 3 | 2 | 144.95 | 67.49 |
| [`mlc.codegen.codegen_expr._ia_reload_pinned`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-reload-pinned-function-ia-reload-pinned-state-expr-base-pinned-mlc-codegen-codegen-expr-ml-961722352) | `mlc/codegen/codegen_expr.ml:2491` | 7 | 4 | 2 | 1 | 1 | 350 | 63.48 |
| [`mlc.codegen.codegen_expr._ia_result_flow_error`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-result-flow-error-function-ia-result-flow-error-expr-mlc-codegen-codegen-expr-ml-1731704118) | `mlc/codegen/codegen_expr.ml:2574` | 60 | 61 | 32 | 72 | 5 | 2721.1 | 32.86 |
| [`mlc.codegen.codegen_expr._ia_store_gpr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-store-gpr-function-ia-store-gpr-state-expr-base-name-reg-pinned-mlc-codegen-codegen-expr-ml-1758818295) | `mlc/codegen/codegen_expr.ml:2481` | 7 | 6 | 3 | 2 | 1 | 500.11 | 62.26 |
| [`mlc.codegen.codegen_expr._ia_sym`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-ia-sym-function-ia-sym-expr-name-mlc-codegen-codegen-expr-ml-370942007) | `mlc/codegen/codegen_expr.ml:2407` | 11 | 7 | 7 | 9 | 3 | 696.48 | 56.44 |
| [`mlc.codegen.codegen_expr._inline_call_eligible`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-call-eligible-function-inline-call-eligible-fn-mlc-codegen-codegen-expr-ml-1842661879) | `mlc/codegen/codegen_expr.ml:13793` | 14 | 19 | 14 | 13 | 1 | 1100.45 | 51.82 |
| [`mlc.codegen.codegen_expr._inline_collect_expr_stats`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-collect-expr-stats-function-inline-collect-expr-stats-ex-stats-mlc-codegen-codegen-expr-ml-986013263) | `mlc/codegen/codegen_expr.ml:13481` | 41 | 41 | 24 | 34 | 3 | 2643.06 | 37.63 |
| [`mlc.codegen.codegen_expr._inline_collect_stmt_list_stats`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-collect-stmt-list-stats-function-inline-collect-stmt-list-stats-stmts-stats-mlc-codegen-codegen-expr-ml-2145714289) | `mlc/codegen/codegen_expr.ml:13525` | 8 | 6 | 4 | 3 | 1 | 286.62 | 62.56 |
| [`mlc.codegen.codegen_expr._inline_collect_stmt_stats`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-collect-stmt-stats-function-inline-collect-stmt-stats-st-stats-mlc-codegen-codegen-expr-ml-217400541) | `mlc/codegen/codegen_expr.ml:13536` | 79 | 75 | 39 | 62 | 5 | 5288.51 | 27.29 |
| [`mlc.codegen.codegen_expr._inline_declared_type_fact`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-declared-type-fact-function-inline-declared-type-fact-state-raw-type-fn-mlc-codegen-codegen-expr-ml-2142444005) | `mlc/codegen/codegen_expr.ml:13777` | 13 | 18 | 18 | 17 | 1 | 819.71 | 52.88 |
| [`mlc.codegen.codegen_expr._inline_float_leaf`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-float-leaf-function-inline-float-leaf-leaf-params-mlc-codegen-codegen-expr-ml-1047303187) | `mlc/codegen/codegen_expr.ml:13643` | 5 | 4 | 2 | 1 | 1 | 241.48 | 67.8 |
| [`mlc.codegen.codegen_expr._inline_float_temporary_return`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-float-temporary-return-function-inline-float-temporary-return-fn-operator-overloads-present-mlc-codegen-codegen-expr-ml-1104912705) | `mlc/codegen/codegen_expr.ml:13653` | 46 | 63 | 41 | 43 | 2 | 4464.35 | 32.66 |
| [`mlc.codegen.codegen_expr._inline_numeric_bin`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-inline-numeric-bin-function-inline-numeric-bin-expr-names-mlc-codegen-codegen-expr-ml-243823476) | `mlc/codegen/codegen_expr.ml:13618` | 22 | 22 | 14 | 20 | 3 | 1128.4 | 47.46 |
| [`mlc.codegen.codegen_expr._intflow_name_has`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-intflow-name-has-function-intflow-name-has-arr-name-mlc-codegen-codegen-expr-ml-326076909) | `mlc/codegen/codegen_expr.ml:4262` | 8 | 8 | 6 | 6 | 2 | 393.46 | 61.32 |
| [`mlc.codegen.codegen_expr._is_current_localish_name`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-is-current-localish-name-function-is-current-localish-name-state-name-mlc-codegen-codegen-expr-ml-1422143) | `mlc/codegen/codegen_expr.ml:1357` | 6 | 6 | 4 | 3 | 1 | 218.26 | 66.11 |
| [`mlc.codegen.codegen_expr._is_expr_list_separator_artifact`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-is-expr-list-separator-artifact-function-is-expr-list-separator-artifact-ex-mlc-codegen-codegen-expr-ml-1185540350) | `mlc/codegen/codegen_expr.ml:2268` | 9 | 10 | 6 | 5 | 1 | 402.37 | 60.14 |
| [`mlc.codegen.codegen_expr._is_instance_method_qname`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-is-instance-method-qname-function-is-instance-method-qname-state-qname-mlc-codegen-codegen-expr-ml-1989414416) | `mlc/codegen/codegen_expr.ml:12299` | 38 | 35 | 22 | 47 | 5 | 1697.69 | 39.96 |
| [`mlc.codegen.codegen_expr._is_int_no_bool`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-is-int-no-bool-inline-function-is-int-no-bool-v-mlc-codegen-codegen-expr-ml-1740716338) | `mlc/codegen/codegen_expr.ml:445` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.codegen.codegen_expr._is_number_no_bool`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-is-number-no-bool-inline-function-is-number-no-bool-v-mlc-codegen-codegen-expr-ml-617520384) | `mlc/codegen/codegen_expr.ml:437` | 5 | 4 | 3 | 2 | 1 | 123.19 | 69.71 |
| [`mlc.codegen.codegen_expr._member_base_shadowed`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-member-base-shadowed-function-member-base-shadowed-state-expr-mlc-codegen-codegen-expr-ml-645740863) | `mlc/codegen/codegen_expr.ml:1386` | 18 | 18 | 9 | 10 | 2 | 787.56 | 51.13 |
| [`mlc.codegen.codegen_expr._method_map_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-method-map-get-inline-function-method-map-get-map-arr-method-name-mlc-codegen-codegen-expr-ml-1123945021) | `mlc/codegen/codegen_expr.ml:583` | 18 | 14 | 11 | 13 | 2 | 792.67 | 50.84 |
| [`mlc.codegen.codegen_expr._modern_constructor_block`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-modern-constructor-block-function-modern-constructor-block-state-body-shadows-global-names-in-function-namespace-prefix-mlc-codegen-codegen-expr-ml-551704391) | `mlc/codegen/codegen_expr.ml:14446` | 88 | 74 | 30 | 60 | 4 | 4697.45 | 27.84 |
| [`mlc.codegen.codegen_expr._modern_constructor_children`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-modern-constructor-children-function-modern-constructor-children-node-mlc-codegen-codegen-expr-ml-17051045) | `mlc/codegen/codegen_expr.ml:14347` | 18 | 30 | 25 | 24 | 1 | 1567.99 | 46.88 |
| [`mlc.codegen.codegen_expr._modern_constructor_expression`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-modern-constructor-expression-function-modern-constructor-expression-state-node-shadows-mlc-codegen-codegen-expr-ml-1711782255) | `mlc/codegen/codegen_expr.ml:14368` | 18 | 12 | 8 | 9 | 2 | 901.92 | 50.85 |
| [`mlc.codegen.codegen_expr._modern_constructor_function`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-modern-constructor-function-function-modern-constructor-function-state-fn-shadows-mlc-codegen-codegen-expr-ml-419586071) | `mlc/codegen/codegen_expr.ml:14414` | 29 | 30 | 7 | 7 | 2 | 1518 | 44.88 |
| [`mlc.codegen.codegen_expr._modern_constructor_globals`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-modern-constructor-globals-function-modern-constructor-globals-body-names-mlc-codegen-codegen-expr-ml-1380222727) | `mlc/codegen/codegen_expr.ml:14389` | 22 | 18 | 13 | 20 | 3 | 917.18 | 48.22 |
| [`mlc.codegen.codegen_expr._named_array_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-named-array-get-inline-function-named-array-get-arr-key-mlc-codegen-codegen-expr-ml-1881086926) | `mlc/codegen/codegen_expr.ml:467` | 13 | 9 | 9 | 10 | 2 | 507.8 | 55.54 |
| [`mlc.codegen.codegen_expr._named_int_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-named-int-get-inline-function-named-int-get-arr-key-defaultv-mlc-codegen-codegen-expr-ml-696397625) | `mlc/codegen/codegen_expr.ml:483` | 15 | 13 | 11 | 16 | 3 | 677.23 | 53.04 |
| [`mlc.codegen.codegen_expr._native_callback_resolve_user_fn`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-native-callback-resolve-user-fn-function-native-callback-resolve-user-fn-state-ex-mlc-codegen-codegen-expr-ml-2104517683) | `mlc/codegen/codegen_expr.ml:998` | 15 | 15 | 8 | 12 | 3 | 651.18 | 53.57 |
| [`mlc.codegen.codegen_expr._native_signature`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-native-signature-function-native-signature-expr-callback-mlc-codegen-codegen-expr-ml-469551863) | `mlc/codegen/codegen_expr.ml:828` | 19 | 19 | 12 | 14 | 3 | 1250.38 | 48.81 |
| [`mlc.codegen.codegen_expr._next_lid`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-next-lid-inline-function-next-lid-state-mlc-codegen-codegen-expr-ml-1245044263) | `mlc/codegen/codegen_expr.ml:799` | 5 | 3 | 1 | 0 | 0 | 91.38 | 70.89 |
| [`mlc.codegen.codegen_expr._normalize_declared_call_args`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-normalize-declared-call-args-function-normalize-declared-call-args-expr-fn-implicit-mlc-codegen-codegen-expr-ml-715104241) | `mlc/codegen/codegen_expr.ml:337` | 84 | 85 | 38 | 90 | 5 | 4876.61 | 27.09 |
| [`mlc.codegen.codegen_expr._oop_arr_has`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-oop-arr-has-function-oop-arr-has-items-wanted-mlc-codegen-codegen-expr-ml-1678777066) | `mlc/codegen/codegen_expr.ml:3406` | 7 | 6 | 5 | 5 | 2 | 267.19 | 63.9 |
| [`mlc.codegen.codegen_expr._operator_declared_type_fact`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-operator-declared-type-fact-function-operator-declared-type-fact-state-raw-type-owner-qname-node-mlc-codegen-codegen-expr-ml-573527031) | `mlc/codegen/codegen_expr.ml:4430` | 42 | 50 | 32 | 47 | 4 | 3181.14 | 35.76 |
| [`mlc.codegen.codegen_expr._opt_builtin_name_is_direct`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-builtin-name-is-direct-function-opt-builtin-name-is-direct-state-name-mlc-codegen-codegen-expr-ml-306695367) | `mlc/codegen/codegen_expr.ml:4559` | 18 | 20 | 14 | 15 | 2 | 1133.14 | 49.35 |
| [`mlc.codegen.codegen_expr._opt_builtin_tofloat_arg`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-builtin-tofloat-arg-function-opt-builtin-tofloat-arg-state-ex-mlc-codegen-codegen-expr-ml-914158551) | `mlc/codegen/codegen_expr.ml:4580` | 14 | 18 | 12 | 14 | 3 | 878.7 | 52.77 |
| [`mlc.codegen.codegen_expr._opt_const_nonnegative_int`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-const-nonnegative-int-function-opt-const-nonnegative-int-state-ex-mlc-codegen-codegen-expr-ml-1783933275) | `mlc/codegen/codegen_expr.ml:4282` | 4 | 2 | 1 | 0 | 0 | 191.76 | 70.75 |
| [`mlc.codegen.codegen_expr._opt_const_nonzero_number`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-const-nonzero-number-function-opt-const-nonzero-number-state-ex-ordered-false-mlc-codegen-codegen-expr-ml-1413985738) | `mlc/codegen/codegen_expr.ml:4273` | 6 | 5 | 3 | 2 | 1 | 374.06 | 64.61 |
| [`mlc.codegen.codegen_expr._opt_emit_const_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-emit-const-value-function-opt-emit-const-value-state-value-mlc-codegen-codegen-expr-ml-1769433631) | `mlc/codegen/codegen_expr.ml:14096` | 30 | 22 | 6 | 6 | 2 | 1141.16 | 45.56 |
| [`mlc.codegen.codegen_expr._opt_emit_known_index`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-emit-known-index-function-opt-emit-known-index-state-expr-plan-mlc-codegen-codegen-expr-ml-370978738) | `mlc/codegen/codegen_expr.ml:4833` | 80 | 66 | 16 | 16 | 2 | 5639.97 | 30.07 |
| [`mlc.codegen.codegen_expr._opt_expr_known_int`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-expr-known-int-function-opt-expr-known-int-state-ex-mlc-codegen-codegen-expr-ml-1139113643) | `mlc/codegen/codegen_expr.ml:4289` | 32 | 37 | 26 | 33 | 2 | 2097.06 | 40.41 |
| [`mlc.codegen.codegen_expr._opt_expr_known_type`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-expr-known-type-function-opt-expr-known-type-state-ex-extended-false-mlc-codegen-codegen-expr-ml-1647576928) | `mlc/codegen/codegen_expr.ml:4621` | 113 | 135 | 130 | 181 | 5 | 9305.51 | 9.94 |
| [`mlc.codegen.codegen_expr._opt_fixed_binding_copy_is_redundant`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-fixed-binding-copy-is-redundant-function-opt-fixed-binding-copy-is-redundant-state-guard-mlc-codegen-codegen-expr-ml-1151148559) | `mlc/codegen/codegen_expr.ml:5991` | 9 | 10 | 15 | 14 | 1 | 917.77 | 56.42 |
| [`mlc.codegen.codegen_expr._opt_known_index_plan`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-known-index-plan-function-opt-known-index-plan-state-ex-mlc-codegen-codegen-expr-ml-274133085) | `mlc/codegen/codegen_expr.ml:4759` | 44 | 41 | 30 | 51 | 7 | 2609.88 | 36.19 |
| [`mlc.codegen.codegen_expr._opt_literal_expr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-literal-expr-function-opt-literal-expr-expr-mlc-codegen-codegen-expr-ml-1190746532) | `mlc/codegen/codegen_expr.ml:5928` | 9 | 8 | 6 | 5 | 1 | 366.63 | 60.42 |
| [`mlc.codegen.codegen_expr._opt_literal_guard_is_redundant`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-literal-guard-is-redundant-function-opt-literal-guard-is-redundant-state-expr-mlc-codegen-codegen-expr-ml-765203703) | `mlc/codegen/codegen_expr.ml:5940` | 20 | 25 | 13 | 15 | 2 | 1293.61 | 48.08 |
| [`mlc.codegen.codegen_expr._opt_numeric_arg_is_pure`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-numeric-arg-is-pure-function-opt-numeric-arg-is-pure-state-ex-known-void-mlc-codegen-codegen-expr-ml-1110673933) | `mlc/codegen/codegen_expr.ml:4597` | 19 | 17 | 16 | 16 | 2 | 1306.65 | 48.13 |
| [`mlc.codegen.codegen_expr._opt_project_temporary_struct`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-project-temporary-struct-function-opt-project-temporary-struct-state-member-mlc-codegen-codegen-expr-ml-182006130) | `mlc/codegen/codegen_expr.ml:4367` | 38 | 41 | 28 | 38 | 4 | 2406.76 | 38.1 |
| [`mlc.codegen.codegen_expr._opt_proven_int_bin_guard_is_redundant`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-proven-int-bin-guard-is-redundant-function-opt-proven-int-bin-guard-is-redundant-state-guard-mlc-codegen-codegen-expr-ml-1528716679) | `mlc/codegen/codegen_expr.ml:5966` | 22 | 29 | 19 | 23 | 2 | 1912.51 | 45.18 |
| [`mlc.codegen.codegen_expr._opt_same_local_int_expr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-same-local-int-expr-function-opt-same-local-int-expr-state-left-right-depth-mlc-codegen-codegen-expr-ml-273427298) | `mlc/codegen/codegen_expr.ml:4409` | 17 | 17 | 12 | 12 | 2 | 1182.04 | 50.03 |
| [`mlc.codegen.codegen_expr._opt_static_user_fn`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-static-user-fn-function-opt-static-user-fn-state-ex-mlc-codegen-codegen-expr-ml-1867971247) | `mlc/codegen/codegen_expr.ml:807` | 17 | 18 | 10 | 11 | 2 | 977.37 | 50.88 |
| [`mlc.codegen.codegen_expr._opt_truthy`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-truthy-inline-function-opt-truthy-v-mlc-codegen-codegen-expr-ml-510391714) | `mlc/codegen/codegen_expr.ml:424` | 10 | 14 | 8 | 7 | 1 | 423.05 | 58.72 |
| [`mlc.codegen.codegen_expr._opt_try_const_immediate_encoded`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-try-const-immediate-encoded-function-opt-try-const-immediate-encoded-state-expr-mlc-codegen-codegen-expr-ml-2129065573) | `mlc/codegen/codegen_expr.ml:1887` | 14 | 14 | 8 | 9 | 2 | 636.03 | 54.29 |
| [`mlc.codegen.codegen_expr._opt_try_const_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-try-const-value-function-opt-try-const-value-state-ex-mlc-codegen-codegen-expr-ml-2030503603) | `mlc/codegen/codegen_expr.ml:14090` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_expr._opt_try_known_type_label`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-try-known-type-label-function-opt-try-known-type-label-state-expr-detailed-mlc-codegen-codegen-expr-ml-385000701) | `mlc/codegen/codegen_expr.ml:1919` | 36 | 42 | 20 | 34 | 4 | 1650.12 | 40.83 |
| [`mlc.codegen.codegen_expr._opt_try_pure_const_array_len`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-try-pure-const-array-len-function-opt-try-pure-const-array-len-state-expr-mlc-codegen-codegen-expr-ml-2032552391) | `mlc/codegen/codegen_expr.ml:1904` | 12 | 11 | 6 | 6 | 2 | 502.67 | 56.74 |
| [`mlc.codegen.codegen_expr._opt_type_base`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-type-base-inline-function-opt-type-base-type-name-mlc-codegen-codegen-expr-ml-347057446) | `mlc/codegen/codegen_expr.ml:4324` | 7 | 6 | 5 | 5 | 2 | 297.25 | 63.58 |
| [`mlc.codegen.codegen_expr._opt_type_exact_length`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-type-exact-length-function-opt-type-exact-length-type-name-mlc-codegen-codegen-expr-ml-513702245) | `mlc/codegen/codegen_expr.ml:4334` | 14 | 17 | 10 | 10 | 2 | 748.82 | 53.53 |
| [`mlc.codegen.codegen_expr._opt_type_fact_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-type-fact-get-function-opt-type-fact-get-items-name-mlc-codegen-codegen-expr-ml-857455814) | `mlc/codegen/codegen_expr.ml:4351` | 13 | 12 | 10 | 11 | 2 | 650.74 | 54.66 |
| [`mlc.codegen.codegen_expr._opt_type_query_can_elide_evaluation`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-opt-type-query-can-elide-evaluation-function-opt-type-query-can-elide-evaluation-ex-mlc-codegen-codegen-expr-ml-81004822) | `mlc/codegen/codegen_expr.ml:4751` | 5 | 4 | 2 | 1 | 1 | 217.13 | 68.12 |
| [`mlc.codegen.codegen_expr._pgo_inline_budget`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-pgo-inline-budget-function-pgo-inline-budget-state-name-mlc-codegen-codegen-expr-ml-1828531833) | `mlc/codegen/codegen_expr.ml:5684` | 14 | 14 | 13 | 17 | 3 | 701 | 53.32 |
| [`mlc.codegen.codegen_expr._pool_collect_suffix`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-pool-collect-suffix-function-pool-collect-suffix-pool-prefix-suffix-matches-mlc-codegen-codegen-expr-ml-241897643) | `mlc/codegen/codegen_expr.ml:1425` | 23 | 18 | 12 | 16 | 3 | 1043.73 | 47.55 |
| [`mlc.codegen.codegen_expr._pool_has_key`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-pool-has-key-function-pool-has-key-pool-key-mlc-codegen-codegen-expr-ml-1833225956) | `mlc/codegen/codegen_expr.ml:1408` | 10 | 8 | 7 | 9 | 3 | 408.6 | 58.96 |
| [`mlc.codegen.codegen_expr._positive_power_of_two_shift`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-positive-power-of-two-shift-function-positive-power-of-two-shift-value-mlc-codegen-codegen-expr-ml-1591859408) | `mlc/codegen/codegen_expr.ml:4919` | 11 | 10 | 5 | 5 | 2 | 287.92 | 59.39 |
| [`mlc.codegen.codegen_expr._proved_contract_type`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-proved-contract-type-function-proved-contract-type-state-value-follow-call-true-mlc-codegen-codegen-expr-ml-395321732) | `mlc/codegen/codegen_expr.ml:3027` | 20 | 24 | 16 | 17 | 2 | 1163.66 | 48 |
| [`mlc.codegen.codegen_expr._proved_direct_leaf_type`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-proved-direct-leaf-type-function-proved-direct-leaf-type-state-fn-mlc-codegen-codegen-expr-ml-1321369788) | `mlc/codegen/codegen_expr.ml:3050` | 19 | 19 | 18 | 20 | 3 | 1277.62 | 47.93 |
| [`mlc.codegen.codegen_expr._qname_exists`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qname-exists-function-qname-exists-state-qname-mlc-codegen-codegen-expr-ml-11489112) | `mlc/codegen/codegen_expr.ml:12267` | 18 | 20 | 11 | 13 | 3 | 1168.59 | 49.66 |
| [`mlc.codegen.codegen_expr._qname_of`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qname-of-function-qname-of-state-ex-call-arity-1-mlc-codegen-codegen-expr-ml-1102361672) | `mlc/codegen/codegen_expr.ml:12091` | 117 | 102 | 61 | 124 | 5 | 6029.39 | 20.21 |
| [`mlc.codegen.codegen_expr._qname_parts`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qname-parts-function-qname-parts-state-ex-mlc-codegen-codegen-expr-ml-617631291) | `mlc/codegen/codegen_expr.ml:12083` | 5 | 4 | 2 | 1 | 1 | 160.54 | 69.04 |
| [`mlc.codegen.codegen_expr._qname_parts_any`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qname-parts-any-function-qname-parts-any-expr-mlc-codegen-codegen-expr-ml-1463872372) | `mlc/codegen/codegen_expr.ml:1960` | 19 | 20 | 9 | 12 | 2 | 840.75 | 50.42 |
| [`mlc.codegen.codegen_expr._qname_with_prefixes`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qname-with-prefixes-function-qname-with-prefixes-state-qname-mlc-codegen-codegen-expr-ml-130025352) | `mlc/codegen/codegen_expr.ml:12226` | 30 | 29 | 15 | 21 | 3 | 1477.8 | 43.57 |
| [`mlc.codegen.codegen_expr._qualify_dotted`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qualify-dotted-function-qualify-dotted-state-name-mlc-codegen-codegen-expr-ml-2130487099) | `mlc/codegen/codegen_expr.ml:12261` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_expr._qualify_identifier`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-qualify-identifier-function-qualify-identifier-state-name-mlc-codegen-codegen-expr-ml-1704406085) | `mlc/codegen/codegen_expr.ml:1453` | 106 | 103 | 43 | 74 | 4 | 6800.55 | 23.2 |
| [`mlc.codegen.codegen_expr._resolve_const_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-resolve-const-value-function-resolve-const-value-state-name-mlc-codegen-codegen-expr-ml-1736193677) | `mlc/codegen/codegen_expr.ml:1708` | 13 | 8 | 4 | 3 | 1 | 366.13 | 57.21 |
| [`mlc.codegen.codegen_expr._resolve_operator_overload`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-resolve-operator-overload-function-resolve-operator-overload-state-op-symbol-operands-node-strict-mlc-codegen-codegen-expr-ml-1017853369) | `mlc/codegen/codegen_expr.ml:4533` | 8 | 7 | 4 | 4 | 2 | 473.13 | 61.03 |
| [`mlc.codegen.codegen_expr._resolve_operator_overload_facts`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-resolve-operator-overload-facts-function-resolve-operator-overload-facts-state-op-symbol-facts-node-strict-mlc-codegen-codegen-expr-ml-737130842) | `mlc/codegen/codegen_expr.ml:4477` | 52 | 50 | 23 | 29 | 3 | 2946.86 | 35.18 |
| [`mlc.codegen.codegen_expr._state_enum_id_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-enum-id-get-inline-function-state-enum-id-get-state-key-defaultv-mlc-codegen-codegen-expr-ml-1848184787) | `mlc/codegen/codegen_expr.ml:511` | 7 | 5 | 3 | 3 | 2 | 283.28 | 63.99 |
| [`mlc.codegen.codegen_expr._state_enum_variants_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-enum-variants-get-inline-function-state-enum-variants-get-state-key-mlc-codegen-codegen-expr-ml-562053330) | `mlc/codegen/codegen_expr.ml:548` | 3 | 1 | 1 | 0 | 0 | 87.57 | 75.86 |
| [`mlc.codegen.codegen_expr._state_named_array_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-named-array-get-inline-function-state-named-array-get-index-map-arr-key-mlc-codegen-codegen-expr-ml-1817475941) | `mlc/codegen/codegen_expr.ml:521` | 6 | 3 | 2 | 1 | 1 | 175.69 | 67.04 |
| [`mlc.codegen.codegen_expr._state_struct_field_types_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-struct-field-types-get-inline-function-state-struct-field-types-get-state-key-mlc-codegen-codegen-expr-ml-1860069308) | `mlc/codegen/codegen_expr.ml:536` | 3 | 1 | 1 | 0 | 0 | 79.95 | 76.13 |
| [`mlc.codegen.codegen_expr._state_struct_fields_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-struct-fields-get-inline-function-state-struct-fields-get-state-key-mlc-codegen-codegen-expr-ml-1661443136) | `mlc/codegen/codegen_expr.ml:530` | 3 | 1 | 1 | 0 | 0 | 87.57 | 75.86 |
| [`mlc.codegen.codegen_expr._state_struct_id_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-struct-id-get-inline-function-state-struct-id-get-state-key-defaultv-mlc-codegen-codegen-expr-ml-607185971) | `mlc/codegen/codegen_expr.ml:501` | 7 | 5 | 3 | 3 | 2 | 283.28 | 63.99 |
| [`mlc.codegen.codegen_expr._state_struct_methods_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-struct-methods-get-inline-function-state-struct-methods-get-state-key-mlc-codegen-codegen-expr-ml-1640907056) | `mlc/codegen/codegen_expr.ml:542` | 3 | 1 | 1 | 0 | 0 | 87.57 | 75.86 |
| [`mlc.codegen.codegen_expr._state_struct_static_methods_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-state-struct-static-methods-get-inline-function-state-struct-static-methods-get-state-key-mlc-codegen-codegen-expr-ml-644259028) | `mlc/codegen/codegen_expr.ml:554` | 3 | 1 | 1 | 0 | 0 | 87.57 | 75.86 |
| [`mlc.codegen.codegen_expr._stmt_has_this`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-stmt-has-this-function-stmt-has-this-st-mlc-codegen-codegen-expr-ml-1440660948) | `mlc/codegen/codegen_expr.ml:12397` | 127 | 116 | 88 | 219 | 7 | 6821.16 | 15.43 |
| [`mlc.codegen.codegen_expr._strict_check_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-strict-check-call-function-strict-check-call-state-call-fn-args-implicit-mlc-codegen-codegen-expr-ml-799139262) | `mlc/codegen/codegen_expr.ml:3096` | 12 | 12 | 7 | 8 | 2 | 807.07 | 55.16 |
| [`mlc.codegen.codegen_expr._strict_contract_check`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-strict-contract-check-function-strict-contract-check-state-value-expected-optional-description-node-mlc-codegen-codegen-expr-ml-1653769343) | `mlc/codegen/codegen_expr.ml:3079` | 14 | 17 | 11 | 10 | 1 | 948.17 | 52.67 |
| [`mlc.codegen.codegen_expr._strict_primitive_or_array`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-strict-primitive-or-array-function-strict-primitive-or-array-typ-mlc-codegen-codegen-expr-ml-82222520) | `mlc/codegen/codegen_expr.ml:3073` | 3 | 1 | 1 | 0 | 0 | 193.26 | 73.45 |
| [`mlc.codegen.codegen_expr._strpair_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-strpair-get-inline-function-strpair-get-arr-key-mlc-codegen-codegen-expr-ml-1442572622) | `mlc/codegen/codegen_expr.ml:560` | 20 | 18 | 13 | 19 | 3 | 872.8 | 49.28 |
| [`mlc.codegen.codegen_expr._try_const_bin`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-try-const-bin-function-try-const-bin-op-lv-rv-mlc-codegen-codegen-expr-ml-847450350) | `mlc/codegen/codegen_expr.ml:1724` | 74 | 67 | 51 | 73 | 3 | 3772.54 | 27.32 |
| [`mlc.codegen.codegen_expr._try_emit_direct_extern_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-try-emit-direct-extern-call-function-try-emit-direct-extern-call-state-cal-callee-raw-name-call-args-nargs-mlc-codegen-codegen-expr-ml-1409846107) | `mlc/codegen/codegen_expr.ml:11310` | 35 | 30 | 15 | 29 | 4 | 1771.45 | 41.56 |
| [`mlc.codegen.codegen_expr._try_emit_left_string_concat_chain`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-try-emit-left-string-concat-chain-function-try-emit-left-string-concat-chain-state-expr-mlc-codegen-codegen-expr-ml-45654953) | `mlc/codegen/codegen_expr.ml:5791` | 51 | 46 | 20 | 26 | 3 | 2980.26 | 35.73 |
| [`mlc.codegen.codegen_expr._type_query_qname`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-type-query-qname-function-type-query-qname-state-expr-mlc-codegen-codegen-expr-ml-2022805707) | `mlc/codegen/codegen_expr.ml:5853` | 10 | 10 | 6 | 7 | 2 | 502.67 | 58.46 |
| [`mlc.codegen.codegen_expr._typed_array_header`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-typed-array-header-function-typed-array-header-code-mlc-codegen-codegen-expr-ml-1156739788) | `mlc/codegen/codegen_expr.ml:3128` | 5 | 4 | 3 | 2 | 1 | 201.74 | 68.21 |
| [`mlc.codegen.codegen_expr._typed_store_check_plan`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-typed-store-check-plan-function-typed-store-check-plan-state-stmt-mlc-codegen-codegen-expr-ml-1833914186) | `mlc/codegen/codegen_expr.ml:3111` | 14 | 15 | 4 | 3 | 1 | 925.59 | 53.69 |
| [`mlc.codegen.codegen_expr._typeof_fold_arg`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-typeof-fold-arg-function-typeof-fold-arg-state-expr-mlc-codegen-codegen-expr-ml-251084117) | `mlc/codegen/codegen_expr.ml:5866` | 44 | 51 | 29 | 43 | 4 | 2906.02 | 36 |
| [`mlc.codegen.codegen_expr._typeof_fold_literal`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-typeof-fold-literal-function-typeof-fold-literal-expr-mlc-codegen-codegen-expr-ml-832375348) | `mlc/codegen/codegen_expr.ml:5915` | 8 | 10 | 15 | 14 | 1 | 539.27 | 59.15 |
| [`mlc.codegen.codegen_expr._user_function_get`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-user-function-get-function-user-function-get-state-qname-mlc-codegen-codegen-expr-ml-1226066976) | `mlc/codegen/codegen_expr.ml:604` | 18 | 17 | 17 | 21 | 3 | 1065.42 | 49.13 |
| [`mlc.codegen.codegen_expr._validate_statically_known_index`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-validate-statically-known-index-function-validate-statically-known-index-state-ex-mlc-codegen-codegen-expr-ml-1396725563) | `mlc/codegen/codegen_expr.ml:4808` | 22 | 19 | 11 | 11 | 2 | 1139.47 | 47.83 |
| [`mlc.codegen.codegen_expr._variadic_expr_safe`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-variadic-expr-safe-function-variadic-expr-safe-ex-name-allow-direct-mlc-codegen-codegen-expr-ml-1955139858) | `mlc/codegen/codegen_expr.ml:224` | 44 | 50 | 34 | 50 | 4 | 3096 | 35.13 |
| [`mlc.codegen.codegen_expr._variadic_is_direct_var`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-variadic-is-direct-var-function-variadic-is-direct-var-ex-name-mlc-codegen-codegen-expr-ml-1449843501) | `mlc/codegen/codegen_expr.ml:218` | 3 | 1 | 1 | 0 | 0 | 154.29 | 74.13 |
| [`mlc.codegen.codegen_expr._variadic_param_stack_safe`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-variadic-param-stack-safe-function-variadic-param-stack-safe-fn-mlc-codegen-codegen-expr-ml-1579967441) | `mlc/codegen/codegen_expr.ml:320` | 12 | 14 | 9 | 8 | 1 | 717.91 | 55.25 |
| [`mlc.codegen.codegen_expr._variadic_stmts_safe`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-variadic-stmts-safe-function-variadic-stmts-safe-body-name-mlc-codegen-codegen-expr-ml-547146716) | `mlc/codegen/codegen_expr.ml:273` | 44 | 42 | 50 | 96 | 5 | 4072.15 | 32.15 |
| [`mlc.codegen.codegen_expr.binary_field_layout`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-binary-field-layout-function-binary-field-layout-state-qname-field-mlc-codegen-codegen-expr-ml-980681866) | `mlc/codegen/codegen_expr.ml:2096` | 8 | 7 | 5 | 5 | 2 | 489.62 | 60.79 |
| [`mlc.codegen.codegen_expr.cg_emit_expr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-cg-emit-expr-function-cg-emit-expr-state-expr-mlc-codegen-codegen-expr-ml-1314099505) | `mlc/codegen/codegen_expr.ml:2300` | 63 | 52 | 25 | 25 | 2 | 2682.18 | 33.38 |
| [`mlc.codegen.codegen_expr.cg_expr_try_const_decl_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-cg-expr-try-const-decl-value-function-cg-expr-try-const-decl-value-state-expr-mlc-codegen-codegen-expr-ml-579064845) | `mlc/codegen/codegen_expr.ml:2073` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.codegen.codegen_expr.cg_expr_try_const_value`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-cg-expr-try-const-value-function-cg-expr-try-const-value-state-expr-mlc-codegen-codegen-expr-ml-300093649) | `mlc/codegen/codegen_expr.ml:2065` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.codegen.codegen_expr.dynamic_dispatch_enabled`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-dynamic-dispatch-enabled-function-dynamic-dispatch-enabled-state-mlc-codegen-codegen-expr-ml-1576647580) | `mlc/codegen/codegen_expr.ml:625` | 4 | 1 | 1 | 0 | 0 | 144.95 | 71.6 |
| [`mlc.codegen.codegen_expr.emit_binary_field_load`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-binary-field-load-function-emit-binary-field-load-state-typ-base-disp-mlc-codegen-codegen-expr-ml-1500463912) | `mlc/codegen/codegen_expr.ml:2132` | 34 | 24 | 12 | 11 | 1 | 2026.06 | 41.83 |
| [`mlc.codegen.codegen_expr.emit_binary_field_store`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-binary-field-store-function-emit-binary-field-store-state-typ-base-disp-failure-mlc-codegen-codegen-expr-ml-589153681) | `mlc/codegen/codegen_expr.ml:2173` | 92 | 73 | 21 | 34 | 3 | 7308.79 | 27.28 |
| [`mlc.codegen.codegen_expr.emit_binary_zero_payload`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-binary-zero-payload-function-emit-binary-zero-payload-state-base-size-mlc-codegen-codegen-expr-ml-233659460) | `mlc/codegen/codegen_expr.ml:2118` | 8 | 5 | 2 | 1 | 1 | 218.51 | 63.65 |
| [`mlc.codegen.codegen_expr.emit_expr`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-expr-function-emit-expr-state-ex-mlc-codegen-codegen-expr-ml-1588049625) | `mlc/codegen/codegen_expr.ml:14149` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_expr.emit_extern_stubs`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-extern-stubs-function-emit-extern-stubs-state-mlc-codegen-codegen-expr-ml-162750204) | `mlc/codegen/codegen_expr.ml:14155` | 171 | 161 | 54 | 136 | 5 | 12224.75 | 15.41 |
| [`mlc.codegen.codegen_expr.emit_native_semantic_call`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-emit-native-semantic-call-function-emit-native-semantic-call-state-key-arguments-node-mlc-codegen-codegen-expr-ml-1801753501) | `mlc/codegen/codegen_expr.ml:47` | 40 | 35 | 13 | 14 | 2 | 2863.92 | 39.1 |
| [`mlc.codegen.codegen_expr.native_semantics_active`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-native-semantics-active-function-native-semantics-active-state-mlc-codegen-codegen-expr-ml-408558900) | `mlc/codegen/codegen_expr.ml:38` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_expr.validate_modern_constructors`](File-mlc-codegen-codegen-expr-ml-59843844.md#function-function-mlc-codegen-codegen-expr-validate-modern-constructors-function-validate-modern-constructors-state-program-mlc-codegen-codegen-expr-ml-1046539024) | `mlc/codegen/codegen_expr.ml:14541` | 14 | 13 | 2 | 1 | 1 | 435.97 | 56.25 |
| [`mlc.codegen.codegen_memory.__init__`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-init-function-init-state-mlc-codegen-codegen-memory-ml-1566450084) | `mlc/codegen/codegen_memory.ml:287` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.codegen.codegen_memory._append_unique`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-append-unique-function-append-unique-values-value-mlc-codegen-codegen-memory-ml-484259326) | `mlc/codegen/codegen_memory.ml:100` | 8 | 8 | 5 | 5 | 2 | 323.33 | 62.05 |
| [`mlc.codegen.codegen_memory._emit_mov_rax_i64_max`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-mov-rax-i64-max-function-emit-mov-rax-i64-max-state-mlc-codegen-codegen-memory-ml-890611964) | `mlc/codegen/codegen_memory.ml:75` | 11 | 8 | 2 | 1 | 1 | 413.68 | 58.69 |
| [`mlc.codegen.codegen_memory._ensure_data_u64`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-ensure-data-u64-function-ensure-data-u64-db-name-value-mlc-codegen-codegen-memory-ml-426078861) | `mlc/codegen/codegen_memory.ml:111` | 4 | 3 | 2 | 1 | 1 | 144 | 71.48 |
| [`mlc.codegen.codegen_memory._ensure_gc_limit_data`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-ensure-gc-limit-data-function-ensure-gc-limit-data-db-name-value-mlc-codegen-codegen-memory-ml-1144680223) | `mlc/codegen/codegen_memory.ml:118` | 7 | 5 | 3 | 2 | 1 | 334.7 | 63.48 |
| [`mlc.codegen.codegen_memory._ensure_rdata_str`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-ensure-rdata-str-function-ensure-rdata-str-rb-name-text-mlc-codegen-codegen-memory-ml-564754933) | `mlc/codegen/codegen_memory.ml:128` | 4 | 3 | 2 | 1 | 1 | 155.32 | 71.25 |
| [`mlc.codegen.codegen_memory._gc_stat_labels`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-gc-stat-labels-function-gc-stat-labels-state-mlc-codegen-codegen-memory-ml-491588380) | `mlc/codegen/codegen_memory.ml:198` | 9 | 3 | 1 | 0 | 0 | 388.5 | 60.92 |
| [`mlc.codegen.codegen_memory._has_label`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-has-label-function-has-label-labels-name-mlc-codegen-codegen-memory-ml-36410265) | `mlc/codegen/codegen_memory.ml:89` | 8 | 7 | 6 | 6 | 2 | 337.97 | 61.79 |
| [`mlc.codegen.codegen_memory._heap_cfg_get_any`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-heap-cfg-get-any-function-heap-cfg-get-any-state-key-mlc-codegen-codegen-memory-ml-462023885) | `mlc/codegen/codegen_memory.ml:156` | 15 | 12 | 12 | 13 | 2 | 703.28 | 52.8 |
| [`mlc.codegen.codegen_memory._heap_cfg_get_bool`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-heap-cfg-get-bool-function-heap-cfg-get-bool-state-key-defaultv-mlc-codegen-codegen-memory-ml-1588187098) | `mlc/codegen/codegen_memory.ml:182` | 5 | 4 | 2 | 1 | 1 | 137.61 | 69.51 |
| [`mlc.codegen.codegen_memory._heap_cfg_get_int`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-heap-cfg-get-int-function-heap-cfg-get-int-state-key-defaultv-mlc-codegen-codegen-memory-ml-602328160) | `mlc/codegen/codegen_memory.ml:174` | 5 | 4 | 2 | 1 | 1 | 137.61 | 69.51 |
| [`mlc.codegen.codegen_memory._heap_cfg_has_any`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-heap-cfg-has-any-function-heap-cfg-has-any-state-mlc-codegen-codegen-memory-ml-907394156) | `mlc/codegen/codegen_memory.ml:190` | 5 | 4 | 2 | 1 | 1 | 171.3 | 68.84 |
| [`mlc.codegen.codegen_memory._mark_bitmap_bytes_for_heap_bytes`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-mark-bitmap-bytes-for-heap-bytes-function-mark-bitmap-bytes-for-heap-bytes-heap-bytes-mlc-codegen-codegen-memory-ml-2018108057) | `mlc/codegen/codegen_memory.ml:135` | 4 | 3 | 2 | 1 | 1 | 100 | 72.59 |
| [`mlc.codegen.codegen_memory._rlabel_len`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-rlabel-len-function-rlabel-len-labels-name-mlc-codegen-codegen-memory-ml-1815284927) | `mlc/codegen/codegen_memory.ml:142` | 11 | 9 | 7 | 9 | 3 | 418.68 | 57.98 |
| [`mlc.codegen.codegen_memory._uses_gc_stats`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-uses-gc-stats-function-uses-gc-stats-state-mlc-codegen-codegen-memory-ml-355771052) | `mlc/codegen/codegen_memory.ml:3192` | 11 | 9 | 5 | 7 | 3 | 343.02 | 58.86 |
| [`mlc.codegen.codegen_memory.cg_memory_init`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-cg-memory-init-function-cg-memory-init-state-mlc-codegen-codegen-memory-ml-2121417204) | `mlc/codegen/codegen_memory.ml:3570` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_memory.emit_alloc_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-alloc-function-function-emit-alloc-function-state-mlc-codegen-codegen-memory-ml-1374636448) | `mlc/codegen/codegen_memory.ml:715` | 718 | 708 | 25 | 30 | 2 | 83604.8 | 0 |
| [`mlc.codegen.codegen_memory.emit_decref_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-decref-function-function-emit-decref-function-state-mlc-codegen-codegen-memory-ml-848943548) | `mlc/codegen/codegen_memory.ml:2926` | 5 | 3 | 1 | 0 | 0 | 136.74 | 69.66 |
| [`mlc.codegen.codegen_memory.emit_gc_clear_root_slots`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-clear-root-slots-function-emit-gc-clear-root-slots-state-root-base-root-top-mlc-codegen-codegen-memory-ml-1049458376) | `mlc/codegen/codegen_memory.ml:602` | 32 | 29 | 4 | 4 | 2 | 2390.09 | 42.97 |
| [`mlc.codegen.codegen_memory.emit_gc_collect_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-collect-function-function-emit-gc-collect-function-state-mlc-codegen-codegen-memory-ml-2043781588) | `mlc/codegen/codegen_memory.ml:1673` | 1076 | 1024 | 83 | 134 | 8 | 129686.98 | 0 |
| [`mlc.codegen.codegen_memory.emit_gc_concurrent_pause_begin`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-concurrent-pause-begin-function-emit-gc-concurrent-pause-begin-state-mlc-codegen-codegen-memory-ml-1581856024) | `mlc/codegen/codegen_memory.ml:1614` | 7 | 5 | 1 | 0 | 0 | 280.93 | 64.29 |
| [`mlc.codegen.codegen_memory.emit_gc_concurrent_pause_end`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-concurrent-pause-end-function-emit-gc-concurrent-pause-end-state-mlc-codegen-codegen-memory-ml-155995716) | `mlc/codegen/codegen_memory.ml:1624` | 21 | 19 | 1 | 0 | 0 | 1419.75 | 48.95 |
| [`mlc.codegen.codegen_memory.emit_gc_init_globals`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-init-globals-function-emit-gc-init-globals-state-disable-periodic-mlc-codegen-codegen-memory-ml-1041162440) | `mlc/codegen/codegen_memory.ml:571` | 22 | 18 | 3 | 2 | 1 | 1107.93 | 49 |
| [`mlc.codegen.codegen_memory.emit_gc_lock_profile_begin`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-lock-profile-begin-function-emit-gc-lock-profile-begin-state-label-mlc-codegen-codegen-memory-ml-1763829714) | `mlc/codegen/codegen_memory.ml:2993` | 7 | 6 | 2 | 1 | 1 | 302.61 | 63.92 |
| [`mlc.codegen.codegen_memory.emit_gc_lock_profile_clock_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-lock-profile-clock-function-function-emit-gc-lock-profile-clock-function-state-mlc-codegen-codegen-memory-ml-586761564) | `mlc/codegen/codegen_memory.ml:3027` | 18 | 16 | 1 | 0 | 0 | 1142.55 | 51.07 |
| [`mlc.codegen.codegen_memory.emit_gc_lock_profile_finish`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-lock-profile-finish-function-emit-gc-lock-profile-finish-state-label-category-mlc-codegen-codegen-memory-ml-917018622) | `mlc/codegen/codegen_memory.ml:3003` | 21 | 20 | 2 | 1 | 1 | 1400.42 | 48.86 |
| [`mlc.codegen.codegen_memory.emit_gc_lock_profile_record_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-lock-profile-record-function-function-emit-gc-lock-profile-record-function-state-mlc-codegen-codegen-memory-ml-531139764) | `mlc/codegen/codegen_memory.ml:3049` | 47 | 45 | 1 | 0 | 0 | 4188.46 | 38.03 |
| [`mlc.codegen.codegen_memory.emit_gc_lock_stat_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-lock-stat-function-function-emit-gc-lock-stat-function-state-mlc-codegen-codegen-memory-ml-1559404724) | `mlc/codegen/codegen_memory.ml:3100` | 52 | 49 | 2 | 1 | 1 | 4355.45 | 36.82 |
| [`mlc.codegen.codegen_memory.emit_gc_pause_clock`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-pause-clock-function-emit-gc-pause-clock-state-prefix-mlc-codegen-codegen-memory-ml-666234196) | `mlc/codegen/codegen_memory.ml:211` | 38 | 34 | 2 | 1 | 1 | 2876.27 | 41.05 |
| [`mlc.codegen.codegen_memory.emit_gc_pause_finish`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-pause-finish-function-emit-gc-pause-finish-state-mlc-codegen-codegen-memory-ml-966109476) | `mlc/codegen/codegen_memory.ml:252` | 32 | 29 | 2 | 1 | 1 | 2351.27 | 43.29 |
| [`mlc.codegen.codegen_memory.emit_gc_pop_root_frame`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-pop-root-frame-function-emit-gc-pop-root-frame-state-root-rec-off-mlc-codegen-codegen-memory-ml-206505697) | `mlc/codegen/codegen_memory.ml:701` | 11 | 7 | 2 | 1 | 1 | 432.36 | 58.56 |
| [`mlc.codegen.codegen_memory.emit_gc_push_root_frame`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-push-root-frame-function-emit-gc-push-root-frame-state-root-rec-off-root-base-root-top-mlc-codegen-codegen-memory-ml-545736239) | `mlc/codegen/codegen_memory.ml:670` | 23 | 18 | 4 | 3 | 1 | 1218.66 | 48.15 |
| [`mlc.codegen.codegen_memory.emit_gc_release_handoffs`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-release-handoffs-function-emit-gc-release-handoffs-state-mlc-codegen-codegen-memory-ml-202866004) | `mlc/codegen/codegen_memory.ml:641` | 9 | 8 | 2 | 1 | 1 | 608.63 | 59.42 |
| [`mlc.codegen.codegen_memory.emit_gc_reuse_test`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-reuse-test-function-emit-gc-reuse-test-state-pointer-target-mlc-codegen-codegen-memory-ml-1846274560) | `mlc/codegen/codegen_memory.ml:1650` | 19 | 17 | 1 | 0 | 0 | 1326.64 | 50.11 |
| [`mlc.codegen.codegen_memory.emit_gc_stat_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-stat-function-function-emit-gc-stat-function-state-mlc-codegen-codegen-memory-ml-878060792) | `mlc/codegen/codegen_memory.ml:3155` | 34 | 32 | 10 | 12 | 2 | 2420.22 | 41.55 |
| [`mlc.codegen.codegen_memory.emit_gc_write_barrier`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-write-barrier-function-emit-gc-write-barrier-state-base-displacement-mlc-codegen-codegen-memory-ml-1801355582) | `mlc/codegen/codegen_memory.ml:1549` | 11 | 10 | 2 | 1 | 1 | 675 | 57.2 |
| [`mlc.codegen.codegen_memory.emit_gc_write_barrier_index`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-write-barrier-index-function-emit-gc-write-barrier-index-state-base-index-displacement-mlc-codegen-codegen-memory-ml-287928366) | `mlc/codegen/codegen_memory.ml:1566` | 11 | 10 | 2 | 1 | 1 | 717.33 | 57.02 |
| [`mlc.codegen.codegen_memory.emit_gc_write_barrier_range`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-gc-write-barrier-range-function-emit-gc-write-barrier-range-state-mlc-codegen-codegen-memory-ml-460024740) | `mlc/codegen/codegen_memory.ml:1582` | 29 | 28 | 2 | 1 | 1 | 2251.07 | 44.36 |
| [`mlc.codegen.codegen_memory.emit_heap_bytes_committed_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-bytes-committed-function-function-emit-heap-bytes-committed-function-state-mlc-codegen-codegen-memory-ml-597269876) | `mlc/codegen/codegen_memory.ml:3236` | 26 | 21 | 4 | 3 | 1 | 1314.52 | 46.76 |
| [`mlc.codegen.codegen_memory.emit_heap_bytes_reserved_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-bytes-reserved-function-function-emit-heap-bytes-reserved-function-state-mlc-codegen-codegen-memory-ml-1925633220) | `mlc/codegen/codegen_memory.ml:3265` | 26 | 21 | 4 | 3 | 1 | 1314.52 | 46.76 |
| [`mlc.codegen.codegen_memory.emit_heap_bytes_used_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-bytes-used-function-function-emit-heap-bytes-used-function-state-mlc-codegen-codegen-memory-ml-216011958) | `mlc/codegen/codegen_memory.ml:3207` | 26 | 21 | 4 | 3 | 1 | 1301.89 | 46.79 |
| [`mlc.codegen.codegen_memory.emit_heap_count_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-count-function-function-emit-heap-count-function-state-mlc-codegen-codegen-memory-ml-2002706044) | `mlc/codegen/codegen_memory.ml:2934` | 48 | 43 | 4 | 3 | 1 | 3287.82 | 38.16 |
| [`mlc.codegen.codegen_memory.emit_heap_free_blocks_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-free-blocks-function-function-emit-heap-free-blocks-function-state-mlc-codegen-codegen-memory-ml-439642176) | `mlc/codegen/codegen_memory.ml:3294` | 55 | 51 | 5 | 4 | 1 | 4101.88 | 36.07 |
| [`mlc.codegen.codegen_memory.emit_heap_free_bytes_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-free-bytes-function-function-emit-heap-free-bytes-function-state-mlc-codegen-codegen-memory-ml-1853574576) | `mlc/codegen/codegen_memory.ml:3365` | 57 | 53 | 5 | 4 | 1 | 4378.74 | 35.53 |
| [`mlc.codegen.codegen_memory.emit_heap_grow_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-grow-function-function-emit-heap-grow-function-state-mlc-codegen-codegen-memory-ml-759712978) | `mlc/codegen/codegen_memory.ml:3438` | 101 | 98 | 4 | 3 | 1 | 8899.73 | 28.09 |
| [`mlc.codegen.codegen_memory.emit_heap_init`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-heap-init-function-emit-heap-init-state-heap-size-mlc-codegen-codegen-memory-ml-438456146) | `mlc/codegen/codegen_memory.ml:381` | 160 | 154 | 16 | 16 | 2 | 12978.5 | 20.97 |
| [`mlc.codegen.codegen_memory.emit_incref_function`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-incref-function-function-emit-incref-function-state-mlc-codegen-codegen-memory-ml-2119130748) | `mlc/codegen/codegen_memory.ml:2918` | 5 | 3 | 1 | 0 | 0 | 136.74 | 69.66 |
| [`mlc.codegen.codegen_memory.emit_runtime_alignment`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-emit-runtime-alignment-function-emit-runtime-alignment-state-mlc-codegen-codegen-memory-ml-540777084) | `mlc/codegen/codegen_memory.ml:656` | 8 | 5 | 2 | 1 | 1 | 246.12 | 63.29 |
| [`mlc.codegen.codegen_memory.ensure_gc_data`](File-mlc-codegen-codegen-memory-ml-2136639668.md#function-function-mlc-codegen-codegen-memory-ensure-gc-data-function-ensure-gc-data-state-mlc-codegen-codegen-memory-ml-2102654204) | `mlc/codegen/codegen_memory.ml:293` | 69 | 59 | 16 | 19 | 2 | 3906.36 | 32.59 |
| [`mlc.codegen.codegen_opt.accesses`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-accesses-function-accesses-body-mlc-codegen-codegen-opt-ml-1916638795) | `mlc/codegen/codegen_opt.ml:123` | 23 | 23 | 10 | 16 | 3 | 1225.65 | 47.33 |
| [`mlc.codegen.codegen_opt.children`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-children-function-children-node-mlc-codegen-codegen-opt-ml-1600104443) | `mlc/codegen/codegen_opt.ml:98` | 20 | 34 | 32 | 31 | 1 | 2158.56 | 43.97 |
| [`mlc.codegen.codegen_opt.intervals`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-intervals-function-intervals-body-mlc-codegen-codegen-opt-ml-1010342363) | `mlc/codegen/codegen_opt.ml:149` | 27 | 33 | 19 | 29 | 3 | 1642.81 | 43.71 |
| [`mlc.codegen.codegen_opt.name_byte`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-name-byte-function-name-byte-value-mlc-codegen-codegen-opt-ml-1142459016) | `mlc/codegen/codegen_opt.ml:26` | 3 | 1 | 1 | 0 | 0 | 174.17 | 73.77 |
| [`mlc.codegen.codegen_opt.scalar_slot`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-scalar-slot-function-scalar-slot-state-target-field-with-contract-false-mlc-codegen-codegen-opt-ml-1639168588) | `mlc/codegen/codegen_opt.ml:210` | 19 | 17 | 11 | 21 | 5 | 1071.12 | 49.41 |
| [`mlc.codegen.codegen_opt.scalar_uses`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-scalar-uses-function-scalar-uses-records-declaration-index-fields-mlc-codegen-codegen-opt-ml-1870508664) | `mlc/codegen/codegen_opt.ml:185` | 19 | 24 | 19 | 27 | 3 | 1066.79 | 48.35 |
| [`mlc.codegen.codegen_opt.unused_functions`](File-mlc-codegen-codegen-opt-ml-1574478370.md#function-function-mlc-codegen-codegen-opt-unused-functions-function-unused-functions-state-mlc-codegen-codegen-opt-ml-320904552) | `mlc/codegen/codegen_opt.ml:33` | 52 | 63 | 32 | 58 | 4 | 3648.42 | 33.32 |
| [`mlc.codegen.codegen_runtime._emit_build_args_linux`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-build-args-linux-function-emit-build-args-linux-state-mlc-codegen-codegen-runtime-ml-745727140) | `mlc/codegen/codegen_runtime.ml:4003` | 79 | 77 | 1 | 0 | 0 | 7824.7 | 31.21 |
| [`mlc.codegen.codegen_runtime._emit_byte_scan_loop_header`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-byte-scan-loop-header-function-emit-byte-scan-loop-header-state-target-mlc-codegen-codegen-runtime-ml-829747533) | `mlc/codegen/codegen_runtime.ml:573` | 9 | 6 | 2 | 1 | 1 | 475.97 | 60.17 |
| [`mlc.codegen.codegen_runtime._emit_float_integer_range_guard`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-float-integer-range-guard-function-emit-float-integer-range-guard-state-fallback-mlc-codegen-codegen-runtime-ml-1373943774) | `mlc/codegen/codegen_runtime.ml:144` | 8 | 6 | 1 | 0 | 0 | 405.81 | 61.9 |
| [`mlc.codegen.codegen_runtime._emit_force_xmm0_to_float_value`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-force-xmm0-to-float-value-function-emit-force-xmm0-to-float-value-state-mlc-codegen-codegen-runtime-ml-26923332) | `mlc/codegen/codegen_runtime.ml:197` | 19 | 17 | 1 | 0 | 0 | 1144.21 | 50.56 |
| [`mlc.codegen.codegen_runtime._emit_maximal_suffix`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-maximal-suffix-function-emit-maximal-suffix-state-reverse-opposite-order-mlc-codegen-codegen-runtime-ml-2093704362) | `mlc/codegen/codegen_runtime.ml:784` | 53 | 49 | 2 | 1 | 1 | 3997.32 | 36.9 |
| [`mlc.codegen.codegen_runtime._emit_mov_rax_i64_max`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-mov-rax-i64-max-function-emit-mov-rax-i64-max-state-mlc-codegen-codegen-runtime-ml-2102702944) | `mlc/codegen/codegen_runtime.ml:75` | 11 | 8 | 2 | 1 | 1 | 413.68 | 58.69 |
| [`mlc.codegen.codegen_runtime._emit_mov_rax_u64_hi_lo`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-mov-rax-u64-hi-lo-function-emit-mov-rax-u64-hi-lo-state-hi32-lo32-mlc-codegen-codegen-runtime-ml-1071085340) | `mlc/codegen/codegen_runtime.ml:63` | 9 | 6 | 2 | 1 | 1 | 385.44 | 60.81 |
| [`mlc.codegen.codegen_runtime._emit_native_crc_wrapper`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-native-crc-wrapper-function-emit-native-crc-wrapper-state-label-raw-label-mlc-codegen-codegen-runtime-ml-65970373) | `mlc/codegen/codegen_runtime.ml:1335` | 61 | 59 | 1 | 0 | 0 | 5759.18 | 34.59 |
| [`mlc.codegen.codegen_runtime._emit_normalize_xmm0_to_value`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-normalize-xmm0-to-value-function-emit-normalize-xmm0-to-value-state-mlc-codegen-codegen-runtime-ml-2037712558) | `mlc/codegen/codegen_runtime.ml:155` | 33 | 31 | 1 | 0 | 0 | 2263.3 | 43.25 |
| [`mlc.codegen.codegen_runtime._emit_search_budget`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-search-budget-function-emit-search-budget-state-mlc-codegen-codegen-runtime-ml-1155602374) | `mlc/codegen/codegen_runtime.ml:999` | 14 | 12 | 1 | 0 | 0 | 844.92 | 54.37 |
| [`mlc.codegen.codegen_runtime._emit_search_byte`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-search-byte-function-emit-search-byte-state-reg-byte-reg-base-reverse-mlc-codegen-codegen-runtime-ml-1772616314) | `mlc/codegen/codegen_runtime.ml:770` | 8 | 5 | 2 | 1 | 1 | 312.16 | 62.57 |
| [`mlc.codegen.codegen_runtime._emit_to_double_xmm`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-to-double-xmm-function-emit-to-double-xmm-state-xmm-fail-label-mlc-codegen-codegen-runtime-ml-1880184763) | `mlc/codegen/codegen_runtime.ml:89` | 48 | 40 | 7 | 6 | 1 | 3352.21 | 37.7 |
| [`mlc.codegen.codegen_runtime._emit_two_way_search`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-two-way-search-function-emit-two-way-search-state-reverse-l-miss-l-return-mlc-codegen-codegen-runtime-ml-113347494) | `mlc/codegen/codegen_runtime.ml:846` | 141 | 133 | 5 | 4 | 1 | 13173.06 | 23.6 |
| [`mlc.codegen.codegen_runtime._ensure_byte_search_table`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-ensure-byte-search-table-function-ensure-byte-search-table-state-mlc-codegen-codegen-runtime-ml-19967732) | `mlc/codegen/codegen_runtime.ml:557` | 11 | 8 | 4 | 4 | 2 | 385 | 58.64 |
| [`mlc.codegen.codegen_runtime._ensure_crc_tables`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-ensure-crc-tables-function-ensure-crc-tables-state-mlc-codegen-codegen-runtime-ml-1516024476) | `mlc/codegen/codegen_runtime.ml:1177` | 9 | 5 | 3 | 2 | 1 | 343.38 | 61.03 |
| [`mlc.codegen.codegen_runtime._make_crc_table`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-make-crc-table-function-make-crc-table-poly-mlc-codegen-codegen-runtime-ml-672147517) | `mlc/codegen/codegen_runtime.ml:1159` | 15 | 13 | 4 | 6 | 3 | 622.67 | 54.24 |
| [`mlc.codegen.codegen_runtime.cg_runtime_init`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-cg-runtime-init-function-cg-runtime-init-state-mlc-codegen-codegen-runtime-ml-2039830360) | `mlc/codegen/codegen_runtime.ml:57` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.codegen.codegen_runtime.emit_build_args_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-build-args-function-function-emit-build-args-function-state-mlc-codegen-codegen-runtime-ml-534829940) | `mlc/codegen/codegen_runtime.ml:4091` | 126 | 125 | 2 | 1 | 1 | 13212.88 | 25.06 |
| [`mlc.codegen.codegen_runtime.emit_builtin_copyArray_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-copyarray-function-function-emit-builtin-copyarray-function-state-mlc-codegen-codegen-runtime-ml-1370754338) | `mlc/codegen/codegen_runtime.ml:4440` | 115 | 113 | 1 | 0 | 0 | 11384.68 | 26.51 |
| [`mlc.codegen.codegen_runtime.emit_builtin_copyBytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-copybytes-function-function-emit-builtin-copybytes-function-state-mlc-codegen-codegen-runtime-ml-367431250) | `mlc/codegen/codegen_runtime.ml:4263` | 91 | 89 | 1 | 0 | 0 | 8685.77 | 29.55 |
| [`mlc.codegen.codegen_runtime.emit_builtin_copyStringBytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-copystringbytes-function-function-emit-builtin-copystringbytes-function-state-mlc-codegen-codegen-runtime-ml-1181575084) | `mlc/codegen/codegen_runtime.ml:2137` | 91 | 89 | 1 | 0 | 0 | 8711.57 | 29.54 |
| [`mlc.codegen.codegen_runtime.emit_builtin_fillBytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-fillbytes-function-function-emit-builtin-fillbytes-function-state-mlc-codegen-codegen-runtime-ml-1031161770) | `mlc/codegen/codegen_runtime.ml:4571` | 69 | 67 | 1 | 0 | 0 | 6297.89 | 33.15 |
| [`mlc.codegen.codegen_runtime.emit_builtin_gc_collect_async_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-collect-async-function-function-emit-builtin-gc-collect-async-function-state-mlc-codegen-codegen-runtime-ml-1097920536) | `mlc/codegen/codegen_runtime.ml:4719` | 12 | 11 | 2 | 1 | 1 | 615 | 56.66 |
| [`mlc.codegen.codegen_runtime.emit_builtin_gc_collect_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-collect-function-function-emit-builtin-gc-collect-function-state-mlc-codegen-codegen-runtime-ml-1836857400) | `mlc/codegen/codegen_runtime.ml:4802` | 10 | 8 | 1 | 0 | 0 | 478.32 | 59.29 |
| [`mlc.codegen.codegen_runtime.emit_builtin_gc_frame_step_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-frame-step-function-function-emit-builtin-gc-frame-step-function-state-mlc-codegen-codegen-runtime-ml-1613549632) | `mlc/codegen/codegen_runtime.ml:4734` | 65 | 62 | 5 | 5 | 2 | 6023.67 | 33.31 |
| [`mlc.codegen.codegen_runtime.emit_builtin_gc_set_limit_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-gc-set-limit-function-function-emit-builtin-gc-set-limit-function-state-mlc-codegen-codegen-runtime-ml-1019220532) | `mlc/codegen/codegen_runtime.ml:4817` | 50 | 48 | 1 | 0 | 0 | 3854.48 | 37.7 |
| [`mlc.codegen.codegen_runtime.emit_builtin_input_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-input-function-function-emit-builtin-input-function-state-mlc-codegen-codegen-runtime-ml-1368324302) | `mlc/codegen/codegen_runtime.ml:4693` | 19 | 17 | 1 | 0 | 0 | 1063.28 | 50.78 |
| [`mlc.codegen.codegen_runtime.emit_builtin_len_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-builtin-len-function-function-emit-builtin-len-function-state-mlc-codegen-codegen-runtime-ml-919784296) | `mlc/codegen/codegen_runtime.ml:4652` | 32 | 30 | 1 | 0 | 0 | 2457.28 | 43.29 |
| [`mlc.codegen.codegen_runtime.emit_bytes_compare_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-compare-function-function-emit-bytes-compare-function-state-mlc-codegen-codegen-runtime-ml-170599544) | `mlc/codegen/codegen_runtime.ml:2059` | 66 | 64 | 1 | 0 | 0 | 6272.92 | 33.58 |
| [`mlc.codegen.codegen_runtime.emit_bytes_constant_time_eq_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-constant-time-eq-function-function-emit-bytes-constant-time-eq-function-state-mlc-codegen-codegen-runtime-ml-1957626140) | `mlc/codegen/codegen_runtime.ml:501` | 53 | 51 | 1 | 0 | 0 | 4636.05 | 36.58 |
| [`mlc.codegen.codegen_runtime.emit_bytes_endswith_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-endswith-function-function-emit-bytes-endswith-function-state-mlc-codegen-codegen-runtime-ml-619147724) | `mlc/codegen/codegen_runtime.ml:1837` | 50 | 48 | 1 | 0 | 0 | 4346.45 | 37.33 |
| [`mlc.codegen.codegen_runtime.emit_bytes_hash_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-hash-function-function-emit-bytes-hash-function-state-mlc-codegen-codegen-runtime-ml-1093074800) | `mlc/codegen/codegen_runtime.ml:1693` | 37 | 35 | 1 | 0 | 0 | 3057.31 | 41.25 |
| [`mlc.codegen.codegen_runtime.emit_bytes_indexof_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-indexof-function-function-emit-bytes-indexof-function-state-mlc-codegen-codegen-runtime-ml-2096478812) | `mlc/codegen/codegen_runtime.ml:1896` | 80 | 78 | 1 | 0 | 0 | 7554.28 | 31.2 |
| [`mlc.codegen.codegen_runtime.emit_bytes_lastindexof_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-lastindexof-function-function-emit-bytes-lastindexof-function-state-mlc-codegen-codegen-runtime-ml-1410025644) | `mlc/codegen/codegen_runtime.ml:1989` | 59 | 57 | 1 | 0 | 0 | 5267.17 | 35.18 |
| [`mlc.codegen.codegen_runtime.emit_bytes_startswith_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-bytes-startswith-function-function-emit-bytes-startswith-function-state-mlc-codegen-codegen-runtime-ml-1583047876) | `mlc/codegen/codegen_runtime.ml:1781` | 47 | 45 | 1 | 0 | 0 | 4025.57 | 38.15 |
| [`mlc.codegen.codegen_runtime.emit_callStats_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-callstats-function-function-emit-callstats-function-state-mlc-codegen-codegen-runtime-ml-1296788652) | `mlc/codegen/codegen_runtime.ml:4883` | 50 | 45 | 10 | 12 | 3 | 4299.17 | 36.15 |
| [`mlc.codegen.codegen_runtime.emit_copy_bytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-copy-bytes-function-function-emit-copy-bytes-function-state-mlc-codegen-codegen-runtime-ml-710271692) | `mlc/codegen/codegen_runtime.ml:2249` | 128 | 126 | 1 | 0 | 0 | 12537.41 | 25.2 |
| [`mlc.codegen.codegen_runtime.emit_cpu_init_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-cpu-init-function-function-emit-cpu-init-function-state-mlc-codegen-codegen-runtime-ml-156433868) | `mlc/codegen/codegen_runtime.ml:222` | 100 | 98 | 1 | 0 | 0 | 9104.32 | 28.51 |
| [`mlc.codegen.codegen_runtime.emit_crc32_update_raw_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-crc32-update-raw-function-function-emit-crc32-update-raw-function-state-mlc-codegen-codegen-runtime-ml-549775004) | `mlc/codegen/codegen_runtime.ml:1246` | 86 | 84 | 1 | 0 | 0 | 8216.4 | 30.26 |
| [`mlc.codegen.codegen_runtime.emit_crc32c_update_raw_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-crc32c-update-raw-function-function-emit-crc32c-update-raw-function-state-mlc-codegen-codegen-runtime-ml-1330212860) | `mlc/codegen/codegen_runtime.ml:1189` | 54 | 52 | 1 | 0 | 0 | 4398.14 | 36.56 |
| [`mlc.codegen.codegen_runtime.emit_fill_bytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-fill-bytes-function-function-emit-fill-bytes-function-state-mlc-codegen-codegen-runtime-ml-665054572) | `mlc/codegen/codegen_runtime.ml:2505` | 88 | 86 | 1 | 0 | 0 | 7834.92 | 30.18 |
| [`mlc.codegen.codegen_runtime.emit_fill_qwords_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-fill-qwords-function-function-emit-fill-qwords-function-state-mlc-codegen-codegen-runtime-ml-1398510114) | `mlc/codegen/codegen_runtime.ml:2610` | 38 | 36 | 1 | 0 | 0 | 2928.11 | 41.13 |
| [`mlc.codegen.codegen_runtime.emit_find_byte_forward_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-find-byte-forward-function-function-emit-find-byte-forward-function-state-mlc-codegen-codegen-runtime-ml-948367850) | `mlc/codegen/codegen_runtime.ml:587` | 87 | 85 | 1 | 0 | 0 | 7691.24 | 30.35 |
| [`mlc.codegen.codegen_runtime.emit_find_byte_reverse_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-find-byte-reverse-function-function-emit-find-byte-reverse-function-state-mlc-codegen-codegen-runtime-ml-1832090052) | `mlc/codegen/codegen_runtime.ml:677` | 85 | 83 | 1 | 0 | 0 | 7441.56 | 30.67 |
| [`mlc.codegen.codegen_runtime.emit_init_argvw_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-init-argvw-function-function-emit-init-argvw-function-state-mlc-codegen-codegen-runtime-ml-1233742276) | `mlc/codegen/codegen_runtime.ml:3968` | 25 | 23 | 1 | 0 | 0 | 1599.61 | 46.94 |
| [`mlc.codegen.codegen_runtime.emit_int_to_dec_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-int-to-dec-function-function-emit-int-to-dec-function-state-mlc-codegen-codegen-runtime-ml-1742139360) | `mlc/codegen/codegen_runtime.ml:2657` | 49 | 47 | 1 | 0 | 0 | 4302 | 37.55 |
| [`mlc.codegen.codegen_runtime.emit_make_error_const_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-make-error-const-function-function-emit-make-error-const-function-state-mlc-codegen-codegen-runtime-ml-2096214464) | `mlc/codegen/codegen_runtime.ml:30` | 25 | 23 | 1 | 0 | 0 | 2049.24 | 46.18 |
| [`mlc.codegen.codegen_runtime.emit_mem_eq_bytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-mem-eq-bytes-function-function-emit-mem-eq-bytes-function-state-mlc-codegen-codegen-runtime-ml-261482808) | `mlc/codegen/codegen_runtime.ml:400` | 86 | 84 | 1 | 0 | 0 | 7575.07 | 30.5 |
| [`mlc.codegen.codegen_runtime.emit_mem_indexof_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-mem-indexof-function-function-emit-mem-indexof-function-state-mlc-codegen-codegen-runtime-ml-148236232) | `mlc/codegen/codegen_runtime.ml:1018` | 72 | 70 | 1 | 0 | 0 | 6799.52 | 32.51 |
| [`mlc.codegen.codegen_runtime.emit_mem_lastindexof_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-mem-lastindexof-function-function-emit-mem-lastindexof-function-state-mlc-codegen-codegen-runtime-ml-263126932) | `mlc/codegen/codegen_runtime.ml:1093` | 63 | 61 | 1 | 0 | 0 | 5677.29 | 34.33 |
| [`mlc.codegen.codegen_runtime.emit_move_bytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-move-bytes-function-function-emit-move-bytes-function-state-mlc-codegen-codegen-runtime-ml-435740628) | `mlc/codegen/codegen_runtime.ml:2395` | 95 | 93 | 1 | 0 | 0 | 8463.39 | 29.22 |
| [`mlc.codegen.codegen_runtime.emit_native_crc32_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-native-crc32-function-function-emit-native-crc32-function-state-mlc-codegen-codegen-runtime-ml-296402724) | `mlc/codegen/codegen_runtime.ml:1405` | 3 | 1 | 1 | 0 | 0 | 55.35 | 77.25 |
| [`mlc.codegen.codegen_runtime.emit_native_crc32c_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-native-crc32c-function-function-emit-native-crc32c-function-state-mlc-codegen-codegen-runtime-ml-581375542) | `mlc/codegen/codegen_runtime.ml:1399` | 3 | 1 | 1 | 0 | 0 | 55.35 | 77.25 |
| [`mlc.codegen.codegen_runtime.emit_runtime_cpu_active_features_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-runtime-cpu-active-features-function-function-emit-runtime-cpu-active-features-function-state-mlc-codegen-codegen-runtime-ml-698579582) | `mlc/codegen/codegen_runtime.ml:349` | 8 | 6 | 1 | 0 | 0 | 352.3 | 62.33 |
| [`mlc.codegen.codegen_runtime.emit_runtime_cpu_features_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-runtime-cpu-features-function-function-emit-runtime-cpu-features-function-state-mlc-codegen-codegen-runtime-ml-1281190268) | `mlc/codegen/codegen_runtime.ml:338` | 8 | 6 | 1 | 0 | 0 | 352.3 | 62.33 |
| [`mlc.codegen.codegen_runtime.emit_runtime_cpu_set_mask_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-runtime-cpu-set-mask-function-function-emit-runtime-cpu-set-mask-function-state-mlc-codegen-codegen-runtime-ml-1204335896) | `mlc/codegen/codegen_runtime.ml:360` | 37 | 35 | 1 | 0 | 0 | 2788.4 | 41.53 |
| [`mlc.codegen.codegen_runtime.emit_scan_byte2_bytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-scan-byte2-bytes-function-function-emit-scan-byte2-bytes-function-state-mlc-codegen-codegen-runtime-ml-339157064) | `mlc/codegen/codegen_runtime.ml:1504` | 77 | 75 | 1 | 0 | 0 | 6883.08 | 31.84 |
| [`mlc.codegen.codegen_runtime.emit_scan_nul_bytes_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-scan-nul-bytes-function-function-emit-scan-nul-bytes-function-state-mlc-codegen-codegen-runtime-ml-1043760700) | `mlc/codegen/codegen_runtime.ml:1411` | 80 | 78 | 1 | 0 | 0 | 6979.83 | 31.44 |
| [`mlc.codegen.codegen_runtime.emit_scan_nul_wchars_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-scan-nul-wchars-function-function-emit-scan-nul-wchars-function-state-mlc-codegen-codegen-runtime-ml-831721098) | `mlc/codegen/codegen_runtime.ml:1593` | 87 | 85 | 1 | 0 | 0 | 7706.12 | 30.34 |
| [`mlc.codegen.codegen_runtime.emit_string_eq_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-string-eq-function-function-emit-string-eq-function-state-mlc-codegen-codegen-runtime-ml-2116402438) | `mlc/codegen/codegen_runtime.ml:3294` | 30 | 28 | 1 | 0 | 0 | 2155.95 | 44.3 |
| [`mlc.codegen.codegen_runtime.emit_string_hash_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-string-hash-function-function-emit-string-hash-function-state-mlc-codegen-codegen-runtime-ml-325949198) | `mlc/codegen/codegen_runtime.ml:1737` | 37 | 35 | 1 | 0 | 0 | 3057.31 | 41.25 |
| [`mlc.codegen.codegen_runtime.emit_strlen_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-strlen-function-function-emit-strlen-function-state-mlc-codegen-codegen-runtime-ml-1167218460) | `mlc/codegen/codegen_runtime.ml:3273` | 17 | 15 | 1 | 0 | 0 | 1033.99 | 51.92 |
| [`mlc.codegen.codegen_runtime.emit_toFloat_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-tofloat-function-function-emit-tofloat-function-state-mlc-codegen-codegen-runtime-ml-1619213004) | `mlc/codegen/codegen_runtime.ml:2913` | 22 | 20 | 1 | 0 | 0 | 1334.52 | 48.7 |
| [`mlc.codegen.codegen_runtime.emit_toNumber_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-tonumber-function-function-emit-tonumber-function-state-mlc-codegen-codegen-runtime-ml-612955968) | `mlc/codegen/codegen_runtime.ml:2718` | 166 | 164 | 1 | 0 | 0 | 16355.83 | 21.93 |
| [`mlc.codegen.codegen_runtime.emit_typed_array_element_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-typed-array-element-function-function-emit-typed-array-element-function-state-mlc-codegen-codegen-runtime-ml-1819255596) | `mlc/codegen/codegen_runtime.ml:4371` | 66 | 64 | 1 | 0 | 0 | 5614.63 | 33.92 |
| [`mlc.codegen.codegen_runtime.emit_typeName_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-typename-function-function-emit-typename-function-state-mlc-codegen-codegen-runtime-ml-604461264) | `mlc/codegen/codegen_runtime.ml:3074` | 178 | 176 | 37 | 102 | 5 | 15738.48 | 16.55 |
| [`mlc.codegen.codegen_runtime.emit_typeof_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-typeof-function-function-emit-typeof-function-state-mlc-codegen-codegen-runtime-ml-884885964) | `mlc/codegen/codegen_runtime.ml:2941` | 111 | 109 | 1 | 0 | 0 | 9666.81 | 27.34 |
| [`mlc.codegen.codegen_runtime.emit_unhandled_error_exit_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-unhandled-error-exit-function-function-emit-unhandled-error-exit-function-state-mlc-codegen-codegen-runtime-ml-856176908) | `mlc/codegen/codegen_runtime.ml:3812` | 115 | 100 | 1 | 0 | 0 | 10837.09 | 26.66 |
| [`mlc.codegen.codegen_runtime.emit_unhandled_error_exit_function.local._emit_writefile`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#nested_function-nested-function-mlc-codegen-codegen-runtime-emit-unhandled-error-exit-function-local-emit-writefile-function-emit-writefile-state2-lbl-ln-mlc-codegen-codegen-runtime-ml-54962409) | `mlc/codegen/codegen_runtime.ml:3829` | 5 | 3 | 1 | 0 | 0 | 179.85 | 68.83 |
| [`mlc.codegen.codegen_runtime.emit_unhandled_error_exit_function.local._emit_writefile_ptr_len`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#nested_function-nested-function-mlc-codegen-codegen-runtime-emit-unhandled-error-exit-function-local-emit-writefile-ptr-len-function-emit-writefile-ptr-len-state2-mlc-codegen-codegen-runtime-ml-338525475) | `mlc/codegen/codegen_runtime.ml:3818` | 8 | 6 | 1 | 0 | 0 | 338.21 | 62.46 |
| [`mlc.codegen.codegen_runtime.emit_value_eq_function`](File-mlc-codegen-codegen-runtime-ml-1845689217.md#function-function-mlc-codegen-codegen-runtime-emit-value-eq-function-function-emit-value-eq-function-state-mlc-codegen-codegen-runtime-ml-183796344) | `mlc/codegen/codegen_runtime.ml:3336` | 386 | 384 | 1 | 0 | 0 | 46481.41 | 10.76 |
| [`mlc.codegen.codegen_scope._add_binding_to_current_scope`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-add-binding-to-current-scope-function-add-binding-to-current-scope-state-b-mlc-codegen-codegen-scope-ml-1481177074) | `mlc/codegen/codegen_scope.ml:965` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_scope._append_unique`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-append-unique-function-append-unique-items-value-mlc-codegen-codegen-scope-ml-873548608) | `mlc/codegen/codegen_scope.ml:262` | 18 | 14 | 9 | 17 | 4 | 646.29 | 51.73 |
| [`mlc.codegen.codegen_scope._arr_has`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-arr-has-inline-function-arr-has-arr-value-mlc-codegen-codegen-scope-ml-625151476) | `mlc/codegen/codegen_scope.ml:283` | 7 | 6 | 5 | 5 | 2 | 274.79 | 63.81 |
| [`mlc.codegen.codegen_scope._check_reserved_ident`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-check-reserved-ident-function-check-reserved-ident-state-name-decl-node-mlc-codegen-codegen-scope-ml-1092621700) | `mlc/codegen/codegen_scope.ml:971` | 8 | 5 | 2 | 1 | 1 | 201.74 | 63.89 |
| [`mlc.codegen.codegen_scope._coerce_name`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-coerce-name-function-coerce-name-name-mlc-codegen-codegen-scope-ml-986629978) | `mlc/codegen/codegen_scope.ml:842` | 13 | 14 | 8 | 9 | 2 | 432.44 | 56.17 |
| [`mlc.codegen.codegen_scope._decl_key`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-decl-key-function-decl-key-node-name-mlc-codegen-codegen-scope-ml-966656368) | `mlc/codegen/codegen_scope.ml:945` | 3 | 1 | 1 | 0 | 0 | 77.71 | 76.22 |
| [`mlc.codegen.codegen_scope._decl_node_key`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-decl-node-key-inline-function-decl-node-key-node-mlc-codegen-codegen-scope-ml-188869874) | `mlc/codegen/codegen_scope.ml:325` | 38 | 48 | 24 | 38 | 3 | 1838.57 | 39.45 |
| [`mlc.codegen.codegen_scope._declare_in_current_scope`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-in-current-scope-function-declare-in-current-scope-state-b-mlc-codegen-codegen-scope-ml-949818152) | `mlc/codegen/codegen_scope.ml:580` | 36 | 29 | 9 | 10 | 2 | 1611.37 | 42.38 |
| [`mlc.codegen.codegen_scope._drop_last_frame`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-drop-last-frame-function-drop-last-frame-arr-mlc-codegen-codegen-scope-ml-1384258026) | `mlc/codegen/codegen_scope.ml:233` | 14 | 16 | 8 | 7 | 1 | 708.49 | 53.96 |
| [`mlc.codegen.codegen_scope._emit_make_error_const`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-make-error-const-function-emit-make-error-const-state-code-message-mlc-codegen-codegen-scope-ml-556035598) | `mlc/codegen/codegen_scope.ml:398` | 13 | 12 | 2 | 1 | 1 | 588.67 | 56.04 |
| [`mlc.codegen.codegen_scope._emit_module_init_dependency_error`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-module-init-dependency-error-function-emit-module-init-dependency-error-state-target-name-target-file-target-state-node-mlc-codegen-codegen-scope-ml-67747104) | `mlc/codegen/codegen_scope.ml:1468` | 14 | 15 | 6 | 5 | 1 | 763.6 | 54.01 |
| [`mlc.codegen.codegen_scope._frame_last_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-frame-last-binding-inline-function-frame-last-binding-frame-name-mlc-codegen-codegen-scope-ml-1237157440) | `mlc/codegen/codegen_scope.ml:192` | 13 | 10 | 5 | 5 | 2 | 335.2 | 57.35 |
| [`mlc.codegen.codegen_scope._func_global_lookup`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-func-global-lookup-inline-function-func-global-lookup-arr-name-mlc-codegen-codegen-scope-ml-480068282) | `mlc/codegen/codegen_scope.ml:366` | 18 | 15 | 13 | 17 | 3 | 841.14 | 50.39 |
| [`mlc.codegen.codegen_scope._has_data_label`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-has-data-label-function-has-data-label-labels-name-mlc-codegen-codegen-scope-ml-312136563) | `mlc/codegen/codegen_scope.ml:387` | 8 | 7 | 6 | 6 | 2 | 337.97 | 61.79 |
| [`mlc.codegen.codegen_scope._heap_cfg_get_any`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-heap-cfg-get-any-inline-function-heap-cfg-get-any-state-key-mlc-codegen-codegen-scope-ml-681445032) | `mlc/codegen/codegen_scope.ml:208` | 14 | 10 | 11 | 12 | 2 | 665.96 | 53.75 |
| [`mlc.codegen.codegen_scope._heap_cfg_get_bool`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-heap-cfg-get-bool-inline-function-heap-cfg-get-bool-state-key-defaultv-mlc-codegen-codegen-scope-ml-263182827) | `mlc/codegen/codegen_scope.ml:225` | 5 | 4 | 2 | 1 | 1 | 144.43 | 69.36 |
| [`mlc.codegen.codegen_scope._is_ascii_alpha`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-is-ascii-alpha-inline-function-is-ascii-alpha-ch-mlc-codegen-codegen-scope-ml-1897055775) | `mlc/codegen/codegen_scope.ml:101` | 7 | 9 | 53 | 52 | 1 | 1438.57 | 52.32 |
| [`mlc.codegen.codegen_scope._is_ascii_digit`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-is-ascii-digit-inline-function-is-ascii-digit-ch-mlc-codegen-codegen-scope-ml-1063018823) | `mlc/codegen/codegen_scope.ml:95` | 3 | 1 | 1 | 0 | 0 | 207.45 | 73.23 |
| [`mlc.codegen.codegen_scope._is_reserved_identifier`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-is-reserved-identifier-inline-function-is-reserved-identifier-state-name-mlc-codegen-codegen-scope-ml-529530772) | `mlc/codegen/codegen_scope.ml:250` | 9 | 9 | 5 | 5 | 2 | 330 | 60.88 |
| [`mlc.codegen.codegen_scope._map_int_get`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-map-int-get-inline-function-map-int-get-arr-key-defaultv-mlc-codegen-codegen-scope-ml-1228131745) | `mlc/codegen/codegen_scope.ml:293` | 18 | 14 | 13 | 15 | 2 | 830.22 | 50.43 |
| [`mlc.codegen.codegen_scope._maybe_emit_module_init_guard_for_global_read`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-maybe-emit-module-init-guard-for-global-read-function-maybe-emit-module-init-guard-for-global-read-state-binding-target-name-node-mlc-codegen-codegen-scope-ml-147704174) | `mlc/codegen/codegen_scope.ml:1485` | 27 | 29 | 7 | 6 | 1 | 1647.69 | 45.31 |
| [`mlc.codegen.codegen_scope._name_has_dot`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-name-has-dot-inline-function-name-has-dot-name-mlc-codegen-codegen-scope-ml-1624076743) | `mlc/codegen/codegen_scope.ml:314` | 8 | 8 | 5 | 5 | 2 | 269.21 | 62.61 |
| [`mlc.codegen.codegen_scope._next_binding_id`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-next-binding-id-function-next-binding-id-state-mlc-codegen-codegen-scope-ml-1544857556) | `mlc/codegen/codegen_scope.ml:939` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_scope._sanitize_ident`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-sanitize-ident-function-sanitize-ident-name-mlc-codegen-codegen-scope-ml-2003671040) | `mlc/codegen/codegen_scope.ml:111` | 23 | 22 | 10 | 12 | 2 | 697.67 | 49.04 |
| [`mlc.codegen.codegen_scope._scope_depth`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-scope-depth-inline-function-scope-depth-state-mlc-codegen-codegen-scope-ml-367959883) | `mlc/codegen/codegen_scope.ml:139` | 4 | 3 | 2 | 1 | 1 | 131.69 | 71.76 |
| [`mlc.codegen.codegen_scope.accept`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-accept-function-accept-s-mlc-codegen-codegen-scope-ml-941567756) | `mlc/codegen/codegen_scope.ml:874` | 7 | 9 | 16 | 15 | 1 | 466.15 | 60.73 |
| [`mlc.codegen.codegen_scope.analysis_layout_function_locals`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-analysis-layout-function-locals-function-analysis-layout-function-locals-state-base-offset-mlc-codegen-codegen-scope-ml-965038881) | `mlc/codegen/codegen_scope.ml:1822` | 23 | 23 | 10 | 12 | 2 | 873.63 | 48.36 |
| [`mlc.codegen.codegen_scope.analysis_reset_function`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-analysis-reset-function-function-analysis-reset-function-state-mlc-codegen-codegen-scope-ml-1837008426) | `mlc/codegen/codegen_scope.ml:1809` | 9 | 7 | 1 | 0 | 0 | 275.94 | 61.96 |
| [`mlc.codegen.codegen_scope.bind_param`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-bind-param-function-bind-param-state-name-offset-decl-node-mlc-codegen-codegen-scope-ml-1044192007) | `mlc/codegen/codegen_scope.ml:1332` | 31 | 24 | 11 | 20 | 5 | 1236 | 44.34 |
| [`mlc.codegen.codegen_scope.cg_declare_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-declare-binding-function-cg-declare-binding-state-name-kind-is-const-const-expr-const-value-py-decl-node-mlc-codegen-codegen-scope-ml-79290834) | `mlc/codegen/codegen_scope.ml:628` | 70 | 37 | 34 | 43 | 3 | 3060.33 | 30.77 |
| [`mlc.codegen.codegen_scope.cg_next_binding_id`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-next-binding-id-function-cg-next-binding-id-state-mlc-codegen-codegen-scope-ml-843506688) | `mlc/codegen/codegen_scope.ml:502` | 4 | 2 | 1 | 0 | 0 | 71.7 | 73.74 |
| [`mlc.codegen.codegen_scope.cg_precompute_const_binding_value`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-precompute-const-binding-value-function-cg-precompute-const-binding-value-state-name-pyv-mlc-codegen-codegen-scope-ml-632647422) | `mlc/codegen/codegen_scope.ml:781` | 36 | 31 | 12 | 21 | 5 | 1341.28 | 42.54 |
| [`mlc.codegen.codegen_scope.cg_resolve_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-resolve-binding-function-cg-resolve-binding-state-name-mlc-codegen-codegen-scope-ml-1169968655) | `mlc/codegen/codegen_scope.ml:510` | 27 | 26 | 11 | 17 | 3 | 1103.86 | 45.99 |
| [`mlc.codegen.codegen_scope.cg_resolve_binding_for_write`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-resolve-binding-for-write-function-cg-resolve-binding-for-write-state-name-mlc-codegen-codegen-scope-ml-346787647) | `mlc/codegen/codegen_scope.ml:546` | 22 | 18 | 10 | 14 | 3 | 630.55 | 49.77 |
| [`mlc.codegen.codegen_scope.cg_scope_depth`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-scope-depth-function-cg-scope-depth-state-mlc-codegen-codegen-scope-ml-2035357288) | `mlc/codegen/codegen_scope.ml:447` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_scope.cg_scope_enter`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-scope-enter-function-cg-scope-enter-state-mlc-codegen-codegen-scope-ml-208897180) | `mlc/codegen/codegen_scope.ml:453` | 19 | 13 | 5 | 4 | 1 | 794.37 | 51.13 |
| [`mlc.codegen.codegen_scope.cg_scope_leave`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-scope-leave-function-cg-scope-leave-state-emit-cleanup-mlc-codegen-codegen-scope-ml-265549576) | `mlc/codegen/codegen_scope.ml:476` | 21 | 18 | 12 | 12 | 2 | 1012.85 | 48.5 |
| [`mlc.codegen.codegen_scope.cg_scope_setup`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-scope-setup-function-cg-scope-setup-state-mlc-codegen-codegen-scope-ml-985598392) | `mlc/codegen/codegen_scope.ml:424` | 20 | 18 | 1 | 0 | 0 | 791.84 | 51.19 |
| [`mlc.codegen.codegen_scope.cg_set_const_binding_value`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-cg-set-const-binding-value-function-cg-set-const-binding-value-state-name-pyv-mlc-codegen-codegen-scope-ml-2050073468) | `mlc/codegen/codegen_scope.ml:711` | 64 | 55 | 25 | 72 | 6 | 2914.41 | 32.98 |
| [`mlc.codegen.codegen_scope.declare_callable_binding_root`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-callable-binding-root-function-declare-callable-binding-root-state-name-decl-node-mlc-codegen-codegen-scope-ml-641440390) | `mlc/codegen/codegen_scope.ml:1091` | 41 | 47 | 18 | 17 | 1 | 3152.19 | 37.9 |
| [`mlc.codegen.codegen_scope.declare_const_binding_root_deferred`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-const-binding-root-deferred-function-declare-const-binding-root-deferred-state-name-decl-node-const-expr-mlc-codegen-codegen-scope-ml-1213810991) | `mlc/codegen/codegen_scope.ml:1143` | 63 | 40 | 16 | 15 | 1 | 2577.57 | 34.71 |
| [`mlc.codegen.codegen_scope.declare_fresh_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-fresh-binding-function-declare-fresh-binding-state-name-decl-node-kind-mlc-codegen-codegen-scope-ml-1423674534) | `mlc/codegen/codegen_scope.ml:1299` | 24 | 19 | 8 | 7 | 1 | 956.66 | 47.94 |
| [`mlc.codegen.codegen_scope.declare_function_global`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-function-global-function-declare-function-global-state-local-name-qualified-name-decl-node-void-mlc-codegen-codegen-scope-ml-796022417) | `mlc/codegen/codegen_scope.ml:1851` | 30 | 27 | 16 | 16 | 2 | 1669.52 | 43.06 |
| [`mlc.codegen.codegen_scope.declare_global_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-global-binding-function-declare-global-binding-state-name-decl-node-is-const-const-expr-mlc-codegen-codegen-scope-ml-353176841) | `mlc/codegen/codegen_scope.ml:986` | 4 | 2 | 1 | 0 | 0 | 158.46 | 71.33 |
| [`mlc.codegen.codegen_scope.declare_global_binding_root`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-global-binding-root-function-declare-global-binding-root-state-name-decl-node-is-const-const-expr-mlc-codegen-codegen-scope-ml-924585051) | `mlc/codegen/codegen_scope.ml:997` | 82 | 54 | 23 | 23 | 2 | 3674.67 | 30.19 |
| [`mlc.codegen.codegen_scope.declare_local_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-declare-local-binding-function-declare-local-binding-state-name-decl-node-is-const-const-expr-mlc-codegen-codegen-scope-ml-431201897) | `mlc/codegen/codegen_scope.ml:1289` | 4 | 2 | 1 | 0 | 0 | 158.46 | 71.33 |
| [`mlc.codegen.codegen_scope.emit_cleanup_bindings`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-cleanup-bindings-function-emit-cleanup-bindings-state-bindings-mlc-codegen-codegen-scope-ml-1409007752) | `mlc/codegen/codegen_scope.ml:1423` | 21 | 21 | 10 | 17 | 3 | 998.96 | 48.81 |
| [`mlc.codegen.codegen_scope.emit_cleanup_to_depth`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-cleanup-to-depth-function-emit-cleanup-to-depth-state-target-depth-mlc-codegen-codegen-scope-ml-649807815) | `mlc/codegen/codegen_scope.ml:1448` | 17 | 15 | 9 | 11 | 3 | 589.37 | 52.55 |
| [`mlc.codegen.codegen_scope.emit_load_var_scoped`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-load-var-scoped-function-emit-load-var-scoped-state-name-mlc-codegen-codegen-scope-ml-2048837639) | `mlc/codegen/codegen_scope.ml:1517` | 120 | 105 | 48 | 73 | 3 | 7591.28 | 21.02 |
| [`mlc.codegen.codegen_scope.emit_store_existing_global`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-store-existing-global-function-emit-store-existing-global-state-binding-mlc-codegen-codegen-scope-ml-2015630335) | `mlc/codegen/codegen_scope.ml:1788` | 18 | 13 | 6 | 5 | 1 | 702.96 | 51.88 |
| [`mlc.codegen.codegen_scope.emit_store_var_scoped`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-emit-store-var-scoped-function-emit-store-var-scoped-state-name-node-mlc-codegen-codegen-scope-ml-1932595927) | `mlc/codegen/codegen_scope.ml:1652` | 119 | 103 | 43 | 64 | 3 | 7565.11 | 21.78 |
| [`mlc.codegen.codegen_scope.ensure_binding_for_write`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-ensure-binding-for-write-function-ensure-binding-for-write-state-name-decl-node-mlc-codegen-codegen-scope-ml-150283678) | `mlc/codegen/codegen_scope.ml:1382` | 33 | 27 | 13 | 16 | 3 | 1373.9 | 43.15 |
| [`mlc.codegen.codegen_scope.frame_count`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-frame-count-inline-function-frame-count-frame-mlc-codegen-codegen-scope-ml-2061155255) | `mlc/codegen/codegen_scope.ml:146` | 5 | 5 | 3 | 2 | 1 | 178.41 | 68.58 |
| [`mlc.codegen.codegen_scope.frame_finish`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-frame-finish-inline-function-frame-finish-frame-mlc-codegen-codegen-scope-ml-98807871) | `mlc/codegen/codegen_scope.ml:184` | 5 | 5 | 3 | 2 | 1 | 169.92 | 68.73 |
| [`mlc.codegen.codegen_scope.frame_get`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-frame-get-inline-function-frame-get-frame-idx-mlc-codegen-codegen-scope-ml-734111256) | `mlc/codegen/codegen_scope.ml:155` | 5 | 5 | 6 | 5 | 1 | 317.29 | 66.43 |
| [`mlc.codegen.codegen_scope.frame_push`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-frame-push-inline-function-frame-push-frame-value-mlc-codegen-codegen-scope-ml-338635704) | `mlc/codegen/codegen_scope.ml:174` | 7 | 6 | 3 | 3 | 2 | 296.13 | 63.86 |
| [`mlc.codegen.codegen_scope.frame_set`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-frame-set-inline-function-frame-set-frame-idx-value-mlc-codegen-codegen-scope-ml-982770623) | `mlc/codegen/codegen_scope.ml:165` | 5 | 5 | 6 | 5 | 1 | 335.2 | 66.26 |
| [`mlc.codegen.codegen_scope.is_ident`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-is-ident-function-is-ident-s-mlc-codegen-codegen-scope-ml-624417624) | `mlc/codegen/codegen_scope.ml:858` | 13 | 14 | 6 | 6 | 2 | 733.98 | 54.83 |
| [`mlc.codegen.codegen_scope.materialize_global_binding_root`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-materialize-global-binding-root-function-materialize-global-binding-root-state-name-mlc-codegen-codegen-scope-ml-124725415) | `mlc/codegen/codegen_scope.ml:1219` | 57 | 52 | 25 | 28 | 3 | 2977.38 | 34.01 |
| [`mlc.codegen.codegen_scope.new_label_id`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-new-label-id-function-new-label-id-state-mlc-codegen-codegen-scope-ml-673792072) | `mlc/codegen/codegen_scope.ml:417` | 4 | 2 | 1 | 0 | 0 | 71.7 | 73.74 |
| [`mlc.codegen.codegen_scope.pop_scope`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-pop-scope-function-pop-scope-state-emit-cleanup-mlc-codegen-codegen-scope-ml-756384492) | `mlc/codegen/codegen_scope.ml:933` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_scope.push_scope`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-push-scope-function-push-scope-state-mlc-codegen-codegen-scope-ml-533749804) | `mlc/codegen/codegen_scope.ml:926` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_scope.register_decl_site_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-register-decl-site-binding-function-register-decl-site-binding-state-node-name-binding-mlc-codegen-codegen-scope-ml-1681346154) | `mlc/codegen/codegen_scope.ml:1369` | 8 | 5 | 2 | 1 | 1 | 283.28 | 62.86 |
| [`mlc.codegen.codegen_scope.resolve_binding`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-resolve-binding-function-resolve-binding-state-name-mlc-codegen-codegen-scope-ml-808967299) | `mlc/codegen/codegen_scope.ml:952` | 3 | 1 | 1 | 0 | 0 | 65.73 | 76.73 |
| [`mlc.codegen.codegen_scope.resolve_binding_for_write`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-resolve-binding-for-write-function-resolve-binding-for-write-state-name-mlc-codegen-codegen-scope-ml-1783653563) | `mlc/codegen/codegen_scope.ml:959` | 3 | 1 | 1 | 0 | 0 | 65.73 | 76.73 |
| [`mlc.codegen.codegen_scope.scope_depth`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-scope-depth-function-scope-depth-state-mlc-codegen-codegen-scope-ml-1470761636) | `mlc/codegen/codegen_scope.ml:830` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_scope.scope_global_slots`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-scope-global-slots-function-scope-global-slots-state-mlc-codegen-codegen-scope-ml-2126650844) | `mlc/codegen/codegen_scope.ml:836` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_scope.scope_setup`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-scope-setup-function-scope-setup-state-mlc-codegen-codegen-scope-ml-788759876) | `mlc/codegen/codegen_scope.ml:824` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_scope.search`](File-mlc-codegen-codegen-scope-ml-1124416197.md#function-function-mlc-codegen-codegen-scope-search-function-search-obj-depth-mlc-codegen-codegen-scope-ml-1738047943) | `mlc/codegen/codegen_scope.ml:885` | 32 | 37 | 27 | 38 | 3 | 1692.42 | 40.93 |
| [`mlc.codegen.codegen_stmt._all_function_entries`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-all-function-entries-function-all-function-entries-state-mlc-codegen-codegen-stmt-ml-142948514) | `mlc/codegen/codegen_stmt.ml:9990` | 31 | 27 | 7 | 8 | 2 | 1076.4 | 45.3 |
| [`mlc.codegen.codegen_stmt._analysis_builtin_has`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-builtin-has-function-analysis-builtin-has-name-mlc-codegen-codegen-stmt-ml-1384222596) | `mlc/codegen/codegen_stmt.ml:6744` | 26 | 46 | 32 | 31 | 1 | 1452.14 | 42.69 |
| [`mlc.codegen.codegen_stmt._analysis_call_args`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-call-args-function-analysis-call-args-ex-mlc-codegen-codegen-stmt-ml-1530729698) | `mlc/codegen/codegen_stmt.ml:6726` | 6 | 6 | 3 | 2 | 1 | 188.87 | 66.68 |
| [`mlc.codegen.codegen_stmt._analysis_call_callee`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-call-callee-function-analysis-call-callee-ex-mlc-codegen-codegen-stmt-ml-220972052) | `mlc/codegen/codegen_stmt.ml:6715` | 8 | 9 | 4 | 3 | 1 | 272.03 | 62.71 |
| [`mlc.codegen.codegen_stmt._analysis_for_end_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-for-end-expr-function-analysis-for-end-expr-st-mlc-codegen-codegen-stmt-ml-1858145608) | `mlc/codegen/codegen_stmt.ml:6735` | 6 | 6 | 3 | 2 | 1 | 177.2 | 66.88 |
| [`mlc.codegen.codegen_stmt._analysis_is_type_query_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-is-type-query-name-function-analysis-is-type-query-name-name-mlc-codegen-codegen-stmt-ml-277170088) | `mlc/codegen/codegen_stmt.ml:6785` | 4 | 2 | 1 | 0 | 0 | 79.95 | 73.41 |
| [`mlc.codegen.codegen_stmt._analysis_known_callable_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-known-callable-name-function-analysis-known-callable-name-state-name-mlc-codegen-codegen-stmt-ml-1512095307) | `mlc/codegen/codegen_stmt.ml:6773` | 9 | 12 | 6 | 5 | 1 | 432.66 | 59.92 |
| [`mlc.codegen.codegen_stmt._analysis_mark_current_binding_boxed`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-mark-current-binding-boxed-function-analysis-mark-current-binding-boxed-state-name-mlc-codegen-codegen-stmt-ml-771418507) | `mlc/codegen/codegen_stmt.ml:6671` | 30 | 29 | 12 | 14 | 3 | 1306.36 | 44.35 |
| [`mlc.codegen.codegen_stmt._analysis_member_target`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-member-target-function-analysis-member-target-ex-mlc-codegen-codegen-stmt-ml-729559442) | `mlc/codegen/codegen_stmt.ml:6704` | 8 | 9 | 4 | 3 | 1 | 272.03 | 62.71 |
| [`mlc.codegen.codegen_stmt._analysis_prepare_function`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-prepare-function-function-analysis-prepare-function-state-fn-node-mlc-codegen-codegen-stmt-ml-1115148319) | `mlc/codegen/codegen_stmt.ml:7177` | 119 | 105 | 40 | 52 | 4 | 5912.3 | 22.93 |
| [`mlc.codegen.codegen_stmt._analysis_register_fresh_local_decl`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-register-fresh-local-decl-function-analysis-register-fresh-local-decl-state-decl-node-name-mlc-codegen-codegen-stmt-ml-1142350532) | `mlc/codegen/codegen_stmt.ml:6657` | 11 | 9 | 3 | 2 | 1 | 413.43 | 58.56 |
| [`mlc.codegen.codegen_stmt._analysis_register_local_decl`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-register-local-decl-function-analysis-register-local-decl-state-decl-node-name-mlc-codegen-codegen-stmt-ml-1545783478) | `mlc/codegen/codegen_stmt.ml:6626` | 28 | 24 | 12 | 14 | 2 | 1305.97 | 45 |
| [`mlc.codegen.codegen_stmt._analysis_scan_block`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-scan-block-function-analysis-scan-block-state-stmts-mlc-codegen-codegen-stmt-ml-1334106925) | `mlc/codegen/codegen_stmt.ml:7165` | 9 | 8 | 6 | 6 | 2 | 341.84 | 60.64 |
| [`mlc.codegen.codegen_stmt._analysis_scan_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-scan-expr-function-analysis-scan-expr-state-ex-allow-func-ident-mlc-codegen-codegen-stmt-ml-774877392) | `mlc/codegen/codegen_stmt.ml:6792` | 153 | 140 | 72 | 159 | 5 | 8281.49 | 15.22 |
| [`mlc.codegen.codegen_stmt._analysis_scan_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analysis-scan-stmt-function-analysis-scan-stmt-state-st-mlc-codegen-codegen-stmt-ml-899640815) | `mlc/codegen/codegen_stmt.ml:6973` | 169 | 140 | 62 | 117 | 7 | 9886.81 | 15.09 |
| [`mlc.codegen.codegen_stmt._analyze_inline_only_functions`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analyze-inline-only-functions-function-analyze-inline-only-functions-state-program-mlc-codegen-codegen-stmt-ml-2137680516) | `mlc/codegen/codegen_stmt.ml:5650` | 54 | 55 | 34 | 73 | 5 | 3409.04 | 32.9 |
| [`mlc.codegen.codegen_stmt._arr_add_unique`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-arr-add-unique-inline-function-arr-add-unique-arr-value-mlc-codegen-codegen-stmt-ml-1668383150) | `mlc/codegen/codegen_stmt.ml:6270` | 5 | 5 | 3 | 2 | 1 | 181.52 | 68.53 |
| [`mlc.codegen.codegen_stmt._arr_has`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-arr-has-inline-function-arr-has-arr-value-mlc-codegen-codegen-stmt-ml-359581178) | `mlc/codegen/codegen_stmt.ml:6260` | 7 | 6 | 5 | 5 | 2 | 274.79 | 63.81 |
| [`mlc.codegen.codegen_stmt._arr_remove_value`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-arr-remove-value-function-arr-remove-value-arr-value-mlc-codegen-codegen-stmt-ml-707931247) | `mlc/codegen/codegen_stmt.ml:6278` | 8 | 7 | 5 | 5 | 2 | 403.55 | 61.38 |
| [`mlc.codegen.codegen_stmt._arr_union`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-arr-union-function-arr-union-a-b-mlc-codegen-codegen-stmt-ml-655469364) | `mlc/codegen/codegen_stmt.ml:6289` | 14 | 8 | 7 | 8 | 2 | 466.31 | 55.37 |
| [`mlc.codegen.codegen_stmt._as_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-as-name-inline-function-as-name-v-mlc-codegen-codegen-stmt-ml-1710050946) | `mlc/codegen/codegen_stmt.ml:8284` | 3 | 1 | 1 | 0 | 0 | 41.21 | 78.15 |
| [`mlc.codegen.codegen_stmt._binding_global_label`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-binding-global-label-function-binding-global-label-state-qname-mlc-codegen-codegen-stmt-ml-1926922966) | `mlc/codegen/codegen_stmt.ml:9565` | 7 | 4 | 5 | 4 | 1 | 263.22 | 63.95 |
| [`mlc.codegen.codegen_stmt._breakctx_break_depth`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakctx-break-depth-inline-function-breakctx-break-depth-ctx-fallback-mlc-codegen-codegen-stmt-ml-978797753) | `mlc/codegen/codegen_stmt.ml:1213` | 4 | 3 | 4 | 3 | 1 | 199.04 | 70.23 |
| [`mlc.codegen.codegen_stmt._breakctx_break_label`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakctx-break-label-inline-function-breakctx-break-label-ctx-mlc-codegen-codegen-stmt-ml-1712422467) | `mlc/codegen/codegen_stmt.ml:1193` | 7 | 6 | 7 | 8 | 2 | 361.88 | 62.71 |
| [`mlc.codegen.codegen_stmt._breakctx_continue_depth`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakctx-continue-depth-inline-function-breakctx-continue-depth-ctx-fallback-mlc-codegen-codegen-stmt-ml-1088285325) | `mlc/codegen/codegen_stmt.ml:1220` | 4 | 3 | 4 | 3 | 1 | 199.04 | 70.23 |
| [`mlc.codegen.codegen_stmt._breakctx_continue_label`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakctx-continue-label-inline-function-breakctx-continue-label-ctx-mlc-codegen-codegen-stmt-ml-549202169) | `mlc/codegen/codegen_stmt.ml:1203` | 7 | 6 | 7 | 8 | 2 | 366.8 | 62.67 |
| [`mlc.codegen.codegen_stmt._breakctx_kind`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakctx-kind-inline-function-breakctx-kind-ctx-mlc-codegen-codegen-stmt-ml-404657153) | `mlc/codegen/codegen_stmt.ml:1186` | 4 | 3 | 4 | 3 | 1 | 187.3 | 70.42 |
| [`mlc.codegen.codegen_stmt._breakctx_make`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakctx-make-inline-function-breakctx-make-kind-break-label-continue-label-break-depth-continue-depth-mlc-codegen-codegen-stmt-ml-1478139546) | `mlc/codegen/codegen_stmt.ml:1180` | 3 | 1 | 1 | 0 | 0 | 109.39 | 75.18 |
| [`mlc.codegen.codegen_stmt._breakstack_pop`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-breakstack-pop-function-breakstack-pop-state-mlc-codegen-codegen-stmt-ml-1353383254) | `mlc/codegen/codegen_stmt.ml:1227` | 13 | 10 | 5 | 4 | 1 | 431.81 | 56.58 |
| [`mlc.codegen.codegen_stmt._build_constexpr_env`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-build-constexpr-env-function-build-constexpr-env-state-ex-mlc-codegen-codegen-stmt-ml-636233413) | `mlc/codegen/codegen_stmt.ml:3928` | 13 | 8 | 6 | 8 | 3 | 564.12 | 55.63 |
| [`mlc.codegen.codegen_stmt._build_module_init_recs`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-build-module-init-recs-function-build-module-init-recs-state-program-mlc-codegen-codegen-stmt-ml-689602694) | `mlc/codegen/codegen_stmt.ml:10460` | 66 | 58 | 17 | 31 | 3 | 3224.41 | 33.46 |
| [`mlc.codegen.codegen_stmt._builtin_code_label_for_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-builtin-code-label-for-name-function-builtin-code-label-for-name-state-name-mlc-codegen-codegen-stmt-ml-1336912939) | `mlc/codegen/codegen_stmt.ml:10216` | 13 | 12 | 8 | 9 | 2 | 578.25 | 55.28 |
| [`mlc.codegen.codegen_stmt._builtin_specs`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-builtin-specs-function-builtin-specs-mlc-codegen-codegen-stmt-ml-930177065) | `mlc/codegen/codegen_stmt.ml:9805` | 55 | 1 | 1 | 0 | 0 | 3565.72 | 37.03 |
| [`mlc.codegen.codegen_stmt._check_expr_semantics`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-check-expr-semantics-function-check-expr-semantics-state-ex-fn-arities-mlc-codegen-codegen-stmt-ml-1495781577) | `mlc/codegen/codegen_stmt.ml:9256` | 79 | 60 | 38 | 78 | 5 | 4110.26 | 28.19 |
| [`mlc.codegen.codegen_stmt._check_program_semantics`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-check-program-semantics-function-check-program-semantics-state-program-mlc-codegen-codegen-stmt-ml-2131531284) | `mlc/codegen/codegen_stmt.ml:9554` | 8 | 6 | 4 | 3 | 1 | 301.19 | 62.41 |
| [`mlc.codegen.codegen_stmt._check_stmt_semantics`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-check-stmt-semantics-function-check-stmt-semantics-state-st-fn-arities-mlc-codegen-codegen-stmt-ml-1490398137) | `mlc/codegen/codegen_stmt.ml:9346` | 192 | 146 | 121 | 290 | 8 | 10871.22 | 5.66 |
| [`mlc.codegen.codegen_stmt._checked_field_value`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-checked-field-value-function-checked-field-value-value-contract-stmt-mlc-codegen-codegen-stmt-ml-832400634) | `mlc/codegen/codegen_stmt.ml:9585` | 5 | 4 | 3 | 2 | 1 | 325 | 66.76 |
| [`mlc.codegen.codegen_stmt._chunked_len`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-chunked-len-function-chunked-len-chunks-tail-mlc-codegen-codegen-stmt-ml-363434457) | `mlc/codegen/codegen_stmt.ml:219` | 11 | 8 | 5 | 7 | 3 | 390 | 58.47 |
| [`mlc.codegen.codegen_stmt._clear_program_function_state`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-clear-program-function-state-function-clear-program-function-state-state-mlc-codegen-codegen-stmt-ml-1190627538) | `mlc/codegen/codegen_stmt.ml:10144` | 11 | 10 | 3 | 2 | 1 | 426.06 | 58.47 |
| [`mlc.codegen.codegen_stmt._clone_function_node_for_emit`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-clone-function-node-for-emit-function-clone-function-node-for-emit-fn-node-mlc-codegen-codegen-stmt-ml-2006114718) | `mlc/codegen/codegen_stmt.ml:543` | 36 | 3 | 2 | 1 | 1 | 1656.35 | 43.24 |
| [`mlc.codegen.codegen_stmt._closure_analyze_function`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-analyze-function-function-closure-analyze-function-state-fn-node-mlc-codegen-codegen-stmt-ml-1085646639) | `mlc/codegen/codegen_stmt.ml:8073` | 4 | 2 | 1 | 0 | 0 | 97.67 | 72.8 |
| [`mlc.codegen.codegen_stmt._closure_analyze_function_rec`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-analyze-function-rec-function-closure-analyze-function-rec-state-fn-node-outer-scopes-mlc-codegen-codegen-stmt-ml-1774134302) | `mlc/codegen/codegen_stmt.ml:7950` | 107 | 101 | 38 | 102 | 5 | 5506.46 | 24.43 |
| [`mlc.codegen.codegen_stmt._closure_analyze_program`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-analyze-program-function-closure-analyze-program-state-program-mlc-codegen-codegen-stmt-ml-2024264772) | `mlc/codegen/codegen_stmt.ml:8080` | 43 | 33 | 20 | 44 | 5 | 1969 | 38.61 |
| [`mlc.codegen.codegen_stmt._closure_assign_env_layout`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-assign-env-layout-function-closure-assign-env-layout-state-nested-fns-mlc-codegen-codegen-stmt-ml-725571093) | `mlc/codegen/codegen_stmt.ml:8153` | 121 | 111 | 53 | 139 | 5 | 6231.41 | 20.87 |
| [`mlc.codegen.codegen_stmt._closure_collect_all_functions`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-all-functions-function-closure-collect-all-functions-state-nested-fns-mlc-codegen-codegen-stmt-ml-1065698329) | `mlc/codegen/codegen_stmt.ml:8126` | 24 | 14 | 13 | 21 | 4 | 1040.72 | 47.02 |
| [`mlc.codegen.codegen_stmt._closure_collect_locals_and_nested`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-locals-and-nested-function-closure-collect-locals-and-nested-fn-node-mlc-codegen-codegen-stmt-ml-731745426) | `mlc/codegen/codegen_stmt.ml:7512` | 16 | 16 | 9 | 13 | 3 | 845.1 | 52.03 |
| [`mlc.codegen.codegen_stmt._closure_collect_locals_walk`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-locals-walk-function-closure-collect-locals-walk-stmts-locals-set-globals-decl-nested-mlc-codegen-codegen-stmt-ml-1396563895) | `mlc/codegen/codegen_stmt.ml:7398` | 101 | 93 | 43 | 82 | 5 | 5095.6 | 24.54 |
| [`mlc.codegen.codegen_stmt._closure_collect_rbfw_walk`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-rbfw-walk-function-closure-collect-rbfw-walk-stmts-read-before-written-yet-mlc-codegen-codegen-stmt-ml-232031168) | `mlc/codegen/codegen_stmt.ml:7745` | 159 | 144 | 45 | 96 | 6 | 8925.43 | 18.26 |
| [`mlc.codegen.codegen_stmt._closure_collect_read_before_first_write`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-read-before-first-write-function-closure-collect-read-before-first-write-stmts-params-set-mlc-codegen-codegen-stmt-ml-1435465807) | `mlc/codegen/codegen_stmt.ml:7920` | 13 | 12 | 8 | 12 | 3 | 640.3 | 54.97 |
| [`mlc.codegen.codegen_stmt._closure_collect_uses`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-uses-function-closure-collect-uses-stmts-mlc-codegen-codegen-stmt-ml-421357684) | `mlc/codegen/codegen_stmt.ml:7533` | 110 | 91 | 38 | 82 | 6 | 5420.13 | 24.21 |
| [`mlc.codegen.codegen_stmt._closure_collect_writes`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-collect-writes-function-closure-collect-writes-fn-node-mlc-codegen-codegen-stmt-ml-241843266) | `mlc/codegen/codegen_stmt.ml:7658` | 61 | 52 | 28 | 54 | 5 | 2681.29 | 33.28 |
| [`mlc.codegen.codegen_stmt._closure_declare_capture_bindings`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-declare-capture-bindings-function-closure-declare-capture-bindings-state-fn-node-mlc-codegen-codegen-stmt-ml-1321346537) | `mlc/codegen/codegen_stmt.ml:8290` | 61 | 42 | 14 | 18 | 2 | 2357.61 | 35.56 |
| [`mlc.codegen.codegen_stmt._closure_expr_reads`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-expr-reads-function-closure-expr-reads-ex-used-mlc-codegen-codegen-stmt-ml-635722485) | `mlc/codegen/codegen_stmt.ml:7308` | 75 | 62 | 35 | 56 | 4 | 3400.94 | 29.66 |
| [`mlc.codegen.codegen_stmt._closure_owner_for`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-closure-owner-for-function-closure-owner-for-nf-depth-mlc-codegen-codegen-stmt-ml-721565674) | `mlc/codegen/codegen_stmt.ml:7936` | 11 | 12 | 6 | 6 | 2 | 347.11 | 58.69 |
| [`mlc.codegen.codegen_stmt._coerce_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-coerce-name-inline-function-coerce-name-v-mlc-codegen-codegen-stmt-ml-848807048) | `mlc/codegen/codegen_stmt.ml:155` | 13 | 14 | 8 | 9 | 2 | 447.08 | 56.07 |
| [`mlc.codegen.codegen_stmt._collect_constexpr_refs`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-constexpr-refs-function-collect-constexpr-refs-ex-vals-mlc-codegen-codegen-stmt-ml-1024720348) | `mlc/codegen/codegen_stmt.ml:3884` | 23 | 22 | 15 | 16 | 2 | 1414.03 | 46.22 |
| [`mlc.codegen.codegen_stmt._collect_decls`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-decls-function-collect-decls-program-mlc-codegen-codegen-stmt-ml-1547961433) | `mlc/codegen/codegen_stmt.ml:5767` | 12 | 10 | 8 | 9 | 2 | 569.45 | 56.09 |
| [`mlc.codegen.codegen_stmt._collect_defer_sites`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-defer-sites-function-collect-defer-sites-state-fn-node-mlc-codegen-codegen-stmt-ml-1872785591) | `mlc/codegen/codegen_stmt.ml:1020` | 5 | 3 | 1 | 0 | 0 | 236.84 | 67.99 |
| [`mlc.codegen.codegen_stmt._collect_defer_walk`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-defer-walk-function-collect-defer-walk-state-stmts-in-loop-builder-count-mlc-codegen-codegen-stmt-ml-1036809617) | `mlc/codegen/codegen_stmt.ml:929` | 88 | 73 | 26 | 52 | 5 | 4624.95 | 28.42 |
| [`mlc.codegen.codegen_stmt._collect_function_flow_inputs`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-function-flow-inputs-function-collect-function-flow-inputs-fn-node-analysis-scratch-extended-false-mlc-codegen-codegen-stmt-ml-1379747802) | `mlc/codegen/codegen_stmt.ml:4134` | 156 | 137 | 66 | 121 | 4 | 9327.19 | 15.49 |
| [`mlc.codegen.codegen_stmt._collect_mutable_user_functions`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-mutable-user-functions-function-collect-mutable-user-functions-state-program-mlc-codegen-codegen-stmt-ml-117097116) | `mlc/codegen/codegen_stmt.ml:5851` | 55 | 51 | 25 | 58 | 5 | 3321.89 | 34.02 |
| [`mlc.codegen.codegen_stmt._collect_program_decls`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-collect-program-decls-function-collect-program-decls-state-stmts-prefix-current-file-file-prefixes-file-seen-nonpackage-next-sid-next-eid-in-ns-mlc-codegen-codegen-stmt-ml-124981865) | `mlc/codegen/codegen_stmt.ml:8803` | 371 | 327 | 147 | 476 | 8 | 23135.23 | 0 |
| [`mlc.codegen.codegen_stmt._copy_fn_array_field`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-copy-fn-array-field-function-copy-fn-array-field-v-mlc-codegen-codegen-stmt-ml-354764291) | `mlc/codegen/codegen_stmt.ml:528` | 4 | 3 | 2 | 1 | 1 | 83.76 | 73.13 |
| [`mlc.codegen.codegen_stmt._copy_fn_map_or_array_field`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-copy-fn-map-or-array-field-function-copy-fn-map-or-array-field-v-mlc-codegen-codegen-stmt-ml-192376733) | `mlc/codegen/codegen_stmt.ml:535` | 5 | 5 | 3 | 2 | 1 | 148 | 69.15 |
| [`mlc.codegen.codegen_stmt._decl_st_file`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-decl-st-file-inline-function-decl-st-file-st-mlc-codegen-codegen-stmt-ml-1558153623) | `mlc/codegen/codegen_stmt.ml:3814` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.codegen.codegen_stmt._declare_object_top_level_global_bindings`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-declare-object-top-level-global-bindings-function-declare-object-top-level-global-bindings-state-program-mlc-codegen-codegen-stmt-ml-368111222) | `mlc/codegen/codegen_stmt.ml:9728` | 20 | 19 | 13 | 18 | 3 | 1014.68 | 48.82 |
| [`mlc.codegen.codegen_stmt._declare_top_level_global_bindings`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-declare-top-level-global-bindings-function-declare-top-level-global-bindings-state-program-mlc-codegen-codegen-stmt-ml-1166872260) | `mlc/codegen/codegen_stmt.ml:9699` | 20 | 22 | 13 | 19 | 3 | 1110.02 | 48.55 |
| [`mlc.codegen.codegen_stmt._defer_capture_node`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-defer-capture-node-function-defer-capture-node-stmt-off-mlc-codegen-codegen-stmt-ml-1024801718) | `mlc/codegen/codegen_stmt.ml:1079` | 3 | 1 | 1 | 0 | 0 | 92 | 75.71 |
| [`mlc.codegen.codegen_stmt._defer_replay_call`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-defer-replay-call-function-defer-replay-call-stmt-mlc-codegen-codegen-stmt-ml-9829135) | `mlc/codegen/codegen_stmt.ml:1085` | 17 | 11 | 5 | 5 | 2 | 975.66 | 51.56 |
| [`mlc.codegen.codegen_stmt._defer_static_callee`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-defer-static-callee-function-defer-static-callee-state-callee-mlc-codegen-codegen-stmt-ml-538336832) | `mlc/codegen/codegen_stmt.ml:1028` | 13 | 14 | 7 | 7 | 2 | 645.97 | 55.08 |
| [`mlc.codegen.codegen_stmt._diag_stmt_loc`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-diag-stmt-loc-function-diag-stmt-loc-st-mlc-codegen-codegen-stmt-ml-705800340) | `mlc/codegen/codegen_stmt.ml:322` | 8 | 9 | 5 | 4 | 1 | 347.11 | 61.84 |
| [`mlc.codegen.codegen_stmt._dotted_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-dotted-name-inline-function-dotted-name-parts-mlc-codegen-codegen-stmt-ml-1631006126) | `mlc/codegen/codegen_stmt.ml:3820` | 5 | 5 | 4 | 3 | 1 | 222.91 | 67.77 |
| [`mlc.codegen.codegen_stmt._dotted_name_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-dotted-name-expr-function-dotted-name-expr-ex-mlc-codegen-codegen-stmt-ml-803823796) | `mlc/codegen/codegen_stmt.ml:1466` | 14 | 13 | 6 | 7 | 2 | 461.22 | 55.54 |
| [`mlc.codegen.codegen_stmt._emit_condition_false_jump`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-condition-false-jump-function-emit-condition-false-jump-state-cond-expr-false-label-mlc-codegen-codegen-stmt-ml-1903303146) | `mlc/codegen/codegen_stmt.ml:857` | 11 | 8 | 2 | 1 | 1 | 558.35 | 57.78 |
| [`mlc.codegen.codegen_stmt._emit_condition_nonvoid_guard`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-condition-nonvoid-guard-function-emit-condition-nonvoid-guard-state-cond-expr-ok-label-false-label-mlc-codegen-codegen-stmt-ml-97600581) | `mlc/codegen/codegen_stmt.ml:841` | 12 | 11 | 2 | 1 | 1 | 797.68 | 55.87 |
| [`mlc.codegen.codegen_stmt._emit_control_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-control-stmt-function-emit-control-stmt-state-stmt-k-mlc-codegen-codegen-stmt-ml-1195429889) | `mlc/codegen/codegen_stmt.ml:3708` | 78 | 69 | 29 | 57 | 4 | 4448.57 | 29.28 |
| [`mlc.codegen.codegen_stmt._emit_defer_cleanup`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-defer-cleanup-function-emit-defer-cleanup-state-sites-ret-off-mlc-codegen-codegen-stmt-ml-2042407121) | `mlc/codegen/codegen_stmt.ml:1105` | 42 | 39 | 5 | 5 | 2 | 2881.35 | 39.69 |
| [`mlc.codegen.codegen_stmt._emit_defer_registration`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-defer-registration-function-emit-defer-registration-state-stmt-mlc-codegen-codegen-stmt-ml-1625606816) | `mlc/codegen/codegen_stmt.ml:1044` | 32 | 25 | 8 | 8 | 2 | 1725.84 | 43.43 |
| [`mlc.codegen.codegen_stmt._emit_execution_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-execution-stmt-function-emit-execution-stmt-state-stmt-k-mlc-codegen-codegen-stmt-ml-1336324873) | `mlc/codegen/codegen_stmt.ml:2998` | 266 | 254 | 15 | 21 | 3 | 24091.86 | 14.4 |
| [`mlc.codegen.codegen_stmt._emit_for_loop_version`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-for-loop-version-function-emit-for-loop-version-state-stmt-qv-loop-index-binding-targets-top-cont-finish-end-name-step-name-const-bounds-const-end-const-step-mlc-codegen-codegen-stmt-ml-1615901449) | `mlc/codegen/codegen_stmt.ml:3301` | 40 | 31 | 6 | 6 | 2 | 2492.28 | 40.46 |
| [`mlc.codegen.codegen_stmt._emit_for_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-for-stmt-function-emit-for-stmt-state-stmt-mlc-codegen-codegen-stmt-ml-424464908) | `mlc/codegen/codegen_stmt.ml:3346` | 318 | 303 | 25 | 46 | 3 | 29216.36 | 10.78 |
| [`mlc.codegen.codegen_stmt._emit_program_functions_all`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-program-functions-all-function-emit-program-functions-all-state-mlc-codegen-codegen-stmt-ml-117873376) | `mlc/codegen/codegen_stmt.ml:10094` | 37 | 31 | 5 | 7 | 2 | 1145.4 | 43.7 |
| [`mlc.codegen.codegen_stmt._emit_program_module_inits_all`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-program-module-inits-all-function-emit-program-module-inits-all-state-module-init-recs-mlc-codegen-codegen-stmt-ml-863515727) | `mlc/codegen/codegen_stmt.ml:10080` | 11 | 6 | 5 | 7 | 3 | 405.21 | 58.35 |
| [`mlc.codegen.codegen_stmt._emit_program_via_objects`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-program-via-objects-function-emit-program-via-objects-state-program-mlc-codegen-codegen-stmt-ml-981202462) | `mlc/codegen/codegen_stmt.ml:10159` | 23 | 24 | 5 | 4 | 1 | 909.58 | 48.9 |
| [`mlc.codegen.codegen_stmt._emit_static_callable_objects`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-static-callable-objects-function-emit-static-callable-objects-state-mlc-codegen-codegen-stmt-ml-1628342340) | `mlc/codegen/codegen_stmt.ml:10256` | 192 | 184 | 66 | 165 | 5 | 13779.28 | 12.33 |
| [`mlc.codegen.codegen_stmt._emit_static_global_slot_initializers_from_globals`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-static-global-slot-initializers-from-globals-function-emit-static-global-slot-initializers-from-globals-state-mlc-codegen-codegen-stmt-ml-1041849202) | `mlc/codegen/codegen_stmt.ml:10232` | 21 | 23 | 11 | 16 | 2 | 1100.18 | 48.38 |
| [`mlc.codegen.codegen_stmt._emit_stmt_list`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-stmt-list-function-emit-stmt-list-state-stmt-seq-emit-mlc-codegen-codegen-stmt-ml-909361712) | `mlc/codegen/codegen_stmt.ml:642` | 49 | 44 | 26 | 52 | 5 | 2926.12 | 35.36 |
| [`mlc.codegen.codegen_stmt._emit_storage_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-storage-stmt-function-emit-storage-stmt-state-stmt-k-mlc-codegen-codegen-stmt-ml-2055789413) | `mlc/codegen/codegen_stmt.ml:2494` | 444 | 390 | 108 | 241 | 7 | 39599.83 | 0 |
| [`mlc.codegen.codegen_stmt._emit_struct_field_index_dispatch_local`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-struct-field-index-dispatch-local-function-emit-struct-field-index-dispatch-local-state-field-struct-id-reg-out-reg-ok-label-fail-label-tag-mlc-codegen-codegen-stmt-ml-361373593) | `mlc/codegen/codegen_stmt.ml:1497` | 61 | 52 | 20 | 38 | 4 | 3195.7 | 33.83 |
| [`mlc.codegen.codegen_stmt._emit_switch_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-switch-stmt-function-emit-switch-stmt-state-stmt-mlc-codegen-codegen-stmt-ml-1805871756) | `mlc/codegen/codegen_stmt.ml:1243` | 200 | 173 | 52 | 129 | 7 | 14579.31 | 13.66 |
| [`mlc.codegen.codegen_stmt._emit_typed_array_store_check`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-typed-array-store-check-function-emit-typed-array-store-check-state-bad-lid-mlc-codegen-codegen-stmt-ml-1935209654) | `mlc/codegen/codegen_stmt.ml:5351` | 11 | 9 | 1 | 0 | 0 | 634.14 | 57.53 |
| [`mlc.codegen.codegen_stmt._ensure_global_binding_label`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-ensure-global-binding-label-function-ensure-global-binding-label-state-qname-decl-node-mlc-codegen-codegen-stmt-ml-1483960385) | `mlc/codegen/codegen_stmt.ml:9575` | 7 | 6 | 2 | 1 | 1 | 258.65 | 64.4 |
| [`mlc.codegen.codegen_stmt._eval_constexpr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-eval-constexpr-function-eval-constexpr-state-ex-env-mlc-codegen-codegen-stmt-ml-1797563284) | `mlc/codegen/codegen_stmt.ml:3944` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.codegen.codegen_stmt._expr_references_builtin`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-expr-references-builtin-function-expr-references-builtin-builtin-name-ex-mlc-codegen-codegen-stmt-ml-683078059) | `mlc/codegen/codegen_stmt.ml:10531` | 49 | 50 | 33 | 52 | 4 | 2891.29 | 34.46 |
| [`mlc.codegen.codegen_stmt._expr_to_qualname`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-expr-to-qualname-function-expr-to-qualname-state-ex-mlc-codegen-codegen-stmt-ml-1076155755) | `mlc/codegen/codegen_stmt.ml:3841` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.codegen.codegen_stmt._expr_uses_this`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-expr-uses-this-function-expr-uses-this-ex-mlc-codegen-codegen-stmt-ml-81408054) | `mlc/codegen/codegen_stmt.ml:8406` | 72 | 76 | 47 | 87 | 4 | 3793.39 | 28.1 |
| [`mlc.codegen.codegen_stmt._fast_index_scan_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-fast-index-scan-expr-function-fast-index-scan-expr-ex-index-name-targets-mlc-codegen-codegen-stmt-ml-147632448) | `mlc/codegen/codegen_stmt.ml:5210` | 24 | 40 | 20 | 22 | 2 | 2457.28 | 43.46 |
| [`mlc.codegen.codegen_stmt._fast_index_scan_loop`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-fast-index-scan-loop-function-fast-index-scan-loop-loop-node-index-name-mlc-codegen-codegen-stmt-ml-886051400) | `mlc/codegen/codegen_stmt.ml:5237` | 46 | 56 | 25 | 47 | 4 | 3493.52 | 35.56 |
| [`mlc.codegen.codegen_stmt._fast_target_add`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-fast-target-add-function-fast-target-add-items-name-expr-mlc-codegen-codegen-stmt-ml-549244681) | `mlc/codegen/codegen_stmt.ml:5195` | 11 | 9 | 5 | 5 | 2 | 365.36 | 58.67 |
| [`mlc.codegen.codegen_stmt._flatten_member_chain`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-flatten-member-chain-function-flatten-member-chain-state-ex-mlc-codegen-codegen-stmt-ml-916530405) | `mlc/codegen/codegen_stmt.ml:3847` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_stmt._flatten_runtime`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-flatten-runtime-function-flatten-runtime-state-value-mlc-codegen-codegen-stmt-ml-1300938143) | `mlc/codegen/codegen_stmt.ml:6230` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.codegen.codegen_stmt._flatten_runtime_inner`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-flatten-runtime-inner-function-flatten-runtime-inner-state-stmts-prefix-current-file-mlc-codegen-codegen-stmt-ml-1587557733) | `mlc/codegen/codegen_stmt.ml:6116` | 100 | 83 | 41 | 96 | 7 | 4504.62 | 25.27 |
| [`mlc.codegen.codegen_stmt._float_loop_pair_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-float-loop-pair-get-function-float-loop-pair-get-items-name-mlc-codegen-codegen-stmt-ml-904932304) | `mlc/codegen/codegen_stmt.ml:1568` | 6 | 4 | 3 | 3 | 2 | 142.62 | 67.54 |
| [`mlc.codegen.codegen_stmt._float_loop_pair_set`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-float-loop-pair-set-function-float-loop-pair-set-items-name-value-mlc-codegen-codegen-stmt-ml-973849933) | `mlc/codegen/codegen_stmt.ml:1577` | 14 | 10 | 4 | 4 | 2 | 366.13 | 56.51 |
| [`mlc.codegen.codegen_stmt._fn_arity_map`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-fn-arity-map-function-fn-arity-map-state-mlc-codegen-codegen-stmt-ml-381953794) | `mlc/codegen/codegen_stmt.ml:9218` | 19 | 19 | 10 | 13 | 2 | 851.92 | 50.24 |
| [`mlc.codegen.codegen_stmt._fn_codegen_key`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-fn-codegen-key-inline-function-fn-codegen-key-fn-node-mlc-codegen-codegen-stmt-ml-448184147) | `mlc/codegen/codegen_stmt.ml:171` | 8 | 8 | 3 | 2 | 1 | 313.82 | 62.41 |
| [`mlc.codegen.codegen_stmt._fn_codegen_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-fn-codegen-name-inline-function-fn-codegen-name-state-fn-node-mlc-codegen-codegen-stmt-ml-176705580) | `mlc/codegen/codegen_stmt.ml:182` | 9 | 8 | 6 | 6 | 2 | 393.5 | 60.21 |
| [`mlc.codegen.codegen_stmt._for_end_proves_index_bounds`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-end-proves-index-bounds-function-for-end-proves-index-bounds-state-loop-node-target-name-exact-len-start-value-mlc-codegen-codegen-stmt-ml-643445787) | `mlc/codegen/codegen_stmt.ml:5288` | 15 | 19 | 12 | 11 | 1 | 1260.34 | 51.02 |
| [`mlc.codegen.codegen_stmt._for_index_hoist_plans`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-index-hoist-plans-function-for-index-hoist-plans-state-loop-node-index-binding-mlc-codegen-codegen-stmt-ml-877679523) | `mlc/codegen/codegen_stmt.ml:5307` | 33 | 45 | 24 | 32 | 3 | 2507.88 | 39.85 |
| [`mlc.codegen.codegen_stmt._for_state_names`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-state-names-function-for-state-names-st-mlc-codegen-codegen-stmt-ml-783394484) | `mlc/codegen/codegen_stmt.ml:4022` | 15 | 9 | 4 | 5 | 2 | 395 | 55.63 |
| [`mlc.codegen.codegen_stmt._for_unroll_body_ok`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-unroll-body-ok-function-for-unroll-body-ok-stmts-loop-var-mlc-codegen-codegen-stmt-ml-674583386) | `mlc/codegen/codegen_stmt.ml:798` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.codegen.codegen_stmt._for_unroll_body_ok_budget`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-unroll-body-ok-budget-function-for-unroll-body-ok-budget-stmts-loop-var-budget-mlc-codegen-codegen-stmt-ml-1024577895) | `mlc/codegen/codegen_stmt.ml:760` | 35 | 36 | 32 | 64 | 6 | 2139.72 | 38.69 |
| [`mlc.codegen.codegen_stmt._for_unroll_budget_take`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-unroll-budget-take-function-for-unroll-budget-take-budget-mlc-codegen-codegen-stmt-ml-168957252) | `mlc/codegen/codegen_stmt.ml:709` | 5 | 4 | 4 | 3 | 1 | 208.08 | 67.98 |
| [`mlc.codegen.codegen_stmt._for_unroll_expr_child_ok`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-unroll-expr-child-ok-function-for-unroll-expr-child-ok-child-budget-mlc-codegen-codegen-stmt-ml-1470564306) | `mlc/codegen/codegen_stmt.ml:717` | 12 | 9 | 7 | 12 | 4 | 482.15 | 56.73 |
| [`mlc.codegen.codegen_stmt._for_unroll_expr_ok`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-unroll-expr-ok-function-for-unroll-expr-ok-expr-budget-mlc-codegen-codegen-stmt-ml-1099314987) | `mlc/codegen/codegen_stmt.ml:732` | 23 | 37 | 20 | 20 | 2 | 1868 | 44.7 |
| [`mlc.codegen.codegen_stmt._for_unroll_values`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-for-unroll-values-function-for-unroll-values-state-s-mlc-codegen-codegen-stmt-ml-2038202727) | `mlc/codegen/codegen_stmt.ml:804` | 30 | 30 | 11 | 12 | 2 | 1027.18 | 45.21 |
| [`mlc.codegen.codegen_stmt._foreach_body`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-foreach-body-inline-function-foreach-body-st-mlc-codegen-codegen-stmt-ml-874591791) | `mlc/codegen/codegen_stmt.ml:618` | 8 | 4 | 5 | 5 | 2 | 240.81 | 62.95 |
| [`mlc.codegen.codegen_stmt._foreach_load_dword_eax`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-foreach-load-dword-eax-function-foreach-load-dword-eax-state-name-mlc-codegen-codegen-stmt-ml-1807123531) | `mlc/codegen/codegen_stmt.ml:1165` | 12 | 8 | 5 | 5 | 2 | 478.22 | 57.02 |
| [`mlc.codegen.codegen_stmt._foreach_state_names`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-foreach-state-names-function-foreach-state-names-st-mlc-codegen-codegen-stmt-ml-887966688) | `mlc/codegen/codegen_stmt.ml:3999` | 19 | 10 | 4 | 5 | 2 | 485.97 | 52.76 |
| [`mlc.codegen.codegen_stmt._foreach_store_dword_eax`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-foreach-store-dword-eax-function-foreach-store-dword-eax-state-name-mlc-codegen-codegen-stmt-ml-141710227) | `mlc/codegen/codegen_stmt.ml:1150` | 12 | 8 | 5 | 5 | 2 | 478.22 | 57.02 |
| [`mlc.codegen.codegen_stmt._foreach_var_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-foreach-var-name-function-foreach-var-name-st-mlc-codegen-codegen-stmt-ml-2036267774) | `mlc/codegen/codegen_stmt.ml:3993` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_stmt._forget_nested_function_by_codegen_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-forget-nested-function-by-codegen-name-function-forget-nested-function-by-codegen-name-state-code-name-mlc-codegen-codegen-stmt-ml-556689205) | `mlc/codegen/codegen_stmt.ml:582` | 14 | 12 | 6 | 7 | 2 | 457.87 | 55.56 |
| [`mlc.codegen.codegen_stmt._func_global_mapped_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-func-global-mapped-name-function-func-global-mapped-name-state-name-mlc-codegen-codegen-stmt-ml-1309857527) | `mlc/codegen/codegen_stmt.ml:6536` | 14 | 11 | 10 | 13 | 3 | 675.05 | 53.84 |
| [`mlc.codegen.codegen_stmt._group_program_by_file`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-group-program-by-file-function-group-program-by-file-program-mlc-codegen-codegen-stmt-ml-619418709) | `mlc/codegen/codegen_stmt.ml:6236` | 21 | 18 | 8 | 9 | 2 | 698.07 | 50.17 |
| [`mlc.codegen.codegen_stmt._has_dot_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-has-dot-name-inline-function-has-dot-name-name-mlc-codegen-codegen-stmt-ml-571851239) | `mlc/codegen/codegen_stmt.ml:8749` | 7 | 6 | 4 | 4 | 2 | 223.48 | 64.58 |
| [`mlc.codegen.codegen_stmt._has_reserved_segment`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-has-reserved-segment-function-has-reserved-segment-state-name-mlc-codegen-codegen-stmt-ml-1563784123) | `mlc/codegen/codegen_stmt.ml:5750` | 14 | 13 | 9 | 14 | 4 | 645.5 | 54.11 |
| [`mlc.codegen.codegen_stmt._heap_cfg_get_any`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-heap-cfg-get-any-function-heap-cfg-get-any-state-key-mlc-codegen-codegen-stmt-ml-1697445733) | `mlc/codegen/codegen_stmt.ml:233` | 15 | 12 | 12 | 13 | 2 | 703.28 | 52.8 |
| [`mlc.codegen.codegen_stmt._heap_cfg_get_bool`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-heap-cfg-get-bool-inline-function-heap-cfg-get-bool-state-key-defaultv-mlc-codegen-codegen-stmt-ml-358808291) | `mlc/codegen/codegen_stmt.ml:259` | 5 | 4 | 2 | 1 | 1 | 144.43 | 69.36 |
| [`mlc.codegen.codegen_stmt._heap_cfg_get_int`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-heap-cfg-get-int-inline-function-heap-cfg-get-int-state-key-defaultv-mlc-codegen-codegen-stmt-ml-524944701) | `mlc/codegen/codegen_stmt.ml:251` | 5 | 4 | 2 | 1 | 1 | 144.43 | 69.36 |
| [`mlc.codegen.codegen_stmt._id_label_pair_id`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-id-label-pair-id-function-id-label-pair-id-it-mlc-codegen-codegen-stmt-ml-708505754) | `mlc/codegen/codegen_stmt.ml:6553` | 9 | 5 | 6 | 5 | 1 | 301.85 | 61.01 |
| [`mlc.codegen.codegen_stmt._infer_known_int_names`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-infer-known-int-names-function-infer-known-int-names-state-fn-node-flow-inputs-analysis-scratch-mlc-codegen-codegen-stmt-ml-2121391122) | `mlc/codegen/codegen_stmt.ml:4301` | 61 | 56 | 29 | 63 | 5 | 3139.28 | 32.67 |
| [`mlc.codegen.codegen_stmt._infer_known_value_types`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-infer-known-value-types-function-infer-known-value-types-state-fn-node-flow-inputs-analysis-scratch-extended-false-mlc-codegen-codegen-stmt-ml-1682459093) | `mlc/codegen/codegen_stmt.ml:4820` | 180 | 191 | 107 | 186 | 5 | 14932.48 | 7.18 |
| [`mlc.codegen.codegen_stmt._inline_ref_resolve`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-inline-ref-resolve-function-inline-ref-resolve-state-ex-owner-inline-names-mlc-codegen-codegen-stmt-ml-326035508) | `mlc/codegen/codegen_stmt.ml:5502` | 32 | 34 | 16 | 30 | 4 | 1677.56 | 42.44 |
| [`mlc.codegen.codegen_stmt._inline_scan_expr_uses`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-inline-scan-expr-uses-function-inline-scan-expr-uses-state-ex-owner-inline-names-address-taken-mlc-codegen-codegen-stmt-ml-2070699308) | `mlc/codegen/codegen_stmt.ml:5537` | 49 | 55 | 25 | 34 | 3 | 3518.93 | 34.94 |
| [`mlc.codegen.codegen_stmt._inline_scan_stmt_uses`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-inline-scan-stmt-uses-function-inline-scan-stmt-uses-state-stmts-owner-inline-names-address-taken-mlc-codegen-codegen-stmt-ml-1795646560) | `mlc/codegen/codegen_stmt.ml:5590` | 56 | 44 | 20 | 53 | 7 | 3775.94 | 34.13 |
| [`mlc.codegen.codegen_stmt._intflow_const_int`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-intflow-const-int-function-intflow-const-int-state-ex-mlc-codegen-codegen-stmt-ml-403860833) | `mlc/codegen/codegen_stmt.ml:4084` | 8 | 6 | 5 | 4 | 1 | 363.11 | 61.7 |
| [`mlc.codegen.codegen_stmt._intflow_expr_is_int`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-intflow-expr-is-int-function-intflow-expr-is-int-state-ex-known-mlc-codegen-codegen-stmt-ml-392181256) | `mlc/codegen/codegen_stmt.ml:4095` | 35 | 30 | 19 | 23 | 2 | 2258.45 | 40.28 |
| [`mlc.codegen.codegen_stmt._intflow_map_add`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-intflow-map-add-function-intflow-map-add-items-name-value-mlc-codegen-codegen-stmt-ml-623942249) | `mlc/codegen/codegen_stmt.ml:4050` | 17 | 15 | 10 | 15 | 4 | 744.47 | 51.71 |
| [`mlc.codegen.codegen_stmt._intflow_map_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-intflow-map-get-function-intflow-map-get-items-name-mlc-codegen-codegen-stmt-ml-1348486260) | `mlc/codegen/codegen_stmt.ml:4070` | 11 | 9 | 8 | 10 | 3 | 475.6 | 57.46 |
| [`mlc.codegen.codegen_stmt._is_constexpr_binary`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-is-constexpr-binary-function-is-constexpr-binary-op-mlc-codegen-codegen-stmt-ml-472368092) | `mlc/codegen/codegen_stmt.ml:3859` | 3 | 1 | 1 | 0 | 0 | 399.01 | 71.25 |
| [`mlc.codegen.codegen_stmt._is_constexpr_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-is-constexpr-expr-function-is-constexpr-expr-state-ex-mlc-codegen-codegen-stmt-ml-1671617385) | `mlc/codegen/codegen_stmt.ml:3865` | 16 | 18 | 11 | 12 | 2 | 817.88 | 51.86 |
| [`mlc.codegen.codegen_stmt._is_constexpr_unary`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-is-constexpr-unary-function-is-constexpr-unary-op-mlc-codegen-codegen-stmt-ml-114885716) | `mlc/codegen/codegen_stmt.ml:3853` | 3 | 1 | 1 | 0 | 0 | 68.11 | 76.62 |
| [`mlc.codegen.codegen_stmt._is_foreach_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-is-foreach-stmt-function-is-foreach-stmt-st-mlc-codegen-codegen-stmt-ml-100590924) | `mlc/codegen/codegen_stmt.ml:3982` | 8 | 7 | 6 | 6 | 2 | 252.17 | 62.68 |
| [`mlc.codegen.codegen_stmt._is_node`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-is-node-inline-function-is-node-n-kind-mlc-codegen-codegen-stmt-ml-1691255182) | `mlc/codegen/codegen_stmt.ml:3800` | 5 | 5 | 4 | 3 | 1 | 253.32 | 67.38 |
| [`mlc.codegen.codegen_stmt._is_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-is-stmt-inline-function-is-stmt-st-mlc-codegen-codegen-stmt-ml-790898425) | `mlc/codegen/codegen_stmt.ml:3808` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.codegen.codegen_stmt._join_qname`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-join-qname-inline-function-join-qname-prefix-name-mlc-codegen-codegen-stmt-ml-1575961299) | `mlc/codegen/codegen_stmt.ml:145` | 7 | 5 | 4 | 3 | 1 | 236.84 | 64.4 |
| [`mlc.codegen.codegen_stmt._map_int_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-map-int-get-inline-function-map-int-get-arr-key-defaultv-mlc-codegen-codegen-stmt-ml-780366809) | `mlc/codegen/codegen_stmt.ml:6399` | 20 | 18 | 13 | 19 | 3 | 883.44 | 49.24 |
| [`mlc.codegen.codegen_stmt._map_int_items`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-map-int-items-function-map-int-items-arr-mlc-codegen-codegen-stmt-ml-1842411288) | `mlc/codegen/codegen_stmt.ml:6439` | 5 | 5 | 3 | 2 | 1 | 162.63 | 68.87 |
| [`mlc.codegen.codegen_stmt._map_int_set`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-map-int-set-function-map-int-set-arr-key-value-mlc-codegen-codegen-stmt-ml-40779000) | `mlc/codegen/codegen_stmt.ml:6422` | 14 | 11 | 7 | 9 | 3 | 574.88 | 54.73 |
| [`mlc.codegen.codegen_stmt._max_calls_default`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-max-calls-default-function-max-calls-default-state-value-owner-seen-mlc-codegen-codegen-stmt-ml-715038079) | `mlc/codegen/codegen_stmt.ml:12460` | 6 | 6 | 3 | 2 | 1 | 343.13 | 64.87 |
| [`mlc.codegen.codegen_stmt._max_calls_int`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-max-calls-int-inline-function-max-calls-int-a-b-mlc-codegen-codegen-stmt-ml-1266126363) | `mlc/codegen/codegen_stmt.ml:12453` | 4 | 3 | 2 | 1 | 1 | 77.71 | 73.36 |
| [`mlc.codegen.codegen_stmt._maybe_phase_gc`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-maybe-phase-gc-function-maybe-phase-gc-state-tag-min-bytes-mlc-codegen-codegen-stmt-ml-69525466) | `mlc/codegen/codegen_stmt.ml:599` | 14 | 12 | 5 | 4 | 1 | 375 | 56.3 |
| [`mlc.codegen.codegen_stmt._mem_probe`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-mem-probe-function-mem-probe-state-tag-mlc-codegen-codegen-stmt-ml-407291560) | `mlc/codegen/codegen_stmt.ml:208` | 8 | 9 | 4 | 3 | 1 | 466.76 | 61.07 |
| [`mlc.codegen.codegen_stmt._member_chain_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-member-chain-name-function-member-chain-name-ex-mlc-codegen-codegen-stmt-ml-537776470) | `mlc/codegen/codegen_stmt.ml:9240` | 13 | 11 | 6 | 6 | 2 | 442.28 | 56.37 |
| [`mlc.codegen.codegen_stmt._member_qname`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-member-qname-function-member-qname-ex-mlc-codegen-codegen-stmt-ml-1970389606) | `mlc/codegen/codegen_stmt.ml:3828` | 10 | 10 | 7 | 7 | 2 | 480.74 | 58.47 |
| [`mlc.codegen.codegen_stmt._module_file_eq`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-module-file-eq-function-module-file-eq-a-b-mlc-codegen-codegen-stmt-ml-346527106) | `mlc/codegen/codegen_stmt.ml:11285` | 6 | 5 | 3 | 2 | 1 | 161.42 | 67.16 |
| [`mlc.codegen.codegen_stmt._module_function_entry_index_add`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-module-function-entry-index-add-function-module-function-entry-index-add-index-module-file-entry-mlc-codegen-codegen-stmt-ml-210430926) | `mlc/codegen/codegen_stmt.ml:11474` | 9 | 10 | 4 | 3 | 1 | 489.31 | 59.81 |
| [`mlc.codegen.codegen_stmt._name_set_add`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-add-function-name-set-add-setv-value-mlc-codegen-codegen-stmt-ml-811645358) | `mlc/codegen/codegen_stmt.ml:6347` | 9 | 9 | 7 | 7 | 2 | 413.68 | 59.92 |
| [`mlc.codegen.codegen_stmt._name_set_has`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-has-inline-function-name-set-has-setv-value-mlc-codegen-codegen-stmt-ml-925243813) | `mlc/codegen/codegen_stmt.ml:6339` | 5 | 5 | 4 | 3 | 1 | 238.42 | 67.57 |
| [`mlc.codegen.codegen_stmt._name_set_new`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-new-inline-function-name-set-new-initial-cap-mlc-codegen-codegen-stmt-ml-992272905) | `mlc/codegen/codegen_stmt.ml:6306` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.codegen.codegen_stmt._name_set_remove`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-remove-function-name-set-remove-setv-value-mlc-codegen-codegen-stmt-ml-1189746524) | `mlc/codegen/codegen_stmt.ml:6359` | 17 | 15 | 12 | 20 | 4 | 927.1 | 50.77 |
| [`mlc.codegen.codegen_stmt._name_set_size`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-size-inline-function-name-set-size-setv-mlc-codegen-codegen-stmt-ml-632527980) | `mlc/codegen/codegen_stmt.ml:6312` | 5 | 5 | 3 | 2 | 1 | 178.41 | 68.58 |
| [`mlc.codegen.codegen_stmt._name_set_to_array`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-to-array-function-name-set-to-array-setv-mlc-codegen-codegen-stmt-ml-596527571) | `mlc/codegen/codegen_stmt.ml:6320` | 16 | 14 | 10 | 18 | 4 | 755.41 | 52.24 |
| [`mlc.codegen.codegen_stmt._name_set_union`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-name-set-union-function-name-set-union-a-b-mlc-codegen-codegen-stmt-ml-602953826) | `mlc/codegen/codegen_stmt.ml:6379` | 17 | 12 | 9 | 10 | 2 | 792.97 | 51.65 |
| [`mlc.codegen.codegen_stmt._named_array_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-named-array-get-inline-function-named-array-get-arr-key-mlc-codegen-codegen-stmt-ml-1584479416) | `mlc/codegen/codegen_stmt.ml:8629` | 14 | 11 | 10 | 11 | 2 | 625.13 | 54.08 |
| [`mlc.codegen.codegen_stmt._named_array_set`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-named-array-set-function-named-array-set-arr-key-values-mlc-codegen-codegen-stmt-ml-2133321669) | `mlc/codegen/codegen_stmt.ml:8646` | 18 | 14 | 10 | 14 | 3 | 770.32 | 51.06 |
| [`mlc.codegen.codegen_stmt._named_int_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-named-int-get-inline-function-named-int-get-arr-key-defaultv-mlc-codegen-codegen-stmt-ml-1986657559) | `mlc/codegen/codegen_stmt.ml:8667` | 20 | 18 | 13 | 19 | 3 | 883.44 | 49.24 |
| [`mlc.codegen.codegen_stmt._named_int_set`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-named-int-set-function-named-int-set-arr-key-value-mlc-codegen-codegen-stmt-ml-704466436) | `mlc/codegen/codegen_stmt.ml:8690` | 18 | 14 | 10 | 14 | 3 | 770.32 | 51.06 |
| [`mlc.codegen.codegen_stmt._nested_function_codegen_names_sorted`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-nested-function-codegen-names-sorted-function-nested-function-codegen-names-sorted-state-mlc-codegen-codegen-stmt-ml-1868487122) | `mlc/codegen/codegen_stmt.ml:397` | 12 | 12 | 6 | 7 | 2 | 562.54 | 56.4 |
| [`mlc.codegen.codegen_stmt._nested_function_get_by_codegen_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-nested-function-get-by-codegen-name-function-nested-function-get-by-codegen-name-state-code-name-mlc-codegen-codegen-stmt-ml-1934076083) | `mlc/codegen/codegen_stmt.ml:384` | 10 | 10 | 6 | 7 | 2 | 401.91 | 59.14 |
| [`mlc.codegen.codegen_stmt._new_analysis_map`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-new-analysis-map-function-new-analysis-map-initial-cap-mlc-codegen-codegen-stmt-ml-1171141238) | `mlc/codegen/codegen_stmt.ml:64` | 3 | 1 | 1 | 0 | 0 | 65.73 | 76.73 |
| [`mlc.codegen.codegen_stmt._new_function_analysis_scratch`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-new-function-analysis-scratch-function-new-function-analysis-scratch-mlc-codegen-codegen-stmt-ml-1130672213) | `mlc/codegen/codegen_stmt.ml:70` | 13 | 1 | 1 | 0 | 0 | 230.51 | 59.02 |
| [`mlc.codegen.codegen_stmt._next_enum_id`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-next-enum-id-function-next-enum-id-state-mlc-codegen-codegen-stmt-ml-1332970734) | `mlc/codegen/codegen_stmt.ml:8727` | 13 | 9 | 7 | 12 | 4 | 443.91 | 56.22 |
| [`mlc.codegen.codegen_stmt._next_struct_id`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-next-struct-id-function-next-struct-id-state-mlc-codegen-codegen-stmt-ml-542310398) | `mlc/codegen/codegen_stmt.ml:8711` | 13 | 9 | 9 | 14 | 4 | 536.57 | 55.38 |
| [`mlc.codegen.codegen_stmt._note_reads`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-note-reads-function-note-reads-read-before-written-yet-names-mlc-codegen-codegen-stmt-ml-1723353151) | `mlc/codegen/codegen_stmt.ml:7728` | 14 | 18 | 14 | 16 | 2 | 879.05 | 52.5 |
| [`mlc.codegen.codegen_stmt._opt_emit_float_loop`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-float-loop-function-opt-emit-float-loop-state-node-mlc-codegen-codegen-stmt-ml-83395486) | `mlc/codegen/codegen_stmt.ml:2018` | 189 | 178 | 63 | 83 | 3 | 17051.16 | 12.24 |
| [`mlc.codegen.codegen_stmt._opt_emit_float_loop_compare`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-float-loop-compare-function-opt-emit-float-loop-compare-state-node-plan-l-exit-mlc-codegen-codegen-stmt-ml-1070935352) | `mlc/codegen/codegen_stmt.ml:1952` | 8 | 6 | 1 | 0 | 0 | 442.08 | 61.64 |
| [`mlc.codegen.codegen_stmt._opt_emit_float_loop_escape`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-float-loop-escape-function-opt-emit-float-loop-escape-state-plan-state-count-lid-l-deopt-l-exit-registers-integer-rejoins-mlc-codegen-codegen-stmt-ml-1358664272) | `mlc/codegen/codegen_stmt.ml:1963` | 30 | 28 | 7 | 10 | 2 | 2286 | 43.32 |
| [`mlc.codegen.codegen_stmt._opt_emit_float_loop_literal`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-float-loop-literal-function-opt-emit-float-loop-literal-state-expr-target-mlc-codegen-codegen-stmt-ml-492529364) | `mlc/codegen/codegen_stmt.ml:1878` | 15 | 12 | 4 | 3 | 1 | 1061.14 | 52.62 |
| [`mlc.codegen.codegen_stmt._opt_emit_float_loop_materialize`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-float-loop-materialize-function-opt-emit-float-loop-materialize-state-plan-slots-mlc-codegen-codegen-stmt-ml-569714596) | `mlc/codegen/codegen_stmt.ml:1998` | 16 | 14 | 5 | 8 | 3 | 802.54 | 52.72 |
| [`mlc.codegen.codegen_stmt._opt_emit_float_loop_raw`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-float-loop-raw-function-opt-emit-float-loop-raw-state-expr-env-state-count-saved-l-slow-target-registers-integer-rejoins-double-consumer-mlc-codegen-codegen-stmt-ml-404761870) | `mlc/codegen/codegen_stmt.ml:1896` | 49 | 46 | 13 | 16 | 2 | 3595.52 | 36.48 |
| [`mlc.codegen.codegen_stmt._opt_emit_known_setindex`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-emit-known-setindex-function-opt-emit-known-setindex-state-stmt-plan-mlc-codegen-codegen-stmt-ml-1289404053) | `mlc/codegen/codegen_stmt.ml:5365` | 128 | 115 | 19 | 22 | 2 | 9567.85 | 23.6 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_arena_bytes`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-arena-bytes-function-opt-float-loop-arena-bytes-state-fn-mlc-codegen-codegen-stmt-ml-2058320462) | `mlc/codegen/codegen_stmt.ml:1784` | 11 | 12 | 9 | 9 | 2 | 559.62 | 56.83 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_candidates`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-candidates-function-opt-float-loop-candidates-fn-mlc-codegen-codegen-stmt-ml-596187809) | `mlc/codegen/codegen_stmt.ml:1629` | 3 | 1 | 1 | 0 | 0 | 58.81 | 77.07 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_candidates_walk`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-candidates-walk-function-opt-float-loop-candidates-walk-stmts-mlc-codegen-codegen-stmt-ml-2137374738) | `mlc/codegen/codegen_stmt.ml:1595` | 31 | 22 | 16 | 33 | 5 | 1285.77 | 43.55 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_double_consumer`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-double-consumer-function-opt-float-loop-double-consumer-other-mlc-codegen-codegen-stmt-ml-254920705) | `mlc/codegen/codegen_stmt.ml:1868` | 5 | 4 | 2 | 1 | 1 | 178.38 | 68.72 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_register_visit`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-register-visit-function-opt-float-loop-register-visit-expr-env-scores-mlc-codegen-codegen-stmt-ml-1004597414) | `mlc/codegen/codegen_stmt.ml:1799` | 15 | 16 | 6 | 6 | 2 | 754.81 | 53.39 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_registers`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-registers-function-opt-float-loop-registers-plan-mlc-codegen-codegen-stmt-ml-538628438) | `mlc/codegen/codegen_stmt.ml:1819` | 43 | 35 | 12 | 17 | 3 | 1598.21 | 40.32 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_shape`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-shape-function-opt-float-loop-shape-state-loop-node-mlc-codegen-codegen-stmt-ml-1848287317) | `mlc/codegen/codegen_stmt.ml:1675` | 102 | 120 | 75 | 96 | 2 | 8883.82 | 18.45 |
| [`mlc.codegen.codegen_stmt._opt_float_loop_tree`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-float-loop-tree-function-opt-float-loop-tree-expr-counter-bound-name-flow-depth-mlc-codegen-codegen-stmt-ml-345180261) | `mlc/codegen/codegen_stmt.ml:1636` | 31 | 35 | 21 | 23 | 2 | 2145.84 | 41.32 |
| [`mlc.codegen.codegen_stmt._opt_is_byte_literal`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-is-byte-literal-function-opt-is-byte-literal-ex-mlc-codegen-codegen-stmt-ml-853819794) | `mlc/codegen/codegen_stmt.ml:5343` | 5 | 4 | 2 | 1 | 1 | 206.82 | 68.27 |
| [`mlc.codegen.codegen_stmt._opt_try_const_int`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-try-const-int-function-opt-try-const-int-state-ex-mlc-codegen-codegen-stmt-ml-1449335133) | `mlc/codegen/codegen_stmt.ml:4041` | 6 | 6 | 3 | 2 | 1 | 220.08 | 66.22 |
| [`mlc.codegen.codegen_stmt._opt_try_truthy`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-opt-try-truthy-function-opt-try-truthy-state-ex-mlc-codegen-codegen-stmt-ml-335132007) | `mlc/codegen/codegen_stmt.ml:3974` | 5 | 4 | 2 | 1 | 1 | 165 | 68.96 |
| [`mlc.codegen.codegen_stmt._owner_for`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-owner-for-function-owner-for-st-mlc-codegen-codegen-stmt-ml-234824292) | `mlc/codegen/codegen_stmt.ml:5717` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_stmt._precompute_top_level_const_bindings`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-precompute-top-level-const-bindings-function-precompute-top-level-const-bindings-state-program-mlc-codegen-codegen-stmt-ml-33778528) | `mlc/codegen/codegen_stmt.ml:9755` | 39 | 42 | 17 | 33 | 3 | 1795.05 | 40.22 |
| [`mlc.codegen.codegen_stmt._pref_is_method_prefix`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-pref-is-method-prefix-function-pref-is-method-prefix-state-pref-mlc-codegen-codegen-stmt-ml-80599409) | `mlc/codegen/codegen_stmt.ml:5729` | 18 | 22 | 13 | 19 | 3 | 1049.48 | 49.72 |
| [`mlc.codegen.codegen_stmt._prepare_binding_contracts`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-prepare-binding-contracts-function-prepare-binding-contracts-state-program-mlc-codegen-codegen-stmt-ml-496015796) | `mlc/codegen/codegen_stmt.ml:9657` | 39 | 38 | 18 | 31 | 4 | 2403.42 | 39.2 |
| [`mlc.codegen.codegen_stmt._prepare_field_contracts`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-prepare-field-contracts-function-prepare-field-contracts-state-mlc-codegen-codegen-stmt-ml-563834830) | `mlc/codegen/codegen_stmt.ml:9610` | 44 | 40 | 18 | 34 | 5 | 2617.88 | 37.8 |
| [`mlc.codegen.codegen_stmt._prepare_function_analysis_scratch`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-prepare-function-analysis-scratch-function-prepare-function-analysis-scratch-value-mlc-codegen-codegen-stmt-ml-1048575006) | `mlc/codegen/codegen_stmt.ml:86` | 7 | 4 | 5 | 4 | 1 | 278.83 | 63.77 |
| [`mlc.codegen.codegen_stmt._prepare_qualify_cache`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-prepare-qualify-cache-function-prepare-qualify-cache-cache-min-cap-mlc-codegen-codegen-stmt-ml-318466726) | `mlc/codegen/codegen_stmt.ml:412` | 16 | 13 | 10 | 12 | 2 | 595 | 52.96 |
| [`mlc.codegen.codegen_stmt._program_main_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-program-main-name-function-program-main-name-state-mlc-codegen-codegen-stmt-ml-4678978) | `mlc/codegen/codegen_stmt.ml:10065` | 12 | 8 | 8 | 13 | 4 | 498.57 | 56.49 |
| [`mlc.codegen.codegen_stmt._promotion_scan_stmts`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-promotion-scan-stmts-function-promotion-scan-stmts-hot-names-stmts-loop-depth-mlc-codegen-codegen-stmt-ml-61457264) | `mlc/codegen/codegen_stmt.ml:5022` | 42 | 36 | 24 | 51 | 5 | 2262.65 | 37.87 |
| [`mlc.codegen.codegen_stmt._pyval_to_lit_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-pyval-to-lit-expr-function-pyval-to-lit-expr-v-mlc-codegen-codegen-stmt-ml-734013847) | `mlc/codegen/codegen_stmt.ml:3950` | 3 | 1 | 1 | 0 | 0 | 25.27 | 79.64 |
| [`mlc.codegen.codegen_stmt._qname_parent_prefix`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-qname-parent-prefix-function-qname-parent-prefix-qn-mlc-codegen-codegen-stmt-ml-1260486740) | `mlc/codegen/codegen_stmt.ml:5791` | 10 | 11 | 6 | 6 | 2 | 400 | 59.16 |
| [`mlc.codegen.codegen_stmt._qualified_global_write_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-qualified-global-write-name-function-qualified-global-write-name-state-obj-field-mlc-codegen-codegen-stmt-ml-1363810423) | `mlc/codegen/codegen_stmt.ml:1483` | 11 | 13 | 6 | 5 | 1 | 641.16 | 56.82 |
| [`mlc.codegen.codegen_stmt._qualify_field_contract`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-qualify-field-contract-function-qualify-field-contract-state-owner-raw-mlc-codegen-codegen-stmt-ml-1595613283) | `mlc/codegen/codegen_stmt.ml:9593` | 14 | 14 | 7 | 7 | 2 | 958.21 | 53.18 |
| [`mlc.codegen.codegen_stmt._rdata_label_offset`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-rdata-label-offset-function-rdata-label-offset-rb-name-mlc-codegen-codegen-stmt-ml-414070096) | `mlc/codegen/codegen_stmt.ml:694` | 12 | 11 | 8 | 10 | 3 | 544.36 | 56.23 |
| [`mlc.codegen.codegen_stmt._rebuild_lookup_indexes`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-rebuild-lookup-indexes-function-rebuild-lookup-indexes-state-mlc-codegen-codegen-stmt-ml-1362748970) | `mlc/codegen/codegen_stmt.ml:9959` | 27 | 33 | 9 | 8 | 1 | 1911.61 | 44.59 |
| [`mlc.codegen.codegen_stmt._rebuild_module_function_entry_index`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-rebuild-module-function-entry-index-function-rebuild-module-function-entry-index-state-mlc-codegen-codegen-stmt-ml-616471402) | `mlc/codegen/codegen_stmt.ml:11486` | 23 | 19 | 9 | 14 | 3 | 988.72 | 48.11 |
| [`mlc.codegen.codegen_stmt._region_int_deps`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-region-int-deps-function-region-int-deps-expr-names-depth-mlc-codegen-codegen-stmt-ml-2102610499) | `mlc/codegen/codegen_stmt.ml:629` | 10 | 9 | 4 | 3 | 1 | 451.79 | 59.06 |
| [`mlc.codegen.codegen_stmt._reindex_aliases`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-reindex-aliases-function-reindex-aliases-arr-cap-hint-mlc-codegen-codegen-stmt-ml-122821840) | `mlc/codegen/codegen_stmt.ml:9933` | 23 | 20 | 11 | 14 | 3 | 948.89 | 47.97 |
| [`mlc.codegen.codegen_stmt._reindex_extern_sigs`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-reindex-extern-sigs-function-reindex-extern-sigs-arr-cap-hint-mlc-codegen-codegen-stmt-ml-1092584560) | `mlc/codegen/codegen_stmt.ml:9917` | 13 | 14 | 8 | 9 | 2 | 620.12 | 55.07 |
| [`mlc.codegen.codegen_stmt._reindex_named_array`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-reindex-named-array-function-reindex-named-array-arr-cap-hint-mlc-codegen-codegen-stmt-ml-40034076) | `mlc/codegen/codegen_stmt.ml:9863` | 23 | 20 | 10 | 13 | 3 | 892.74 | 48.29 |
| [`mlc.codegen.codegen_stmt._reindex_named_int`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-reindex-named-int-function-reindex-named-int-arr-cap-hint-mlc-codegen-codegen-stmt-ml-941787576) | `mlc/codegen/codegen_stmt.ml:9889` | 25 | 21 | 12 | 17 | 3 | 1016.26 | 46.84 |
| [`mlc.codegen.codegen_stmt._release_analysis_map`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-release-analysis-map-function-release-analysis-map-value-initial-cap-retained-cap-mlc-codegen-codegen-stmt-ml-1105537908) | `mlc/codegen/codegen_stmt.ml:109` | 6 | 6 | 4 | 3 | 1 | 291.43 | 65.23 |
| [`mlc.codegen.codegen_stmt._release_analysis_vector`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-release-analysis-vector-function-release-analysis-vector-value-initial-cap-retained-cap-mlc-codegen-codegen-stmt-ml-254467516) | `mlc/codegen/codegen_stmt.ml:96` | 8 | 6 | 4 | 3 | 1 | 305.53 | 62.36 |
| [`mlc.codegen.codegen_stmt._release_emitted_fn_body`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-release-emitted-fn-body-function-release-emitted-fn-body-fn-node-mlc-codegen-codegen-stmt-ml-465330978) | `mlc/codegen/codegen_stmt.ml:447` | 34 | 29 | 10 | 15 | 4 | 1202.77 | 43.68 |
| [`mlc.codegen.codegen_stmt._release_emitted_fn_node`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-release-emitted-fn-node-function-release-emitted-fn-node-fn-node-mlc-codegen-codegen-stmt-ml-1428385850) | `mlc/codegen/codegen_stmt.ml:431` | 13 | 12 | 2 | 1 | 1 | 348.29 | 57.63 |
| [`mlc.codegen.codegen_stmt._release_function_analysis_scratch`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-release-function-analysis-scratch-function-release-function-analysis-scratch-value-mlc-codegen-codegen-stmt-ml-2081524866) | `mlc/codegen/codegen_stmt.ml:118` | 13 | 11 | 1 | 0 | 0 | 764.37 | 55.38 |
| [`mlc.codegen.codegen_stmt._reset_analysis_map`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-reset-analysis-map-function-reset-analysis-map-mapv-minimum-capacity-mlc-codegen-codegen-stmt-ml-1891273622) | `mlc/codegen/codegen_stmt.ml:134` | 8 | 6 | 6 | 5 | 1 | 335.2 | 61.81 |
| [`mlc.codegen.codegen_stmt._resolve_const_binding_for_ref`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-resolve-const-binding-for-ref-function-resolve-const-binding-for-ref-state-ref-node-mlc-codegen-codegen-stmt-ml-1586008631) | `mlc/codegen/codegen_stmt.ml:3914` | 11 | 9 | 6 | 8 | 3 | 505.32 | 57.55 |
| [`mlc.codegen.codegen_stmt._resolve_global_target`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-resolve-global-target-function-resolve-global-target-state-name-mlc-codegen-codegen-stmt-ml-908348951) | `mlc/codegen/codegen_stmt.ml:5782` | 3 | 1 | 1 | 0 | 0 | 88.81 | 75.81 |
| [`mlc.codegen.codegen_stmt._resolve_global_target_scan`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-resolve-global-target-scan-function-resolve-global-target-scan-state-raw-qpref-fpref-mlc-codegen-codegen-stmt-ml-2003976959) | `mlc/codegen/codegen_stmt.ml:5804` | 41 | 41 | 24 | 38 | 4 | 2117.27 | 38.3 |
| [`mlc.codegen.codegen_stmt._scalar_candidates`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-scalar-candidates-function-scalar-candidates-state-fn-node-mlc-codegen-codegen-stmt-ml-1718212275) | `mlc/codegen/codegen_stmt.ml:5069` | 52 | 68 | 37 | 67 | 4 | 3484.75 | 32.79 |
| [`mlc.codegen.codegen_stmt._scan_function_for_global_decls`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-scan-function-for-global-decls-function-scan-function-for-global-decls-state-fn-node-mlc-codegen-codegen-stmt-ml-1138690953) | `mlc/codegen/codegen_stmt.ml:6034` | 20 | 20 | 7 | 7 | 2 | 791.62 | 50.38 |
| [`mlc.codegen.codegen_stmt._scan_stmt_children_into`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-scan-stmt-children-into-function-scan-stmt-children-into-worklist-st-mlc-codegen-codegen-stmt-ml-1034922555) | `mlc/codegen/codegen_stmt.ml:5909` | 40 | 35 | 29 | 44 | 4 | 2232.9 | 37.7 |
| [`mlc.codegen.codegen_stmt._scan_stmt_for_global_decls_lifo`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-scan-stmt-for-global-decls-lifo-function-scan-stmt-for-global-decls-lifo-state-st-qpref-fpref-mlc-codegen-codegen-stmt-ml-1986752124) | `mlc/codegen/codegen_stmt.ml:5955` | 64 | 52 | 26 | 37 | 3 | 2978.45 | 32.78 |
| [`mlc.codegen.codegen_stmt._select_promoted_local_registers`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-select-promoted-local-registers-function-select-promoted-local-registers-state-fn-node-known-types-shared-hot-names-analysis-scratch-mlc-codegen-codegen-stmt-ml-1360027211) | `mlc/codegen/codegen_stmt.ml:5130` | 62 | 66 | 32 | 69 | 5 | 4094.8 | 31.3 |
| [`mlc.codegen.codegen_stmt._set_const_binding_value`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-set-const-binding-value-function-set-const-binding-value-state-b-or-name-pyv-mlc-codegen-codegen-stmt-ml-36059455) | `mlc/codegen/codegen_stmt.ml:3956` | 9 | 5 | 4 | 3 | 1 | 289.89 | 61.41 |
| [`mlc.codegen.codegen_stmt._set_fn_codegen_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-set-fn-codegen-name-function-set-fn-codegen-name-state-fn-node-code-name-mlc-codegen-codegen-stmt-ml-2052609164) | `mlc/codegen/codegen_stmt.ml:194` | 11 | 11 | 6 | 5 | 1 | 451.89 | 57.89 |
| [`mlc.codegen.codegen_stmt._set_user_function`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-set-user-function-function-set-user-function-state-qname-fn-node-mlc-codegen-codegen-stmt-ml-1324041717) | `mlc/codegen/codegen_stmt.ml:267` | 52 | 49 | 23 | 37 | 4 | 2728.98 | 35.41 |
| [`mlc.codegen.codegen_stmt._sort_id_label_pairs`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-sort-id-label-pairs-function-sort-id-label-pairs-vals-mlc-codegen-codegen-stmt-ml-2106345417) | `mlc/codegen/codegen_stmt.ml:6565` | 58 | 50 | 18 | 44 | 5 | 1803.83 | 36.31 |
| [`mlc.codegen.codegen_stmt._sort_names`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-sort-names-function-sort-names-vals-mlc-codegen-codegen-stmt-ml-1712205221) | `mlc/codegen/codegen_stmt.ml:6466` | 62 | 55 | 21 | 38 | 4 | 2288.35 | 34.55 |
| [`mlc.codegen.codegen_stmt._st_file`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-st-file-inline-function-st-file-st-mlc-codegen-codegen-stmt-ml-1471140023) | `mlc/codegen/codegen_stmt.ml:8743` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.codegen.codegen_stmt._static_obj_label_for_global_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-static-obj-label-for-global-name-function-static-obj-label-for-global-name-state-name-mlc-codegen-codegen-stmt-ml-1219702007) | `mlc/codegen/codegen_stmt.ml:10200` | 13 | 16 | 6 | 5 | 1 | 467.67 | 56.2 |
| [`mlc.codegen.codegen_stmt._stmt_uses_this`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-stmt-uses-this-function-stmt-uses-this-st-mlc-codegen-codegen-stmt-ml-1130920190) | `mlc/codegen/codegen_stmt.ml:8481` | 143 | 145 | 112 | 278 | 7 | 8095.06 | 10.55 |
| [`mlc.codegen.codegen_stmt._stmts_reference_builtin`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-stmts-reference-builtin-function-stmts-reference-builtin-builtin-name-stmts-mlc-codegen-codegen-stmt-ml-1108850071) | `mlc/codegen/codegen_stmt.ml:10583` | 52 | 43 | 31 | 96 | 7 | 3010.92 | 34.04 |
| [`mlc.codegen.codegen_stmt._stmts_use_gc_stats`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-stmts-use-gc-stats-function-stmts-use-gc-stats-stmts-mlc-codegen-codegen-stmt-ml-470687982) | `mlc/codegen/codegen_stmt.ml:10649` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_stmt._stmts_use_native_threads`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-stmts-use-native-threads-function-stmts-use-native-threads-stmts-mlc-codegen-codegen-stmt-ml-1780898312) | `mlc/codegen/codegen_stmt.ml:10643` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_stmt._string_gt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-string-gt-function-string-gt-a-b-mlc-codegen-codegen-stmt-ml-363027788) | `mlc/codegen/codegen_stmt.ml:6447` | 16 | 16 | 6 | 6 | 2 | 540.54 | 53.79 |
| [`mlc.codegen.codegen_stmt._strpair_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-strpair-get-inline-function-strpair-get-arr-key-mlc-codegen-codegen-stmt-ml-401819300) | `mlc/codegen/codegen_stmt.ml:8759` | 20 | 18 | 13 | 19 | 3 | 872.8 | 49.28 |
| [`mlc.codegen.codegen_stmt._strpair_set`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-strpair-set-function-strpair-set-arr-key-value-mlc-codegen-codegen-stmt-ml-737002348) | `mlc/codegen/codegen_stmt.ml:8782` | 18 | 11 | 12 | 20 | 4 | 940.8 | 50.18 |
| [`mlc.codegen.codegen_stmt._struct_methods_any_has`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-struct-methods-any-has-function-struct-methods-any-has-state-mname-mlc-codegen-codegen-stmt-ml-789775902) | `mlc/codegen/codegen_stmt.ml:12436` | 14 | 17 | 10 | 12 | 2 | 737.97 | 53.57 |
| [`mlc.codegen.codegen_stmt._synchronized_block_has_crossing_exit`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-synchronized-block-has-crossing-exit-function-synchronized-block-has-crossing-exit-stmts-break-depth-loop-depth-mlc-codegen-codegen-stmt-ml-1495297325) | `mlc/codegen/codegen_stmt.ml:881` | 45 | 44 | 31 | 64 | 5 | 2493.16 | 35.98 |
| [`mlc.codegen.codegen_stmt._tag_ns`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-tag-ns-function-tag-ns-ns-name-mlc-codegen-codegen-stmt-ml-1295770015) | `mlc/codegen/codegen_stmt.ml:5723` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_stmt._tag_ns_prefix`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-tag-ns-prefix-function-tag-ns-prefix-node-pref-mlc-codegen-codegen-stmt-ml-1554950438) | `mlc/codegen/codegen_stmt.ml:6107` | 6 | 3 | 3 | 2 | 1 | 140.18 | 67.59 |
| [`mlc.codegen.codegen_stmt._truthy`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-truthy-function-truthy-v-mlc-codegen-codegen-stmt-ml-1730986865) | `mlc/codegen/codegen_stmt.ml:3968` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.codegen.codegen_stmt._typeflow_base`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-base-inline-function-typeflow-base-type-name-mlc-codegen-codegen-stmt-ml-471557554) | `mlc/codegen/codegen_stmt.ml:4377` | 7 | 6 | 5 | 5 | 2 | 297.25 | 63.58 |
| [`mlc.codegen.codegen_stmt._typeflow_dependency_add`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-dependency-add-function-typeflow-dependency-add-dependents-dependency-owner-mlc-codegen-codegen-stmt-ml-395466257) | `mlc/codegen/codegen_stmt.ml:4779` | 10 | 9 | 5 | 4 | 1 | 408.07 | 59.23 |
| [`mlc.codegen.codegen_stmt._typeflow_exact_length`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-exact-length-function-typeflow-exact-length-type-name-mlc-codegen-codegen-stmt-ml-700789855) | `mlc/codegen/codegen_stmt.ml:4387` | 14 | 17 | 10 | 10 | 2 | 748.82 | 53.53 |
| [`mlc.codegen.codegen_stmt._typeflow_expr_type`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-expr-type-function-typeflow-expr-type-state-ex-known-extended-false-mlc-codegen-codegen-stmt-ml-2073412651) | `mlc/codegen/codegen_stmt.ml:4470` | 149 | 175 | 161 | 240 | 4 | 12497.61 | 2.25 |
| [`mlc.codegen.codegen_stmt._typeflow_get`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-get-function-typeflow-get-items-name-mlc-codegen-codegen-stmt-ml-612873736) | `mlc/codegen/codegen_stmt.ml:4404` | 13 | 12 | 10 | 11 | 2 | 650.74 | 54.66 |
| [`mlc.codegen.codegen_stmt._typeflow_merge`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-merge-function-typeflow-merge-inferred-extended-false-mlc-codegen-codegen-stmt-ml-559975547) | `mlc/codegen/codegen_stmt.ml:4629` | 26 | 35 | 27 | 32 | 2 | 1288.66 | 43.73 |
| [`mlc.codegen.codegen_stmt._typeflow_remove`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-remove-function-typeflow-remove-items-name-mlc-codegen-codegen-stmt-ml-747969520) | `mlc/codegen/codegen_stmt.ml:4436` | 9 | 8 | 7 | 7 | 2 | 416.15 | 59.9 |
| [`mlc.codegen.codegen_stmt._typeflow_scan_expr_dependencies`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-scan-expr-dependencies-function-typeflow-scan-expr-dependencies-dependents-owner-ex-mlc-codegen-codegen-stmt-ml-1574720999) | `mlc/codegen/codegen_stmt.ml:4792` | 25 | 38 | 17 | 20 | 3 | 2170.7 | 43.86 |
| [`mlc.codegen.codegen_stmt._typeflow_scan_read_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-scan-read-expr-function-typeflow-scan-read-expr-ex-tracked-initialized-read-before-mlc-codegen-codegen-stmt-ml-184513138) | `mlc/codegen/codegen_stmt.ml:4659` | 27 | 41 | 19 | 23 | 3 | 2441.22 | 42.5 |
| [`mlc.codegen.codegen_stmt._typeflow_scan_read_order`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-scan-read-order-function-typeflow-scan-read-order-stmts-tracked-initialized-read-before-direct-extended-false-mlc-codegen-codegen-stmt-ml-2141072430) | `mlc/codegen/codegen_stmt.ml:4689` | 85 | 78 | 33 | 90 | 9 | 5882.99 | 27.08 |
| [`mlc.codegen.codegen_stmt._typeflow_set`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-set-function-typeflow-set-items-name-value-mlc-codegen-codegen-stmt-ml-1071418125) | `mlc/codegen/codegen_stmt.ml:4420` | 13 | 9 | 7 | 9 | 3 | 495 | 55.89 |
| [`mlc.codegen.codegen_stmt._typeflow_struct_qname`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-typeflow-struct-qname-function-typeflow-struct-qname-state-callee-mlc-codegen-codegen-stmt-ml-440133360) | `mlc/codegen/codegen_stmt.ml:4448` | 17 | 19 | 10 | 10 | 2 | 1111.8 | 50.49 |
| [`mlc.codegen.codegen_stmt._user_function_get_node`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-user-function-get-node-function-user-function-get-node-state-qname-mlc-codegen-codegen-stmt-ml-282345418) | `mlc/codegen/codegen_stmt.ml:333` | 26 | 24 | 19 | 25 | 3 | 1425.08 | 44.5 |
| [`mlc.codegen.codegen_stmt._user_function_has`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-user-function-has-inline-function-user-function-has-state-qname-mlc-codegen-codegen-stmt-ml-1533091489) | `mlc/codegen/codegen_stmt.ml:8366` | 37 | 32 | 20 | 30 | 3 | 1803.78 | 40.3 |
| [`mlc.codegen.codegen_stmt._user_function_keys_sorted`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-user-function-keys-sorted-function-user-function-keys-sorted-state-mlc-codegen-codegen-stmt-ml-1002511518) | `mlc/codegen/codegen_stmt.ml:362` | 19 | 16 | 10 | 11 | 2 | 911.39 | 50.04 |
| [`mlc.codegen.codegen_stmt._validate_binding_literal`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-validate-binding-literal-function-validate-binding-literal-state-guard-mlc-codegen-codegen-stmt-ml-967977309) | `mlc/codegen/codegen_stmt.ml:2474` | 17 | 23 | 24 | 23 | 1 | 1294.18 | 48.14 |
| [`mlc.codegen.codegen_stmt._walk_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-walk-stmt-function-walk-stmt-st-vals-mlc-codegen-codegen-stmt-ml-950371960) | `mlc/codegen/codegen_stmt.ml:6096` | 8 | 5 | 3 | 2 | 1 | 280.54 | 62.76 |
| [`mlc.codegen.codegen_stmt._walk_stmt_into`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-walk-stmt-into-function-walk-stmt-into-st-vals-b-mlc-codegen-codegen-stmt-ml-781870235) | `mlc/codegen/codegen_stmt.ml:6061` | 31 | 25 | 12 | 14 | 2 | 1165.04 | 44.38 |
| [`mlc.codegen.codegen_stmt.add`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-add-function-add-arr-value-mlc-codegen-codegen-stmt-ml-1901574475) | `mlc/codegen/codegen_stmt.ml:12332` | 8 | 8 | 5 | 5 | 2 | 323.33 | 62.05 |
| [`mlc.codegen.codegen_stmt.all_function_entries`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-all-function-entries-function-all-function-entries-state-mlc-codegen-codegen-stmt-ml-1219167550) | `mlc/codegen/codegen_stmt.ml:10059` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.codegen.codegen_stmt.analyze_block`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analyze-block-function-analyze-block-state-stmts-mlc-codegen-codegen-stmt-ml-1663709957) | `mlc/codegen/codegen_stmt.ml:12402` | 11 | 8 | 6 | 6 | 2 | 479.27 | 57.71 |
| [`mlc.codegen.codegen_stmt.analyze_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analyze-expr-function-analyze-expr-state-ex-mlc-codegen-codegen-stmt-ml-2070285797) | `mlc/codegen/codegen_stmt.ml:12363` | 35 | 26 | 14 | 17 | 3 | 1497.37 | 42.2 |
| [`mlc.codegen.codegen_stmt.analyze_read_var`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analyze-read-var-function-analyze-read-var-state-name-mlc-codegen-codegen-stmt-ml-1275782887) | `mlc/codegen/codegen_stmt.ml:12344` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.codegen.codegen_stmt.analyze_write_var`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-analyze-write-var-function-analyze-write-var-state-name-mlc-codegen-codegen-stmt-ml-1115907147) | `mlc/codegen/codegen_stmt.ml:12351` | 8 | 8 | 3 | 2 | 1 | 364.35 | 61.96 |
| [`mlc.codegen.codegen_stmt.cg_emit_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-cg-emit-stmt-function-cg-emit-stmt-state-stmt-mlc-codegen-codegen-stmt-ml-328079108) | `mlc/codegen/codegen_stmt.ml:2228` | 212 | 192 | 76 | 118 | 4 | 14456.59 | 9.9 |
| [`mlc.codegen.codegen_stmt.emit_entry_object`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-entry-object-function-emit-entry-object-state-module-init-recs-max-call-args-main-main-name-mlc-codegen-codegen-stmt-ml-891805571) | `mlc/codegen/codegen_stmt.ml:11104` | 148 | 134 | 29 | 40 | 4 | 11000.68 | 20.46 |
| [`mlc.codegen.codegen_stmt.emit_module_function_entries`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-module-function-entries-function-emit-module-function-entries-state-entries-start-index-count-analysis-scratch-mlc-codegen-codegen-stmt-ml-1569217191) | `mlc/codegen/codegen_stmt.ml:11557` | 39 | 33 | 16 | 24 | 4 | 1637.4 | 40.63 |
| [`mlc.codegen.codegen_stmt.emit_module_functions`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-module-functions-function-emit-module-functions-state-module-file-mlc-codegen-codegen-stmt-ml-678832221) | `mlc/codegen/codegen_stmt.ml:11600` | 4 | 2 | 1 | 0 | 0 | 140 | 71.7 |
| [`mlc.codegen.codegen_stmt.emit_module_init_object`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-module-init-object-function-emit-module-init-object-state-module-rec-mlc-codegen-codegen-stmt-ml-2076069695) | `mlc/codegen/codegen_stmt.ml:11295` | 164 | 168 | 23 | 23 | 2 | 10978.34 | 20.3 |
| [`mlc.codegen.codegen_stmt.emit_program`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-program-function-emit-program-state-program-mlc-codegen-codegen-stmt-ml-1271724548) | `mlc/codegen/codegen_stmt.ml:10194` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_stmt.emit_stmt`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-stmt-function-emit-stmt-state-st-mlc-codegen-codegen-stmt-ml-1005594799) | `mlc/codegen/codegen_stmt.ml:8360` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_stmt.emit_user_function`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-emit-user-function-function-emit-user-function-state-fn-node-analysis-scratch-mlc-codegen-codegen-stmt-ml-731813178) | `mlc/codegen/codegen_stmt.ml:11609` | 655 | 599 | 183 | 331 | 8 | 48154.54 | 0 |
| [`mlc.codegen.codegen_stmt.expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-expr-function-expr-state-ex-mlc-codegen-codegen-stmt-ml-841964937) | `mlc/codegen/codegen_stmt.ml:12417` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_stmt.expr_reads`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-expr-reads-function-expr-reads-ex-mlc-codegen-codegen-stmt-ml-1421336922) | `mlc/codegen/codegen_stmt.ml:12423` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.codegen.codegen_stmt.function_entry_count`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-function-entry-count-function-function-entry-count-entries-mlc-codegen-codegen-stmt-ml-216196625) | `mlc/codegen/codegen_stmt.ml:10024` | 5 | 5 | 4 | 3 | 1 | 216.1 | 67.87 |
| [`mlc.codegen.codegen_stmt.function_entry_name`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-function-entry-name-function-function-entry-name-entries-node-id-mlc-codegen-codegen-stmt-ml-915095903) | `mlc/codegen/codegen_stmt.ml:10033` | 12 | 11 | 11 | 12 | 2 | 651.42 | 55.28 |
| [`mlc.codegen.codegen_stmt.function_entry_node`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-function-entry-node-function-function-entry-node-entries-node-id-mlc-codegen-codegen-stmt-ml-1036856429) | `mlc/codegen/codegen_stmt.ml:10049` | 7 | 6 | 7 | 7 | 2 | 355.74 | 62.76 |
| [`mlc.codegen.codegen_stmt.max_calls_expr`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-max-calls-expr-function-max-calls-expr-state-ex-owner-void-seen-defaults-void-mlc-codegen-codegen-stmt-ml-933723940) | `mlc/codegen/codegen_stmt.ml:12474` | 117 | 120 | 62 | 157 | 7 | 9489.17 | 18.7 |
| [`mlc.codegen.codegen_stmt.max_calls_stmts`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-max-calls-stmts-function-max-calls-stmts-state-stmts-owner-void-mlc-codegen-codegen-stmt-ml-1786799755) | `mlc/codegen/codegen_stmt.ml:12596` | 128 | 108 | 47 | 122 | 8 | 7906.19 | 20.42 |
| [`mlc.codegen.codegen_stmt.module_function_entries`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-module-function-entries-function-module-function-entries-state-module-file-mlc-codegen-codegen-stmt-ml-148202013) | `mlc/codegen/codegen_stmt.ml:11519` | 28 | 26 | 13 | 23 | 3 | 1451.84 | 44.54 |
| [`mlc.codegen.codegen_stmt.note_reads`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-note-reads-function-note-reads-state-names-mlc-codegen-codegen-stmt-ml-1767882344) | `mlc/codegen/codegen_stmt.ml:12430` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.codegen.codegen_stmt.prepare_program_for_objects`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-prepare-program-for-objects-function-prepare-program-for-objects-state-program-mlc-codegen-codegen-stmt-ml-1341937234) | `mlc/codegen/codegen_stmt.ml:10656` | 407 | 381 | 176 | 401 | 7 | 30799.01 | 0 |
| [`mlc.codegen.codegen_stmt.release_emitted_function_entries`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-release-emitted-function-entries-function-release-emitted-function-entries-state-entries-start-index-count-mlc-codegen-codegen-stmt-ml-233935854) | `mlc/codegen/codegen_stmt.ml:492` | 33 | 32 | 16 | 31 | 5 | 1433.78 | 42.62 |
| [`mlc.codegen.codegen_stmt.stmt_list`](File-mlc-codegen-codegen-stmt-ml-1158291323.md#function-function-mlc-codegen-codegen-stmt-stmt-list-function-stmt-list-state-stmts-mlc-codegen-codegen-stmt-ml-1329412459) | `mlc/codegen/codegen_stmt.ml:12728` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.codegen.codegen_threads._append_unique`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-append-unique-function-append-unique-values-value-mlc-codegen-codegen-threads-ml-1480911850) | `mlc/codegen/codegen_threads.ml:116` | 8 | 8 | 5 | 5 | 2 | 323.33 | 62.05 |
| [`mlc.codegen.codegen_threads._concurrent_context_extra`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-concurrent-context-extra-function-concurrent-context-extra-state-mlc-codegen-codegen-threads-ml-539628742) | `mlc/codegen/codegen_threads.ml:134` | 5 | 5 | 3 | 2 | 1 | 174.17 | 68.66 |
| [`mlc.codegen.codegen_threads._emit_managed_thread_count_delta`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-managed-thread-count-delta-function-emit-managed-thread-count-delta-state-delta-mlc-codegen-codegen-threads-ml-956712758) | `mlc/codegen/codegen_threads.ml:323` | 16 | 12 | 2 | 1 | 1 | 796.17 | 53.15 |
| [`mlc.codegen.codegen_threads._has_label`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-has-label-function-has-label-labels-name-mlc-codegen-codegen-threads-ml-923041515) | `mlc/codegen/codegen_threads.ml:106` | 7 | 6 | 5 | 5 | 2 | 279.69 | 63.76 |
| [`mlc.codegen.codegen_threads._new_label_id`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-new-label-id-function-new-label-id-state-mlc-codegen-codegen-threads-ml-1951519124) | `mlc/codegen/codegen_threads.ml:127` | 4 | 2 | 1 | 0 | 0 | 71.7 | 73.74 |
| [`mlc.codegen.codegen_threads.emit_gc_managed_exit_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-managed-exit-function-function-emit-gc-managed-exit-function-state-mlc-codegen-codegen-threads-ml-363662000) | `mlc/codegen/codegen_threads.ml:490` | 26 | 24 | 1 | 0 | 0 | 2453.63 | 45.26 |
| [`mlc.codegen.codegen_threads.emit_gc_native_enter_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-native-enter-function-function-emit-gc-native-enter-function-state-mlc-codegen-codegen-threads-ml-1448965312) | `mlc/codegen/codegen_threads.ml:406` | 33 | 31 | 1 | 0 | 0 | 2251.9 | 43.27 |
| [`mlc.codegen.codegen_threads.emit_gc_native_leave_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-native-leave-function-function-emit-gc-native-leave-function-state-mlc-codegen-codegen-threads-ml-2055070818) | `mlc/codegen/codegen_threads.ml:442` | 45 | 43 | 1 | 0 | 0 | 3463.55 | 39.02 |
| [`mlc.codegen.codegen_threads.emit_gc_safepoint_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-safepoint-function-function-emit-gc-safepoint-function-state-mlc-codegen-codegen-threads-ml-380093628) | `mlc/codegen/codegen_threads.ml:342` | 57 | 55 | 1 | 0 | 0 | 4239.37 | 36.16 |
| [`mlc.codegen.codegen_threads.emit_gc_safepoint_poll`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-safepoint-poll-function-emit-gc-safepoint-poll-state-mlc-codegen-codegen-threads-ml-330151080) | `mlc/codegen/codegen_threads.ml:285` | 12 | 11 | 2 | 1 | 1 | 620.67 | 56.63 |
| [`mlc.codegen.codegen_threads.emit_gc_world_resume_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-world-resume-function-function-emit-gc-world-resume-function-state-mlc-codegen-codegen-threads-ml-1826587852) | `mlc/codegen/codegen_threads.ml:719` | 20 | 18 | 1 | 0 | 0 | 1275.25 | 49.74 |
| [`mlc.codegen.codegen_threads.emit_gc_world_stop_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-gc-world-stop-function-function-emit-gc-world-stop-function-state-mlc-codegen-codegen-threads-ml-1429773454) | `mlc/codegen/codegen_threads.ml:655` | 61 | 59 | 1 | 0 | 0 | 4842.13 | 35.12 |
| [`mlc.codegen.codegen_threads.emit_heap_enter_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-heap-enter-function-function-emit-heap-enter-function-state-mlc-codegen-codegen-threads-ml-1367045632) | `mlc/codegen/codegen_threads.ml:521` | 97 | 92 | 4 | 3 | 1 | 8367.61 | 28.66 |
| [`mlc.codegen.codegen_threads.emit_heap_leave_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-heap-leave-function-function-emit-heap-leave-function-state-mlc-codegen-codegen-threads-ml-1998760952) | `mlc/codegen/codegen_threads.ml:621` | 31 | 28 | 2 | 1 | 1 | 2286.49 | 43.68 |
| [`mlc.codegen.codegen_threads.emit_sync_enter_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-sync-enter-function-function-emit-sync-enter-function-state-mlc-codegen-codegen-threads-ml-1105104072) | `mlc/codegen/codegen_threads.ml:742` | 16 | 14 | 1 | 0 | 0 | 885 | 52.96 |
| [`mlc.codegen.codegen_threads.emit_sync_init`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-sync-init-function-emit-sync-init-state-mlc-codegen-codegen-threads-ml-304841148) | `mlc/codegen/codegen_threads.ml:173` | 69 | 59 | 11 | 16 | 4 | 5937.55 | 31.99 |
| [`mlc.codegen.codegen_threads.emit_sync_leave_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-sync-leave-function-function-emit-sync-leave-function-state-mlc-codegen-codegen-threads-ml-88544024) | `mlc/codegen/codegen_threads.ml:761` | 14 | 12 | 1 | 0 | 0 | 743.27 | 54.76 |
| [`mlc.codegen.codegen_threads.emit_thread_alive_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-alive-function-function-emit-thread-alive-function-state-mlc-codegen-codegen-threads-ml-2003955440) | `mlc/codegen/codegen_threads.ml:1058` | 20 | 18 | 1 | 0 | 0 | 1285.74 | 49.71 |
| [`mlc.codegen.codegen_threads.emit_thread_alloc_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-alloc-function-function-emit-thread-alloc-function-state-mlc-codegen-codegen-threads-ml-1525487468) | `mlc/codegen/codegen_threads.ml:1305` | 6 | 4 | 1 | 0 | 0 | 204.33 | 66.71 |
| [`mlc.codegen.codegen_threads.emit_thread_cancellation_poll`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-cancellation-poll-function-emit-thread-cancellation-poll-state-mlc-codegen-codegen-threads-ml-1629970156) | `mlc/codegen/codegen_threads.ml:300` | 20 | 21 | 5 | 4 | 1 | 1429.75 | 48.85 |
| [`mlc.codegen.codegen_threads.emit_thread_close_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-close-function-function-emit-thread-close-function-state-mlc-codegen-codegen-threads-ml-1564354248) | `mlc/codegen/codegen_threads.ml:1178` | 91 | 88 | 2 | 1 | 1 | 8951.79 | 29.33 |
| [`mlc.codegen.codegen_threads.emit_thread_current_logical_id_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-current-logical-id-function-function-emit-thread-current-logical-id-function-state-mlc-codegen-codegen-threads-ml-710568386) | `mlc/codegen/codegen_threads.ml:1134` | 7 | 5 | 1 | 0 | 0 | 280.93 | 64.29 |
| [`mlc.codegen.codegen_threads.emit_thread_entry_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-entry-function-function-emit-thread-entry-function-state-mlc-codegen-codegen-threads-ml-411978532) | `mlc/codegen/codegen_threads.ml:1314` | 78 | 75 | 2 | 1 | 1 | 7112.25 | 31.49 |
| [`mlc.codegen.codegen_threads.emit_thread_id_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-id-function-function-emit-thread-id-function-state-mlc-codegen-codegen-threads-ml-460353190) | `mlc/codegen/codegen_threads.ml:1081` | 8 | 6 | 1 | 0 | 0 | 366.41 | 62.21 |
| [`mlc.codegen.codegen_threads.emit_thread_join_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-join-function-function-emit-thread-join-function-state-mlc-codegen-codegen-threads-ml-168611108) | `mlc/codegen/codegen_threads.ml:962` | 89 | 87 | 1 | 0 | 0 | 8245.17 | 29.92 |
| [`mlc.codegen.codegen_threads.emit_thread_logical_id_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-logical-id-function-function-emit-thread-logical-id-function-state-mlc-codegen-codegen-threads-ml-2085745974) | `mlc/codegen/codegen_threads.ml:1092` | 6 | 4 | 1 | 0 | 0 | 225.14 | 66.42 |
| [`mlc.codegen.codegen_threads.emit_thread_new_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-new-function-function-emit-thread-new-function-state-mlc-codegen-codegen-threads-ml-855205780) | `mlc/codegen/codegen_threads.ml:778` | 67 | 64 | 2 | 1 | 1 | 7580.46 | 32.73 |
| [`mlc.codegen.codegen_threads.emit_thread_result_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-result-function-function-emit-thread-result-function-state-mlc-codegen-codegen-threads-ml-991759054) | `mlc/codegen/codegen_threads.ml:1125` | 6 | 4 | 1 | 0 | 0 | 225.14 | 66.42 |
| [`mlc.codegen.codegen_threads.emit_thread_set_logical_id_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-set-logical-id-function-function-emit-thread-set-logical-id-function-state-mlc-codegen-codegen-threads-ml-149940160) | `mlc/codegen/codegen_threads.ml:1101` | 21 | 19 | 1 | 0 | 0 | 1444.36 | 48.9 |
| [`mlc.codegen.codegen_threads.emit_thread_start_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-start-function-function-emit-thread-start-function-state-mlc-codegen-codegen-threads-ml-1457904124) | `mlc/codegen/codegen_threads.ml:854` | 65 | 63 | 1 | 0 | 0 | 6038.92 | 33.84 |
| [`mlc.codegen.codegen_threads.emit_thread_status_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-status-function-function-emit-thread-status-function-state-mlc-codegen-codegen-threads-ml-1292778052) | `mlc/codegen/codegen_threads.ml:1144` | 31 | 25 | 5 | 5 | 2 | 2262.65 | 43.31 |
| [`mlc.codegen.codegen_threads.emit_thread_stop_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-stop-function-function-emit-thread-stop-function-state-mlc-codegen-codegen-threads-ml-1794962392) | `mlc/codegen/codegen_threads.ml:924` | 35 | 33 | 1 | 0 | 0 | 2452.46 | 42.45 |
| [`mlc.codegen.codegen_threads.emit_thread_stop_requested_function`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-thread-stop-requested-function-function-emit-thread-stop-requested-function-state-mlc-codegen-codegen-threads-ml-1119595898) | `mlc/codegen/codegen_threads.ml:1282` | 20 | 18 | 1 | 0 | 0 | 1303.87 | 49.67 |
| [`mlc.codegen.codegen_threads.emit_win_host_callback_enter`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-win-host-callback-enter-function-emit-win-host-callback-enter-state-frame-failed-running-mlc-codegen-codegen-threads-ml-1950113819) | `mlc/codegen/codegen_threads.ml:249` | 19 | 17 | 1 | 0 | 0 | 1400.42 | 49.94 |
| [`mlc.codegen.codegen_threads.emit_win_host_callback_leave`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-emit-win-host-callback-leave-function-emit-win-host-callback-leave-state-frame-restored-mlc-codegen-codegen-threads-ml-308637951) | `mlc/codegen/codegen_threads.ml:270` | 12 | 10 | 1 | 0 | 0 | 807.53 | 55.97 |
| [`mlc.codegen.codegen_threads.ensure_thread_data`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-ensure-thread-data-function-ensure-thread-data-state-mlc-codegen-codegen-threads-ml-14057176) | `mlc/codegen/codegen_threads.ml:142` | 28 | 19 | 8 | 7 | 1 | 1610.59 | 44.9 |
| [`mlc.codegen.codegen_threads.uses_win_host_tls`](File-mlc-codegen-codegen-threads-ml-1261658982.md#function-function-mlc-codegen-codegen-threads-uses-win-host-tls-function-uses-win-host-tls-state-mlc-codegen-codegen-threads-ml-746064764) | `mlc/codegen/codegen_threads.ml:244` | 3 | 1 | 1 | 0 | 0 | 85.95 | 75.91 |
| [`mlc.compiler._abi_param_type_supported`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-abi-param-type-supported-function-abi-param-type-supported-ty-mlc-compiler-ml-692046171) | `mlc/compiler.ml:6133` | 4 | 2 | 1 | 0 | 0 | 562.62 | 67.48 |
| [`mlc.compiler._abi_return_type_supported`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-abi-return-type-supported-function-abi-return-type-supported-ty-mlc-compiler-ml-855809217) | `mlc/compiler.ml:6140` | 4 | 2 | 1 | 0 | 0 | 440 | 68.22 |
| [`mlc.compiler._add_diag`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-add-diag-function-add-diag-diags-kind-filename-pos-message-mlc-compiler-ml-1139238326) | `mlc/compiler.ml:1515` | 3 | 1 | 1 | 0 | 0 | 120 | 74.9 |
| [`mlc.compiler._add_diag_from_stmt`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-add-diag-from-stmt-function-add-diag-from-stmt-diags-kind-st-fallback-file-message-mlc-compiler-ml-1107149111) | `mlc/compiler.ml:1521` | 3 | 1 | 1 | 0 | 0 | 140.65 | 74.42 |
| [`mlc.compiler._alias_get`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-alias-get-inline-function-alias-get-aliases-key-mlc-compiler-ml-824542376) | `mlc/compiler.ml:1574` | 12 | 11 | 6 | 7 | 2 | 464.08 | 56.98 |
| [`mlc.compiler._alias_scope_key`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-alias-scope-key-function-alias-scope-key-path-alias-mlc-compiler-ml-269629227) | `mlc/compiler.ml:1566` | 5 | 5 | 5 | 4 | 1 | 199.65 | 67.97 |
| [`mlc.compiler._alias_set`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-alias-set-function-alias-set-aliases-key-value-mlc-compiler-ml-2126573452) | `mlc/compiler.ml:1589` | 15 | 9 | 5 | 5 | 2 | 495.42 | 54.8 |
| [`mlc.compiler._alias_to_array`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-alias-to-array-function-alias-to-array-aliases-mlc-compiler-ml-1816199482) | `mlc/compiler.ml:1607` | 18 | 15 | 9 | 11 | 3 | 862.77 | 50.85 |
| [`mlc.compiler._append_unique_path`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-append-unique-path-function-append-unique-path-arr-value-mlc-compiler-ml-1766843518) | `mlc/compiler.ml:1145` | 10 | 8 | 5 | 7 | 3 | 354.63 | 59.66 |
| [`mlc.compiler._append_zero_pad`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-append-zero-pad-function-append-zero-pad-parts-b-pad-bytes-mlc-compiler-ml-1243409404) | `mlc/compiler.ml:1326` | 4 | 3 | 3 | 2 | 1 | 171.3 | 70.82 |
| [`mlc.compiler._apply_link_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-apply-link-patches-function-apply-link-patches-patches-obj-off-label-map-labels-obj-label-recs-text-rva-rdata-rva-data-rva-bss-rva-image-base-section-buf-is-rel32-patch-index-unknown-prefix-invalid-prefix-mlc-compiler-ml-863587305) | `mlc/compiler.ml:5082` | 72 | 56 | 26 | 50 | 4 | 3303.06 | 31.35 |
| [`mlc.compiler._apply_mlo_patches_from_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-apply-mlo-patches-from-file-function-apply-mlo-patches-from-file-src-patch-obj-text-off-obj-rdata-off-obj-data-off-obj-bss-off-label-map-obj-index-map-obj-index-lists-labels-link-patch-recs-text-rva-rdata-rva-data-rva-bss-rva-image-base-buf-rdata-buf-data-buf-patch-index-pe-fixups-0-mlc-compiler-ml-647709240) | `mlc/compiler.ml:5706` | 299 | 277 | 96 | 236 | 5 | 15593.6 | 3.72 |
| [`mlc.compiler._array_contains`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-array-contains-inline-function-array-contains-arr-value-mlc-compiler-ml-173352891) | `mlc/compiler.ml:846` | 7 | 6 | 4 | 4 | 2 | 230.32 | 64.49 |
| [`mlc.compiler._asm_append_section`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-asm-append-section-function-asm-append-section-bld-name-buf-rva-mlc-compiler-ml-495946549) | `mlc/compiler.ml:8378` | 24 | 24 | 10 | 17 | 3 | 1055.57 | 47.38 |
| [`mlc.compiler._asm_db_text`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-asm-db-text-function-asm-db-text-hex-text-mlc-compiler-ml-2037720179) | `mlc/compiler.ml:8363` | 12 | 10 | 3 | 3 | 2 | 317.29 | 58.54 |
| [`mlc.compiler._asm_default_path`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-asm-default-path-function-asm-default-path-output-exe-mlc-compiler-ml-913898962) | `mlc/compiler.ml:8339` | 19 | 14 | 7 | 12 | 4 | 494.9 | 52.3 |
| [`mlc.compiler._auto_import_request`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-auto-import-request-function-auto-import-request-line-mlc-compiler-ml-64664794) | `mlc/compiler.ml:3000` | 21 | 20 | 12 | 13 | 2 | 1128.81 | 48.17 |
| [`mlc.compiler._auto_object_pipeline_score`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-auto-object-pipeline-score-function-auto-object-pipeline-score-input-ml-include-dirs-mlc-compiler-ml-701246303) | `mlc/compiler.ml:3060` | 4 | 2 | 1 | 0 | 0 | 131.69 | 71.89 |
| [`mlc.compiler._auto_object_pipeline_score_visit`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-auto-object-pipeline-score-visit-function-auto-object-pipeline-score-visit-path-include-dirs-seen-score-mlc-compiler-ml-138090143) | `mlc/compiler.ml:3024` | 33 | 34 | 16 | 25 | 4 | 2070.79 | 41.5 |
| [`mlc.compiler._basename`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-basename-inline-function-basename-path-mlc-compiler-ml-1156646834) | `mlc/compiler.ml:1200` | 13 | 11 | 7 | 9 | 3 | 488.4 | 55.93 |
| [`mlc.compiler._bss_label_offset_map`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-bss-label-offset-map-function-bss-label-offset-map-st-mlc-compiler-ml-985219835) | `mlc/compiler.ml:3749` | 16 | 10 | 9 | 11 | 3 | 743.4 | 52.42 |
| [`mlc.compiler._build_line_starts`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-build-line-starts-function-build-line-starts-source-mlc-compiler-ml-1272233503) | `mlc/compiler.ml:523` | 13 | 9 | 5 | 7 | 3 | 462.96 | 56.36 |
| [`mlc.compiler._cfg_get_bool`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-cfg-get-bool-function-cfg-get-bool-cfg-key-defaultv-mlc-compiler-ml-204248746) | `mlc/compiler.ml:2878` | 10 | 8 | 7 | 9 | 3 | 369.21 | 59.27 |
| [`mlc.compiler._cfg_get_int`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-cfg-get-int-function-cfg-get-int-cfg-key-defaultv-mlc-compiler-ml-1062035064) | `mlc/compiler.ml:2860` | 15 | 13 | 13 | 18 | 3 | 771 | 52.38 |
| [`mlc.compiler._cfg_set`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-cfg-set-function-cfg-set-cfg-key-value-mlc-compiler-ml-150436822) | `mlc/compiler.ml:2840` | 17 | 12 | 11 | 15 | 3 | 754 | 51.53 |
| [`mlc.compiler._char_code_local`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-char-code-local-function-char-code-local-ch-mlc-compiler-ml-716348357) | `mlc/compiler.ml:5162` | 5 | 4 | 3 | 2 | 1 | 171.9 | 68.7 |
| [`mlc.compiler._check_decl_stmt`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-check-decl-stmt-function-check-decl-stmt-st-module-path-diags-keep-going-max-errors-mlc-compiler-ml-1530621207) | `mlc/compiler.ml:1753` | 47 | 37 | 19 | 41 | 5 | 2153.05 | 37.63 |
| [`mlc.compiler._clear_tmp_obj_dir`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-clear-tmp-obj-dir-function-clear-tmp-obj-dir-tmp-dir-mlc-compiler-ml-1516932251) | `mlc/compiler.ml:1300` | 13 | 14 | 8 | 10 | 2 | 573.26 | 55.31 |
| [`mlc.compiler._cmd_quote_arg`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-cmd-quote-arg-function-cmd-quote-arg-x-mlc-compiler-ml-2062684824) | `mlc/compiler.ml:1017` | 31 | 26 | 8 | 14 | 3 | 976.96 | 45.46 |
| [`mlc.compiler._coerce_name`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-coerce-name-function-coerce-name-v-mlc-compiler-ml-454480438) | `mlc/compiler.ml:3346` | 26 | 28 | 13 | 19 | 3 | 1120.51 | 46.03 |
| [`mlc.compiler._collect_compile_defines`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-compile-defines-function-collect-compile-defines-args-mlc-compiler-ml-1044622911) | `mlc/compiler.ml:3067` | 20 | 15 | 9 | 13 | 3 | 928.1 | 49.63 |
| [`mlc.compiler._collect_extern_sigs_walk`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-extern-sigs-walk-function-collect-extern-sigs-walk-stmts-prefix-current-file-file-prefixes-acc-names-mlc-compiler-ml-498467181) | `mlc/compiler.ml:6452` | 91 | 96 | 44 | 108 | 5 | 5008.91 | 25.44 |
| [`mlc.compiler._collect_extern_structs_walk`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-extern-structs-walk-function-collect-extern-structs-walk-stmts-prefix-current-file-file-prefixes-names-mlc-compiler-ml-1711984290) | `mlc/compiler.ml:6239` | 78 | 84 | 40 | 90 | 5 | 5125.29 | 27.37 |
| [`mlc.compiler._collect_file_package_prefixes`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-file-package-prefixes-function-collect-file-package-prefixes-program-mlc-compiler-ml-361790580) | `mlc/compiler.ml:6193` | 36 | 32 | 13 | 25 | 4 | 1242.99 | 42.63 |
| [`mlc.compiler._collect_include_dirs`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-include-dirs-function-collect-include-dirs-args-mlc-compiler-ml-1090717049) | `mlc/compiler.ml:2699` | 21 | 15 | 7 | 10 | 3 | 635.9 | 50.59 |
| [`mlc.compiler._collect_internal_helper_targets`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-internal-helper-targets-function-collect-internal-helper-targets-dst-patches-mlc-compiler-ml-537354521) | `mlc/compiler.ml:6105` | 16 | 19 | 9 | 12 | 2 | 685.77 | 52.66 |
| [`mlc.compiler._collect_mlo_paths_from_dir`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-mlo-paths-from-dir-function-collect-mlo-paths-from-dir-obj-dir-mlc-compiler-ml-1614947159) | `mlc/compiler.ml:5232` | 26 | 22 | 10 | 14 | 3 | 1091.78 | 46.52 |
| [`mlc.compiler._collect_runtime_config`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-runtime-config-function-collect-runtime-config-args-mlc-compiler-ml-470783061) | `mlc/compiler.ml:2925` | 51 | 46 | 18 | 34 | 4 | 1682.44 | 37.74 |
| [`mlc.compiler._compact_codegen_state_for_pe`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compact-codegen-state-for-pe-function-compact-codegen-state-for-pe-st-mlc-compiler-ml-417983873) | `mlc/compiler.ml:3134` | 87 | 86 | 2 | 1 | 1 | 3442.97 | 32.66 |
| [`mlc.compiler._compiler_ast_profile_count`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-ast-profile-count-function-compiler-ast-profile-count-profile-kind-mlc-compiler-ml-1933012955) | `mlc/compiler.ml:705` | 19 | 15 | 5 | 7 | 3 | 635.93 | 51.8 |
| [`mlc.compiler._compiler_ast_profile_report`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-ast-profile-report-function-compiler-ast-profile-report-program-module-count-mlc-compiler-ml-158976708) | `mlc/compiler.ml:776` | 14 | 11 | 4 | 4 | 2 | 960.71 | 53.58 |
| [`mlc.compiler._compiler_ast_profile_visit_node`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-ast-profile-visit-node-function-compiler-ast-profile-visit-node-profile-node-depth-mlc-compiler-ml-1944309926) | `mlc/compiler.ml:738` | 34 | 35 | 4 | 3 | 1 | 2940.75 | 41.77 |
| [`mlc.compiler._compiler_ast_profile_visit_value`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-ast-profile-visit-value-function-compiler-ast-profile-visit-value-profile-value-depth-mlc-compiler-ml-1431652711) | `mlc/compiler.ml:727` | 8 | 7 | 5 | 4 | 1 | 381.47 | 61.55 |
| [`mlc.compiler._compiler_gc_limit_from_config`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-gc-limit-from-config-function-compiler-gc-limit-from-config-runtime-config-mlc-compiler-ml-807328653) | `mlc/compiler.ml:2983` | 7 | 4 | 2 | 1 | 1 | 131.69 | 66.45 |
| [`mlc.compiler._compiler_profile_finish`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-profile-finish-function-compiler-profile-finish-mlc-compiler-ml-574503584) | `mlc/compiler.ml:683` | 13 | 11 | 3 | 2 | 1 | 291.48 | 58.04 |
| [`mlc.compiler._compiler_profile_owner`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-profile-owner-function-compiler-profile-owner-function-name-mlc-compiler-ml-257235730) | `mlc/compiler.ml:795` | 6 | 5 | 2 | 1 | 1 | 191.76 | 66.77 |
| [`mlc.compiler._compiler_profile_phase`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-profile-phase-function-compiler-profile-phase-msg-mlc-compiler-ml-1978660419) | `mlc/compiler.ml:664` | 12 | 10 | 3 | 2 | 1 | 259.6 | 59.15 |
| [`mlc.compiler._compiler_profile_reset`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compiler-profile-reset-function-compiler-profile-reset-mlc-compiler-ml-1039725596) | `mlc/compiler.ml:644` | 11 | 10 | 2 | 1 | 1 | 173.92 | 61.33 |
| [`mlc.compiler._concat_bytes_parts`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-concat-bytes-parts-function-concat-bytes-parts-parts-builder-mlc-compiler-ml-217154310) | `mlc/compiler.ml:6026` | 20 | 16 | 9 | 14 | 3 | 819.24 | 50.01 |
| [`mlc.compiler._containsDot`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-containsdot-inline-function-containsdot-txt-mlc-compiler-ml-1491136537) | `mlc/compiler.ml:856` | 7 | 6 | 4 | 4 | 2 | 223.48 | 64.58 |
| [`mlc.compiler._copy_mlo_sections_from_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-copy-mlo-sections-from-file-function-copy-mlo-sections-from-file-path-text-buf-text-off-rdata-buf-rdata-off-data-buf-data-off-mlc-compiler-ml-1850064193) | `mlc/compiler.ml:5424` | 27 | 33 | 12 | 12 | 2 | 1378.4 | 45.18 |
| [`mlc.compiler._debug_validate_patch_names`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-debug-validate-patch-names-function-debug-validate-patch-names-label-patches-mlc-compiler-ml-1794564394) | `mlc/compiler.ml:4832` | 16 | 12 | 8 | 9 | 2 | 843.33 | 52.17 |
| [`mlc.compiler._declared_package`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-declared-package-function-declared-package-program-mlc-compiler-ml-740817108) | `mlc/compiler.ml:1808` | 10 | 7 | 7 | 7 | 2 | 386.65 | 59.13 |
| [`mlc.compiler._dirname`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-dirname-inline-function-dirname-path-mlc-compiler-ml-378090410) | `mlc/compiler.ml:1168` | 13 | 11 | 6 | 8 | 3 | 396.82 | 56.7 |
| [`mlc.compiler._dll_base`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-dll-base-function-dll-base-dll-mlc-compiler-ml-225803642) | `mlc/compiler.ml:3340` | 3 | 1 | 1 | 0 | 0 | 101.58 | 75.41 |
| [`mlc.compiler._emit_obj_dir_in_fresh_process`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-emit-obj-dir-in-fresh-process-function-emit-obj-dir-in-fresh-process-args-mlc-compiler-ml-644495903) | `mlc/compiler.ml:7517` | 14 | 14 | 6 | 5 | 1 | 444.61 | 55.65 |
| [`mlc.compiler._endsWith`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-endswith-inline-function-endswith-text-suf-mlc-compiler-ml-1942805904) | `mlc/compiler.ml:834` | 9 | 9 | 6 | 6 | 2 | 431.02 | 59.93 |
| [`mlc.compiler._ensure_dir_recursive`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-ensure-dir-recursive-function-ensure-dir-recursive-path-mlc-compiler-ml-1440746033) | `mlc/compiler.ml:1256` | 13 | 12 | 10 | 10 | 2 | 495.6 | 55.48 |
| [`mlc.compiler._expected_package_for_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-expected-package-for-file-function-expected-package-for-file-abs-path-resolved-kind-resolved-root-mlc-compiler-ml-1224950754) | `mlc/compiler.ml:1689` | 7 | 8 | 6 | 5 | 1 | 287.92 | 63.54 |
| [`mlc.compiler._expr_to_qualname`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-expr-to-qualname-function-expr-to-qualname-expr-mlc-compiler-ml-283262203) | `mlc/compiler.ml:1711` | 12 | 10 | 7 | 7 | 2 | 480.74 | 56.74 |
| [`mlc.compiler._extern_physical_abi_class`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-extern-physical-abi-class-function-extern-physical-abi-class-ty-is-out-mlc-compiler-ml-33626924) | `mlc/compiler.ml:6327` | 15 | 10 | 7 | 9 | 2 | 391.38 | 55.25 |
| [`mlc.compiler._extern_struct_field_type_supported`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-extern-struct-field-type-supported-function-extern-struct-field-type-supported-ty-mlc-compiler-ml-299838385) | `mlc/compiler.ml:6147` | 4 | 2 | 1 | 0 | 0 | 323.33 | 69.16 |
| [`mlc.compiler._extern_struct_layout_find`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-extern-struct-layout-find-function-extern-struct-layout-find-layouts-qname-mlc-compiler-ml-1032279295) | `mlc/compiler.ml:6182` | 8 | 7 | 6 | 6 | 2 | 331.93 | 61.84 |
| [`mlc.compiler._extern_struct_type_size`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-extern-struct-type-size-function-extern-struct-type-size-ty-mlc-compiler-ml-674070153) | `mlc/compiler.ml:6171` | 8 | 10 | 19 | 18 | 1 | 641.69 | 58.09 |
| [`mlc.compiler._extern_symbol_default`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-extern-symbol-default-function-extern-symbol-default-qname-mlc-compiler-ml-970146300) | `mlc/compiler.ml:6126` | 4 | 3 | 2 | 1 | 1 | 91.38 | 72.87 |
| [`mlc.compiler._extract_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-extract-imports-function-extract-imports-program-mlc-compiler-ml-284265888) | `mlc/compiler.ml:1821` | 15 | 13 | 6 | 6 | 2 | 645.5 | 53.86 |
| [`mlc.compiler._file_stem`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-file-stem-inline-function-file-stem-path-mlc-compiler-ml-424489790) | `mlc/compiler.ml:1216` | 13 | 11 | 5 | 7 | 3 | 366.61 | 57.07 |
| [`mlc.compiler._filter_non_import_stmts`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-filter-non-import-stmts-function-filter-non-import-stmts-program-mlc-compiler-ml-245481808) | `mlc/compiler.ml:3224` | 14 | 14 | 5 | 5 | 2 | 595 | 54.9 |
| [`mlc.compiler._find_main_name`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-find-main-name-function-find-main-name-state-mlc-compiler-ml-1439989011) | `mlc/compiler.ml:6061` | 10 | 7 | 7 | 7 | 2 | 423.73 | 58.85 |
| [`mlc.compiler._finish_module_mlo`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-finish-module-mlo-function-finish-module-mlo-tmp-dir-obj-index-module-file-entry-label-mod-cg-base-state-helper-union-module-obj-paths-b-mlc-compiler-ml-825171063) | `mlc/compiler.ml:7252` | 30 | 27 | 8 | 9 | 2 | 1686 | 44.11 |
| [`mlc.compiler._fresh_link_gc_limit_from_config`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-fresh-link-gc-limit-from-config-function-fresh-link-gc-limit-from-config-runtime-config-mlc-compiler-ml-1336064053) | `mlc/compiler.ml:3090` | 7 | 7 | 3 | 2 | 1 | 161.42 | 65.7 |
| [`mlc.compiler._front_body_contains_async`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-front-body-contains-async-function-front-body-contains-async-body-mlc-compiler-ml-1702280268) | `mlc/compiler.ml:2500` | 7 | 6 | 5 | 5 | 2 | 256.76 | 64.02 |
| [`mlc.compiler._front_node_contains_async`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-front-node-contains-async-function-front-node-contains-async-node-mlc-compiler-ml-125579356) | `mlc/compiler.ml:2510` | 40 | 36 | 25 | 44 | 4 | 1952.77 | 38.65 |
| [`mlc.compiler._get_emit_mode`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-emit-mode-function-get-emit-mode-args-mlc-compiler-ml-1215250171) | `mlc/compiler.ml:595` | 22 | 19 | 10 | 14 | 3 | 820.99 | 48.97 |
| [`mlc.compiler._get_flag_value`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-flag-value-function-get-flag-value-args-flag-mlc-compiler-ml-1164071017) | `mlc/compiler.ml:581` | 11 | 8 | 4 | 6 | 3 | 266.89 | 59.76 |
| [`mlc.compiler._get_max_errors`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-max-errors-function-get-max-errors-args-mlc-compiler-ml-1184557171) | `mlc/compiler.ml:2750` | 14 | 10 | 5 | 10 | 4 | 338.43 | 56.61 |
| [`mlc.compiler._get_self_max_errors`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-self-max-errors-function-get-self-max-errors-args-mlc-compiler-ml-837337519) | `mlc/compiler.ml:2733` | 14 | 10 | 5 | 10 | 4 | 338.43 | 56.61 |
| [`mlc.compiler._get_subsystem`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-subsystem-function-get-subsystem-args-mlc-compiler-ml-289457571) | `mlc/compiler.ml:3113` | 11 | 8 | 4 | 6 | 3 | 323.33 | 59.17 |
| [`mlc.compiler._get_syntax`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-syntax-function-get-syntax-args-mlc-compiler-ml-1912349) | `mlc/compiler.ml:621` | 20 | 16 | 8 | 12 | 3 | 612.02 | 51.03 |
| [`mlc.compiler._get_target`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-get-target-function-get-target-args-mlc-compiler-ml-1708391121) | `mlc/compiler.ml:3872` | 15 | 15 | 10 | 18 | 3 | 661.6 | 53.25 |
| [`mlc.compiler._has_flag`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-has-flag-function-has-flag-args-flag-mlc-compiler-ml-967893053) | `mlc/compiler.ml:2723` | 7 | 6 | 4 | 4 | 2 | 222.91 | 64.59 |
| [`mlc.compiler._heap_probe`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-heap-probe-function-heap-probe-tag-mlc-compiler-ml-1444294572) | `mlc/compiler.ml:6578` | 7 | 7 | 3 | 2 | 1 | 345 | 63.39 |
| [`mlc.compiler._hex_u32_fixed`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-hex-u32-fixed-function-hex-u32-fixed-value-mlc-compiler-ml-92299427) | `mlc/compiler.ml:8325` | 11 | 8 | 2 | 1 | 1 | 228.23 | 60.5 |
| [`mlc.compiler._imports_to_pe_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-imports-to-pe-imports-function-imports-to-pe-imports-imports-mlc-compiler-ml-900684606) | `mlc/compiler.ml:3314` | 23 | 24 | 11 | 20 | 3 | 1173.92 | 47.32 |
| [`mlc.compiler._is_abs_path`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-is-abs-path-inline-function-is-abs-path-p-mlc-compiler-ml-1545033215) | `mlc/compiler.ml:1158` | 7 | 9 | 10 | 9 | 1 | 456.7 | 61.6 |
| [`mlc.compiler._is_constexpr_binary`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-is-constexpr-binary-function-is-constexpr-binary-op-mlc-compiler-ml-137385609) | `mlc/compiler.ml:1705` | 3 | 1 | 1 | 0 | 0 | 399.01 | 71.25 |
| [`mlc.compiler._is_constexpr_expr`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-is-constexpr-expr-function-is-constexpr-expr-expr-mlc-compiler-ml-1370891045) | `mlc/compiler.ml:1726` | 16 | 18 | 11 | 12 | 2 | 764.26 | 52.07 |
| [`mlc.compiler._is_constexpr_unary`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-is-constexpr-unary-function-is-constexpr-unary-op-mlc-compiler-ml-1449472673) | `mlc/compiler.ml:1699` | 3 | 1 | 1 | 0 | 0 | 68.11 | 76.62 |
| [`mlc.compiler._is_decl_stmt`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-is-decl-stmt-function-is-decl-stmt-st-mlc-compiler-ml-829712851) | `mlc/compiler.ml:1745` | 5 | 4 | 2 | 1 | 1 | 356.7 | 66.61 |
| [`mlc.compiler._is_internal_helper_label_local`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-is-internal-helper-label-local-function-is-internal-helper-label-local-lbl-mlc-compiler-ml-1847962924) | `mlc/compiler.ml:6090` | 9 | 13 | 7 | 6 | 1 | 370.13 | 60.26 |
| [`mlc.compiler._label_get`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-label-get-function-label-get-arr-key-defaultv-mlc-compiler-ml-1399089917) | `mlc/compiler.ml:3247` | 13 | 11 | 7 | 9 | 3 | 462.96 | 56.09 |
| [`mlc.compiler._label_get_chunked`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-label-get-chunked-function-label-get-chunked-chunks-tail-key-defaultv-mlc-compiler-ml-328574482) | `mlc/compiler.ml:3279` | 32 | 24 | 16 | 36 | 6 | 1088.78 | 43.75 |
| [`mlc.compiler._label_key`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-label-key-function-label-key-name-mlc-compiler-ml-1561260305) | `mlc/compiler.ml:5568` | 5 | 4 | 2 | 1 | 1 | 91.38 | 70.75 |
| [`mlc.compiler._label_lookup_fallback`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-label-lookup-fallback-function-label-lookup-fallback-labels-name-defaultv-mlc-compiler-ml-1302650439) | `mlc/compiler.ml:4851` | 26 | 21 | 17 | 32 | 4 | 1136.81 | 45.45 |
| [`mlc.compiler._label_set`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-label-set-function-label-set-arr-key-value-mlc-compiler-ml-605281853) | `mlc/compiler.ml:3263` | 13 | 9 | 6 | 8 | 3 | 474.17 | 56.16 |
| [`mlc.compiler._last_segment_after_dot`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-last-segment-after-dot-inline-function-last-segment-after-dot-txt-mlc-compiler-ml-172396209) | `mlc/compiler.ml:866` | 11 | 8 | 4 | 4 | 2 | 351.75 | 58.92 |
| [`mlc.compiler._library_image_exports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-library-image-exports-function-library-image-exports-state-mlc-compiler-ml-628394303) | `mlc/compiler.ml:7294` | 13 | 14 | 8 | 10 | 2 | 765.1 | 54.43 |
| [`mlc.compiler._link_build_label_maps`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-build-label-maps-function-link-build-label-maps-patch-file-recs-text-rva-rdata-rva-data-rva-bss-rva-include-private-dump-mlc-compiler-ml-2070833041) | `mlc/compiler.ml:6705` | 94 | 78 | 37 | 85 | 6 | 5384.85 | 25.86 |
| [`mlc.compiler._link_direct_patch_target`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-direct-patch-target-function-link-direct-patch-target-label-map-obj-index-map-source-obj-map-source-obj-prefix-target-mlc-compiler-ml-451365211) | `mlc/compiler.ml:5692` | 9 | 5 | 4 | 4 | 2 | 361.93 | 60.73 |
| [`mlc.compiler._link_local_labels_get`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-local-labels-get-function-link-local-labels-get-local-label-map-local-labels-target-mlc-compiler-ml-1347228779) | `mlc/compiler.ml:5595` | 5 | 4 | 3 | 2 | 1 | 216.22 | 68 |
| [`mlc.compiler._link_local_patch_target`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-local-patch-target-function-link-local-patch-target-src-patch-target-mlc-compiler-ml-1611963866) | `mlc/compiler.ml:5603` | 10 | 12 | 8 | 7 | 1 | 554.53 | 57.9 |
| [`mlc.compiler._link_mlo_elf_sections`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-mlo-elf-sections-function-link-mlo-elf-sections-obj-paths-output-exe-text-buf-rdata-buf-data-buf-bss-size-patch-file-recs-imports-mlc-compiler-ml-1754053968) | `mlc/compiler.ml:6819` | 76 | 60 | 22 | 28 | 3 | 4304.36 | 30.57 |
| [`mlc.compiler._link_mlo_files`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-mlo-files-function-link-mlo-files-obj-paths-output-exe-subsystem-version-metadata-mlc-compiler-ml-1802901844) | `mlc/compiler.ml:6901` | 233 | 216 | 58 | 91 | 4 | 15030.36 | 11.31 |
| [`mlc.compiler._link_obj_dir_in_fresh_process`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-obj-dir-in-fresh-process-function-link-obj-dir-in-fresh-process-input-ml-obj-dir-output-exe-subsystem-runtime-config-syntax-auto-mlc-compiler-ml-1650376242) | `mlc/compiler.ml:7200` | 40 | 27 | 10 | 9 | 1 | 1207.41 | 42.13 |
| [`mlc.compiler._link_obj_label_list_get`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-obj-label-list-get-function-link-obj-label-list-get-obj-index-lists-name-defaultv-mlc-compiler-ml-1422148126) | `mlc/compiler.ml:4951` | 14 | 14 | 13 | 15 | 3 | 911.65 | 52.53 |
| [`mlc.compiler._link_obj_label_list_set`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-obj-label-list-set-function-link-obj-label-list-set-obj-index-lists-name-value-mlc-compiler-ml-1415819144) | `mlc/compiler.ml:4936` | 12 | 11 | 5 | 4 | 1 | 506.65 | 56.85 |
| [`mlc.compiler._link_obj_label_map_get`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-obj-label-map-get-function-link-obj-label-map-get-obj-index-map-name-defaultv-mlc-compiler-ml-219458575) | `mlc/compiler.ml:4926` | 7 | 7 | 5 | 4 | 1 | 338.58 | 63.18 |
| [`mlc.compiler._link_obj_label_map_set`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-obj-label-map-set-function-link-obj-label-map-set-obj-index-map-name-value-mlc-compiler-ml-802697151) | `mlc/compiler.ml:4911` | 12 | 11 | 4 | 3 | 1 | 430 | 57.48 |
| [`mlc.compiler._link_rec_labels_lookup`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-rec-labels-lookup-function-link-rec-labels-lookup-recs-text-rva-rdata-rva-data-rva-bss-rva-name-defaultv-mlc-compiler-ml-728873654) | `mlc/compiler.ml:4968` | 72 | 63 | 36 | 78 | 4 | 3471.8 | 29.85 |
| [`mlc.compiler._link_resolve_patch_target`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-resolve-patch-target-function-link-resolve-patch-target-label-map-obj-index-map-obj-index-lists-local-label-map-local-labels-labels-link-patch-recs-text-rva-rdata-rva-data-rva-bss-rva-src-patch-target-mlc-compiler-ml-119289233) | `mlc/compiler.ml:5631` | 37 | 36 | 27 | 34 | 2 | 2405.73 | 38.48 |
| [`mlc.compiler._link_resolve_patch_target_cached`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-resolve-patch-target-cached-function-link-resolve-patch-target-cached-label-map-target-cache-obj-index-map-obj-index-lists-local-label-map-local-labels-labels-link-patch-recs-text-rva-rdata-rva-data-rva-bss-rva-src-patch-target-mlc-compiler-ml-1474262157) | `mlc/compiler.ml:5675` | 13 | 9 | 5 | 4 | 1 | 776.49 | 54.79 |
| [`mlc.compiler._link_resolve_target`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-resolve-target-function-link-resolve-target-label-map-labels-link-patch-recs-text-rva-rdata-rva-data-rva-bss-rva-target-mlc-compiler-ml-1812062059) | `mlc/compiler.ml:5576` | 16 | 10 | 9 | 10 | 2 | 840.38 | 52.05 |
| [`mlc.compiler._link_should_use_fresh_process`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-should-use-fresh-process-function-link-should-use-fresh-process-obj-paths-mlc-compiler-ml-253646810) | `mlc/compiler.ml:7193` | 4 | 3 | 2 | 1 | 1 | 104 | 72.47 |
| [`mlc.compiler._link_target_obj_index`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-target-obj-index-function-link-target-obj-index-name-mlc-compiler-ml-1406105421) | `mlc/compiler.ml:4880` | 6 | 6 | 5 | 4 | 1 | 348.39 | 64.55 |
| [`mlc.compiler._link_target_obj_index_num`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-target-obj-index-num-function-link-target-obj-index-num-name-mlc-compiler-ml-369823433) | `mlc/compiler.ml:4889` | 19 | 18 | 11 | 14 | 3 | 789.87 | 50.34 |
| [`mlc.compiler._link_target_prefers_global`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-target-prefers-global-function-link-target-prefers-global-target-mlc-compiler-ml-47347529) | `mlc/compiler.ml:5616` | 12 | 19 | 11 | 10 | 1 | 665.54 | 55.21 |
| [`mlc.compiler._load_program_for_codegen`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-load-program-for-codegen-function-load-program-for-codegen-entry-include-dirs-keep-going-max-errors-syntax-auto-capture-native-metadata-false-mlc-compiler-ml-1118813374) | `mlc/compiler.ml:6602` | 86 | 75 | 28 | 40 | 3 | 4934.86 | 28.17 |
| [`mlc.compiler._make_linux_output_executable`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-make-linux-output-executable-function-make-linux-output-executable-path-mlc-compiler-ml-511131019) | `mlc/compiler.ml:1101` | 3 | 1 | 1 | 0 | 0 | 27 | 79.44 |
| [`mlc.compiler._merge_array_chunks_balanced`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-merge-array-chunks-balanced-function-merge-array-chunks-balanced-chunks-mlc-compiler-ml-556259610) | `mlc/compiler.ml:3241` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.compiler._merge_string_arrays`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-merge-string-arrays-function-merge-string-arrays-dst-src-mlc-compiler-ml-1197263937) | `mlc/compiler.ml:6074` | 13 | 12 | 7 | 8 | 2 | 492.41 | 55.91 |
| [`mlc.compiler._mlo_align_down8`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-align-down8-function-mlo-align-down8-value-mlc-compiler-ml-1922818819) | `mlc/compiler.ml:3979` | 5 | 4 | 3 | 2 | 1 | 146.95 | 69.17 |
| [`mlc.compiler._mlo_bp_bytes`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-bytes-function-mlo-bp-bytes-bp-b-mlc-compiler-ml-1512682124) | `mlc/compiler.ml:4288` | 6 | 5 | 2 | 1 | 1 | 202.05 | 66.61 |
| [`mlc.compiler._mlo_bp_push`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-push-function-mlo-bp-push-bp-b-mlc-compiler-ml-1054535656) | `mlc/compiler.ml:4275` | 4 | 3 | 3 | 2 | 1 | 162.52 | 70.98 |
| [`mlc.compiler._mlo_bp_string`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-string-function-mlo-bp-string-bp-text-mlc-compiler-ml-2097234175) | `mlc/compiler.ml:4297` | 5 | 4 | 2 | 1 | 1 | 184.48 | 68.62 |
| [`mlc.compiler._mlo_bp_u32`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-u32-function-mlo-bp-u32-bp-as-struct-value-as-int-returns-struct-mlc-compiler-ml-1462241957) | `mlc/compiler.ml:4282` | 3 | 1 | 1 | 0 | 0 | 96 | 75.58 |
| [`mlc.compiler._mlo_bp_write_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-write-imports-function-mlo-bp-write-imports-bp-imports-mlc-compiler-ml-865796838) | `mlc/compiler.ml:4385` | 26 | 22 | 10 | 22 | 4 | 939.38 | 46.97 |
| [`mlc.compiler._mlo_bp_write_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-write-labels-function-mlo-bp-write-labels-bp-labels-mlc-compiler-ml-1770535327) | `mlc/compiler.ml:4305` | 18 | 14 | 5 | 7 | 3 | 578.25 | 52.6 |
| [`mlc.compiler._mlo_bp_write_native_patch`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-write-native-patch-function-mlo-bp-write-native-patch-bp-pt-as-mlopatch-mlc-compiler-ml-128329474) | `mlc/compiler.ml:4366` | 14 | 11 | 4 | 3 | 1 | 515.24 | 55.47 |
| [`mlc.compiler._mlo_bp_write_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-bp-write-patches-function-mlo-bp-write-patches-bp-patches-mlc-compiler-ml-1687164426) | `mlc/compiler.ml:4326` | 34 | 28 | 9 | 17 | 3 | 1238.67 | 43.72 |
| [`mlc.compiler._mlo_elf_dynamic_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-elf-dynamic-imports-function-mlo-elf-dynamic-imports-imports-mlc-compiler-ml-1468829190) | `mlc/compiler.ml:3815` | 51 | 49 | 27 | 43 | 3 | 2914.98 | 34.86 |
| [`mlc.compiler._mlo_elf_import_records`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-elf-import-records-function-mlo-elf-import-records-dynamic-imports-mlc-compiler-ml-1392172932) | `mlc/compiler.ml:3792` | 17 | 18 | 10 | 12 | 2 | 926.43 | 51.04 |
| [`mlc.compiler._mlo_exported_text_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-exported-text-labels-function-mlo-exported-text-labels-asm-labels-entry-label-rdata-patches-data-patches-mlc-compiler-ml-519380520) | `mlc/compiler.ml:3708` | 32 | 32 | 16 | 30 | 3 | 1728 | 42.35 |
| [`mlc.compiler._mlo_from_sparse_state_delta`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-from-sparse-state-delta-function-mlo-from-sparse-state-delta-kind-module-file-entry-label-st-base-state-mlc-compiler-ml-1604485930) | `mlc/compiler.ml:4099` | 12 | 11 | 5 | 4 | 1 | 574.48 | 56.47 |
| [`mlc.compiler._mlo_from_state`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-from-state-function-mlo-from-state-kind-module-file-entry-label-st-mlc-compiler-ml-1965939219) | `mlc/compiler.ml:3592` | 59 | 35 | 9 | 10 | 2 | 2253.43 | 36.68 |
| [`mlc.compiler._mlo_from_state_delta`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-from-state-delta-function-mlo-from-state-delta-kind-module-file-entry-label-st-base-state-mlc-compiler-ml-743819148) | `mlc/compiler.ml:4021` | 67 | 60 | 18 | 29 | 4 | 4417.97 | 32.22 |
| [`mlc.compiler._mlo_import_get_funcs`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-import-get-funcs-function-mlo-import-get-funcs-imports-dll-mlc-compiler-ml-1713904010) | `mlc/compiler.ml:3382` | 11 | 12 | 8 | 10 | 2 | 520 | 57.19 |
| [`mlc.compiler._mlo_import_set_funcs`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-import-set-funcs-function-mlo-import-set-funcs-imports-dll-funcs-mlc-compiler-ml-1224324127) | `mlc/compiler.ml:3396` | 14 | 11 | 7 | 11 | 3 | 544.36 | 54.9 |
| [`mlc.compiler._mlo_imports_from_state`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-imports-from-state-function-mlo-imports-from-state-imports-mlc-compiler-ml-117809312) | `mlc/compiler.ml:3559` | 16 | 16 | 8 | 16 | 3 | 711.79 | 52.69 |
| [`mlc.compiler._mlo_is_exported_text_label`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-is-exported-text-label-function-mlo-is-exported-text-label-name-entry-label-required-targets-mlc-compiler-ml-985551130) | `mlc/compiler.ml:3694` | 11 | 13 | 12 | 12 | 2 | 550 | 56.48 |
| [`mlc.compiler._mlo_is_shared_runtime_data_label`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-is-shared-runtime-data-label-function-mlo-is-shared-runtime-data-label-name-mlc-compiler-ml-1586034127) | `mlc/compiler.ml:4133` | 12 | 19 | 15 | 14 | 1 | 634.14 | 54.82 |
| [`mlc.compiler._mlo_label_count`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-label-count-function-mlo-label-count-labels-mlc-compiler-ml-954472133) | `mlc/compiler.ml:4214` | 4 | 3 | 2 | 1 | 1 | 91.38 | 72.87 |
| [`mlc.compiler._mlo_label_counts`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-label-counts-function-mlo-label-counts-obj-mlc-compiler-ml-1025075401) | `mlc/compiler.ml:5454` | 22 | 17 | 9 | 17 | 4 | 914.3 | 48.77 |
| [`mlc.compiler._mlo_label_map_add`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-label-map-add-function-mlo-label-map-add-mapv-old-name-new-name-mlc-compiler-ml-1461943887) | `mlc/compiler.ml:4164` | 4 | 3 | 4 | 3 | 1 | 162.63 | 70.85 |
| [`mlc.compiler._mlo_label_name_at`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-label-name-at-function-mlo-label-name-at-labels-offset-mlc-compiler-ml-389508652) | `mlc/compiler.ml:3890` | 11 | 9 | 7 | 8 | 2 | 439.44 | 57.84 |
| [`mlc.compiler._mlo_labels_after`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-labels-after-function-mlo-labels-after-labels-prefix-off-mlc-compiler-ml-1247578143) | `mlc/compiler.ml:3660` | 12 | 10 | 7 | 11 | 3 | 622.38 | 55.95 |
| [`mlc.compiler._mlo_labels_after_cut`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-labels-after-cut-function-mlo-labels-after-cut-labels-min-off-cut-off-mlc-compiler-ml-1494665179) | `mlc/compiler.ml:3987` | 12 | 10 | 7 | 11 | 3 | 637.05 | 55.88 |
| [`mlc.compiler._mlo_labels_from_arr`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-labels-from-arr-function-mlo-labels-from-arr-arr-mlc-compiler-ml-1353576965) | `mlc/compiler.ml:3441` | 21 | 18 | 8 | 17 | 4 | 836.59 | 49.62 |
| [`mlc.compiler._mlo_labels_from_asm_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-labels-from-asm-labels-function-mlo-labels-from-asm-labels-arr-mlc-compiler-ml-876071085) | `mlc/compiler.ml:3465` | 21 | 18 | 8 | 17 | 4 | 836.59 | 49.62 |
| [`mlc.compiler._mlo_merge_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-merge-imports-function-mlo-merge-imports-dst-src-mlc-compiler-ml-1597348397) | `mlc/compiler.ml:3413` | 25 | 25 | 14 | 25 | 4 | 1148.9 | 46.19 |
| [`mlc.compiler._mlo_namespace_object`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-namespace-object-function-mlo-namespace-object-obj-prefix-preserve-public-mlc-compiler-ml-2093183111) | `mlc/compiler.ml:4221` | 25 | 26 | 5 | 4 | 1 | 1484.33 | 46.63 |
| [`mlc.compiler._mlo_patches_after`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-patches-after-function-mlo-patches-after-patches-prefix-off-mlc-compiler-ml-1269989564) | `mlc/compiler.ml:3675` | 16 | 15 | 11 | 17 | 3 | 874.8 | 51.65 |
| [`mlc.compiler._mlo_patches_after_cut`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-patches-after-cut-function-mlo-patches-after-cut-patches-min-off-cut-off-mlc-compiler-ml-1279546186) | `mlc/compiler.ml:4002` | 16 | 15 | 11 | 17 | 3 | 890.57 | 51.6 |
| [`mlc.compiler._mlo_patches_from_asm`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-patches-from-asm-function-mlo-patches-from-asm-arr-label-pos-map-text-buf-mlc-compiler-ml-1454512896) | `mlc/compiler.ml:3489` | 38 | 30 | 19 | 35 | 4 | 2029.42 | 39.82 |
| [`mlc.compiler._mlo_patches_from_data`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-patches-from-data-function-mlo-patches-from-data-arr-mlc-compiler-ml-1735370677) | `mlc/compiler.ml:3534` | 22 | 19 | 11 | 20 | 4 | 987 | 48.27 |
| [`mlc.compiler._mlo_preserve_module_label`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-preserve-module-label-function-mlo-preserve-module-label-name-mlc-compiler-ml-1696765693) | `mlc/compiler.ml:4115` | 15 | 25 | 14 | 13 | 1 | 770.38 | 52.25 |
| [`mlc.compiler._mlo_rdata_alias_map`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-rdata-alias-map-function-mlo-rdata-alias-map-labels-base-labels-prefix-off-mlc-compiler-ml-850361702) | `mlc/compiler.ml:3904` | 16 | 16 | 10 | 13 | 2 | 766.53 | 52.19 |
| [`mlc.compiler._mlo_read_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-read-imports-function-mlo-read-imports-rd-mlc-compiler-ml-1640456904) | `mlc/compiler.ml:4704` | 30 | 28 | 9 | 22 | 5 | 1153.96 | 45.13 |
| [`mlc.compiler._mlo_read_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-read-labels-function-mlo-read-labels-rd-mlc-compiler-ml-237931306) | `mlc/compiler.ml:4632` | 21 | 20 | 6 | 10 | 3 | 782.24 | 50.09 |
| [`mlc.compiler._mlo_read_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-read-patches-function-mlo-read-patches-rd-version-mlc-compiler-ml-878001772) | `mlc/compiler.ml:4656` | 45 | 45 | 13 | 40 | 5 | 1712.49 | 39.55 |
| [`mlc.compiler._mlo_rename_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-rename-labels-function-mlo-rename-labels-labels-prefix-preserve-public-label-map-mlc-compiler-ml-1844507524) | `mlc/compiler.ml:4171` | 15 | 16 | 8 | 10 | 2 | 729.11 | 53.22 |
| [`mlc.compiler._mlo_rename_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-rename-patches-function-mlo-rename-patches-patches-label-map-mlc-compiler-ml-169494085) | `mlc/compiler.ml:4189` | 22 | 24 | 10 | 16 | 3 | 1128.81 | 48 |
| [`mlc.compiler._mlo_resolve_rdata_alias_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-resolve-rdata-alias-patches-function-mlo-resolve-rdata-alias-patches-patches-rb-mlc-compiler-ml-781016918) | `mlc/compiler.ml:3923` | 22 | 21 | 11 | 16 | 3 | 1094.91 | 47.96 |
| [`mlc.compiler._mlo_scan_label_counts`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-scan-label-counts-function-mlo-scan-label-counts-rd-mlc-compiler-ml-739012686) | `mlc/compiler.ml:5323` | 32 | 30 | 13 | 26 | 4 | 1534.05 | 43.11 |
| [`mlc.compiler._mlo_skip_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-skip-labels-function-mlo-skip-labels-rd-mlc-compiler-ml-345885774) | `mlc/compiler.ml:5263` | 17 | 16 | 6 | 10 | 3 | 485.54 | 53.54 |
| [`mlc.compiler._mlo_skip_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-skip-patches-function-mlo-skip-patches-rd-version-mlc-compiler-ml-1789404426) | `mlc/compiler.ml:5283` | 37 | 37 | 13 | 40 | 5 | 1192.96 | 42.5 |
| [`mlc.compiler._mlo_sort_rank`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-sort-rank-function-mlo-sort-rank-name-mlc-compiler-ml-1514524973) | `mlc/compiler.ml:5170` | 17 | 16 | 7 | 7 | 2 | 528.45 | 53.15 |
| [`mlc.compiler._mlo_state_checkpoint`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-state-checkpoint-function-mlo-state-checkpoint-st-mlc-compiler-ml-381999345) | `mlc/compiler.ml:3948` | 28 | 26 | 9 | 12 | 2 | 1251.12 | 45.53 |
| [`mlc.compiler._mlo_strip_shared_runtime_data_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-strip-shared-runtime-data-labels-function-mlo-strip-shared-runtime-data-labels-labels-mlc-compiler-ml-204408577) | `mlc/compiler.ml:4148` | 13 | 11 | 6 | 10 | 3 | 510.91 | 55.93 |
| [`mlc.compiler._mlo_write_handle_all`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-handle-all-function-mlo-write-handle-all-handle-input-count-mlc-compiler-ml-1377244467) | `mlc/compiler.ml:4488` | 14 | 13 | 6 | 7 | 2 | 507.8 | 55.25 |
| [`mlc.compiler._mlo_write_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-imports-function-mlo-write-imports-ob-imports-mlc-compiler-ml-1659589699) | `mlc/compiler.ml:4447` | 26 | 22 | 10 | 22 | 4 | 939.38 | 46.97 |
| [`mlc.compiler._mlo_write_labels`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-labels-function-mlo-write-labels-ob-labels-mlc-compiler-ml-2107975812) | `mlc/compiler.ml:4254` | 18 | 14 | 5 | 7 | 3 | 578.25 | 52.6 |
| [`mlc.compiler._mlo_write_pages_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-pages-file-function-mlo-write-pages-file-path-bp-mlc-compiler-ml-1707510849) | `mlc/compiler.ml:4510` | 4 | 3 | 2 | 1 | 1 | 151.27 | 71.34 |
| [`mlc.compiler._mlo_write_patches`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-patches-function-mlo-write-patches-ob-patches-mlc-compiler-ml-1835208615) | `mlc/compiler.ml:4414` | 30 | 25 | 8 | 14 | 3 | 1130.1 | 45.32 |
| [`mlc.compiler._mlo_write_scratch_buffer`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-scratch-buffer-function-mlo-write-scratch-buffer-mlc-compiler-ml-634194338) | `mlc/compiler.ml:4476` | 7 | 4 | 3 | 2 | 1 | 151.27 | 65.9 |
| [`mlc.compiler._mlo_write_segments_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-mlo-write-segments-file-function-mlo-write-segments-file-path-segments-mlc-compiler-ml-1610348959) | `mlc/compiler.ml:4517` | 53 | 46 | 21 | 45 | 4 | 2163.89 | 36.21 |
| [`mlc.compiler._module_get_package`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-module-get-package-function-module-get-package-modules-path-mlc-compiler-ml-1680995644) | `mlc/compiler.ml:1527` | 15 | 12 | 6 | 7 | 2 | 512.93 | 54.56 |
| [`mlc.compiler._module_init_rec_for_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-module-init-rec-for-file-function-module-init-rec-for-file-module-init-recs-module-file-mlc-compiler-ml-1206492218) | `mlc/compiler.ml:6049` | 9 | 9 | 7 | 8 | 2 | 425 | 59.84 |
| [`mlc.compiler._module_set_package`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-module-set-package-function-module-set-package-modules-path-package-name-mlc-compiler-ml-1273017774) | `mlc/compiler.ml:1545` | 16 | 10 | 5 | 5 | 2 | 554.53 | 53.85 |
| [`mlc.compiler._module_visit`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-module-visit-function-module-visit-path-entry-path-include-dirs-stack-visited-modules-aliases-parsed-modules-diags-keep-going-max-errors-entry-syntax-auto-mlc-compiler-ml-1050872010) | `mlc/compiler.ml:2240` | 231 | 162 | 82 | 201 | 8 | 12688.49 | 8.68 |
| [`mlc.compiler._module_visit_native`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-module-visit-native-function-module-visit-native-path-entry-path-include-dirs-stack-visited-modules-aliases-parsed-modules-diags-keep-going-max-errors-entry-syntax-mlc-compiler-ml-618785224) | `mlc/compiler.ml:2138` | 99 | 87 | 27 | 42 | 3 | 7257.89 | 25.8 |
| [`mlc.compiler._monolithic_label_rva`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-monolithic-label-rva-function-monolithic-label-rva-st-iat-label-map-bss-label-map-text-rva-rdata-rva-data-rva-bss-rva-name-mlc-compiler-ml-963077817) | `mlc/compiler.ml:3768` | 19 | 19 | 18 | 20 | 2 | 1424.91 | 47.6 |
| [`mlc.compiler._native_capture_source`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-native-capture-source-function-native-capture-source-module-mlc-compiler-ml-886326868) | `mlc/compiler.ml:2106` | 7 | 7 | 3 | 2 | 1 | 284.98 | 63.97 |
| [`mlc.compiler._native_finish_output`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-native-finish-output-function-native-finish-output-output-path-snapshot-manifest-imports-mlc-compiler-ml-109342170) | `mlc/compiler.ml:7556` | 30 | 31 | 10 | 17 | 3 | 1573.33 | 44.05 |
| [`mlc.compiler._native_library_path`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-native-library-path-function-native-library-path-path-mlc-compiler-ml-953940517) | `mlc/compiler.ml:2068` | 4 | 2 | 1 | 0 | 0 | 134.89 | 71.82 |
| [`mlc.compiler._native_library_snapshot`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-native-library-snapshot-function-native-library-snapshot-load-mlc-compiler-ml-2106556632) | `mlc/compiler.ml:7538` | 12 | 11 | 4 | 3 | 1 | 941.62 | 55.1 |
| [`mlc.compiler._native_register_sources`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-native-register-sources-function-native-register-sources-mlc-compiler-ml-16869780) | `mlc/compiler.ml:2116` | 19 | 15 | 7 | 11 | 3 | 907.59 | 50.45 |
| [`mlc.compiler._native_source_id`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-native-source-id-function-native-source-id-path-package-name-mlc-compiler-ml-1223553907) | `mlc/compiler.ml:2075` | 26 | 22 | 10 | 14 | 3 | 1160.91 | 46.33 |
| [`mlc.compiler._node_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-node-file-inline-function-node-file-st-fallback-mlc-compiler-ml-1013201426) | `mlc/compiler.ml:1506` | 6 | 3 | 3 | 2 | 1 | 148.68 | 67.41 |
| [`mlc.compiler._node_pos`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-node-pos-inline-function-node-pos-st-mlc-compiler-ml-1797920714) | `mlc/compiler.ml:1498` | 5 | 5 | 3 | 2 | 1 | 158.46 | 68.95 |
| [`mlc.compiler._objbuf_bytes`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objbuf-bytes-function-objbuf-bytes-ob-b-mlc-compiler-ml-1520772709) | `mlc/compiler.ml:1362` | 5 | 4 | 2 | 1 | 1 | 185.84 | 68.6 |
| [`mlc.compiler._objbuf_finish`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objbuf-finish-function-objbuf-finish-ob-mlc-compiler-ml-1114479623) | `mlc/compiler.ml:1378` | 14 | 11 | 5 | 7 | 3 | 539.11 | 55.2 |
| [`mlc.compiler._objbuf_new`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objbuf-new-function-objbuf-new-mlc-compiler-ml-35563964) | `mlc/compiler.ml:1341` | 3 | 1 | 1 | 0 | 0 | 66.61 | 76.69 |
| [`mlc.compiler._objbuf_push`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objbuf-push-function-objbuf-push-ob-b-mlc-compiler-ml-1571754415) | `mlc/compiler.ml:1347` | 6 | 5 | 3 | 2 | 1 | 260.06 | 65.71 |
| [`mlc.compiler._objbuf_string`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objbuf-string-function-objbuf-string-ob-text-mlc-compiler-ml-1085854178) | `mlc/compiler.ml:1370` | 5 | 4 | 2 | 1 | 1 | 161.42 | 69.02 |
| [`mlc.compiler._objbuf_u32`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objbuf-u32-function-objbuf-u32-ob-value-mlc-compiler-ml-1893406978) | `mlc/compiler.ml:1356` | 3 | 1 | 1 | 0 | 0 | 77.71 | 76.22 |
| [`mlc.compiler._objreader_copy_bytes_into`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-copy-bytes-into-function-objreader-copy-bytes-into-rd-destination-destination-offset-mlc-compiler-ml-101675532) | `mlc/compiler.ml:1479` | 16 | 15 | 11 | 10 | 1 | 877.38 | 51.65 |
| [`mlc.compiler._objreader_new`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-new-function-objreader-new-buf-mlc-compiler-ml-1966087975) | `mlc/compiler.ml:1395` | 3 | 1 | 1 | 0 | 0 | 71.7 | 76.47 |
| [`mlc.compiler._objreader_read_bytes`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-read-bytes-function-objreader-read-bytes-rd-mlc-compiler-ml-1133032730) | `mlc/compiler.ml:1422` | 16 | 14 | 7 | 6 | 1 | 792.81 | 52.49 |
| [`mlc.compiler._objreader_read_string`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-read-string-function-objreader-read-string-rd-mlc-compiler-ml-545749058) | `mlc/compiler.ml:1441` | 7 | 6 | 2 | 1 | 1 | 205.13 | 65.11 |
| [`mlc.compiler._objreader_read_u32`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-read-u32-function-objreader-read-u32-rd-mlc-compiler-ml-1003061300) | `mlc/compiler.ml:1404` | 15 | 11 | 5 | 4 | 1 | 764.32 | 53.48 |
| [`mlc.compiler._objreader_skip_bytes`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-skip-bytes-function-objreader-skip-bytes-rd-mlc-compiler-ml-1128000936) | `mlc/compiler.ml:1451` | 11 | 9 | 6 | 5 | 1 | 443.91 | 57.94 |
| [`mlc.compiler._objreader_skip_bytes_len`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-objreader-skip-bytes-len-function-objreader-skip-bytes-len-rd-mlc-compiler-ml-1405562828) | `mlc/compiler.ml:1465` | 11 | 9 | 6 | 5 | 1 | 464.08 | 57.8 |
| [`mlc.compiler._parse_size_text`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-parse-size-text-function-parse-size-text-txt-mlc-compiler-ml-699541748) | `mlc/compiler.ml:2778` | 32 | 31 | 20 | 20 | 2 | 1858.93 | 41.59 |
| [`mlc.compiler._parse_subsystem_value`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-parse-subsystem-value-function-parse-subsystem-value-v-mlc-compiler-ml-791604422) | `mlc/compiler.ml:3102` | 8 | 9 | 9 | 8 | 1 | 506.65 | 60.15 |
| [`mlc.compiler._parsed_module_get`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-parsed-module-get-function-parsed-module-get-parsed-modules-path-mlc-compiler-ml-2040243512) | `mlc/compiler.ml:2033` | 13 | 9 | 7 | 7 | 2 | 482.15 | 55.97 |
| [`mlc.compiler._parsed_module_set`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-parsed-module-set-function-parsed-module-set-parsed-modules-path-source-program-mlc-compiler-ml-759289937) | `mlc/compiler.ml:2049` | 16 | 10 | 7 | 12 | 4 | 696.48 | 52.89 |
| [`mlc.compiler._patch_triplets_for_link`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-patch-triplets-for-link-function-patch-triplets-for-link-patches-default-kind-mlc-compiler-ml-792962418) | `mlc/compiler.ml:5048` | 31 | 26 | 16 | 36 | 5 | 1409.95 | 43.26 |
| [`mlc.compiler._path_abspath`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-abspath-function-path-abspath-p-mlc-compiler-ml-1816170412) | `mlc/compiler.ml:988` | 11 | 10 | 7 | 6 | 1 | 399.01 | 58.13 |
| [`mlc.compiler._path_canon`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-canon-function-path-canon-p-mlc-compiler-ml-409939596) | `mlc/compiler.ml:888` | 54 | 47 | 23 | 44 | 5 | 2313.9 | 35.56 |
| [`mlc.compiler._path_eq`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-eq-inline-function-path-eq-a-b-mlc-compiler-ml-1481866142) | `mlc/compiler.ml:1138` | 4 | 3 | 2 | 1 | 1 | 113.3 | 72.21 |
| [`mlc.compiler._path_join`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-join-inline-function-path-join-a-b-mlc-compiler-ml-1842731202) | `mlc/compiler.ml:1184` | 9 | 8 | 8 | 7 | 1 | 378.92 | 60.05 |
| [`mlc.compiler._path_norm`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-norm-function-path-norm-p-mlc-compiler-ml-341681976) | `mlc/compiler.ml:978` | 3 | 1 | 1 | 0 | 0 | 58.81 | 77.07 |
| [`mlc.compiler._path_norm_cached`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-norm-cached-function-path-norm-cached-p-mlc-compiler-ml-1366494444) | `mlc/compiler.ml:1120` | 11 | 13 | 5 | 4 | 1 | 495.42 | 57.74 |
| [`mlc.compiler._path_to_package`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-path-to-package-function-path-to-package-rel-path-mlc-compiler-ml-210385537) | `mlc/compiler.ml:1628` | 38 | 33 | 15 | 19 | 3 | 1836 | 40.67 |
| [`mlc.compiler._print_diag`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-print-diag-function-print-diag-d-entry-path-syntax-auto-mlc-compiler-ml-1942932580) | `mlc/compiler.ml:2669` | 24 | 24 | 11 | 12 | 2 | 1049.76 | 47.26 |
| [`mlc.compiler._progress_link`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-progress-link-function-progress-link-msg-mlc-compiler-ml-1776810627) | `mlc/compiler.ml:817` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.compiler._progress_obj`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-progress-obj-function-progress-obj-msg-mlc-compiler-ml-1590633327) | `mlc/compiler.ml:811` | 3 | 1 | 1 | 0 | 0 | 34.87 | 78.66 |
| [`mlc.compiler._progress_phase`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-progress-phase-function-progress-phase-msg-mlc-compiler-ml-445961155) | `mlc/compiler.ml:804` | 4 | 2 | 1 | 0 | 0 | 49.83 | 74.85 |
| [`mlc.compiler._read_mlo_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-read-mlo-file-function-read-mlo-file-path-mlc-compiler-ml-253951209) | `mlc/compiler.ml:4737` | 76 | 94 | 22 | 21 | 1 | 3788.33 | 30.96 |
| [`mlc.compiler._read_mlo_file_for_layout`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-read-mlo-file-for-layout-function-read-mlo-file-for-layout-path-mlc-compiler-ml-485790537) | `mlc/compiler.ml:5479` | 68 | 86 | 22 | 21 | 1 | 3402.99 | 32.34 |
| [`mlc.compiler._read_mlo_layout_scan`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-read-mlo-layout-scan-function-read-mlo-layout-scan-path-mlc-compiler-ml-67084131) | `mlc/compiler.ml:5358` | 60 | 73 | 19 | 20 | 2 | 2826 | 34.49 |
| [`mlc.compiler._read_pgo_calls`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-read-pgo-calls-function-read-pgo-calls-path-mlc-compiler-ml-1099475409) | `mlc/compiler.ml:2891` | 31 | 31 | 15 | 41 | 6 | 1540.13 | 43.13 |
| [`mlc.compiler._release_frontend_phase_arenas`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-release-frontend-phase-arenas-function-release-frontend-phase-arenas-mlc-compiler-ml-1853291156) | `mlc/compiler.ml:6590` | 7 | 5 | 1 | 0 | 0 | 101.58 | 67.38 |
| [`mlc.compiler._relpath_from_root`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-relpath-from-root-function-relpath-from-root-path-root-mlc-compiler-ml-2063510905) | `mlc/compiler.ml:1670` | 15 | 12 | 4 | 3 | 1 | 559.93 | 54.56 |
| [`mlc.compiler._resolve_import`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-resolve-import-function-resolve-import-requested-base-dir-include-dirs-module-name-mlc-compiler-ml-1083541847) | `mlc/compiler.ml:1866` | 77 | 66 | 28 | 68 | 6 | 3688.09 | 30.11 |
| [`mlc.compiler._resolve_import_cache_key`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-resolve-import-cache-key-function-resolve-import-cache-key-requested-base-dir-mlc-compiler-ml-2037318335) | `mlc/compiler.ml:1951` | 5 | 4 | 2 | 1 | 1 | 185.47 | 68.6 |
| [`mlc.compiler._resolve_import_cached`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-resolve-import-cached-function-resolve-import-cached-requested-base-dir-include-dirs-module-name-mlc-compiler-ml-601973265) | `mlc/compiler.ml:1963` | 11 | 12 | 5 | 4 | 1 | 593.88 | 57.19 |
| [`mlc.compiler._run_child_process`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-run-child-process-function-run-child-process-executable-args-mlc-compiler-ml-252036971) | `mlc/compiler.ml:1071` | 23 | 24 | 11 | 11 | 2 | 1231.55 | 47.18 |
| [`mlc.compiler._run_frontcheck`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-run-frontcheck-function-run-frontcheck-entry-include-dirs-keep-going-max-errors-syntax-auto-mlc-compiler-ml-1201384010) | `mlc/compiler.ml:2553` | 106 | 78 | 23 | 43 | 5 | 5776.4 | 26.39 |
| [`mlc.compiler._sanitize_fs_component`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-sanitize-fs-component-function-sanitize-fs-component-text-mlc-compiler-ml-1860839945) | `mlc/compiler.ml:1232` | 21 | 22 | 16 | 20 | 2 | 887.12 | 48.36 |
| [`mlc.compiler._section_has_payload`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-section-has-payload-function-section-has-payload-blob-labels-patches-size-hint-mlc-compiler-ml-507673919) | `mlc/compiler.ml:1316` | 7 | 9 | 9 | 8 | 1 | 403.48 | 62.11 |
| [`mlc.compiler._self_exe_path`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-self-exe-path-function-self-exe-path-mlc-compiler-ml-1093858620) | `mlc/compiler.ml:1009` | 5 | 4 | 2 | 1 | 1 | 110.36 | 70.18 |
| [`mlc.compiler._size_suffix_mul`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-size-suffix-mul-function-size-suffix-mul-ch-mlc-compiler-ml-536638073) | `mlc/compiler.ml:2767` | 8 | 11 | 15 | 14 | 1 | 500.37 | 59.38 |
| [`mlc.compiler._slice_used_bytes`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-slice-used-bytes-function-slice-used-bytes-buf-used-mlc-compiler-ml-1052477882) | `mlc/compiler.ml:3578` | 11 | 11 | 7 | 6 | 1 | 437.45 | 57.85 |
| [`mlc.compiler._sort_strings_inplace`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-sort-strings-inplace-function-sort-strings-inplace-items-mlc-compiler-ml-412098514) | `mlc/compiler.ml:5210` | 19 | 18 | 8 | 12 | 3 | 707.2 | 51.08 |
| [`mlc.compiler._split_imports_nonimports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-split-imports-nonimports-function-split-imports-nonimports-program-mlc-compiler-ml-582628644) | `mlc/compiler.ml:1839` | 24 | 17 | 6 | 8 | 3 | 927.89 | 48.31 |
| [`mlc.compiler._st_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-st-file-function-st-file-st-mlc-compiler-ml-1026336493) | `mlc/compiler.ml:3375` | 4 | 3 | 3 | 2 | 1 | 130.8 | 71.64 |
| [`mlc.compiler._stack_contains`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-stack-contains-function-stack-contains-stack-path-mlc-compiler-ml-611540415) | `mlc/compiler.ml:1979` | 8 | 6 | 3 | 3 | 2 | 187.3 | 63.98 |
| [`mlc.compiler._startsWith`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-startswith-inline-function-startswith-text-pref-mlc-compiler-ml-2058755977) | `mlc/compiler.ml:823` | 8 | 8 | 6 | 6 | 2 | 359.49 | 61.6 |
| [`mlc.compiler._stmt_is_import`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-stmt-is-import-function-stmt-is-import-st-mlc-compiler-ml-814118837) | `mlc/compiler.ml:3127` | 4 | 3 | 2 | 1 | 1 | 102.19 | 72.53 |
| [`mlc.compiler._string_leq`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-string-leq-function-string-leq-a-b-mlc-compiler-ml-1298070979) | `mlc/compiler.ml:5190` | 17 | 18 | 8 | 12 | 3 | 635.9 | 52.45 |
| [`mlc.compiler._subsystem_cli_name`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-subsystem-cli-name-function-subsystem-cli-name-subsystem-mlc-compiler-ml-1234191263) | `mlc/compiler.ml:7186` | 4 | 3 | 2 | 1 | 1 | 66.61 | 73.83 |
| [`mlc.compiler._target_emit_runtime`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-target-emit-runtime-function-target-emit-runtime-state-mlc-compiler-ml-1614469243) | `mlc/compiler.ml:9431` | 4 | 3 | 2 | 1 | 1 | 112 | 72.25 |
| [`mlc.compiler._target_emit_startup`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-target-emit-startup-function-target-emit-startup-state-mlc-compiler-ml-762123103) | `mlc/compiler.ml:9425` | 4 | 3 | 2 | 1 | 1 | 112 | 72.25 |
| [`mlc.compiler._target_prepare_imports`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-target-prepare-imports-function-target-prepare-imports-state-mlc-compiler-ml-1889762957) | `mlc/compiler.ml:9437` | 4 | 3 | 2 | 1 | 1 | 112 | 72.25 |
| [`mlc.compiler._tmp_obj_dir`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-tmp-obj-dir-function-tmp-obj-dir-output-exe-mlc-compiler-ml-1440771438) | `mlc/compiler.ml:1278` | 7 | 6 | 2 | 1 | 1 | 209.59 | 65.04 |
| [`mlc.compiler._tmp_obj_path`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-tmp-obj-path-function-tmp-obj-path-tmp-dir-index-module-path-kind-mlc-compiler-ml-1247524343) | `mlc/compiler.ml:1288` | 9 | 5 | 2 | 1 | 1 | 227.55 | 62.41 |
| [`mlc.compiler._to_int_or`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-to-int-or-inline-function-to-int-or-defv-text-mlc-compiler-ml-787562953) | `mlc/compiler.ml:880` | 5 | 4 | 2 | 1 | 1 | 125.1 | 69.8 |
| [`mlc.compiler._u32le_at`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-u32le-at-function-u32le-at-buf-off-mlc-compiler-ml-1095299402) | `mlc/compiler.ml:1333` | 5 | 5 | 5 | 4 | 1 | 416.15 | 65.74 |
| [`mlc.compiler._u64le_host_at`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-u64le-host-at-function-u64le-host-at-buf-offset-mlc-compiler-ml-1917120694) | `mlc/compiler.ml:1060` | 8 | 6 | 6 | 5 | 1 | 363.2 | 61.57 |
| [`mlc.compiler._usage`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-usage-function-usage-mlc-compiler-ml-562835044) | `mlc/compiler.ml:539` | 39 | 37 | 1 | 0 | 0 | 450.33 | 46.58 |
| [`mlc.compiler._validate_size_flags`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-validate-size-flags-function-validate-size-flags-args-mlc-compiler-ml-1229837971) | `mlc/compiler.ml:2818` | 19 | 13 | 10 | 14 | 3 | 593.88 | 51.34 |
| [`mlc.compiler._visited_add`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-visited-add-function-visited-add-visited-path-mlc-compiler-ml-1453632043) | `mlc/compiler.ml:2000` | 17 | 14 | 7 | 9 | 3 | 722.57 | 52.2 |
| [`mlc.compiler._visited_contains`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-visited-contains-function-visited-contains-path-mlc-compiler-ml-514826259) | `mlc/compiler.ml:1990` | 5 | 4 | 2 | 1 | 1 | 142.62 | 69.4 |
| [`mlc.compiler._visited_finish`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-visited-finish-function-visited-finish-visited-fallback-entry-mlc-compiler-ml-1473036643) | `mlc/compiler.ml:2022` | 8 | 6 | 4 | 3 | 1 | 256.76 | 62.89 |
| [`mlc.compiler._write_asm_listing_if_enabled`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-write-asm-listing-if-enabled-function-write-asm-listing-if-enabled-output-exe-peb-text-buf-rdata-buf-data-buf-idata-buf-mlc-compiler-ml-1869766975) | `mlc/compiler.ml:8405` | 23 | 22 | 6 | 5 | 1 | 1320 | 47.64 |
| [`mlc.compiler._write_elf_asm_listing_if_enabled`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-write-elf-asm-listing-if-enabled-function-write-elf-asm-listing-if-enabled-output-exe-layout-text-buf-rdata-buf-data-buf-mlc-compiler-ml-1745844689) | `mlc/compiler.ml:8431` | 16 | 16 | 5 | 4 | 1 | 843.67 | 52.57 |
| [`mlc.compiler._write_elf_image`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-write-elf-image-function-write-elf-image-st-asm-labels-patches-text-buf-rdata-buf-data-buf-output-exe-dynamic-imports-mlc-compiler-ml-193457261) | `mlc/compiler.ml:7310` | 200 | 164 | 70 | 136 | 6 | 13355.13 | 11.5 |
| [`mlc.compiler._write_mlo_file`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-write-mlo-file-function-write-mlo-file-path-obj-mlc-compiler-ml-2048967472) | `mlc/compiler.ml:4601` | 26 | 27 | 4 | 3 | 1 | 1527.2 | 46.3 |
| [`mlc.compiler.collect_extern_sigs`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-extern-sigs-function-collect-extern-sigs-program-mlc-compiler-ml-800703984) | `mlc/compiler.ml:6562` | 13 | 10 | 4 | 4 | 2 | 585.41 | 55.78 |
| [`mlc.compiler.collect_extern_structs`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-collect-extern-structs-function-collect-extern-structs-program-mlc-compiler-ml-1133109776) | `mlc/compiler.ml:6320` | 4 | 2 | 1 | 0 | 0 | 105.49 | 72.57 |
| [`mlc.compiler.compile_to_exe`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compile-to-exe-function-compile-to-exe-input-ml-output-exe-syntax-auto-mlc-compiler-ml-641259889) | `mlc/compiler.ml:8932` | 3 | 1 | 1 | 0 | 0 | 158.46 | 74.05 |
| [`mlc.compiler.compile_to_exe_opts`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compile-to-exe-opts-function-compile-to-exe-opts-input-ml-output-exe-include-dirs-keep-going-max-errors-runtime-config-call-profile-trace-calls-subsystem-syntax-auto-version-metadata-mlc-compiler-ml-434567820) | `mlc/compiler.ml:8921` | 6 | 3 | 3 | 2 | 1 | 475 | 63.88 |
| [`mlc.compiler.compile_to_exe_opts_monolithic`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compile-to-exe-opts-monolithic-function-compile-to-exe-opts-monolithic-input-ml-output-exe-include-dirs-keep-going-max-errors-runtime-config-call-profile-trace-calls-subsystem-syntax-auto-version-metadata-mlc-compiler-ml-49186862) | `mlc/compiler.ml:7599` | 670 | 588 | 225 | 411 | 5 | 47751.99 | 0 |
| [`mlc.compiler.compile_to_exe_opts_object`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-compile-to-exe-opts-object-function-compile-to-exe-opts-object-input-ml-output-exe-include-dirs-keep-going-max-errors-runtime-config-call-profile-trace-calls-subsystem-syntax-auto-mlc-compiler-ml-394427851) | `mlc/compiler.ml:8459` | 377 | 348 | 69 | 94 | 3 | 20658.7 | 4.3 |
| [`mlc.compiler.link_obj_dir_to_exe`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-link-obj-dir-to-exe-function-link-obj-dir-to-exe-obj-dir-output-exe-subsystem-version-metadata-mlc-compiler-ml-1606997611) | `mlc/compiler.ml:8941` | 12 | 10 | 3 | 3 | 2 | 405.21 | 57.8 |
| [`mlc.compiler.run_cli`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-run-cli-function-run-cli-args-mlc-compiler-ml-1299205999) | `mlc/compiler.ml:8956` | 414 | 347 | 173 | 254 | 6 | 21596.79 | 0 |
| [`mlc.compiler.validate_extern_sigs`](File-mlc-compiler-ml-344018962.md#function-function-mlc-compiler-validate-extern-sigs-function-validate-extern-sigs-extern-sigs-extern-struct-names-mlc-compiler-ml-1523605262) | `mlc/compiler.ml:6349` | 95 | 82 | 41 | 101 | 5 | 5206.24 | 25.32 |
| [`mlc.context._normalizeBreakableCtx`](File-mlc-context-ml-1162383972.md#function-function-mlc-context-normalizebreakablectx-function-normalizebreakablectx-kind-break-label-continue-label-break-depth-continue-depth-mlc-context-ml-1778684944) | `mlc/context.ml:65` | 12 | 7 | 7 | 6 | 1 | 394.2 | 57.34 |
| [`mlc.context.newBreakableCtx`](File-mlc-context-ml-1162383972.md#function-function-mlc-context-newbreakablectx-function-newbreakablectx-kind-break-label-continue-label-break-depth-continue-depth-mlc-context-ml-1200315452) | `mlc/context.ml:85` | 3 | 1 | 1 | 0 | 0 | 103.61 | 75.35 |
| [`mlc.context.newLoopCtx`](File-mlc-context-ml-1162383972.md#function-function-mlc-context-newloopctx-function-newloopctx-break-label-continue-label-mlc-context-ml-832310252) | `mlc/context.ml:59` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.data._buf_append`](File-mlc-data-ml-557434521.md#function-function-mlc-data-buf-append-function-buf-append-db-b-mlc-data-ml-20902164) | `mlc/data.ml:606` | 10 | 8 | 4 | 3 | 1 | 428.77 | 59.22 |
| [`mlc.data._buf_ensure`](File-mlc-data-ml-557434521.md#function-function-mlc-data-buf-ensure-function-buf-ensure-db-need-mlc-data-ml-1065897560) | `mlc/data.ml:583` | 18 | 18 | 7 | 6 | 1 | 649.28 | 51.98 |
| [`mlc.data._buf_used`](File-mlc-data-ml-557434521.md#function-function-mlc-data-buf-used-function-buf-used-db-mlc-data-ml-1527058378) | `mlc/data.ml:569` | 5 | 5 | 4 | 3 | 1 | 216.1 | 67.87 |
| [`mlc.data._cache_note`](File-mlc-data-ml-557434521.md#function-function-mlc-data-cache-note-function-cache-note-record-mlc-data-ml-1136317791) | `mlc/data.ml:910` | 4 | 3 | 2 | 1 | 1 | 120.93 | 72.02 |
| [`mlc.data._data_upsert_label`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-upsert-label-function-data-upsert-label-db-name-offset-mlc-data-ml-1632477370) | `mlc/data.ml:297` | 16 | 14 | 8 | 7 | 1 | 817.88 | 52.26 |
| [`mlc.data._find_data_label_index`](File-mlc-data-ml-557434521.md#function-function-mlc-data-find-data-label-index-function-find-data-label-index-labels-name-mlc-data-ml-1927555520) | `mlc/data.ml:114` | 9 | 9 | 5 | 6 | 2 | 338.58 | 60.8 |
| [`mlc.data._find_pool_entry`](File-mlc-data-ml-557434521.md#function-function-mlc-data-find-pool-entry-function-find-pool-entry-pool-key-mlc-data-ml-1472859613) | `mlc/data.ml:160` | 33 | 27 | 24 | 46 | 5 | 1684.71 | 41.05 |
| [`mlc.data._find_range_label_index`](File-mlc-data-ml-557434521.md#function-function-mlc-data-find-range-label-index-function-find-range-label-index-labels-name-mlc-data-ml-1927866608) | `mlc/data.ml:137` | 9 | 9 | 5 | 6 | 2 | 338.58 | 60.8 |
| [`mlc.data._float_to_f64le`](File-mlc-data-ml-557434521.md#function-function-mlc-data-float-to-f64le-function-float-to-f64le-value-mlc-data-ml-83527747) | `mlc/data.ml:794` | 7 | 6 | 2 | 1 | 1 | 260.06 | 64.39 |
| [`mlc.data._rdata_intern_raw`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-intern-raw-function-rdata-intern-raw-rb-name-raw-mlc-data-ml-860567281) | `mlc/data.ml:714` | 18 | 18 | 5 | 6 | 2 | 1101.53 | 50.64 |
| [`mlc.data._rdata_upsert_label`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-upsert-label-function-rdata-upsert-label-rb-name-offset-length-mlc-data-ml-1319191444) | `mlc/data.ml:549` | 17 | 15 | 8 | 7 | 1 | 887.95 | 51.44 |
| [`mlc.data._upsert_data_label`](File-mlc-data-ml-557434521.md#function-function-mlc-data-upsert-data-label-function-upsert-data-label-labels-name-offset-mlc-data-ml-2030093549) | `mlc/data.ml:126` | 8 | 5 | 2 | 1 | 1 | 219.62 | 63.63 |
| [`mlc.data._upsert_range_label`](File-mlc-data-ml-557434521.md#function-function-mlc-data-upsert-range-label-function-upsert-range-label-labels-name-offset-length-mlc-data-ml-1508479519) | `mlc/data.ml:149` | 8 | 5 | 2 | 1 | 1 | 249.73 | 63.24 |
| [`mlc.data.bss_pad_align`](File-mlc-data-ml-557434521.md#function-function-mlc-data-bss-pad-align-function-bss-pad-align-bb-align-mlc-data-ml-515523841) | `mlc/data.ml:676` | 8 | 6 | 3 | 2 | 1 | 202.05 | 63.75 |
| [`mlc.data.bss_reserve`](File-mlc-data-ml-557434521.md#function-function-mlc-data-bss-reserve-function-bss-reserve-bb-name-size-align-mlc-data-ml-887598105) | `mlc/data.ml:690` | 9 | 6 | 2 | 1 | 1 | 302.61 | 61.54 |
| [`mlc.data.cache_begin`](File-mlc-data-ml-557434521.md#function-function-mlc-data-cache-begin-function-cache-begin-mlc-data-ml-695935396) | `mlc/data.ml:894` | 4 | 2 | 1 | 0 | 0 | 57.36 | 74.42 |
| [`mlc.data.cache_end`](File-mlc-data-ml-557434521.md#function-function-mlc-data-cache-end-function-cache-end-mlc-data-ml-443545044) | `mlc/data.ml:900` | 7 | 6 | 2 | 1 | 1 | 153.73 | 65.98 |
| [`mlc.data.data_add_abs64_patch`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-add-abs64-patch-function-data-add-abs64-patch-db-offset-target-mlc-data-ml-1447675864) | `mlc/data.ml:654` | 5 | 4 | 2 | 1 | 1 | 261.34 | 67.56 |
| [`mlc.data.data_add_bytes`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-add-bytes-function-data-add-bytes-db-name-b-mlc-data-ml-415684585) | `mlc/data.ml:643` | 6 | 4 | 1 | 0 | 0 | 144.55 | 67.77 |
| [`mlc.data.data_add_u32`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-add-u32-function-data-add-u32-db-name-value-mlc-data-ml-291177912) | `mlc/data.ml:621` | 6 | 4 | 1 | 0 | 0 | 175.14 | 67.18 |
| [`mlc.data.data_add_u64`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-add-u64-function-data-add-u64-db-name-value-mlc-data-ml-569087744) | `mlc/data.ml:632` | 6 | 4 | 1 | 0 | 0 | 175.14 | 67.18 |
| [`mlc.data.data_clear_labels`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-clear-labels-function-data-clear-labels-db-mlc-data-ml-1216296822) | `mlc/data.ml:291` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.data.data_clear_patches`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-clear-patches-function-data-clear-patches-db-mlc-data-ml-1447455518) | `mlc/data.ml:376` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.data.data_get_labels`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-get-labels-function-data-get-labels-db-mlc-data-ml-566606188) | `mlc/data.ml:204` | 6 | 7 | 4 | 3 | 1 | 259.32 | 65.59 |
| [`mlc.data.data_get_labels_after`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-get-labels-after-function-data-get-labels-after-db-start-index-mlc-data-ml-1658270713) | `mlc/data.ml:214` | 14 | 15 | 8 | 9 | 2 | 808.85 | 53.56 |
| [`mlc.data.data_get_patches`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-get-patches-function-data-get-patches-db-mlc-data-ml-852810518) | `mlc/data.ml:326` | 6 | 7 | 4 | 3 | 1 | 259.32 | 65.59 |
| [`mlc.data.data_get_patches_after`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-get-patches-after-function-data-get-patches-after-db-start-index-mlc-data-ml-176177417) | `mlc/data.ml:345` | 14 | 15 | 8 | 9 | 2 | 808.85 | 53.56 |
| [`mlc.data.data_has_label`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-has-label-function-data-has-label-db-as-struct-name-as-string-returns-bool-mlc-data-ml-1847281964) | `mlc/data.ml:264` | 3 | 1 | 1 | 0 | 0 | 112.59 | 75.09 |
| [`mlc.data.data_label_count`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-label-count-function-data-label-count-db-mlc-data-ml-1151563258) | `mlc/data.ml:231` | 5 | 5 | 3 | 2 | 1 | 207.45 | 68.13 |
| [`mlc.data.data_label_record`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-label-record-function-data-label-record-db-name-mlc-data-ml-2142507393) | `mlc/data.ml:240` | 19 | 17 | 12 | 16 | 3 | 889.35 | 49.84 |
| [`mlc.data.data_pad_align`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-pad-align-function-data-pad-align-db-align-mlc-data-ml-1631589451) | `mlc/data.ml:663` | 9 | 7 | 3 | 2 | 1 | 240.81 | 62.1 |
| [`mlc.data.data_patch_count`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-patch-count-function-data-patch-count-db-mlc-data-ml-1095699350) | `mlc/data.ml:335` | 6 | 7 | 4 | 3 | 1 | 263.64 | 65.54 |
| [`mlc.data.data_set_labels`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-set-labels-function-data-set-labels-db-labels-mlc-data-ml-1702903773) | `mlc/data.ml:271` | 17 | 16 | 9 | 11 | 3 | 938.27 | 51.14 |
| [`mlc.data.data_set_patches`](File-mlc-data-ml-557434521.md#function-function-mlc-data-data-set-patches-function-data-set-patches-db-patches-mlc-data-ml-1103417598) | `mlc/data.ml:363` | 10 | 7 | 5 | 5 | 2 | 403.55 | 59.27 |
| [`mlc.data.newBssBuilder`](File-mlc-data-ml-557434521.md#function-function-mlc-data-newbssbuilder-function-newbssbuilder-mlc-data-ml-1108300550) | `mlc/data.ml:315` | 3 | 1 | 1 | 0 | 0 | 48.43 | 77.66 |
| [`mlc.data.newDataBuilder`](File-mlc-data-ml-557434521.md#function-function-mlc-data-newdatabuilder-function-newdatabuilder-mlc-data-ml-1281909056) | `mlc/data.ml:198` | 3 | 1 | 1 | 0 | 0 | 167.59 | 73.88 |
| [`mlc.data.newRDataBuilder`](File-mlc-data-ml-557434521.md#function-function-mlc-data-newrdatabuilder-function-newrdatabuilder-mlc-data-ml-1676082786) | `mlc/data.ml:320` | 3 | 1 | 1 | 0 | 0 | 282.03 | 72.3 |
| [`mlc.data.rdata_add_abs64_patch`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-abs64-patch-function-rdata-add-abs64-patch-rb-offset-target-mlc-data-ml-1320401438) | `mlc/data.ml:780` | 5 | 4 | 2 | 1 | 1 | 261.34 | 67.56 |
| [`mlc.data.rdata_add_bytes`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-bytes-function-rdata-add-bytes-rb-name-raw-mlc-data-ml-2106952383) | `mlc/data.ml:759` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.data.rdata_add_bytes_unique`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-bytes-unique-function-rdata-add-bytes-unique-rb-name-raw-mlc-data-ml-2040410875) | `mlc/data.ml:767` | 6 | 4 | 1 | 0 | 0 | 168 | 67.31 |
| [`mlc.data.rdata_add_obj_float`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-obj-float-function-rdata-add-obj-float-rb-name-value-mlc-data-ml-609974008) | `mlc/data.ml:866` | 21 | 21 | 5 | 6 | 2 | 1343.24 | 48.58 |
| [`mlc.data.rdata_add_obj_string`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-obj-string-function-rdata-add-obj-string-rb-name-text-mlc-data-ml-745948924) | `mlc/data.ml:806` | 22 | 22 | 5 | 6 | 2 | 1447.91 | 47.91 |
| [`mlc.data.rdata_add_obj_string_unique`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-obj-string-unique-function-rdata-add-obj-string-unique-rb-name-text-mlc-data-ml-550307040) | `mlc/data.ml:836` | 22 | 22 | 5 | 6 | 2 | 1447.91 | 47.91 |
| [`mlc.data.rdata_add_str`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-str-function-rdata-add-str-rb-name-text-mlc-data-ml-46031888) | `mlc/data.ml:738` | 3 | 1 | 1 | 0 | 0 | 78.87 | 76.18 |
| [`mlc.data.rdata_add_str_nl`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-add-str-nl-function-rdata-add-str-nl-rb-name-text-add-newline-mlc-data-ml-1983537838) | `mlc/data.ml:747` | 7 | 4 | 2 | 1 | 1 | 161.42 | 65.84 |
| [`mlc.data.rdata_clear_labels`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-clear-labels-function-rdata-clear-labels-rb-mlc-data-ml-1305272588) | `mlc/data.ml:543` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.data.rdata_clear_patches`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-clear-patches-function-rdata-clear-patches-rb-mlc-data-ml-1556851698) | `mlc/data.ml:432` | 3 | 1 | 1 | 0 | 0 | 51.89 | 77.45 |
| [`mlc.data.rdata_get_labels`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-get-labels-function-rdata-get-labels-rb-mlc-data-ml-14203796) | `mlc/data.ml:438` | 6 | 7 | 4 | 3 | 1 | 259.32 | 65.59 |
| [`mlc.data.rdata_get_labels_after`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-get-labels-after-function-rdata-get-labels-after-rb-start-index-mlc-data-ml-343597091) | `mlc/data.ml:448` | 14 | 15 | 8 | 9 | 2 | 808.85 | 53.56 |
| [`mlc.data.rdata_get_patches`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-get-patches-function-rdata-get-patches-rb-mlc-data-ml-277419204) | `mlc/data.ml:382` | 6 | 7 | 4 | 3 | 1 | 259.32 | 65.59 |
| [`mlc.data.rdata_get_patches_after`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-get-patches-after-function-rdata-get-patches-after-rb-start-index-mlc-data-ml-475352069) | `mlc/data.ml:401` | 14 | 15 | 8 | 9 | 2 | 808.85 | 53.56 |
| [`mlc.data.rdata_has_label`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-has-label-function-rdata-has-label-rb-name-mlc-data-ml-1579051377) | `mlc/data.ml:507` | 3 | 1 | 1 | 0 | 0 | 77.71 | 76.22 |
| [`mlc.data.rdata_label_count`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-label-count-function-rdata-label-count-rb-mlc-data-ml-779307070) | `mlc/data.ml:474` | 6 | 6 | 3 | 2 | 1 | 227.43 | 66.12 |
| [`mlc.data.rdata_label_length`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-label-length-function-rdata-label-length-rb-name-mlc-data-ml-1681488389) | `mlc/data.ml:514` | 5 | 4 | 3 | 2 | 1 | 187.3 | 68.44 |
| [`mlc.data.rdata_label_record`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-label-record-function-rdata-label-record-rb-name-mlc-data-ml-1938418297) | `mlc/data.ml:484` | 19 | 17 | 12 | 16 | 3 | 889.35 | 49.84 |
| [`mlc.data.rdata_pad_align`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-pad-align-function-rdata-pad-align-rb-align-mlc-data-ml-814922757) | `mlc/data.ml:703` | 8 | 6 | 3 | 2 | 1 | 224.01 | 63.44 |
| [`mlc.data.rdata_patch_count`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-patch-count-function-rdata-patch-count-rb-mlc-data-ml-186349378) | `mlc/data.ml:391` | 6 | 7 | 4 | 3 | 1 | 263.64 | 65.54 |
| [`mlc.data.rdata_resolve_alias`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-resolve-alias-function-rdata-resolve-alias-rb-name-mlc-data-ml-1358680033) | `mlc/data.ml:466` | 5 | 5 | 5 | 4 | 1 | 263.11 | 67.13 |
| [`mlc.data.rdata_set_labels`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-set-labels-function-rdata-set-labels-rb-labels-mlc-data-ml-1865594797) | `mlc/data.ml:523` | 17 | 16 | 9 | 11 | 3 | 938.27 | 51.14 |
| [`mlc.data.rdata_set_patches`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-set-patches-function-rdata-set-patches-rb-patches-mlc-data-ml-1982356328) | `mlc/data.ml:419` | 10 | 7 | 5 | 5 | 2 | 403.55 | 59.27 |
| [`mlc.data.rdata_used`](File-mlc-data-ml-557434521.md#function-function-mlc-data-rdata-used-function-rdata-used-rb-mlc-data-ml-813016988) | `mlc/data.ml:577` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.debug_info._abbrev_section`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-abbrev-section-function-abbrev-section-mlc-debug-info-ml-1271167838) | `mlc/debug_info.ml:177` | 7 | 3 | 1 | 0 | 0 | 460 | 62.79 |
| [`mlc.debug_info._cstring`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-cstring-function-cstring-value-mlc-debug-info-ml-911680673) | `mlc/debug_info.ml:57` | 3 | 1 | 1 | 0 | 0 | 68.11 | 76.62 |
| [`mlc.debug_info._files`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-files-function-files-rows-functions-mlc-debug-info-ml-1664058540) | `mlc/debug_info.ml:112` | 21 | 14 | 6 | 9 | 3 | 798.73 | 50.03 |
| [`mlc.debug_info._frame_section`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-frame-section-function-frame-section-functions-text-address-mlc-debug-info-ml-1379849837) | `mlc/debug_info.ml:220` | 22 | 17 | 6 | 10 | 3 | 1592.38 | 47.49 |
| [`mlc.debug_info._info_section`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-info-section-function-info-section-rows-functions-files-file-ids-text-address-sequence-end-mlc-debug-info-ml-307902137) | `mlc/debug_info.ml:195` | 20 | 17 | 5 | 5 | 2 | 1845.26 | 48.08 |
| [`mlc.debug_info._line_section`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-line-section-function-line-section-rows-files-file-ids-text-address-sequence-end-mlc-debug-info-ml-1276167876) | `mlc/debug_info.ml:141` | 32 | 26 | 7 | 9 | 2 | 2231.6 | 42.78 |
| [`mlc.debug_info._sleb`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-sleb-function-sleb-value-mlc-debug-info-ml-217872595) | `mlc/debug_info.ml:41` | 12 | 11 | 4 | 5 | 2 | 456.51 | 57.3 |
| [`mlc.debug_info._uleb`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-uleb-function-uleb-value-mlc-debug-info-ml-1849283543) | `mlc/debug_info.ml:26` | 11 | 10 | 4 | 5 | 2 | 293.25 | 59.47 |
| [`mlc.debug_info._unit`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-unit-function-unit-data-mlc-debug-info-ml-283175374) | `mlc/debug_info.ml:64` | 3 | 1 | 1 | 0 | 0 | 68.11 | 76.62 |
| [`mlc.debug_info.build`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-build-function-build-asm-text-address-records-void-mlc-debug-info-ml-322662444) | `mlc/debug_info.ml:247` | 23 | 18 | 7 | 9 | 3 | 1190.32 | 47.82 |
| [`mlc.debug_info.collect_records`](File-mlc-debug-info-ml-1922016933.md#function-function-mlc-debug-info-collect-records-function-collect-records-asm-mlc-debug-info-ml-1524474633) | `mlc/debug_info.ml:76` | 31 | 29 | 17 | 26 | 3 | 2185.19 | 41.8 |
| [`mlc.elf._array_has`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-array-has-function-array-has-values-wanted-mlc-elf-ml-1543624131) | `mlc/elf.ml:81` | 7 | 6 | 4 | 4 | 2 | 222.91 | 64.59 |
| [`mlc.elf._attach_debug`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-attach-debug-function-attach-debug-image-layout-dynamic-has-dynamic-text-size-rdata-size-data-size-bss-size-sections-functions-mlc-elf-ml-386390282) | `mlc/elf.ml:335` | 59 | 50 | 7 | 6 | 1 | 4940.3 | 34.57 |
| [`mlc.elf._debug_section_header`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-debug-section-header-function-debug-section-header-names-name-kind-flags-address-offset-size-alignment-1-link-0-info-0-entry-size-0-mlc-elf-ml-1919920686) | `mlc/elf.ml:317` | 5 | 1 | 1 | 0 | 0 | 563.53 | 65.36 |
| [`mlc.elf._dynamic_blob`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-dynamic-blob-function-dynamic-blob-imports-image-base-data-off-blob-off-target-runpath-mlc-elf-ml-1635772790) | `mlc/elf.ml:126` | 80 | 68 | 20 | 35 | 4 | 4804.99 | 30.02 |
| [`mlc.elf._pad_blob`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-pad-blob-function-pad-blob-blob-alignment-mlc-elf-ml-405074902) | `mlc/elf.ml:101` | 5 | 4 | 2 | 1 | 1 | 218.51 | 68.1 |
| [`mlc.elf._ph`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-ph-function-ph-kind-flags-off-filesz-memsz-base-alignment-mlc-elf-ml-1707200603) | `mlc/elf.ml:223` | 4 | 1 | 1 | 0 | 0 | 335.59 | 69.05 |
| [`mlc.elf._shared_dynamic_blob`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-shared-dynamic-blob-function-shared-dynamic-blob-name-exports-imports-relative-relocations-text-off-data-off-blob-off-init-offset-runpath-mlc-elf-ml-1195943243) | `mlc/elf.ml:511` | 86 | 78 | 28 | 45 | 4 | 7057.7 | 27.09 |
| [`mlc.elf._shared_section`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-shared-section-function-shared-section-names-name-kind-flags-off-size-alignment-link-info-entsize-mlc-elf-ml-1678331909) | `mlc/elf.ml:412` | 7 | 4 | 2 | 1 | 1 | 589.55 | 61.9 |
| [`mlc.elf._string_offset`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-string-offset-function-string-offset-offsets-wanted-mlc-elf-ml-1708932397) | `mlc/elf.ml:91` | 7 | 6 | 4 | 4 | 2 | 267.93 | 64.03 |
| [`mlc.elf._sysv_hash`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-sysv-hash-function-sysv-hash-symbol-count-mlc-elf-ml-1718071482) | `mlc/elf.ml:110` | 13 | 12 | 4 | 4 | 2 | 421.82 | 56.78 |
| [`mlc.elf.build`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-build-function-build-text-rdata-data-bss-size-entry-offset-imports-mlc-elf-ml-1364924151) | `mlc/elf.ml:300` | 3 | 1 | 1 | 0 | 0 | 132.83 | 74.59 |
| [`mlc.elf.build_for_target`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-build-for-target-function-build-for-target-text-rdata-data-bss-size-entry-offset-imports-target-runpath-debug-sections-debug-functions-mlc-elf-ml-1427897808) | `mlc/elf.ml:239` | 38 | 34 | 7 | 6 | 1 | 3948.08 | 39.42 |
| [`mlc.elf.build_runtime_shared_elf64`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-build-runtime-shared-elf64-function-build-runtime-shared-elf64-text-rdata-data-bss-size-name-exports-imports-relative-relocations-init-offset-1-runpath-mlc-elf-ml-1091596709) | `mlc/elf.ml:627` | 74 | 64 | 21 | 29 | 3 | 8586.31 | 28.86 |
| [`mlc.elf.build_shared_elf64`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-build-shared-elf64-function-build-shared-elf64-text-name-exports-mlc-elf-ml-1821409249) | `mlc/elf.ml:424` | 54 | 49 | 3 | 2 | 1 | 5870.7 | 35.42 |
| [`mlc.elf.dynamic_size`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-dynamic-size-function-dynamic-size-imports-mlc-elf-ml-265787200) | `mlc/elf.ml:290` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.elf.dynamic_size_for_target`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-dynamic-size-for-target-function-dynamic-size-for-target-imports-target-runpath-mlc-elf-ml-1901562544) | `mlc/elf.ml:216` | 4 | 3 | 3 | 2 | 1 | 238.42 | 69.82 |
| [`mlc.elf.plan`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-plan-function-plan-text-size-rdata-size-data-size-dynamic-size-mlc-elf-ml-825164840) | `mlc/elf.ml:285` | 3 | 1 | 1 | 0 | 0 | 96.21 | 75.57 |
| [`mlc.elf.plan_for_target`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-plan-for-target-function-plan-for-target-text-size-rdata-size-data-size-dynamic-size-target-mlc-elf-ml-513833887) | `mlc/elf.ml:68` | 10 | 9 | 2 | 1 | 1 | 474.17 | 59.18 |
| [`mlc.elf.plan_shared_elf64`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-plan-shared-elf64-function-plan-shared-elf64-text-size-rdata-size-data-size-dynamic-size-mlc-elf-ml-988360394) | `mlc/elf.ml:503` | 5 | 3 | 1 | 0 | 0 | 141.78 | 69.55 |
| [`mlc.elf.shared_dynamic_size`](File-mlc-elf-ml-1082822254.md#function-function-mlc-elf-shared-dynamic-size-function-shared-dynamic-size-name-exports-imports-relative-count-init-offset-1-runpath-mlc-elf-ml-955860528) | `mlc/elf.ml:605` | 8 | 9 | 4 | 3 | 1 | 489.69 | 60.93 |
| [`mlc.errors.newCompileError`](File-mlc-errors-ml-1747911852.md#function-function-mlc-errors-newcompileerror-function-newcompileerror-message-pos-filename-mlc-errors-ml-1839399204) | `mlc/errors.ml:56` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.errors.newDiagnostic`](File-mlc-errors-ml-1747911852.md#function-function-mlc-errors-newdiagnostic-function-newdiagnostic-kind-message-filename-pos-source-mlc-errors-ml-794180763) | `mlc/errors.ml:66` | 3 | 1 | 1 | 0 | 0 | 103.61 | 75.35 |
| [`mlc.errors.newMultiCompileError`](File-mlc-errors-ml-1747911852.md#function-function-mlc-errors-newmulticompileerror-function-newmulticompileerror-diags-mlc-errors-ml-2045908612) | `mlc/errors.ml:72` | 3 | 1 | 1 | 0 | 0 | 36 | 78.56 |
| [`mlc.frontend._is_alnum_byte`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-is-alnum-byte-inline-function-is-alnum-byte-ch-mlc-frontend-ml-1295318798) | `mlc/frontend.ml:53` | 3 | 1 | 1 | 0 | 0 | 158.46 | 74.05 |
| [`mlc.frontend._is_digit_byte`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-is-digit-byte-inline-function-is-digit-byte-ch-mlc-frontend-ml-1062943722) | `mlc/frontend.ml:47` | 3 | 1 | 1 | 0 | 0 | 59.21 | 77.05 |
| [`mlc.frontend._is_exponent_sign`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-is-exponent-sign-function-is-exponent-sign-raw-pos-mlc-frontend-ml-1752901070) | `mlc/frontend.ml:100` | 11 | 11 | 8 | 7 | 1 | 553.96 | 57 |
| [`mlc.frontend._is_space_byte`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-is-space-byte-inline-function-is-space-byte-ch-mlc-frontend-ml-418837300) | `mlc/frontend.ml:41` | 3 | 1 | 1 | 0 | 0 | 91.38 | 75.73 |
| [`mlc.frontend._normalize_frontend_error`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-normalize-frontend-error-function-normalize-frontend-error-err-fallback-path-mlc-frontend-ml-726009547) | `mlc/frontend.ml:59` | 20 | 13 | 6 | 5 | 1 | 466.31 | 52.13 |
| [`mlc.frontend._normalize_frontend_errors`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-normalize-frontend-errors-function-normalize-frontend-errors-errors-fallback-path-mlc-frontend-ml-1936042109) | `mlc/frontend.ml:82` | 14 | 10 | 4 | 3 | 1 | 496.31 | 55.58 |
| [`mlc.frontend.load_minilang_frontend`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-load-minilang-frontend-function-load-minilang-frontend-path-mlc-frontend-ml-1616731493) | `mlc/frontend.ml:307` | 3 | 1 | 1 | 0 | 0 | 27 | 79.44 |
| [`mlc.frontend.normalize_code_for_tokenizer`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-normalize-code-for-tokenizer-function-normalize-code-for-tokenizer-src-mlc-frontend-ml-2075062608) | `mlc/frontend.ml:114` | 99 | 89 | 38 | 63 | 5 | 3362.61 | 26.66 |
| [`mlc.frontend.parse_program`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-parse-program-function-parse-program-path-syntax-auto-mlc-frontend-ml-907481038) | `mlc/frontend.ml:255` | 49 | 33 | 15 | 21 | 3 | 2123.17 | 37.82 |
| [`mlc.frontend.parse_program_keepgoing`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-parse-program-keepgoing-function-parse-program-keepgoing-path-max-errors-syntax-auto-mlc-frontend-ml-1206274590) | `mlc/frontend.ml:315` | 30 | 22 | 8 | 7 | 1 | 1379.51 | 44.72 |
| [`mlc.frontend.read_source`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-read-source-function-read-source-path-syntax-auto-mlc-frontend-ml-1129588270) | `mlc/frontend.ml:245` | 6 | 6 | 3 | 2 | 1 | 229.25 | 66.1 |
| [`mlc.frontend.source_syntax`](File-mlc-frontend-ml-1929241497.md#function-function-mlc-frontend-source-syntax-function-source-syntax-path-syntax-auto-mlc-frontend-ml-1153491964) | `mlc/frontend.ml:235` | 6 | 7 | 5 | 4 | 1 | 247.59 | 65.59 |
| [`mlc.incremental.advance`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-advance-function-advance-value-mlc-incremental-ml-1125236979) | `mlc/incremental.ml:195` | 6 | 6 | 2 | 1 | 1 | 359.49 | 64.86 |
| [`mlc.incremental.begin`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-begin-function-begin-state-fn-code-name-mlc-incremental-ml-1711623808) | `mlc/incremental.ml:272` | 42 | 31 | 15 | 29 | 6 | 2910.24 | 38.32 |
| [`mlc.incremental.codeSlice`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-codeslice-function-codeslice-asm-start-mlc-incremental-ml-1122641071) | `mlc/incremental.ml:389` | 14 | 12 | 3 | 3 | 2 | 577.27 | 55.26 |
| [`mlc.incremental.configure`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-configure-function-configure-directory-options-mlc-incremental-ml-1520143719) | `mlc/incremental.ml:45` | 10 | 11 | 5 | 4 | 1 | 616.12 | 57.98 |
| [`mlc.incremental.count`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-count-function-count-chunks-tail-mlc-incremental-ml-1332936426) | `mlc/incremental.ml:231` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.incremental.dataPatches`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-datapatches-function-datapatches-items-mlc-incremental-ml-1706264950) | `mlc/incremental.ml:422` | 7 | 4 | 2 | 1 | 1 | 236.84 | 64.67 |
| [`mlc.incremental.enabled`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-enabled-function-enabled-mlc-incremental-ml-134257110) | `mlc/incremental.ml:57` | 3 | 1 | 1 | 0 | 0 | 43.19 | 78.01 |
| [`mlc.incremental.finish`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-finish-function-finish-state-transaction-mlc-incremental-ml-1599860015) | `mlc/incremental.ml:433` | 45 | 33 | 11 | 15 | 3 | 3730.43 | 37.45 |
| [`mlc.incremental.initialize`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-initialize-function-initialize-state-mlc-incremental-ml-742290395) | `mlc/incremental.ml:204` | 23 | 15 | 5 | 5 | 2 | 1411.56 | 47.57 |
| [`mlc.incremental.loadTokens`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-loadtokens-function-loadtokens-source-dialect-classic-mlc-incremental-ml-2097349848) | `mlc/incremental.ml:63` | 15 | 20 | 11 | 10 | 1 | 1121.58 | 51.51 |
| [`mlc.incremental.patches`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-patches-function-patches-chunks-tail-start-mlc-incremental-ml-228459118) | `mlc/incremental.ml:408` | 11 | 7 | 3 | 3 | 2 | 463.64 | 58.21 |
| [`mlc.incremental.peephole`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-peephole-function-peephole-asm-mlc-incremental-ml-1459237629) | `mlc/incremental.ml:237` | 13 | 9 | 5 | 4 | 1 | 651.41 | 55.33 |
| [`mlc.incremental.prepare`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-prepare-function-prepare-program-mlc-incremental-ml-2039093288) | `mlc/incremental.ml:101` | 34 | 30 | 24 | 34 | 5 | 2411.7 | 39.68 |
| [`mlc.incremental.recordSource`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-recordsource-function-recordsource-filename-source-dialect-classic-mlc-incremental-ml-494725551) | `mlc/incremental.ml:264` | 3 | 2 | 2 | 1 | 1 | 203.56 | 73.16 |
| [`mlc.incremental.replay`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-replay-function-replay-state-transaction-mlc-incremental-ml-624128703) | `mlc/incremental.ml:518` | 34 | 29 | 7 | 6 | 1 | 2474.59 | 41.89 |
| [`mlc.incremental.replaySections`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-replaysections-function-replaysections-state-sections-mlc-incremental-ml-1099688919) | `mlc/incremental.ml:484` | 30 | 23 | 11 | 19 | 3 | 2178.21 | 42.93 |
| [`mlc.incremental.report`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-report-function-report-mlc-incremental-ml-1561375244) | `mlc/incremental.ml:554` | 3 | 2 | 3 | 2 | 1 | 151.27 | 73.93 |
| [`mlc.incremental.restoreState`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-restorestate-function-restorestate-state-values-mlc-incremental-ml-1938508197) | `mlc/incremental.ml:168` | 24 | 20 | 3 | 2 | 1 | 1020.38 | 48.42 |
| [`mlc.incremental.seal`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-seal-function-seal-state-contracts-mlc-incremental-ml-961346152) | `mlc/incremental.ml:139` | 15 | 8 | 5 | 5 | 2 | 964.02 | 52.78 |
| [`mlc.incremental.sourceIdentity`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-sourceidentity-function-sourceidentity-filename-mlc-incremental-ml-2078511529) | `mlc/incremental.ml:253` | 5 | 5 | 2 | 1 | 1 | 182.84 | 68.64 |
| [`mlc.incremental.stateValues`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-statevalues-function-statevalues-state-mlc-incremental-ml-204097125) | `mlc/incremental.ml:157` | 7 | 1 | 1 | 0 | 0 | 300.83 | 64.08 |
| [`mlc.incremental.storeTokens`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-storetokens-function-storetokens-source-record-dialect-classic-mlc-incremental-ml-1885199805) | `mlc/incremental.ml:81` | 17 | 18 | 8 | 8 | 2 | 1119.91 | 50.73 |
| [`mlc.incremental.validPatches`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-validpatches-function-validpatches-items-mlc-incremental-ml-1719536750) | `mlc/incremental.ml:317` | 9 | 10 | 11 | 13 | 2 | 529.66 | 58.63 |
| [`mlc.incremental.validRecord`](File-mlc-incremental-ml-857733037.md#function-function-mlc-incremental-validrecord-function-validrecord-record-start-mlc-incremental-ml-1966938323) | `mlc/incremental.ml:330` | 55 | 73 | 75 | 99 | 3 | 4931.5 | 26.09 |
| [`mlc.incremental_ast.interfaceKey`](File-mlc-incremental-ast-ml-368481696.md#function-function-mlc-incremental-ast-interfacekey-function-interfacekey-program-mlc-incremental-ast-ml-1340762618) | `mlc/incremental_ast.ml:350` | 5 | 3 | 1 | 0 | 0 | 138.97 | 69.61 |
| [`mlc.incremental_ast.write`](File-mlc-incremental-ast-ml-368481696.md#function-function-mlc-incremental-ast-write-function-write-w-node-headers-only-mlc-incremental-ast-ml-1222827436) | `mlc/incremental_ast.ml:15` | 8 | 9 | 3 | 2 | 1 | 311.14 | 62.44 |
| [`mlc.incremental_ast.writeNode`](File-mlc-incremental-ast-ml-368481696.md#function-function-mlc-incremental-ast-writenode-function-writenode-w-node-headers-only-mlc-incremental-ast-ml-1871518616) | `mlc/incremental_ast.ml:28` | 316 | 269 | 58 | 60 | 2 | 16759.98 | 8.09 |
| [`mlc.library._abi_type`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-abi-type-function-abi-type-name-optional-false-variadic-false-mlc-library-ml-434426656) | `mlc/library.ml:98` | 11 | 13 | 21 | 20 | 1 | 656.39 | 54.73 |
| [`mlc.library._build_library`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-build-library-function-build-library-statements-name-target-mlc-library-ml-1451185134) | `mlc/library.ml:731` | 38 | 36 | 16 | 22 | 2 | 2658.39 | 39.41 |
| [`mlc.library._collect_exports`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-collect-exports-function-collect-exports-statements-entry-file-prefixes-prefix-current-file-mlc-library-ml-1420711413) | `mlc/library.ml:128` | 22 | 17 | 9 | 14 | 2 | 994.24 | 48.52 |
| [`mlc.library._dispatch_arguments`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-dispatch-arguments-function-dispatch-arguments-count-mlc-library-ml-1946793213) | `mlc/library.ml:112` | 9 | 6 | 2 | 1 | 1 | 206.32 | 62.71 |
| [`mlc.library._emit_export`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-emit-export-function-emit-export-state-spec-index-mlc-library-ml-17394576) | `mlc/library.ml:413` | 224 | 193 | 44 | 66 | 4 | 17812.19 | 13.05 |
| [`mlc.library._emit_expression`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-emit-expression-function-emit-expression-asm-expr-params-arg-regs-depth-mlc-library-ml-1454774307) | `mlc/library.ml:672` | 34 | 32 | 18 | 31 | 3 | 2192.96 | 40.78 |
| [`mlc.library._error_branch`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-error-branch-function-error-branch-state-label-mlc-library-ml-1176770691) | `mlc/library.ml:321` | 18 | 16 | 1 | 0 | 0 | 1275.25 | 50.74 |
| [`mlc.library._has_native_signature`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-has-native-signature-function-has-native-signature-fn-mlc-library-ml-687533082) | `mlc/library.ml:711` | 14 | 8 | 12 | 12 | 2 | 548.16 | 54.21 |
| [`mlc.library._header_type`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-header-type-function-header-type-ty-mlc-library-ml-512981749) | `mlc/library.ml:257` | 15 | 25 | 16 | 15 | 1 | 676.98 | 52.37 |
| [`mlc.library._identifier_index`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-identifier-index-function-identifier-index-names-name-mlc-library-ml-2075064483) | `mlc/library.ml:49` | 8 | 6 | 3 | 3 | 2 | 185.47 | 64.01 |
| [`mlc.library._integer_from_native`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-integer-from-native-function-integer-from-native-state-kind-fail-mlc-library-ml-304609725) | `mlc/library.ml:344` | 27 | 24 | 12 | 12 | 2 | 1641.91 | 44.65 |
| [`mlc.library._integer_to_native`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-integer-to-native-function-integer-to-native-state-kind-fail-mlc-library-ml-8687585) | `mlc/library.ml:376` | 32 | 24 | 11 | 10 | 1 | 1347.31 | 43.77 |
| [`mlc.library._temporary`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-temporary-function-temporary-depth-mlc-library-ml-1146426331) | `mlc/library.ml:659` | 5 | 5 | 3 | 2 | 1 | 105.49 | 70.18 |
| [`mlc.library._valid_filename`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-valid-filename-function-valid-filename-name-mlc-library-ml-35867571) | `mlc/library.ml:774` | 10 | 8 | 12 | 12 | 2 | 507.4 | 57.63 |
| [`mlc.library.api_specs`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-api-specs-function-api-specs-mlc-library-ml-1802517532) | `mlc/library.ml:65` | 28 | 1 | 1 | 0 | 0 | 2763.21 | 44.2 |
| [`mlc.library.compile_library`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-compile-library-function-compile-library-input-path-output-path-target-syntax-auto-mlc-library-ml-260822683) | `mlc/library.ml:791` | 32 | 24 | 7 | 6 | 1 | 1190.96 | 44.69 |
| [`mlc.library.emit_runtime_exports`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-emit-runtime-exports-function-emit-runtime-exports-state-mlc-library-ml-5946335) | `mlc/library.ml:644` | 10 | 7 | 2 | 1 | 1 | 340.06 | 60.19 |
| [`mlc.library.prepare_program`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-prepare-program-function-prepare-program-program-input-path-target-mlc-library-ml-1855854993) | `mlc/library.ml:155` | 99 | 97 | 28 | 46 | 3 | 6386.6 | 26.06 |
| [`mlc.library.write_header`](File-mlc-library-ml-1834799180.md#function-function-mlc-library-write-header-function-write-header-specs-output-path-mlc-library-ml-1439473811) | `mlc/library.ml:276` | 41 | 24 | 12 | 16 | 3 | 1995.24 | 40.1 |
| [`mlc.library_boundary._append_unique`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-append-unique-function-append-unique-values-value-mlc-library-boundary-ml-221778763) | `mlc/library_boundary.ml:23` | 15 | 11 | 7 | 13 | 4 | 473.13 | 54.67 |
| [`mlc.library_boundary._coord`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-coord-function-coord-state-operation-mlc-library-boundary-ml-78106346) | `mlc/library_boundary.ml:90` | 5 | 3 | 1 | 0 | 0 | 211.77 | 68.33 |
| [`mlc.library_boundary._emit_shutdown_finish`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-emit-shutdown-finish-function-emit-shutdown-finish-state-mlc-library-boundary-ml-381690583) | `mlc/library_boundary.ml:464` | 58 | 51 | 4 | 6 | 3 | 5031.68 | 35.08 |
| [`mlc.library_boundary._emit_shutdown_prepare`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-emit-shutdown-prepare-function-emit-shutdown-prepare-state-mlc-library-boundary-ml-1620056257) | `mlc/library_boundary.ml:381` | 79 | 75 | 3 | 2 | 1 | 6858.51 | 31.34 |
| [`mlc.library_boundary._epilogue`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-epilogue-function-epilogue-state-local-size-mlc-library-boundary-ml-1983788680) | `mlc/library_boundary.ml:78` | 8 | 5 | 2 | 1 | 1 | 336.51 | 62.34 |
| [`mlc.library_boundary._prologue`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-prologue-function-prologue-state-local-size-mlc-library-boundary-ml-83659966) | `mlc/library_boundary.ml:66` | 8 | 5 | 2 | 1 | 1 | 359.49 | 62.14 |
| [`mlc.library_boundary._restore_tls`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-restore-tls-function-restore-tls-state-windows-mlc-library-boundary-ml-1136408326) | `mlc/library_boundary.ml:99` | 12 | 8 | 2 | 1 | 1 | 595.24 | 56.76 |
| [`mlc.library_boundary.emit_enter`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-emit-enter-function-emit-enter-state-mlc-library-boundary-ml-2100376417) | `mlc/library_boundary.ml:114` | 231 | 218 | 8 | 7 | 1 | 23932.66 | 16.7 |
| [`mlc.library_boundary.emit_helpers`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-emit-helpers-function-emit-helpers-state-mlc-library-boundary-ml-2036918873) | `mlc/library_boundary.ml:607` | 8 | 6 | 3 | 3 | 2 | 224.66 | 63.43 |
| [`mlc.library_boundary.emit_leave`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-emit-leave-function-emit-leave-state-mlc-library-boundary-ml-856123805) | `mlc/library_boundary.ml:351` | 27 | 25 | 1 | 0 | 0 | 2021.76 | 45.5 |
| [`mlc.library_boundary.emit_lifecycle`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-emit-lifecycle-function-emit-lifecycle-state-live-slot-label-mlc-library-boundary-ml-1860444983) | `mlc/library_boundary.ml:527` | 75 | 68 | 6 | 5 | 1 | 6756.8 | 31.47 |
| [`mlc.library_boundary.prepare`](File-mlc-library-boundary-ml-1668453795.md#function-function-mlc-library-boundary-prepare-function-prepare-state-mlc-library-boundary-ml-1085622691) | `mlc/library_boundary.ml:41` | 21 | 14 | 6 | 9 | 3 | 1021.54 | 49.28 |
| [`mlc.library_support.source_text`](File-mlc-library-support-ml-1654113476.md#function-function-mlc-library-support-source-text-function-source-text-mlc-library-support-ml-424076384) | `mlc/library_support.ml:5` | 3 | 1 | 1 | 0 | 0 | 22.46 | 80 |
| [`mlc.library_types.managed_type`](File-mlc-library-types-ml-334292422.md#function-function-mlc-library-types-managed-type-function-managed-type-value-mlc-library-types-ml-662588479) | `mlc/library_types.ml:21` | 9 | 8 | 15 | 14 | 1 | 426.06 | 58.76 |
| [`mlc.library_types.maximum_arity`](File-mlc-library-types-ml-334292422.md#function-function-mlc-library-types-maximum-arity-function-maximum-arity-mlc-library-types-ml-1107638434) | `mlc/library_types.ml:15` | 3 | 1 | 1 | 0 | 0 | 22.46 | 80 |
| [`mlc.library_types.normalize`](File-mlc-library-types-ml-334292422.md#function-function-mlc-library-types-normalize-function-normalize-node-mlc-library-types-ml-452844628) | `mlc/library_types.ml:34` | 98 | 118 | 50 | 55 | 3 | 5421.94 | 23.69 |
| [`mlc.library_types.reset_arity`](File-mlc-library-types-ml-334292422.md#function-function-mlc-library-types-reset-arity-function-reset-arity-mlc-library-types-ml-775280124) | `mlc/library_types.ml:9` | 4 | 2 | 1 | 0 | 0 | 34.87 | 75.93 |
| [`mlc.linux_runtime._extern_dll_base`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-extern-dll-base-function-extern-dll-base-dll-mlc-linux-runtime-ml-1882968546) | `mlc/linux_runtime.ml:52` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.linux_runtime._pthread_runtime_blob`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-pthread-runtime-blob-function-pthread-runtime-blob-mlc-linux-runtime-ml-494942306) | `mlc/linux_runtime.ml:224` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.linux_runtime._runtime_blob_raw`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-runtime-blob-raw-function-runtime-blob-raw-mlc-linux-runtime-ml-1501145666) | `mlc/linux_runtime.ml:204` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.linux_runtime._runtime_labels`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-runtime-labels-function-runtime-labels-mlc-linux-runtime-ml-971158720) | `mlc/linux_runtime.ml:165` | 36 | 1 | 1 | 0 | 0 | 5202.72 | 39.9 |
| [`mlc.linux_runtime._runtime_non_thread_parts`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-runtime-non-thread-parts-function-runtime-non-thread-parts-mlc-linux-runtime-ml-513965488) | `mlc/linux_runtime.ml:215` | 6 | 4 | 1 | 0 | 0 | 181.52 | 67.07 |
| [`mlc.linux_runtime.emit_runtime`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-emit-runtime-function-emit-runtime-state-mlc-linux-runtime-ml-2109134943) | `mlc/linux_runtime.ml:231` | 37 | 34 | 6 | 7 | 2 | 2930.32 | 40.71 |
| [`mlc.linux_runtime.emit_startup`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-emit-startup-function-emit-startup-state-mlc-linux-runtime-ml-1287943791) | `mlc/linux_runtime.ml:125` | 34 | 31 | 2 | 1 | 1 | 3002.71 | 41.97 |
| [`mlc.linux_runtime.prepare_dynamic_imports`](File-mlc-linux-runtime-ml-1485387394.md#function-function-mlc-linux-runtime-prepare-dynamic-imports-function-prepare-dynamic-imports-state-mlc-linux-runtime-ml-221971075) | `mlc/linux_runtime.ml:58` | 61 | 53 | 17 | 25 | 2 | 4439.84 | 33.23 |
| [`mlc.minilang_parser._advance`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-advance-function-advance-mlc-minilang-parser-ml-854342850) | `mlc/minilang_parser.ml:2032` | 8 | 8 | 4 | 3 | 1 | 210.91 | 63.49 |
| [`mlc.minilang_parser._attribute_literal`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-attribute-literal-function-attribute-literal-mlc-minilang-parser-ml-2121679298) | `mlc/minilang_parser.ml:3452` | 33 | 38 | 13 | 13 | 2 | 1367.08 | 43.17 |
| [`mlc.minilang_parser._attributed_function`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-attributed-function-function-attributed-function-start-mlc-minilang-parser-ml-1413893714) | `mlc/minilang_parser.ml:3520` | 12 | 11 | 4 | 3 | 1 | 266.89 | 58.93 |
| [`mlc.minilang_parser._binding_in_frames`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-binding-in-frames-function-binding-in-frames-frames-name-mlc-minilang-parser-ml-452084247) | `mlc/minilang_parser.ml:6503` | 7 | 5 | 3 | 3 | 2 | 213.97 | 64.84 |
| [`mlc.minilang_parser._binding_walk`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-binding-walk-function-binding-walk-body-frames-global-names-nested-consume-declarations-module-scope-mlc-minilang-parser-ml-17858362) | `mlc/minilang_parser.ml:6513` | 69 | 48 | 35 | 77 | 5 | 4786.4 | 29.41 |
| [`mlc.minilang_parser._build_overload_family`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-build-overload-family-function-build-overload-family-item-raw-graph-own-cache-static-method-mlc-minilang-parser-ml-772869557) | `mlc/minilang_parser.ml:7513` | 52 | 47 | 21 | 40 | 4 | 2861.11 | 35.54 |
| [`mlc.minilang_parser._canonical_type_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-canonical-type-name-function-canonical-type-name-raw-ty-mlc-minilang-parser-ml-248541986) | `mlc/minilang_parser.ml:2932` | 6 | 7 | 4 | 3 | 1 | 144 | 67.37 |
| [`mlc.minilang_parser._charCode`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-charcode-function-charcode-ch-mlc-minilang-parser-ml-121231781) | `mlc/minilang_parser.ml:1016` | 5 | 4 | 2 | 1 | 1 | 131.69 | 69.64 |
| [`mlc.minilang_parser._charFromCode`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-charfromcode-function-charfromcode-v-mlc-minilang-parser-ml-1255810508) | `mlc/minilang_parser.ml:2103` | 27 | 24 | 9 | 8 | 1 | 1348.88 | 45.65 |
| [`mlc.minilang_parser._chunked_finish`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-chunked-finish-function-chunked-finish-chunks-tail-mlc-minilang-parser-ml-1957454160) | `mlc/minilang_parser.ml:1287` | 8 | 6 | 4 | 3 | 1 | 272.63 | 62.71 |
| [`mlc.minilang_parser._chunked_merge_balanced`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-chunked-merge-balanced-function-chunked-merge-balanced-chunks-mlc-minilang-parser-ml-1612726450) | `mlc/minilang_parser.ml:1223` | 26 | 21 | 8 | 9 | 2 | 837.37 | 47.59 |
| [`mlc.minilang_parser._chunked_merge_with_tail`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-chunked-merge-with-tail-function-chunked-merge-with-tail-chunks-tail-arr-mlc-minilang-parser-ml-1736823946) | `mlc/minilang_parser.ml:1255` | 29 | 24 | 13 | 18 | 3 | 1148.96 | 44.92 |
| [`mlc.minilang_parser._chunked_push`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-chunked-push-function-chunked-push-chunks-tail-value-cap-mlc-minilang-parser-ml-859819469) | `mlc/minilang_parser.ml:1197` | 23 | 24 | 14 | 14 | 2 | 1202.76 | 46.84 |
| [`mlc.minilang_parser._clear_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-clear-error-function-clear-error-mlc-minilang-parser-ml-595574162) | `mlc/minilang_parser.ml:1964` | 5 | 3 | 1 | 0 | 0 | 57.36 | 72.3 |
| [`mlc.minilang_parser._compile_argument_pos`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-argument-pos-function-compile-argument-pos-line-argument-line-start-hash-col-mlc-minilang-parser-ml-1844994201) | `mlc/minilang_parser.ml:5453` | 6 | 6 | 4 | 3 | 1 | 283.63 | 65.31 |
| [`mlc.minilang_parser._compile_env_find`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-env-find-function-compile-env-find-env-name-mlc-minilang-parser-ml-1948646458) | `mlc/minilang_parser.ml:5081` | 7 | 6 | 6 | 6 | 2 | 356.7 | 62.89 |
| [`mlc.minilang_parser._compile_env_get`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-env-get-function-compile-env-get-env-name-mlc-minilang-parser-ml-910740190) | `mlc/minilang_parser.ml:5097` | 5 | 4 | 2 | 1 | 1 | 144.95 | 69.35 |
| [`mlc.minilang_parser._compile_env_has`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-env-has-function-compile-env-has-env-name-mlc-minilang-parser-ml-1596409926) | `mlc/minilang_parser.ml:5091` | 3 | 1 | 1 | 0 | 0 | 64.53 | 76.79 |
| [`mlc.minilang_parser._compile_env_set`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-env-set-function-compile-env-set-env-name-value-mlc-minilang-parser-ml-323738911) | `mlc/minilang_parser.ml:5105` | 10 | 7 | 2 | 1 | 1 | 253.32 | 61.09 |
| [`mlc.minilang_parser._compile_eval`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-eval-function-compile-eval-text-env-filename-base-pos-modern-false-mlc-minilang-parser-ml-1776786816) | `mlc/minilang_parser.ml:5290` | 8 | 5 | 2 | 1 | 1 | 257.84 | 63.15 |
| [`mlc.minilang_parser._compile_eval_node`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-eval-node-function-compile-eval-node-expr-env-filename-base-pos-mlc-minilang-parser-ml-307143249) | `mlc/minilang_parser.ml:5186` | 100 | 119 | 71 | 138 | 4 | 8165.3 | 19.43 |
| [`mlc.minilang_parser._compile_external_has`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-external-has-function-compile-external-has-name-mlc-minilang-parser-ml-1852269799) | `mlc/minilang_parser.ml:5363` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.minilang_parser._compile_frames_active`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-frames-active-function-compile-frames-active-frames-mlc-minilang-parser-ml-1694676040) | `mlc/minilang_parser.ml:5435` | 4 | 3 | 3 | 2 | 1 | 171.9 | 70.81 |
| [`mlc.minilang_parser._compile_frames_pop`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-frames-pop-function-compile-frames-pop-frames-mlc-minilang-parser-ml-326002130) | `mlc/minilang_parser.ml:5442` | 8 | 6 | 4 | 3 | 1 | 266.27 | 62.78 |
| [`mlc.minilang_parser._compile_is_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-is-error-function-compile-is-error-value-mlc-minilang-parser-ml-1836513363) | `mlc/minilang_parser.ml:5049` | 3 | 1 | 1 | 0 | 0 | 155.32 | 74.11 |
| [`mlc.minilang_parser._compile_is_predefined`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-is-predefined-function-compile-is-predefined-name-mlc-minilang-parser-ml-1217994489) | `mlc/minilang_parser.ml:5075` | 3 | 1 | 1 | 0 | 0 | 121.11 | 74.87 |
| [`mlc.minilang_parser._compile_lexical_state`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-lexical-state-function-compile-lexical-state-line-previous-mlc-minilang-parser-ml-670880133) | `mlc/minilang_parser.ml:5392` | 40 | 32 | 16 | 28 | 3 | 1191.73 | 41.36 |
| [`mlc.minilang_parser._compile_ltrim_index`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-ltrim-index-function-compile-ltrim-index-line-mlc-minilang-parser-ml-1908960260) | `mlc/minilang_parser.ml:5369` | 8 | 6 | 5 | 4 | 1 | 291.48 | 62.37 |
| [`mlc.minilang_parser._compile_maybe_has_directive`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-maybe-has-directive-function-compile-maybe-has-directive-code-mlc-minilang-parser-ml-1924446191) | `mlc/minilang_parser.ml:5484` | 15 | 14 | 11 | 14 | 2 | 669.69 | 53.08 |
| [`mlc.minilang_parser._compile_node_pos`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-node-pos-function-compile-node-pos-expr-base-pos-mlc-minilang-parser-ml-1928481161) | `mlc/minilang_parser.ml:5160` | 5 | 4 | 2 | 1 | 1 | 149.34 | 69.26 |
| [`mlc.minilang_parser._compile_numeric_text`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-numeric-text-function-compile-numeric-text-raw-mlc-minilang-parser-ml-1435050776) | `mlc/minilang_parser.ml:5301` | 9 | 8 | 5 | 5 | 2 | 287.92 | 61.29 |
| [`mlc.minilang_parser._compile_option_parts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-option-parts-function-compile-option-parts-argument-filename-argument-pos-modern-false-mlc-minilang-parser-ml-1470557575) | `mlc/minilang_parser.ml:5462` | 19 | 15 | 13 | 12 | 1 | 1354.53 | 48.43 |
| [`mlc.minilang_parser._compile_parse_cli_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-parse-cli-value-function-compile-parse-cli-value-raw-mlc-minilang-parser-ml-1275912900) | `mlc/minilang_parser.ml:5313` | 15 | 18 | 11 | 13 | 2 | 862.22 | 52.31 |
| [`mlc.minilang_parser._compile_predefined_values`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-predefined-values-function-compile-predefined-values-mlc-minilang-parser-ml-758642802) | `mlc/minilang_parser.ml:5118` | 10 | 1 | 1 | 0 | 0 | 222.97 | 61.61 |
| [`mlc.minilang_parser._compile_split_command`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-split-command-function-compile-split-command-body-mlc-minilang-parser-ml-203604230) | `mlc/minilang_parser.ml:5380` | 9 | 6 | 4 | 3 | 1 | 408.07 | 60.37 |
| [`mlc.minilang_parser._compile_string_compare`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-string-compare-function-compile-string-compare-left-right-mlc-minilang-parser-ml-1113506839) | `mlc/minilang_parser.ml:5168` | 15 | 16 | 8 | 12 | 3 | 589.61 | 53.87 |
| [`mlc.minilang_parser._compile_valid_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-valid-name-function-compile-valid-name-name-mlc-minilang-parser-ml-1605972099) | `mlc/minilang_parser.ml:5055` | 9 | 7 | 7 | 9 | 3 | 372.92 | 60.24 |
| [`mlc.minilang_parser._compile_value_type`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compile-value-type-function-compile-value-type-value-mlc-minilang-parser-ml-995657421) | `mlc/minilang_parser.ml:5067` | 5 | 4 | 4 | 3 | 1 | 133.44 | 69.33 |
| [`mlc.minilang_parser._compound_assignment_base`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-compound-assignment-base-function-compound-assignment-base-op-symbol-mlc-minilang-parser-ml-1157181954) | `mlc/minilang_parser.ml:2320` | 13 | 21 | 11 | 10 | 1 | 490.47 | 55.38 |
| [`mlc.minilang_parser._constructor_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-constructor-name-function-constructor-name-owner-visibility-index-mlc-minilang-parser-ml-1337303613) | `mlc/minilang_parser.ml:8003` | 3 | 1 | 1 | 0 | 0 | 85.11 | 75.94 |
| [`mlc.minilang_parser._contains`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-contains-function-contains-arr-value-mlc-minilang-parser-ml-2103954146) | `mlc/minilang_parser.ml:3336` | 7 | 6 | 4 | 4 | 2 | 222.91 | 64.59 |
| [`mlc.minilang_parser._containsDot`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-containsdot-function-containsdot-text-mlc-minilang-parser-ml-1728333545) | `mlc/minilang_parser.ml:2818` | 7 | 6 | 4 | 4 | 2 | 210.91 | 64.75 |
| [`mlc.minilang_parser._ctor_assign`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-assign-function-ctor-assign-name-value-mlc-minilang-parser-ml-426607946) | `mlc/minilang_parser.ml:8256` | 3 | 1 | 1 | 0 | 0 | 157.17 | 74.08 |
| [`mlc.minilang_parser._ctor_choice`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-choice-function-ctor-choice-index-mlc-minilang-parser-ml-845099234) | `mlc/minilang_parser.ml:8261` | 3 | 1 | 1 | 0 | 0 | 178.41 | 73.69 |
| [`mlc.minilang_parser._ctor_default`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-default-function-ctor-default-ty-optional-mlc-minilang-parser-ml-694589155) | `mlc/minilang_parser.ml:8239` | 9 | 12 | 9 | 8 | 1 | 834.06 | 57.52 |
| [`mlc.minilang_parser._ctor_dispatch`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-dispatch-function-ctor-dispatch-qname-st-methods-arity-access-mlc-minilang-parser-ml-1764945944) | `mlc/minilang_parser.ml:8267` | 76 | 68 | 21 | 48 | 5 | 5846.68 | 29.77 |
| [`mlc.minilang_parser._ctor_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-error-function-ctor-error-message-mlc-minilang-parser-ml-1389070165) | `mlc/minilang_parser.ml:8250` | 4 | 2 | 1 | 0 | 0 | 332.84 | 69.07 |
| [`mlc.minilang_parser._ctor_literal_type`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-literal-type-function-ctor-literal-type-expr-context-mlc-minilang-parser-ml-1821521596) | `mlc/minilang_parser.ml:8034` | 15 | 18 | 14 | 16 | 3 | 930.28 | 51.68 |
| [`mlc.minilang_parser._ctor_rank`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ctor-rank-function-ctor-rank-method-indices-mlc-minilang-parser-ml-1552945244) | `mlc/minilang_parser.ml:8052` | 10 | 7 | 4 | 6 | 3 | 330.69 | 60.01 |
| [`mlc.minilang_parser._decode_string_raw`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-decode-string-raw-function-decode-string-raw-raw-pos-mlc-minilang-parser-ml-1493201470) | `mlc/minilang_parser.ml:2135` | 73 | 95 | 32 | 66 | 4 | 3873.72 | 29.93 |
| [`mlc.minilang_parser._decode_string_token`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-decode-string-token-function-decode-string-token-tok-mlc-minilang-parser-ml-445520760) | `mlc/minilang_parser.ml:2229` | 9 | 6 | 2 | 1 | 1 | 272.63 | 61.86 |
| [`mlc.minilang_parser._event_members`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-event-members-function-event-members-name-parsed-pos-mlc-minilang-parser-ml-2069179310) | `mlc/minilang_parser.ml:3537` | 45 | 33 | 6 | 6 | 2 | 4123.46 | 37.82 |
| [`mlc.minilang_parser._expect_block_nl`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-expect-block-nl-function-expect-block-nl-mlc-minilang-parser-ml-1670597970) | `mlc/minilang_parser.ml:3067` | 6 | 3 | 3 | 2 | 1 | 85.11 | 69.11 |
| [`mlc.minilang_parser._expect_end_of`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-expect-end-of-function-expect-end-of-what-mlc-minilang-parser-ml-804933884) | `mlc/minilang_parser.ml:3083` | 11 | 9 | 5 | 4 | 1 | 338.58 | 58.9 |
| [`mlc.minilang_parser._expect_kind`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-expect-kind-function-expect-kind-kind-mlc-minilang-parser-ml-1844846740) | `mlc/minilang_parser.ml:2064` | 8 | 5 | 2 | 1 | 1 | 255.41 | 63.18 |
| [`mlc.minilang_parser._expect_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-expect-value-function-expect-value-kind-value-mlc-minilang-parser-ml-731699205) | `mlc/minilang_parser.ml:2075` | 8 | 5 | 3 | 2 | 1 | 326.9 | 62.29 |
| [`mlc.minilang_parser._function_attributes`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-function-attributes-function-function-attributes-mlc-minilang-parser-ml-243105206) | `mlc/minilang_parser.ml:3488` | 28 | 26 | 9 | 20 | 4 | 665.86 | 47.45 |
| [`mlc.minilang_parser._has_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-has-error-function-has-error-mlc-minilang-parser-ml-1971325894) | `mlc/minilang_parser.ml:1974` | 4 | 2 | 1 | 0 | 0 | 30 | 76.39 |
| [`mlc.minilang_parser._hex_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-hex-value-function-hex-value-ch-mlc-minilang-parser-ml-1017679913) | `mlc/minilang_parser.ml:2093` | 7 | 8 | 7 | 6 | 1 | 301.85 | 63.26 |
| [`mlc.minilang_parser._is_allowed_type_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-is-allowed-type-name-function-is-allowed-type-name-ty-mlc-minilang-parser-ml-162027275) | `mlc/minilang_parser.ml:2941` | 3 | 1 | 1 | 0 | 0 | 263.11 | 72.51 |
| [`mlc.minilang_parser._is_case_value_continuation_start`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-is-case-value-continuation-start-function-is-case-value-continuation-start-tok-mlc-minilang-parser-ml-68020650) | `mlc/minilang_parser.ml:3395` | 12 | 7 | 12 | 11 | 1 | 499.26 | 55.95 |
| [`mlc.minilang_parser._is_end_of`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-is-end-of-function-is-end-of-what-mlc-minilang-parser-ml-1035425624) | `mlc/minilang_parser.ml:3076` | 4 | 2 | 1 | 0 | 0 | 220.89 | 70.32 |
| [`mlc.minilang_parser._is_float_literal`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-is-float-literal-function-is-float-literal-text-mlc-minilang-parser-ml-678204817) | `mlc/minilang_parser.ml:2806` | 9 | 9 | 10 | 10 | 2 | 466.76 | 59.15 |
| [`mlc.minilang_parser._isAlpha`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-isalpha-function-isalpha-ch-mlc-minilang-parser-ml-393200357) | `mlc/minilang_parser.ml:1038` | 4 | 2 | 1 | 0 | 0 | 137.61 | 71.76 |
| [`mlc.minilang_parser._isDigit`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-isdigit-function-isdigit-ch-mlc-minilang-parser-ml-110395897) | `mlc/minilang_parser.ml:1024` | 4 | 2 | 1 | 0 | 0 | 82.04 | 73.33 |
| [`mlc.minilang_parser._isHexDigit`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-ishexdigit-function-ishexdigit-ch-mlc-minilang-parser-ml-9886191) | `mlc/minilang_parser.ml:1031` | 4 | 2 | 1 | 0 | 0 | 185.84 | 70.84 |
| [`mlc.minilang_parser._isIdentPart`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-isidentpart-function-isidentpart-ch-as-string-returns-bool-mlc-minilang-parser-ml-51937513) | `mlc/minilang_parser.ml:1051` | 3 | 1 | 1 | 0 | 0 | 79.95 | 76.13 |
| [`mlc.minilang_parser._isIdentStart`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-isidentstart-function-isidentstart-ch-as-string-returns-bool-mlc-minilang-parser-ml-121077475) | `mlc/minilang_parser.ml:1045` | 3 | 1 | 1 | 0 | 0 | 78.14 | 76.2 |
| [`mlc.minilang_parser._isKeyword`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-iskeyword-function-iskeyword-word-mlc-minilang-parser-ml-228355970) | `mlc/minilang_parser.ml:1057` | 8 | 4 | 3 | 3 | 2 | 153.8 | 64.58 |
| [`mlc.minilang_parser._lang_access_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-access-name-function-lang-access-name-qname-raw-mlc-minilang-parser-ml-1520633300) | `mlc/minilang_parser.ml:7055` | 25 | 31 | 18 | 28 | 3 | 1447.91 | 44.95 |
| [`mlc.minilang_parser._lang_access_typed_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-access-typed-name-function-lang-access-typed-name-current-receiver-raw-mlc-minilang-parser-ml-744902934) | `mlc/minilang_parser.ml:7190` | 40 | 40 | 20 | 29 | 3 | 1916.88 | 39.38 |
| [`mlc.minilang_parser._lang_add_unique`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-add-unique-function-lang-add-unique-items-value-mlc-minilang-parser-ml-1937050863) | `mlc/minilang_parser.ml:6082` | 4 | 3 | 2 | 1 | 1 | 125.1 | 71.91 |
| [`mlc.minilang_parser._lang_apply_contracts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-apply-contracts-function-lang-apply-contracts-fn-mlc-minilang-parser-ml-1085961450) | `mlc/minilang_parser.ml:5791` | 7 | 7 | 3 | 2 | 1 | 291.43 | 63.9 |
| [`mlc.minilang_parser._lang_apply_parameter_contracts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-apply-parameter-contracts-function-lang-apply-parameter-contracts-fn-mlc-minilang-parser-ml-975369642) | `mlc/minilang_parser.ml:5767` | 18 | 16 | 10 | 16 | 3 | 1217.52 | 49.67 |
| [`mlc.minilang_parser._lang_arr_has`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-arr-has-function-lang-arr-has-items-wanted-mlc-minilang-parser-ml-12505773) | `mlc/minilang_parser.ml:6913` | 7 | 6 | 5 | 5 | 2 | 267.19 | 63.9 |
| [`mlc.minilang_parser._lang_await_helper`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-await-helper-function-lang-await-helper-mlc-minilang-parser-ml-1301921598) | `mlc/minilang_parser.ml:6671` | 13 | 11 | 1 | 0 | 0 | 1919.02 | 52.58 |
| [`mlc.minilang_parser._lang_call`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-call-function-lang-call-name-args-node-mlc-minilang-parser-ml-1883001620) | `mlc/minilang_parser.ml:5705` | 3 | 1 | 1 | 0 | 0 | 157.17 | 74.08 |
| [`mlc.minilang_parser._lang_class_find_method`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-class-find-method-function-lang-class-find-method-qname-method-name-mlc-minilang-parser-ml-585007063) | `mlc/minilang_parser.ml:7001` | 12 | 11 | 8 | 10 | 3 | 639.53 | 55.74 |
| [`mlc.minilang_parser._lang_class_find_method_owner`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-class-find-method-owner-function-lang-class-find-method-owner-qname-method-name-mlc-minilang-parser-ml-1376119467) | `mlc/minilang_parser.ml:7016` | 12 | 11 | 8 | 10 | 3 | 628.96 | 55.79 |
| [`mlc.minilang_parser._lang_class_method_hidden`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-class-method-hidden-function-lang-class-method-hidden-st-name-mlc-minilang-parser-ml-316330768) | `mlc/minilang_parser.ml:7043` | 9 | 6 | 5 | 7 | 3 | 325.48 | 60.92 |
| [`mlc.minilang_parser._lang_class_method_visibility`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-class-method-visibility-function-lang-class-method-visibility-st-name-mlc-minilang-parser-ml-712050468) | `mlc/minilang_parser.ml:7031` | 9 | 6 | 5 | 7 | 3 | 328.76 | 60.89 |
| [`mlc.minilang_parser._lang_collect_contracts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-collect-contracts-function-lang-collect-contracts-body-prefix-packages-void-nested-false-mlc-minilang-parser-ml-1205690289) | `mlc/minilang_parser.ml:6923` | 27 | 20 | 11 | 17 | 3 | 1417.65 | 45.23 |
| [`mlc.minilang_parser._lang_expand_class`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-expand-class-function-lang-expand-class-item-visiting-mlc-minilang-parser-ml-1865848904) | `mlc/minilang_parser.ml:7317` | 88 | 93 | 55 | 96 | 4 | 7031.35 | 23.25 |
| [`mlc.minilang_parser._lang_expand_classes`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-expand-classes-function-lang-expand-classes-program-mlc-minilang-parser-ml-501731874) | `mlc/minilang_parser.ml:7683` | 50 | 48 | 30 | 64 | 5 | 2874.52 | 34.69 |
| [`mlc.minilang_parser._lang_expand_interface`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-expand-interface-function-lang-expand-interface-qname-path-mlc-minilang-parser-ml-592850977) | `mlc/minilang_parser.ml:7838` | 60 | 63 | 30 | 79 | 7 | 3350.27 | 32.49 |
| [`mlc.minilang_parser._lang_fail`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-fail-function-lang-fail-message-mlc-minilang-parser-ml-1582786325) | `mlc/minilang_parser.ml:5668` | 4 | 3 | 2 | 1 | 1 | 70.31 | 73.66 |
| [`mlc.minilang_parser._lang_find_interface`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-find-interface-function-lang-find-interface-raw-name-prefix-mlc-minilang-parser-ml-339764222) | `mlc/minilang_parser.ml:7738` | 24 | 23 | 11 | 16 | 3 | 1108.26 | 47.09 |
| [`mlc.minilang_parser._lang_find_struct_item`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-find-struct-item-function-lang-find-struct-item-raw-name-prefix-mlc-minilang-parser-ml-412005014) | `mlc/minilang_parser.ml:6974` | 24 | 23 | 11 | 16 | 3 | 1059.13 | 47.23 |
| [`mlc.minilang_parser._lang_fresh`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-fresh-function-lang-fresh-stem-mlc-minilang-parser-ml-625788787) | `mlc/minilang_parser.ml:5677` | 5 | 3 | 1 | 0 | 0 | 83.76 | 71.15 |
| [`mlc.minilang_parser._lang_guard_returns`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-guard-returns-function-lang-guard-returns-body-return-type-return-optional-mlc-minilang-parser-ml-24790194) | `mlc/minilang_parser.ml:5714` | 50 | 43 | 23 | 44 | 4 | 2481.03 | 36.08 |
| [`mlc.minilang_parser._lang_interface_qname`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-interface-qname-function-lang-interface-qname-raw-name-prefix-mlc-minilang-parser-ml-818476150) | `mlc/minilang_parser.ml:7765` | 23 | 22 | 11 | 16 | 3 | 981.4 | 47.87 |
| [`mlc.minilang_parser._lang_interface_signature_matches`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-interface-signature-matches-function-lang-interface-signature-matches-required-actual-mlc-minilang-parser-ml-1141437533) | `mlc/minilang_parser.ml:7814` | 21 | 26 | 18 | 28 | 3 | 1414.03 | 46.68 |
| [`mlc.minilang_parser._lang_iterator_append`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-iterator-append-function-lang-iterator-append-yield-stmt-fn-names-mlc-minilang-parser-ml-1781774224) | `mlc/minilang_parser.ml:5969` | 26 | 24 | 4 | 3 | 1 | 3255.17 | 44 |
| [`mlc.minilang_parser._lang_lazy_collect_names`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lazy-collect-names-function-lang-lazy-collect-names-state-body-mlc-minilang-parser-ml-1375518483) | `mlc/minilang_parser.ml:6187` | 43 | 29 | 20 | 42 | 4 | 1980 | 38.59 |
| [`mlc.minilang_parser._lang_lazy_compile_seq`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lazy-compile-seq-function-lang-lazy-compile-seq-state-body-cont-break-target-continue-target-mlc-minilang-parser-ml-1854624785) | `mlc/minilang_parser.ml:6233` | 172 | 157 | 31 | 61 | 4 | 14471.23 | 17.93 |
| [`mlc.minilang_parser._lang_lazy_contains_yield`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lazy-contains-yield-function-lang-lazy-contains-yield-st-mlc-minilang-parser-ml-940831165) | `mlc/minilang_parser.ml:6131` | 53 | 41 | 33 | 83 | 6 | 2289.88 | 34.42 |
| [`mlc.minilang_parser._lang_lazy_jump`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lazy-jump-function-lang-lazy-jump-state-target-node-mlc-minilang-parser-ml-46189424) | `mlc/minilang_parser.ml:6122` | 6 | 4 | 1 | 0 | 0 | 293.25 | 65.62 |
| [`mlc.minilang_parser._lang_lazy_reserve`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lazy-reserve-function-lang-lazy-reserve-state-mlc-minilang-parser-ml-79448599) | `mlc/minilang_parser.ml:6115` | 4 | 2 | 1 | 0 | 0 | 130.8 | 71.91 |
| [`mlc.minilang_parser._lang_lower_async`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-async-function-lang-lower-async-fn-mlc-minilang-parser-ml-1610227462) | `mlc/minilang_parser.ml:6634` | 28 | 22 | 5 | 6 | 2 | 2847.32 | 43.57 |
| [`mlc.minilang_parser._lang_lower_block`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-block-function-lang-lower-block-body-function-depth-mlc-minilang-parser-ml-809020114) | `mlc/minilang_parser.ml:6880` | 16 | 12 | 6 | 8 | 3 | 610.05 | 53.42 |
| [`mlc.minilang_parser._lang_lower_expr`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-expr-function-lang-lower-expr-expr-prelude-mlc-minilang-parser-ml-824621110) | `mlc/minilang_parser.ml:5801` | 159 | 129 | 54 | 110 | 7 | 10777.98 | 16.48 |
| [`mlc.minilang_parser._lang_lower_iterator`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-iterator-function-lang-lower-iterator-fn-mlc-minilang-parser-ml-1990187370) | `mlc/minilang_parser.ml:6043` | 22 | 22 | 2 | 1 | 1 | 2199.07 | 47.05 |
| [`mlc.minilang_parser._lang_lower_lazy_iterator`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-lazy-iterator-function-lang-lower-lazy-iterator-fn-mlc-minilang-parser-ml-1036584840) | `mlc/minilang_parser.ml:6408` | 45 | 40 | 11 | 15 | 3 | 3727.32 | 37.45 |
| [`mlc.minilang_parser._lang_lower_method_overloads`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-method-overloads-function-lang-lower-method-overloads-mlc-minilang-parser-ml-1890346586) | `mlc/minilang_parser.ml:7568` | 111 | 110 | 46 | 112 | 5 | 6169.5 | 22.66 |
| [`mlc.minilang_parser._lang_lower_stmt`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-lower-stmt-function-lang-lower-stmt-st-function-depth-mlc-minilang-parser-ml-1800530555) | `mlc/minilang_parser.ml:6722` | 150 | 124 | 54 | 115 | 6 | 8592.17 | 17.72 |
| [`mlc.minilang_parser._lang_make_class_factories`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-make-class-factories-function-lang-make-class-factories-mlc-minilang-parser-ml-1743427430) | `mlc/minilang_parser.ml:8414` | 113 | 95 | 31 | 88 | 5 | 6759.73 | 24.23 |
| [`mlc.minilang_parser._lang_mangle_classes`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-mangle-classes-function-lang-mangle-classes-mlc-minilang-parser-ml-25771846) | `mlc/minilang_parser.ml:7973` | 27 | 23 | 16 | 34 | 4 | 1559.92 | 44.27 |
| [`mlc.minilang_parser._lang_member_qname`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-member-qname-function-lang-member-qname-expr-mlc-minilang-parser-ml-77403697) | `mlc/minilang_parser.ml:7233` | 9 | 8 | 5 | 5 | 2 | 326.9 | 60.91 |
| [`mlc.minilang_parser._lang_method_receivers`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-method-receivers-function-lang-method-receivers-method-current-has-this-true-mlc-minilang-parser-ml-2114660154) | `mlc/minilang_parser.ml:7148` | 39 | 40 | 21 | 58 | 5 | 2149.46 | 39.13 |
| [`mlc.minilang_parser._lang_method_writes`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-method-writes-function-lang-method-writes-body-mlc-minilang-parser-ml-1626532918) | `mlc/minilang_parser.ml:7122` | 23 | 24 | 12 | 19 | 3 | 1245.45 | 47.01 |
| [`mlc.minilang_parser._lang_normalize_super_args`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-normalize-super-args-function-lang-normalize-super-args-expr-method-mlc-minilang-parser-ml-736283508) | `mlc/minilang_parser.ml:7257` | 57 | 55 | 26 | 69 | 6 | 2923.67 | 33.93 |
| [`mlc.minilang_parser._lang_num`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-num-function-lang-num-value-node-mlc-minilang-parser-ml-448227959) | `mlc/minilang_parser.ml:5693` | 3 | 1 | 1 | 0 | 0 | 125.02 | 74.77 |
| [`mlc.minilang_parser._lang_receiver_get`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-receiver-get-function-lang-receiver-get-pairs-name-mlc-minilang-parser-ml-229832680) | `mlc/minilang_parser.ml:7097` | 7 | 6 | 5 | 5 | 2 | 307.67 | 63.47 |
| [`mlc.minilang_parser._lang_receiver_set`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-receiver-set-function-lang-receiver-set-pairs-name-qname-mlc-minilang-parser-ml-2012244876) | `mlc/minilang_parser.ml:7111` | 8 | 6 | 4 | 6 | 3 | 320.43 | 62.22 |
| [`mlc.minilang_parser._lang_receiver_type`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-receiver-type-function-lang-receiver-type-name-mlc-minilang-parser-ml-1144396101) | `mlc/minilang_parser.ml:7105` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.minilang_parser._lang_remove_interfaces`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-remove-interfaces-function-lang-remove-interfaces-body-mlc-minilang-parser-ml-1622339556) | `mlc/minilang_parser.ml:8530` | 11 | 11 | 6 | 7 | 2 | 478.22 | 57.71 |
| [`mlc.minilang_parser._lang_resolve_class_type`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-resolve-class-type-function-lang-resolve-class-type-raw-current-mlc-minilang-parser-ml-1961496897) | `mlc/minilang_parser.ml:7083` | 11 | 11 | 8 | 8 | 2 | 581.39 | 56.85 |
| [`mlc.minilang_parser._lang_resolve_import_alias`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-resolve-import-alias-function-lang-resolve-import-alias-name-mlc-minilang-parser-ml-2119537265) | `mlc/minilang_parser.ml:6955` | 16 | 17 | 9 | 13 | 3 | 763.37 | 52.34 |
| [`mlc.minilang_parser._lang_rewrite_yields`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-rewrite-yields-function-lang-rewrite-yields-body-fn-names-mlc-minilang-parser-ml-1323349854) | `mlc/minilang_parser.ml:5998` | 42 | 33 | 18 | 33 | 4 | 1953.04 | 39.13 |
| [`mlc.minilang_parser._lang_select_helper`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-select-helper-function-lang-select-helper-mlc-minilang-parser-ml-1613669244) | `mlc/minilang_parser.ml:6691` | 26 | 24 | 1 | 0 | 0 | 4099.91 | 43.7 |
| [`mlc.minilang_parser._lang_sort_strings`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-sort-strings-function-lang-sort-strings-items-mlc-minilang-parser-ml-356175926) | `mlc/minilang_parser.ml:6089` | 23 | 18 | 9 | 20 | 5 | 723.79 | 49.06 |
| [`mlc.minilang_parser._lang_static_access_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-static-access-name-function-lang-static-access-name-qname-receiver-raw-mlc-minilang-parser-ml-748377603) | `mlc/minilang_parser.ml:7245` | 9 | 10 | 5 | 4 | 1 | 383.78 | 60.42 |
| [`mlc.minilang_parser._lang_validate_interfaces`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-validate-interfaces-function-lang-validate-interfaces-program-mlc-minilang-parser-ml-171382428) | `mlc/minilang_parser.ml:7903` | 65 | 59 | 28 | 81 | 7 | 3616.15 | 31.77 |
| [`mlc.minilang_parser._lang_var`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-var-function-lang-var-name-node-mlc-minilang-parser-ml-172090983) | `mlc/minilang_parser.ml:5687` | 3 | 1 | 1 | 0 | 0 | 125.02 | 74.77 |
| [`mlc.minilang_parser._lang_void`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-lang-void-function-lang-void-node-mlc-minilang-parser-ml-1408191438) | `mlc/minilang_parser.ml:5699` | 3 | 1 | 1 | 0 | 0 | 117.21 | 74.97 |
| [`mlc.minilang_parser._line_col`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-line-col-function-line-col-source-pos-mlc-minilang-parser-ml-36477455) | `mlc/minilang_parser.ml:1802` | 17 | 14 | 5 | 5 | 2 | 404.17 | 54.24 |
| [`mlc.minilang_parser._match_kind`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-match-kind-function-match-kind-kind-mlc-minilang-parser-ml-1282613646) | `mlc/minilang_parser.ml:2045` | 6 | 5 | 2 | 1 | 1 | 118.54 | 68.24 |
| [`mlc.minilang_parser._match_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-match-value-function-match-value-kind-value-mlc-minilang-parser-ml-1343077697) | `mlc/minilang_parser.ml:2054` | 7 | 7 | 3 | 2 | 1 | 185.84 | 65.27 |
| [`mlc.minilang_parser._method_dispatch`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-method-dispatch-function-method-dispatch-name-methods-arity-direct-origin-static-method-mlc-minilang-parser-ml-1080617385) | `mlc/minilang_parser.ml:7425` | 85 | 76 | 26 | 55 | 5 | 6962.15 | 27.51 |
| [`mlc.minilang_parser._modern_abi_type`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-abi-type-function-modern-abi-type-mlc-minilang-parser-ml-665602246) | `mlc/minilang_parser.ml:9749` | 5 | 5 | 3 | 2 | 1 | 188.87 | 68.41 |
| [`mlc.minilang_parser._modern_assignment`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-assignment-function-modern-assignment-start-require-semicolon-true-mlc-minilang-parser-ml-1780987808) | `mlc/minilang_parser.ml:9048` | 47 | 58 | 27 | 40 | 3 | 2529.67 | 36.07 |
| [`mlc.minilang_parser._modern_binding`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-binding-function-modern-binding-start-result-marker-require-semicolon-true-mlc-minilang-parser-ml-300635479) | `mlc/minilang_parser.ml:9015` | 16 | 19 | 8 | 8 | 2 | 787.65 | 52.38 |
| [`mlc.minilang_parser._modern_body`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-body-function-modern-body-namespace-body-false-mlc-minilang-parser-ml-1214526966) | `mlc/minilang_parser.ml:8893` | 30 | 32 | 14 | 25 | 3 | 1490.48 | 43.68 |
| [`mlc.minilang_parser._modern_cfor`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-cfor-function-modern-cfor-start-mlc-minilang-parser-ml-909737994) | `mlc/minilang_parser.ml:9165` | 28 | 34 | 9 | 8 | 1 | 1941.07 | 44.2 |
| [`mlc.minilang_parser._modern_condition`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-condition-function-modern-condition-mlc-minilang-parser-ml-566486430) | `mlc/minilang_parser.ml:8870` | 8 | 8 | 3 | 2 | 1 | 152 | 64.62 |
| [`mlc.minilang_parser._modern_contract`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-contract-function-modern-contract-mlc-minilang-parser-ml-1531463886) | `mlc/minilang_parser.ml:8719` | 7 | 4 | 3 | 2 | 1 | 178.38 | 65.4 |
| [`mlc.minilang_parser._modern_enum`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-enum-function-modern-enum-start-mlc-minilang-parser-ml-141295858) | `mlc/minilang_parser.ml:9713` | 33 | 32 | 14 | 31 | 4 | 1053.67 | 43.83 |
| [`mlc.minilang_parser._modern_extern`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-extern-function-modern-extern-start-mlc-minilang-parser-ml-1592257506) | `mlc/minilang_parser.ml:9757` | 64 | 77 | 27 | 51 | 4 | 3024 | 32.6 |
| [`mlc.minilang_parser._modern_for_initializers`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-for-initializers-function-modern-for-initializers-mlc-minilang-parser-ml-2108464918) | `mlc/minilang_parser.ml:9119` | 38 | 39 | 14 | 22 | 3 | 1254.41 | 41.96 |
| [`mlc.minilang_parser._modern_for_statements`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-for-statements-function-modern-for-statements-terminator-mlc-minilang-parser-ml-1446634419) | `mlc/minilang_parser.ml:9100` | 16 | 15 | 6 | 8 | 2 | 480.56 | 54.15 |
| [`mlc.minilang_parser._modern_function`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-function-function-modern-function-start-modifiers-result-name-method-false-signature-false-constructor-false-mlc-minilang-parser-ml-2038666409) | `mlc/minilang_parser.ml:8954` | 58 | 66 | 36 | 53 | 3 | 3314.68 | 32.04 |
| [`mlc.minilang_parser._modern_increment`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-increment-function-modern-increment-start-target-op-symbol-mlc-minilang-parser-ml-1925761041) | `mlc/minilang_parser.ml:9034` | 11 | 9 | 3 | 2 | 1 | 498.55 | 57.99 |
| [`mlc.minilang_parser._modern_interface`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-interface-function-modern-interface-start-mlc-minilang-parser-ml-2006378178) | `mlc/minilang_parser.ml:9454` | 34 | 42 | 15 | 26 | 3 | 1476.75 | 42.38 |
| [`mlc.minilang_parser._modern_lambda_ahead`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-lambda-ahead-function-modern-lambda-ahead-mlc-minilang-parser-ml-1366284062) | `mlc/minilang_parser.ml:8753` | 18 | 20 | 11 | 15 | 2 | 743.27 | 51.03 |
| [`mlc.minilang_parser._modern_lazy_modifier_ahead`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-lazy-modifier-ahead-function-modern-lazy-modifier-ahead-mlc-minilang-parser-ml-1430030776) | `mlc/minilang_parser.ml:8926` | 10 | 9 | 7 | 8 | 2 | 312.48 | 59.78 |
| [`mlc.minilang_parser._modern_match_ahead`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-match-ahead-function-modern-match-ahead-mlc-minilang-parser-ml-1806936702) | `mlc/minilang_parser.ml:9387` | 13 | 11 | 5 | 8 | 3 | 366.63 | 57.07 |
| [`mlc.minilang_parser._modern_modifiers`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-modifiers-function-modern-modifiers-mlc-minilang-parser-ml-2060850424) | `mlc/minilang_parser.ml:8939` | 12 | 12 | 4 | 5 | 2 | 767.78 | 55.72 |
| [`mlc.minilang_parser._modern_operator`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-operator-function-modern-operator-start-owner-result-modifiers-methods-mlc-minilang-parser-ml-1546793476) | `mlc/minilang_parser.ml:9666` | 44 | 65 | 34 | 47 | 5 | 3877.31 | 34.45 |
| [`mlc.minilang_parser._modern_option_parts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-option-parts-function-modern-option-parts-argument-filename-pos-mlc-minilang-parser-ml-2015819594) | `mlc/minilang_parser.ml:9900` | 14 | 13 | 12 | 11 | 1 | 1134.49 | 51.99 |
| [`mlc.minilang_parser._modern_parameters`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-parameters-function-modern-parameters-mlc-minilang-parser-ml-191178134) | `mlc/minilang_parser.ml:8774` | 42 | 49 | 16 | 30 | 3 | 1676.55 | 39.86 |
| [`mlc.minilang_parser._modern_parse_asm`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-parse-asm-function-modern-parse-asm-mlc-minilang-parser-ml-1162466462) | `mlc/minilang_parser.ml:9824` | 73 | 96 | 40 | 74 | 4 | 4714.01 | 28.25 |
| [`mlc.minilang_parser._modern_parse_lambda`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-parse-lambda-function-modern-parse-lambda-mlc-minilang-parser-ml-593359406) | `mlc/minilang_parser.ml:8819` | 19 | 26 | 10 | 10 | 2 | 1288.76 | 48.98 |
| [`mlc.minilang_parser._modern_parse_new`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-parse-new-function-modern-parse-new-mlc-minilang-parser-ml-1764988748) | `mlc/minilang_parser.ml:8841` | 20 | 21 | 6 | 6 | 2 | 787.28 | 50.53 |
| [`mlc.minilang_parser._modern_require_type_close`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-require-type-close-function-modern-require-type-close-mlc-minilang-parser-ml-1876476170) | `mlc/minilang_parser.ml:8704` | 3 | 2 | 2 | 1 | 1 | 101.58 | 75.27 |
| [`mlc.minilang_parser._modern_semicolon`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-semicolon-function-modern-semicolon-mlc-minilang-parser-ml-1541512414) | `mlc/minilang_parser.ml:8864` | 3 | 1 | 1 | 0 | 0 | 28.07 | 79.32 |
| [`mlc.minilang_parser._modern_statement`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-statement-function-modern-statement-mlc-minilang-parser-ml-977746794) | `mlc/minilang_parser.ml:9198` | 185 | 218 | 108 | 171 | 4 | 10736.21 | 7.79 |
| [`mlc.minilang_parser._modern_struct`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-struct-function-modern-struct-start-mlc-minilang-parser-ml-1756732170) | `mlc/minilang_parser.ml:9491` | 172 | 197 | 82 | 168 | 4 | 9916.14 | 12.22 |
| [`mlc.minilang_parser._modern_switch`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-switch-function-modern-switch-start-mlc-minilang-parser-ml-606865418) | `mlc/minilang_parser.ml:9403` | 48 | 54 | 18 | 39 | 4 | 1783.88 | 38.14 |
| [`mlc.minilang_parser._modern_sync`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-sync-function-modern-sync-mlc-minilang-parser-ml-288040106) | `mlc/minilang_parser.ml:8881` | 9 | 10 | 8 | 11 | 2 | 413.64 | 59.79 |
| [`mlc.minilang_parser._modern_type_close`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-type-close-function-modern-type-close-mlc-minilang-parser-ml-1399011766) | `mlc/minilang_parser.ml:8688` | 10 | 8 | 4 | 3 | 1 | 252.17 | 60.83 |
| [`mlc.minilang_parser._modern_type_end`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-type-end-function-modern-type-end-index-mlc-minilang-parser-ml-28286022) | `mlc/minilang_parser.ml:8730` | 20 | 22 | 17 | 20 | 2 | 956.44 | 48.46 |
| [`mlc.minilang_parser._modern_type_token`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-type-token-function-modern-type-token-tok-mlc-minilang-parser-ml-459620868) | `mlc/minilang_parser.ml:8710` | 6 | 6 | 3 | 2 | 1 | 243 | 65.92 |
| [`mlc.minilang_parser._modern_word`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-modern-word-function-modern-word-word-mlc-minilang-parser-ml-1853648918) | `mlc/minilang_parser.ml:8679` | 6 | 5 | 2 | 1 | 1 | 201.74 | 66.62 |
| [`mlc.minilang_parser._named_factories`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-named-factories-function-named-factories-qname-st-methods-mlc-minilang-parser-ml-415379877) | `mlc/minilang_parser.ml:8347` | 63 | 58 | 20 | 46 | 5 | 4484.31 | 32.49 |
| [`mlc.minilang_parser._new_function_node`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-new-function-node-function-new-function-node-name-params-body-is-static-is-inline-is-synchronized-param-types-param-optional-param-defaults-variadic-index-return-type-return-optional-is-async-is-iterator-pos-filename-mlc-minilang-parser-ml-1740795503) | `mlc/minilang_parser.ml:1001` | 3 | 1 | 1 | 0 | 0 | 525.04 | 70.41 |
| [`mlc.minilang_parser._overload_signature`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-overload-signature-function-overload-signature-method-mlc-minilang-parser-ml-613189595) | `mlc/minilang_parser.ml:7410` | 12 | 10 | 5 | 9 | 3 | 432.43 | 57.33 |
| [`mlc.minilang_parser._parse_array_type_suffix`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-array-type-suffix-function-parse-array-type-suffix-name-mlc-minilang-parser-ml-685424973) | `mlc/minilang_parser.ml:2628` | 20 | 20 | 7 | 6 | 1 | 755.42 | 50.52 |
| [`mlc.minilang_parser._parse_asm_expr`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-asm-expr-function-parse-asm-expr-mlc-minilang-parser-ml-2137069054) | `mlc/minilang_parser.ml:2511` | 89 | 102 | 42 | 71 | 3 | 4936.39 | 25.97 |
| [`mlc.minilang_parser._parse_base_int`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-base-int-function-parse-base-int-raw-start-index-base-mlc-minilang-parser-ml-17195282) | `mlc/minilang_parser.ml:2241` | 9 | 7 | 4 | 4 | 2 | 279.69 | 61.51 |
| [`mlc.minilang_parser._parse_block_until`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-block-until-function-parse-block-until-stop-keywords-end-type-start-pos-mlc-minilang-parser-ml-2139376230) | `mlc/minilang_parser.ml:3410` | 38 | 30 | 12 | 24 | 4 | 1259.9 | 42.22 |
| [`mlc.minilang_parser._parse_block_until_end`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-block-until-end-function-parse-block-until-end-end-type-start-pos-mlc-minilang-parser-ml-1915823777) | `mlc/minilang_parser.ml:3301` | 32 | 25 | 8 | 17 | 4 | 927.1 | 45.31 |
| [`mlc.minilang_parser._parse_call_arguments`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-call-arguments-function-parse-call-arguments-mlc-minilang-parser-ml-684252158) | `mlc/minilang_parser.ml:2763` | 40 | 39 | 12 | 18 | 3 | 1394.06 | 41.42 |
| [`mlc.minilang_parser._parse_dotted_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-dotted-name-function-parse-dotted-name-mlc-minilang-parser-ml-475088762) | `mlc/minilang_parser.ml:3097` | 11 | 10 | 4 | 4 | 2 | 259.15 | 59.85 |
| [`mlc.minilang_parser._parse_expr`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-expr-function-parse-expr-min-prec-mlc-minilang-parser-ml-1451801121) | `mlc/minilang_parser.ml:2947` | 74 | 73 | 36 | 69 | 4 | 3985.15 | 29.17 |
| [`mlc.minilang_parser._parse_expr_list`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-expr-list-function-parse-expr-list-end-kind-mlc-minilang-parser-ml-471735646) | `mlc/minilang_parser.ml:2336` | 23 | 23 | 7 | 11 | 3 | 595 | 49.93 |
| [`mlc.minilang_parser._parse_extern_param`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-extern-param-function-parse-extern-param-mlc-minilang-parser-ml-1936636852) | `mlc/minilang_parser.ml:3127` | 24 | 18 | 9 | 9 | 2 | 830.94 | 48.24 |
| [`mlc.minilang_parser._parse_extern_param_list`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-extern-param-list-function-parse-extern-param-list-end-kind-mlc-minilang-parser-ml-889062222) | `mlc/minilang_parser.ml:3154` | 23 | 23 | 7 | 11 | 3 | 590 | 49.95 |
| [`mlc.minilang_parser._parse_float_literal`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-float-literal-function-parse-float-literal-raw-mlc-minilang-parser-ml-1448544044) | `mlc/minilang_parser.ml:2265` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.minilang_parser._parse_ident_list`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-ident-list-function-parse-ident-list-end-kind-mlc-minilang-parser-ml-791848414) | `mlc/minilang_parser.ml:3031` | 23 | 23 | 7 | 11 | 3 | 615.42 | 49.82 |
| [`mlc.minilang_parser._parse_int_literal`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-int-literal-function-parse-int-literal-raw-mlc-minilang-parser-ml-1603272168) | `mlc/minilang_parser.ml:2253` | 9 | 5 | 5 | 4 | 1 | 356.75 | 60.64 |
| [`mlc.minilang_parser._parse_namespace_def`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-namespace-def-function-parse-namespace-def-start-pos-mlc-minilang-parser-ml-467393215) | `mlc/minilang_parser.ml:3180` | 111 | 93 | 38 | 80 | 5 | 3807.73 | 25.2 |
| [`mlc.minilang_parser._parse_parameter_list`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-parameter-list-function-parse-parameter-list-mlc-minilang-parser-ml-351279608) | `mlc/minilang_parser.ml:2681` | 77 | 78 | 23 | 43 | 4 | 3302.62 | 31.12 |
| [`mlc.minilang_parser._parse_postfix`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-postfix-function-parse-postfix-mlc-minilang-parser-ml-956530126) | `mlc/minilang_parser.ml:2828` | 49 | 52 | 17 | 38 | 3 | 1938.99 | 37.82 |
| [`mlc.minilang_parser._parse_primary`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-primary-function-parse-primary-mlc-minilang-parser-ml-186727750) | `mlc/minilang_parser.ml:2362` | 133 | 131 | 63 | 102 | 4 | 7810.38 | 17.94 |
| [`mlc.minilang_parser._parse_stmt`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-function-parse-stmt-mlc-minilang-parser-ml-1644404112) | `mlc/minilang_parser.ml:3585` | 85 | 62 | 66 | 66 | 2 | 4361.99 | 23.55 |
| [`mlc.minilang_parser._parse_stmt_break`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-break-function-parse-stmt-break-start-pos-t-mlc-minilang-parser-ml-1876806755) | `mlc/minilang_parser.ml:3823` | 12 | 11 | 5 | 6 | 2 | 545.78 | 56.62 |
| [`mlc.minilang_parser._parse_stmt_const`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-const-function-parse-stmt-const-start-pos-t-mlc-minilang-parser-ml-1610490731) | `mlc/minilang_parser.ml:3767` | 11 | 12 | 4 | 3 | 1 | 403.55 | 58.5 |
| [`mlc.minilang_parser._parse_stmt_continue`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-continue-function-parse-stmt-continue-start-pos-t-mlc-minilang-parser-ml-1042039421) | `mlc/minilang_parser.ml:3840` | 5 | 3 | 1 | 0 | 0 | 131.69 | 69.78 |
| [`mlc.minilang_parser._parse_stmt_defer`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-defer-function-parse-stmt-defer-start-pos-t-mlc-minilang-parser-ml-999751397) | `mlc/minilang_parser.ml:3920` | 15 | 12 | 5 | 4 | 1 | 535.02 | 54.57 |
| [`mlc.minilang_parser._parse_stmt_enum`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-enum-function-parse-stmt-enum-start-pos-t-mlc-minilang-parser-ml-817767041) | `mlc/minilang_parser.ml:4534` | 67 | 60 | 18 | 38 | 4 | 2505.42 | 33.95 |
| [`mlc.minilang_parser._parse_stmt_extern`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-extern-function-parse-stmt-extern-start-pos-t-mlc-minilang-parser-ml-403281573) | `mlc/minilang_parser.ml:3940` | 82 | 84 | 29 | 44 | 3 | 4060.86 | 29.08 |
| [`mlc.minilang_parser._parse_stmt_for`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-for-function-parse-stmt-for-start-pos-t-mlc-minilang-parser-ml-1144812571) | `mlc/minilang_parser.ml:4874` | 35 | 44 | 15 | 19 | 2 | 1456.11 | 42.15 |
| [`mlc.minilang_parser._parse_stmt_function`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-function-function-parse-stmt-function-start-pos-t-mlc-minilang-parser-ml-95524909) | `mlc/minilang_parser.ml:4609` | 53 | 60 | 22 | 30 | 3 | 2427.62 | 35.72 |
| [`mlc.minilang_parser._parse_stmt_global`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-global-function-parse-stmt-global-start-pos-t-mlc-minilang-parser-ml-2138045605) | `mlc/minilang_parser.ml:3850` | 26 | 23 | 8 | 9 | 2 | 1053.14 | 46.89 |
| [`mlc.minilang_parser._parse_stmt_ident`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-ident-function-parse-stmt-ident-start-pos-first-tok-mlc-minilang-parser-ml-1453814254) | `mlc/minilang_parser.ml:4914` | 68 | 61 | 26 | 41 | 4 | 3083.63 | 32.1 |
| [`mlc.minilang_parser._parse_stmt_if`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-if-function-parse-stmt-if-start-pos-t-mlc-minilang-parser-ml-1322990389) | `mlc/minilang_parser.ml:4815` | 35 | 39 | 13 | 20 | 3 | 1496.27 | 42.34 |
| [`mlc.minilang_parser._parse_stmt_import`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-import-function-parse-stmt-import-start-pos-t-mlc-minilang-parser-ml-662978865) | `mlc/minilang_parser.ml:3735` | 27 | 24 | 9 | 11 | 2 | 930.28 | 46.78 |
| [`mlc.minilang_parser._parse_stmt_interface`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-interface-function-parse-stmt-interface-start-pos-tok-mlc-minilang-parser-ml-1030662077) | `mlc/minilang_parser.ml:4034` | 59 | 68 | 23 | 44 | 4 | 2941.52 | 33.99 |
| [`mlc.minilang_parser._parse_stmt_loop`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-loop-function-parse-stmt-loop-start-pos-t-mlc-minilang-parser-ml-117125565) | `mlc/minilang_parser.ml:4667` | 43 | 42 | 13 | 29 | 4 | 1499.05 | 40.38 |
| [`mlc.minilang_parser._parse_stmt_namespace`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-namespace-function-parse-stmt-namespace-start-pos-t-mlc-minilang-parser-ml-1071847403) | `mlc/minilang_parser.ml:3726` | 4 | 2 | 1 | 0 | 0 | 96 | 72.85 |
| [`mlc.minilang_parser._parse_stmt_package`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-package-function-parse-stmt-package-start-pos-t-mlc-minilang-parser-ml-421259793) | `mlc/minilang_parser.ml:3701` | 20 | 16 | 6 | 5 | 1 | 508.75 | 51.86 |
| [`mlc.minilang_parser._parse_stmt_print`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-print-function-parse-stmt-print-start-pos-t-mlc-minilang-parser-ml-256477979) | `mlc/minilang_parser.ml:3811` | 7 | 6 | 2 | 1 | 1 | 220.92 | 64.88 |
| [`mlc.minilang_parser._parse_stmt_recover`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-recover-function-parse-stmt-recover-stop-keywords-end-type-mlc-minilang-parser-ml-1546652525) | `mlc/minilang_parser.ml:4988` | 16 | 12 | 4 | 4 | 2 | 322.02 | 55.64 |
| [`mlc.minilang_parser._parse_stmt_return`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-return-function-parse-stmt-return-start-pos-t-mlc-minilang-parser-ml-86255477) | `mlc/minilang_parser.ml:3881` | 14 | 11 | 10 | 9 | 1 | 739.34 | 53.57 |
| [`mlc.minilang_parser._parse_stmt_struct`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-struct-function-parse-stmt-struct-start-pos-t-mlc-minilang-parser-ml-1886394821) | `mlc/minilang_parser.ml:4098` | 422 | 394 | 162 | 365 | 8 | 24354.13 | 0 |
| [`mlc.minilang_parser._parse_stmt_switch`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-switch-function-parse-stmt-switch-start-pos-t-mlc-minilang-parser-ml-1183801933) | `mlc/minilang_parser.ml:4720` | 82 | 79 | 22 | 59 | 5 | 3155.27 | 30.79 |
| [`mlc.minilang_parser._parse_stmt_synchronized`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-synchronized-function-parse-stmt-synchronized-start-pos-t-mlc-minilang-parser-ml-2088041877) | `mlc/minilang_parser.ml:3783` | 23 | 27 | 9 | 12 | 2 | 873.51 | 48.49 |
| [`mlc.minilang_parser._parse_stmt_while`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-while-function-parse-stmt-while-start-pos-t-mlc-minilang-parser-ml-272909159) | `mlc/minilang_parser.ml:4857` | 12 | 13 | 4 | 3 | 1 | 396.34 | 57.73 |
| [`mlc.minilang_parser._parse_stmt_yield`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-stmt-yield-function-parse-stmt-yield-start-pos-tok-mlc-minilang-parser-ml-1674674669) | `mlc/minilang_parser.ml:3900` | 15 | 14 | 11 | 10 | 1 | 766.36 | 52.67 |
| [`mlc.minilang_parser._parse_type_ref`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-type-ref-function-parse-type-ref-mlc-minilang-parser-ml-430222728) | `mlc/minilang_parser.ml:2603` | 22 | 20 | 9 | 9 | 2 | 747.94 | 49.38 |
| [`mlc.minilang_parser._parse_unary`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-unary-function-parse-unary-mlc-minilang-parser-ml-704063402) | `mlc/minilang_parser.ml:2880` | 49 | 46 | 18 | 23 | 2 | 1844.12 | 37.84 |
| [`mlc.minilang_parser._parser_chunk_tail_from_array`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parser-chunk-tail-from-array-function-parser-chunk-tail-from-array-arr-cap-mlc-minilang-parser-ml-1785272287) | `mlc/minilang_parser.ml:1134` | 11 | 10 | 5 | 4 | 1 | 432.43 | 58.15 |
| [`mlc.minilang_parser._parser_chunk_tail_len`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parser-chunk-tail-len-function-parser-chunk-tail-len-tail-mlc-minilang-parser-ml-1487200976) | `mlc/minilang_parser.ml:1148` | 10 | 14 | 11 | 10 | 1 | 626.68 | 57.12 |
| [`mlc.minilang_parser._parser_chunk_tail_new`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parser-chunk-tail-new-function-parser-chunk-tail-new-cap-mlc-minilang-parser-ml-299071438) | `mlc/minilang_parser.ml:1126` | 5 | 4 | 3 | 2 | 1 | 180.09 | 68.56 |
| [`mlc.minilang_parser._parser_chunk_tail_to_array`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parser-chunk-tail-to-array-function-parser-chunk-tail-to-array-tail-mlc-minilang-parser-ml-974082346) | `mlc/minilang_parser.ml:1161` | 33 | 30 | 15 | 19 | 2 | 1128.66 | 43.48 |
| [`mlc.minilang_parser._parser_chunk_unwrap_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parser-chunk-unwrap-value-function-parser-chunk-unwrap-value-value-mlc-minilang-parser-ml-257964935) | `mlc/minilang_parser.ml:1114` | 9 | 5 | 4 | 3 | 1 | 136.74 | 63.69 |
| [`mlc.minilang_parser._parser_chunk_wrap_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parser-chunk-wrap-value-function-parser-chunk-wrap-value-value-mlc-minilang-parser-ml-1167373083) | `mlc/minilang_parser.ml:1105` | 6 | 3 | 2 | 1 | 1 | 77.71 | 69.52 |
| [`mlc.minilang_parser._peek`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-peek-function-peek-mlc-minilang-parser-ml-336315198) | `mlc/minilang_parser.ml:2008` | 7 | 7 | 3 | 2 | 1 | 168.56 | 65.57 |
| [`mlc.minilang_parser._peek2`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-peek2-function-peek2-mlc-minilang-parser-ml-947026934) | `mlc/minilang_parser.ml:2020` | 7 | 7 | 3 | 2 | 1 | 188.87 | 65.22 |
| [`mlc.minilang_parser._peek3`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-peek3-function-peek3-mlc-minilang-parser-ml-1307291770) | `mlc/minilang_parser.ml:2217` | 7 | 7 | 3 | 2 | 1 | 191.76 | 65.18 |
| [`mlc.minilang_parser._peek_non_nl`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-peek-non-nl-function-peek-non-nl-mlc-minilang-parser-ml-267832150) | `mlc/minilang_parser.ml:3111` | 11 | 7 | 4 | 3 | 1 | 246.12 | 60 |
| [`mlc.minilang_parser._precedence`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-precedence-function-precedence-op-mlc-minilang-parser-ml-311473671) | `mlc/minilang_parser.ml:2273` | 14 | 23 | 22 | 21 | 1 | 813.46 | 51.66 |
| [`mlc.minilang_parser._prepare_constructor_chains`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-prepare-constructor-chains-function-prepare-constructor-chains-st-qname-base-mlc-minilang-parser-ml-292714434) | `mlc/minilang_parser.ml:8125` | 109 | 107 | 46 | 115 | 7 | 7181.78 | 22.37 |
| [`mlc.minilang_parser._record_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-record-error-function-record-error-err-mlc-minilang-parser-ml-104933803) | `mlc/minilang_parser.ml:3346` | 6 | 6 | 3 | 2 | 1 | 178.38 | 66.86 |
| [`mlc.minilang_parser._repeat`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-repeat-function-repeat-text-n-mlc-minilang-parser-ml-457637029) | `mlc/minilang_parser.ml:1788` | 8 | 6 | 4 | 3 | 1 | 199.69 | 63.65 |
| [`mlc.minilang_parser._replaceDotsWithSlash`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-replacedotswithslash-function-replacedotswithslash-name-mlc-minilang-parser-ml-1287845457) | `mlc/minilang_parser.ml:5009` | 12 | 8 | 4 | 4 | 2 | 290.05 | 58.68 |
| [`mlc.minilang_parser._reset`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-reset-function-reset-tokens-source-filename-collect-errors-max-errors-mlc-minilang-parser-ml-1225112460) | `mlc/minilang_parser.ml:1983` | 20 | 18 | 1 | 0 | 0 | 487.28 | 52.67 |
| [`mlc.minilang_parser._set_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-set-error-function-set-error-message-pos-mlc-minilang-parser-ml-1563176001) | `mlc/minilang_parser.ml:1953` | 6 | 5 | 2 | 1 | 1 | 141.78 | 67.69 |
| [`mlc.minilang_parser._skip_newlines`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-skip-newlines-function-skip-newlines-mlc-minilang-parser-ml-1349351774) | `mlc/minilang_parser.ml:2086` | 4 | 1 | 2 | 1 | 1 | 39 | 75.46 |
| [`mlc.minilang_parser._skip_stmt_seps`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-skip-stmt-seps-function-skip-stmt-seps-mlc-minilang-parser-ml-447601712) | `mlc/minilang_parser.ml:3057` | 7 | 6 | 4 | 5 | 2 | 110.41 | 66.72 |
| [`mlc.minilang_parser._substr`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-substr-function-substr-text-start-length-mlc-minilang-parser-ml-1655674179) | `mlc/minilang_parser.ml:1007` | 6 | 7 | 5 | 4 | 1 | 282.03 | 65.2 |
| [`mlc.minilang_parser._sync_stmt`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-sync-stmt-function-sync-stmt-stop-keywords-end-type-mlc-minilang-parser-ml-1693418281) | `mlc/minilang_parser.ml:3357` | 30 | 20 | 15 | 24 | 3 | 803.38 | 45.42 |
| [`mlc.minilang_parser._tok_desc`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tok-desc-function-tok-desc-tok-mlc-minilang-parser-ml-353689570) | `mlc/minilang_parser.ml:91` | 6 | 5 | 3 | 2 | 1 | 215.49 | 66.28 |
| [`mlc.minilang_parser._tok_kind`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tok-kind-function-tok-kind-tok-mlc-minilang-parser-ml-830102320) | `mlc/minilang_parser.ml:1920` | 3 | 1 | 1 | 0 | 0 | 47.55 | 77.71 |
| [`mlc.minilang_parser._tok_kind_id`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tok-kind-id-inline-function-tok-kind-id-tok-mlc-minilang-parser-ml-940568509) | `mlc/minilang_parser.ml:1910` | 5 | 4 | 4 | 3 | 1 | 181.11 | 68.4 |
| [`mlc.minilang_parser._tok_pos`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tok-pos-inline-function-tok-pos-tok-mlc-minilang-parser-ml-1463903453) | `mlc/minilang_parser.ml:1942` | 6 | 6 | 6 | 5 | 1 | 293.25 | 64.94 |
| [`mlc.minilang_parser._tok_text_part`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tok-text-part-function-tok-text-part-v-mlc-minilang-parser-ml-396664280) | `mlc/minilang_parser.ml:79` | 9 | 12 | 6 | 5 | 1 | 289.89 | 61.14 |
| [`mlc.minilang_parser._tok_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tok-value-inline-function-tok-value-tok-mlc-minilang-parser-ml-1239632543) | `mlc/minilang_parser.ml:1926` | 11 | 10 | 7 | 7 | 2 | 466.11 | 57.66 |
| [`mlc.minilang_parser._token_arena_grow`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-arena-grow-function-token-arena-grow-arena-mlc-minilang-parser-ml-2029556189) | `mlc/minilang_parser.ml:1396` | 16 | 13 | 2 | 1 | 1 | 607.25 | 53.98 |
| [`mlc.minilang_parser._token_arena_new`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-arena-new-function-token-arena-new-source-len-mlc-minilang-parser-ml-349777331) | `mlc/minilang_parser.ml:1318` | 5 | 4 | 2 | 1 | 1 | 388.64 | 66.35 |
| [`mlc.minilang_parser._token_count`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-count-inline-function-token-count-tokens-mlc-minilang-parser-ml-93148851) | `mlc/minilang_parser.ml:1904` | 3 | 1 | 1 | 0 | 0 | 39.86 | 78.25 |
| [`mlc.minilang_parser._token_fixed_value`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-fixed-value-inline-function-token-fixed-value-kind-mlc-minilang-parser-ml-1959595933) | `mlc/minilang_parser.ml:1382` | 11 | 17 | 9 | 8 | 1 | 394.2 | 57.9 |
| [`mlc.minilang_parser._token_kind_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-kind-name-function-token-kind-name-kind-id-mlc-minilang-parser-ml-1488996580) | `mlc/minilang_parser.ml:1298` | 17 | 29 | 15 | 14 | 1 | 713.53 | 51.16 |
| [`mlc.minilang_parser._token_pos_read`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-pos-read-inline-function-token-pos-read-buf-index-mlc-minilang-parser-ml-680922676) | `mlc/minilang_parser.ml:1354` | 3 | 1 | 1 | 0 | 0 | 58.81 | 77.07 |
| [`mlc.minilang_parser._token_pos_write`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-pos-write-function-token-pos-write-buf-index-value-mlc-minilang-parser-ml-800373794) | `mlc/minilang_parser.ml:1348` | 3 | 1 | 1 | 0 | 0 | 63.12 | 76.85 |
| [`mlc.minilang_parser._token_push`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-push-function-token-push-arena-tail-kind-value-pos-mlc-minilang-parser-ml-55978270) | `mlc/minilang_parser.ml:1415` | 13 | 12 | 2 | 1 | 1 | 528.32 | 56.37 |
| [`mlc.minilang_parser._token_text_store`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-text-store-function-token-text-store-arena-kind-value-mlc-minilang-parser-ml-1527974076) | `mlc/minilang_parser.ml:1360` | 16 | 16 | 19 | 19 | 2 | 1117.47 | 49.83 |
| [`mlc.minilang_parser._token_u32_read`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-u32-read-inline-function-token-u32-read-buf-index-mlc-minilang-parser-ml-1385632836) | `mlc/minilang_parser.ml:1339` | 6 | 2 | 1 | 0 | 0 | 220.81 | 66.48 |
| [`mlc.minilang_parser._token_u32_write`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-u32-write-function-token-u32-write-buf-index-value-mlc-minilang-parser-ml-1588777074) | `mlc/minilang_parser.ml:1329` | 7 | 5 | 1 | 0 | 0 | 302.61 | 64.06 |
| [`mlc.minilang_parser._tokenize_surface`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tokenize-surface-function-tokenize-surface-code-modern-mlc-minilang-parser-ml-1201107296) | `mlc/minilang_parser.ml:1445` | 293 | 246 | 156 | 260 | 5 | 15922.75 | 0 |
| [`mlc.minilang_parser._typed_array_element_code`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-typed-array-element-code-function-typed-array-element-code-name-mlc-minilang-parser-ml-1428387169) | `mlc/minilang_parser.ml:2651` | 8 | 11 | 6 | 5 | 1 | 237.19 | 62.86 |
| [`mlc.minilang_parser._unknownChar`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-unknownchar-function-unknownchar-code-pos-mlc-minilang-parser-ml-1408950211) | `mlc/minilang_parser.ml:1068` | 3 | 1 | 1 | 0 | 0 | 116 | 75 |
| [`mlc.minilang_parser.apply_local_binding_contracts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-apply-local-binding-contracts-function-apply-local-binding-contracts-fn-inherited-consume-declarations-false-mlc-minilang-parser-ml-1761458815) | `mlc/minilang_parser.ml:6585` | 26 | 20 | 10 | 15 | 3 | 1404.87 | 45.75 |
| [`mlc.minilang_parser.apply_module_binding_contracts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-apply-module-binding-contracts-function-apply-module-binding-contracts-program-mlc-minilang-parser-ml-420962422) | `mlc/minilang_parser.ml:6628` | 3 | 1 | 1 | 0 | 0 | 106.61 | 75.26 |
| [`mlc.minilang_parser.binding_type_key`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-binding-type-key-function-binding-type-key-name-mlc-minilang-parser-ml-1828433865) | `mlc/minilang_parser.ml:6457` | 11 | 12 | 18 | 17 | 1 | 589.87 | 55.46 |
| [`mlc.minilang_parser.constructor_access`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-constructor-access-function-constructor-access-method-mlc-minilang-parser-ml-883899099) | `mlc/minilang_parser.ml:8027` | 5 | 5 | 3 | 2 | 1 | 174.17 | 68.66 |
| [`mlc.minilang_parser.constructor_signatures`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-constructor-signatures-function-constructor-signatures-st-mlc-minilang-parser-ml-18804333) | `mlc/minilang_parser.ml:8017` | 8 | 5 | 2 | 1 | 1 | 443.91 | 61.49 |
| [`mlc.minilang_parser.declares_binding_type`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-declares-binding-type-function-declares-binding-type-st-mlc-minilang-parser-ml-319379957) | `mlc/minilang_parser.ml:6496` | 3 | 1 | 1 | 0 | 0 | 143.06 | 74.36 |
| [`mlc.minilang_parser.enable_native_import_contracts`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-enable-native-import-contracts-function-enable-native-import-contracts-mlc-minilang-parser-ml-1072900902) | `mlc/minilang_parser.ml:6619` | 6 | 4 | 1 | 0 | 0 | 60.94 | 70.39 |
| [`mlc.minilang_parser.format_error`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-format-error-function-format-error-source-filename-pos-message-kind-mlc-minilang-parser-ml-307693077) | `mlc/minilang_parser.ml:1826` | 24 | 21 | 10 | 12 | 3 | 1168.59 | 47.07 |
| [`mlc.minilang_parser.guard_binding_write`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-guard-binding-write-function-guard-binding-write-st-contract-qualify-false-mlc-minilang-parser-ml-1182567172) | `mlc/minilang_parser.ml:6471` | 22 | 20 | 12 | 14 | 2 | 1123.14 | 47.74 |
| [`mlc.minilang_parser.has_modern_constructors`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-has-modern-constructors-function-has-modern-constructors-mlc-minilang-parser-ml-1352751710) | `mlc/minilang_parser.ml:9966` | 3 | 1 | 1 | 0 | 0 | 22.46 | 80 |
| [`mlc.minilang_parser.has_typed_arrays`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-has-typed-arrays-function-has-typed-arrays-mlc-minilang-parser-ml-524225278) | `mlc/minilang_parser.ml:2675` | 3 | 1 | 1 | 0 | 0 | 22.46 | 80 |
| [`mlc.minilang_parser.has_typed_binding_declarations`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-has-typed-binding-declarations-function-has-typed-binding-declarations-mlc-minilang-parser-ml-1142996226) | `mlc/minilang_parser.ml:6614` | 3 | 1 | 1 | 0 | 0 | 22.46 | 80 |
| [`mlc.minilang_parser.is_interface_method`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-is-interface-method-function-is-interface-method-name-arity-mlc-minilang-parser-ml-1656279802) | `mlc/minilang_parser.ml:7803` | 8 | 5 | 5 | 7 | 3 | 240.37 | 62.96 |
| [`mlc.minilang_parser.language_interface_names`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-language-interface-names-function-language-interface-names-mlc-minilang-parser-ml-1521223754) | `mlc/minilang_parser.ml:7790` | 9 | 5 | 3 | 3 | 2 | 214.05 | 62.46 |
| [`mlc.minilang_parser.named_constructors`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-named-constructors-function-named-constructors-st-mlc-minilang-parser-ml-1472659625) | `mlc/minilang_parser.ml:8008` | 7 | 5 | 3 | 3 | 2 | 199.69 | 65.05 |
| [`mlc.minilang_parser.newParseError`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-newparseerror-function-newparseerror-message-pos-filename-mlc-minilang-parser-ml-282004966) | `mlc/minilang_parser.ml:995` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.minilang_parser.newToken`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-newtoken-function-newtoken-kind-value-pos-mlc-minilang-parser-ml-1173034097) | `mlc/minilang_parser.ml:987` | 3 | 1 | 1 | 0 | 0 | 69.19 | 76.57 |
| [`mlc.minilang_parser.operator_method_name`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-operator-method-name-function-operator-method-name-op-symbol-arity-mlc-minilang-parser-ml-311626071) | `mlc/minilang_parser.ml:2290` | 27 | 45 | 23 | 26 | 2 | 1202.77 | 44.12 |
| [`mlc.minilang_parser.parse_expression`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-expression-function-parse-expression-source-filename-modern-false-mlc-minilang-parser-ml-92800041) | `mlc/minilang_parser.ml:5028` | 18 | 15 | 5 | 4 | 1 | 621.48 | 52.39 |
| [`mlc.minilang_parser.parse_modern_program_tokens`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-modern-program-tokens-function-parse-modern-program-tokens-source-filename-tokens-collect-errors-false-max-errors-50-mlc-minilang-parser-ml-1110898046) | `mlc/minilang_parser.ml:9923` | 39 | 39 | 15 | 25 | 3 | 1615.54 | 40.81 |
| [`mlc.minilang_parser.parse_program`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-program-function-parse-program-source-filename-mlc-minilang-parser-ml-1849808790) | `mlc/minilang_parser.ml:8597` | 4 | 2 | 1 | 0 | 0 | 88.81 | 73.09 |
| [`mlc.minilang_parser.parse_program_keepgoing`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-program-keepgoing-function-parse-program-keepgoing-source-filename-max-errors-mlc-minilang-parser-ml-2140012046) | `mlc/minilang_parser.ml:8633` | 36 | 26 | 11 | 15 | 3 | 1225.34 | 42.95 |
| [`mlc.minilang_parser.parse_program_tokens`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-parse-program-tokens-function-parse-program-tokens-source-filename-toks-mlc-minilang-parser-ml-957410717) | `mlc/minilang_parser.ml:8606` | 22 | 18 | 7 | 8 | 2 | 774.83 | 49.54 |
| [`mlc.minilang_parser.prepare_language_features`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-prepare-language-features-function-prepare-language-features-program-import-aliases-void-mlc-minilang-parser-ml-2023055255) | `mlc/minilang_parser.ml:8545` | 43 | 47 | 9 | 8 | 1 | 2319.79 | 39.59 |
| [`mlc.minilang_parser.preprocess_compile_directives`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-preprocess-compile-directives-function-preprocess-compile-directives-code-filename-modern-false-mlc-minilang-parser-ml-110797123) | `mlc/minilang_parser.ml:5506` | 135 | 145 | 54 | 159 | 5 | 9908.96 | 18.29 |
| [`mlc.minilang_parser.resolve_constructor`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-resolve-constructor-function-resolve-constructor-methods-call-access-context-void-mlc-minilang-parser-ml-394862574) | `mlc/minilang_parser.ml:8065` | 56 | 54 | 33 | 71 | 6 | 2782.45 | 33.31 |
| [`mlc.minilang_parser.set_compile_defines`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-set-compile-defines-function-set-compile-defines-specs-mlc-minilang-parser-ml-651058748) | `mlc/minilang_parser.ml:5331` | 27 | 26 | 10 | 21 | 4 | 1306.33 | 45.61 |
| [`mlc.minilang_parser.set_compile_target`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-set-compile-target-function-set-compile-target-target-mlc-minilang-parser-ml-1786509371) | `mlc/minilang_parser.ml:5131` | 20 | 17 | 9 | 9 | 2 | 558.8 | 51.17 |
| [`mlc.minilang_parser.token_cache_export`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-cache-export-function-token-cache-export-tokens-mlc-minilang-parser-ml-586210556) | `mlc/minilang_parser.ml:1761` | 6 | 4 | 3 | 2 | 1 | 430 | 64.18 |
| [`mlc.minilang_parser.token_cache_import`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-token-cache-import-function-token-cache-import-record-mlc-minilang-parser-ml-1828139495) | `mlc/minilang_parser.ml:1770` | 15 | 19 | 15 | 15 | 2 | 1242.8 | 50.66 |
| [`mlc.minilang_parser.tokenize`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tokenize-function-tokenize-code-mlc-minilang-parser-ml-697094663) | `mlc/minilang_parser.ml:1431` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.minilang_parser.tokenize_modern`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-tokenize-modern-function-tokenize-modern-code-mlc-minilang-parser-ml-1596435561) | `mlc/minilang_parser.ml:1439` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.minilang_parser.typed_array_code`](File-mlc-minilang-parser-ml-1485036712.md#function-function-mlc-minilang-parser-typed-array-code-function-typed-array-code-name-mlc-minilang-parser-ml-808062801) | `mlc/minilang_parser.ml:2662` | 10 | 9 | 6 | 6 | 2 | 558.35 | 58.15 |
| [`mlc.minux_blob.runtime_bytes`](File-mlc-minux-blob-ml-360269822.md#function-function-mlc-minux-blob-runtime-bytes-function-runtime-bytes-mlc-minux-blob-ml-1947129208) | `mlc/minux_blob.ml:26` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.minux_blob.runtime_labels`](File-mlc-minux-blob-ml-360269822.md#function-function-mlc-minux-blob-runtime-labels-function-runtime-labels-mlc-minux-blob-ml-2091393396) | `mlc/minux_blob.ml:31` | 3 | 1 | 1 | 0 | 0 | 1168.34 | 67.98 |
| [`mlc.minux_blob.runtime_patches`](File-mlc-minux-blob-ml-360269822.md#function-function-mlc-minux-blob-runtime-patches-function-runtime-patches-mlc-minux-blob-ml-1861255586) | `mlc/minux_blob.ml:36` | 3 | 1 | 1 | 0 | 0 | 256.76 | 72.59 |
| [`mlc.minux_blob.startup_bytes`](File-mlc-minux-blob-ml-360269822.md#function-function-mlc-minux-blob-startup-bytes-function-startup-bytes-mlc-minux-blob-ml-1726256706) | `mlc/minux_blob.ml:10` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.minux_blob.startup_labels`](File-mlc-minux-blob-ml-360269822.md#function-function-mlc-minux-blob-startup-labels-function-startup-labels-mlc-minux-blob-ml-424523100) | `mlc/minux_blob.ml:15` | 3 | 1 | 1 | 0 | 0 | 48.43 | 77.66 |
| [`mlc.minux_blob.startup_patches`](File-mlc-minux-blob-ml-360269822.md#function-function-mlc-minux-blob-startup-patches-function-startup-patches-mlc-minux-blob-ml-1315915472) | `mlc/minux_blob.ml:20` | 3 | 1 | 1 | 0 | 0 | 193.26 | 73.45 |
| [`mlc.minux_runtime._fragment`](File-mlc-minux-runtime-ml-1510058519.md#function-function-mlc-minux-runtime-fragment-function-fragment-state-raw-labels-patches-mlc-minux-runtime-ml-653365044) | `mlc/minux_runtime.ml:63` | 15 | 13 | 5 | 5 | 2 | 981.36 | 52.72 |
| [`mlc.minux_runtime.emit_runtime`](File-mlc-minux-runtime-ml-1510058519.md#function-function-mlc-minux-runtime-emit-runtime-function-emit-runtime-state-mlc-minux-runtime-ml-1791074751) | `mlc/minux_runtime.ml:146` | 15 | 13 | 3 | 3 | 2 | 1185.05 | 52.42 |
| [`mlc.minux_runtime.emit_startup`](File-mlc-minux-runtime-ml-1510058519.md#function-function-mlc-minux-runtime-emit-startup-function-emit-startup-state-mlc-minux-runtime-ml-284874607) | `mlc/minux_runtime.ml:81` | 13 | 9 | 3 | 2 | 1 | 701.17 | 55.37 |
| [`mlc.minux_runtime.prepare_dynamic_imports`](File-mlc-minux-runtime-ml-1510058519.md#function-function-mlc-minux-runtime-prepare-dynamic-imports-function-prepare-dynamic-imports-state-mlc-minux-runtime-ml-656821127) | `mlc/minux_runtime.ml:97` | 46 | 44 | 19 | 42 | 4 | 3466.3 | 36.39 |
| [`mlc.minux_runtime.validate_extern_sigs`](File-mlc-minux-runtime-ml-1510058519.md#function-function-mlc-minux-runtime-validate-extern-sigs-function-validate-extern-sigs-signatures-mlc-minux-runtime-ml-977346575) | `mlc/minux_runtime.ml:15` | 45 | 41 | 26 | 52 | 4 | 2440.26 | 36.72 |
| [`mlc.modern_lexer.tokenize`](File-mlc-modern-lexer-ml-1095984895.md#function-function-mlc-modern-lexer-tokenize-function-tokenize-source-mlc-modern-lexer-ml-1020396103) | `mlc/modern_lexer.ml:26` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.modern_parser.parse_expression`](File-mlc-modern-parser-ml-1030129192.md#function-function-mlc-modern-parser-parse-expression-function-parse-expression-source-filename-mlc-modern-parser-ml-1443428878) | `mlc/modern_parser.ml:66` | 3 | 1 | 1 | 0 | 0 | 71.7 | 76.47 |
| [`mlc.modern_parser.parse_program`](File-mlc-modern-parser-ml-1030129192.md#function-function-mlc-modern-parser-parse-program-function-parse-program-source-filename-mlc-modern-parser-ml-1419037802) | `mlc/modern_parser.ml:28` | 3 | 1 | 1 | 0 | 0 | 95.18 | 75.6 |
| [`mlc.modern_parser.parse_program_keepgoing`](File-mlc-modern-parser-ml-1030129192.md#function-function-mlc-modern-parser-parse-program-keepgoing-function-parse-program-keepgoing-source-filename-max-errors-mlc-modern-parser-ml-1016477914) | `mlc/modern_parser.ml:48` | 3 | 1 | 1 | 0 | 0 | 124 | 74.8 |
| [`mlc.modern_parser.parse_program_tokens`](File-mlc-modern-parser-ml-1030129192.md#function-function-mlc-modern-parser-parse-program-tokens-function-parse-program-tokens-source-filename-tokens-mlc-modern-parser-ml-217182976) | `mlc/modern_parser.ml:38` | 3 | 1 | 1 | 0 | 0 | 81.41 | 76.08 |
| [`mlc.modern_parser.preprocess_compile_directives`](File-mlc-modern-parser-ml-1030129192.md#function-function-mlc-modern-parser-preprocess-compile-directives-function-preprocess-compile-directives-source-filename-mlc-modern-parser-ml-1591295756) | `mlc/modern_parser.ml:57` | 3 | 1 | 1 | 0 | 0 | 71.7 | 76.47 |
| [`mlc.native_link.binding_slot`](File-mlc-native-link-ml-1314072885.md#function-function-mlc-native-link-binding-slot-function-binding-slot-state-fn-mlc-native-link-ml-63795903) | `mlc/native_link.ml:64` | 13 | 13 | 6 | 5 | 1 | 811.96 | 54.52 |
| [`mlc.native_link.emit_function`](File-mlc-native-link-ml-1314072885.md#function-function-mlc-native-link-emit-function-function-emit-function-state-fn-code-name-mlc-native-link-ml-723048238) | `mlc/native_link.ml:91` | 10 | 8 | 3 | 2 | 1 | 455 | 59.17 |
| [`mlc.native_link.emit_startup`](File-mlc-native-link-ml-1314072885.md#function-function-mlc-native-link-emit-startup-function-emit-startup-state-mlc-native-link-ml-2071523831) | `mlc/native_link.ml:104` | 46 | 40 | 7 | 7 | 2 | 3102.15 | 38.34 |
| [`mlc.native_link.finalize`](File-mlc-native-link-ml-1314072885.md#function-function-mlc-native-link-finalize-function-finalize-state-mlc-native-link-ml-587883311) | `mlc/native_link.ml:153` | 36 | 28 | 13 | 18 | 3 | 2174.74 | 40.93 |
| [`mlc.native_link.plan`](File-mlc-native-link-ml-1314072885.md#function-function-mlc-native-link-plan-function-plan-state-mlc-native-link-ml-1142314827) | `mlc/native_link.ml:80` | 6 | 3 | 2 | 1 | 1 | 112.59 | 68.39 |
| [`mlc.native_link.prepare`](File-mlc-native-link-ml-1314072885.md#function-function-mlc-native-link-prepare-function-prepare-state-imports-canonical-file-map-mlc-native-link-ml-380539075) | `mlc/native_link.ml:19` | 41 | 33 | 8 | 9 | 2 | 2243.51 | 40.28 |
| [`mlc.native_module._append_file_open`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-append-file-open-function-append-file-open-file-payload-mlc-native-module-ml-1390860688) | `mlc/native_module.ml:126` | 16 | 17 | 6 | 5 | 1 | 871.98 | 52.34 |
| [`mlc.native_module._error`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-error-function-error-message-mlc-native-module-ml-757590489) | `mlc/native_module.ml:25` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.native_module._footer`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-footer-function-footer-payload-mlc-native-module-ml-633363160) | `mlc/native_module.ml:101` | 3 | 1 | 1 | 0 | 0 | 221.01 | 73.04 |
| [`mlc.native_module._write_data`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-write-data-function-write-data-writer-limits-value-depth-mlc-native-module-ml-1320431091) | `mlc/native_module.ml:54` | 22 | 27 | 11 | 16 | 3 | 1111.71 | 47.91 |
| [`mlc.native_module.append_file`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-append-file-function-append-file-path-metadata-mlc-native-module-ml-1654803704) | `mlc/native_module.ml:146` | 11 | 13 | 5 | 4 | 1 | 489.75 | 57.78 |
| [`mlc.native_module.append_module`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-append-module-function-append-module-image-metadata-mlc-native-module-ml-2135222808) | `mlc/native_module.ml:108` | 7 | 7 | 3 | 2 | 1 | 267.57 | 64.16 |
| [`mlc.native_module.decode_data`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-decode-data-function-decode-data-raw-mlc-native-module-ml-483174930) | `mlc/native_module.ml:89` | 3 | 1 | 1 | 0 | 0 | 44.38 | 77.92 |
| [`mlc.native_module.encode_data`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-encode-data-function-encode-data-value-mlc-native-module-ml-621806185) | `mlc/native_module.ml:79` | 7 | 6 | 2 | 1 | 1 | 241.48 | 64.61 |
| [`mlc.native_module.image_target`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-image-target-function-image-target-image-mlc-native-module-ml-891703051) | `mlc/native_module.ml:95` | 3 | 1 | 1 | 0 | 0 | 44.38 | 77.92 |
| [`mlc.native_module.import_candidates`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-import-candidates-function-import-candidates-module-name-target-mlc-native-module-ml-2126369525) | `mlc/native_module.ml:32` | 16 | 14 | 5 | 5 | 2 | 691.12 | 53.18 |
| [`mlc.native_module.read_module`](File-mlc-native-module-ml-1030913497.md#function-function-mlc-native-module-read-module-function-read-module-path-target-mlc-native-module-ml-1355483511) | `mlc/native_module.ml:119` | 3 | 1 | 1 | 0 | 0 | 74.01 | 76.37 |
| [`mlc.native_module_ast._check_fields`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-check-fields-function-check-fields-state-fields-names-mlc-native-module-ast-ml-1777354324) | `mlc/native_module_ast.ml:141` | 12 | 8 | 8 | 10 | 3 | 539.27 | 56.25 |
| [`mlc.native_module_ast._enter`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-enter-function-enter-state-depth-mlc-native-module-ast-ml-487104168) | `mlc/native_module_ast.ml:39` | 7 | 10 | 4 | 3 | 1 | 307.67 | 63.61 |
| [`mlc.native_module_ast._fail`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-fail-function-fail-state-message-mlc-native-module-ast-ml-325602100) | `mlc/native_module_ast.ml:30` | 5 | 4 | 2 | 1 | 1 | 105.49 | 70.32 |
| [`mlc.native_module_ast._pack_float`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-pack-float-function-pack-float-value-mlc-native-module-ast-ml-1995775865) | `mlc/native_module_ast.ml:49` | 6 | 4 | 1 | 0 | 0 | 168.56 | 67.3 |
| [`mlc.native_module_ast._project`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-project-function-project-state-value-depth-ast-context-allow-float-false-zero-is-void-false-mlc-native-module-ast-ml-499764663) | `mlc/native_module_ast.ml:71` | 23 | 24 | 19 | 26 | 4 | 1347.4 | 45.83 |
| [`mlc.native_module_ast._project_node`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-project-node-function-project-node-state-node-kind-depth-mlc-native-module-ast-ml-126450752) | `mlc/native_module_ast.ml:196` | 693 | 888 | 299 | 550 | 3 | 84038.44 | 0 |
| [`mlc.native_module_ast._restore`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-restore-function-restore-state-value-depth-ast-context-allow-float-false-mlc-native-module-ast-ml-1586968201) | `mlc/native_module_ast.ml:101` | 35 | 30 | 26 | 35 | 4 | 2032.28 | 39.66 |
| [`mlc.native_module_ast._restore_node`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-restore-node-function-restore-node-state-kind-fields-depth-mlc-native-module-ast-ml-835049169) | `mlc/native_module_ast.ml:895` | 894 | 1244 | 450 | 849 | 2 | 109822.07 | 0 |
| [`mlc.native_module_ast._unpack_float`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-unpack-float-function-unpack-float-raw-mlc-native-module-ast-ml-2118653984) | `mlc/native_module_ast.ml:58` | 5 | 3 | 1 | 0 | 0 | 140.18 | 69.59 |
| [`mlc.native_module_ast.decode`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-decode-function-decode-raw-mlc-native-module-ast-ml-267326576) | `mlc/native_module_ast.ml:184` | 6 | 6 | 4 | 3 | 1 | 286.62 | 65.28 |
| [`mlc.native_module_ast.encode`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-encode-function-encode-program-mlc-native-module-ast-ml-1062327014) | `mlc/native_module_ast.ml:174` | 7 | 7 | 3 | 2 | 1 | 229.06 | 64.64 |
| [`mlc.native_module_ast.project`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-project-function-project-program-mlc-native-module-ast-ml-1634996396) | `mlc/native_module_ast.ml:156` | 6 | 5 | 2 | 1 | 1 | 222.91 | 66.31 |
| [`mlc.native_module_ast.restore`](File-mlc-native-module-ast-ml-233481180.md#function-function-mlc-native-module-ast-restore-function-restore-projected-mlc-native-module-ast-ml-532780086) | `mlc/native_module_ast.ml:165` | 6 | 5 | 2 | 1 | 1 | 222.91 | 66.31 |
| [`mlc.native_module_metadata._canonical`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-canonical-function-canonical-value-filename-mlc-native-module-metadata-ml-2078517958) | `mlc/native_module_metadata.ml:70` | 39 | 27 | 14 | 26 | 4 | 1421.77 | 41.33 |
| [`mlc.native_module_metadata._declared_names`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-declared-names-function-declared-names-value-prefix-known-mlc-native-module-metadata-ml-459663804) | `mlc/native_module_metadata.ml:312` | 16 | 13 | 13 | 18 | 3 | 1003.28 | 50.97 |
| [`mlc.native_module_metadata._entry_less`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-entry-less-function-entry-less-left-right-mlc-native-module-metadata-ml-987104271) | `mlc/native_module_metadata.ml:269` | 3 | 1 | 1 | 0 | 0 | 81.41 | 76.08 |
| [`mlc.native_module_metadata._error`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-error-function-error-message-mlc-native-module-metadata-ml-1335202395) | `mlc/native_module_metadata.ml:16` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.native_module_metadata._global_placeholder`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-global-placeholder-function-global-placeholder-value-filename-mlc-native-module-metadata-ml-186861370) | `mlc/native_module_metadata.ml:115` | 18 | 15 | 11 | 12 | 2 | 846.21 | 50.64 |
| [`mlc.native_module_metadata._hex32`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-hex32-function-hex32-value-mlc-native-module-metadata-ml-2141622025) | `mlc/native_module_metadata.ml:28` | 10 | 7 | 2 | 1 | 1 | 199.69 | 61.81 |
| [`mlc.native_module_metadata._interface`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-interface-function-interface-value-filename-declarations-true-mlc-native-module-metadata-ml-315513282) | `mlc/native_module_metadata.ml:138` | 40 | 28 | 18 | 30 | 4 | 1779.86 | 39.87 |
| [`mlc.native_module_metadata._projected_field`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-projected-field-function-projected-field-node-name-fallback-mlc-native-module-metadata-ml-1912233943) | `mlc/native_module_metadata.ml:300` | 7 | 6 | 6 | 6 | 2 | 310.91 | 63.3 |
| [`mlc.native_module_metadata._source_contracts`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-source-contracts-function-source-contracts-value-in-interface-false-mlc-native-module-metadata-ml-1071682604) | `mlc/native_module_metadata.ml:183` | 44 | 39 | 17 | 31 | 4 | 2096.46 | 38.61 |
| [`mlc.native_module_metadata._string_less`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-string-less-function-string-less-left-right-mlc-native-module-metadata-ml-1592994165) | `mlc/native_module_metadata.ml:252` | 13 | 12 | 6 | 10 | 3 | 485.8 | 56.08 |
| [`mlc.native_module_metadata._valid_crc`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-valid-crc-function-valid-crc-value-mlc-native-module-metadata-ml-908044233) | `mlc/native_module_metadata.ml:63` | 3 | 1 | 1 | 0 | 0 | 85.95 | 75.91 |
| [`mlc.native_module_metadata.api_identity`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-api-identity-function-api-identity-target-entry-id-records-aliases-dependencies-mlc-native-module-metadata-ml-358836474) | `mlc/native_module_metadata.ml:285` | 10 | 6 | 3 | 3 | 2 | 446.53 | 59.23 |
| [`mlc.native_module_metadata.canonical_filename`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-canonical-filename-function-canonical-filename-id-mlc-native-module-metadata-ml-1226409395) | `mlc/native_module_metadata.ml:22` | 3 | 1 | 1 | 0 | 0 | 43.19 | 78.01 |
| [`mlc.native_module_metadata.enrich_globals`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-enrich-globals-function-enrich-globals-state-snapshot-mlc-native-module-metadata-ml-1322102145) | `mlc/native_module_metadata.ml:333` | 41 | 38 | 12 | 15 | 2 | 2609.61 | 39.28 |
| [`mlc.native_module_metadata.getter_symbol`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-getter-symbol-function-getter-symbol-id-mlc-native-module-metadata-ml-160675011) | `mlc/native_module_metadata.ml:41` | 4 | 2 | 1 | 0 | 0 | 154.29 | 71.41 |
| [`mlc.native_module_metadata.identity`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-identity-function-identity-value-mlc-native-module-metadata-ml-49579925) | `mlc/native_module_metadata.ml:48` | 5 | 4 | 2 | 1 | 1 | 210.91 | 68.21 |
| [`mlc.native_module_metadata.mark_functions`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-mark-functions-function-mark-functions-program-prefix-owner-mlc-native-module-metadata-ml-1618613633) | `mlc/native_module_metadata.ml:470` | 31 | 29 | 11 | 23 | 4 | 1242.7 | 44.32 |
| [`mlc.native_module_metadata.same_identity`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-same-identity-function-same-identity-left-right-mlc-native-module-metadata-ml-1168542151) | `mlc/native_module_metadata.ml:57` | 3 | 1 | 1 | 0 | 0 | 242.13 | 72.76 |
| [`mlc.native_module_metadata.sorted_records`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-sorted-records-function-sorted-records-records-mlc-native-module-metadata-ml-2037360636) | `mlc/native_module_metadata.ml:275` | 3 | 1 | 1 | 0 | 0 | 57.36 | 77.14 |
| [`mlc.native_module_metadata.source_record`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-source-record-function-source-record-id-package-name-program-mlc-native-module-metadata-ml-419875491) | `mlc/native_module_metadata.ml:235` | 13 | 15 | 5 | 4 | 1 | 600.32 | 55.57 |
| [`mlc.native_module_metadata.validate`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-validate-function-validate-metadata-target-mlc-native-module-metadata-ml-15924260) | `mlc/native_module_metadata.ml:378` | 53 | 72 | 82 | 96 | 2 | 6707.27 | 24.56 |
| [`mlc.native_module_metadata.validate_interface`](File-mlc-native-module-metadata-ml-610307673.md#function-function-mlc-native-module-metadata-validate-interface-function-validate-interface-program-id-package-name-mlc-native-module-metadata-ml-1796504123) | `mlc/native_module_metadata.ml:436` | 29 | 30 | 28 | 47 | 4 | 1900.08 | 41.38 |
| [`mlc.native_packing._align`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-align-function-align-value-alignment-mlc-native-packing-ml-1597715110) | `mlc/native_packing.ml:36` | 3 | 1 | 1 | 0 | 0 | 87.57 | 75.86 |
| [`mlc.native_packing._content_end`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-content-end-function-content-end-image-mlc-native-packing-ml-1581343495) | `mlc/native_packing.ml:184` | 11 | 11 | 7 | 9 | 2 | 601.38 | 56.88 |
| [`mlc.native_packing._elf_rows`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-elf-rows-function-elf-rows-image-mlc-native-packing-ml-1930365519) | `mlc/native_packing.ml:289` | 13 | 13 | 13 | 12 | 1 | 1435.36 | 51.85 |
| [`mlc.native_packing._elf_shared_trail`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-elf-shared-trail-function-elf-shared-trail-image-mlc-native-packing-ml-1352519181) | `mlc/native_packing.ml:435` | 11 | 9 | 7 | 9 | 3 | 482.15 | 57.55 |
| [`mlc.native_packing._fnv32`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-fnv32-function-fnv32-data-mlc-native-packing-ml-1420346868) | `mlc/native_packing.ml:108` | 7 | 4 | 2 | 1 | 1 | 187.98 | 65.37 |
| [`mlc.native_packing._mapped_span`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-mapped-span-function-mapped-span-loads-address-size-flags-mlc-native-packing-ml-81007363) | `mlc/native_packing.ml:426` | 6 | 4 | 5 | 5 | 2 | 289.51 | 65.12 |
| [`mlc.native_packing._pack_elf`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-pack-elf-function-pack-elf-original-mlc-native-packing-ml-55534729) | `mlc/native_packing.ml:318` | 82 | 81 | 38 | 51 | 4 | 6451.8 | 26.47 |
| [`mlc.native_packing._pack_pe`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-pack-pe-function-pack-pe-original-mlc-native-packing-ml-1162043777) | `mlc/native_packing.ml:198` | 87 | 91 | 36 | 41 | 3 | 8315.26 | 25.4 |
| [`mlc.native_packing._pack_shared_elf`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-pack-shared-elf-function-pack-shared-elf-original-content-end-mlc-native-packing-ml-1266474130) | `mlc/native_packing.ml:452` | 166 | 168 | 106 | 150 | 4 | 14161.89 | 8.25 |
| [`mlc.native_packing._patch_loader`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-patch-loader-function-patch-loader-template-values-mlc-native-packing-ml-368903442) | `mlc/native_packing.ml:92` | 13 | 12 | 5 | 8 | 3 | 572.02 | 55.72 |
| [`mlc.native_packing._pe_file_offset`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-pe-file-offset-function-pe-file-offset-rows-rva-mlc-native-packing-ml-435006358) | `mlc/native_packing.ml:139` | 8 | 7 | 5 | 6 | 2 | 349.77 | 61.82 |
| [`mlc.native_packing._pe_loader_imports`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-pe-loader-imports-function-pe-loader-imports-image-pe-rows-mlc-native-packing-ml-1990242493) | `mlc/native_packing.ml:152` | 29 | 34 | 15 | 27 | 3 | 1820.15 | 43.25 |
| [`mlc.native_packing._pe_sections`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-pe-sections-function-pe-sections-image-mlc-native-packing-ml-380116091) | `mlc/native_packing.ml:118` | 17 | 20 | 12 | 11 | 1 | 1637.4 | 49.04 |
| [`mlc.native_packing._phdr_rows`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-phdr-rows-function-phdr-rows-image-mlc-native-packing-ml-1405562199) | `mlc/native_packing.ml:403` | 16 | 16 | 13 | 15 | 3 | 1536.18 | 49.67 |
| [`mlc.native_packing._set16`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-set16-function-set16-data-offset-value-mlc-native-packing-ml-480924136) | `mlc/native_packing.ml:65` | 5 | 3 | 1 | 0 | 0 | 148.68 | 69.41 |
| [`mlc.native_packing._set32`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-set32-function-set32-data-offset-value-mlc-native-packing-ml-641855400) | `mlc/native_packing.ml:75` | 4 | 2 | 1 | 0 | 0 | 120 | 72.17 |
| [`mlc.native_packing._set64`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-set64-function-set64-data-offset-value-mlc-native-packing-ml-1178362336) | `mlc/native_packing.ml:84` | 4 | 2 | 1 | 0 | 0 | 120 | 72.17 |
| [`mlc.native_packing._u16`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-u16-function-u16-data-offset-mlc-native-packing-ml-1117809505) | `mlc/native_packing.ml:43` | 3 | 1 | 1 | 0 | 0 | 100 | 75.45 |
| [`mlc.native_packing._u32`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-u32-function-u32-data-offset-mlc-native-packing-ml-1008249225) | `mlc/native_packing.ml:50` | 3 | 1 | 1 | 0 | 0 | 203.13 | 73.3 |
| [`mlc.native_packing._u64`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-u64-function-u64-data-offset-mlc-native-packing-ml-319186753) | `mlc/native_packing.ml:57` | 3 | 1 | 1 | 0 | 0 | 113.3 | 75.07 |
| [`mlc.native_packing.isMinuxElf`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-isminuxelf-function-isminuxelf-image-mlc-native-packing-ml-420752295) | `mlc/native_packing.ml:306` | 9 | 9 | 8 | 8 | 2 | 526.35 | 59.05 |
| [`mlc.native_packing.packImage`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-packimage-function-packimage-original-mlc-native-packing-ml-1001617017) | `mlc/native_packing.ml:720` | 43 | 44 | 19 | 20 | 2 | 3249.09 | 37.22 |
| [`mlc.native_packing.unpackImage`](File-mlc-native-packing-ml-215987304.md#function-function-mlc-native-packing-unpackimage-function-unpackimage-image-mlc-native-packing-ml-580444269) | `mlc/native_packing.ml:624` | 92 | 100 | 63 | 113 | 5 | 7495.2 | 21.56 |
| [`mlc.native_semantics._add`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-add-function-add-keys-key-mlc-native-semantics-ml-1454271433) | `mlc/native_semantics.ml:151` | 3 | 1 | 1 | 0 | 0 | 108 | 75.22 |
| [`mlc.native_semantics._arity`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-arity-function-arity-text-mlc-native-semantics-ml-323774585) | `mlc/native_semantics.ml:72` | 11 | 12 | 8 | 9 | 2 | 442.61 | 57.68 |
| [`mlc.native_semantics._declarations`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-declarations-function-declarations-body-prefix-inherited-file-packages-keys-mlc-native-semantics-ml-502785560) | `mlc/native_semantics.ml:161` | 69 | 52 | 35 | 102 | 7 | 3559.14 | 30.31 |
| [`mlc.native_semantics._identifier`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-identifier-function-identifier-name-qualified-mlc-native-semantics-ml-1693018541) | `mlc/native_semantics.ml:53` | 16 | 14 | 11 | 15 | 3 | 627.83 | 52.66 |
| [`mlc.native_semantics._key_less`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-key-less-function-key-less-left-right-mlc-native-semantics-ml-2022460707) | `mlc/native_semantics.ml:308` | 13 | 12 | 6 | 10 | 3 | 485.8 | 56.08 |
| [`mlc.native_semantics._member_name`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-member-name-function-member-name-name-mlc-native-semantics-ml-1889230801) | `mlc/native_semantics.ml:86` | 6 | 6 | 3 | 2 | 1 | 375 | 64.6 |
| [`mlc.native_semantics._overload_internal`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-overload-internal-function-overload-internal-name-mlc-native-semantics-ml-1796724985) | `mlc/native_semantics.ml:94` | 3 | 1 | 1 | 0 | 0 | 132.83 | 74.59 |
| [`mlc.native_semantics._type_name`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-type-name-function-type-name-state-kind-local-id-mlc-native-semantics-ml-1468442) | `mlc/native_semantics.ml:412` | 9 | 9 | 8 | 9 | 2 | 448.01 | 59.54 |
| [`mlc.native_semantics._uses`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-uses-function-uses-node-keys-mlc-native-semantics-ml-1318646986) | `mlc/native_semantics.ml:234` | 70 | 121 | 57 | 67 | 3 | 6899.9 | 25.2 |
| [`mlc.native_semantics.active`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-active-function-active-state-type-slot-only-false-mlc-native-semantics-ml-1146202675) | `mlc/native_semantics.ml:38` | 11 | 9 | 9 | 11 | 3 | 766.53 | 55.88 |
| [`mlc.native_semantics.binary_builtin`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-binary-builtin-function-binary-builtin-operation-mlc-native-semantics-ml-965539567) | `mlc/native_semantics.ml:100` | 7 | 9 | 5 | 4 | 1 | 191.16 | 64.92 |
| [`mlc.native_semantics.describe_key`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-describe-key-function-describe-key-key-mlc-native-semantics-ml-853091485) | `mlc/native_semantics.ml:110` | 25 | 26 | 22 | 30 | 3 | 1832.93 | 43.7 |
| [`mlc.native_semantics.emit_enum`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-emit-enum-function-emit-enum-state-qname-local-id-variant-mlc-native-semantics-ml-750233655) | `mlc/native_semantics.ml:501` | 14 | 11 | 2 | 1 | 1 | 841.14 | 54.25 |
| [`mlc.native_semantics.encoded_key`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-encoded-key-function-encoded-key-key-mlc-native-semantics-ml-193156305) | `mlc/native_semantics.ml:19` | 9 | 6 | 2 | 1 | 1 | 227.55 | 62.41 |
| [`mlc.native_semantics.function_name`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-function-name-function-function-name-key-mlc-native-semantics-ml-1893593553) | `mlc/native_semantics.ml:31` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.native_semantics.prepare`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-prepare-function-prepare-program-requested-keys-mlc-native-semantics-ml-101771876) | `mlc/native_semantics.ml:325` | 82 | 66 | 21 | 40 | 4 | 5440.01 | 29.27 |
| [`mlc.native_semantics.request`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-request-function-request-state-key-mlc-native-semantics-ml-2085558634) | `mlc/native_semantics.ml:139` | 8 | 8 | 3 | 2 | 1 | 425 | 61.49 |
| [`mlc.native_semantics.type_cmp`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-type-cmp-function-type-cmp-state-register-kind-local-id-qname-width-32-mlc-native-semantics-ml-1040599590) | `mlc/native_semantics.ml:448` | 24 | 19 | 6 | 6 | 2 | 1139.52 | 47.68 |
| [`mlc.native_semantics.type_slot`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-type-slot-function-type-slot-state-kind-local-id-qname-mlc-native-semantics-ml-297579359) | `mlc/native_semantics.ml:427` | 13 | 14 | 8 | 7 | 1 | 955.39 | 53.76 |
| [`mlc.native_semantics.type_store`](File-mlc-native-semantics-ml-395883774.md#function-function-mlc-native-semantics-type-store-function-type-store-state-base-offset-kind-local-id-qname-mlc-native-semantics-ml-2023068911) | `mlc/native_semantics.ml:480` | 15 | 13 | 3 | 2 | 1 | 811.68 | 53.57 |
| [`mlc.pack_loader_bytes.linux`](File-mlc-pack-loader-bytes-ml-1442657874.md#function-function-mlc-pack-loader-bytes-linux-function-linux-mlc-pack-loader-bytes-ml-16190598) | `mlc/pack_loader_bytes.ml:16` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.pack_loader_bytes.minux`](File-mlc-pack-loader-bytes-ml-1442657874.md#function-function-mlc-pack-loader-bytes-minux-function-minux-mlc-pack-loader-bytes-ml-664625172) | `mlc/pack_loader_bytes.ml:22` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.pack_loader_bytes.shared`](File-mlc-pack-loader-bytes-ml-1442657874.md#function-function-mlc-pack-loader-bytes-shared-function-shared-mlc-pack-loader-bytes-ml-820784798) | `mlc/pack_loader_bytes.ml:28` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.pack_loader_bytes.windows`](File-mlc-pack-loader-bytes-ml-1442657874.md#function-function-mlc-pack-loader-bytes-windows-function-windows-mlc-pack-loader-bytes-ml-1464735648) | `mlc/pack_loader_bytes.ml:10` | 3 | 1 | 1 | 0 | 0 | 33 | 78.82 |
| [`mlc.packing.cleanup`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-cleanup-function-cleanup-folder-mlc-packing-ml-1209133486) | `mlc/packing.ml:290` | 7 | 5 | 3 | 3 | 2 | 277.43 | 64.05 |
| [`mlc.packing.makeOverlay`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-makeoverlay-function-makeoverlay-original-packed-restored-mlc-packing-ml-446939783) | `mlc/packing.ml:197` | 21 | 20 | 6 | 10 | 3 | 1473.05 | 48.17 |
| [`mlc.packing.parseOptions`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-parseoptions-function-parseoptions-args-mlc-packing-ml-2049723595) | `mlc/packing.ml:146` | 37 | 37 | 26 | 49 | 4 | 2094 | 39.04 |
| [`mlc.packing.parseOverlay`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-parseoverlay-function-parseoverlay-image-mlc-packing-ml-1994926891) | `mlc/packing.ml:222` | 37 | 44 | 23 | 24 | 2 | 2657.65 | 38.72 |
| [`mlc.packing.readImage`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-readimage-function-readimage-path-mlc-packing-ml-187032787) | `mlc/packing.ml:186` | 5 | 4 | 5 | 4 | 1 | 274.79 | 67 |
| [`mlc.packing.restoreImage`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-restoreimage-function-restoreimage-restored-info-mlc-packing-ml-8737460) | `mlc/packing.ml:263` | 10 | 12 | 5 | 4 | 1 | 682.43 | 57.67 |
| [`mlc.packing.runTool`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-runtool-function-runtool-upx-arguments-runner-mlc-packing-ml-1641203203) | `mlc/packing.ml:302` | 5 | 4 | 2 | 1 | 1 | 190.4 | 68.52 |
| [`mlc.packing.stageDirectory`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-stagedirectory-function-stagedirectory-destination-mlc-packing-ml-456493542) | `mlc/packing.ml:276` | 7 | 5 | 3 | 3 | 2 | 232.99 | 64.59 |
| [`mlc.packing.transform`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-transform-function-transform-source-destination-upx-unpack-replace-runner-mlc-packing-ml-1386066656) | `mlc/packing.ml:316` | 74 | 85 | 46 | 62 | 2 | 5780.62 | 26.7 |
| [`mlc.packing.u32at`](File-mlc-packing-ml-1689146092.md#function-function-mlc-packing-u32at-function-u32at-data-offset-mlc-packing-ml-1484204415) | `mlc/packing.ml:140` | 3 | 1 | 1 | 0 | 0 | 203.13 | 73.3 |
| [`mlc.pdb_info._codeview`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-codeview-function-codeview-asm-mlc-pdb-info-ml-948339967) | `mlc/pdb_info.ml:70` | 95 | 78 | 22 | 46 | 5 | 7454.74 | 26.78 |
| [`mlc.pdb_info._coff_object`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-coff-object-function-coff-object-text-cv-relocations-symbols-mlc-pdb-info-ml-1112696162) | `mlc/pdb_info.ml:189` | 41 | 35 | 6 | 7 | 2 | 3316.93 | 39.36 |
| [`mlc.pdb_info._coff_section`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-coff-section-function-coff-section-name-size-data-at-reloc-at-reloc-count-characteristics-mlc-pdb-info-ml-1203178122) | `mlc/pdb_info.ml:178` | 4 | 1 | 1 | 0 | 0 | 367.36 | 68.77 |
| [`mlc.pdb_info._companion_rsds`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-companion-rsds-function-companion-rsds-image-text-expected-rva-mlc-pdb-info-ml-682311378) | `mlc/pdb_info.ml:254` | 37 | 37 | 19 | 26 | 3 | 2556.85 | 39.37 |
| [`mlc.pdb_info._cstr`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-cstr-function-cstr-value-mlc-pdb-info-ml-1785730293) | `mlc/pdb_info.ml:36` | 3 | 1 | 1 | 0 | 0 | 68.11 | 76.62 |
| [`mlc.pdb_info._find_linker`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-find-linker-function-find-linker-mlc-pdb-info-ml-482964180) | `mlc/pdb_info.ml:294` | 33 | 30 | 15 | 34 | 5 | 1697.81 | 42.24 |
| [`mlc.pdb_info._pad4`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-pad4-function-pad4-value-mlc-pdb-info-ml-161810563) | `mlc/pdb_info.ml:29` | 3 | 1 | 1 | 0 | 0 | 57.36 | 77.14 |
| [`mlc.pdb_info._record`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-record-function-record-kind-payload-mlc-pdb-info-ml-1749263252) | `mlc/pdb_info.ml:44` | 8 | 6 | 3 | 2 | 1 | 368.02 | 61.93 |
| [`mlc.pdb_info._subsection`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-subsection-function-subsection-data-kind-payload-mlc-pdb-info-ml-990973616) | `mlc/pdb_info.ml:58` | 7 | 4 | 2 | 1 | 1 | 325.07 | 63.71 |
| [`mlc.pdb_info._u16_at`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-u16-at-function-u16-at-data-at-mlc-pdb-info-ml-865220381) | `mlc/pdb_info.ml:235` | 4 | 3 | 3 | 2 | 1 | 204.33 | 70.29 |
| [`mlc.pdb_info._u32_at`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-u32-at-function-u32-at-data-at-mlc-pdb-info-ml-1296340401) | `mlc/pdb_info.ml:244` | 4 | 3 | 3 | 2 | 1 | 320.63 | 68.92 |
| [`mlc.pdb_info.build`](File-mlc-pdb-info-ml-193292112.md#function-function-mlc-pdb-info-build-function-build-asm-text-output-exe-text-rva-reference-path-runner-mlc-pdb-info-ml-695991590) | `mlc/pdb_info.ml:336` | 33 | 35 | 10 | 9 | 1 | 2035.09 | 42.36 |
| [`mlc.pe._bytes_from_array`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-from-array-function-bytes-from-array-arr-mlc-pe-ml-1077762051) | `mlc/pe.ml:122` | 8 | 6 | 3 | 2 | 1 | 260.06 | 62.99 |
| [`mlc.pe._bytes_ljust`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-ljust-function-bytes-ljust-b-size-mlc-pe-ml-1363468897) | `mlc/pe.ml:140` | 3 | 1 | 1 | 0 | 0 | 53.15 | 77.38 |
| [`mlc.pe._bytes_pad_to`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-pad-to-function-bytes-pad-to-b-size-mlc-pe-ml-863210917) | `mlc/pe.ml:133` | 4 | 3 | 2 | 1 | 1 | 143.06 | 71.5 |
| [`mlc.pe._bytes_write_at`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-bytes-write-at-function-bytes-write-at-dst-offset-src-mlc-pe-ml-671643854) | `mlc/pe.ml:146` | 5 | 4 | 2 | 1 | 1 | 160 | 69.05 |
| [`mlc.pe._export_name_before`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-export-name-before-function-export-name-before-left-right-mlc-pe-ml-995279669) | `mlc/pe.ml:745` | 3 | 1 | 1 | 0 | 0 | 117.21 | 74.97 |
| [`mlc.pe._exports`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-exports-function-exports-name-exports-text-rva-base-rva-mlc-pe-ml-2115250716) | `mlc/pe.ml:755` | 21 | 18 | 2 | 1 | 1 | 1245.63 | 49.21 |
| [`mlc.pe._find_section_by_name`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-find-section-by-name-function-find-section-by-name-pe-name-mlc-pe-ml-696213732) | `mlc/pe.ml:217` | 9 | 6 | 4 | 4 | 2 | 283.28 | 61.48 |
| [`mlc.pe._imports_get_funcs`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-imports-get-funcs-function-imports-get-funcs-imports-dll-mlc-pe-ml-734763102) | `mlc/pe.ml:185` | 9 | 6 | 4 | 4 | 2 | 264.7 | 61.68 |
| [`mlc.pe._named_get`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-named-get-function-named-get-arr-name-default-value-mlc-pe-ml-1950578045) | `mlc/pe.ml:154` | 10 | 8 | 5 | 5 | 2 | 382.74 | 59.43 |
| [`mlc.pe._named_set`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-named-set-function-named-set-arr-name-value-mlc-pe-ml-2095775155) | `mlc/pe.ml:167` | 15 | 9 | 7 | 12 | 4 | 593.88 | 53.98 |
| [`mlc.pe._next_section_raw_addr`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-next-section-raw-addr-function-next-section-raw-addr-pe-mlc-pe-ml-1712410717) | `mlc/pe.ml:207` | 7 | 4 | 2 | 1 | 1 | 199.04 | 65.2 |
| [`mlc.pe._relocation_before`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-relocation-before-function-relocation-before-left-right-mlc-pe-ml-823989583) | `mlc/pe.ml:814` | 3 | 1 | 1 | 0 | 0 | 43.19 | 78.01 |
| [`mlc.pe._section_name_bytes`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-section-name-bytes-function-section-name-bytes-name-mlc-pe-ml-427745929) | `mlc/pe.ml:197` | 7 | 4 | 2 | 1 | 1 | 130.8 | 66.48 |
| [`mlc.pe._utf16z`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-utf16z-function-utf16z-text-mlc-pe-ml-1643414387) | `mlc/pe.ml:259` | 50 | 43 | 15 | 25 | 3 | 2066.32 | 37.71 |
| [`mlc.pe._version_block`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-version-block-function-version-block-name-kind-value-children-mlc-pe-ml-464841191) | `mlc/pe.ml:316` | 10 | 8 | 3 | 2 | 1 | 698.07 | 57.87 |
| [`mlc.pe._version_parts`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-version-parts-function-version-parts-version-mlc-pe-ml-817334308) | `mlc/pe.ml:330` | 20 | 21 | 10 | 14 | 3 | 966.5 | 49.37 |
| [`mlc.pe.add_base_relocations`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-add-base-relocations-function-add-base-relocations-pe-relocations-mlc-pe-ml-1311838606) | `mlc/pe.ml:821` | 9 | 8 | 2 | 1 | 1 | 385 | 60.81 |
| [`mlc.pe.add_section`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-add-section-function-add-section-pe-name-data-characteristics-mlc-pe-ml-1626907056) | `mlc/pe.ml:249` | 5 | 3 | 1 | 0 | 0 | 190.16 | 68.66 |
| [`mlc.pe.add_version_resource`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-add-version-resource-function-add-version-resource-pe-metadata-mlc-pe-ml-991609342) | `mlc/pe.ml:357` | 34 | 31 | 8 | 9 | 2 | 3004.42 | 41.17 |
| [`mlc.pe.build`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-function-build-pe-mlc-pe-ml-176955077) | `mlc/pe.ml:428` | 165 | 143 | 35 | 58 | 3 | 10059.4 | 18.89 |
| [`mlc.pe.build_base_relocations`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-base-relocations-function-build-base-relocations-relocations-mlc-pe-ml-1693923785) | `mlc/pe.ml:833` | 23 | 21 | 9 | 14 | 3 | 1185.54 | 47.56 |
| [`mlc.pe.build_dll`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-dll-function-build-dll-text-name-exports-mlc-pe-ml-1148334479) | `mlc/pe.ml:781` | 20 | 18 | 1 | 0 | 0 | 1189.6 | 49.95 |
| [`mlc.pe.build_exports`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-exports-function-build-exports-name-exports-text-rva-base-rva-mlc-pe-ml-1725913524) | `mlc/pe.ml:808` | 3 | 1 | 1 | 0 | 0 | 124 | 74.8 |
| [`mlc.pe.build_idata`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-build-idata-function-build-idata-imports-base-rva-mlc-pe-ml-121533309) | `mlc/pe.ml:621` | 103 | 80 | 22 | 47 | 5 | 5642.47 | 26.87 |
| [`mlc.pe.layout`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-layout-function-layout-pe-mlc-pe-ml-1996787905) | `mlc/pe.ml:397` | 25 | 20 | 4 | 6 | 3 | 1010.65 | 47.93 |
| [`mlc.pe.newPEBuilder`](File-mlc-pe-ml-319201864.md#function-function-mlc-pe-newpebuilder-function-newpebuilder-mlc-pe-ml-1520997444) | `mlc/pe.ml:228` | 15 | 1 | 1 | 0 | 0 | 160 | 58.78 |
| [`mlc.project._abspath`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-abspath-function-abspath-path-mlc-project-ml-1572840265) | `mlc/project.ml:176` | 8 | 8 | 5 | 4 | 1 | 322.09 | 62.07 |
| [`mlc.project._append_unique_path`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-append-unique-path-function-append-unique-path-paths-path-mlc-project-ml-91913875) | `mlc/project.ml:694` | 9 | 6 | 4 | 6 | 3 | 302.86 | 61.27 |
| [`mlc.project._appendResources`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-appendresources-function-appendresources-file-entries-directory-footer-mlc-project-ml-443144192) | `mlc/project.ml:1083` | 13 | 10 | 2 | 1 | 1 | 661.24 | 55.68 |
| [`mlc.project._atomic_cache_replace`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-atomic-cache-replace-function-atomic-cache-replace-source-path-destination-path-mlc-project-ml-377815657) | `mlc/project.ml:1223` | 3 | 1 | 1 | 0 | 0 | 62.27 | 76.89 |
| [`mlc.project._atomic_replace`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-atomic-replace-function-atomic-replace-source-path-destination-path-mlc-project-ml-2036966507) | `mlc/project.ml:1208` | 4 | 3 | 2 | 1 | 1 | 122.62 | 71.97 |
| [`mlc.project._cache_artifact_path`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-cache-artifact-path-function-cache-artifact-path-pb-digest-mlc-project-ml-423707984) | `mlc/project.ml:948` | 3 | 1 | 1 | 0 | 0 | 85.95 | 75.91 |
| [`mlc.project._canon_linux`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-canon-linux-function-canon-linux-path-mlc-project-ml-1761756277) | `mlc/project.ml:194` | 26 | 23 | 13 | 20 | 4 | 966.62 | 46.48 |
| [`mlc.project._collect_import_dependencies`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-collect-import-dependencies-function-collect-import-dependencies-collector-include-dirs-excluded-mlc-project-ml-1279196130) | `mlc/project.ml:820` | 38 | 27 | 26 | 48 | 5 | 2462.85 | 38.29 |
| [`mlc.project._collect_ml_files`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-collect-ml-files-function-collect-ml-files-path-excluded-collector-mlc-project-ml-349996124) | `mlc/project.ml:686` | 3 | 1 | 1 | 0 | 0 | 78.87 | 76.18 |
| [`mlc.project._collect_ml_files_inner`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-collect-ml-files-inner-function-collect-ml-files-inner-path-excluded-collector-follow-directory-link-mlc-project-ml-1921535988) | `mlc/project.ml:653` | 27 | 29 | 20 | 21 | 2 | 1836.82 | 43.23 |
| [`mlc.project._collector_add_import_file`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-collector-add-import-file-function-collector-add-import-file-collector-path-excluded-mlc-project-ml-1071809644) | `mlc/project.ml:801` | 12 | 10 | 6 | 5 | 1 | 593.02 | 56.23 |
| [`mlc.project._copy_file_preserve_mode`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-copy-file-preserve-mode-function-copy-file-preserve-mode-source-path-destination-path-mlc-project-ml-1481878617) | `mlc/project.ml:954` | 5 | 4 | 2 | 1 | 1 | 151.27 | 69.22 |
| [`mlc.project._dirname`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-dirname-function-dirname-path-mlc-project-ml-1922658205) | `mlc/project.ml:139` | 12 | 10 | 6 | 8 | 3 | 385 | 57.55 |
| [`mlc.project._ensure_dir`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-ensure-dir-function-ensure-dir-path-mlc-project-ml-636457735) | `mlc/project.ml:230` | 10 | 11 | 9 | 9 | 2 | 446.93 | 58.42 |
| [`mlc.project._file_content_id`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-file-content-id-function-file-content-id-path-mlc-project-ml-1934850017) | `mlc/project.ml:931` | 3 | 1 | 1 | 0 | 0 | 68.11 | 76.62 |
| [`mlc.project._file_content_id_with_buffer`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-file-content-id-with-buffer-function-file-content-id-with-buffer-path-buffer-mlc-project-ml-1790270063) | `mlc/project.ml:903` | 25 | 27 | 10 | 11 | 2 | 1316 | 46.32 |
| [`mlc.project._hash_byte`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-hash-byte-function-hash-byte-h-value-mlc-project-ml-2106437887) | `mlc/project.ml:602` | 5 | 3 | 1 | 0 | 0 | 206.44 | 68.41 |
| [`mlc.project._hash_bytes`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-hash-bytes-function-hash-bytes-h-value-mlc-project-ml-1455792965) | `mlc/project.ml:610` | 8 | 7 | 4 | 3 | 1 | 277.33 | 62.66 |
| [`mlc.project._hash_text`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-hash-text-function-hash-text-h-value-mlc-project-ml-260538367) | `mlc/project.ml:621` | 4 | 3 | 2 | 1 | 1 | 144.43 | 71.48 |
| [`mlc.project._hex32`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-hex32-function-hex32-value-mlc-project-ml-1227518279) | `mlc/project.ml:863` | 10 | 7 | 2 | 1 | 1 | 199.69 | 61.81 |
| [`mlc.project._is_abs`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-is-abs-function-is-abs-path-mlc-project-ml-642925041) | `mlc/project.ml:167` | 6 | 7 | 7 | 6 | 1 | 413.68 | 63.76 |
| [`mlc.project._is_directory_link`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-is-directory-link-function-is-directory-link-path-mlc-project-ml-1407735777) | `mlc/project.ml:638` | 5 | 4 | 2 | 1 | 1 | 166.91 | 68.92 |
| [`mlc.project._is_known_key`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-is-known-key-function-is-known-key-key-mlc-project-ml-1385337063) | `mlc/project.ml:302` | 3 | 1 | 1 | 0 | 0 | 220.42 | 73.05 |
| [`mlc.project._join`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-join-function-join-a-b-mlc-project-ml-1487255859) | `mlc/project.ml:154` | 6 | 7 | 8 | 7 | 1 | 385.44 | 63.84 |
| [`mlc.project._loadResources`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-loadresources-function-loadresources-entries-base-output-mlc-project-ml-249638082) | `mlc/project.ml:427` | 19 | 20 | 7 | 10 | 2 | 1024.37 | 50.08 |
| [`mlc.project._metadata_string`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-metadata-string-function-metadata-string-value-mlc-project-ml-964698743) | `mlc/project.ml:342` | 40 | 34 | 18 | 38 | 3 | 1662 | 40.08 |
| [`mlc.project._object_cache_dir`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-object-cache-dir-function-object-cache-dir-pb-digest-mlc-project-ml-1184984058) | `mlc/project.ml:1150` | 3 | 1 | 1 | 0 | 0 | 85.11 | 75.94 |
| [`mlc.project._parse_string_array`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-parse-string-array-function-parse-string-array-value-mlc-project-ml-804613051) | `mlc/project.ml:258` | 41 | 38 | 28 | 44 | 3 | 2376 | 37.41 |
| [`mlc.project._path_key`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-path-key-function-path-key-path-mlc-project-ml-1639727953) | `mlc/project.ml:628` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |
| [`mlc.project._project_u32le`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-project-u32le-function-project-u32le-value-offset-mlc-project-ml-2074318368) | `mlc/project.ml:897` | 3 | 1 | 1 | 0 | 0 | 203.13 | 73.3 |
| [`mlc.project._project_word_char`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-project-word-char-function-project-word-char-source-index-mlc-project-ml-2072998205) | `mlc/project.ml:714` | 5 | 4 | 3 | 2 | 1 | 355 | 66.49 |
| [`mlc.project._quoted_import_paths`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-quoted-import-paths-function-quoted-import-paths-source-mlc-project-ml-1344714487) | `mlc/project.ml:766` | 32 | 24 | 19 | 31 | 5 | 1568.99 | 42.24 |
| [`mlc.project._readResource`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-readresource-function-readresource-file-remaining-mlc-project-ml-612610626) | `mlc/project.ml:414` | 8 | 8 | 3 | 2 | 1 | 343.65 | 62.14 |
| [`mlc.project._relative_path`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-relative-path-function-relative-path-base-value-mlc-project-ml-1890277016) | `mlc/project.ml:223` | 4 | 3 | 2 | 1 | 1 | 121.84 | 71.99 |
| [`mlc.project._resourceEntryLess`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-resourceentryless-function-resourceentryless-left-right-mlc-project-ml-2082199335) | `mlc/project.ml:407` | 3 | 1 | 1 | 0 | 0 | 117.21 | 74.97 |
| [`mlc.project._resourceU32`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-resourceu32-function-resourceu32-value-mlc-project-ml-773267343) | `mlc/project.ml:1049` | 7 | 4 | 2 | 1 | 1 | 187.98 | 65.37 |
| [`mlc.project._resourceValue`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-resourcevalue-function-resourcevalue-line-mlc-project-ml-139983128) | `mlc/project.ml:385` | 17 | 10 | 8 | 11 | 2 | 460.12 | 53.44 |
| [`mlc.project._skip_import_trivia`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-skip-import-trivia-function-skip-import-trivia-source-index-mlc-project-ml-141654301) | `mlc/project.ml:722` | 26 | 20 | 18 | 26 | 3 | 1058.19 | 45.53 |
| [`mlc.project._skip_project_string`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-skip-project-string-function-skip-project-string-source-index-mlc-project-ml-2029185969) | `mlc/project.ml:751` | 12 | 9 | 4 | 5 | 2 | 292.56 | 58.65 |
| [`mlc.project._string_less`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-string-less-function-string-less-left-right-mlc-project-ml-2012463843) | `mlc/project.ml:876` | 13 | 12 | 6 | 10 | 3 | 550 | 55.71 |
| [`mlc.project._unquote`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-unquote-function-unquote-value-mlc-project-ml-2065359739) | `mlc/project.ml:247` | 8 | 7 | 4 | 3 | 1 | 470 | 61.05 |
| [`mlc.project._valid_define_name`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-valid-define-name-function-valid-define-name-name-mlc-project-ml-1269587149) | `mlc/project.ml:308` | 12 | 11 | 17 | 19 | 3 | 803.61 | 53.83 |
| [`mlc.project._valid_define_value`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-valid-define-value-function-valid-define-value-value-mlc-project-ml-812173753) | `mlc/project.ml:323` | 15 | 14 | 9 | 9 | 2 | 659.92 | 53.39 |
| [`mlc.project._valid_project_digest`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-valid-project-digest-function-valid-project-digest-value-mlc-project-ml-928786795) | `mlc/project.ml:937` | 8 | 7 | 8 | 8 | 2 | 418.76 | 60.86 |
| [`mlc.project._writeResources`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-writeresources-function-writeresources-file-start-entries-directory-footer-tail-mlc-project-ml-1942139916) | `mlc/project.ml:1064` | 13 | 9 | 3 | 2 | 1 | 480.88 | 56.52 |
| [`mlc.project.appendResources`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-appendresources-function-appendresources-path-entries-mlc-project-ml-565059233) | `mlc/project.ml:1100` | 25 | 24 | 6 | 5 | 1 | 1311.1 | 46.87 |
| [`mlc.project.ensureOutputDirectory`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-ensureoutputdirectory-function-ensureoutputdirectory-output-path-mlc-project-ml-196881123) | `mlc/project.ml:1332` | 3 | 1 | 1 | 0 | 0 | 47.55 | 77.71 |
| [`mlc.project.expandArgs`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-expandargs-function-expandargs-args-mlc-project-ml-1114332615) | `mlc/project.ml:449` | 148 | 145 | 74 | 134 | 3 | 10846.01 | 14.45 |
| [`mlc.project.fingerprint`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-fingerprint-function-fingerprint-pb-input-path-include-dirs-mlc-project-ml-1921258819) | `mlc/project.ml:970` | 65 | 58 | 20 | 27 | 3 | 4101.12 | 32.47 |
| [`mlc.project.restore`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-restore-function-restore-pb-digest-output-path-mlc-project-ml-1242055481) | `mlc/project.ml:1130` | 17 | 22 | 12 | 11 | 1 | 1122.67 | 50.19 |
| [`mlc.project.restoreObjects`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-restoreobjects-function-restoreobjects-pb-digest-mlc-project-ml-1176711488) | `mlc/project.ml:1157` | 46 | 56 | 26 | 32 | 2 | 2943.87 | 35.94 |
| [`mlc.project.store`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-store-function-store-pb-digest-output-path-mlc-project-ml-1878511363) | `mlc/project.ml:1235` | 31 | 34 | 14 | 16 | 3 | 1734.23 | 42.9 |
| [`mlc.project.storeObjects`](File-mlc-project-ml-1332928426.md#function-function-mlc-project-storeobjects-function-storeobjects-pb-digest-source-dir-mlc-project-ml-833177017) | `mlc/project.ml:1273` | 51 | 53 | 24 | 31 | 3 | 3273.56 | 34.91 |
| [`mlc.shared_runtime._append_unique`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-append-unique-function-append-unique-values-value-mlc-shared-runtime-ml-182273883) | `mlc/shared_runtime.ml:100` | 6 | 4 | 3 | 3 | 2 | 131.69 | 67.78 |
| [`mlc.shared_runtime._contains`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-contains-function-contains-values-value-mlc-shared-runtime-ml-766542819) | `mlc/shared_runtime.ml:155` | 6 | 4 | 3 | 3 | 2 | 112.59 | 68.26 |
| [`mlc.shared_runtime._emit_module_init`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-module-init-function-emit-module-init-state-mlc-shared-runtime-ml-572212425) | `mlc/shared_runtime.ml:471` | 39 | 37 | 1 | 0 | 0 | 3026.33 | 40.78 |
| [`mlc.shared_runtime._ensure_data`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-ensure-data-function-ensure-data-state-label-value-0-mlc-shared-runtime-ml-1562868045) | `mlc/shared_runtime.ml:144` | 7 | 4 | 2 | 1 | 1 | 275.94 | 64.21 |
| [`mlc.shared_runtime._error`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-error-function-error-state-label-message-number-1981-mlc-shared-runtime-ml-795242033) | `mlc/shared_runtime.ml:460` | 8 | 6 | 1 | 0 | 0 | 451.89 | 61.57 |
| [`mlc.shared_runtime._heap_flag`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-heap-flag-function-heap-flag-state-name-mlc-shared-runtime-ml-1119498212) | `mlc/shared_runtime.ml:60` | 7 | 6 | 6 | 6 | 2 | 322.02 | 63.2 |
| [`mlc.shared_runtime._pairs`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-pairs-function-pairs-values-mlc-shared-runtime-ml-696290458) | `mlc/shared_runtime.ml:109` | 13 | 11 | 7 | 9 | 3 | 503.66 | 55.84 |
| [`mlc.shared_runtime._private`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-private-function-private-name-mlc-shared-runtime-ml-646986937) | `mlc/shared_runtime.ml:93` | 3 | 1 | 1 | 0 | 0 | 75.28 | 76.32 |
| [`mlc.shared_runtime._put_u64`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-put-u64-function-put-u64-data-offset-value-mlc-shared-runtime-ml-2135356490) | `mlc/shared_runtime.ml:322` | 7 | 4 | 2 | 1 | 1 | 180.94 | 65.49 |
| [`mlc.shared_runtime._record_less`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-record-less-function-record-less-left-right-mlc-shared-runtime-ml-113142817) | `mlc/shared_runtime.ml:126` | 13 | 12 | 6 | 10 | 3 | 514.95 | 55.91 |
| [`mlc.shared_runtime._slot`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-slot-function-slot-key-mlc-shared-runtime-ml-1523898129) | `mlc/shared_runtime.ml:87` | 3 | 1 | 1 | 0 | 0 | 58.81 | 77.07 |
| [`mlc.shared_runtime._starts`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-starts-function-starts-text-prefix-mlc-shared-runtime-ml-549582605) | `mlc/shared_runtime.ml:80` | 4 | 3 | 2 | 1 | 1 | 155.32 | 71.25 |
| [`mlc.shared_runtime.config_bits`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-config-bits-function-config-bits-state-mlc-shared-runtime-ml-980202123) | `mlc/shared_runtime.ml:70` | 6 | 6 | 3 | 2 | 1 | 178.41 | 66.86 |
| [`mlc.shared_runtime.emit_dynamic_lookup`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-dynamic-lookup-function-emit-dynamic-lookup-state-key-type-register-mlc-shared-runtime-ml-1584318942) | `mlc/shared_runtime.ml:178` | 10 | 7 | 2 | 1 | 1 | 534.71 | 58.81 |
| [`mlc.shared_runtime.emit_host_attach`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-host-attach-function-emit-host-attach-state-descriptor-import-label-expected-crc32-expected-crc32c-host-table-label-mlc-shared-runtime-ml-562178592) | `mlc/shared_runtime.ml:532` | 9 | 7 | 1 | 0 | 0 | 502.95 | 60.13 |
| [`mlc.shared_runtime.emit_host_helpers`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-host-helpers-function-emit-host-helpers-state-mlc-shared-runtime-ml-2110439829) | `mlc/shared_runtime.ml:554` | 237 | 222 | 16 | 16 | 2 | 23999.3 | 15.38 |
| [`mlc.shared_runtime.emit_host_init`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-host-init-function-emit-host-init-state-descriptor-import-label-mlc-shared-runtime-ml-1358882783) | `mlc/shared_runtime.ml:545` | 6 | 4 | 1 | 0 | 0 | 229.35 | 66.36 |
| [`mlc.shared_runtime.emit_lookup`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-lookup-function-emit-lookup-state-table-label-key-mlc-shared-runtime-ml-92993437) | `mlc/shared_runtime.ml:515` | 10 | 7 | 2 | 1 | 1 | 569.8 | 58.62 |
| [`mlc.shared_runtime.emit_symbol_table`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-emit-symbol-table-function-emit-symbol-table-state-label-records-mlc-shared-runtime-ml-973370503) | `mlc/shared_runtime.ml:334` | 21 | 15 | 4 | 5 | 2 | 1195.18 | 49.07 |
| [`mlc.shared_runtime.finalize_module`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-finalize-module-function-finalize-module-state-mlc-shared-runtime-ml-1696884611) | `mlc/shared_runtime.ml:358` | 96 | 80 | 16 | 20 | 3 | 7553.65 | 27.45 |
| [`mlc.shared_runtime.prepare_host`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-prepare-host-function-prepare-host-state-mlc-shared-runtime-ml-857212373) | `mlc/shared_runtime.ml:164` | 9 | 6 | 2 | 1 | 1 | 218.51 | 62.53 |
| [`mlc.shared_runtime.prepare_module`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-prepare-module-function-prepare-module-state-config-probe-void-mlc-shared-runtime-ml-990722264) | `mlc/shared_runtime.ml:270` | 47 | 37 | 13 | 16 | 2 | 2830.52 | 37.61 |
| [`mlc.shared_runtime.runtime_helpers`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-runtime-helpers-function-runtime-helpers-mlc-shared-runtime-ml-1222067960) | `mlc/shared_runtime.ml:53` | 3 | 1 | 1 | 0 | 0 | 2079.12 | 66.23 |
| [`mlc.shared_runtime.supported_runtime_helpers`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-supported-runtime-helpers-function-supported-runtime-helpers-state-mlc-shared-runtime-ml-268714379) | `mlc/shared_runtime.ml:797` | 10 | 9 | 7 | 8 | 2 | 626.47 | 57.66 |
| [`mlc.shared_runtime.symbol_records`](File-mlc-shared-runtime-ml-786874011.md#function-function-mlc-shared-runtime-symbol-records-function-symbol-records-state-mlc-shared-runtime-ml-1753921877) | `mlc/shared_runtime.ml:191` | 74 | 63 | 32 | 48 | 4 | 5176.6 | 28.91 |
| [`mlc.sysv_runtime._array_has`](File-mlc-sysv-runtime-ml-545176255.md#function-function-mlc-sysv-runtime-array-has-function-array-has-values-wanted-mlc-sysv-runtime-ml-1149111971) | `mlc/sysv_runtime.ml:51` | 7 | 6 | 4 | 4 | 2 | 222.91 | 64.59 |
| [`mlc.sysv_runtime._extern_param_type`](File-mlc-sysv-runtime-ml-545176255.md#function-function-mlc-sysv-runtime-extern-param-type-function-extern-param-type-param-mlc-sysv-runtime-ml-1484235229) | `mlc/sysv_runtime.ml:38` | 10 | 10 | 6 | 8 | 2 | 519.19 | 58.37 |
| [`mlc.sysv_runtime.emit_extern_thunks`](File-mlc-sysv-runtime-ml-545176255.md#function-function-mlc-sysv-runtime-emit-extern-thunks-function-emit-extern-thunks-state-eager-mlc-sysv-runtime-ml-1273104865) | `mlc/sysv_runtime.ml:61` | 197 | 175 | 33 | 75 | 5 | 14704.97 | 16.33 |
| [`mlc.tools._arr_concat_chunks_balanced`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-concat-chunks-balanced-function-arr-concat-chunks-balanced-parts-mlc-tools-ml-2039363910) | `mlc/tools.ml:1237` | 18 | 13 | 6 | 8 | 3 | 630.85 | 52.21 |
| [`mlc.tools._arr_copy_prefix`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-copy-prefix-function-arr-copy-prefix-arr-n-mlc-tools-ml-728550065) | `mlc/tools.ml:1134` | 8 | 6 | 4 | 3 | 1 | 261.52 | 62.83 |
| [`mlc.tools._arr_fill`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-fill-function-arr-fill-n-fill-mlc-tools-ml-178556933) | `mlc/tools.ml:1125` | 4 | 3 | 3 | 2 | 1 | 142.62 | 71.38 |
| [`mlc.tools._arr_tail_from_array`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-tail-from-array-function-arr-tail-from-array-arr-cap-mlc-tools-ml-1753405711) | `mlc/tools.ml:1174` | 11 | 10 | 5 | 4 | 1 | 432.43 | 58.15 |
| [`mlc.tools._arr_tail_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-tail-new-function-arr-tail-new-cap-mlc-tools-ml-1217985466) | `mlc/tools.ml:1166` | 5 | 4 | 3 | 2 | 1 | 180.09 | 68.56 |
| [`mlc.tools._arr_tail_to_array`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-tail-to-array-function-arr-tail-to-array-tail-mlc-tools-ml-1979359264) | `mlc/tools.ml:1258` | 34 | 32 | 15 | 19 | 2 | 1161.22 | 43.11 |
| [`mlc.tools._arr_unwrap_value`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-unwrap-value-function-arr-unwrap-value-value-mlc-tools-ml-92285567) | `mlc/tools.ml:1154` | 9 | 5 | 4 | 3 | 1 | 136.74 | 63.69 |
| [`mlc.tools._arr_wrap_value`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-wrap-value-function-arr-wrap-value-value-mlc-tools-ml-1234776493) | `mlc/tools.ml:1145` | 6 | 3 | 2 | 1 | 1 | 77.71 | 69.52 |
| [`mlc.tools._ast_bin_ensure`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-bin-ensure-function-ast-bin-ensure-need-mlc-tools-ml-1325192418) | `mlc/tools.ml:253` | 28 | 26 | 6 | 5 | 1 | 1034.01 | 46.52 |
| [`mlc.tools._ast_intern`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-intern-function-ast-intern-index-map-values-text-mlc-tools-ml-385940662) | `mlc/tools.ml:325` | 8 | 7 | 3 | 2 | 1 | 374.06 | 61.88 |
| [`mlc.tools._ast_leaf_ensure`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-leaf-ensure-function-ast-leaf-ensure-need-mlc-tools-ml-826634498) | `mlc/tools.ml:288` | 28 | 26 | 6 | 5 | 1 | 1034.01 | 46.52 |
| [`mlc.tools._ast_leaf_kind_id`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-leaf-kind-id-function-ast-leaf-kind-id-kind-mlc-tools-ml-133961742) | `mlc/tools.ml:336` | 8 | 11 | 6 | 5 | 1 | 237.19 | 62.86 |
| [`mlc.tools._ast_leaf_kind_name`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-leaf-kind-name-function-ast-leaf-kind-name-kind-id-mlc-tools-ml-625233154) | `mlc/tools.ml:347` | 8 | 11 | 6 | 5 | 1 | 237.19 | 62.86 |
| [`mlc.tools._ast_u32_read`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-u32-read-inline-function-ast-u32-read-buf-index-mlc-tools-ml-525585164) | `mlc/tools.ml:195` | 6 | 2 | 1 | 0 | 0 | 220.81 | 66.48 |
| [`mlc.tools._ast_u32_write`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-u32-write-function-ast-u32-write-buf-index-value-mlc-tools-ml-2014669730) | `mlc/tools.ml:185` | 7 | 5 | 1 | 0 | 0 | 302.61 | 64.06 |
| [`mlc.tools._bp_chunk_count`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-bp-chunk-count-inline-function-bp-chunk-count-bp-mlc-tools-ml-2054420897) | `mlc/tools.ml:1726` | 17 | 16 | 11 | 17 | 3 | 816.85 | 51.29 |
| [`mlc.tools._bp_chunk_get`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-bp-chunk-get-function-bp-chunk-get-bp-idx-mlc-tools-ml-1210112987) | `mlc/tools.ml:1746` | 22 | 14 | 11 | 14 | 3 | 965.88 | 48.34 |
| [`mlc.tools._bp_chunk_push`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-bp-chunk-push-function-bp-chunk-push-bp-page-mlc-tools-ml-22882391) | `mlc/tools.ml:1787` | 6 | 4 | 1 | 0 | 0 | 185.84 | 67 |
| [`mlc.tools._bp_chunk_set`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-bp-chunk-set-function-bp-chunk-set-bp-idx-page-mlc-tools-ml-702734724) | `mlc/tools.ml:1771` | 13 | 10 | 2 | 1 | 1 | 431.02 | 56.98 |
| [`mlc.tools._bp_ensure`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-bp-ensure-function-bp-ensure-bp-need-mlc-tools-ml-395796612) | `mlc/tools.ml:1796` | 9 | 8 | 4 | 3 | 1 | 302.86 | 61.27 |
| [`mlc.tools._chunks_is_paged`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-is-paged-inline-function-chunks-is-paged-chunks-mlc-tools-ml-133065431) | `mlc/tools.ml:1304` | 5 | 5 | 4 | 3 | 1 | 233.83 | 67.63 |
| [`mlc.tools._chunks_materialize`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-materialize-function-chunks-materialize-chunks-mlc-tools-ml-629470818) | `mlc/tools.ml:1377` | 17 | 17 | 7 | 7 | 2 | 575 | 52.89 |
| [`mlc.tools._chunks_paged_from_array`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-paged-from-array-function-chunks-paged-from-array-chunks-mlc-tools-ml-1180778236) | `mlc/tools.ml:1350` | 8 | 6 | 4 | 3 | 1 | 274.02 | 62.69 |
| [`mlc.tools._chunks_paged_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-paged-new-function-chunks-paged-new-mlc-tools-ml-1761353226) | `mlc/tools.ml:1312` | 3 | 1 | 1 | 0 | 0 | 71.7 | 76.47 |
| [`mlc.tools._chunks_paged_push`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-paged-push-function-chunks-paged-push-chunks-chunk-mlc-tools-ml-560933513) | `mlc/tools.ml:1318` | 26 | 27 | 12 | 13 | 2 | 1307.73 | 45.7 |
| [`mlc.tools._chunks_paged_tag`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-paged-tag-inline-function-chunks-paged-tag-mlc-tools-ml-312589883) | `mlc/tools.ml:1298` | 3 | 1 | 1 | 0 | 0 | 27 | 79.44 |
| [`mlc.tools._chunks_push_chunk`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-chunks-push-chunk-function-chunks-push-chunk-chunks-chunk-mlc-tools-ml-1249179521) | `mlc/tools.ml:1361` | 13 | 8 | 4 | 3 | 1 | 311.14 | 57.71 |
| [`mlc.tools._fm_hash_any`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fm-hash-any-function-fm-hash-any-key-mlc-tools-ml-406633905) | `mlc/tools.ml:731` | 48 | 47 | 24 | 40 | 3 | 1982.66 | 37.01 |
| [`mlc.tools._fm_insert_no_resize`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fm-insert-no-resize-function-fm-insert-no-resize-mapv-key-value-mlc-tools-ml-1526516226) | `mlc/tools.ml:903` | 33 | 32 | 8 | 11 | 3 | 1158.78 | 44.34 |
| [`mlc.tools._fm_is_valid`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fm-is-valid-function-fm-is-valid-mapv-mlc-tools-ml-1950842590) | `mlc/tools.ml:787` | 12 | 19 | 12 | 11 | 1 | 717.99 | 54.85 |
| [`mlc.tools._fm_next_pow2`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fm-next-pow2-function-fm-next-pow2-n-mlc-tools-ml-582127918) | `mlc/tools.ml:720` | 8 | 6 | 4 | 3 | 1 | 173.92 | 64.08 |
| [`mlc.tools._fm_probe_slot`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fm-probe-slot-function-fm-probe-slot-mapv-key-mlc-tools-ml-175160969) | `mlc/tools.ml:887` | 13 | 13 | 5 | 6 | 2 | 569.35 | 55.73 |
| [`mlc.tools._fm_rehash`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fm-rehash-function-fm-rehash-mapv-new-cap-mlc-tools-ml-1223263127) | `mlc/tools.ml:939` | 11 | 9 | 5 | 5 | 2 | 485.97 | 57.8 |
| [`mlc.tools._u64_mask`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-u64-mask-function-u64-mask-returns-int-mlc-tools-ml-205450594) | `mlc/tools.ml:713` | 3 | 1 | 1 | 0 | 0 | 41.51 | 78.13 |
| [`mlc.tools.align_to_mod`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-align-to-mod-function-align-to-mod-n-mod-target-mlc-tools-ml-61304145) | `mlc/tools.ml:1032` | 5 | 3 | 1 | 0 | 0 | 116 | 70.16 |
| [`mlc.tools.align_up`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-align-up-function-align-up-n-as-int-a-as-int-returns-int-mlc-tools-ml-1373993483) | `mlc/tools.ml:1024` | 3 | 1 | 1 | 0 | 0 | 130.8 | 74.64 |
| [`mlc.tools.arr_chunk_count`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-count-function-arr-chunk-count-builder-mlc-tools-ml-1500029251) | `mlc/tools.ml:1693` | 4 | 3 | 2 | 1 | 1 | 144.43 | 71.48 |
| [`mlc.tools.arr_chunk_finish`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-finish-function-arr-chunk-finish-builder-mlc-tools-ml-432097025) | `mlc/tools.ml:1685` | 5 | 4 | 2 | 1 | 1 | 149.34 | 69.26 |
| [`mlc.tools.arr_chunk_get`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-get-function-arr-chunk-get-builder-idx-defaultv-mlc-tools-ml-1773739253) | `mlc/tools.ml:1702` | 4 | 3 | 2 | 1 | 1 | 181.52 | 70.78 |
| [`mlc.tools.arr_chunk_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-new-function-arr-chunk-new-cap-mlc-tools-ml-928944558) | `mlc/tools.ml:1400` | 5 | 4 | 3 | 2 | 1 | 180.94 | 68.54 |
| [`mlc.tools.arr_chunk_push`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-push-function-arr-chunk-push-builder-value-mlc-tools-ml-4942530) | `mlc/tools.ml:1448` | 8 | 7 | 2 | 1 | 1 | 307.67 | 62.61 |
| [`mlc.tools.arr_chunk_push_all`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-push-all-function-arr-chunk-push-all-builder-values-mlc-tools-ml-1045375835) | `mlc/tools.ml:1710` | 8 | 6 | 4 | 3 | 1 | 274.02 | 62.69 |
| [`mlc.tools.arr_chunk_tail_get`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-tail-get-function-arr-chunk-tail-get-tail-idx-defaultv-mlc-tools-ml-814018366) | `mlc/tools.ml:1203` | 11 | 12 | 8 | 8 | 2 | 495.42 | 57.34 |
| [`mlc.tools.arr_chunk_tail_len`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-tail-len-inline-function-arr-chunk-tail-len-tail-mlc-tools-ml-1369721375) | `mlc/tools.ml:1188` | 10 | 14 | 11 | 10 | 1 | 637.9 | 57.07 |
| [`mlc.tools.arr_chunk_tail_set`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunk-tail-set-function-arr-chunk-tail-set-tail-idx-value-mlc-tools-ml-969163644) | `mlc/tools.ml:1219` | 15 | 19 | 14 | 14 | 2 | 918.14 | 51.72 |
| [`mlc.tools.arr_chunked_count`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunked-count-function-arr-chunked-count-chunks-tail-cap-mlc-tools-ml-2019348862) | `mlc/tools.ml:1617` | 18 | 15 | 9 | 15 | 4 | 749.53 | 51.28 |
| [`mlc.tools.arr_chunked_finish`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunked-finish-function-arr-chunked-finish-chunks-tail-mlc-tools-ml-746745258) | `mlc/tools.ml:1584` | 11 | 7 | 6 | 5 | 1 | 394.2 | 58.3 |
| [`mlc.tools.arr_chunked_get`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunked-get-function-arr-chunked-get-chunks-tail-idx-cap-defaultv-mlc-tools-ml-245430672) | `mlc/tools.ml:1642` | 38 | 34 | 18 | 26 | 3 | 1633.21 | 40.62 |
| [`mlc.tools.arr_chunked_groups`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunked-groups-function-arr-chunked-groups-chunks-tail-mlc-tools-ml-456156734) | `mlc/tools.ml:1599` | 13 | 12 | 5 | 6 | 2 | 480 | 56.25 |
| [`mlc.tools.arr_chunked_pop`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunked-pop-function-arr-chunked-pop-chunks-tail-cap-mlc-tools-ml-1083390734) | `mlc/tools.ml:1460` | 29 | 23 | 9 | 16 | 4 | 1220.93 | 45.28 |
| [`mlc.tools.arr_chunked_push`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-chunked-push-function-arr-chunked-push-chunks-tail-value-cap-mlc-tools-ml-1590641689) | `mlc/tools.ml:1411` | 30 | 30 | 19 | 21 | 2 | 1691.49 | 42.62 |
| [`mlc.tools.arr_drop_last`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-drop-last-function-arr-drop-last-values-mlc-tools-ml-425046980) | `mlc/tools.ml:57` | 8 | 6 | 4 | 3 | 1 | 307.67 | 62.34 |
| [`mlc.tools.arr_merge_chunk_groups_with_tail`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-merge-chunk-groups-with-tail-function-arr-merge-chunk-groups-with-tail-groups-tail-arr-mlc-tools-ml-914227352) | `mlc/tools.ml:1522` | 29 | 24 | 13 | 18 | 3 | 1148.96 | 44.92 |
| [`mlc.tools.arr_merge_chunks_balanced`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-merge-chunks-balanced-function-arr-merge-chunks-balanced-chunks-mlc-tools-ml-1076984976) | `mlc/tools.ml:1492` | 26 | 20 | 8 | 9 | 2 | 813.99 | 47.68 |
| [`mlc.tools.arr_merge_variadic_parts`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-merge-variadic-parts-function-arr-merge-variadic-parts-parts-mlc-tools-ml-1010500314) | `mlc/tools.ml:1554` | 26 | 20 | 7 | 8 | 2 | 776.84 | 47.95 |
| [`mlc.tools.arr_vec_clear`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-clear-function-arr-vec-clear-vec-mlc-tools-ml-1133666688) | `mlc/tools.ml:589` | 6 | 5 | 2 | 1 | 1 | 135.93 | 67.82 |
| [`mlc.tools.arr_vec_count`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-count-function-arr-vec-count-vec-mlc-tools-ml-2146057648) | `mlc/tools.ml:572` | 4 | 3 | 2 | 1 | 1 | 114.45 | 72.18 |
| [`mlc.tools.arr_vec_count_trusted`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-count-trusted-inline-function-arr-vec-count-trusted-vec-returns-int-mlc-tools-ml-1209367981) | `mlc/tools.ml:580` | 6 | 6 | 3 | 2 | 1 | 197.65 | 66.55 |
| [`mlc.tools.arr_vec_finish`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-finish-function-arr-vec-finish-vec-mlc-tools-ml-1093773168) | `mlc/tools.ml:698` | 9 | 8 | 4 | 4 | 2 | 330.34 | 61.01 |
| [`mlc.tools.arr_vec_from_array`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-from-array-function-arr-vec-from-array-values-extra-cap-mlc-tools-ml-728204753) | `mlc/tools.ml:681` | 14 | 12 | 6 | 6 | 2 | 493.31 | 55.33 |
| [`mlc.tools.arr_vec_get`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-get-function-arr-vec-get-vec-idx-defaultv-mlc-tools-ml-1183303272) | `mlc/tools.ml:614` | 4 | 3 | 2 | 1 | 1 | 152.93 | 71.3 |
| [`mlc.tools.arr_vec_get_trusted`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-get-trusted-inline-function-arr-vec-get-trusted-vec-idx-defaultv-mlc-tools-ml-1052342831) | `mlc/tools.ml:623` | 5 | 4 | 4 | 3 | 1 | 255.16 | 67.36 |
| [`mlc.tools.arr_vec_is`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-is-inline-function-arr-vec-is-value-returns-bool-mlc-tools-ml-1457786993) | `mlc/tools.ml:558` | 3 | 1 | 1 | 0 | 0 | 50.19 | 77.55 |
| [`mlc.tools.arr_vec_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-new-function-arr-vec-new-initial-cap-mlc-tools-ml-1594685863) | `mlc/tools.ml:564` | 5 | 4 | 3 | 2 | 1 | 182.84 | 68.51 |
| [`mlc.tools.arr_vec_push`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-push-function-arr-vec-push-vec-value-mlc-tools-ml-78424841) | `mlc/tools.ml:654` | 23 | 19 | 8 | 12 | 3 | 837.74 | 48.75 |
| [`mlc.tools.arr_vec_release_refs`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-release-refs-function-arr-vec-release-refs-vec-mlc-tools-ml-1572066892) | `mlc/tools.ml:598` | 11 | 8 | 5 | 5 | 2 | 383.37 | 58.52 |
| [`mlc.tools.arr_vec_set`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-set-function-arr-vec-set-vec-idx-value-mlc-tools-ml-1560746662) | `mlc/tools.ml:633` | 5 | 4 | 2 | 1 | 1 | 171.3 | 68.84 |
| [`mlc.tools.arr_vec_set_trusted`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-arr-vec-set-trusted-inline-function-arr-vec-set-trusted-vec-idx-value-mlc-tools-ml-1365473039) | `mlc/tools.ml:643` | 7 | 6 | 4 | 3 | 1 | 287.34 | 63.81 |
| [`mlc.tools.ast_arena_release`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-arena-release-function-ast-arena-release-mlc-tools-ml-867495298) | `mlc/tools.ml:203` | 25 | 23 | 1 | 0 | 0 | 588.83 | 49.98 |
| [`mlc.tools.ast_bin_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-bin-new-function-ast-bin-new-left-op-right-pos-filename-mlc-tools-ml-1134644039) | `mlc/tools.ml:408` | 25 | 26 | 4 | 3 | 1 | 1072.31 | 47.75 |
| [`mlc.tools.ast_filename`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-filename-function-ast-filename-node-mlc-tools-ml-2050532786) | `mlc/tools.ml:506` | 12 | 9 | 5 | 4 | 1 | 515 | 56.8 |
| [`mlc.tools.ast_is_bin`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-is-bin-inline-function-ast-is-bin-node-mlc-tools-ml-816544171) | `mlc/tools.ml:450` | 5 | 4 | 3 | 2 | 1 | 199.69 | 68.24 |
| [`mlc.tools.ast_is_leaf`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-is-leaf-inline-function-ast-is-leaf-node-mlc-tools-ml-579049887) | `mlc/tools.ml:442` | 5 | 4 | 3 | 2 | 1 | 187.98 | 68.43 |
| [`mlc.tools.ast_is_node`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-is-node-function-ast-is-node-node-mlc-tools-ml-416585694) | `mlc/tools.ml:458` | 4 | 3 | 3 | 2 | 1 | 180.09 | 70.67 |
| [`mlc.tools.ast_kind`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-kind-function-ast-kind-node-mlc-tools-ml-1801568570) | `mlc/tools.ml:465` | 8 | 7 | 5 | 4 | 1 | 322.09 | 62.07 |
| [`mlc.tools.ast_leaf_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-leaf-new-function-ast-leaf-new-kind-value-pos-filename-mlc-tools-ml-1436561924) | `mlc/tools.ml:361` | 34 | 35 | 6 | 6 | 2 | 1277.59 | 44.03 |
| [`mlc.tools.ast_leaf_reset`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-leaf-reset-function-ast-leaf-reset-mlc-tools-ml-156576674) | `mlc/tools.ml:240` | 8 | 6 | 1 | 0 | 0 | 174.17 | 64.47 |
| [`mlc.tools.ast_leaf_stats`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-leaf-stats-function-ast-leaf-stats-mlc-tools-ml-1006204234) | `mlc/tools.ml:548` | 6 | 4 | 1 | 0 | 0 | 227.55 | 66.39 |
| [`mlc.tools.ast_left`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-left-function-ast-left-node-mlc-tools-ml-2028300670) | `mlc/tools.ml:521` | 5 | 5 | 5 | 4 | 1 | 298.06 | 66.76 |
| [`mlc.tools.ast_name`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-name-function-ast-name-node-mlc-tools-ml-1877619406) | `mlc/tools.ml:484` | 10 | 9 | 4 | 4 | 2 | 373.29 | 59.64 |
| [`mlc.tools.ast_op`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-op-function-ast-op-node-mlc-tools-ml-26669406) | `mlc/tools.ml:537` | 9 | 8 | 8 | 8 | 2 | 520.95 | 59.09 |
| [`mlc.tools.ast_pos`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-pos-function-ast-pos-node-mlc-tools-ml-1507811196) | `mlc/tools.ml:497` | 6 | 7 | 5 | 4 | 1 | 375.64 | 64.32 |
| [`mlc.tools.ast_right`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-right-function-ast-right-node-mlc-tools-ml-1380446152) | `mlc/tools.ml:529` | 5 | 5 | 6 | 5 | 1 | 343.48 | 66.19 |
| [`mlc.tools.ast_value`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-ast-value-function-ast-value-node-mlc-tools-ml-792916190) | `mlc/tools.ml:476` | 5 | 5 | 3 | 2 | 1 | 203.56 | 68.18 |
| [`mlc.tools.byte_pages_append`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-append-function-byte-pages-append-bp-src-mlc-tools-ml-1426180094) | `mlc/tools.ml:1850` | 24 | 24 | 6 | 6 | 2 | 943.86 | 48.25 |
| [`mlc.tools.byte_pages_append_string`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-append-string-function-byte-pages-append-string-bp-text-mlc-tools-ml-1531761367) | `mlc/tools.ml:1879` | 25 | 25 | 6 | 6 | 2 | 987 | 47.73 |
| [`mlc.tools.byte_pages_append_u16`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-append-u16-function-byte-pages-append-u16-bp-value-mlc-tools-ml-8321011) | `mlc/tools.ml:1909` | 20 | 17 | 3 | 2 | 1 | 732.55 | 51.16 |
| [`mlc.tools.byte_pages_append_u32`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-append-u32-function-byte-pages-append-u32-bp-value-mlc-tools-ml-903967159) | `mlc/tools.ml:1934` | 23 | 18 | 3 | 2 | 1 | 1004.67 | 48.87 |
| [`mlc.tools.byte_pages_append_u64`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-append-u64-function-byte-pages-append-u64-bp-value-mlc-tools-ml-753763469) | `mlc/tools.ml:1966` | 27 | 23 | 4 | 4 | 2 | 1294.61 | 46.45 |
| [`mlc.tools.byte_pages_get_byte`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-get-byte-function-byte-pages-get-byte-bp-idx-defaultv-mlc-tools-ml-327960060) | `mlc/tools.ml:2079` | 9 | 10 | 5 | 4 | 1 | 370 | 60.53 |
| [`mlc.tools.byte_pages_len`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-len-function-byte-pages-len-bp-mlc-tools-ml-1492352224) | `mlc/tools.ml:1808` | 5 | 5 | 4 | 3 | 1 | 179.31 | 68.43 |
| [`mlc.tools.byte_pages_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-new-function-byte-pages-new-mlc-tools-ml-454273826) | `mlc/tools.ml:1720` | 3 | 1 | 1 | 0 | 0 | 58.81 | 77.07 |
| [`mlc.tools.byte_pages_page`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-page-function-byte-pages-page-bp-page-index-mlc-tools-ml-1020656758) | `mlc/tools.ml:1828` | 5 | 5 | 5 | 4 | 1 | 254.19 | 67.24 |
| [`mlc.tools.byte_pages_page_count`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-page-count-function-byte-pages-page-count-bp-mlc-tools-ml-818479086) | `mlc/tools.ml:1816` | 8 | 9 | 4 | 3 | 1 | 261.34 | 62.84 |
| [`mlc.tools.byte_pages_page_used`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-page-used-function-byte-pages-page-used-bp-page-index-mlc-tools-ml-64526912) | `mlc/tools.ml:1837` | 9 | 11 | 7 | 6 | 1 | 382.74 | 60.16 |
| [`mlc.tools.byte_pages_set_byte`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-set-byte-function-byte-pages-set-byte-bp-idx-value-mlc-tools-ml-1066816434) | `mlc/tools.ml:2059` | 14 | 15 | 5 | 4 | 1 | 598.55 | 54.88 |
| [`mlc.tools.byte_pages_to_bytes`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-to-bytes-function-byte-pages-to-bytes-bp-mlc-tools-ml-1090167482) | `mlc/tools.ml:2031` | 22 | 21 | 7 | 8 | 2 | 738.75 | 49.69 |
| [`mlc.tools.byte_pages_write_at`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-byte-pages-write-at-function-byte-pages-write-at-bp-offset-src-mlc-tools-ml-949290513) | `mlc/tools.ml:1999` | 26 | 27 | 10 | 11 | 2 | 1127.96 | 46.42 |
| [`mlc.tools.enc_bool`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-enc-bool-function-enc-bool-b-mlc-tools-ml-1930511380) | `mlc/tools.ml:1085` | 6 | 3 | 2 | 1 | 1 | 133.44 | 67.88 |
| [`mlc.tools.enc_enum`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-enc-enum-function-enc-enum-enum-id-variant-id-mlc-tools-ml-1300503830) | `mlc/tools.ml:1101` | 4 | 2 | 1 | 0 | 0 | 155.59 | 71.38 |
| [`mlc.tools.enc_int`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-enc-int-function-enc-int-x-as-int-returns-int-mlc-tools-ml-202911073) | `mlc/tools.ml:1079` | 3 | 1 | 1 | 0 | 0 | 112.59 | 75.09 |
| [`mlc.tools.enc_void`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-enc-void-function-enc-void-returns-int-mlc-tools-ml-1182839604) | `mlc/tools.ml:1094` | 3 | 1 | 1 | 0 | 0 | 41.51 | 78.13 |
| [`mlc.tools.extern_library_label_token`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-extern-library-label-token-function-extern-library-label-token-library-mlc-tools-ml-919117945) | `mlc/tools.ml:26` | 11 | 9 | 3 | 2 | 1 | 361.21 | 58.97 |
| [`mlc.tools.fastmap_clear`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-clear-function-fastmap-clear-mapv-mlc-tools-ml-1478478050) | `mlc/tools.ml:831` | 16 | 12 | 7 | 9 | 3 | 539.11 | 53.66 |
| [`mlc.tools.fastmap_get`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-get-function-fastmap-get-mapv-key-defaultv-mlc-tools-ml-81050054) | `mlc/tools.ml:968` | 13 | 13 | 5 | 6 | 2 | 516.99 | 56.03 |
| [`mlc.tools.fastmap_has`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-has-function-fastmap-has-mapv-key-mlc-tools-ml-1099750807) | `mlc/tools.ml:985` | 13 | 13 | 5 | 6 | 2 | 477.02 | 56.27 |
| [`mlc.tools.fastmap_items`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-items-function-fastmap-items-mapv-mlc-tools-ml-1300381568) | `mlc/tools.ml:1009` | 10 | 7 | 4 | 4 | 2 | 408.6 | 59.36 |
| [`mlc.tools.fastmap_new`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-new-function-fastmap-new-initial-cap-mlc-tools-ml-1434987787) | `mlc/tools.ml:802` | 4 | 2 | 1 | 0 | 0 | 183.94 | 70.87 |
| [`mlc.tools.fastmap_release_refs`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-release-refs-function-fastmap-release-refs-mapv-mlc-tools-ml-849986326) | `mlc/tools.ml:852` | 31 | 23 | 10 | 18 | 4 | 1089.26 | 44.86 |
| [`mlc.tools.fastmap_set`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-set-function-fastmap-set-mapv-key-value-mlc-tools-ml-480505188) | `mlc/tools.ml:955` | 8 | 6 | 3 | 2 | 1 | 346.79 | 62.11 |
| [`mlc.tools.fastmap_size`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-size-function-fastmap-size-mapv-mlc-tools-ml-1083147314) | `mlc/tools.ml:1001` | 5 | 5 | 3 | 2 | 1 | 154.29 | 69.03 |
| [`mlc.tools.fastmap_track_refs`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-fastmap-track-refs-function-fastmap-track-refs-mapv-mlc-tools-ml-1619771010) | `mlc/tools.ml:812` | 13 | 10 | 6 | 11 | 4 | 510.53 | 55.93 |
| [`mlc.tools.try_enc_float_immediate`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-try-enc-float-immediate-function-try-enc-float-immediate-x-mlc-tools-ml-1655021100) | `mlc/tools.ml:1114` | 8 | 9 | 5 | 4 | 1 | 280.46 | 62.49 |
| [`mlc.tools.u16`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-u16-function-u16-x-mlc-tools-ml-1877433222) | `mlc/tools.ml:1040` | 7 | 5 | 1 | 0 | 0 | 187.3 | 65.52 |
| [`mlc.tools.u32`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-u32-function-u32-x-mlc-tools-ml-1177186146) | `mlc/tools.ml:1050` | 9 | 7 | 1 | 0 | 0 | 310.23 | 61.6 |
| [`mlc.tools.u64`](File-mlc-tools-ml-988451276.md#function-function-mlc-tools-u64-function-u64-x-mlc-tools-ml-1374782380) | `mlc/tools.ml:1062` | 13 | 11 | 1 | 0 | 0 | 585.15 | 56.19 |
| [`run`](File-mlc-win64-ml-1630996773.md#function-function-run-function-run-args-mlc-win64-ml-1658120285) | `mlc_win64.ml:23` | 3 | 1 | 1 | 0 | 0 | 46.51 | 77.78 |

## Code duplication

A clone group is an exact sequence of 6 normalized, contiguous code lines found more than once. Comments and formatting whitespace are ignored. Duplicated-line totals count overlapping windows only once.

Found 1326 clone group(s). At most 200 groups are shown.

<details>
<summary>Clone 1 — 2 occurrences</summary>

    mod = 0
    disp_bytes = bytes ( 0 )
    if disp == 0 and base_lo != 5 then
    mod = 0
    else
    if _fits_i8 ( disp ) then

- [`mlc/asm.ml:1011`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1082`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 2 — 2 occurrences</summary>

    disp_bytes = bytes ( 0 )
    if disp == 0 and base_lo != 5 then
    mod = 0
    else
    if _fits_i8 ( disp ) then
    mod = 1

- [`mlc/asm.ml:1012`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1083`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 3 — 2 occurrences</summary>

    if disp == 0 and base_lo != 5 then
    mod = 0
    else
    if _fits_i8 ( disp ) then
    mod = 1
    disp_bytes = _emit_bytes_u8 ( disp )

- [`mlc/asm.ml:1013`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1084`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 4 — 2 occurrences</summary>

    mod = 0
    else
    if _fits_i8 ( disp ) then
    mod = 1
    disp_bytes = _emit_bytes_u8 ( disp )
    else

- [`mlc/asm.ml:1014`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1085`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 5 — 2 occurrences</summary>

    else
    if _fits_i8 ( disp ) then
    mod = 1
    disp_bytes = _emit_bytes_u8 ( disp )
    else
    mod = 2

- [`mlc/asm.ml:1015`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1086`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 6 — 2 occurrences</summary>

    if _fits_i8 ( disp ) then
    mod = 1
    disp_bytes = _emit_bytes_u8 ( disp )
    else
    mod = 2
    disp_bytes = t . u32 ( disp )

- [`mlc/asm.ml:1016`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1087`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 7 — 2 occurrences</summary>

    mod = 1
    disp_bytes = _emit_bytes_u8 ( disp )
    else
    mod = 2
    disp_bytes = t . u32 ( disp )
    end if

- [`mlc/asm.ml:1017`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1088`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 8 — 2 occurrences</summary>

    disp_bytes = _emit_bytes_u8 ( disp )
    else
    mod = 2
    disp_bytes = t . u32 ( disp )
    end if
    end if

- [`mlc/asm.ml:1018`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1089`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 9 — 2 occurrences</summary>

    base_lo = base_id & 7
    mod = 0
    if disp != 0 or base_lo == 5 then
    mod = 2
    if _fits_i8 ( disp ) then mod = 1 end if
    end if

- [`mlc/asm.ml:1056`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:985`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 10 — 2 occurrences</summary>

    if typeof ( text ) != "string" then return false end if
    if typeof ( prefix ) != "string" then return false end if
    if len ( prefix ) <= 0 then return true end if
    if len ( text ) < len ( prefix ) then return false end if
    for i = 0 to len ( prefix ) - 1
    if text [ i ] != prefix [ i ] then return false end if

- [`mlc/asm.ml:132`](File-mlc-asm-ml-1368648960.md)
- [`mlc/codegen/codegen_core.ml:1913`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 11 — 2 occurrences</summary>

    if typeof ( prefix ) != "string" then return false end if
    if len ( prefix ) <= 0 then return true end if
    if len ( text ) < len ( prefix ) then return false end if
    for i = 0 to len ( prefix ) - 1
    if text [ i ] != prefix [ i ] then return false end if
    end for

- [`mlc/asm.ml:133`](File-mlc-asm-ml-1368648960.md)
- [`mlc/codegen/codegen_core.ml:1914`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 12 — 2 occurrences</summary>

    if len ( prefix ) <= 0 then return true end if
    if len ( text ) < len ( prefix ) then return false end if
    for i = 0 to len ( prefix ) - 1
    if text [ i ] != prefix [ i ] then return false end if
    end for
    return true

- [`mlc/asm.ml:134`](File-mlc-asm-ml-1368648960.md)
- [`mlc/codegen/codegen_core.ml:1915`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 13 — 2 occurrences</summary>

    if len ( text ) < len ( prefix ) then return false end if
    for i = 0 to len ( prefix ) - 1
    if text [ i ] != prefix [ i ] then return false end if
    end for
    return true
    end function

- [`mlc/asm.ml:135`](File-mlc-asm-ml-1368648960.md)
- [`mlc/codegen/codegen_core.ml:1916`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 14 — 2 occurrences</summary>

    target = - 1
    if typeof ( asm . label_pos_map ) == "struct" then
    target = t . fastmap_get ( asm . label_pos_map , label , - 1 )
    if typeof ( target ) != "int" then target = - 1 end if
    end if
    if target >= 0 then

- [`mlc/asm.ml:1438`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1521`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 15 — 2 occurrences</summary>

    if typeof ( asm . label_pos_map ) == "struct" then
    target = t . fastmap_get ( asm . label_pos_map , label , - 1 )
    if typeof ( target ) != "int" then target = - 1 end if
    end if
    if target >= 0 then
    disp8 = target - ( pos ( asm ) + 2 )

- [`mlc/asm.ml:1439`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1522`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 16 — 2 occurrences</summary>

    target = t . fastmap_get ( asm . label_pos_map , label , - 1 )
    if typeof ( target ) != "int" then target = - 1 end if
    end if
    if target >= 0 then
    disp8 = target - ( pos ( asm ) + 2 )
    if disp8 >= - 128 and disp8 <= 127 then

- [`mlc/asm.ml:1440`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:1523`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 17 — 6 occurrences</summary>

    if typeof ( arr ) != "array" or len ( arr ) <= 0 then return false end if
    for i = 0 to len ( arr ) - 1
    if arr [ i ] == value then return true end if
    end for
    return false
    end function

- [`mlc/asm.ml:145`](File-mlc-asm-ml-1368648960.md)
- [`mlc/codegen/codegen.ml:42`](File-mlc-codegen-codegen-ml-1154886880.md)
- [`mlc/codegen/codegen_core.ml:1926`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_expr.ml:1348`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_scope.ml:284`](File-mlc-codegen-codegen-scope-ml-1124416197.md)
- [`mlc/codegen/codegen_stmt.ml:6261`](File-mlc-codegen-codegen-stmt-ml-1158291323.md)

</details>

<details>
<summary>Clone 18 — 3 occurrences</summary>

    asm = _emit8 ( asm , 0x15 )
    p = pos ( asm )
    asm = _emit32 ( asm , 0 )
    asm = _patch_push ( asm , AsmPatch ( p , label , "rip32" ) )
    return asm
    end function

- [`mlc/asm.ml:1647`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3336`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3382`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 19 — 2 occurrences</summary>

    d = _rid_any ( dst )
    b = _rid_any ( base )
    if d < 0 or b < 0 then return asm end if
    rex_r = 0
    if d >= 8 then rex_r = 1 end if
    asm = _emit_rex ( asm , 1 , rex_r , 0 , ( b >> 3 ) & 1 , false )

- [`mlc/asm.ml:2565`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:2776`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 20 — 2 occurrences</summary>

    sreg = _rid_any ( src )
    b = _rid_any ( base )
    if sreg < 0 or b < 0 then return asm end if
    rex_r = 0
    if sreg >= 8 then rex_r = 1 end if
    asm = _emit8 ( asm , 0xF0 )

- [`mlc/asm.ml:2665`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:2686`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 21 — 2 occurrences</summary>

    d = _rid_any ( dst32 )
    s = _rid_any ( src32 )
    rex_r = 0
    if d >= 8 then rex_r = 1 end if
    rex_b = 0
    if s >= 8 then rex_b = 1 end if

- [`mlc/asm.ml:2950`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:2969`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 22 — 2 occurrences</summary>

    s = _rid_any ( src32 )
    rex_r = 0
    if d >= 8 then rex_r = 1 end if
    rex_b = 0
    if s >= 8 then rex_b = 1 end if
    asm = _emit_rex ( asm , 0 , rex_r , 0 , rex_b , false )

- [`mlc/asm.ml:2951`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:2970`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 23 — 2 occurrences</summary>

    rex_r = 0
    if d >= 8 then rex_r = 1 end if
    rex_b = 0
    if s >= 8 then rex_b = 1 end if
    asm = _emit_rex ( asm , 0 , rex_r , 0 , rex_b , false )
    asm = _emit8 ( asm , 0x0F )

- [`mlc/asm.ml:2952`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:2971`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 24 — 2 occurrences</summary>

    asm = r [ 0 ]
    asm . deferred_patches_chunks = r [ 1 ]
    asm . deferred_patches_tail = r [ 2 ]
    asm . patches_chunks = [ ]
    asm . patches_tail = [ ]
    asm . buf_valid = false

- [`mlc/asm.ml:298`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:316`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 25 — 2 occurrences</summary>

    asm . deferred_patches_chunks = r [ 1 ]
    asm . deferred_patches_tail = r [ 2 ]
    asm . patches_chunks = [ ]
    asm . patches_tail = [ ]
    asm . buf_valid = false
    return asm

- [`mlc/asm.ml:299`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:317`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 26 — 2 occurrences</summary>

    asm . deferred_patches_tail = r [ 2 ]
    asm . patches_chunks = [ ]
    asm . patches_tail = [ ]
    asm . buf_valid = false
    return asm
    end function

- [`mlc/asm.ml:300`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:318`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 27 — 2 occurrences</summary>

    asm = _emit8 ( asm , 0x8B )
    asm = _emit8 ( asm , 0x05 )
    p = pos ( asm )
    asm = _emit32 ( asm , 0 )
    asm = _patch_push ( asm , AsmPatch ( p , label , "rip32" ) )
    return asm

- [`mlc/asm.ml:3269`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3309`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 28 — 5 occurrences</summary>

    asm = _emit8 ( asm , 0x05 )
    p = pos ( asm )
    asm = _emit32 ( asm , 0 )
    asm = _patch_push ( asm , AsmPatch ( p , label , "rip32" ) )
    return asm
    end function

- [`mlc/asm.ml:3270`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3284`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3310`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3359`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3428`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 29 — 3 occurrences</summary>

    asm = _emit8 ( asm , 0x89 )
    asm = _emit8 ( asm , 0x05 )
    p = pos ( asm )
    asm = _emit32 ( asm , 0 )
    asm = _patch_push ( asm , AsmPatch ( p , label , "rip32" ) )
    return asm

- [`mlc/asm.ml:3283`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3358`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3427`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 30 — 3 occurrences</summary>

    d = _rid_any ( dst )
    b = _rid_any ( base )
    idx = _rid_any ( index_reg )
    if d < 0 or b < 0 or idx < 0 then return asm end if
    if ( idx & 7 ) == 4 then return error ( 1 , "SIB index cannot be rsp/r12" ) end if
    rex_r = 0

- [`mlc/asm.ml:3466`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3512`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3558`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 31 — 3 occurrences</summary>

    b = _rid_any ( base )
    idx = _rid_any ( index_reg )
    if d < 0 or b < 0 or idx < 0 then return asm end if
    if ( idx & 7 ) == 4 then return error ( 1 , "SIB index cannot be rsp/r12" ) end if
    rex_r = 0
    if d >= 8 then rex_r = 1 end if

- [`mlc/asm.ml:3467`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3513`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3559`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 32 — 2 occurrences</summary>

    sreg = _rid_any ( src )
    b = _rid_any ( base )
    idx = _rid_any ( index_reg )
    if sreg < 0 or b < 0 or idx < 0 then return asm end if
    if ( idx & 7 ) == 4 then return error ( 1 , "SIB index cannot be rsp/r12" ) end if
    rex_r = 0

- [`mlc/asm.ml:3489`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3535`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 33 — 2 occurrences</summary>

    b = _rid_any ( base )
    idx = _rid_any ( index_reg )
    if sreg < 0 or b < 0 or idx < 0 then return asm end if
    if ( idx & 7 ) == 4 then return error ( 1 , "SIB index cannot be rsp/r12" ) end if
    rex_r = 0
    if sreg >= 8 then rex_r = 1 end if

- [`mlc/asm.ml:3490`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:3536`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 34 — 2 occurrences</summary>

    asm = _emit_rex ( asm , 0 , ( d >> 3 ) & 1 , 0 , ( s >> 3 ) & 1 , false )
    asm = _emit8 ( asm , 0x0F )
    asm = _emit8 ( asm , 0x5A )
    asm = _emit_modrm ( asm , 3 , d & 7 , s & 7 )
    return asm
    end function

- [`mlc/asm.ml:4119`](File-mlc-asm-ml-1368648960.md)
- [`mlc/asm.ml:4135`](File-mlc-asm-ml-1368648960.md)

</details>

<details>
<summary>Clone 35 — 2 occurrences</summary>

    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "rdx" , 8 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r10" , 4 )
    state . asm = a . add_r64_r64 ( state . asm , "rcx" , "rax" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "r11" , 8 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r8d" , "r11" , 4 )
    state . asm = a . call ( state . asm , "fn_copy_bytes" )

- [`mlc/codegen/codegen_builtins_alloc.ml:1236`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1483`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 36 — 2 occurrences</summary>

    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp3" )
    state . asm = a . mov_rcx_imm32 ( state . asm , 48 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r64_r64 ( state . asm , "r11" , "rax" )

- [`mlc/codegen/codegen_builtins_alloc.ml:1262`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1285`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 37 — 2 occurrences</summary>

    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp3" )
    state . asm = a . mov_rcx_imm32 ( state . asm , 48 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r64_r64 ( state . asm , "r11" , "rax" )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRUCT , false )

- [`mlc/codegen/codegen_builtins_alloc.ml:1263`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1286`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 38 — 2 occurrences</summary>

    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp3" )
    state . asm = a . mov_rcx_imm32 ( state . asm , 48 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r64_r64 ( state . asm , "r11" , "rax" )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRUCT , false )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 4 , c . ERROR_STRUCT_ID , false )

- [`mlc/codegen/codegen_builtins_alloc.ml:1264`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1287`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 39 — 2 occurrences</summary>

    state . asm = a . mov_rcx_imm32 ( state . asm , 48 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r64_r64 ( state . asm , "r11" , "rax" )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRUCT , false )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 4 , c . ERROR_STRUCT_ID , false )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_int ( c . ERR_STRINGIFY_UNSUPPORTED ) )

- [`mlc/codegen/codegen_builtins_alloc.ml:1265`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1288`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 40 — 2 occurrences</summary>

    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r64_r64 ( state . asm , "r11" , "rax" )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRUCT , false )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 4 , c . ERROR_STRUCT_ID , false )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_int ( c . ERR_STRINGIFY_UNSUPPORTED ) )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 8 , "rax" )

- [`mlc/codegen/codegen_builtins_alloc.ml:1266`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1289`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 41 — 3 occurrences</summary>

    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 16 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_script" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 24 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_func" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 32 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_line" )

- [`mlc/codegen/codegen_builtins_alloc.ml:1273`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1296`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:43`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 42 — 9 occurrences</summary>

    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_script" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 24 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_func" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 32 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_line" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 40 , "rax" )

- [`mlc/codegen/codegen_builtins_alloc.ml:1274`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1297`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_expr.ml:11178`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:11694`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:11845`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:11892`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:11927`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:9767`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_runtime.ml:44`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 43 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 24 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_func" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 32 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_line" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 40 , "rax" )
    state . asm = a . mov_rax_r11 ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:1275`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1298`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 44 — 2 occurrences</summary>

    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_func" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 32 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_line" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 40 , "rax" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x38 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1276`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1299`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 45 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 32 , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "dbg_loc_line" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "r11" , 40 , "rax" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x38 )
    state . asm = a . ret ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:1277`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1300`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 46 — 3 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "rdx" )
    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . and_r64_imm ( state . asm , "r10" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_INT )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . sar_r64_imm8 ( state . asm , "rax" , 3 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1610`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1737`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2147`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 47 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . and_r64_imm ( state . asm , "r10" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_INT )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . sar_r64_imm8 ( state . asm , "rax" , 3 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1618`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1757`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 48 — 4 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . and_r64_imm ( state . asm , "r10" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_INT )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . sar_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1619`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1738`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1758`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2148`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 49 — 5 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "rcx" )
    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . and_r64_imm ( state . asm , "r10" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "rax" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1724`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2130`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2564`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2653`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2760`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 50 — 5 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . and_r64_imm ( state . asm , "r10" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "r11d" , c . OBJ_STRING )

- [`mlc/codegen/codegen_builtins_alloc.ml:1725`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2131`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2565`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2654`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2761`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 51 — 5 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "r10" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "r11d" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )

- [`mlc/codegen/codegen_builtins_alloc.ml:1726`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2132`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2566`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2655`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2762`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 52 — 2 occurrences</summary>

    state . asm = a . mark ( state . asm , l_done )
    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x48 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1819`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2237`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 53 — 2 occurrences</summary>

    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x48 )
    state . asm = a . ret ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:1820`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2238`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 54 — 7 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r11" , "rcx" )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r11" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r11" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1851`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1942`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2261`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2337`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2414`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1910`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:2001`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 55 — 5 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r11" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r11" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )

- [`mlc/codegen/codegen_builtins_alloc.ml:1852`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1943`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2262`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2338`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2415`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 56 — 5 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r11" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )

- [`mlc/codegen/codegen_builtins_alloc.ml:1853`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1944`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2263`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2339`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2416`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 57 — 5 occurrences</summary>

    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r11" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "r11" , 4 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1854`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1945`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2264`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2340`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2417`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 58 — 4 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rdx" )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r10" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r10" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:1861`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1952`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1920`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:2011`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 59 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r10" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r10" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )

- [`mlc/codegen/codegen_builtins_alloc.ml:1862`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1953`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 60 — 2 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r10" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )

- [`mlc/codegen/codegen_builtins_alloc.ml:1863`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:1954`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 61 — 5 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r8" , "rcx" )
    state . asm = a . mov_r64_r64 ( state . asm , "r9" , "rdx" )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )

- [`mlc/codegen/codegen_builtins_alloc.ml:2010`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2067`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2865`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1791`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1847`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 62 — 5 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r9" , "rdx" )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r9" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2011`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2068`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2866`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1792`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1848`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 63 — 5 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r9" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2012`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2069`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2867`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1793`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1849`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 64 — 5 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r9" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )

- [`mlc/codegen/codegen_builtins_alloc.ml:2013`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2070`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2868`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1794`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1850`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 65 — 5 occurrences</summary>

    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r9" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )

- [`mlc/codegen/codegen_builtins_alloc.ml:2014`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2071`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2869`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1795`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1851`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 66 — 5 occurrences</summary>

    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r9" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r8" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2015`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2072`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2870`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1796`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1852`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 67 — 3 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r9" )
    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r8" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )

- [`mlc/codegen/codegen_builtins_alloc.ml:2016`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2073`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2871`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 68 — 4 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "rax" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r8" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_false )

- [`mlc/codegen/codegen_builtins_alloc.ml:2017`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2074`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2516`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2872`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 69 — 3 occurrences</summary>

    state . asm = a . cmp_r64_imm ( state . asm , "rax" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r8" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r9" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2018`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2075`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2873`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 70 — 3 occurrences</summary>

    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r8" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r9" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )

- [`mlc/codegen/codegen_builtins_alloc.ml:2019`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2076`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2874`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 71 — 3 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r8" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r9" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_false )

- [`mlc/codegen/codegen_builtins_alloc.ml:2020`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2077`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2875`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 72 — 4 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "r10d" , "r8" , 4 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "r9" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r11d" , "r11d" )
    state . asm = a . jcc ( state . asm , "e" , l_true )
    state . asm = a . cmp_r32_r32 ( state . asm , "r11d" , "r10d" )
    state . asm = a . jcc ( state . asm , "g" , l_false )

- [`mlc/codegen/codegen_builtins_alloc.ml:2030`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2087`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1810`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:1866`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 73 — 3 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "r9" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r11d" , "r11d" )
    state . asm = a . jcc ( state . asm , "e" , l_true )
    state . asm = a . cmp_r32_r32 ( state . asm , "r11d" , "r10d" )
    state . asm = a . jcc ( state . asm , "g" , l_false )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r8" , 8 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2031`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2088`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_runtime.ml:1811`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 74 — 3 occurrences</summary>

    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r11" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "r11" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r9d" , "r9d" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2265`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2341`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2418`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 75 — 3 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "r11" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "r11" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r9d" , "r9d" )
    state . asm = a . jcc ( state . asm , "e" , l_done + "_empty" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2266`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2342`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2419`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 76 — 2 occurrences</summary>

    state . asm = a . cmp_r32_imm ( state . asm , "eax" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "r11" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r9d" , "r9d" )
    state . asm = a . jcc ( state . asm , "e" , l_done + "_empty" )
    state . asm = a . xor_r32_r32 ( state . asm , "r8d" , "r8d" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2267`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2420`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 77 — 2 occurrences</summary>

    state . asm = a . cmp_r32_imm ( state . asm , "r9d" , 0 )
    state . asm = a . jcc ( state . asm , "ne" , l_nonempty )
    state . asm = a . lea_rax_rip ( state . asm , "obj_empty_string" )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x28 )
    state . asm = a . ret ( state . asm )
    state . asm = a . mark ( state . asm , l_nonempty )

- [`mlc/codegen/codegen_builtins_alloc.ml:249`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:320`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 78 — 3 occurrences</summary>

    state . asm = a . cmp_r64_imm ( state . asm , "r10" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "r11d" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "rax" , 4 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2567`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2656`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2763`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 79 — 3 occurrences</summary>

    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "r11d" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "rax" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r9d" , "r9d" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2568`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2657`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2764`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 80 — 3 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "r11d" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "r11d" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "ne" , l_fail )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r9d" , "rax" , 4 )
    state . asm = a . test_r32_r32 ( state . asm , "r9d" , "r9d" )
    state . asm = a . jcc ( state . asm , "e" , l_done + "_empty" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2569`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2658`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2765`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 81 — 3 occurrences</summary>

    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x20 , "rax" )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "rsp" , 0x28 , "r9d" )
    state . asm = a . mov_r32_r32 ( state . asm , "ecx" , "r9d" )
    state . asm = a . add_r32_imm ( state . asm , "ecx" , 9 )
    state . asm = a . call ( state . asm , "fn_alloc" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2578`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2680`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2787`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 82 — 3 occurrences</summary>

    state . asm = a . mark ( state . asm , l_loop + "_done" )
    state . asm = a . mov_r64_membase_disp ( state . asm , "r11" , "rsp" , 0x30 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r10d" , "rsp" , 0x28 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rax" , "r11" , 8 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "r10" )
    state . asm = a . mov_membase_disp_imm8 ( state . asm , "rax" , 0 , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2608`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2715`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2822`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 83 — 3 occurrences</summary>

    state . asm = a . mov_r64_membase_disp ( state . asm , "r11" , "rsp" , 0x30 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r10d" , "rsp" , 0x28 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rax" , "r11" , 8 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "r10" )
    state . asm = a . mov_membase_disp_imm8 ( state . asm , "rax" , 0 , 0 )
    state . asm = a . mov_rax_r11 ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:2609`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2716`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2823`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 84 — 3 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "r10d" , "rsp" , 0x28 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rax" , "r11" , 8 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "r10" )
    state . asm = a . mov_membase_disp_imm8 ( state . asm , "rax" , 0 , 0 )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . jmp ( state . asm , l_done )

- [`mlc/codegen/codegen_builtins_alloc.ml:2610`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2717`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2824`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 85 — 3 occurrences</summary>

    state . asm = a . mark ( state . asm , l_done )
    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x38 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2628`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2735`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2842`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 86 — 3 occurrences</summary>

    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x38 )
    state . asm = a . ret ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:2629`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2736`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2843`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 87 — 3 occurrences</summary>

    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x38 )
    state . asm = a . ret ( state . asm )
    return state

- [`mlc/codegen/codegen_builtins_alloc.ml:2630`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2737`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2844`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 88 — 3 occurrences</summary>

    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_rax_r11 ( state . asm )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x38 )
    state . asm = a . ret ( state . asm )
    return state
    end function

- [`mlc/codegen/codegen_builtins_alloc.ml:2631`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2738`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2845`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 89 — 2 occurrences</summary>

    state . asm = a . xor_r32_r32 ( state . asm , "r8d" , "r8d" )
    state . asm = a . mark ( state . asm , l_scan )
    state . asm = a . cmp_r32_r32 ( state . asm , "r8d" , "r9d" )
    state . asm = a . jcc ( state . asm , "ge" , l_done + "_same" )
    state . asm = a . lea_r64_mem_bis ( state . asm , "r10" , "rax" , "r8" , 1 , 8 )
    state . asm = a . movzx_r32_membase_disp ( state . asm , "edx" , "r10" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2665`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2772`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 90 — 2 occurrences</summary>

    state . asm = a . mark ( state . asm , l_has_change )
    state . asm = a . mov_rip_qword_rax ( state . asm , "gc_tmp2" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x20 , "rax" )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "rsp" , 0x28 , "r9d" )
    state . asm = a . mov_r32_r32 ( state . asm , "ecx" , "r9d" )
    state . asm = a . add_r32_imm ( state . asm , "ecx" , 9 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2679`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2786`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 91 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x20 , "rax" )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "rsp" , 0x28 , "r9d" )
    state . asm = a . mov_r32_r32 ( state . asm , "ecx" , "r9d" )
    state . asm = a . add_r32_imm ( state . asm , "ecx" , 9 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r11_rax ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:2681`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2788`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 92 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r32 ( state . asm , "rsp" , 0x28 , "r9d" )
    state . asm = a . mov_r32_r32 ( state . asm , "ecx" , "r9d" )
    state . asm = a . add_r32_imm ( state . asm , "ecx" , 9 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRING , false )

- [`mlc/codegen/codegen_builtins_alloc.ml:2682`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2789`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 93 — 2 occurrences</summary>

    state . asm = a . mov_r32_r32 ( state . asm , "ecx" , "r9d" )
    state . asm = a . add_r32_imm ( state . asm , "ecx" , 9 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRING , false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rsp" , 0x28 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2683`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2790`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 94 — 2 occurrences</summary>

    state . asm = a . add_r32_imm ( state . asm , "ecx" , 9 )
    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRING , false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rsp" , 0x28 )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "r11" , 4 , "edx" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2684`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2791`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 95 — 2 occurrences</summary>

    state . asm = a . call ( state . asm , "fn_alloc" )
    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRING , false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rsp" , 0x28 )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "r11" , 4 , "edx" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x30 , "r11" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2685`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2792`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 96 — 2 occurrences</summary>

    state . asm = a . mov_r11_rax ( state . asm )
    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRING , false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rsp" , 0x28 )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "r11" , 4 , "edx" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x30 , "r11" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r11" , 8 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2686`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2793`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 97 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_imm32 ( state . asm , "r11" , 0 , c . OBJ_STRING , false )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rsp" , 0x28 )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "r11" , 4 , "edx" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x30 , "r11" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r11" , 8 )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rdx" , "rsp" , 0x20 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2687`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2794`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 98 — 2 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rsp" , 0x28 )
    state . asm = a . mov_membase_disp_r32 ( state . asm , "r11" , 4 , "edx" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x30 , "r11" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r11" , 8 )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rdx" , "rsp" , 0x20 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2688`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2795`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 99 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r32 ( state . asm , "r11" , 4 , "edx" )
    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x30 , "r11" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r11" , 8 )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rdx" , "rsp" , 0x20 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r8d" , "rsp" , 0x28 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2689`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2796`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 100 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r64 ( state . asm , "rsp" , 0x30 , "r11" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r11" , 8 )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rdx" , "rsp" , 0x20 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r8d" , "rsp" , 0x28 )
    state . asm = a . call ( state . asm , "fn_copy_bytes" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2690`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2797`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 101 — 2 occurrences</summary>

    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r11" , 8 )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rdx" , "rsp" , 0x20 )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r8d" , "rsp" , 0x28 )
    state . asm = a . call ( state . asm , "fn_copy_bytes" )
    state . asm = a . xor_r32_r32 ( state . asm , "r8d" , "r8d" )

- [`mlc/codegen/codegen_builtins_alloc.ml:2691`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2798`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 102 — 2 occurrences</summary>

    state . asm = a . mark ( state . asm , l_loop )
    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "rsp" , 0x28 )
    state . asm = a . cmp_r32_r32 ( state . asm , "r8d" , "eax" )
    state . asm = a . jcc ( state . asm , "ge" , l_loop + "_done" )
    state . asm = a . mov_r64_membase_disp ( state . asm , "r11" , "rsp" , 0x30 )
    state . asm = a . lea_r64_mem_bis ( state . asm , "r10" , "r11" , "r8" , 1 , 8 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2698`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2805`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 103 — 2 occurrences</summary>

    state . asm = a . mov_r32_membase_disp ( state . asm , "eax" , "rsp" , 0x28 )
    state . asm = a . cmp_r32_r32 ( state . asm , "r8d" , "eax" )
    state . asm = a . jcc ( state . asm , "ge" , l_loop + "_done" )
    state . asm = a . mov_r64_membase_disp ( state . asm , "r11" , "rsp" , 0x30 )
    state . asm = a . lea_r64_mem_bis ( state . asm , "r10" , "r11" , "r8" , 1 , 8 )
    state . asm = a . movzx_r32_membase_disp ( state . asm , "edx" , "r10" , 0 )

- [`mlc/codegen/codegen_builtins_alloc.ml:2699`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:2806`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 104 — 2 occurrences</summary>

    state . asm = a . mark ( state . asm , l_fail )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . add_rsp_imm8 ( state . asm , 0x28 )
    state . asm = a . ret ( state . asm )
    return state
    end function

- [`mlc/codegen/codegen_builtins_alloc.ml:284`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:356`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 105 — 2 occurrences</summary>

    state . asm = a . mov_membase_disp_r32 ( state . asm , "rsp" , 0x30 , "r10d" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r14" , 8 )
    state . asm = a . add_r64_r64 ( state . asm , "rcx" , "r13" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )
    state . asm = a . mov_r32_r32 ( state . asm , "r8d" , "r10d" )
    state . asm = a . call ( state . asm , "fn_copy_bytes" )

- [`mlc/codegen/codegen_builtins_alloc.ml:3035`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:3050`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 106 — 2 occurrences</summary>

    state . asm = a . lea_r64_membase_disp ( state . asm , "rcx" , "r14" , 8 )
    state . asm = a . add_r64_r64 ( state . asm , "rcx" , "r13" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )
    state . asm = a . mov_r32_r32 ( state . asm , "r8d" , "r10d" )
    state . asm = a . call ( state . asm , "fn_copy_bytes" )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r10d" , "rsp" , 0x30 )

- [`mlc/codegen/codegen_builtins_alloc.ml:3036`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:3051`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 107 — 2 occurrences</summary>

    state . asm = a . add_r64_r64 ( state . asm , "rcx" , "r13" )
    state . asm = a . lea_r64_membase_disp ( state . asm , "rdx" , "rdx" , 8 )
    state . asm = a . mov_r32_r32 ( state . asm , "r8d" , "r10d" )
    state . asm = a . call ( state . asm , "fn_copy_bytes" )
    state . asm = a . mov_r32_membase_disp ( state . asm , "r10d" , "rsp" , 0x30 )
    state . asm = a . add_r64_r64 ( state . asm , "r13" , "r10" )

- [`mlc/codegen/codegen_builtins_alloc.ml:3037`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:3052`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 108 — 2 occurrences</summary>

    state . asm = a . push_reg ( state . asm , "rsi" )
    state . asm = a . push_reg ( state . asm , "rdi" )
    state . asm = a . push_reg ( state . asm , "r12" )
    state . asm = a . push_reg ( state . asm , "r13" )
    state . asm = a . push_reg ( state . asm , "r14" )
    state . asm = a . push_reg ( state . asm , "r15" )

- [`mlc/codegen/codegen_builtins_alloc.ml:584`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_expr.ml:1200`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 109 — 2 occurrences</summary>

    state . asm = a . add_rsp_imm8 ( state . asm , 0x58 )
    state . asm = a . pop_reg ( state . asm , "r15" )
    state . asm = a . pop_reg ( state . asm , "r14" )
    state . asm = a . pop_reg ( state . asm , "r13" )
    state . asm = a . pop_reg ( state . asm , "r12" )
    state . asm = a . pop_reg ( state . asm , "rdi" )

- [`mlc/codegen/codegen_builtins_alloc.ml:814`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:825`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 110 — 3 occurrences</summary>

    state . asm = a . pop_reg ( state . asm , "r15" )
    state . asm = a . pop_reg ( state . asm , "r14" )
    state . asm = a . pop_reg ( state . asm , "r13" )
    state . asm = a . pop_reg ( state . asm , "r12" )
    state . asm = a . pop_reg ( state . asm , "rdi" )
    state . asm = a . pop_reg ( state . asm , "rsi" )

- [`mlc/codegen/codegen_builtins_alloc.ml:815`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:826`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_expr.ml:1264`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 111 — 2 occurrences</summary>

    state . asm = a . pop_reg ( state . asm , "r14" )
    state . asm = a . pop_reg ( state . asm , "r13" )
    state . asm = a . pop_reg ( state . asm , "r12" )
    state . asm = a . pop_reg ( state . asm , "rdi" )
    state . asm = a . pop_reg ( state . asm , "rsi" )
    state . asm = a . ret ( state . asm )

- [`mlc/codegen/codegen_builtins_alloc.ml:816`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:827`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 112 — 2 occurrences</summary>

    end if
    end if
    if eqn == "" or eid < 0 then continue end if
    vals = _enum_variants_of ( state , eqn )
    if typeof ( vals ) != "array" or len ( vals ) <= 0 then continue end if
    for vid = 0 to len ( vals ) - 1

- [`mlc/codegen/codegen_builtins_alloc.ml:83`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)
- [`mlc/codegen/codegen_builtins_alloc.ml:959`](File-mlc-codegen-codegen-builtins-alloc-ml-1763349803.md)

</details>

<details>
<summary>Clone 113 — 2 occurrences</summary>

    state . asm = a . mov_rax_rip_qword ( state . asm , "gc_reuse_min" )
    state . asm = a . sub_r64_r64 ( state . asm , "rax" , "rbp" )
    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . mov_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "gc_concurrent_frontier" )
    state . asm = a . sub_r64_r64 ( state . asm , "rax" , "rbp" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1039`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:700`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 114 — 2 occurrences</summary>

    state . asm = a . sub_r64_r64 ( state . asm , "rax" , "rbp" )
    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . mov_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "gc_concurrent_frontier" )
    state . asm = a . sub_r64_r64 ( state . asm , "rax" , "rbp" )
    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 3 )

- [`mlc/codegen/codegen_concurrent_gc.ml:1040`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:701`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 115 — 2 occurrences</summary>

    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . mov_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . mov_rax_rip_qword ( state . asm , "gc_concurrent_frontier" )
    state . asm = a . sub_r64_r64 ( state . asm , "rax" , "rbp" )
    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . mov_r64_r64 ( state . asm , "r13" , "rax" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1041`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:702`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 116 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r8" , "r14" )
    state . asm = a . shr_r64_imm8 ( state . asm , "r8" , 6 )
    state . asm = a . mov_r64_mem_bis ( state . asm , "rax" , "r12" , "r8" , 8 , 0 )
    state . asm = a . mov_r64_r64 ( state . asm , "rcx" , "r14" )
    state . asm = a . mov_r64_imm64 ( state . asm , "rdx" , - 1 )
    state . asm = a . shl_r64_cl ( state . asm , "rdx" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1050`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:712`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 117 — 2 occurrences</summary>

    state . asm = a . shr_r64_imm8 ( state . asm , "r8" , 6 )
    state . asm = a . mov_r64_mem_bis ( state . asm , "rax" , "r12" , "r8" , 8 , 0 )
    state . asm = a . mov_r64_r64 ( state . asm , "rcx" , "r14" )
    state . asm = a . mov_r64_imm64 ( state . asm , "rdx" , - 1 )
    state . asm = a . shl_r64_cl ( state . asm , "rdx" )
    state . asm = a . and_r64_r64 ( state . asm , "rax" , "rdx" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1051`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:713`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 118 — 2 occurrences</summary>

    state . asm = a . mov_r64_mem_bis ( state . asm , "rax" , "r12" , "r8" , 8 , 0 )
    state . asm = a . mov_r64_r64 ( state . asm , "rcx" , "r14" )
    state . asm = a . mov_r64_imm64 ( state . asm , "rdx" , - 1 )
    state . asm = a . shl_r64_cl ( state . asm , "rdx" )
    state . asm = a . and_r64_r64 ( state . asm , "rax" , "rdx" )
    state . asm = a . test_r64_r64 ( state . asm , "rax" , "rax" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1052`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:714`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 119 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r8" , "r14" )
    state . asm = a . shr_r64_imm8 ( state . asm , "r8" , 6 )
    state . asm = a . mov_r64_mem_bis ( state . asm , "rax" , "r12" , "r8" , 8 , 0 )
    for i = 1 to 15
    state . asm = a . mov_r64_mem_bis ( state . asm , "rdx" , "r12" , "r8" , 8 , i * 8 )
    state . asm = a . or_r64_r64 ( state . asm , "rax" , "rdx" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1068`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:728`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 120 — 2 occurrences</summary>

    state . asm = a . shr_r64_imm8 ( state . asm , "r8" , 6 )
    state . asm = a . mov_r64_mem_bis ( state . asm , "rax" , "r12" , "r8" , 8 , 0 )
    for i = 1 to 15
    state . asm = a . mov_r64_mem_bis ( state . asm , "rdx" , "r12" , "r8" , 8 , i * 8 )
    state . asm = a . or_r64_r64 ( state . asm , "rax" , "rdx" )
    end for

- [`mlc/codegen/codegen_concurrent_gc.ml:1069`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:729`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 121 — 2 occurrences</summary>

    state . asm = a . mov_r64_mem_bis ( state . asm , "rax" , "r12" , "r8" , 8 , 0 )
    for i = 1 to 15
    state . asm = a . mov_r64_mem_bis ( state . asm , "rdx" , "r12" , "r8" , 8 , i * 8 )
    state . asm = a . or_r64_r64 ( state . asm , "rax" , "rdx" )
    end for
    state . asm = a . test_r64_r64 ( state . asm , "rax" , "rax" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1070`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:730`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 122 — 2 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "r14" , - 64 )
    state . asm = a . bsf_r64_r64 ( state . asm , "rax" , "rax" )
    state . asm = a . add_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . shl_r64_imm8 ( state . asm , "r14" , 3 )
    state . asm = a . add_r64_r64 ( state . asm , "r14" , "rbp" )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r14" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1080`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:740`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 123 — 3 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . mov_r64_r64 ( state . asm , "rdx" , "rax" )
    state . asm = a . xor_r32_r32 ( state . asm , "ecx" , "ecx" )
    state . asm = a . mov_r8d_imm32 ( state . asm , 0x3000 )
    state . asm = a . mov_r9d_imm32 ( state . asm , 4 )
    state . asm = a . mov_rax_rip_qword ( state . asm , "iat_VirtualAlloc" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1111`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:817`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:854`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 124 — 3 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rdx" , "rax" )
    state . asm = a . xor_r32_r32 ( state . asm , "ecx" , "ecx" )
    state . asm = a . mov_r8d_imm32 ( state . asm , 0x3000 )
    state . asm = a . mov_r9d_imm32 ( state . asm , 4 )
    state . asm = a . mov_rax_rip_qword ( state . asm , "iat_VirtualAlloc" )
    state . asm = a . call_rax ( state . asm )

- [`mlc/codegen/codegen_concurrent_gc.ml:1112`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:818`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:855`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 125 — 3 occurrences</summary>

    state . asm = a . xor_r32_r32 ( state . asm , "ecx" , "ecx" )
    state . asm = a . mov_r8d_imm32 ( state . asm , 0x3000 )
    state . asm = a . mov_r9d_imm32 ( state . asm , 4 )
    state . asm = a . mov_rax_rip_qword ( state . asm , "iat_VirtualAlloc" )
    state . asm = a . call_rax ( state . asm )
    state . asm = a . test_r64_r64 ( state . asm , "rax" , "rax" )

- [`mlc/codegen/codegen_concurrent_gc.ml:1113`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:819`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:856`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 126 — 2 occurrences</summary>

    for each reg in [ "rax" , "rcx" , "rdx" , "r8" , "r10" , "r11" ]
    state . asm = a . push_reg ( state . asm , reg )
    end for
    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rax" , "r10" , 0 )
    state . asm = a . and_r64_imm ( state . asm , "rax" , - 8 )

- [`mlc/codegen/codegen_concurrent_gc.ml:184`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:609`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 127 — 2 occurrences</summary>

    state . asm = a . push_reg ( state . asm , reg )
    end for
    state . asm = a . mov_r64_r64 ( state . asm , "r10" , "rax" )
    state . asm = a . mov_r64_membase_disp ( state . asm , "rax" , "r10" , 0 )
    state . asm = a . and_r64_imm ( state . asm , "rax" , - 8 )
    state . asm = a . bsr_r64_r64 ( state . asm , "rdx" , "rax" )

- [`mlc/codegen/codegen_concurrent_gc.ml:185`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:610`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 128 — 2 occurrences</summary>

    for each reg in [ "r11" , "r10" , "r8" , "rdx" , "rcx" , "rax" ]
    state . asm = a . pop_reg ( state . asm , reg )
    end for
    state . asm = a . ret ( state . asm )
    return state
    end function

- [`mlc/codegen/codegen_concurrent_gc.ml:206`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:630`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 129 — 2 occurrences</summary>

    state . asm = a . mov_rdx_rip_qword ( state . asm , "heap_base" )
    state . asm = a . sub_r64_r64 ( state . asm , "rax" , "rdx" )
    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . mov_r64_r64 ( state . asm , "rcx" , "rax" )
    state . asm = a . shr_r64_imm8 ( state . asm , "rax" , 6 )
    state . asm = a . mov_r64_r64 ( state . asm , "r8" , "rax" )

- [`mlc/codegen/codegen_concurrent_gc.ml:537`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:574`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 130 — 2 occurrences</summary>

    state . asm = a . bsf_r64_r64 ( state . asm , "rax" , "rax" )
    state . asm = a . shl_r64_imm8 ( state . asm , "r8" , 6 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "rdx" )
    state . asm = a . ret ( state . asm )

- [`mlc/codegen/codegen_concurrent_gc.ml:560`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:595`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 131 — 2 occurrences</summary>

    state . asm = a . shl_r64_imm8 ( state . asm , "r8" , 6 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "rdx" )
    state . asm = a . ret ( state . asm )
    return state

- [`mlc/codegen/codegen_concurrent_gc.ml:561`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:596`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 132 — 2 occurrences</summary>

    state . asm = a . add_r64_r64 ( state . asm , "rax" , "r8" )
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "rdx" )
    state . asm = a . ret ( state . asm )
    return state
    end function

- [`mlc/codegen/codegen_concurrent_gc.ml:562`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:597`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 133 — 2 occurrences</summary>

    state . asm = a . add_r64_imm ( state . asm , "rax" , 4095 )
    state . asm = a . and_r64_imm ( state . asm , "rax" , - 4096 )
    state . asm = a . mov_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . mov_r64_r64 ( state . asm , "rdx" , "rax" )
    state . asm = a . xor_r32_r32 ( state . asm , "ecx" , "ecx" )
    state . asm = a . mov_r8d_imm32 ( state . asm , 0x3000 )

- [`mlc/codegen/codegen_concurrent_gc.ml:815`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:852`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 134 — 2 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "rax" , - 4096 )
    state . asm = a . mov_r64_r64 ( state . asm , "r14" , "rax" )
    state . asm = a . mov_r64_r64 ( state . asm , "rdx" , "rax" )
    state . asm = a . xor_r32_r32 ( state . asm , "ecx" , "ecx" )
    state . asm = a . mov_r8d_imm32 ( state . asm , 0x3000 )
    state . asm = a . mov_r9d_imm32 ( state . asm , 4 )

- [`mlc/codegen/codegen_concurrent_gc.ml:816`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)
- [`mlc/codegen/codegen_concurrent_gc.ml:853`](File-mlc-codegen-codegen-concurrent-gc-ml-1336222633.md)

</details>

<details>
<summary>Clone 135 — 2 occurrences</summary>

    top = state . expr_temp_top
    if typeof ( top ) != "int" then top = 0 end if
    if top <= 0 then
    state . expr_temp_top = 0
    state = _sync_expr_temp_root_count ( state )
    return state

- [`mlc/codegen/codegen_core.ml:1241`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1267`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 136 — 2 occurrences</summary>

    if typeof ( top ) != "int" then top = 0 end if
    if top <= 0 then
    state . expr_temp_top = 0
    state = _sync_expr_temp_root_count ( state )
    return state
    end if

- [`mlc/codegen/codegen_core.ml:1242`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1268`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 137 — 2 occurrences</summary>

    if top <= 0 then
    state . expr_temp_top = 0
    state = _sync_expr_temp_root_count ( state )
    return state
    end if
    if sz > top then sz = top end if

- [`mlc/codegen/codegen_core.ml:1243`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1269`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 138 — 2 occurrences</summary>

    state . asm = a . lea_r9_rip ( state . asm , "bytesWritten" )
    state . asm = a . mov_qword_ptr_rsp20_rax_zero ( state . asm )
    state . asm = a . mov_rax_rip_qword ( state . asm , "iat_WriteFile" )
    state . asm = a . call_rax ( state . asm )
    return state
    end function

- [`mlc/codegen/codegen_core.ml:1633`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1652`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 139 — 4 occurrences</summary>

    state . asm = a . cvtsd2ss_xmm_xmm ( state . asm , "xmm2" , "xmm0" )
    state . asm = a . cvtss2sd_xmm_xmm ( state . asm , "xmm3" , "xmm2" )
    state . asm = a . ucomisd_xmm_xmm ( state . asm , "xmm0" , "xmm3" )
    state . asm = a . jcc ( state . asm , "ne" , l_box )
    state . asm = a . jcc ( state . asm , "p" , l_box )
    state . asm = a . movd_r32_xmm ( state . asm , "eax" , "xmm2" )

- [`mlc/codegen/codegen_core.ml:1691`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1741`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_runtime.ml:178`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)
- [`mlc/codegen/codegen_runtime.ml:203`](File-mlc-codegen-codegen-runtime-ml-1845689217.md)

</details>

<details>
<summary>Clone 140 — 2 occurrences</summary>

    state . asm = a . cvtss2sd_xmm_xmm ( state . asm , "xmm3" , "xmm2" )
    state . asm = a . ucomisd_xmm_xmm ( state . asm , "xmm0" , "xmm3" )
    state . asm = a . jcc ( state . asm , "ne" , l_box )
    state . asm = a . jcc ( state . asm , "p" , l_box )
    state . asm = a . movd_r32_xmm ( state . asm , "eax" , "xmm2" )
    state . asm = a . shl_r64_imm8 ( state . asm , "rax" , 3 )

- [`mlc/codegen/codegen_core.ml:1692`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1742`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 141 — 2 occurrences</summary>

    state . asm = a . ucomisd_xmm_xmm ( state . asm , "xmm0" , "xmm3" )
    state . asm = a . jcc ( state . asm , "ne" , l_box )
    state . asm = a . jcc ( state . asm , "p" , l_box )
    state . asm = a . movd_r32_xmm ( state . asm , "eax" , "xmm2" )
    state . asm = a . shl_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_FLOAT )

- [`mlc/codegen/codegen_core.ml:1693`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1743`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 142 — 2 occurrences</summary>

    state . asm = a . jcc ( state . asm , "ne" , l_box )
    state . asm = a . jcc ( state . asm , "p" , l_box )
    state . asm = a . movd_r32_xmm ( state . asm , "eax" , "xmm2" )
    state . asm = a . shl_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_FLOAT )
    state . asm = a . jmp ( state . asm , l_end )

- [`mlc/codegen/codegen_core.ml:1694`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1744`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 143 — 2 occurrences</summary>

    state . asm = a . jcc ( state . asm , "p" , l_box )
    state . asm = a . movd_r32_xmm ( state . asm , "eax" , "xmm2" )
    state . asm = a . shl_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_FLOAT )
    state . asm = a . jmp ( state . asm , l_end )
    state . asm = a . mark ( state . asm , l_box )

- [`mlc/codegen/codegen_core.ml:1695`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1745`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 144 — 2 occurrences</summary>

    state . asm = a . movd_r32_xmm ( state . asm , "eax" , "xmm2" )
    state . asm = a . shl_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_FLOAT )
    state . asm = a . jmp ( state . asm , l_end )
    state . asm = a . mark ( state . asm , l_box )
    state . asm = a . call ( state . asm , "fn_box_float" )

- [`mlc/codegen/codegen_core.ml:1696`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1746`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 145 — 2 occurrences</summary>

    state . asm = a . shl_r64_imm8 ( state . asm , "rax" , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_FLOAT )
    state . asm = a . jmp ( state . asm , l_end )
    state . asm = a . mark ( state . asm , l_box )
    state . asm = a . call ( state . asm , "fn_box_float" )
    state . asm = a . mark ( state . asm , l_end )

- [`mlc/codegen/codegen_core.ml:1697`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1747`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 146 — 2 occurrences</summary>

    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_FLOAT )
    state . asm = a . jmp ( state . asm , l_end )
    state . asm = a . mark ( state . asm , l_box )
    state . asm = a . call ( state . asm , "fn_box_float" )
    state . asm = a . mark ( state . asm , l_end )
    return state

- [`mlc/codegen/codegen_core.ml:1698`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1748`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 147 — 2 occurrences</summary>

    state . asm = a . jmp ( state . asm , l_end )
    state . asm = a . mark ( state . asm , l_box )
    state . asm = a . call ( state . asm , "fn_box_float" )
    state . asm = a . mark ( state . asm , l_end )
    return state
    end function

- [`mlc/codegen/codegen_core.ml:1699`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:1749`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 148 — 16 occurrences</summary>

    [ ] ,
    [ ] ,
    [ ] ,
    [ ] ,
    [ ] ,
    [ ] ,

- [`mlc/codegen/codegen_core.ml:697`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:698`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:699`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:700`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:701`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:702`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:703`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:704`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:705`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:706`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:707`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:708`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:709`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:710`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:711`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:754`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 149 — 2 occurrences</summary>

    t . fastmap_new ( 256 ) ,
    t . fastmap_new ( 256 ) ,
    t . fastmap_new ( 256 ) ,
    t . fastmap_new ( 256 ) ,
    t . fastmap_new ( 256 ) ,
    t . fastmap_new ( 256 ) ,

- [`mlc/codegen/codegen_core.ml:741`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:742`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 150 — 2 occurrences</summary>

    [ ] ,
    [ ] ,
    [ ] ,
    [ ] ,
    [ ] ,
    t . fastmap_new ( 128 ) ,

- [`mlc/codegen/codegen_core.ml:755`](File-mlc-codegen-codegen-core-ml-528695596.md)
- [`mlc/codegen/codegen_core.ml:783`](File-mlc-codegen-codegen-core-ml-528695596.md)

</details>

<details>
<summary>Clone 151 — 2 occurrences</summary>

    if typeof ( alias_map ) != "array" or len ( alias_map ) <= 0 then return "" end if
    for i = 0 to len ( alias_map ) - 1
    p = alias_map [ i ]
    if typeof ( p ) == "struct" and p . key == key then
    if typeof ( p . value ) == "string" then return p . value end if
    end if

- [`mlc/codegen/codegen_expr.ml:1286`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:1299`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 152 — 2 occurrences</summary>

    for i = 0 to len ( alias_map ) - 1
    p = alias_map [ i ]
    if typeof ( p ) == "struct" and p . key == key then
    if typeof ( p . value ) == "string" then return p . value end if
    end if
    end for

- [`mlc/codegen/codegen_expr.ml:1287`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:1300`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 153 — 2 occurrences</summary>

    p = alias_map [ i ]
    if typeof ( p ) == "struct" and p . key == key then
    if typeof ( p . value ) == "string" then return p . value end if
    end if
    end for
    return ""

- [`mlc/codegen/codegen_expr.ml:1288`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:1301`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 154 — 2 occurrences</summary>

    if typeof ( p ) == "struct" and p . key == key then
    if typeof ( p . value ) == "string" then return p . value end if
    end if
    end for
    return ""
    end function

- [`mlc/codegen/codegen_expr.ml:1289`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:1302`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 155 — 2 occurrences</summary>

    continue
    end if
    dword_store = [ ]
    dword_load = [ ]
    if op == "mov" then
    dword_store = _ia_dword_memory ( dst )

- [`mlc/codegen/codegen_expr.ml:2695`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2856`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 156 — 2 occurrences</summary>

    end if
    dword_store = [ ]
    dword_load = [ ]
    if op == "mov" then
    dword_store = _ia_dword_memory ( dst )
    dword_load = _ia_dword_memory ( src )

- [`mlc/codegen/codegen_expr.ml:2696`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2857`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 157 — 2 occurrences</summary>

    dword_store = [ ]
    dword_load = [ ]
    if op == "mov" then
    dword_store = _ia_dword_memory ( dst )
    dword_load = _ia_dword_memory ( src )
    end if

- [`mlc/codegen/codegen_expr.ml:2697`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2858`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 158 — 2 occurrences</summary>

    dword_load = [ ]
    if op == "mov" then
    dword_store = _ia_dword_memory ( dst )
    dword_load = _ia_dword_memory ( src )
    end if
    if len ( dword_store ) == 2 or len ( dword_load ) == 2 then

- [`mlc/codegen/codegen_expr.ml:2698`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2859`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 159 — 2 occurrences</summary>

    if op == "mov" then
    dword_store = _ia_dword_memory ( dst )
    dword_load = _ia_dword_memory ( src )
    end if
    if len ( dword_store ) == 2 or len ( dword_load ) == 2 then
    parts = dword_load

- [`mlc/codegen/codegen_expr.ml:2699`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2860`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 160 — 2 occurrences</summary>

    dword_store = _ia_dword_memory ( dst )
    dword_load = _ia_dword_memory ( src )
    end if
    if len ( dword_store ) == 2 or len ( dword_load ) == 2 then
    parts = dword_load
    if len ( dword_store ) == 2 then parts = dword_store end if

- [`mlc/codegen/codegen_expr.ml:2700`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2861`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 161 — 2 occurrences</summary>

    dword_load = _ia_dword_memory ( src )
    end if
    if len ( dword_store ) == 2 or len ( dword_load ) == 2 then
    parts = dword_load
    if len ( dword_store ) == 2 then parts = dword_store end if
    buf = _ia_sym ( expr , parts [ 0 ] )

- [`mlc/codegen/codegen_expr.ml:2701`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2862`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 162 — 2 occurrences</summary>

    end if
    continue
    end if
    loadparts = [ ]
    if op == "movzx" then loadparts = _ia_byte_store ( src ) end if
    if len ( loadparts ) == 2 then

- [`mlc/codegen/codegen_expr.ml:2720`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:2877`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 163 — 2 occurrences</summary>

    state . asm = a . jmp ( state . asm , l_done )
    state . asm = a . mark ( state . asm , l_void )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mark ( state . asm , l_done )
    state = core . free_expr_temps ( state , 8 )
    return state

- [`mlc/codegen/codegen_expr.ml:2993`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:3017`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 164 — 2 occurrences</summary>

    state . asm = a . mark ( state . asm , l_void )
    state . asm = a . mov_rax_imm64 ( state . asm , t . enc_void ( ) )
    state . asm = a . mark ( state . asm , l_done )
    state = core . free_expr_temps ( state , 8 )
    return state
    end function

- [`mlc/codegen/codegen_expr.ml:2994`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:3018`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 165 — 2 occurrences</summary>

    for each record in contracts
    skip_binary = false
    if typeof ( state . extern_abi_structs ) == "array" then
    for each layout in state . extern_abi_structs
    if try ( layout . is_binary ) == true and _state_struct_id_get ( state , layout . qname , - 1 ) == record [ 0 ] then skip_binary = true break end if
    end for

- [`mlc/codegen/codegen_expr.ml:3223`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:3235`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 166 — 2 occurrences</summary>

    skip_binary = false
    if typeof ( state . extern_abi_structs ) == "array" then
    for each layout in state . extern_abi_structs
    if try ( layout . is_binary ) == true and _state_struct_id_get ( state , layout . qname , - 1 ) == record [ 0 ] then skip_binary = true break end if
    end for
    end if

- [`mlc/codegen/codegen_expr.ml:3224`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:3236`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 167 — 2 occurrences</summary>

    if typeof ( state . extern_abi_structs ) == "array" then
    for each layout in state . extern_abi_structs
    if try ( layout . is_binary ) == true and _state_struct_id_get ( state , layout . qname , - 1 ) == record [ 0 ] then skip_binary = true break end if
    end for
    end if
    if skip_binary then continue end if

- [`mlc/codegen/codegen_expr.ml:3225`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:3237`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 168 — 2 occurrences</summary>

    raw_type = _coerce_name ( expr . type_name )
    canonical = raw_type
    if s . contains ( raw_type , "." ) == false then
    canonical = s . toLowerAscii ( raw_type )
    if canonical == "integer" then canonical = "int" end if
    if canonical == "boolean" then canonical = "bool" end if

- [`mlc/codegen/codegen_expr.ml:3288`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5946`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 169 — 2 occurrences</summary>

    canonical = raw_type
    if s . contains ( raw_type , "." ) == false then
    canonical = s . toLowerAscii ( raw_type )
    if canonical == "integer" then canonical = "int" end if
    if canonical == "boolean" then canonical = "bool" end if
    if canonical == "str" then canonical = "string" end if

- [`mlc/codegen/codegen_expr.ml:3289`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5947`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 170 — 2 occurrences</summary>

    if s . contains ( raw_type , "." ) == false then
    canonical = s . toLowerAscii ( raw_type )
    if canonical == "integer" then canonical = "int" end if
    if canonical == "boolean" then canonical = "bool" end if
    if canonical == "str" then canonical = "string" end if
    end if

- [`mlc/codegen/codegen_expr.ml:3290`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5948`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 171 — 2 occurrences</summary>

    state . asm = a . cmp_r64_r64 ( state . asm , "rcx" , "rdx" )
    state . asm = a . jcc ( state . asm , "ae" , l_oob )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r11" )
    state . asm = a . add_r64_r64 ( state . asm , "rax" , "rcx" )
    state . asm = a . add_rax_imm8 ( state . asm , 8 )
    state . asm = a . movzx_r32_membase_disp ( state . asm , "eax" , "rax" , 0 )

- [`mlc/codegen/codegen_expr.ml:4091`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:4108`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 172 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r10" )
    if op == "&" then
    state . asm = a . and_r64_r64 ( state . asm , "rax" , "r11" )
    else
    if op == "|" then
    state . asm = a . or_r64_r64 ( state . asm , "rax" , "r11" )

- [`mlc/codegen/codegen_expr.ml:5119`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6987`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 173 — 3 occurrences</summary>

    state . asm = a . movapd_xmm_xmm ( state . asm , "xmm3" , "xmm0" )
    state . asm = a . divsd_xmm_xmm ( state . asm , "xmm0" , "xmm1" )
    state . asm = a . roundsd_xmm_xmm_imm8 ( state . asm , "xmm2" , "xmm0" , 1 )
    state . asm = a . mulsd_xmm_xmm ( state . asm , "xmm2" , "xmm1" )
    state . asm = a . subsd_xmm_xmm ( state . asm , "xmm3" , "xmm2" )
    state . asm = a . movapd_xmm_xmm ( state . asm , "xmm0" , "xmm3" )

- [`mlc/codegen/codegen_expr.ml:5234`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6875`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:7239`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 174 — 3 occurrences</summary>

    state . asm = a . divsd_xmm_xmm ( state . asm , "xmm0" , "xmm1" )
    state . asm = a . roundsd_xmm_xmm_imm8 ( state . asm , "xmm2" , "xmm0" , 1 )
    state . asm = a . mulsd_xmm_xmm ( state . asm , "xmm2" , "xmm1" )
    state . asm = a . subsd_xmm_xmm ( state . asm , "xmm3" , "xmm2" )
    state . asm = a . movapd_xmm_xmm ( state . asm , "xmm0" , "xmm3" )
    end if

- [`mlc/codegen/codegen_expr.ml:5235`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6876`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:7240`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 175 — 3 occurrences</summary>

    state . asm = a . ucomisd_xmm_xmm ( state . asm , "xmm0" , "xmm1" )
    if op == "==" then
    state . asm = a . setcc_al ( state . asm , "e" )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . xor_r8_imm8 ( state . asm , "dl" , 1 )
    state . asm = a . and_r8_r8 ( state . asm , "al" , "dl" )

- [`mlc/codegen/codegen_expr.ml:5244`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5442`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6319`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 176 — 2 occurrences</summary>

    if op == "==" then
    state . asm = a . setcc_al ( state . asm , "e" )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . xor_r8_imm8 ( state . asm , "dl" , 1 )
    state . asm = a . and_r8_r8 ( state . asm , "al" , "dl" )
    else

- [`mlc/codegen/codegen_expr.ml:5245`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6320`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 177 — 2 occurrences</summary>

    state . asm = a . setcc_al ( state . asm , "ne" )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . or_r8_r8 ( state . asm , "al" , "dl" )
    else
    cc = "b"
    if op == "<=" then cc = "be" end if

- [`mlc/codegen/codegen_expr.ml:5252`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5449`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 178 — 2 occurrences</summary>

    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . or_r8_r8 ( state . asm , "al" , "dl" )
    else
    cc = "b"
    if op == "<=" then cc = "be" end if
    if op == ">" then cc = "a" end if

- [`mlc/codegen/codegen_expr.ml:5253`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5450`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 179 — 2 occurrences</summary>

    state . asm = a . or_r8_r8 ( state . asm , "al" , "dl" )
    else
    cc = "b"
    if op == "<=" then cc = "be" end if
    if op == ">" then cc = "a" end if
    if op == ">=" then cc = "ae" end if

- [`mlc/codegen/codegen_expr.ml:5254`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5451`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 180 — 2 occurrences</summary>

    else
    cc = "b"
    if op == "<=" then cc = "be" end if
    if op == ">" then cc = "a" end if
    if op == ">=" then cc = "ae" end if
    state . asm = a . setcc_al ( state . asm , cc )

- [`mlc/codegen/codegen_expr.ml:5255`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5452`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 181 — 2 occurrences</summary>

    cc = "b"
    if op == "<=" then cc = "be" end if
    if op == ">" then cc = "a" end if
    if op == ">=" then cc = "ae" end if
    state . asm = a . setcc_al ( state . asm , cc )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )

- [`mlc/codegen/codegen_expr.ml:5256`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5453`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 182 — 2 occurrences</summary>

    if op == "<=" then cc = "be" end if
    if op == ">" then cc = "a" end if
    if op == ">=" then cc = "ae" end if
    state . asm = a . setcc_al ( state . asm , cc )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . xor_r8_imm8 ( state . asm , "dl" , 1 )

- [`mlc/codegen/codegen_expr.ml:5257`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5454`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 183 — 2 occurrences</summary>

    if op == ">" then cc = "a" end if
    if op == ">=" then cc = "ae" end if
    state . asm = a . setcc_al ( state . asm , cc )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . xor_r8_imm8 ( state . asm , "dl" , 1 )
    state . asm = a . and_r8_r8 ( state . asm , "al" , "dl" )

- [`mlc/codegen/codegen_expr.ml:5258`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5455`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 184 — 2 occurrences</summary>

    if op == ">=" then cc = "ae" end if
    state . asm = a . setcc_al ( state . asm , cc )
    state . asm = a . setcc_r8 ( state . asm , "p" , "dl" )
    state . asm = a . xor_r8_imm8 ( state . asm , "dl" , 1 )
    state . asm = a . and_r8_r8 ( state . asm , "al" , "dl" )
    end if

- [`mlc/codegen/codegen_expr.ml:5259`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5456`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 185 — 2 occurrences</summary>

    leaves = left [ 0 ]
    for each leaf in right [ 0 ]
    present = false
    for each earlier in leaves
    if t . ast_name ( earlier ) == t . ast_name ( leaf ) then present = true ; break end if
    end for

- [`mlc/codegen/codegen_expr.ml:5312`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5405`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 186 — 2 occurrences</summary>

    for each leaf in right [ 0 ]
    present = false
    for each earlier in leaves
    if t . ast_name ( earlier ) == t . ast_name ( leaf ) then present = true ; break end if
    end for
    if present == false then leaves = leaves + [ leaf ] end if

- [`mlc/codegen/codegen_expr.ml:5313`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5406`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 187 — 2 occurrences</summary>

    present = false
    for each earlier in leaves
    if t . ast_name ( earlier ) == t . ast_name ( leaf ) then present = true ; break end if
    end for
    if present == false then leaves = leaves + [ leaf ] end if
    end for

- [`mlc/codegen/codegen_expr.ml:5314`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5407`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 188 — 2 occurrences</summary>

    state . asm = a . cmp_r64_imm ( state . asm , "rdx" , c . TAG_FLOAT )
    state . asm = a . jcc ( state . asm , "e" , l_ok )
    state . asm = a . cmp_r64_imm ( state . asm , "rdx" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_slow )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "edx" , c . OBJ_FLOAT )

- [`mlc/codegen/codegen_expr.ml:5429`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5598`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 189 — 2 occurrences</summary>

    state . asm = a . jcc ( state . asm , "e" , l_ok )
    state . asm = a . cmp_r64_imm ( state . asm , "rdx" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_slow )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "edx" , c . OBJ_FLOAT )
    state . asm = a . jcc ( state . asm , "ne" , l_slow )

- [`mlc/codegen/codegen_expr.ml:5430`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:5599`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 190 — 3 occurrences</summary>

    state . asm = a . mark ( state . asm , l_cmp_float )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r10" )
    state = core . emit_to_double_xmm ( state , 0 , l_cmp_fail )
    state . asm = a . mov_r64_r64 ( state . asm , "rax" , "r11" )
    state = core . emit_to_double_xmm ( state , 1 , l_cmp_fail )
    state . asm = a . ucomisd_xmm_xmm ( state . asm , "xmm0" , "xmm1" )

- [`mlc/codegen/codegen_expr.ml:6314`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6920`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:7281`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 191 — 3 occurrences</summary>

    state . asm = a . xor_r32_r32 ( state . asm , "eax" , "eax" )
    if op == "!=" then
    state . asm = a . inc_r32 ( state . asm , "eax" )
    end if
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_BOOL )

- [`mlc/codegen/codegen_expr.ml:6372`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6385`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6476`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 192 — 2 occurrences</summary>

    if op == "!=" then
    state . asm = a . inc_r32 ( state . asm , "eax" )
    end if
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_BOOL )
    state . asm = a . jmp ( state . asm , l_done_eq )

- [`mlc/codegen/codegen_expr.ml:6373`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6386`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 193 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "r9" , "r11" )
    state . asm = a . shr_r64_imm8 ( state . asm , "r9" , 19 )
    state . asm = a . cmp_r64_r64 ( state . asm , "r8" , "r9" )
    state . asm = a . setcc_al ( state . asm , cc_enum )
    state . asm = a . movzx_eax_al ( state . asm )
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )

- [`mlc/codegen/codegen_expr.ml:6396`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6420`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 194 — 2 occurrences</summary>

    state . asm = a . shr_r64_imm8 ( state . asm , "r9" , 19 )
    state . asm = a . cmp_r64_r64 ( state . asm , "r8" , "r9" )
    state . asm = a . setcc_al ( state . asm , cc_enum )
    state . asm = a . movzx_eax_al ( state . asm )
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_BOOL )

- [`mlc/codegen/codegen_expr.ml:6397`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6421`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 195 — 3 occurrences</summary>

    state . asm = a . cmp_r64_r64 ( state . asm , "r8" , "r9" )
    state . asm = a . setcc_al ( state . asm , cc_enum )
    state . asm = a . movzx_eax_al ( state . asm )
    state . asm = a . shl_rax_imm8 ( state . asm , 3 )
    state . asm = a . or_rax_imm8 ( state . asm , c . TAG_BOOL )
    state . asm = a . jmp ( state . asm , l_done_eq )

- [`mlc/codegen/codegen_expr.ml:6398`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6410`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6422`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 196 — 4 occurrences</summary>

    found = true
    break
    end if
    end if
    end for
    end if

- [`mlc/codegen/codegen_expr.ml:657`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:671`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:686`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:708`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 197 — 2 occurrences</summary>

    state . asm = a . mov_r64_r64 ( state . asm , "rdx" , "rax" )
    state . asm = a . and_r64_imm ( state . asm , "rdx" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rdx" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_isvoid )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "edx" , c . OBJ_STRING )

- [`mlc/codegen/codegen_expr.ml:6609`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6620`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 198 — 2 occurrences</summary>

    state . asm = a . and_r64_imm ( state . asm , "rdx" , 7 )
    state . asm = a . cmp_r64_imm ( state . asm , "rdx" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_isvoid )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "edx" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "e" , l_nvoid )

- [`mlc/codegen/codegen_expr.ml:6610`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6621`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 199 — 2 occurrences</summary>

    state . asm = a . cmp_r64_imm ( state . asm , "rdx" , c . TAG_PTR )
    state . asm = a . jcc ( state . asm , "ne" , l_isvoid )
    state . asm = a . mov_r32_membase_disp ( state . asm , "edx" , "rax" , 0 )
    state . asm = a . cmp_r32_imm ( state . asm , "edx" , c . OBJ_STRING )
    state . asm = a . jcc ( state . asm , "e" , l_nvoid )
    state . asm = a . jmp ( state . asm , l_isvoid )

- [`mlc/codegen/codegen_expr.ml:6611`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:6622`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>

<details>
<summary>Clone 200 — 3 occurrences</summary>

    break
    end if
    end if
    end for
    end if
    end if

- [`mlc/codegen/codegen_expr.ml:672`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:687`](File-mlc-codegen-codegen-expr-ml-59843844.md)
- [`mlc/codegen/codegen_expr.ml:709`](File-mlc-codegen-codegen-expr-ml-59843844.md)

</details>


## Definitions

- **Cognitive complexity:** decision complexity weighted by nesting; logical `and`/`or` operators add one.
- **Cyclomatic complexity:** one plus decisions from conditions, loops, switch cases, and logical `and`/`or` operators.
- **Documentation coverage:** percentage of documented API summaries, parameter contracts, fields, constants, globals, and enum variants. Empty categories report 100% and do not affect the overall ratio.
- **Halstead metrics:** operators and operands are counted from MiniLang lexical tokens. Estimated defects are volume divided by 3,000.
- **Maintainability index:** normalized 0–100 index based on Halstead volume, cyclomatic complexity, and source lines. Project MI is source-line weighted across files.
- **SLOC:** non-empty lines containing MiniLang tokens after conditional preprocessing; comment-only lines are excluded.
