// Build on an established host to exercise native macOS lowering independently
// of the full compiler driver. The regular regression suite uses the driver.
import mlc.macos_arm64 as macos
import mlc.minilang_parser as parser
import std.fs as fs

function main(args)
  if len(args) != 2 then return 2 end if
  source = fs.readAllText(args[0])
  parser.set_compile_target("macos-arm64")
  program = try(parser.parse_program(source, args[0]))
  if typeof(program) == "error" then print program.message; return 2 end if
  program = try(parser.prepare_language_features(program))
  if typeof(program) == "error" then print program.message; return 2 end if
  image = try(macos.compile_program(program, [], args[0]))
  if typeof(image) == "error" then print image.message; return 2 end if
  fs.writeAllBytes(args[1], image)
  return 0
end function
