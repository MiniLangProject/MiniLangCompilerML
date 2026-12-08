# Native macOS ARM64 target

The `feature/macos-arm64` development branch adds an **experimental**, direct
`macos-arm64` target. It emits ARM64 machine instructions and a complete Mach-O
executable in-process. The compiler does not invoke Clang, LLVM, a system
assembler, a linker, or `codesign` to build this target.

This is the first scalar implementation, **not full language, runtime, or
standard-library parity** with the established x64 targets. Unsupported syntax
and unsupported compilation options are rejected. A valid generated image must
also be run and checked on Apple Silicon before treating a release as supported.
The self-hosted compiler still uses its existing x64 host runtime; this branch
cannot yet build the compiler itself or MiniPixels as macOS programs. Their
managed arrays, heap, GC and broader platform services need further work.

## Build and use

Build the updated self-hosted compiler with an existing Linux x64 compiler or
the Python reference implementation. The compiler host is independent of the
selected output target.

```sh
sh build.sh --compiler ../MiniLangCompilerPy/mlc_win64.py
./build/mlc_linux_x64 examples/macos_hello.ml build/hello-macos --target macos-arm64 -I .
./build/mlc_linux_x64 examples/macos_hello.ml2 build/hello-modern-macos --target macos-arm64 -I .
```

Copy `build/hello-macos` to an Apple-Silicon Mac and run it from Terminal. If the
transfer did not preserve permissions, run `chmod +x hello-macos` first. The
output is a macOS executable and cannot run directly on Linux or Windows.

Classic `.ml` and Modern `.ml2` syntax use the existing shared module loader and
frontend. Imports, include roots, and target conditionals are parsed before
native code generation. Target conditionals expose:

| Value | macOS ARM64 value |
| --- | --- |
| `TARGET_OS` | `"macos"` |
| `TARGET_ARCH` | `"arm64"` |
| `TARGET_ABI` | `"darwin"` |
| `TARGET_FORMAT` | `"macho"` |
| `POINTER_SIZE` | `8` |

## Current implementation

- Signed MiniLang integer scalars, booleans, UTF-8 string literals and `void`.
- Integer arithmetic, bit operations, comparisons, short-circuit conditions and
  floor division/remainder. Floating-point `/` is rejected.
- Variables, constants, module globals, numeric range loops, conditional and
  pre/post-test loops, `break` and `continue`.
- Direct user function calls, recursion, integer/boolean/string parameters,
  return values and independent stack frames. Named arguments and scalar literal
  defaults are supported; arguments beyond the eight register arguments use
  aligned stack storage. Untyped parameters are currently inferred as integer;
  annotate string and boolean parameters explicitly. Named arguments are
  evaluated in parameter declaration order, matching the established compiler.
  The initial outgoing argument frame is limited to 4080 bytes.
- Length-preserving strings, including embedded NUL bytes, printing, equality,
  `len` and `typeof`. Literal string concatenation is folded at compile time;
  dynamic string concatenation and allocation are pending.
- Top-level statements run before the conventional `main(args)` entry when it
  is present. `main` requires one unused, untyped `args` parameter. Accessing
  command line arguments requires the pending array runtime and is rejected.
- Native fatal paths preserve supported scalar error numbers/messages and
  source origins. Recoverable errors and exception propagation remain pending.
- Direct deterministic Mach-O construction, dynamic imports from
  `/usr/lib/libSystem.B.dylib`, position-independent addressing, 16 KiB segment
  layout, and an embedded SHA-256 ad-hoc code signature.

There is no managed allocation or GC in this first profile. Arrays, bytes,
objects/classes, closures, threads, async/iterators, exceptions/`try`, arbitrary
FFI, variadic function arguments, nonliteral defaults, inline assembly, and full `std`
coverage require subsequent work. An imported module is not automatically
supported merely because it was parsed: its executed initialization and reached
functions must fit the supported profile. Errors currently terminate through a
small native error path; recoverable error values are not implemented.

`--emit library`, `.mlo` object output/linking, executable packing, debugging,
assembly listings, profiling and managed-heap options are not supported for
this target yet. The driver reports an error instead of silently ignoring those
options. Project manifests can cache complete artifacts; the x64 native-function
fragment cache is not used. Frontend and code-generation diagnostics are checked
before the compiler writes the output. Existing Windows, Linux and MinUX
compilation paths are preserved.

The integer representation wraps at signed 61 bits. Numeric ranges are inclusive
in both directions, evaluate their bounds once, and use a fresh counter binding.
`div` rounds down and `%` follows the divisor's sign. Division by zero and negative
shift counts yield `void`; later operations follow the existing scalar error
rules. String lengths count UTF-8 bytes and preserve embedded NULs.

## Implementation boundaries

- `mlc/arm64.ml`: instruction encoding, labels and address fixups.
- `mlc/macho.ml`: image layout, loader metadata, imports and signature embedding.
- `mlc/macho_sha256.ml`: portable SHA-256 used by the image writer.
- `mlc/macos_scope.ml`: lexical binding resolution before native lowering.
- `mlc/macos_arm64.ml`: scalar frontend lowering and emitted Darwin runtime.
- `mlc/compiler.ml`: shared-source loading and target dispatch.

The local ad-hoc signature is independent of Developer ID signing and Apple
notarization for distribution. It does not assert publisher identity or make an
Internet-downloaded application automatically trusted by Gatekeeper.

## Validation and release boundary

The Python and MiniLang encoders and Mach-O writers have independent known-vector
and structure/hash checks. The native MiniLang compiler is bootstrapped and
executed on Linux x64 to cross-compile Mach-O files. The shared regression suite
runs existing Linux binaries as the language oracle and independently loads the
ARM64 output with ASLR, deliberately clobbered caller-saved registers, short
writes, stack-alignment checks and reserved-register checks.

The companion Python repository contains this shared suite. After building the
updated compiler, run from that repository:

```sh
MINILANG_MACOS_ML_COMPILER=../MiniLangCompilerML/build/mlc_linux_x64 \
  python3 tests/test_macos_arm64.py -v
python3 tests/test_macos_scope.py -v
```

The CLI and binary-format tests use Python's standard library. Instruction
execution tests additionally require the optional **test-only** `unicorn`
package on Linux x86-64. Neither compiler depends on Unicorn. The tests cover
integer/void semantics, lexical scopes, recursion, named and stack arguments,
Classic/Modern mixed imports, target macros, project caching, and preservation
of existing output on unsupported source/options.

`tests/arm64_probe.ml` and `tests/macho_probe.ml` can be built as Linux programs
with the native compiler. Set `MINILANG_ARM64_ML_PROBE` and `MLC_MACHO_PROBE` to
those executables when running the companion `test_arm64.py` and `test_macho.py`
suites to enable encoder/image byte parity. `tests/macos_backend_probe.ml`
exercises scalar Classic lowering directly; ordinary user builds and the shared
integration tests use the full compiler driver and module loader.

### Required check on a real Mac

**No native macOS execution has been verified in this development environment.**
Structural checks and CPU emulation cannot prove dyld startup, kernel/AMFI
signature acceptance, Gatekeeper behavior or real libSystem execution. The
writer records the macOS 11.0 ARM64 deployment baseline and no SDK version;
that metadata is not a compatibility test for every macOS version.

Copy both example outputs to an Apple-Silicon Mac and check them without
re-signing first, so that a signature defect cannot be hidden:

```sh
chmod +x hello-macos hello-modern-macos
file hello-macos
otool -L hello-macos
codesign --verify --strict --verbose=2 hello-macos
./hello-macos
./hello-modern-macos
```

Both examples should return status 0 and print:

```text
Hello from native MiniLang — Grüße!
55
-3
2
6
```

A successful Mac hardware run is required before promoting this development
target to a supported release. Developer ID signing and notarization for public
distribution remain separate from the embedded ad-hoc signature.
