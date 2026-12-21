# MiniLang Compiler 1.3.23

Release date: 2026-12-09.

## User methods and native Thread methods

Version 1.3.22 selected the native Thread member path from a method's spelling
before considering its receiver. A user-defined `Status(id, mode, value)` could
therefore fail compilation with a Thread arity error. User methods such as
`Stop()` and `Close()` could also be sent to the wrong runtime helper. Generated
semantic adapters made this visible when building otherwise valid native
libraries.

Version 1.3.23 checks the runtime `OBJ_THREAD` header before applying a Thread
signature or invoking a Thread helper. Other receivers use ordinary user-member
dispatch. This covers `Start`, `Stop`, `Join`, `Status`, `IsAlive`, `Id`,
`LogicalId`, `SetLogicalId`, `Result` and `Close`.

The receiver and explicit arguments are evaluated once, from left to right, and
remain GC roots while dispatch falls back. Statically known user types retain
normal named and default argument handling. Native Thread lifecycle, logical ID,
result and timeout behavior remain in the existing helpers; invalid Thread
arity is reported after the receiver has been identified.

The native library format and runtime ABI are unchanged. Rebuild affected code
with 1.3.23 so that its generated member calls and semantic adapters include the
correction. Public application interfaces do not need to be renamed.

## Validation

`tests/check_thread_method_dispatch.py` builds a separate library, hides its
source before compiling consumers, and checks calls in both directions. Its
MiniLang fixture contains 38 assertions covering all ten colliding names,
application-defined receiver types, mixed Thread/user dispatch, named/default
calls, exactly-once evaluation across GC, invalid Thread arity, and void and
non-object receivers.

The Linux validation matrix executes both compiler source builds and all four
Python/native library-producer and application-consumer combinations. The same
source, DLL and application combinations are cross-compiled for Windows x64.
Windows execution is not claimed. The existing `tests/thread_features.ml`
runtime regression also passes on Linux.

Run the focused matrix from this checkout after rebuilding the compiler:

```sh
python3 tests/check_thread_method_dispatch.py \
  --native build/mlc_linux_x64 --cross-windows
```

The release is a focused compiler correction. It adds no language syntax and
does not extend native window-system or GUI runtime support.
