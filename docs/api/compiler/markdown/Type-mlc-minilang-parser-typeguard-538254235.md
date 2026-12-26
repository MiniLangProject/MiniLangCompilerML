# `mlc.minilang_parser.TypeGuard`

[Home](README.md) · [Source file](File-mlc-minilang-parser-ml-1485036712.md)

<a id="struct-struct-mlc-minilang-parser-typeguard-struct-typeguard-mlc-minilang-parser-ml-257776011"></a>
## TypeGuard

```ml
struct TypeGuard
```

Runtime guard inserted at explicitly annotated type boundaries.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L235)

## Members

<a id="field-field-mlc-minilang-parser-typeguard-filename-filename-mlc-minilang-parser-ml-386099028"></a>
### _filename

```ml
_filename
```

Filename associated with `TypeGuard`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L247)

<a id="field-field-mlc-minilang-parser-typeguard-pos-pos-mlc-minilang-parser-ml-1236420882"></a>
### _pos

```ml
_pos
```

Pos associated with `TypeGuard`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L245)

<a id="field-field-mlc-minilang-parser-typeguard-binding-write-binding-write-0-mlc-minilang-parser-ml-1247309361"></a>
### binding_write

```ml
binding_write = 0
```

1 for a fixed declaration, 2 for a checked write, 3 for a typed-array copy, 4 for a temporary empty reference slot inside a class factory.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L250)

<a id="field-field-mlc-minilang-parser-typeguard-expr-expr-mlc-minilang-parser-ml-700326782"></a>
### expr

```ml
expr
```

Expr associated with `TypeGuard`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L239)

<a id="field-field-mlc-minilang-parser-typeguard-node-kind-node-kind-mlc-minilang-parser-ml-1442544408"></a>
### node_kind

```ml
node_kind
```

Node kind associated with `TypeGuard`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L237)

<a id="field-field-mlc-minilang-parser-typeguard-optional-optional-mlc-minilang-parser-ml-870148496"></a>
### optional

```ml
optional
```

Optional associated with `TypeGuard`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L243)

<a id="field-field-mlc-minilang-parser-typeguard-type-name-type-name-mlc-minilang-parser-ml-308201080"></a>
### type_name

```ml
type_name
```

Type name associated with `TypeGuard`.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/minilang_parser.ml#L241)
