# `mlc/modern_parser.ml`

[Home](README.md) · [Files](Files.md)

Modern program, expression and directive adapters for the shared MiniLang parser.

Package: [`mlc.modern_parser`](Package-mlc-modern-parser-1347314948.md)

Reachable from entry: **yes**

## Imports

- `mlc/minilang_parser.ml` as `parser` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)
- `mlc/modern_lexer.ml` as `lexer` → [mlc/modern_lexer.ml](File-mlc-modern-lexer-ml-1095984895.md)

## Declarations

<a id="function-function-mlc-modern-parser-parse-expression-function-parse-expression-source-filename-mlc-modern-parser-ml-1443428878"></a>
### parse_expression

```ml
function parse_expression(source, filename)
```

Parse one complete Modern expression and reject trailing tokens.

Returns the expression AST node, or a ParseError.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Modern expression text to tokenize and parse. |
| `filename` | `dynamic` | — | Source filename attached to AST nodes and diagnostics. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/modern_parser.ml#L66)

<a id="function-function-mlc-modern-parser-parse-program-function-parse-program-source-filename-mlc-modern-parser-ml-1419037802"></a>
### parse_program

```ml
function parse_program(source, filename)
```

Parse Modern syntax into the shared MiniLang AST.

Returns an array of program statements, or the first ParseError.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Modern source text to tokenize and parse. |
| `filename` | `dynamic` | — | Source filename attached to AST nodes and diagnostics. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/modern_parser.ml#L28)

<a id="function-function-mlc-modern-parser-parse-program-keepgoing-function-parse-program-keepgoing-source-filename-max-errors-mlc-modern-parser-ml-1016477914"></a>
### parse_program_keepgoing

```ml
function parse_program_keepgoing(source, filename, max_errors)
```

Recover at statement boundaries while collecting Modern parse diagnostics.

Returns a ParseKeepResult containing parsed statements and collected errors.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Modern source text to tokenize and parse. |
| `filename` | `dynamic` | — | Source filename attached to AST nodes and diagnostics. |
| `max_errors` | `dynamic` | — | Diagnostic limit; non-positive or non-integer values use 50. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/modern_parser.ml#L48)

<a id="function-function-mlc-modern-parser-parse-program-tokens-function-parse-program-tokens-source-filename-tokens-mlc-modern-parser-ml-217182976"></a>
### parse_program_tokens

```ml
function parse_program_tokens(source, filename, tokens)
```

Parse a Modern program using an existing positioned token stream.

Returns an array of program statements, or the first ParseError.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Original source text corresponding to the supplied tokens. |
| `filename` | `dynamic` | — | Source filename attached to AST nodes and diagnostics. |
| `tokens` | `dynamic` | — | TokenArena from the Modern lexer, or its ParseError result. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/modern_parser.ml#L38)

<a id="function-function-mlc-modern-parser-preprocess-compile-directives-function-preprocess-compile-directives-source-filename-mlc-modern-parser-ml-1591295756"></a>
### preprocess_compile_directives

```ml
function preprocess_compile_directives(source, filename)
```

Evaluate compile-time directives using Modern expression and option syntax.

Returns source with directives and inactive lines blanked to preserve offsets, or a ParseError.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Modern source text containing line-oriented directives. |
| `filename` | `dynamic` | — | Source filename attached to directive diagnostics. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/modern_parser.ml#L57)
