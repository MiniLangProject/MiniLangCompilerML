# MiniLang 1.3.30

The `std.math.bigint` package provides signed arbitrary-precision integers,
decimal and little-endian byte conversions, and modular arithmetic. A prepared
modulus can be reused across multiplications and exponentiations. Exponentiation
also accepts an optional cancellation callback.

Resource enumeration now builds its entry list in linear time. Hash maps rebuild
at high occupied load to shorten probes after frequent deletions. The fast sort
switches to heapsort when the partition depth limit is reached, and the stable
sort recognizes already ordered arrays before allocating a merge buffer.

Long substring searches use a linear-time fallback once SIMD candidate
verification spends its comparison budget. The test runner collects results
in a growable list, generated `mltest` runners preallocate their case arrays,
and the thread pool tracks active completion listeners directly.

The [benchmark report and raw data](https://github.com/MiniLangProject/MiniLangCompilerML/tree/v1.3.30/docs/reports/stdlib-algorithms-2026-12-16) show the effects on large inputs and the added cost in some short-search and small-listener cases.

## Downloads

Native compiler packages are available for Windows x64, Linux x64 and MinUX x64.
Each archive has a SHA-256 sidecar. The matching
[Python reference compiler](https://github.com/MiniLangProject/MiniLangCompilerPy/releases/tag/v1.3.30)
is available as source.
