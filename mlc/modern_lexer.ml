package mlc.modern_lexer

import mlc.minilang_parser as parser

/// Lex Modern syntax directly into the shared positioned TokenArena.
function tokenize(source)
  return parser.tokenize_modern(source)
end function
