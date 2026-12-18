# `mlc/library_support_source.ml`

[Home](README.md) · [Files](Files.md)

Package: [`(global)`](Package-global-1952375359.md)

Reachable from entry: **no**

## Declarations

<a id="function-function-ml-lib-arguments-function-ml-lib-arguments-pointer-count-mlc-library-support-source-ml-29782279"></a>
### __ml_lib_arguments

```ml
function __ml_lib_arguments(pointer, count)
```

Decode a native buffer of little-endian handle codes into managed argument values.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pointer` | `dynamic` | — | Native address holding the handle codes. |
| `count` | `dynamic` | — | Number of handles to decode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L260)

<a id="function-function-ml-lib-array-function-ml-lib-array-count-mlc-library-support-source-ml-630401816"></a>
### __ml_lib_array

```ml
function __ml_lib_array(count)
```

Allocate a void-initialized array with a checked upper bound on its length.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `count` | `dynamic` | — | Number of elements for the new array. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L236)

<a id="function-function-ml-lib-array-get-function-ml-lib-array-get-value-as-array-index-mlc-library-support-source-ml-651535307"></a>
### __ml_lib_array_get

```ml
function __ml_lib_array_get(value as array, index)
```

Read one element from a boundary array.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `array` | — | Array to read from. |
| `index` | `dynamic` | — | Element position to fetch. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L244)

<a id="function-function-ml-lib-array-set-function-ml-lib-array-set-value-as-array-index-item-mlc-library-support-source-ml-303720198"></a>
### __ml_lib_array_set

```ml
function __ml_lib_array_set(value as array, index, item)
```

Store one element into a boundary array and report success as 0.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `array` | — | Array to write to. |
| `index` | `dynamic` | — | Element position to update. |
| `item` | `dynamic` | — | Value to store at the position. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L252)

<a id="function-function-ml-lib-bool-function-ml-lib-bool-value-as-bool-returns-bool-mlc-library-support-source-ml-1422678281"></a>
### __ml_lib_bool

```ml
function __ml_lib_bool(value as bool) returns bool
```

Accept a boolean at the library boundary and hand it back unchanged.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `bool` | — | Boolean value to forward. |


**Returns:** The same boolean value.

[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L160)

<a id="function-function-ml-lib-bytes-function-ml-lib-bytes-pointer-count-mlc-library-support-source-ml-1326111007"></a>
### __ml_lib_bytes

```ml
function __ml_lib_bytes(pointer, count)
```

Copy count bytes from a native pointer into a freshly allocated bytes value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pointer` | `dynamic` | — | Native address of the input buffer. |
| `count` | `dynamic` | — | Number of bytes to copy. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L201)

<a id="function-function-ml-lib-call-function-ml-lib-call-callable-count-arguments-mlc-library-support-source-ml-556299184"></a>
### __ml_lib_call

```ml
function __ml_lib_call(callable, count, arguments)
```

Invoke a callable bridge value with arguments decoded from native handles.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `callable` | `dynamic` | — | Callable value to invoke. |
| `count` | `dynamic` | — | Number of handle codes in the argument buffer. |
| `arguments` | `dynamic` | — | Native address holding the handle codes. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L294)

<a id="function-function-ml-lib-clear-error-synchronized-function-ml-lib-clear-error-thread-mlc-library-support-source-ml-243672227"></a>
### __ml_lib_clear_error

```ml
synchronized function __ml_lib_clear_error(thread)
```

Drop the stored error state of a thread by writing a void record.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `thread` | `dynamic` | — | Thread identifier whose error should be cleared. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L132)

<a id="function-function-ml-lib-copy-bytes-function-ml-lib-copy-bytes-value-as-bytes-pointer-capacity-mlc-library-support-source-ml-659495132"></a>
### __ml_lib_copy_bytes

```ml
function __ml_lib_copy_bytes(value as bytes, pointer, capacity)
```

Write a bytes value into a native output buffer when the capacity allows it.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `bytes` | — | Bytes value to copy out. |
| `pointer` | `dynamic` | — | Native address of the output buffer. |
| `capacity` | `dynamic` | — | Bytes available at the output address. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L219)

<a id="function-function-ml-lib-copy-utf8-function-ml-lib-copy-utf8-value-as-string-pointer-capacity-mlc-library-support-source-ml-1629459712"></a>
### __ml_lib_copy_utf8

```ml
function __ml_lib_copy_utf8(value as string, pointer, capacity)
```

Encode a string as UTF-8 bytes and copy them into a native output buffer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `string` | — | String to encode and copy out. |
| `pointer` | `dynamic` | — | Native address of the output buffer. |
| `capacity` | `dynamic` | — | Bytes available at the output address. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L230)

<a id="function-function-ml-lib-error-code-function-ml-lib-error-code-value-mlc-library-support-source-ml-980991410"></a>
### __ml_lib_error_code

```ml
function __ml_lib_error_code(value)
```

Extract the numeric code of an error value, reporting 0 for non-errors.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Value whose error code should be read. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L186)

<a id="function-function-ml-lib-error-message-function-ml-lib-error-message-value-mlc-library-support-source-ml-1212640274"></a>
### __ml_lib_error_message

```ml
function __ml_lib_error_message(value)
```

Extract the message text of an error value, reporting an empty string for non-errors.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Value whose error message should be read. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L193)

<a id="global-global-ml-lib-errors-ml-lib-errors-mlc-library-support-source-ml-1343237137"></a>
### __ml_lib_errors

```ml
__ml_lib_errors
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L8)

<a id="function-function-ml-lib-float-function-ml-lib-float-value-mlc-library-support-source-ml-1192450202"></a>
### __ml_lib_float

```ml
function __ml_lib_float(value)
```

Forward a numeric boundary value, rejecting anything that is neither int nor float.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Candidate numeric value. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L152)

<a id="global-global-ml-lib-free-ml-lib-free-mlc-library-support-source-ml-1220449917"></a>
### __ml_lib_free

```ml
__ml_lib_free
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L6)

<a id="function-function-ml-lib-get-synchronized-function-ml-lib-get-handle-mlc-library-support-source-ml-998853449"></a>
### __ml_lib_get

```ml
synchronized function __ml_lib_get(handle)
```

Resolve a validated handle to the managed value stored in its slot.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `handle` | `dynamic` | — | Handle code whose slot should be read. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L32)

<a id="function-function-ml-lib-identity-function-ml-lib-identity-value-mlc-library-support-source-ml-327077362"></a>
### __ml_lib_identity

```ml
function __ml_lib_identity(value)
```

Pass a boundary value through unchanged as the identity conversion.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Value to return without modification. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L139)

<a id="function-function-ml-lib-integer-function-ml-lib-integer-value-as-int-returns-int-mlc-library-support-source-ml-1930753415"></a>
### __ml_lib_integer

```ml
function __ml_lib_integer(value as int) returns int
```

Accept an integer at the library boundary and hand it back unchanged.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `int` | — | Integer value to forward. |


**Returns:** The same integer value.

[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L146)

<a id="function-function-ml-lib-invoke-function-ml-lib-invoke-pointer-count-arguments-mlc-library-support-source-ml-935451465"></a>
### __ml_lib_invoke

```ml
function __ml_lib_invoke(pointer, count, arguments)
```

Resolve a NUL-terminated native export name and dispatch it with decoded handle arguments.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pointer` | `dynamic` | — | Native address of the export name. |
| `count` | `dynamic` | — | Number of handle codes in the argument buffer. |
| `arguments` | `dynamic` | — | Native address holding the handle codes. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L283)

<a id="function-function-ml-lib-is-error-function-ml-lib-is-error-value-mlc-library-support-source-ml-120338440"></a>
### __ml_lib_is_error

```ml
function __ml_lib_is_error(value)
```

Test whether a boundary value carries an error result.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Candidate error value to test. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L180)

<a id="function-function-ml-lib-last-error-synchronized-function-ml-lib-last-error-thread-mlc-library-support-source-ml-1751509655"></a>
### __ml_lib_last_error

```ml
synchronized function __ml_lib_last_error(thread)
```

Return the most recent error stored for a thread, or void when none exists.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `thread` | `dynamic` | — | Thread identifier to look up. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L121)

<a id="global-global-ml-lib-links-ml-lib-links-mlc-library-support-source-ml-438835579"></a>
### __ml_lib_links

```ml
__ml_lib_links
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L5)

<a id="global-global-ml-lib-live-ml-lib-live-mlc-library-support-source-ml-1598267845"></a>
### __ml_lib_live

```ml
__ml_lib_live
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L7)

<a id="function-function-ml-lib-pin-synchronized-function-ml-lib-pin-value-mlc-library-support-source-ml-1209885876"></a>
### __ml_lib_pin

```ml
synchronized function __ml_lib_pin(value)
```

Store a value in a free table slot, growing the table on demand, and return its encoded handle.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Managed value to pin; void maps to handle 0. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L40)

<a id="function-function-ml-lib-release-synchronized-function-ml-lib-release-handle-mlc-library-support-source-ml-1179856667"></a>
### __ml_lib_release

```ml
synchronized function __ml_lib_release(handle)
```

Clear a slot's value and recycle it, retiring slots whose generation counter nears overflow.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `handle` | `dynamic` | — | Handle of the slot to release. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L65)

<a id="function-function-ml-lib-retain-synchronized-function-ml-lib-retain-handle-mlc-library-support-source-ml-1113649473"></a>
### __ml_lib_retain

```ml
synchronized function __ml_lib_retain(handle)
```

Create an additional handle for the value behind an existing handle.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `handle` | `dynamic` | — | Handle that should receive a second reference. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L84)

<a id="function-function-ml-lib-set-error-synchronized-function-ml-lib-set-error-thread-value-mlc-library-support-source-ml-2102482140"></a>
### __ml_lib_set_error

```ml
synchronized function __ml_lib_set_error(thread, value)
```

Record an error for a thread, reusing a free slot in the per-thread record table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `thread` | `dynamic` | — | Thread identifier that owns the error. |
| `value` | `dynamic` | — | Error to store; void only clears the thread marker. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L93)

<a id="function-function-ml-lib-size-function-ml-lib-size-value-mlc-library-support-source-ml-403823892"></a>
### __ml_lib_size

```ml
function __ml_lib_size(value)
```

Measure a string, bytes, or array boundary value and report its element count.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Container whose length should be measured. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L166)

<a id="function-function-ml-lib-start-function-ml-lib-start-mlc-library-support-source-ml-59381175"></a>
### __ml_lib_start

```ml
function __ml_lib_start()
```

Build the free-slot chain of the handle table; runs once when the library support code loads.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L11)

<a id="function-function-ml-lib-string-function-ml-lib-string-pointer-count-mlc-library-support-source-ml-1716926085"></a>
### __ml_lib_string

```ml
function __ml_lib_string(pointer, count)
```

Copy count native bytes and decode them into a string value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `pointer` | `dynamic` | — | Native address of the UTF-8 input buffer. |
| `count` | `dynamic` | — | Number of bytes to decode. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L211)

<a id="function-function-ml-lib-type-function-ml-lib-type-value-mlc-library-support-source-ml-1605210642"></a>
### __ml_lib_type

```ml
function __ml_lib_type(value)
```

Report the runtime type name of a boundary value.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `value` | `dynamic` | — | Value to inspect with the typeof operator. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L174)

<a id="function-function-ml-lib-valid-synchronized-function-ml-lib-valid-handle-mlc-library-support-source-ml-510943669"></a>
### __ml_lib_valid

```ml
synchronized function __ml_lib_valid(handle)
```

Verify that a handle addresses a live slot whose generation counter matches.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `handle` | `dynamic` | — | Encoded handle code to validate. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L22)

<a id="global-global-ml-lib-values-ml-lib-values-mlc-library-support-source-ml-1472437493"></a>
### __ml_lib_values

```ml
__ml_lib_values
```

Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0. Compiled into each native library. Handles never expose managed pointers.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L3)

<a id="global-global-ml-lib-versions-ml-lib-versions-mlc-library-support-source-ml-329615197"></a>
### __ml_lib_versions

```ml
__ml_lib_versions
```


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/library_support_source.ml#L4)
