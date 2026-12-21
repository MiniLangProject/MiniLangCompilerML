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

//! Modern source tokenization through the shared positioned token arena.
package mlc.modern_lexer

import mlc.minilang_parser as parser

/// Lex Modern syntax directly into the shared positioned TokenArena.
///
/// Returns a TokenArena, or a ParseError describing a lexical failure.
/// @param source Modern source text whose original offsets are retained.
function tokenize(source)
  return parser.tokenize_modern(source)
end function
