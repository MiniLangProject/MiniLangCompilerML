# `mlc/shared_runtime.ml`

[Home](README.md) · [Files](Files.md)

Package: [`mlc.shared_runtime`](Package-mlc-shared-runtime-543271067.md)

Reachable from entry: **yes**

## Imports

- `mlc/asm.ml` as `a` → [mlc/asm.ml](File-mlc-asm-ml-1368648960.md)
- `mlc/data.ml` as `d` → [mlc/data.ml](File-mlc-data-ml-557434521.md)
- `mlc/tools.ml` as `t` → [mlc/tools.ml](File-mlc-tools-ml-988451276.md)
- `std/sort.ml` as `native_runtime_sort` → `std/sort.ml` — external dependency

## Declarations

<a id="function-function-mlc-shared-runtime-append-unique-function-append-unique-values-value-mlc-shared-runtime-ml-182273883"></a>
### _append_unique

```ml
function _append_unique(values, value)
```

Append a value to a list only when no equal entry exists yet.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `values` | `dynamic` | — | Existing list of entries. |
| `value` | `dynamic` | — | Candidate entry to append. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L100)

<a id="function-function-mlc-shared-runtime-contains-function-contains-values-value-mlc-shared-runtime-ml-766542819"></a>
### _contains

```ml
function _contains(values, value)
```

Report whether a list already contains an equal entry.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `values` | `dynamic` | — | List to search. |
| `value` | `dynamic` | — | Entry to look for. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L155)

<a id="function-function-mlc-shared-runtime-emit-module-init-function-emit-module-init-state-mlc-shared-runtime-ml-572212425"></a>
### _emit_module_init

```ml
function _emit_module_init(state)
```

Emit the module initializer that runs __ml_entry once and caches success or error state.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the initializer code. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L471)

<a id="function-function-mlc-shared-runtime-ensure-data-function-ensure-data-state-label-value-0-mlc-shared-runtime-ml-1562868045"></a>
### _ensure_data

```ml
function _ensure_data(state, label, value = 0)
```

Add an eight-byte-aligned u64 entry for a label unless it already exists.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state whose data section is extended. |
| `label` | `dynamic` | — | Data label to guarantee. |
| `value` | `dynamic` | <code>0</code> | Initial u64 payload written for a new entry. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L144)

<a id="function-function-mlc-shared-runtime-error-function-error-state-label-message-number-1981-mlc-shared-runtime-ml-795242033"></a>
### _error

```ml
function _error(state, label, message, number = 1981)
```

Emit code that builds a runtime error constant from a message string and error number.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the error construction. |
| `label` | `dynamic` | — | Read-only label of the message string. |
| `message` | `dynamic` | — | Text stored with the error. |
| `number` | `dynamic` | <code>1981</code> | Error number loaded into rcx. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L460)

<a id="function-function-mlc-shared-runtime-heap-flag-function-heap-flag-state-name-mlc-shared-runtime-ml-1119498212"></a>
### _heap_flag

```ml
function _heap_flag(state, name)
```

Read one boolean heap configuration option from the compilation state.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state holding the heap configuration array. |
| `name` | `dynamic` | — | Option name to look for. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L60)

<a id="function-function-mlc-shared-runtime-pairs-function-pairs-values-mlc-shared-runtime-ml-696290458"></a>
### _pairs

```ml
function _pairs(values)
```

Normalize fastmap, array, or record entries into plain key/value pairs.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `values` | `dynamic` | — | Container whose entries should be normalized. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L109)

<a id="function-function-mlc-shared-runtime-private-function-private-name-mlc-shared-runtime-ml-646986937"></a>
### _private

```ml
function _private(name)
```

Recognize compiler-generated helper names that stay out of the module symbol table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `name` | `dynamic` | — | Function or binding name to classify. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L93)

<a id="function-function-mlc-shared-runtime-put-u64-function-put-u64-data-offset-value-mlc-shared-runtime-ml-2135356490"></a>
### _put_u64

```ml
function _put_u64(data, offset, value)
```

Write the eight little-endian bytes of a u64 into a raw data buffer.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `data` | `dynamic` | — | Raw buffer receiving the encoded value. |
| `offset` | `dynamic` | — | Byte offset of the write. |
| `value` | `dynamic` | — | Integer to encode into eight bytes. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L322)

<a id="function-function-mlc-shared-runtime-record-less-function-record-less-left-right-mlc-shared-runtime-ml-113142817"></a>
### _record_less

```ml
function _record_less(left, right)
```

Order two symbol records by the bytes of their keys, shorter first on ties.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `left` | `dynamic` | — | First record whose key drives the comparison. |
| `right` | `dynamic` | — | Second record whose key drives the comparison. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L126)

<a id="function-function-mlc-shared-runtime-slot-function-slot-key-mlc-shared-runtime-ml-1523898129"></a>
### _slot

```ml
function _slot(key)
```

Build the address-slot label for one symbol key from its hex-encoded bytes.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `key` | `dynamic` | — | Symbol key that identifies the slot. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L87)

<a id="function-function-mlc-shared-runtime-starts-function-starts-text-prefix-mlc-shared-runtime-ml-549582605"></a>
### _starts

```ml
function _starts(text, prefix)
```

Test whether a string begins with a given prefix.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `text` | `dynamic` | — | String to inspect. |
| `prefix` | `dynamic` | — | Required leading substring. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L80)

<a id="constant-constant-mlc-shared-runtime-attached-const-attached-ml-native-attached-host-mlc-shared-runtime-ml-565651036"></a>
### ATTACHED

```ml
const ATTACHED = "ml_native_attached_host"
```

Label of the pointer to the host runtime currently attached to this module.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L32)

<a id="constant-constant-mlc-shared-runtime-bind-label-const-bind-label-ml-native-bind-descriptor-mlc-shared-runtime-ml-1148886466"></a>
### BIND_LABEL

```ml
const BIND_LABEL = "ml_native_bind_descriptor"
```

Host helper that validates a descriptor and binds it to a host runtime.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L38)

<a id="function-function-mlc-shared-runtime-config-bits-function-config-bits-state-mlc-shared-runtime-ml-980202123"></a>
### config_bits

```ml
function config_bits(state)
```

Encode the concurrent-GC and lock-profiling heap flags into the descriptor configuration word.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state whose heap configuration is encoded. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L70)

<a id="constant-constant-mlc-shared-runtime-descriptor-const-descriptor-ml-native-descriptor-mlc-shared-runtime-ml-809284342"></a>
### DESCRIPTOR

```ml
const DESCRIPTOR = "ml_native_descriptor"
```

Label of the module's fixed-layout descriptor record.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L30)

<a id="constant-constant-mlc-shared-runtime-dynamic-head-const-dynamic-head-ml-native-dynamic-head-mlc-shared-runtime-ml-201886935"></a>
### DYNAMIC_HEAD

```ml
const DYNAMIC_HEAD = "ml_native_dynamic_head"
```

Head of the chain describing dynamically registered modules.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L46)

<a id="constant-constant-mlc-shared-runtime-dynamic-lookup-const-dynamic-lookup-ml-native-lookup-dynamic-mlc-shared-runtime-ml-1601289615"></a>
### DYNAMIC_LOOKUP

```ml
const DYNAMIC_LOOKUP = "ml_native_lookup_dynamic"
```

Host helper that resolves a type ID inside a dynamic module range.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L50)

<a id="constant-constant-mlc-shared-runtime-dynamic-record-const-dynamic-record-ml-native-dynamic-record-mlc-shared-runtime-ml-1260397124"></a>
### DYNAMIC_RECORD

```ml
const DYNAMIC_RECORD = "ml_native_dynamic_record"
```

Label of the dispatch record exported for dynamic bindings.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L48)

<a id="constant-constant-mlc-shared-runtime-dynamic-type-first-const-dynamic-type-first-1073741824-mlc-shared-runtime-ml-1296570572"></a>
### DYNAMIC_TYPE_FIRST

```ml
const DYNAMIC_TYPE_FIRST = 1073741824
```

First type ID reserved for dynamically bound modules.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L42)

<a id="constant-constant-mlc-shared-runtime-dynamic-type-limit-const-dynamic-type-limit-1610612736-mlc-shared-runtime-ml-294188024"></a>
### DYNAMIC_TYPE_LIMIT

```ml
const DYNAMIC_TYPE_LIMIT = 1610612736
```

Exclusive upper bound of the dynamic type ID range.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L44)

<a id="function-function-mlc-shared-runtime-emit-dynamic-lookup-function-emit-dynamic-lookup-state-key-type-register-mlc-shared-runtime-ml-1584318942"></a>
### emit_dynamic_lookup

```ml
function emit_dynamic_lookup(state, key, type_register)
```

Emit a dynamic type resolution call for one symbol key through the host lookup helper.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the emitted instructions. |
| `key` | `dynamic` | — | Symbol key to resolve dynamically. |
| `type_register` | `dynamic` | — | Register holding the caller's type identifier. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L178)

<a id="function-function-mlc-shared-runtime-emit-host-attach-function-emit-host-attach-state-descriptor-import-label-expected-crc32-expected-crc32c-host-table-label-mlc-shared-runtime-ml-562178592"></a>
### emit_host_attach

```ml
function emit_host_attach(state, descriptor_import_label, expected_crc32, expected_crc32c, host_table_label)
```

Emit the sequence that fetches a descriptor and binds it to the host symbol table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the attach sequence. |
| `descriptor_import_label` | `dynamic` | — | Import label calling the module's descriptor getter. |
| `expected_crc32` | `dynamic` | — | CRC32 the module API must present. |
| `expected_crc32c` | `dynamic` | — | CRC32C the module API must present. |
| `host_table_label` | `dynamic` | — | Label of the host symbol table. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L532)

<a id="function-function-mlc-shared-runtime-emit-host-helpers-function-emit-host-helpers-state-mlc-shared-runtime-ml-2110439829"></a>
### emit_host_helpers

```ml
function emit_host_helpers(state)
```

Emit the host-side symbol lookup and descriptor binding helpers once per compilation.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the helper code. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L554)

<a id="function-function-mlc-shared-runtime-emit-host-init-function-emit-host-init-state-descriptor-import-label-mlc-shared-runtime-ml-1358882783"></a>
### emit_host_init

```ml
function emit_host_init(state, descriptor_import_label)
```

Emit the call that fetches and invokes the descriptor's initialization entry.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the initialization call. |
| `descriptor_import_label` | `dynamic` | — | Import label calling the module's descriptor getter. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L545)

<a id="function-function-mlc-shared-runtime-emit-lookup-function-emit-lookup-state-table-label-key-mlc-shared-runtime-ml-92993437"></a>
### emit_lookup

```ml
function emit_lookup(state, table_label, key)
```

Emit a symbol-table lookup call for one key against the given table.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the emitted instructions. |
| `table_label` | `dynamic` | — | Label of the symbol table to search. |
| `key` | `dynamic` | — | Symbol key to look up. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L515)

<a id="function-function-mlc-shared-runtime-emit-symbol-table-function-emit-symbol-table-state-label-records-mlc-shared-runtime-ml-973370503"></a>
### emit_symbol_table

```ml
function emit_symbol_table(state, label, records)
```

Emit a symbol table of 16-byte key/address records under one label.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state receiving the data section. |
| `label` | `dynamic` | — | Label of the emitted table. |
| `records` | `dynamic` | — | Symbol records to serialize. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L334)

<a id="function-function-mlc-shared-runtime-finalize-module-function-finalize-module-state-mlc-shared-runtime-ml-1696884611"></a>
### finalize_module

```ml
function finalize_module(state)
```

Emit the finished module descriptor with input, output, and root tables plus its getter export.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state finalized into a native module. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L358)

<a id="constant-constant-mlc-shared-runtime-init-label-const-init-label-ml-native-initialize-mlc-shared-runtime-ml-118179015"></a>
### INIT_LABEL

```ml
const INIT_LABEL = "ml_native_initialize"
```

Label of the generated one-time module initializer entry.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L40)

<a id="constant-constant-mlc-shared-runtime-lookup-label-const-lookup-label-ml-native-lookup-symbol-mlc-shared-runtime-ml-1062342210"></a>
### LOOKUP_LABEL

```ml
const LOOKUP_LABEL = "ml_native_lookup_symbol"
```

Host helper that resolves a symbol key inside a symbol table.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L36)

<a id="constant-constant-mlc-shared-runtime-magic-const-magic-21757472193923414-mlc-shared-runtime-ml-933534566"></a>
### MAGIC

```ml
const MAGIC = 21757472193923414
```

Magic word written at the start of the 96-byte native module descriptor.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L26)

- [mlc.shared_runtime.ModuleConfig](Type-mlc-shared-runtime-moduleconfig-45269001.md) — struct
<a id="function-function-mlc-shared-runtime-prepare-host-function-prepare-host-state-mlc-shared-runtime-ml-857212373"></a>
### prepare_host

```ml
function prepare_host(state)
```

Switch the compilation to host mode and mark every supported runtime helper as used.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state to update. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L164)

<a id="function-function-mlc-shared-runtime-prepare-module-function-prepare-module-state-config-probe-void-mlc-shared-runtime-ml-990722264"></a>
### prepare_module

```ml
function prepare_module(state, config, probe = void)
```

Enter module export mode by merging file maps and classifying symbol records into data and call slots.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state to switch into module mode. |
| `config` | `dynamic` | — | Module configuration describing the descriptor identity. |
| `probe` | `dynamic` | <code>void</code> | Probe state whose inherited file map is merged; ignored unless a struct. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L270)

<a id="constant-constant-mlc-shared-runtime-roots-head-const-roots-head-ml-native-roots-head-mlc-shared-runtime-ml-2056141103"></a>
### ROOTS_HEAD

```ml
const ROOTS_HEAD = "ml_native_roots_head"
```

Head of the chain through which modules publish GC root blocks.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L34)

<a id="function-function-mlc-shared-runtime-runtime-helpers-function-runtime-helpers-mlc-shared-runtime-ml-1222067960"></a>
### runtime_helpers

```ml
function runtime_helpers()
```

List every runtime helper entry name that a shared module may bind to.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L53)

<a id="function-function-mlc-shared-runtime-supported-runtime-helpers-function-supported-runtime-helpers-state-mlc-shared-runtime-ml-268714379"></a>
### supported_runtime_helpers

```ml
function supported_runtime_helpers(state)
```

Filter the runtime helper list down to the helpers enabled by the heap configuration.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state whose heap configuration selects helpers. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L797)

<a id="function-function-mlc-shared-runtime-symbol-records-function-symbol-records-state-mlc-shared-runtime-ml-1753921877"></a>
### symbol_records

```ml
function symbol_records(state)
```

Collect bindable data, function, type, and initialization symbols into sorted table records.

| Parameter | Type | Default | Description |
| --- | --- | --- | --- |
| `state` | `dynamic` | — | Compiler state to scan for exported symbols. |


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L191)

<a id="constant-constant-mlc-shared-runtime-version-const-version-1-mlc-shared-runtime-ml-334791022"></a>
### VERSION

```ml
const VERSION = 1
```

Descriptor format version accepted by the host binder.


[View source](https://github.com/MiniLangProject/MiniLangCompilerML/blob/main/mlc/shared_runtime.ml#L28)
