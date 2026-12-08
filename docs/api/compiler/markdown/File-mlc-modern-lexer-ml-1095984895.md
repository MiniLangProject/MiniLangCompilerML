# `mlc/modern_lexer.ml`

[Home](README.md) · [Files](Files.md)

Modern source tokenization through the shared positioned token arena.

Package: [`mlc.modern_lexer`](Package-mlc-modern-lexer-2008148687.md)

Reachable from entry: **yes**

## Imports

- `mlc/minilang_parser.ml` as `parser` → [mlc/minilang_parser.ml](File-mlc-minilang-parser-ml-1485036712.md)

## Declarations

<a id="function-function-mlc-modern-lexer-tokenize-function-tokenize-source-mlc-modern-lexer-ml-1020396103"></a>
### tokenize

```ml
function tokenize(source)
```

Lex Modern syntax directly into the shared positioned TokenArena.

Returns a TokenArena, or a ParseError describing a lexical failure.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `source` | `dynamic` | — | Modern source text whose original offsets are retained. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/modern_lexer.ml#L26)
