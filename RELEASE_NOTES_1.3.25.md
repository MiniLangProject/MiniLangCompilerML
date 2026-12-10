# MiniLang 1.3.25 — native extern package identity

Both compiler CLIs and the `MINILANG_VERSION` conditional compilation constant
report **1.3.25**. The native metadata format and shared runtime ABI versions
remain unchanged.

## Native FFI declarations retain their package

The Python compiler now preserves synthetic `<native:...>` module identities
while collecting extern signatures and struct layouts. Treating those identities
as filesystem paths lost their package mapping and incorrectly made declarations
such as `std._linux_fs._open` and `std.io.file._open` collide.

The self-hosted compiler already preserved these identities in its path cache.
Its signature collector now also qualifies non-scalar struct parameter types
with the declaration's package and namespace, matching the Python compiler.
Explicitly qualified types and primitive ABI spellings are unchanged. Real
duplicate externs and function/extern name conflicts are rejected using fully
qualified names, and both compilation pipelines report those errors.

## Identical scratch operands in native metadata

Both self-hosted syntax parsers now create ASM scratch initializers as `Num(0)`.
The old `Int` leaf name was not part of the compact AST schema and produced a
missing node. This made full-body native content identities differ from the
reference compiler even when the source and public interface were identical,
including the Linux helpers in `std.time`. The correction retains full content
compatibility validation and uses the same canonical AST node in both dialects.

## Regression coverage

`tests/native_extern_packages.ml` uses the real self-hosted parser and the native
metadata projection/restoration code, then checks the signature and layout
collectors. It covers distinct packages, nested namespaces, struct parameter
qualification, unchanged scalars, global declarations, opaque native identities,
duplicate externs/structs and both orders of function/extern conflicts. The
corresponding Python collector regression is
`tests/test_native_extern_packages.py` in the reference repository.

Release verification and the exact binary hashes are recorded separately after
the final builds. Cross-compilation and native execution are reported separately.
No compatibility check is disabled to make differing compiler outputs agree.
