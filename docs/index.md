---
layout: default
title: MiniLangCompilerML
description: Self-hosted MiniLang compiler and native toolchain.
---

[MiniLang 1.3.49 release](https://github.com/MiniLangProject/MiniLangCompilerML/releases/tag/v1.3.49) · [Source repository](https://github.com/MiniLangProject/MiniLangCompilerML)

## Get started

Download the package for [Windows x64](https://github.com/MiniLangProject/MiniLangCompilerML/releases/download/v1.3.49/MiniLangCompilerML-1.3.49-windows-x64.zip) or [Linux x64](https://github.com/MiniLangProject/MiniLangCompilerML/releases/download/v1.3.49/MiniLangCompilerML-1.3.49-linux-x64.tar.gz) and extract the full archive. Each includes the compiler, the standard library, `mlfmt` and `mltest`.

```text
.\mlc.exe examples/hello.ml2 hello.exe --target windows-x64 -I .
./mlc examples/hello.ml2 hello --target linux-x64 -I .
```

The [Python reference compiler](https://minilangproject.github.io/MiniLangCompilerPy/) provides the bootstrap implementation.

## Language guides

- [Language reference](LANGUAGE_REFERENCE.md)
- [Classic and Modern syntax](ML2.md)
- [Classes, method overloads, inheritance, `override` and `super`](OOP.md)
- [Platform services](PLATFORM_SERVICES.md)
- [Native libraries and FFI](NATIVE_LIBRARIES.md)
- [Incremental builds](INCREMENTAL_BUILDS.md)

## API reference

- [Standard library](api/std/html/index.html)
- [Self-hosted compiler API](api/compiler/html/index.html)
