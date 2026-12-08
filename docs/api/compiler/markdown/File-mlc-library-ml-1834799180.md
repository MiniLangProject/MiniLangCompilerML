# `mlc/library.ml`

[Home](README.md) · [Files](Files.md)

Compiles runtime-free i64 functions to native PE and ELF shared libraries.

Package: [`mlc.library`](Package-mlc-library-71239108.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/elf.ml` as `elf` → [mlc/elf.ml](File-mlc-elf-ml-1082822254.md)
- `mlc/frontend.ml` as `frontend` → [mlc/frontend.ml](File-mlc-frontend-ml-1929241497.md)
- `mlc/minilang_parser.ml` as `parser` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/pe.ml` as `pe` → [mlc/pe.ml](File-mlc-pe-ml-319201864.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/fs.ml` as `fs` → `std/fs.ml` — external dependency
- `std/path.ml` as `path` → `std/path.ml` — external dependency

## Declarations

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L125)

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L66)

<a id="function-function-mlc-library-has-native-signature-function-has-native-signature-fn-mlc-library-ml-687533082"></a>
### _has_native_signature

```ml
function _has_native_signature(fn)
```

Check the restricted required-i64 signature accepted by library exports.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `fn` | `dynamic` | — | Parsed function declaration to validate. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L105)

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L40)

<a id="function-function-mlc-library-temporary-function-temporary-depth-mlc-library-ml-1146426331"></a>
### _temporary

```ml
function _temporary(depth)
```

Both native ABIs leave these three registers volatile. Select one of the three volatile expression-temporary registers.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `depth` | `dynamic` | — | Temporary nesting depth: zero, one, or two. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L53)

<a id="function-function-mlc-library-valid-filename-function-valid-filename-name-mlc-library-ml-35867571"></a>
### _valid_filename

```ml
function _valid_filename(name)
```

Check that a nonempty library filename uses the supported ASCII characters.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Output basename to validate. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L168)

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


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L185)

- [mlc.library.LibraryDiagnostic](Type-mlc-library-librarydiagnostic-1913036706.md) — struct
<a id="constant-constant-mlc-library-max-parameters-const-max-parameters-6-mlc-library-ml-860951741"></a>
### MAX_PARAMETERS

```ml
const MAX_PARAMETERS = 6
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library.ml#L28)
