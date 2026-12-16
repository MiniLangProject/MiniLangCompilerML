# MiniLang 1.3.32

## Standard library

- `std.crypto.x509` adds DER certificate inspection, offline chain validation
  against a supplied root, and PKCS#12 RSA identities with ephemeral keys on
  Windows x64. It supports RSASSA-PKCS1-v1_5 signing and verification with SHA-256.
- `std.net` adds IPv4 parsing, name resolution and local interface discovery,
  plus UDP address binding, local port queries, broadcast, TTL, and nonblocking
  receive. Name resolution, interface enumeration and nonblocking socket
  configuration are available on Windows and Linux.
- Windows UDP receives distinguish an empty nonblocking queue from a zero-length
  datagram, and Winsock send and receive errors propagate through the socket API.

## Downloads

Native packages for Windows x64, Linux x64 and MinUX x64 include the standard
library and SHA-256 sidecars. The matching
[Python reference compiler](https://github.com/MiniLangProject/MiniLangCompilerPy/releases/tag/v1.3.32)
is available as a source archive.
