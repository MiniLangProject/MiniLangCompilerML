// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
// Exercise the real parser and native metadata projection/restoration before
// collecting FFI declarations. No fixture DLL/SO is loaded by this test.
import mlc.compiler as compiler
import mlc.minilang_parser as parser
import mlc.native_module_metadata as metadata
import mlc.native_module_ast as nativeAstCodec

failures = 0
checks = 0

function checkEq(actual, expected, label)
  global failures, checks
  checks += 1
  if actual != expected then
    failures += 1
    print "[FAIL] " + label
    print actual
    print expected
  end if
end function

function declarations(packageName, body, native = true)
  prefix = ""
  id = "f:../global.ml"
  if packageName != "" then
    prefix = "package " + packageName + "\n"
    id = "p:" + packageName
  end if
  program = parser.parse_program(prefix + body, "fixture/../" + packageName + ".ml")
  if not native then return program end if
  record = metadata.source_record(id, packageName, program)
  restored = nativeAstCodec.restore(record[2])
  checkEq(metadata.validate_interface(restored, id, packageName), true, "valid restored declaration interface")
  return restored
end function

function checkPackages(native)
  body = "extern struct Point\n x as i64\n y as i64\nend struct\nextern function inspect(point as Point) from \"fixture.so\" returns i32\n"
  first = declarations("fixture.first", body, native)
  second = declarations("fixture.second", body, native)
  layouts = compiler.collect_extern_structs(first + second)
  signatures = compiler.collect_extern_sigs(first + second)
  checkEq(len(layouts), 2, "distinct package layouts")
  checkEq(len(signatures), 2, "distinct package signatures")
  for index = 0 to 1
    packageName = "fixture.first"
    if index == 1 then packageName = "fixture.second" end if
    checkEq(layouts[index].qname, packageName + ".Point", "qualified struct")
    checkEq(layouts[index].size, 16, "struct layout")
    checkEq(signatures[index].qname, packageName + ".inspect", "qualified extern")
    checkEq(signatures[index].params[0].ty, packageName + ".Point", "qualified struct parameter")
  end for
end function

function checkErrors(native)
  body = "extern function probe() from \"fixture.so\" returns int\n"
  duplicate = declarations("fixture.duplicate", body + body, native)
  result = try(compiler.collect_extern_sigs(duplicate))
  checkEq(typeof(result), "error", "duplicate extern rejected")
  if typeof(result) == "error" then checkEq(result.message, "Duplicate extern function declaration: fixture.duplicate.probe", "duplicate diagnostic") end if
  body = "extern struct Point\n x as i32\nend struct\n"
  duplicate = declarations("fixture.duplicate", body + body, native)
  result = try(compiler.collect_extern_structs(duplicate))
  checkEq(typeof(result), "error", "duplicate struct rejected")
  if typeof(result) == "error" then checkEq(result.message, "Duplicate extern struct declaration: fixture.duplicate.Point", "struct duplicate diagnostic") end if
  external = "extern function probe() from \"fixture.so\" returns int\n"
  user = "function probe()\n return 7\nend function\n"
  for each bodyOrder in [external + user, user + external]
    conflicting = declarations("fixture.conflict", bodyOrder, native)
    result = try(compiler.collect_extern_sigs(conflicting))
    checkEq(typeof(result), "error", "function and extern conflict rejected")
    if typeof(result) == "error" then checkEq(result.message, "Name conflict: fixture.conflict.probe is declared as both a function and an extern function", "conflict diagnostic") end if
  end for
  unrelated = declarations("fixture.external", external, native) + declarations("fixture.user", user, native)
  signatures = compiler.collect_extern_sigs(unrelated)
  checkEq(len(signatures), 1, "unrelated user function accepted")
  checkEq(signatures[0].qname, "fixture.external.probe", "unrelated user package preserved")
end function

function main(args)
  parser.set_compile_target("linux-x64")
  for each native in [false, true]
    checkPackages(native)
    checkErrors(native)
  end for
  body = "extern function _open(path as cstr, flags as int, mode as u32) from \"libc.so.6\" symbol \"open\" returns i32\n"
  openProgram = declarations("std._linux_fs", body) + declarations("std.io.file", body)
  signatures = compiler.collect_extern_sigs(openProgram)
  checkEq(signatures[0].qname, "std._linux_fs._open", "first native open package")
  checkEq(signatures[1].qname, "std.io.file._open", "second native open package")
  checkEq(signatures[0].symbol_name, "open", "physical symbol unchanged")
  checkEq(signatures[1].params[0].ty, "cstr", "scalar type unchanged")
  body = "namespace inner\nextern struct Point\n x as i32\nend struct\nextern function probe(out point as Point, out other as Point) from \"fixture.so\" returns bool\nend namespace\n"
  nested = declarations("fixture.namespaced", body)
  nested[1].body[1].params[1].ty = "fixture.outer.Point"
  signatures = compiler.collect_extern_sigs(nested)
  checkEq(signatures[0].qname, "fixture.namespaced.inner.probe", "nested namespace")
  checkEq(signatures[0].params[0].ty, "fixture.namespaced.inner.Point", "nested struct parameter")
  checkEq(signatures[0].params[1].ty, "fixture.outer.Point", "already qualified parameter unchanged")
  checkEq(signatures[0].params[0].is_out, true, "out flag preserved")
  body = "extern function probe() from \"fixture.so\" returns int\n"
  globalProgram = declarations("", body)
  signatures = compiler.collect_extern_sigs(globalProgram)
  checkEq(signatures[0].qname, "probe", "global native extern stays global")
  identity = "<native:f:../CaseSensitive/../module.ml>"
  checkEq(compiler._path_norm_cached(identity), identity, "native identity is not a filesystem path")
  checkEq(compiler._path_eq(identity, "<native:f:../module.ml>"), false, "native identity segments remain distinct")
  if failures != 0 then
    print "[FAIL] Native extern package checks: " + failures + "/" + checks
    return 1
  end if
  print "[OK] Native extern package checks: " + checks
  return 0
end function
