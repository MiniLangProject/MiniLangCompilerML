# `mlc/library.ml`

[Home](README.md) · [Files](Files.md)

Native library ABI wrappers, owned handles, and the MinUX scalar compatibility emitter.

Package: [`mlc.library`](Package-mlc-library-71239108.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/codegen/codegen_core.ml` as `core` → [mlc/codegen/codegen_core.ml](File-mlc-codegen-codegen-core-ml-528695596.md)
- `mlc/codegen/codegen_expr.ml` as `expr` → [mlc/codegen/codegen_expr.ml](File-mlc-codegen-codegen-expr-ml-59843844.md)
- `mlc/codegen/codegen_memory.ml` as `mem` → [mlc/codegen/codegen_memory.ml](File-mlc-codegen-codegen-memory-ml-2136639668.md)
- `mlc/codegen/codegen_scope.ml` as `scope` → [mlc/codegen/codegen_scope.ml](File-mlc-codegen-codegen-scope-ml-1124416197.md)
- `mlc/constants.ml` as `c` → [mlc/constants.ml](File-mlc-constants-ml-1024884042.md)
- `mlc/elf.ml` as `elf` → [mlc/elf.ml](File-mlc-elf-ml-1082822254.md)
- `mlc/frontend.ml` as `frontend` → [mlc/frontend.ml](File-mlc-frontend-ml-1929241497.md)
- `mlc/library_boundary.ml` as `boundary` → [mlc/library_boundary.ml](File-mlc-library-boundary-ml-1668453795.md)
- `mlc/library_support.ml` as `support` → [mlc/library_support.ml](File-mlc-library-support-ml-1654113476.md)
- `mlc/library_types.ml` as `types` → [mlc/library_types.ml](File-mlc-library-types-ml-334292422.md)
- `mlc/minilang_parser.ml` as `parser` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/pe.ml` as `pe` → [mlc/pe.ml](File-mlc-pe-ml-319201864.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/fs.ml` as `fs` → `std/fs.ml` — external dependency
- `std/path.ml` as `path` → `std/path.ml` — external dependency
- `std/string.ml` as `s` → `std/string.ml` — external dependency

## Declarations

<a id="function-function-mlc-library-abi-type-function-abi-type-name-optional-false-variadic-false-mlc-library-ml-434426656"></a>
### _abi_type

```ml
function _abi_type(name, optional = false, variadic = false)
```

Select a native scalar or an owned managed-value handle.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Declared MiniLang type name of the parameter or result. |
| `optional` | `dynamic` | <code>false</code> | Whether an optional parameter crosses the boundary as a handle. |
| `variadic` | `dynamic` | <code>false</code> | Whether the variadic tail parameter crosses as a handle. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L98)

<a id="function-function-mlc-library-build-library-function-build-library-statements-name-target-mlc-library-ml-1451185134"></a>
### _build_library

```ml
function _build_library(statements, name, target)
```

Validate library declarations and assemble a runtime-free shared image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `statements` | `dynamic` | — | Parsed top-level declarations. |
| `name` | `dynamic` | — | Library filename recorded in its native image. |
| `target` | `dynamic` | — | Native target selecting Windows x64 or an ELF image. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L731)

<a id="function-function-mlc-library-collect-exports-function-collect-exports-statements-entry-file-prefixes-prefix-current-file-mlc-library-ml-1420711413"></a>
### _collect_exports

```ml
function _collect_exports(statements, entry, file_prefixes, prefix = "", current_file = "")
```

Collect entry-file functions with their package and lexical namespace.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `statements` | `dynamic` | — | Top-level declarations of one file. |
| `entry` | `dynamic` | — | Normalized path of the entry file owning the exported functions. |
| `file_prefixes` | `dynamic` | — | Cache of namespace prefixes per file. |
| `prefix` | `dynamic` | <code>&#34;&#34;</code> | Namespace prefix accumulated while recursing into namespace definitions. |
| `current_file` | `dynamic` | <code>&#34;&#34;</code> | File the statements belong to. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L128)

<a id="function-function-mlc-library-dispatch-arguments-function-dispatch-arguments-count-mlc-library-ml-1946793213"></a>
### _dispatch_arguments

```ml
function _dispatch_arguments(count)
```

Build an argument-list expression for the shared generic-call dispatcher.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `count` | `dynamic` | — | Number of positional arguments to spell out. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L112)

<a id="function-function-mlc-library-emit-export-function-emit-export-state-spec-index-mlc-library-ml-17394576"></a>
### _emit_export

```ml
function _emit_export(state, spec, index)
```

Emit one full native-to-managed ABI adapter with an owned root frame.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the adapter instructions. |
| `spec` | `dynamic` | — | One export specification: export name, qualified name, parameter and result ABIs. |
| `index` | `dynamic` | — | Position of the spec in the export list, used for unique labels. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L413)

<a id="function-function-mlc-library-emit-expression-function-emit-expression-asm-expr-params-arg-regs-depth-mlc-library-ml-1454774307"></a>
### _emit_expression

```ml
function _emit_expression(asm, expr, params, arg_regs, depth)
```

Emit an i64 library expression using the selected temporary register.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `asm` | `dynamic` | — | Assembler receiving the expression instructions. |
| `expr` | `dynamic` | — | Integer expression AST to lower. |
| `params` | `dynamic` | — | Ordered parameter names available to the expression. |
| `arg_regs` | `dynamic` | — | Argument-register sequence for the selected native ABI. |
| `depth` | `dynamic` | — | Current nesting depth in the three-register temporary pool. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L672)

<a id="function-function-mlc-library-error-branch-function-error-branch-state-label-mlc-library-ml-1176770691"></a>
### _error_branch

```ml
function _error_branch(state, label)
```

Branch on a managed error while leaving its tagged value intact.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the branch instructions. |
| `label` | `dynamic` | — | Target label jumped to when rax holds a managed error value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L321)

<a id="function-function-mlc-library-has-native-signature-function-has-native-signature-fn-mlc-library-ml-687533082"></a>
### _has_native_signature

```ml
function _has_native_signature(fn)
```

Check the restricted required-i64 signature accepted by library exports.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — | Parsed function declaration to validate. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L711)

<a id="function-function-mlc-library-header-type-function-header-type-ty-mlc-library-ml-512981749"></a>
### _header_type

```ml
function _header_type(ty)
```

Return the C spelling of one public ABI type.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `ty` | `dynamic` | — | ABI type name taken from an export specification. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L257)

<a id="function-function-mlc-library-identifier-index-function-identifier-index-names-name-mlc-library-ml-2075064483"></a>
### _identifier_index

```ml
function _identifier_index(names, name)
```

Find a parameter name and return its index, or -1 when absent.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `names` | `dynamic` | — | Ordered parameter names. |
| `name` | `dynamic` | — | Identifier to find. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L49)

<a id="function-function-mlc-library-integer-from-native-function-integer-from-native-state-kind-fail-mlc-library-ml-304609725"></a>
### _integer_from_native

```ml
function _integer_from_native(state, kind, fail)
```

Normalize narrow C registers and reject unrepresentable signed61 input.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the conversion instructions. |
| `kind` | `dynamic` | — | Declared C integer kind such as "i32", "u64" or "ptr". |
| `fail` | `dynamic` | — | Label jumped to when the value leaves the signed61 range. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L344)

<a id="function-function-mlc-library-integer-to-native-function-integer-to-native-state-kind-fail-mlc-library-ml-8687585"></a>
### _integer_to_native

```ml
function _integer_to_native(state, kind, fail)
```

Convert a managed integer and enforce the declared C result width.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state receiving the conversion instructions. |
| `kind` | `dynamic` | — | Declared C result kind whose range must be enforced. |
| `fail` | `dynamic` | — | Label jumped to when the value does not fit the declared width. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L376)

<a id="function-function-mlc-library-temporary-function-temporary-depth-mlc-library-ml-1146426331"></a>
### _temporary

```ml
function _temporary(depth)
```

Both native ABIs leave these three registers volatile. Select one of the three volatile expression-temporary registers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `depth` | `dynamic` | — | Temporary nesting depth: zero, one, or two. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L659)

<a id="function-function-mlc-library-valid-filename-function-valid-filename-name-mlc-library-ml-35867571"></a>
### _valid_filename

```ml
function _valid_filename(name)
```

Check that a nonempty library filename uses the supported ASCII characters.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Output basename to validate. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L774)

<a id="function-function-mlc-library-api-specs-function-api-specs-mlc-library-ml-1802517532"></a>
### api_specs

```ml
function api_specs()
```

Runtime ownership API; thread parameters are implicit native-boundary values.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L65)

<a id="function-function-mlc-library-compile-library-function-compile-library-input-path-output-path-target-syntax-auto-mlc-library-ml-260822683"></a>
### compile_library

```ml
function compile_library(input_path, output_path, target, syntax = "auto")
```

Emit each top-level function as an unqualified native export. Returns zero after writing the image, or two after reporting a validation or I/O failure.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `input_path` | `dynamic` | — | Source file containing the exported function declarations. |
| `output_path` | `dynamic` | — | Destination library filename and path. |
| `target` | `dynamic` | — | Native target selecting the PE DLL or ELF shared-image backend. |
| `syntax` | `dynamic` | <code>&#34;auto&#34;</code> | Entry-file dialect override: auto, classic, or modern. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L791)

<a id="function-function-mlc-library-emit-runtime-exports-function-emit-runtime-exports-state-mlc-library-ml-5946335"></a>
### emit_runtime_exports

```ml
function emit_runtime_exports(state)
```

Append native ABI wrappers before normal managed function emission.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Codegen state holding library_specs and the asm buffer. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L644)

- [mlc.library.LibraryDiagnostic](Type-mlc-library-librarydiagnostic-1913036706.md) — struct
- [mlc.library.LibraryProgram](Type-mlc-library-libraryprogram-1776660471.md) — struct
<a id="constant-constant-mlc-library-max-parameters-const-max-parameters-6-mlc-library-ml-860951741"></a>
### MAX_PARAMETERS

```ml
const MAX_PARAMETERS = 6
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L37)

<a id="function-function-mlc-library-prepare-program-function-prepare-program-program-input-path-target-mlc-library-ml-1855854993"></a>
### prepare_program

```ml
function prepare_program(program, input_path, target)
```

Add ownership and dispatch helpers while retaining the ordinary language AST.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `program` | `dynamic` | — | Parsed program AST to extend with the support source. |
| `input_path` | `dynamic` | — | Entry file path matched against function source files. |
| `target` | `dynamic` | — | Compile target selecting the native memmove/strlen libraries. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L155)

<a id="function-function-mlc-library-write-header-function-write-header-specs-output-path-mlc-library-ml-1439473811"></a>
### write_header

```ml
function write_header(specs, output_path)
```

Write exact public prototypes beside the successfully written image.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `specs` | `dynamic` | — | Export specifications whose prototypes are declared. |
| `output_path` | `dynamic` | — | Path of the written shared image; the header is placed beside it with a .h suffix. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L276)
