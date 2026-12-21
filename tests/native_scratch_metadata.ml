// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
// ASM scratch operands must contain the same Num(0) node in both dialects.
import mlc.minilang_parser as parser
import mlc.modern_parser as modern
import mlc.native_module_metadata as metadata
import mlc.native_module_ast as nativeAstCodec
import mlc.tools as tools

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

function checkProgram(program, label)
  operand = program[0].body[0].expr.args[0]
  checkEq(tools.ast_kind(operand), "Num", label + " scratch kind")
  checkEq(tools.ast_value(operand), 0, label + " scratch value")
  projected = nativeAstCodec.project(operand)
  checkEq(typeof(projected), "array", label + " portable scratch node")
  restored = nativeAstCodec.restore(projected)
  checkEq(tools.ast_kind(restored), "Num", label + " restored scratch kind")
  checkEq(tools.ast_value(restored), 0, label + " restored scratch value")
end function

function main(args)
  parser.set_compile_target("linux-x64")
  classic = "function probe() returns int\n return asm x64(scratch temp as int) returns int\n mov temp, 37\n mov result, temp\n end asm\nend function\n"
  modernSource = "int probe() { return asm x64<int>(scratch int temp) { mov temp, 37; mov result, temp; }; }"
  classicProgram = parser.parse_program(classic, "fixture.ml")
  modernProgram = modern.parse_program(modernSource, "fixture.ml2")
  checkProgram(classicProgram, "Classic")
  checkProgram(modernProgram, "Modern")
  classicRecord = metadata.source_record("f:fixture", "", classicProgram)
  modernRecord = metadata.source_record("f:fixture", "", modernProgram)
  checkEq(metadata.same_identity(classicRecord[3], modernRecord[3]), true, "Classic/Modern complete content identity")
  if failures != 0 then
    print "[FAIL] Native scratch metadata checks: " + failures + "/" + checks
    return 1
  end if
  print "[OK] Native scratch metadata checks: " + checks
  return 0
end function
