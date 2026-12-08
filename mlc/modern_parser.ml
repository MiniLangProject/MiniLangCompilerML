package mlc.modern_parser

import mlc.minilang_parser as parser
import mlc.modern_lexer as lexer

/// Parse Modern syntax into the shared MiniLang AST.
function parse_program(source, filename)
  return parser.parse_modern_program_tokens(source, filename, lexer.tokenize(source))
end function

function parse_program_tokens(source, filename, tokens)
  return parser.parse_modern_program_tokens(source, filename, tokens)
end function

function parse_program_keepgoing(source, filename, max_errors)
  return parser.parse_modern_program_tokens(source, filename, lexer.tokenize(source), true, max_errors)
end function

function preprocess_compile_directives(source, filename)
  return parser.preprocess_compile_directives(source, filename, true)
end function

function parse_expression(source, filename)
  return parser.parse_expression(source, filename, true)
end function
