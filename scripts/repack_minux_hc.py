#!/usr/bin/env python3
"""Pack a large MinUX release compiler into the existing MLNPACK1 format.

This release-only helper uses the matching Python compiler's image packer and
the build host's liblz4 1.10.0 high-compression encoder. The deployed executable
still uses the existing checked-in MiniLang loader and has no liblz4 dependency.
The normal dependency-free compiler packer is unchanged.

Example, from this repository:
  python3 scripts/repack_minux_hc.py --input build/mlc_minux_unpacked \
      --output build/mlc_minux --python-compiler-root ../MiniLangCompilerPy

The input must be an unpacked, compiler-generated MinUX ELF. The output and its
``.packing.json`` provenance sidecar must not exist. Packing proves an exact
roundtrip and enforces the existing 16 MiB image limit before writing either.
"""
from __future__ import annotations

import argparse
import ctypes
import ctypes.util
import hashlib
import importlib
import json
from pathlib import Path
import sys


class Lz4HighCompression:
    """Use a version-pinned raw LZ4 encoder without changing the loader format."""

    def __init__(self, library: str | None, expected_version: str) -> None:
        self.library_name = library or ctypes.util.find_library("lz4")
        if not self.library_name:
            raise RuntimeError("liblz4 was not found; pass --lz4-library PATH")
        self.library = ctypes.CDLL(self.library_name)
        self.library.LZ4_versionString.argtypes = []
        self.library.LZ4_versionString.restype = ctypes.c_char_p
        self.version = self.library.LZ4_versionString().decode("ascii")
        if self.version != expected_version:
            raise RuntimeError(
                f"expected liblz4 {expected_version}, found {self.version}; "
                "use the recorded release build dependency")
        self.library.LZ4_compressBound.argtypes = [ctypes.c_int]
        self.library.LZ4_compressBound.restype = ctypes.c_int
        self.library.LZ4_compress_HC.argtypes = [
            ctypes.c_char_p, ctypes.c_void_p, ctypes.c_int, ctypes.c_int,
            ctypes.c_int,
        ]
        self.library.LZ4_compress_HC.restype = ctypes.c_int
        self.level = 12
        self.code_bytes = 0
        self.compressed_code_bytes = 0

    def encode(self, data: bytes) -> bytes:
        """Produce a standard raw block accepted by both existing decoders."""
        if not 0 < len(data) < 0x7E000000:
            raise ValueError("unsupported LZ4 input size")
        capacity = self.library.LZ4_compressBound(len(data))
        if capacity <= 0:
            raise ValueError("liblz4 rejected the input size")
        output = ctypes.create_string_buffer(capacity)
        written = self.library.LZ4_compress_HC(
            data, output, len(data), capacity, self.level)
        if written <= 0:
            raise RuntimeError("liblz4 high-compression encoding failed")
        self.code_bytes = len(data)
        self.compressed_code_bytes = written
        return output.raw[:written]


def load_packer(root: Path):
    """Load only the explicitly selected matching Python compiler checkout."""
    root = root.resolve(strict=True)
    expected = root / "mlc" / "native_packing.py"
    if not expected.is_file():
        raise FileNotFoundError(f"Python compiler packer is missing: {expected}")
    sys.path.insert(0, str(root))
    packer = importlib.import_module("mlc.native_packing")
    if Path(packer.__file__).resolve() != expected:
        raise RuntimeError("a different Python compiler packer is already loaded")
    return packer


def pack_with_encoder(packer, original: bytes, encoder: Lz4HighCompression) -> bytes:
    """Reuse all existing image layout, checksum, limit and roundtrip checks."""
    previous = packer.lz4_encode
    try:
        # This command is a separate, single-threaded build process. Restore the
        # callback even on failure; no installed compiler source is modified.
        packer.lz4_encode = encoder.encode
        return packer.pack_image(original)
    finally:
        packer.lz4_encode = previous


def main() -> int:
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("--input", type=Path, required=True)
    parser.add_argument("--output", type=Path, required=True)
    parser.add_argument("--python-compiler-root", type=Path, required=True)
    parser.add_argument("--lz4-library", help="path to the build host's liblz4")
    parser.add_argument("--expected-lz4-version", default="1.10.0")
    args = parser.parse_args()
    source = args.input.resolve(strict=True)
    output = args.output.resolve()
    provenance = Path(str(output) + ".packing.json")
    if source == output or output.exists() or provenance.exists():
        parser.error("output and provenance sidecar must be new paths")
    packer = load_packer(args.python_compiler_root)
    original = source.read_bytes()
    if not packer.is_minux_elf(original) or original[-8:] == packer.MAGIC:
        parser.error("input must be an unpacked MiniLang MinUX ELF")
    encoder = Lz4HighCompression(args.lz4_library, args.expected_lz4_version)
    packed = pack_with_encoder(packer, original, encoder)
    if len(packed) > 16 * 1024 * 1024:
        raise RuntimeError("packed MinUX image exceeds the existing 16 MiB limit")
    report = {
        "format": "MLNPACK1",
        "compressor": "LZ4 HC",
        "compressorVersion": encoder.version,
        "compressionLevel": encoder.level,
        "buildLibrary": encoder.library_name,
        "runtimeDependencyAdded": False,
        "loaderChanged": False,
        "originalBytes": len(original),
        "originalSha256": hashlib.sha256(original).hexdigest(),
        "codeBytes": encoder.code_bytes,
        "compressedCodeBytes": encoder.compressed_code_bytes,
        "packedBytes": len(packed),
        "packedSha256": hashlib.sha256(packed).hexdigest(),
        "loaderLimitBytes": 16 * 1024 * 1024,
        "exactRoundtripVerified": True,
    }
    output.parent.mkdir(parents=True, exist_ok=True)
    with output.open("xb") as stream:
        stream.write(packed)
    output.chmod(source.stat().st_mode & 0o777)
    with provenance.open("x", encoding="utf-8") as stream:
        stream.write(json.dumps(report, indent=2) + "\n")
    print(json.dumps(report, indent=2))
    return 0


if __name__ == "__main__":
    raise SystemExit(main())
