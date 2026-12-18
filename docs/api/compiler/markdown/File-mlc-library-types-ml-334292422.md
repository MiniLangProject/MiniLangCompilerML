# `mlc/library_types.ml`

[Home](README.md) · [Files](Files.md)

Normalizes native export annotations without changing external/binary layouts.

Package: [`mlc.library_types`](Package-mlc-library-types-826754382.md)

Reachable from entry: **yes**

## Imports

- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)

## Declarations

<a id="global-global-mlc-library-types-maximum-arity-maximum-arity-mlc-library-types-ml-18183864"></a>
### _maximum_arity

```ml
_maximum_arity
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_types.ml#L6)

<a id="function-function-mlc-library-types-managed-type-function-managed-type-value-mlc-library-types-ml-662588479"></a>
### managed_type

```ml
function managed_type(value)
```

Map native scalar aliases to the types understood by the managed backend.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Type name to map. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_types.ml#L21)

<a id="function-function-mlc-library-types-maximum-arity-function-maximum-arity-mlc-library-types-ml-1107638434"></a>
### maximum_arity

```ml
function maximum_arity()
```

Return the widest declared callable seen during the normalization walk.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_types.ml#L15)

<a id="function-function-mlc-library-types-normalize-function-normalize-node-mlc-library-types-ml-452844628"></a>
### normalize

```ml
function normalize(node)
```

Normalize function contracts and expression guards in place. Native extern signatures and binary-field declarations retain their ABI widths.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `node` | `dynamic` | — | AST node, array of nodes or scalar to walk in place. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_types.ml#L34)

<a id="function-function-mlc-library-types-reset-arity-function-reset-arity-mlc-library-types-ml-775280124"></a>
### reset_arity

```ml
function reset_arity()
```

Reset per-compilation callable-arity discovery.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_types.ml#L9)
