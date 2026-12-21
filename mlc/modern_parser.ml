/*
Copyright 2026 Nils Kopal

Licensed under the Apache License, Version 2.0 (the "License");
you may not use this file except in compliance with the License.
You may obtain a copy of the License at

http://www.apache.org/licenses/LICENSE-2.0

Unless required by applicable law or agreed to in writing, software
distributed under the License is distributed on an "AS IS" BASIS,
WITHOUT WARRANTIES OR CONDITIONS OF ANY KIND, either express or implied.
See the License for the specific language governing permissions and
limitations under the License.
*/

//! Modern program, expression and directive adapters for the shared MiniLang parser.
package mlc.modern_parser

import mlc.minilang_parser as parser
import mlc.modern_lexer as lexer

/// Parse Modern syntax into the shared MiniLang AST.
///
/// Returns an array of program statements, or the first ParseError.
/// @param source Modern source text to tokenize and parse.
/// @param filename Source filename attached to AST nodes and diagnostics.
function parse_program(source, filename)
  return parser.parse_modern_program_tokens(source, filename, lexer.tokenize(source))
end function

/// Parse a Modern program using an existing positioned token stream.
///
/// Returns an array of program statements, or the first ParseError.
/// @param source Original source text corresponding to the supplied tokens.
/// @param filename Source filename attached to AST nodes and diagnostics.
/// @param tokens TokenArena from the Modern lexer, or its ParseError result.
function parse_program_tokens(source, filename, tokens)
  return parser.parse_modern_program_tokens(source, filename, tokens)
end function

/// Recover at statement boundaries while collecting Modern parse diagnostics.
///
/// Returns a ParseKeepResult containing parsed statements and collected errors.
/// @param source Modern source text to tokenize and parse.
/// @param filename Source filename attached to AST nodes and diagnostics.
/// @param max_errors Diagnostic limit; non-positive or non-integer values use 50.
function parse_program_keepgoing(source, filename, max_errors)
  return parser.parse_modern_program_tokens(source, filename, lexer.tokenize(source), true, max_errors)
end function

/// Evaluate compile-time directives using Modern expression and option syntax.
///
/// Returns source with directives and inactive lines blanked to preserve offsets, or a ParseError.
/// @param source Modern source text containing line-oriented directives.
/// @param filename Source filename attached to directive diagnostics.
function preprocess_compile_directives(source, filename)
  return parser.preprocess_compile_directives(source, filename, true)
end function

/// Parse one complete Modern expression and reject trailing tokens.
///
/// Returns the expression AST node, or a ParseError.
/// @param source Modern expression text to tokenize and parse.
/// @param filename Source filename attached to AST nodes and diagnostics.
function parse_expression(source, filename)
  return parser.parse_expression(source, filename, true)
end function
