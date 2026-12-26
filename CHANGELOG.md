# Changelog

All notable changes to the MiniLang compiler are documented here.

## Unreleased

## 1.3.49 - 2026-12-26

- Reserve the Windows executable callback TLS slot in the same code-generation
  phase in both compilers. This aligns its placement relative to module
  initialization guards and restores byte parity for the language-extensions
  regression.

## 1.3.48 - 2026-12-26

- Add portable directory creation, file metadata, temporary files, and
  buffered sequential readers.
- Add direct child processes with separate output streams, timed TCP
  connections, URL helpers, and an HTTP/HTTPS client.
- Add UTF-8 scalar operations, DEFLATE, zlib, gzip, and ZIP reading.
- Add CLI option parsing, CSV, TOML, RFC 3339 timestamps, and logging.

## 1.3.47 - 2026-12-26

- Support public method overloads in Classic and Modern syntax, including
  inheritance, `override`, `super`, and native library calls.

## 1.3.46 - 2026-12-25

- Restore the executable runtime context for Windows callbacks from DLLs.
  Allocations and thread registration stay in the owning managed heap.


## 1.3.45 - 2026-12-24

- Keep Windows FFI UTF-16 argument buffers private to each call.
- Fix ASCII digit, letter and alphanumeric checks in `std.string`.


## 1.3.44 - 2026-12-24

- Fix direct floating-point output from `print` on Windows and Linux.
  Immediate and boxed floats use the same formatting as `str()`.

## 1.3.43 - 2026-12-24

- Preserve large floating-point results in constant folding and at runtime.
- Encode IEEE-754 constants directly, including subnormal values.
- Accept decimal exponents in Classic and Modern source.

## 1.3.42 - 2026-12-24

- Add typed calls through native function addresses and typed callbacks for
  Windows and Linux x64 in Classic and Modern.

## 1.3.41 - 2026-12-24

- Add overloaded class-named constructors in Classic and Modern, including
  access modifiers, delegation, named arguments and dynamic dispatch.
- Supply automatic defaults for primitive, optional and untyped fields in
  class-named constructors and existing `init` methods.
- Preserve constructor execution and access checks when optimizing field reads.

## 1.3.40 - 2026-12-22

- Resolve executable byte differences caused by inconsistent source locations
  in generated iterator code, explicit `super` calls, and safe member access
  and calls.
- Preserve source locations in type diagnostics for lazy `yield` expressions.

## 1.3.39 - 2026-12-20

- Correct packed-array method dispatch in namespace-only files.
- Resolve compiler-inserted legacy type checks against the root validator
  and preserve namespace lookup for explicit `typeof` calls.
- Respect lexical `toFloat` calls and infer builtin return types only for
  calls that resolve to the builtin.

## 1.3.38 - 2026-12-20

- Validate Linux shared-object layout and relocation bounds before packing,
  clear stale ELF section offsets in packed images and terminate all threads
  when the decompression stub fails.
- Bound Linux float formatting and handle multibyte decimal separators.
- Cache debug line indexes in the Python backend, preserve LF in shell
  scripts for WSL and correct three Python test expectations.

## 1.3.37 - 2026-12-20

- Pack Linux x64 shared objects with the built-in packer. `--emit library
  --target linux-x64 --pack`, `--pack-exe lib.so` and `--unpack-exe` work like
  their executable counterparts. The stub runs as `DT_INIT`, unpacks the code
  in place and returns to the dynamic loader, so exports, dependency metadata
  and the normal library search path stay unchanged.
- Pack shared objects without moving segments: the executable segment becomes a
  zero-filled hole, the following content is compacted, and the stub, compressed
  code and a copied dynamic table are appended behind it. A checked `PT_NULL`
  marker restores the exact original bytes. PIE images, libraries with entry
  code, text relocations or RELR are rejected instead of packed unsafely.
- Add seven shared-object unit tests and extend `tests/check_native_packing.py`
  with a shared-object matrix across both compilers (byte parity, exact
  restoration, consumer execution, corruption rejection). The Python unified
  suite and the self-hosted Linux section gain packing/restoring/loading gates.

## 1.3.36 - 2026-12-18

- Keep the fixed-width fields of binary structs when decoding library metadata.
  1.3.35 normalized every `field_types` entry, so importing a library that used
  the `std.bytes` float accessors failed with `binary struct
  std.bytes._CarrierF32: unsupported or optional field type
  '__ml_native_number'`. Function contracts, type guards and declared local
  types are normalized again, matching the emit side and the self-hosted
  compiler.
- Add the `library imports keep binary struct field layouts` regression to the
  Python unified suite.

## 1.3.35 - 2026-12-18

- Format Linux x64 doubles exactly like the Windows CRT. The runtime imports
  `snprintf`, rounds 17 digits to 15 with the Windows discriminator and lays out
  the shortest form itself (`100.`, `1.e+015`, `123456789012345`, `-0.`,
  `1.#QNAN`, `-1.#IND`). All 9,103 recorded Windows cases match.
- Bind Windows `RtlMoveMemory` as `returns void` in `std.bytes`, `std.memory`,
  `std._native_memory` and `std.concurrent.shared_value`. The 1.3.34 `returns
  ptr` declarations conflicted with the compiler's own `void` helper, so every
  `--emit library` build importing `std.bytes` failed with an incompatible ABI
  signature.
- Fix self-hosted `async`/`await` compilation: dead-function pruning tried to
  read the synthetic source name `__ml_generated__` and aborted the compile. The
  pass now bails out conservatively for missing sources, like the Python
  compiler.
- Add `std.math.vector` and `std.math.matrix` with shared helpers in
  `std.math._linear`: vector arithmetic, dot/cross/norms, matrix arithmetic,
  transpose, determinant, solve and inverse. Documented in
  `docs/LINEAR_ALGEBRA.md`.
- Add `tests/std_library_abi.ml2` as a unified-suite gate that emits libraries
  for `windows-x64` and `linux-x64` from a consumer importing `std.bytes`,
  `std.memory` and `std.concurrent.shared_value`.
- Extend `tests/linux_float_format.ml` to the full formatting contract and pin
  the refreshed Linux runtime blob (2,639 bytes, 96 labels, four `FF 15` patch
  sites including the new `snprintf` thunk) in `scripts/run_tests.ps1`.

## 1.3.34 - 2026-12-18

- Add 64-bit word and IEEE-754 access to `std.bytes`: `readU64LE`, `readU64BE`,
  `writeU64LE`, `writeU64BE`, `readU64Parts`, `writeU64Parts`,
  `readI64LE`/`readI64BE`/`writeI64LE`/`writeI64BE` and
  `readF32LE`/`readF32BE`/`readF64LE`/`readF64BE` with the matching writers.
  Floats are transported through `binary struct` carriers, so their bit pattern
  survives every magnitude.
- Add `std.memory.readNative` and `std.memory.writeNative` for copying between
  native addresses and managed bytes through `RtlMoveMemory`/`memmove`, with
  range validation before any memory access.
- Add `std.json`: RFC 8259 `parse`, `tryParse`, `stringify`,
  `stringifyPretty`, `get`, `escape` and `typeName`. Numbers are converted
  through `bigint` arithmetic and the IEEE-754 bit pattern, so parsing is
  correctly rounded over the whole double range and rendering emits the shortest
  digit string that reparses to the same bits.
- Add process capture to `std.process`: `exec`, `capture`, `captureOut` return
  a `CaptureResult` with exit code, standard output and standard error, and
  `where` resolves executables through `PATH`/`PATHEXT`.
- Add IPv6 and readiness polling to `std.net`: `parseIPv6`, `formatIPv6`,
  `resolveAddress` and `pollSockets` (RFC 4291/RFC 5952 text form, system
  resolver, `WSAPoll`/`poll(2)`).
- Add `std.crypto.aes_ctr` (AES-128/192/256 CTR via an AES-ECB keystream,
  because CNG has no CTR chaining mode) and `std.crypto.chacha20poly1305`
  (RFC 8439 in MiniLang).
- Add `std.crypto.ed25519.keyPair`, `publicKeyFromSeed` and `sign` (portable
  RFC 8032 on Windows, OpenSSL raw keys on Linux) and
  `std.crypto.rsa.generateKeyPair`, `signPkcs1`, `signPss` (keys from CNG or
  OpenSSL, signatures computed in MiniLang with `std.math.bigint`).
- Complete MiniDoc documentation for the compiler and the standard library and
  record the MiniDoc 0.5.0 limitation for visibility-modified class methods in
  `COMPILER_PARITY.md`.
- Document the new byte, memory, process, networking and crypto surfaces in
  `docs/PLATFORM_SERVICES.md`.

## 1.3.33 - 2026-12-18

- Make `import ... as <alias>` file-local in both compilers. Two files may
  reuse the same alias for different packages, an alias declared in an imported
  file is no longer visible to its importers, and a duplicate alias inside one
  file still fails with `refers to multiple packages ... in this file`.
- Fix `std._native_memory._copy` to declare `ptr` parameters so that importing
  `std.net` together with `std.memory` no longer reports an incompatible ABI
  signature for `RtlMoveMemory`.
- Add SHA-512, HMAC-SHA-512 and HKDF-SHA-512 to `std.crypto`, plus
  `RtlZeroMemory`/`explicit_bzero`-backed `secureZero`.
- Add ECDSA P-256 key generation and signing (`std.crypto.ecdsa_p256`
  `generateKeyPair`, `sign`, `signDigest`, `verifyDigest`) on CNG and OpenSSL.
- Add `std.crypto.rsa` with PKCS#1 v1.5 and PSS verification over raw big-endian
  modulus/exponent keys for SHA-256/384/512.
- Add `std.crypto.ed25519.verify` (RFC 8032): OpenSSL EVP on Linux, portable
  RFC 8032 verification on Windows because CNG has no Ed25519 provider.
- MinUX keeps the existing mbedTLS primitives and gains SHA-512 from the rebuilt
  `native/minux/crypto.c`; P-256 keygen/signing, RSA and Ed25519 report an
  unsupported target there instead of failing silently.

## 1.3.32 - 2026-12-16

- Add Windows x64 X.509 inspection, offline validation against a supplied root,
  ephemeral PKCS#12 RSA identities and RSASSA-PKCS1-v1_5/SHA-256 signatures.
- Extend `std.net` with IPv4 name resolution and interface enumeration on
  Windows and Linux, UDP socket options, address binding, local port queries
  and nonblocking receive status.
- Treat Windows UDP send and receive results as signed 32-bit values so Winsock
  failures propagate as errors.

## 1.3.31 - 2026-12-16

- Add elliptic-curve group arithmetic and finite-field operations under `std.math.ec`.
- Support general Weierstrass curves and direct constructors for short Weierstrass,
  Montgomery and twisted Edwards models.
- Include 81 named parameter sets and regression tests for custom curves,
  independent scalar multiplication vectors and generator orders.

## 1.3.30 - 2026-12-16

- Add signed arbitrary-precision integers and modular arithmetic in `std.math.bigint`.
- Use linear-time algorithms for embedded resource enumeration, large result lists, and worst-case substring searches.
- Rebuild hash maps at high occupied load and limit quicksort to `O(n log n)` in the worst case.
- Track active thread-pool listeners directly and preallocate test cases in generated `mltest` runners.

## 1.3.29 - 2026-12-13

- Add optional Windows version resources to project executables via `[metadata]`.
- Match DWARF output between the Python and self-hosted compilers.
- Check byte parity for project metadata, binary layouts and debug builds.

## 1.3.28 - 2026-12-12

- Emit PE base relocations for Windows executables and enable dynamic rebasing.
- Support Windows DLLs, resources, icons and native module metadata with the
  built-in packer. Preserve existing export and import addresses.
- Keep generated native source names independent of the working directory.
- Avoid an import alias collision between TLS and reflection. Exclude
  unsupported directory discovery code on MinUX.

## 1.3.27 - 2026-12-12

- Embed named files from the project manifest in unpacked PE and ELF images.
- Enumerate and read resources without loading the image. Include resource
  contents in project cache fingerprints while preserving the native ABI.
- Include the relocation-safe native method dispatch fixes added since 1.3.26.

## 1.3.26 - 2026-12-11

- Discover, validate and load native plugins built after their host.
- Construct dynamic classes and dispatch inherited interface methods through
  the host runtime. Read and write plugin properties using ordinary member syntax.
- Close deferred plugins before attachment and close loader handles after
  attachment while issued objects and callbacks remain valid.
- Add typed auto-properties, events and function attributes to Classic and
  Modern, including native declaration metadata.

## 1.3.25 - 2026-12-10

- Preserve native module package identities when collecting FFI declarations.
  The reference compiler no longer treats synthetic module names as disk paths.
- Qualify self-hosted extern struct parameter types with their declaration's
  package and namespace. Preserve scalars and explicitly qualified types.
- Reject real duplicate extern declarations and function/extern conflicts in
  the self-hosted collector, with error propagation through both pipelines.
- Represent Classic and Modern ASM scratch initializers as `Num(0)` instead
  of an unknown compact AST kind, preserving full-body native content identities.
- Add source and restored-native-interface collector regressions. See the
  [1.3.25 release notes](RELEASE_NOTES_1.3.25.md) for the correction and scope.

- Match native-library support, semantic-adapter debug metadata, initializer
  guards and initializer error returns to the reference code stream.
- Emit binary-struct GC dispatch and pointer saves only where required, while
  preserving reference tracing; align binary-field conversion diagnostics.
- Preserve imported global values instead of emitting metadata placeholders;
  align persistent library data allocation and ELF dynamic-tag ordering.
- Stop Python disabled-reference-counting emitters after their return stubs.
- Preserve the inlined callee identity for native semantic dispatch inside
  generated library wrappers, including standard-library imports.
- Cover both CLI entry paths, full native-library images, mixed producers,
  binary-layout collection and rejected field assignments with regressions.

## 1.3.24 - 2026-12-09

- Declare Windows `RtlMoveMemory` as returning `void` in generated library
  support and native compiler utilities. Retain Linux `memmove`'s pointer
  return, so correct application extern declarations no longer conflict.
- Preserve ordinary field and parameter name arrays in the self-hosted
  compiler's native metadata traversal. Names such as `node`, `x`, `y` must
  remain data when computing content identities and declaration contracts.
- Add focused source-free regressions for platform copy signatures and
  tag-shaped names, covering both compiler directions on Linux and Windows.
  Linux execution, Windows cross-compilation and the observed mixed-compiler
  source-identity limitation are distinguished in the
  [1.3.24 release notes](RELEASE_NOTES_1.3.24.md).

## 1.3.23 - 2026-12-09

- Dispatch user-defined methods named `Status`, `Stop`, `Close` and the other
  native Thread methods through their actual receiver type, including generated
  semantic adapters for imported DLLs/SOs. Check Thread signatures only after
  identifying a native Thread receiver.
- Preserve exactly-once, left-to-right evaluation and GC roots while falling
  back to ordinary member dispatch. Retain named/default arguments for known
  user types and the existing Thread lifecycle and timeout checks.
- Add source and source-free cross-compiler regressions covering all ten names,
  application-defined types, mixed Thread/user receivers and invalid receivers.
  Linux execution and Windows cross-compilation are reported separately in the
  [1.3.23 release notes](RELEASE_NOTES_1.3.23.md).

## 1.3.22 - 2026-12-09

- Build full-runtime Windows/Linux libraries with normal MiniLang function
  bodies, managed values, recursion, imports, closures, async and iterators.
  Keep `--emit library` and add `win-lib` / `linux-lib` target aliases.
- Resolve compiled MiniLang DLLs/SOs through ordinary imports using embedded,
  versioned declaration metadata. Deploy transitive native dependencies beside
  the application and preserve replacement between process runs.
- Share heap, globals, type identities, object/interface dispatch and GC roots
  across the application and attached libraries; initialize each module once.
  Preserve typed global contracts and application-defined type dispatch.
- Validate interface/runtime compatibility and required native bindings. Track
  native dependencies in project caches and restore deployment copies on hits.
- Preserve explicit `extern` declarations and the standalone C ABI; generate
  headers, expose managed handles and support foreign-thread/re-entrant calls.
  Protect the lifetime of attached shared-runtime dependency graphs.
- Add source-free cross-compiler import, replacement, semantic, cache, C ABI,
  lifecycle and metadata regressions. See `docs/NATIVE_LIBRARIES.md` and the
  1.3.22 release notes for platform scope and compatibility requirements.

## 1.3.21 - 2026-12-08

- Add three-clause Modern `for (init; condition; update)` alongside range-for,
  with ordered initializer/update lists, optional clauses and correct updates
  after `continue`. Add variable-only `++`/`--` statements; preserve MiniLang
  binding contracts, truthiness, arithmetic, errors and iterator behavior.
- Keep Modern loop headers on one line in `mlfmt`; cover loop control flow,
  lazy iterators and cached/mixed-module builds with shared regressions.
- Add MiniLang Modern (`.ml2`) alongside Classic (`.ml`): C/Java-style braces,
  semicolons, type-first declarations, symbolic logical operators, range-for,
  foreach, named arguments and the full existing language feature set.
- Parse both dialects into the shared AST and reuse MiniLang's contracts,
  lowerers, name resolution and backends. Preserve original Modern source
  positions and reject `new` targets that do not resolve to struct/class types.
- Add per-entry `--syntax`, mixed-dialect imports with ambiguity diagnostics,
  project discovery, dialect-aware caches, library parsing and keep-going checks.
- Add Modern formatting and test discovery, paired runtime regressions and
  parser parity checks. See `docs/ML2.md` for syntax and local verification.

## 1.3.20 - 2026-12-02

- Add named `std.memory.Space` regions with graph copying, direct byte loading,
  global lookup, read-only sealing, bulk release and relocatable snapshots.
- Add `binary struct` and `binary class` layouts with checked scalar fields and
  traced `bytes`, `string` and array references, including typed arrays.
- Add `--emit library` for separately compiled shared libraries on Windows,
  Linux and MinUX, with tested native callers and Python/native byte parity.

## 1.3.19 - 2026-12-01

- Maintain an allocation-aware index of central free ranges for the Windows x64
  concurrent collector. Copying that index shortens the snapshot monitor hold.
- After the root handshake, coalesce smaller old free ranges outside the heap
  monitor and publish them in short batches. Keep blocks of at least 64 KiB
  immediately available to mutators.
- Preserve the heap footprint in the Q3DM4 replay while reducing measured
  allocation waits. The collector still uses root handshakes and its first
  index-seeding cycle can pause managed threads.

## 1.3.18 - 2026-12-01

- Add opt-in `--gc-lock-profile` for Windows concurrent GC, with independent
  allocation-free `gc_lock_stat(index)` readings for main-thread allocation
  monitor acquisition and collector start/completion critical sections.

## 1.3.17 - 2026-12-01

- Add opt-in DWARF function, source-line and stack-frame records to Windows and
  Linux programs produced by the Python and self-hosted compilers.
- Generate matching Windows PDBs with `--debug-info --pdb` through the MSVC x64
  linker. Add staged compiler debug builds and a debugging guide.
- Preserve normal release code generation when debug flags are absent.

## 1.3.16 - 2026-12-01

- Prepare the concurrent collector's free-range exclusion snapshot and clear
  its mark bitmap before the initial global root handshake. Private TLAB
  allocations can continue; central allocations still wait for the heap monitor.
- Publish reclaimed free ranges under the heap monitor without a global
  world-stop handshake. Root capture, mark termination and weak-context cleanup
  still use short cooperative pauses.
- Skip already marked objects before reading their headers during tracing and
  use `REP MOVSQ` for large forward-overlapping native copies.
- Add targeted pause, mark-throughput and copy benchmarks and tagged-reference
  copy regression coverage.

## 1.3.15 - 2026-11-30

- Add opt-in `gc_frame_step(microseconds)` pacing for the Windows concurrent
  collector. Mark and sweep work now yield between frame grants; synchronous
  collections and allocation-failure retries bypass pacing. Keep unsupported
  targets explicit with a `false` result.

## 1.3.14 - 2026-11-26

- Resolve unqualified constructors and other symbols in their defining
  namespace/package before falling back to unrelated entry-module declarations.
  Preserve local, parameter and captured callable bindings, including stored
  and returned constructor values.
- Keep the canonical resolved function through native builtin/intrinsic
  lowering, so module functions such as `slice`, `len`, `decode` and `typeof`
  cannot be replaced by a same-named builtin fallback.
- Resolve inferred struct layouts and omitted argument/field defaults in the
  declaration's context. Caller locals cannot capture an imported default;
  explicitly supplied arguments retain the caller's context.
- Add shared regressions for constructor-name collisions, reordered fields,
  typed returns, methods, dynamic callables, builtin-name collisions and defaults.
- Reserve outgoing call frames for complete signatures, implicit receivers
  and calls inside omitted defaults. Mirror the Python scanner in the native
  compiler so expanded stack arguments cannot overwrite caller locals.
- Add shared nested-constant-loop coverage alongside the Python label fix.

- Normalize `mlfmt` spacing around grouped expressions, array literals and
  word operators; keep unary signs attached to their operands and preserve
  compact function calls, indexing and operator declaration names.
- Add a shared spacing regression with exact golden output, idempotence,
  before/after executable comparisons and native runtime checks.
- Preserve multiline string contents in `mlfmt`, including whitespace, blank
  lines and literal line endings. Lines touching those strings remain verbatim;
  block tracking still formats the surrounding source correctly.
- Keep block indentation correct when headers contain block comments or an
  `else` branch closes its `if` on the same line.
- Add shared formatter regressions for literal preservation, canonical layout,
  idempotence and unchanged program output; run native Linux checks even when
  Wine is unavailable.

## 1.3.13 - 2026-11-26

- Replace the fixed 256-pair equality stack with streaming array continuations
  and a collision-checked pair memo. Flat arrays have constant workspace and
  no comparison allocation; nested graphs grow traced storage as needed.
- Terminate cyclic structural equality and avoid repeated shared-subgraph work.
  Preserve existing scalar/string/object-identity semantics and late mismatches.
- Publish all inline and spilled references across collection, including worker
  comparisons, and retain the allocator's fatal OOM behavior on exhaustion.
- Add width/depth/alias/cycle/GC regressions, bounded leaf-semantics parity,
  cross-compiler target-byte checks and explicit deep-graph performance costs.

## 1.3.12 - 2026-11-26

- Preserve the self-hosted compiler's native-thread safety paths when `Thread`
  appears only in a default argument, struct field default, lock expression or
  expression wrapper; reuse the complete builtin-reference scan.

- Preserve NaN as an unordered float in scalar arithmetic, unboxed numeric
  consumers, fused expressions and counted float loops. Ordered exact integers
  retain signed-61 normalization and wrapping.
- Add native-FFI NaN regressions and update both compilers' shared numeric
  suites to check propagation rather than the former accidental conversion to zero.
- Add allocation and full-stop GC diagnostics that cover fast bump/TLAB paths;
  existing central-allocation counters keep their original meaning and indices.
  See the release notes for units and supported collection modes.
- Fix statistics reachability: builtin hoisting no longer enables diagnostic
  writes and collector clocks in programs that never reference `gc_stat`.
  First-class references, including default arguments, still enable diagnostics.

## 1.3.11 - 2026-11-25

- Make `copyBytes` and `copyArray` safe for overlapping source and destination
  ranges, including indirect calls, while retaining the optimized disjoint-copy
  path and the array GC write barrier.
- Explicitly retain UTF-8 byte counts for constant and runtime string lengths,
  matching the corrected Python compiler and existing byte-based string APIs.
- Correct native helper dispatch boundaries, including the `fn_decref` entry,
  and preserve the source address in the generic direct byte-copy path.
- Add shared native regressions for overlapping copies, Unicode byte lengths,
  initializer scope, and Boolean/integer equality.

## 1.3.10 - 2026-11-21

- Add fixed variable types through `var name as Type = expression`, including
  optional types, checked writes and compile diagnostics for incompatible
  primitive literals. Keep single-assignment annotations and function
  boundary contracts compatible with previous programs.
- Extend bounded native code generation for typed integer and float helpers,
  remove proven redundant checks, and fuse short float expressions.
- Improve guarded runtime code generation for integer loops and array
  construction. Keep module type contracts in the object and incremental
  pipelines.

## 1.3.9 - 2026-11-15

- Add `minux-x64`: native MinUX ELF output, shared SysV FFI marshalling,
  a reproducibly generated MinUX runtime, GC/VM/thread support and POSIX
  file/time/process/synchronization adapters.
- Add cross-compiler/direct/MLO parity checks and isolated QEMU acceptance.
- Complete MinUX math and unmanaged snapshot imports, implement real directory
  syncing, and add full MLO self-build/stage2-stage3 fixed-point checks.
- Fix native C-string length reads at protected page boundaries on all targets.
- Add MinUX packing and compiler self-rebuild, TCP/UDP, Mbed TLS client/server
  and crypto, positional/durable files and echo-safe terminal input.
- Add native MiniGui and PCM-WAV/raw-AVI media bridges. MinUX kernel changes
  provide process-budgeted VM commitment and open-description advisory locks.
- Reject Linux ABI imports, ambiguous ELF symbols and legacy UPX for MinUX.
  See `docs/MINUX.md` for deployment instructions and platform capability limits.

## 1.3.8 - 2026-11-14

- Add method facades to `std.io.file.FileHandle` and `std.tls.Stream`, plus
  optional owned `std.net.TcpConnection`, `TcpListener` and `UdpSocket` wrappers.
  Existing functional APIs remain available in both identical standard libraries.
- Qualify the Linux file-close import to avoid collisions with user callbacks;
  cover ownership, closed-state errors, Windows/Linux behavior and performance.

## 1.3.7 - 2026-11-14

- Add a dependency-free LZ4 executable packer for Windows x64 PE and Linux x64
  ELF, with in-memory startup decompression and byte-exact restoration.
- Keep UPX packing available explicitly via `--pack=upx`; ordinary `--pack`
  requires no external executable. Verify Python/self-host byte parity and
  Windows/Linux execution in the [evaluation](docs/reports/NATIVE_PACKING_2026-11-14.md).

## 1.3.6 - 2026-11-14

- Generate checked direct method calls for one or two possible receiver classes,
  retaining the inline cache for larger polymorphic sets.
- Use guarded, exact class parameter types for direct calls when the class has
  no descendants. Preserve virtual dispatch for polymorphic bases.
- Preserve outgoing stack arguments during Python-backend dynamic method calls
  with more than eight total arguments, restoring native compiler byte parity.
- Add OOP regressions, Windows/Linux parity checks, and compiler/runtime
  measurements in the [evaluation](docs/reports/OOP_DISPATCH_2026-11-14.md).

## 1.3.5 - 2026-11-13

- Lower direct `typeof(expression)` comparisons with primitive string literals
  to tag/header tests in both backends, including `!=` and reversed operands.
  Preserve expression evaluation, error propagation, nominal type queries and
  diagnostics for invalid named builtin arguments.
- Share qualified-name lookup between builtin type queries and their optimized
  comparisons; handle nested namespaces, imports, enum types and variants.
- Preserve declared calls with builtin spellings, including default/named
  arguments, and keep native indirect-call arguments rooted during callee evaluation.
- Keep member reads dynamic when a local or parameter shadows a namespace,
  struct or enum; validate type-only references without reading namespace objects.
- Give inline functions independent error-propagation, synchronization and
  deferred-error-block contexts so a caller's `try(...)` cannot suppress the
  callee's parameter, body or return-contract failure.
- Retain the 1.3.4 conditional-loop use-count parity fix. Add a 1,012-case type
  truth table plus side-effect, namespace, shadowing and inline-error regressions.
- Publish Windows/Linux bootstrap, self-host, object/monolithic parity and
  alternating before/after measurements in the
  [evaluation](docs/reports/TYPEOF_FOLDING_2026-11-13.md).

## 1.3.4 - 2026-11-13

- Restore cross-compiler byte parity when indexed uses occur in else-if
  conditions, switch case values, or either bound of a case range.
- Count each container's indexed uses in one native analysis record instead
  of allocating and copying a separate entry for every access.
- Retain checked single-use dynamic loops; guard fast/slow loop versions
  only when repeated indexed uses justify the duplicated code.
- Dispatch native x64 register-name lookups by name length and inline the
  small classification helpers; generated register encodings are unchanged.
- Add runtime and structural regressions for conditional reads, nested
  control flow, container rebinding, and empty array/byte fallbacks.
- Rebuild and qualify both targets, refresh MiniDoc references and release
  manifests, and document alternating before/after measurements in the
  [evaluation](docs/reports/LOOP_PARITY_2026-11-13.md).

## 1.3.3 - 2026-11-09

- Extend guarded string-concatenation fusion from three to eight pure operands
  in both backends, preserving ordered fallbacks and precise GC roots.
- Scalar-replace nonescaping local structs with typed fields while preserving
  constructor contracts, optional fields, errors, and lexical binding identity.
- Complete direct memory-operand emission in Python and the native indexed
  emitters; reject invalid indexed operands before writing instruction bytes.
- Speed up native MLO metadata writes with direct normalized-record access and
  a single x64 store for integers contained within one metadata page.
- Add encoding-boundary, typed-field, GC, allocation-structure, and runtime
  performance coverage. See the [follow-up evaluation](docs/reports/COMPILER_OPTIMIZATIONS_2026-11-06.md)
  for measurements and the rejected compact-relocation prototypes.

- Emit native memory operands without temporary encoding objects and byte
  concatenations; avoid optional listing interception in the Python compiler.
- Use fixed-schema Python token records and smaller initial native AST arenas.
- Stream native MLO code/data sections without duplicating them into paged
  buffers, while retaining batched metadata output and the existing format.
- Fuse direct `decode(slice(bytes, offset, length))` calls into one string
  allocation, preserving strict bounds, argument order, and GC roots. This
  also removes the temporary bytes copy from partial StringBuilder buffers.
- Extend opcode, helper-dispatch, allocation, and cross-compiler coverage.
- See the [measurement report](docs/reports/COMPILER_OPTIMIZATIONS_2026-11-04.md)
  for retained and rejected experiments, memory definitions, and limitations.

## 1.3.2 - 2026-10-31

- Align class factory calls, synthetic source positions, and class-method type
  inference so the Python and self-hosted compilers emit byte-identical OOP
  images on Windows and Linux x64.
- Add a cross-compiler binary parity regression covering eleven OOP programs,
  both output targets, and both build pipelines, including constructors with
  five arguments.

## 1.3.1 - 2026-10-31

- Add classes with single inheritance, virtual overrides, `super`, abstract
  and final declarations, and public, protected, and private members.
- Add parameterized `init(...)` constructors with direct and indirect call
  parity; exclude nonpublic fields from implicit constructors.
- Add interface inheritance, including multiple bases and runtime `is`
  identity for inherited contracts.
- Index dynamic method candidates and use balanced fallback dispatch after
  the two-entry inline cache misses.

## 1.3.0 - 2026-10-31

- Add typed inline x64 assembly with local labels and branches, typed scratch
  operands, and explicit unsafe byte and 32-bit access to byte buffers.
- Use inline assembly in selected standard-library and self-hosted compiler
  paths. Preserve Python/native behavior with runtime and invalid-input tests.
- Retain measured standard-library improvements in codecs, containers, sort,
  strings, comparisons, time and math. The two repositories share identical
  standard-library sources; see the performance report.

## 1.2.26 - 2026-10-30

- Cache validated declaration fingerprints for unchanged incremental builds in
  both compiler implementations. Recompute after source or option changes and
  recover from damaged cache records.
- Extend guarded bounds elimination to dynamic array loops, retaining the
  checked descending behavior for empty arrays. Use native page copies in the
  self-hosted compiler's MLO serializer.
- Optimize standard-library array, path, sort, encoding, compression and
  concurrency hot paths. Preserve Python/native byte parity and add measured
  regression coverage for compile time, memory and generated code.

## 1.2.25 - 2026-10-30

- Use `--profile-calls` output as an optional `--pgo-profile FILE` input for
  hot and cold inline budgets. Instrument inline expansions for accurate counts.
- Fuse pure three-part string concatenation into one allocation; reuse equal
  local integer expressions within straight-line regions.
- Cache validated lexer tokens across incremental builds and version bounded
  byte-index loops so nonempty buffers skip repeated bounds checks.
- Preserve Python/native and cold/warm byte parity; add semantic, cache,
  profile, PGO and performance regression fixtures.

## 1.2.24 - 2026-10-29

- Reuse validated native function fragments across changed builds in both
  compilers. Project manifests enable the cache automatically; direct builds
  can opt in with `--incremental-cache DIR`. `--no-incremental` bypasses it.
- Preserve clean-build bytes, optimization decisions, constant pooling,
  relocations and diagnostics. Validate declarations, inline dependencies,
  body-derived global facts, compiler/options and incoming layout before reuse.
- Make cache writes atomic and optional, reject damaged records, and capture
  parsed source identities so editor saves cannot mislabel a cached fragment.
  Recheck whole-build fingerprints before publishing artifacts.
- Add changed-build, parallel-publication, corruption, language/runtime replay
  and multi-module performance checks. See [incremental builds](docs/INCREMENTAL_BUILDS.md).

## 1.2.23 - 2026-10-23

- Restore Python/native byte parity for dynamic ordered comparisons inside
  `try(...)`: let the final non-numeric error block fall through, preserving
  the earlier void-error branch's eligibility for short-jump relaxation.
  Add runtime/error, code-shape, relocation and cross-pipeline regressions.
- Preserve Python assembler spill hooks when lowering unreachable functions
  for diagnostics with concurrent GC enabled. Mirror the regression fixture
  and three-host check in the native repository.
- Isolate runtime-helper reachability during that diagnostic-only lowering.
  Calls in discarded functions must not retain helpers in Python output;
  this restores CRC/concurrent-GC fixture parity without losing spill hooks.
- Rebuild and verify both release compilers, version constants, Windows/Linux
  self-hosting, mono/MLO output and the MiniSQL backup executable.

## 1.2.22 - 2026-10-20

- Use baseline-x64 64-bit bit scans for concurrent-GC free bins and reuse bitmaps.
- Tune bounded copy/fill helpers: unrolled small/vector copies, ERMS for copies
  of at least 64 KiB, SIMD fills through 256 bytes, and a direct large-fill REP
  path. Expose ERMS/FSRM through `std.cpu`; do not blindly select short REP.
- Accelerate reflected IEEE CRC32 with runtime-gated PCLMUL folding for buffers
  of at least 64 bytes. Preserve incremental seeds, table fallbacks and CRC32C.
  See [third-party notices](THIRD_PARTY_NOTICES.md) for binary redistribution.
- Add native guard-page/randomized tests and synchronized Windows/Linux runtime
  fixtures. See [the evaluation](docs/reports/ISA_RUNTIME_2026-10-20.md).

## 1.2.21 - 2026-10-18

- Include the post-1.2.20 concurrent-GC snapshot improvement: consume free bins
  directly, publish coalesced ranges without extra list walks, and skip bounded
  zero-bitmap spans while preserving the frozen-frontier boundary.
- Relax bounded forward branches, including relocation/chunk boundaries, and
  stabilize ELF counted-loop alignment using canonical MLO stream offsets.
  Keep the existing PE loop layout, which performed better in the A/B tests.
  Remove only native function bodies proven unreferenced in all loaded source.
  Preserve diagnostics and inline fallback behavior.
- Reuse up to six nonvolatile primitive register mirrors with conservative
  lifetimes and a profitability gate; keep canonical stack roots intact.
- Scalar-replace nonescaping, untyped local struct fields in rooted stack slots.
  Keep allocations for aliases, escapes, typed guards and uncertain cases.
- Align bare-return analysis and deferred-cleanup package context in the two
  backends; refresh the canonical Linux runtime after branch shortening.
- Add optional UPX packing and byte-exact unpacking for PE/ELF, with validated
  restoration metadata, atomic publication and cross-compiler regression tests.
  See [packing](docs/EXECUTABLE_PACKING.md) and the
  [evaluation](docs/reports/CODEGEN_COMPACTION_AND_PACKING_2026-10-18.md).

## 1.2.20 - 2026-10-11

- Restore exact full-game Python/ML parity for Hollowkeep: resolve method
  `global` declarations in the correct module, count real AST nodes consistently
  for bounded loop unrolling, and run value-flow analysis in the function's own
  namespace. Align integer `div` facts in the ML backend.
- Pass the selected Windows PE subsystem into Python runtime generation.
  GUI `input()` now returns an empty string without emitting or executing
  console-reading code, matching ML.
- Do not infer original return contracts or inline original bodies after a
  callable global may be rebound. Respect parameter, local and captured
  callable shadowing during type flow.
- Add shared global-resolution, unroll-budget, type-flow/rebinding and GUI
  input regressions, plus a 60-image Windows/Linux cross-host/pipeline check.

- Reduce residual concurrent-GC fragmentation with power-of-two size classes
  and partial TLAB refills down to 4 KiB. Preserve large contiguous holes for
  buffers, coalesce snapshot-free ranges through the compact bitmap, and account
  for actual refill capacity. Add allocation-order and almost-64-KiB-hole
  regressions, randomized native allocator checks, 64-bit sizes, safe invalid
  pointer diagnostics and free-list statistics beyond 200,000 entries.
- Fix concurrent-GC heap growth with a stable live set: retain allocator access
  to old free ranges using an immutable snapshot exclusion bitmap. Protect
  below-frontier allocations, TLAB splits, SATB barriers and weak Thread records;
  coalesce adjacent free ranges and fall back safely on bitmap allocation failure.
- Add repeated-cycle plateau and fragmented multi-mutator regression tests,
  native bitmap boundary/OOM checks, and a reproducible old/new memory benchmark.
  Document metadata overhead and the unchanged no-decommit limitation.
- Align Python's qualified `is` parsing and writes to members of implicit
  namespace/package globals with the existing ML compiler behavior. Cover
  imported aliases, nested type names, enum checks and global-object field writes.
- Add explicit partial-run reporting to the GC parity tools for excluded
  fixtures; exclusions are never reported as a complete successful matrix.

See the [reuse evaluation](docs/reports/CONCURRENT_GC_REUSE_2026-10-10.md),
[fragmentation follow-up](docs/reports/CONCURRENT_GC_FRAGMENTATION_2026-10-11.md)
and [full-game parity and native memory investigation](docs/reports/HOLLOWKEEP_PARITY_AND_NATIVE_MEMORY_2026-10-11.md).
Release-stamped compiler hashes and validation are in the
[1.2.20 release notes](RELEASE_NOTES_1.2.20.md).

## 1.2.19 - 2026-10-10

- Add matching optional Windows concurrent GC to both compilers with
  `--gc-concurrent`, bounded `--gc-satb-limit` logging and `gc_collect_async()`.
  Without the option, async requests perform one synchronous collection on
  Windows and Linux. Reject concurrent GC for Linux and with `--heap-shrink`.
- Add SATB deletion barriers, safe collector/mutator handshakes, conservative
  overflow retention and GC statistics 16-21. Preserve nested heap-monitor
  ownership and thread lifetime safety across background collections.
- Align direct and first-class async builtin validation and runtime code
  generation, including leaf barrier calls that must not spill transient roots.
- Verify Python/native Windows/native Linux output parity, both object-pipeline
  modes, self-hosting, pressure/overflow behavior and identical standard libraries.
- Document the latency/throughput trade-off: the retained-graph benchmark reduces
  maximum polling intervals substantially, but takes longer overall. Concurrent
  GC remains opt-in. See the [audit and measurements](docs/reports/CONCURRENT_GC_PARITY_2026-10-10.md).

## 1.2.18 - 2026-10-06

- Follow up the reevaluation with aligned runtime entries/GC loops and qword
  bitmap bit tests; retain bounds checks and bulk clearing at collection entry.
- Unify checked heap-size parsing: ASCII decimal, underscores, binary
  b/k/kb/kib/m/mb/mib/g/gb/gib/t/tb/tib units, maximum 2^60 - 65536 bytes.
- Generate requested Linux assembly listings in the ML compiler; honor data
  sections and loaded virtual addresses in both compilers. Report listing write
  failures and reject conflicting --asm/--no-asm switches.
- Match native cstr return code generation across both compilers, with cyclic
  bitmap-boundary and concurrent FFI conversion regression tests.
- Make Thread control records GC-managed with a weak registry. Reclaim abandoned
  created/terminated threads, their payload graphs and terminated native handles;
  retain active workers until native termination completes.
- Allow atomic Close on Created threads. Preserve reachable status/result/identity
  and prevent Start/SetLogicalId after closing.
- Retire stale allocation handoffs at precise-root publication boundaries and
  clear completed thread-pool jobs before workers wait.
- Cache exact-size free-list search prefixes, invalidating on GC/TLAB retirement.
- Clamp heap growth to the reservation, page-align custom growth quanta and
  compare large quanta without signed-32-bit truncation.
- With --heap-shrink, trim surplus mark-bitmap pages and the mark worklist after
  sustained low usage; retain default high-water capacity for throughput.
- Fix first-class gc_collect call-frame alignment and preserve RDI/RSI in the
  Linux native thread-wait adapter.
- Add lifecycle/race/heap-ceiling/metadata/fragmentation regressions, cross-host
  byte-parity checks and alternating Windows/Linux A/B benchmarks. See the
  [initial audit](docs/reports/MEMORY_LIFECYCLE_2026-10-06.md) and
  [final follow-up evaluation](docs/reports/MEMORY_FOLLOWUP_2026-10-06.md).
- Synchronize the 232-opcode reference set and add native BT/BTS encoder checks.


## 1.2.17 - 2026-10-04

- Add `std.random.autoSeeded()` using the platform secure random provider;
  reject zero state and propagate entropy errors without a weak fallback.
  Keep deterministic `seeded(...)` sequences and non-cryptographic PRNG semantics.
- Cover automatic seeding, explicit seed compatibility, zero-state retry,
  provider failures, independent instances and concurrent per-thread use.

## 1.2.16 - 2026-10-03

Evaluation and compatibility scope:
[memory management review](docs/reports/MEMORY_MANAGEMENT_2026-10-03.md).

- Add allocation-free `gc_stat(index)` diagnostics for collection, live/reclaimed
  blocks, free-list search, TLAB refill/retirement and worklist capacity.
  Elide hot diagnostic accounting when application code does not reference it.
- Bound adaptive default GC thresholds by live block size; preserve explicit
  CLI/runtime limits and disabled-periodic behavior.
- Add a single-thread small-object bump fast path and a negative-fit free-list
  cache, invalidated on GC and TLAB retirement.
- Mark reference-free leaves without queuing. Replace the fixed 64-MiB BSS
  worklist with an OS-reserved, initially 64-KiB committed worklist.
- With `--heap-shrink`, discard full interior dead pages without unmapping
  metadata/live neighbors. Preserve top-trim state on OS failure and propagate
  Linux decommit errors.
- Remove an unused self-recursive ML helper, align runtime counters, correct
  stale comments and verify Linux runtime label emission order.
- Add cross-platform GC policy, broad-graph growth, fragmented allocation,
  page reuse and normal/object-pipeline tests plus A/B benchmarks.

## 1.2.15 - 2026-10-02

- Eliminate immediate field projections of small temporary structs when all
  positional arguments are bounded, total integer expressions and contracts
  cannot fail. Escaping objects and effectful constructors remain unchanged.
- Hoist stable local array/bytes roots in dynamic-length loops. Preserve all
  dynamic bounds checks, descending empty ranges, GC roots and cancellation.
- Keep the left operand in a register across a proven non-allocating integer
  local/parameter right-operand load.
- Share constant runtime-error construction in one cold helper, retaining
  error codes, messages, source locations and collection safety.
- Specialize untyped literal integer parameters inside existing single-return
  inline expansions, retaining the generic callable body and inline byte budget.
- Extend cross-backend runtime/structure tests and paired Windows/Linux
  benchmarks, including managed heap growth and per-process peak RSS.

## 1.2.14 - 2026-09-30

- Make Windows bootstrap memory diagnostics opt-in with `-BootstrapProbe`.
  Preserve `-NoBootstrapProbe` compatibility and Python-bootstrap protection;
  ordinary self-builds no longer pay the diagnostic instrumentation cost.

- Replace proven integer floor division by positive non-power-of-two constants
  with exact reciprocal multiplication and correction. Negative, zero and
  dynamic divisors retain their existing checked paths.
- Use reciprocal division by ten in native decimal integer formatting.
- Reuse identical, bounded pure local integer expression trees. Calls, heap
  reads, captures, globals and potentially failing operations are not cached.
- Remove redundant right-operand stack stores/loads and keep literal-right
  binary operands in registers, preserving left-to-right evaluation and GC roots.
- Extend differential, boundary and instruction-selection tests and the
  Windows/Linux runtime benchmarks. See the
  [evaluation and scope](docs/reports/LOCAL_CODEGEN_OPTIMIZATIONS_2026-09-30.md).

## 1.2.13 - 2026-09-30

- Optimize proven integer floor division by positive powers of two to arithmetic
  shifts, preserving signed-61-bit wraparound and generic fallback behavior.
- Avoid new string allocations for empty concatenation operands, repetition by
  one, and singleton joins. Validation, conversion order and GC roots remain
  intact; mutable arrays and bytes are not shared by this optimization.
- Seed and double the initialized prefix in `stringRepeat`, reducing copy-helper
  calls from linear to logarithmic in the repetition count. One-byte seeds use
  the existing native fill helper directly.
- Align the self-hosted compiler's scalar-array classification for large integer
  constants with Python. Add GC-promotion, boundary, thread-lifetime and pipeline
  regressions plus reproducible runtime/heap benchmarks.
- See the [runtime code review and evaluation](docs/reports/RUNTIME_CODEGEN_REVIEW_2026-09-30.md).

## 1.2.12 - 2026-09-28

- Set explicit POSIX archive modes when packaging Linux binaries on Windows,
  so the extracted compiler and shell scripts are executable.

- Fixed exponential unary/binary type inference when operator overloads are
  present (including imports). Reuse full operand facts for overload resolution
  and builtin inference without changing generated code. Added mixed string
  concatenation, evaluation-order, error-propagation and pipeline regressions.
  See the [HollowKeep validation report](docs/reports/HOLLOWKEEP_STRING_CONCAT_FIX_2026-09-28.md)
  for timings, self-hosting checks and binary hashes.

## 1.2.11 - 2026-09-25

- Added the typed `std.audio` facade for WAV, MP3 and Standard MIDI File
  playback. Windows uses Media Foundation plus a dedicated WinMM MIDI
  sequencer; Linux uses GStreamer. Added cross-compiler/target integration and
  binary-parity coverage.

## 1.2.10 - 2026-09-25

- Added portable native audio/video playback through `std.video`, backed by
  Media Foundation on Windows and dynamically loaded GStreamer on Linux.
  Includes explicit ownership, safe polled events, opt-in network sources,
  GUI-handle attachment, native bridge builds and cross-compiler/OS tests.

## 1.2.9 - 2026-09-20

- Added portable one-shot LZ4 and byte-run compression with a bounded,
  checksummed container, cross-compiler/OS tests, upstream liblz4
  interoperability checks, and repeatable crypto/compression benchmarks.
- Switched Windows SHA-256/384 and HMAC one-shot calls to CNG algorithm
  pseudo-handles, avoiding a provider open/close per digest.
- Replaced the quadratic stable standard-library sort with a stable merge
  sort, corrected the integer pivot in fast sort, and bounded its work stack.
- Based channel/task and Linux synchronization timeouts on monotonic elapsed
  time; avoided unnecessary hash-map growth and compacted tombstone-heavy
  tables.
- Reduced TLS record and exact-capacity StringBuilder copies, added
  bounded/kernel-assisted Linux file copying,
  and completed short Windows text writes. Added cross-target regression and
  benchmark coverage.

## 1.2.8 - 2026-09-13

- Added explicit integer floor division with the `div` keyword and exact or
  deliberately rounded integer conversions in `std.math`.
- Normal arrays now accept `void` as an element (including clearing an occupied
  slot), while byte buffers remain strict. Added safe `std.array` accessors with
  Option, fallback, conditional-write, and detailed-error forms.
- Added compile-time diagnostics for provably non-integer indices, constant
  out-of-bounds access, and missing members on statically known struct values.
- Added struct field defaults for positional and named constructor calls.
- Lowered statically string-starting left concatenation chains iteratively,
  avoiding expression-temp exhaustion and repeated dynamic add dispatch.
- Added cross-compiler positive, negative, GC, and runtime regression coverage.

## 1.2.7 - 2026-09-09

- Added cross-platform ECDSA P-256/SHA-256 signature verification through
  Windows CNG and OpenSSL 3, with fixed-width raw public keys/signatures and
  Windows/Linux regression coverage.

## 1.2.6 - 2026-09-05

- Published ready-to-run Windows/Linux compiler archives with the standard
  library, binary manifests and checksums; added reproducible packaging tools.

- Fixed the Python emitter's native C-string return conversion after the copy
  helper clobbers its volatile length register, preventing GTK text-return crashes.
- Added matching Unicode, empty and null C-string return regressions in both
  compiler repositories. The self-hosted conversion already preserved the length.
- Advanced both compiler versions together and documented MiniGui integration.

## 1.2.5 - 2026-09-05

- Reduced generated x64 code size with accumulator-immediate opcodes,
  implicit-one shifts, flag-equivalent narrow AND masks, and conservative
  fallthrough branch-pair folding in both compiler implementations.
- Added independent opcode/boundary regressions, direct native result/flag
  comparisons, relocation-chunk/page-boundary checks, and a reproducible
  alternating A/B size/runtime benchmark. No executable packing is involved.
- Fixed self-hosted MLO escape analysis losing variadic-array lifetime facts
  when emitted function bodies were released. A cross-batch regression now
  checks escaped arrays after their caller returns and garbage collection runs.
- Refreshed the self-hosted Linux syscall/pthread blob to the same compact
  encoding and added `scripts/check_linux_runtime_blob.py` to verify its bytes,
  labels and external relocation offsets against the Python emitter.

## 1.2.4 - 2026-09-05

- Added exact, statically resolved struct operator overloads for arithmetic,
  comparison, bitwise and unary operators, including inline declarations,
  overload sets and deterministic ambiguity diagnostics.
- Added variable compound assignments and unary numeric `+`, updated `mlfmt`,
  and covered positive, invalid, ambiguous, Windows and Linux operator cases.
- Added the cross-platform `std.test` unit-test runtime with suites, lifecycle
  fixtures, assertions, filtering, deterministic repetition, bounded timeouts,
  and console, JSON, and JUnit reporting.
- Added the self-hosted `mltest` declaration-tag discovery generator plus
  Windows/Linux launch scripts and end-to-end regression coverage.
- Updated `mlfmt` for the complete modern MiniLang syntax, preserving atomic
  lambda/optional/variadic tokens and correctly indenting interfaces, match
  cases, prefixed functions, synchronized blocks and both loop forms.
- Made recursive formatting native on Windows and Linux with directory-link
  cycle protection, and added golden, semantic, idempotence and target tests.

## 1.2.3 - 2026-09-02

- Split the largest statement and generic-call code-generation routines into
  focused helpers without changing target-code emission order.
- Replaced placeholder implementation comments with subsystem-specific English
  descriptions and made checked-in MiniDoc output timestamp-free.

## 1.2.2 - 2026-09-02

- Used the generated MiniDoc implementation map and a complete fixed-point call
  profile to remove redundant lexical-frame fallback scans and cache stable
  package-suffix resolution across binding generations. Recorded production
  self-build median improved by 45.30% with effectively unchanged peak memory.
- Added focused regressions for authoritative scope indexes, suffix-cache
  invalidation, ambiguous names and later lexical shadowing, plus a reusable
  compiler call-profile harness and usage documentation.
- Regenerated the strict MiniDoc compiler reference and documented the full
  profile, fixed-point, memory and cross-compiler compatibility results.
- Hardened the shared Windows networking regression so candidate sockets stay
  below the dynamic ephemeral range. This avoids false failures on hosts where
  virtualization reserves long consecutive port ranges.

## 1.2.1 - 2026-09-02

- Added explicit `///` declaration-comment handling to the self-hosted parser,
  documented the complete compiler and shared standard library in English, and
  added strict MiniDoc configurations plus generated HTML and Markdown API
  references. Documentation comments remain compile-time-only and do not enter
  the AST or affect generated target bytes.

- Made native millisecond timeouts portable and explicit: `threadSleep` and
  `Thread.Join(timeout)` now reject non-integers, negatives and values above
  `2147483647`; synchronization, socket, time and thread-pool wrappers enforce
  the same boundary without 32-bit truncation. Linux semaphore releases now
  validate the native count atomically under a release guard, eliminating a
  stale-bookkeeping handoff race.
- Stopped broad project fingerprint traversal at directory symlinks and Windows
  junctions while preserving explicitly imported linked files. MLO object-set
  validation now reuses one 1-MiB checksum scratch buffer, removing one such
  allocation per cached object without changing MLO v2 or target bytes.
- Made lazy Linux extern resolution an atomic one-owner transition, cached
  failed lookups and closed handles after missing-symbol failures. Concurrent
  first calls no longer repeat `dlopen`/`dlsym` work or leak loader references.
- Validated every public TCP/UDP port before 16-bit encoding and made Windows
  TCP listeners and ordinary UDP binds exclusive by default; explicit UDP
  `setReuseAddress(true)` now clears the conflicting Winsock exclusivity option.
  Serialized process-wide socket initialization/cleanup and added boundary,
  duplicate-bind, explicit-reuse and concurrent-initialization regressions.
- Isolated every compiled test artifact below its invocation-owned directory,
  stopped deleting shared repository test paths and made `build.ps1` remove its
  private GUID staging tree on compile, smoke and publication failures.
- Versioned the incremental MLO object-cache manifest and recorded a bounded-
  memory content identity for every object. Name-complete but corrupted caches
  are now misses and are rebuilt; the project regression mutates an MLO byte to
  verify that recovery path.
- Made `Thread.Start` an atomic one-shot transition, preventing concurrent
  callers from launching the same thread object twice or overwriting its
  argument/handle state. `SetLogicalId` is atomic against that transition,
  `Stop` owns the publicly alive startup window, concurrent Linux `Join` calls
  share one `pthread_join`, and atomic handle references make `Join` safe against
  a concurrent `Close`. Blocking cleanup is published as native to the GC and
  cannot release roots or handles before every waiter and worker has exited.
- Packed stable thread control records into synchronized 64-KiB arenas instead
  of allocating one OS page per `Thread`. A 50,000-object stress case reduced
  Windows working set from about 202 MiB to about 17 MiB without changing the
  process-lifetime identity contract.
- Fixed native `out double` parameters to pass their address in an integer ABI
  register, reject aliases that give one library/symbol incompatible native ABI
  classes, and preserve exact Linux library spelling consistently. Missing
  Linux libraries/symbols remain catchable managed errors.
- Fixed the x64 PUSH/POP peephole so it only cancels truly adjacent operations;
  an intervening instruction ending in a PUSH-like byte can no longer be
  deleted. Also lowered lambda expressions in default arguments and accepted
  interface declarations in imported modules and namespaces.
- Hardened Linux output: float formatting propagates rounding into the integer
  part, `writeAllText` retries partial writes, and source externs resolve
  through their declared library's `dlopen` handle so equal symbol names in
  different shared libraries remain distinct. Removed a duplicated legacy
  pthread fragment from the generated runtime and fold resolver-thunk local
  branches before embedding them in the parent assembler.
- Corrected `std.fs.Sleep` to declare the native function's `void` return and
  integrated Linux scalar-out and ABI-conflict regressions into the standard
  test command.
- Distinguished actual conversion failures from pooled user strings whose text
  is `"void"` or `"<unsupported>"`, so those literals concatenate normally while
  real `void` operands still raise error 1303.
- Treat incomplete/empty `.mlo` cache directories as misses instead of indexing
  an empty object-name list during project recovery.

## 1.2.0 - 2026-09-01

- Added gradual runtime type annotations and optional values, expression
  lambdas, default/named/variadic calls, value/range `match`, eager and lazy
  pull iterators with `yield`, structural interfaces, and pooled
  `async`/`await`/`select`. Type contracts now feed representation flow; small
  typed expression functions/lambdas are considered for bounded automatic
  inlining; proven non-escaping variadic tails use immutable stack views; and
  proven primitive returns elide redundant contract checks while async calls
  share a four-worker pool. The positive/negative and performance
  fixtures remain byte-identical with the Python compiler on Windows and Linux
  x64.
- Added Windows/Linux x64 target parity, native Linux self-hosting, typed
  conditional compilation, cross-platform TLS/system services and a matching
  standard library surface on both operating systems.
- Added structured concurrency with tasks, futures, cooperative cancellation,
  bounded channels, `async`/`await`/`select` and fine-grained
  `synchronized(lock)` cleanup semantics.
- Added thread-local allocation buffers and hardened cooperative GC
  safepoints, Linux pthread behavior, project caching, host process boundaries
  and compiler thread-pool shutdown.
- Reduced self-hosted compile time and peak memory through canonical streamed
  `.mlo` linking, compact tokens and AST arenas, phase-local graph release,
  reused analysis state and native bulk copies. Generated Windows PE and Linux
  ELF output remains byte-identical to the Python compiler.
- Fixed resumed assembler emission and unresolved patch application after a
  materialized byte snapshot had released its paged backing store. Regression
  tests cover both post-materialization emission and forward-branch patching.
- Bounded variable-size GC scans to their candidate heap blocks. This prevents
  conservative interior pointers whose payload resembles arrays or closure
  environments from causing out-of-bounds reads; the regression is exercised
  on Windows and Linux and restores native Linux self-hosting stability.

## 1.1.0 - 2026-08-24

- Hardened host-specific compiler behavior found by the general self-hosted
  code review. Windows child compilers now use `CreateProcessW` with complete
  CRT quoting instead of `cmd.exe`; Linux import/cache keys and project sorting
  preserve filename case; native Linux output receives executable mode; and
  overlapping project roots use indexed, capacity-backed traversal. The
  string-literal decoder now grows linearly through `StringBuilder`. A missing
  object-emission GC frontier was also fixed: uninstrumented compiler
  self-builds no longer crash after object 127 while `--mem-probe` happens to
  mask the stale path. New Windows and native-Linux regressions cover trailing
  separators, executable mode, case-distinct imports and cache directories.
  Python bootstrap and self-hosted output are byte-identical 62,086,144-byte
  images with SHA-256
  `A740265D2978D8262EA421D8719C836E5E7993A04AA0EC2ECE22563BD85A038E`;
  Windows and Linux target parity is unchanged and the expanded harness passes
  111/111.
- Reduced the live self-hosted compiler graph in five coordinated steps. Token
  payloads are packed 32-bit text/symbol IDs with module-local interning;
  canonical function emission uses integer IDs into a typed function-root
  arena; callable globals use compact callable-only bindings; phase-local
  analysis maps track and release their live reference slots; and serialized
  non-inline functions drop body and closure-analysis references immediately.
  A controlled self-build improved from 111.922 to 105.422 seconds (5.81%).
  The post-user-function heap high-water fell from 1,735,693,608 to
  1,659,852,560 bytes (4.37%), while sampled process-tree private peak was
  1,884,930,048 bytes (about 1.76 GiB, roughly 15-16% below the preceding
  approximately 2.09 GiB reference). Python Stage 1 and self-hosted Stages 2/3
  are byte-identical 61,230,592-byte images; the expanded Windows harness
  passes 108/108, including packed-token and symbol-deduplication coverage.
- Replaced the self-hosted frontend's per-token structs with a typed
  structure-of-arrays arena. Parser cursors are integer token IDs; token kinds
  occupy one byte, source offsets occupy four bytes and only the tagged value
  column remains an ordinary array. The initial arena reserves three eighths
  of the source length and grows geometrically for unusually dense input. On a
  controlled full self-build, frontend heap use fell from 726,377,984 to
  699,255,576 bytes (3.73%), frontend allocation blocks fell by 5.25%, and the
  instrumented build fell from 116.985 to 111.922 seconds (4.33%). Normal
  fixed-point builds completed in 95.227-96.381 seconds versus the preceding
  approximately 102.3-second baseline. Python Stage 1 and self-hosted Stage 2
  are byte-identical; the 107-case Windows suite also remains fully green.
- Added the shallow native `copyArray` primitive and use it to materialize
  compiler chunk vectors with one exact allocation. Raising the lexer chunk
  capacity from 256 to 4096 reduced the controlled self-build private peak by
  about 65 MiB (3.58%) without a time regression; Python bootstrap and
  self-hosted fixed-point images remain byte-identical.
- Stored compiler-internal `FastMap` slot generations in compact byte buffers
  and raised the deterministic linear-probing occupancy limit from 70% to 80%.
  An adjacent full self-build comparison reduced private peak memory from
  1,944.2 to 1,823.9 MiB (6.19%), working set from 1,904.3 to 1,792.1 MiB
  (5.89%) and object-emission time from 107.143 to 104.266 seconds (2.68%).
  Python Stage 1 and self-hosted Stages 2/3 are byte-identical 60,690,432-byte
  images; generation-wrap and dense-rehash behavior are covered explicitly.
- Coalesced a retired TLAB tail with the still-adjacent central free-list head
  in O(1). This avoids retaining two neighboring fragments until the next full
  sweep without adding a list scan to the allocation path. A controlled
  self-build improved from 105.781 to 103.573 seconds with an unchanged
  2,279 MiB process-tree private peak. Python Stage 1 and self-hosted Stage 2
  are byte-identical at 60,690,944 bytes; the threaded allocation/GC fixture is
  also byte-identical and verifies the new retirement path in both suites.
- Bounded serial object-emission allocation waves adaptively: compiler-sized
  programs collect completed fragment graphs every 32 batches, while function
  streams above 2,048 entries retain the 64-batch stride to avoid unnecessary
  GC work in very large targets. Native compiler builds now start with a
  512 MiB committed heap while retaining the 8 GiB reserve. On the same final
  self-host source this reduced process-tree private peak from 3,551.6 to
  2,281.8 MiB (35.75%) and wall time from 145.527 to 133.109 seconds (8.53%).
  MiniQuake retained its 64-batch path, improved from 259.279 to 258.089
  seconds and emitted the exact existing target image.
- Reused capacity-backed statement/depth/pending worklists and epoch-cleared
  integer, type-flow, dependency, queue and promotion maps across the serial
  per-function analysis pipeline. A controlled same-configuration self-build
  median fell from 130.483 to 110.108 seconds (15.61%), while sampled process-
  tree private peak fell from 5,363.0 to 5,330.8 MiB. A controlled MiniQuake
  build fell from 283.945 to 224.695 seconds (20.87%) and retained the exact
  57,197,056-byte target image.
- Restored self-hosted `--heap-shrink` parity with the Python backend by
  emitting the post-GC top-of-heap decommit block and applying the same 4 MiB
  default threshold when no explicit value exists. Dedicated Windows and Linux
  runtime tests verify both decommit and the configured minimum. Python-built
  and self-hosted Stage 2/3 compiler images are now byte-identical.
- Reused one fully materialized semantic codegen state across the serial
  function-object stream, resetting only the assembler and batch-local fields.
  This removes 294 repeated global scope/map clones without adding GC work;
  binding ids still restart at the canonical value for byte stability. On the
  exact same self-host source, the median of two object emissions fell from
  171.633 to 135.993 seconds (20.77%) and sampled private peak memory fell by
  48.8 MiB. MiniQuake object emission fell from a 239.610-second median to
  215.477 seconds (10.07%) with a slightly lower sampled working-set peak.
  Stages 1-3, all 297 compiler MLOs, all 497 MiniQuake MLOs and the final target
  executables remain byte-identical.
- Streamed local-relocation folding over the assembler's fixed-size patch
  groups instead of first flattening every patch record into a second managed
  array. On the current 297-object self-build, two fixed-point runs averaged
  17.224 seconds in object serialization versus 21.296 seconds for the
  preceding flattened writer (19.12% less); sampled emitter peak working set
  fell from 3,316.6 to 3,286.5 MiB. Stages 2 and 3, including every individual
  MLO file, are byte-identical. A controlled MiniQuake check remained
  byte-identical and showed no build regression; its direct object-emission run
  improved from 243.201 to 240.737 seconds with effectively unchanged memory.
- Folded same-fragment x64 `rel32`/`rip32` relocations directly into each
  materialized text fragment before MLO v2 serialization. New objects retain
  only named cross-fragment/cross-section patches, while readers still accept
  v1 and the earlier numeric-target v2 encoding. On the same current 296-object
  compiler source this reduced retained objects from 158,603,878 to 107,016,076
  bytes (32.53%). Three alternating relinks averaged 5.753 versus 2.617 seconds
  (54.52% less), and average sampled peak working set fell from 875.5 to 481.4
  MiB (45.01%). Both object sets emitted the same 60,443,136-byte executable.
- Added the backward-readable MLO v2 relocation encoding. Same-fragment text
  targets are stored as direct U32 offsets and their local labels are omitted
  from normal object symbol tables; named cross-object and cross-section
  targets retain the existing resolution path. On the same current 296-object
  compiler source, retained objects shrank from 213.30 to 151.20 MiB (29.11%).
  Two alternating relinks with the same final compiler averaged 22.370 seconds
  for v1 and 5.808 seconds for v2 (74.04% less, 3.85x throughput), while one
  sampled linker peak fell from 1,471.0 to 835.5 MiB (43.20%). The v1 and v2
  object sets linked to the same byte-identical compiler image, and readers
  continue to accept existing v1 caches.
- Retained converged integer-flow and value-type lattices as function-local
  hash indexes during emission instead of converting them back to arrays for
  repeated linear lookup. This reduced the fixed-point self-build from 149.766
  to 126.951 seconds and a cold MiniQuake build from 286.077 to 244.399 seconds
  while preserving exact Python/self-host target bytes.
- Combined integer-flow collection, value-type collection and loop-hot-local
  discovery into one deterministic function-statement traversal. On the final
  fixed-point compiler this reduced a cold MiniQuake build from 352.740 to
  286.077 seconds (18.90%) without changing one target byte; the self-build
  improved from 188.948 to 149.766 seconds (20.74%).
- Reduced self-hosted analysis and `.mlo` allocation traffic: nested-statement
  scans now append directly into capacity-backed worklists, while the paged
  writer supports direct little-endian 16-, 32- and 64-bit fields and UTF-8
  strings without temporary byte objects. MLO serialization uses the direct
  U32 and string paths. Target bytes and the MLO1 format remain unchanged.
- Added `--profile-compiler-batches`, which extends compiler phase profiling
  with deterministic per-function-batch setup, codegen, serialization and
  total timings tagged by module/type prefix.
- Added a deterministic per-fingerprint `.mlo` project cache beneath the exact
  final-artifact cache. If the cached executable is absent, the compiler can
  relink the validated sorted object set without repeating frontend/codegen
  work; publication remains atomic and partial populations are rejected.
- Evaluated and removed a parallel object-writer prototype after it regressed a
  compiler self-build beyond six minutes and roughly 3.6 GiB working set. The
  retained implementation remains serial and deterministic.
- Reduced large `.mlo` link time by pre-sizing global and per-object label maps,
  resolving same-object private relocations through their current shard and
  spacing full label-index collections at bounded 128-object intervals. The
  MLO1 format, section order and emitted target bytes remain unchanged.
- Added a standalone retained-object relink gate that verifies byte identity
  independently of the object-emission coordinator.
- Added fine-grained `synchronized(lock)` blocks with exactly-once lock
  evaluation and guaranteed release on normal, return and propagated-error
  exits, while retaining synchronized variables/functions unchanged.
- Added cross-platform futures/tasks, cooperative cancellation tokens,
  `whenAll`/`whenAny` completion helpers and bounded MPMC channels with
  backpressure, timeouts, close/drain semantics and valid `void` messages.
- Added a native Linux self-host script and completed canonical `.mlo` linking
  for ELF. Large links now stream sections, labels and relocations by object;
  dynamic-import ordering preserves byte identity with monolithic ELF output.
- Fixed self-hosted array-stack truncation that incorrectly called the
  bytes-only `slice()` builtin. Parent-path normalization, assembler patch
  rollback and namespaced enum type-query optimization now retain array values;
  the Linux self-build also verifies project-manifest path handling.
- Aligned package-qualified enum-variant resolution in the Python compiler with
  the self-hosted compiler while preserving local shadowing, restoring exact
  target bytes for the complete language acceptance suite.
- Added `--target windows-x64|linux-x64` and manifest `target` selection. The
  new deterministic ELF64 backend includes the managed runtime, global GC heap,
  TLABs, native Linux threads/synchronization and glibc-compatible `.so` FFI.
- Made the complete public standard library usable on Windows and Linux:
  filesystem, IPv4 TCP/UDP, monotonic/calendar time, locks/semaphores/events and
  shared-value storage use native platform adapters, while cryptography selects
  Windows CNG or Linux OpenSSL 3 behind the same API.
- Added target-neutral platform, path, process and console modules; durable
  positional file I/O with advisory locks and atomic replacement; explicit
  socket options and listener addresses; UUID v4; PBKDF2-SHA-256/SHA-384; and a
  provider-neutral TLS stream contract. Linux builds now diagnose unguarded
  Windows `.dll` imports during validation.
- Completed `std.tls` with native Schannel and OpenSSL 3 client/server
  providers, system or explicit trust, DNS-name verification, SHA-256 leaf
  pinning, TLS 1.2/1.3 minimums, server identities and clean shutdown. Added
  real cross-target handshake tests and fixed the Linux null-address `accept`
  FFI signature exposed by TLS listeners.
- Hardened Linux servers by ignoring `SIGPIPE`, made nonblocking OpenSSL reads
  report retryable readiness, and made exact leaf-pin validation independent
  of a machine CA store while retaining hostname, validity-period and TLS
  server-purpose checks.
- Replaced raw `clone(2)` workers with `pthread_create`/`pthread_join` so every
  Linux thread owns valid glibc TLS for malloc, pthread synchronization and
  native providers. The SysV bridge now preserves MiniLang's nonvolatile XMM
  contract, process termination uses `exit_group`, and Linux thread-pool/GC
  regressions run as part of the target gate.
- Kept extern lookup package-qualified when user functions share a native
  symbol's basename, and synchronized the conservative small-loop unroll
  complexity budget across both compilers. This prevents TLS-heavy Windows
  code bloat while preserving byte-identical Python/self-host targets.
- Made committed-heap growth precede the one emergency full collection at the
  reserved ceiling, so normal heap expansion does not bypass `--gc-limit` or
  repeatedly scan large retained object graphs.
- Fixed `--gc-limit` and `--no-gc-periodic` so generated runtime pressure
  counters receive the requested values in both compilers, including the
  unboxed signed-64-bit disable sentinel used by the self-hosted backend.
- Fixed inactive empty lines shifting source/debug locations in the self-hosted
  conditional preprocessor, and removed quadratic label-array copying from the
  self-hosted ELF linker for large, FFI-heavy Linux programs.
- Removed the remaining large-program relocation bottleneck in the self-hosted
  compiler. Very large monolithic builds now resolve text labels directly and
  materialize only section/IAT overrides, codegen assemblers omit unused full
  call histories while retaining helper discovery, and the `.mlo` linker
  preallocates its object-patch index. These changes preserve target bytes.
- Added real Windows threads over a process-wide, thread-safe managed heap,
  per-thread stacks, cooperative stop-the-world GC and synchronization.
- Added 64 KiB thread-local allocation buffers for lock-free small-object
  allocation in threaded programs while preserving the single global heap.
- Fixed a rare high-CPU safepoint livelock under back-to-back collections by
  atomically republishing resumed workers as parked for the next GC request.
- Added thread arguments, logical thread IDs, status inspection, worker pools,
  locks, semaphores and thread-safe list, hash map and shared-value modules.
- Added `defer`, native FFI output parameters and project manifests with
  content-validated incremental builds.
- Added typed, nested conditional compilation with `#option`, `#const`,
  `#if/#elif/#else/#endif`, `#error`, CLI `-D` overrides and manifest
  `[defines]`, while preserving Python/self-host target-byte parity.
- Added CPU feature detection, native byte-search primitives, CRC-32,
  hardware-dispatched CRC-32C and platform-native cryptography helpers.
- Improved generated-code optimization with known-struct method
  devirtualization/inlining, hot primitive XMM register homes and constant
  integer strength reduction; also improved global/object initialization and
  the memory-bounded self-hosted `.mlo` pipeline while preserving cross-compiler
  target-byte parity.
- Added guarded type-flow specialization for fallible `bytes(...)` results and
  16-byte user-function alignment. This restores compact byte-processing hot
  paths without weakening runtime errors and prevents local size wins from
  shifting later functions onto unstable instruction-cache boundaries.
- Replaced the self-hosted type-flow pass's repeated whole-function fixed-point
  scans with indexed facts and a dependency worklist, keeping compiler-sized
  source builds bounded while preserving emitted target bytes.
- Made package-qualified enum constants available to integer-flow analysis and
  replaced repeated self-hosted candidate-membership scans with indexed,
  monotone validation. This restores Python/self-host target parity without
  slowing large generated programs.
- Expanded cross-compiler, runtime, standard-library, fixed-point and large
  application regression coverage.

## 1.0.0 - 2026-08-22

- First stable, source-only release of the Python reference compiler and the
  self-hosted MiniLang compiler.
