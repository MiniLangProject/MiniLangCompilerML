# Binary compiler packages

Release 1.3.21 provides Windows x64 ZIP, Linux x64 tar.gz and MinUX x64 tar.gz
packages. Each contains a native compiler (`mlc.exe` or `mlc`), matching `std/`
sources, runtime libraries, Classic and Modern examples, license notices,
documentation, release notes and BUILD_INFO.json. Windows/Linux packages also
include the `mlfmt` formatter and `mltest` discovery/generator tools. Every download has a SHA-256 sidecar.
The compilers run without a Python installation.

## Release 1.3.21 checksums

The download archives are `MiniLangCompilerML-1.3.21-windows-x64.zip` and
`MiniLangCompilerML-1.3.21-linux-x64.tar.gz`, plus
`MiniLangCompilerML-1.3.21-minux-x64.tar.gz`. Verify each archive with its
adjacent `.sha256` download on the [release page](https://github.com/MiniLangProject/MiniLangCompilerML/releases/tag/v1.3.21).
The `BUILD_INFO.json` inside each archive records the executable SHA-256 and
the exact tagged compiler-source revision.

| Executable | Bytes | SHA-256 |
| --- | ---: | --- |
| Windows `mlc.exe` | 74,548,736 | `b1e465f6718de417110705db76f9a47277193cf0d2072fa21cd98217dfb30307` |
| Linux `mlc` | 74,570,224 | `b007bef583c48e5a6f4a4494ce32a348fbce723be407822d885808ece582c34c` |
| MinUX `mlc` (packed) | 16,622,054 | `180276e4bb1c622089ad6166d6f8aa42e3852e9233b816d259038c86303c27d8` |

Extract the whole package before use. From its directory, on Windows:

```powershell
./mlc.exe --version
./mlc.exe examples/hello.ml hello.exe --target windows-x64 -I .
./hello.exe
```

For source-level debugging, compile with `--debug-info`; add `--pdb` for a
matching Windows PDB. PDB generation requires MSVC x64 `link.exe`. See the
[debugging guide](docs/DEBUGGING.md).

For concurrent-GC heap-monitor timings on Windows, compile with
`--gc-concurrent --gc-lock-profile` and read `gc_lock_stat(index)` after a
representative run. See the [language reference](docs/LANGUAGE_REFERENCE.md)
for the category and index map.

On Linux:

```sh
./mlc --version
./mlc examples/hello.ml hello --target linux-x64 -I .
./hello
```

On MinUX, first build/update the [required kernel changes](https://github.com/n1k0m0/MinUX/commit/3675df7)
and its matching driver modules, then install the included shared libraries in
`/lib`. Preserve `third-party/minux` and install a trusted CA bundle when using
TLS certificate verification. From the extracted package directory:

```sh
chmod +x mlc runtimes/minux-x64/*.so
./mlc --version
./mlc examples/hello.ml hello --target minux-x64 -I . --pack
./hello
```

The MinUX compiler is packed to satisfy the 16 MiB loader limit. Its runtime
manifest records every bundled library hash. See [MINUX.md](docs/MINUX.md) for
native filesystem, networking, media and GUI limits. Source for all MinUX
adapters and the Mbed TLS license are included.

The Linux tar archive preserves the executable bits. Release 1.3.21 was built
and executed on Linux x86-64. Windows and MinUX images were cross-compiled;
Windows/Wine and MinUX guest execution were unavailable on this build host.
Older Linux distributions and musl-based systems are not covered. See the
[release verification report](docs/reports/release-1.3.21-version-matrix.json)
for the build and regression results. Keep `-I /path/to/extracted/package`
when building from another directory so standard-library imports resolve.
Windows remains the compiler's default output target; select `--target linux-x64`
explicitly when producing Linux applications. Either host compiler can emit
all three targets, but the resulting program runs on its selected target OS.

The manifest identifies the 1.3.21 compiler-source revision and executable hash.
Source archives remain available alongside the binary assets generated for this
release.

The accelerated IEEE CRC32 helper includes Intel ISA-L-derived code. Include
[THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) with distributions of generated
programs using that helper.

## Modern source and tools

Use `.ml2` for brace/semicolon syntax, including
`for (int i = 0; i < 10; i++) { ... }`. Classic `.ml` remains supported, and
modules in either dialect can import the other. The full language guide and
grammar are included as [ML2.md](docs/ML2.md) and
[ML2_GRAMMAR.ebnf](docs/ML2_GRAMMAR.ebnf).

```sh
./mlc examples/hello.ml2 modern-hello --target linux-x64 -I .
./modern-hello
./mlfmt examples/hello.ml2 --inplace
```

On Windows use `mlc.exe` / `mlfmt.exe` and `--target windows-x64`. The bundled
`mltest` accepts both source extensions for `list` and `generate`. The MinUX
package includes the compiler and both examples; the formatter/test tools
currently require Windows or Linux host filesystem metadata APIs.

## Incremental builds

Add `--incremental-cache build/compiler-cache` to direct compiler invocations
to reuse compatible native functions after source edits. Project manifests
enable this automatically unless `incremental = false` is selected.
Use `--no-incremental` to bypass all cache reads and writes for one build.

The frontend and linker still run after edits; declaration, inline or layout
changes can require additional functions to be rebuilt. Cache population has
a time and memory cost. See the [included guide](docs/INCREMENTAL_BUILDS.md)
and [evaluation](docs/reports/INCREMENTAL_BUILDS_2026-10-29.md).

## Optional executable packing

The Windows/Linux compilers are unpacked; the MinUX compiler is packed. To pack your programs without external
tools, use `--pack`; the generated executable decompresses its code in memory
on startup. The older UPX method remains available with `--pack=upx --upx PATH`.
See [the included guide](docs/EXECUTABLE_PACKING.md) for exact unpacking,
startup/memory trade-offs and signing constraints.

## Native media runtime

Release 1.3.21 packages include the native-media
bridge source and the matching prebuilt runtime. BUILD_INFO.json records that
bridge's ABI, relative path and SHA-256.

The video and MinUX runtime sources are unchanged from 1.3.20. Their prebuilt
libraries are reused from the official 1.3.20 packages after verifying the
archive and library hashes. The compiler executables are newly built from
the 1.3.21 sources.

Applications importing `std.video` or `std.audio` must deploy the matching file from
`runtimes/<target>/` beside the generated executable. Windows supplies Media
Foundation. Linux additionally needs the GStreamer 1.x runtime and plugins for
the formats the application accepts. The portable bridge source and build
instructions are included under `native/video/`; cross-target builds can
build the other target's bridge from that source.

This package contains the native, self-hosted MiniLang compiler. Its
executable has no Python runtime dependency.

## Building binary releases

Build `build/mlc_win64.exe` with `build.ps1` on Windows and `build/mlc_linux_x64`
with `build.sh` on Linux. Build the target's native-video bridge before
running the development packaging helper:

```powershell
.\native\video\windows\build.ps1
.\build\mlc_win64.exe tools/mlfmt.ml build/mlfmt.exe --target windows-x64 -I .
.\build\mlc_win64.exe tools/mltest.ml build/mltest.exe --target windows-x64 -I .
python scripts/package_binary.py --binary build/mlc_win64.exe --platform windows-x64 --version 1.3.21 --mlfmt build/mlfmt.exe --mltest build/mltest.exe
```

```sh
sh native/video/linux/build.sh
./build/mlc_linux_x64 tools/mlfmt.ml build/mlfmt --target linux-x64 -I .
./build/mlc_linux_x64 tools/mltest.ml build/mltest --target linux-x64 -I .
python scripts/package_binary.py --binary build/mlc_linux_x64 --platform linux-x64 --version 1.3.21 --mlfmt build/mlfmt --mltest build/mltest
```

Archives and checksum sidecars are written to `build/releases`. Python is used
only for this packaging helper; the distributed compiler needs no Python.
The compiler-source version tag must be available locally for the manifest.
