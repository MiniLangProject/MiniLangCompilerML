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

// Source loading, line mapping and parser integration for compiler clients.
//! Provides the mlc frontend package.

package mlc.frontend
import std.fs as fs
import mlc.minilang_parser as parser
import mlc.modern_parser as modern_parser
import mlc.modern_lexer as modern_lexer
import std.string as s
import mlc.incremental as incremental
import mlc.tools as t

/// Source text, parsed program and normalized diagnostics returned together.
struct FrontendParseResult
  /// Source associated with `FrontendParseResult`.
  source,
  /// Program associated with `FrontendParseResult`.
  program,
  /// Errors associated with `FrontendParseResult`.
  errors,
end struct

/// Process inline in the shared MiniLang front end.
/// @internal
function inline _is_space_byte(ch)
  return ch == 32 or ch == 9 or ch == 10 or ch == 13
end function

/// Process inline in the shared MiniLang front end.
/// @internal
function inline _is_digit_byte(ch)
  return ch >= 48 and ch <= 57
end function

/// Process inline in the shared MiniLang front end.
/// @internal
function inline _is_alnum_byte(ch)
  return (ch >= 48 and ch <= 57) or (ch >= 65 and ch <= 90) or (ch >= 97 and ch <= 122)
end function

/// Process normalize frontend error in the shared MiniLang front end.
/// @internal
function _normalize_frontend_error(err, fallback_path)
  if typeof(err) != "struct" then
    return err
  end if
  if typeof(err.message) != "string" then
    return err
  end if
  fn = ""
  if typeof(err.filename) == "string" then
    fn = err.filename
  end if
  if fn != "" then
    return err
  end if
  p = 0
  if typeof(err.pos) == "int" then
    p = err.pos
  end if
  return parser.newParseError(err.message, p, fallback_path)
end function

/// Process normalize frontend errors in the shared MiniLang front end.
/// @internal
function _normalize_frontend_errors(errors, fallback_path)
  if typeof(errors) != "array" or len(errors) <= 0 then
    return []
  end if

  chunks = []
  tail = []
  for i = 0 to len(errors) - 1
    err = _normalize_frontend_error(errors[i], fallback_path)
    app = t.arr_chunked_push(chunks, tail, err, 32)
    chunks = app[0]
    tail = app[1]
  end for
  return t.arr_chunked_finish(chunks, tail)
end function

/// Distinguish a decimal exponent sign from subtraction after an identifier.
/// @internal
function _is_exponent_sign(raw, pos)
  if pos < 2 then return false end if
  preceding = raw[pos - 1]
  if preceding != 101 and preceding != 69 then return false end if
  j = pos - 2
  if not _is_digit_byte(raw[j]) then return false end if
  while j >= 0 and (_is_digit_byte(raw[j]) or raw[j] == 46)
    j = j - 1
  end while
  return j < 0 or (not _is_alnum_byte(raw[j]) and raw[j] != 95)
end function

/// Normalize comments/newlines while preserving source offsets for diagnostics. Operate on one capacity-backed UTF-8 byte buffer: the previous character- string builder allocated one managed string and one array slot per source byte, which dominated frontend memory on large self-hosted compilations.
/// @param src Value supplied for `src`.
function normalize_code_for_tokenizer(src)
  if typeof(src) != "string" then
    return ""
  end if

  raw = bytes(src)
  n = len(raw)
  if n <= 0 then return "" end if

  // Preserve the no-op fast path. Only CRLF pairs and minus tokens can change
  // the source; all other UTF-8 bytes can be returned without another copy.
  needs_rewrite = false
  for scan = 0 to n - 1
    ch_scan = raw[scan]
    if ch_scan == 45 then
      needs_rewrite = true
      break
    end if
    if ch_scan == 13 and scan + 1 < n and raw[scan + 1] == 10 then
      needs_rewrite = true
      break
    end if
  end for
  if needs_rewrite == false then return src end if

  // At most two separator spaces are inserted for each consumed '-' byte, so
  // twice the input size plus a small guard is a strict practical upper bound.
  output_buf = bytes((n * 2) + 16, 0)
  out_pos = 0
  last_nonspace = -1
  i = 0
  in_string = false
  in_line_comment = false
  escape = false

  while i < n
    c = raw[i]

    // Match the historical replaceAll("\r\n", "\n") preprocessing without
    // allocating a second complete source string.
    if c == 13 and i + 1 < n and raw[i + 1] == 10 then
      c = 10
      i = i + 1
    end if

    if in_line_comment then
      output_buf[out_pos] = c
      out_pos = out_pos + 1
      if _is_space_byte(c) == false then last_nonspace = c end if
      if c == 10 then in_line_comment = false end if
      i = i + 1
      continue
    end if

    if in_string == false and c == 47 and i + 1 < n and raw[i + 1] == 47 then
      output_buf[out_pos] = 47
      output_buf[out_pos + 1] = 47
      out_pos = out_pos + 2
      last_nonspace = 47
      i = i + 2
      in_line_comment = true
      continue
    end if

    if in_string then
      output_buf[out_pos] = c
      out_pos = out_pos + 1
      if _is_space_byte(c) == false then last_nonspace = c end if
      if escape then
        escape = false
      else
        if c == 92 then
          escape = true
        else
          if c == 34 then
            in_string = false
          end if
        end if
      end if
      i = i + 1
      continue
    end if

    if c == 34 then
      output_buf[out_pos] = c
      out_pos = out_pos + 1
      last_nonspace = c
      in_string = true
      i = i + 1
      continue
    end if

    if c == 45 and i + 1 < n and _is_digit_byte(raw[i + 1]) and not _is_exponent_sign(raw, i) then
      p = last_nonspace
      if _is_alnum_byte(p) or p == 95 or p == 41 or p == 93 then
        output_buf[out_pos] = 32
        output_buf[out_pos + 1] = 45
        output_buf[out_pos + 2] = 32
        out_pos = out_pos + 3
        last_nonspace = 45
        i = i + 1
        continue
      end if
    end if

    output_buf[out_pos] = c
    out_pos = out_pos + 1
    if _is_space_byte(c) == false then last_nonspace = c end if
    i = i + 1
  end while

  if out_pos <= 0 then return "" end if
  if out_pos < len(output_buf) then output_buf = slice(output_buf, 0, out_pos) end if
  decoded = decode(output_buf)
  if typeof(decoded) != "string" then return "" end if
  return decoded
end function

/// Select the grammar for one file. An override applies only to this call.
/// @param path Source filename whose extension selects the grammar in auto mode.
/// @param syntax Explicit classic/modern grammar or auto; invalid values return empty.
function source_syntax(path, syntax = "auto")
  if syntax == "classic" or syntax == "modern" then return syntax end if
  if syntax != "auto" then return "" end if
  if s.endsWith(s.toLowerAscii(path), ".ml2") then return "modern" end if
  return "classic"
end function

/// Read the source used by diagnostics without rewriting Modern offsets.
/// @param path Source file to read from the filesystem.
/// @param syntax Grammar selection used to decide whether Classic normalization is needed.
function read_source(path, syntax = "auto")
  source = fs.readAllText(path)
  if typeof(source) != "string" then return source end if
  if source_syntax(path, syntax) == "modern" then return source end if
  return normalize_code_for_tokenizer(source)
end function

/// Load and parse one file with either grammar into the shared MiniLang AST.
/// @param path Path to operate on.
/// @param syntax Grammar override for this file only.
function parse_program(path, syntax = "auto")
  r = fs.readAllText(path)
  if typeof(r) == "error" then return r end if
  dialect = source_syntax(path, syntax)
  if dialect == "" then
    return FrontendParseResult(r, [], [parser.newParseError("syntax must be auto, classic or modern", 0, path)])
  end if
  incremental.recordSource(path, r, dialect)
  code = r
  source_for_tokens = r
  if dialect == "modern" then
    source_for_tokens = modern_parser.preprocess_compile_directives(code, path)
  else
    code = normalize_code_for_tokenizer(r)
    source_for_tokens = parser.preprocess_compile_directives(code, path)
  end if
  if typeof(source_for_tokens) == "struct" and typeof(try(source_for_tokens.message)) == "string" then
    return FrontendParseResult(code, [], [_normalize_frontend_error(source_for_tokens, path)])
  end if
  prog = void
  if incremental.enabled() then
    tokens = parser.token_cache_import(incremental.loadTokens(source_for_tokens, dialect))
    if typeof(tokens) != "struct" then
      if dialect == "modern" then
        tokens = modern_lexer.tokenize(source_for_tokens)
      else
        tokens = parser.tokenize(source_for_tokens)
      end if
      if typeof(tokens) == "struct" and typeof(try(tokens.message)) != "string" then
        incremental.storeTokens(source_for_tokens, parser.token_cache_export(tokens), dialect)
      end if
    end if
    if dialect == "modern" then
      prog = modern_parser.parse_program_tokens(source_for_tokens, path, tokens)
    else
      prog = parser.parse_program_tokens(source_for_tokens, path, tokens)
    end if
  else
    if dialect == "modern" then
      prog = modern_parser.parse_program(source_for_tokens, path)
    else
      prog = parser.parse_program(source_for_tokens, path)
    end if
  end if
  if typeof(prog) == "struct" and typeof(try(prog.message)) == "string" then
    return FrontendParseResult(code, [], [_normalize_frontend_error(prog, path)])
  end if
  return FrontendParseResult(code, prog, [])
end function

/// Report frontend availability; the self-host build links it statically.
/// @param path Path to operate on.
function load_minilang_frontend(path)
  return true
end function

/// Parse one file while collecting up to max_errors syntax diagnostics.
/// @param path Path to operate on.
/// @param max_errors Maximum number of reported syntax errors.
/// @param syntax Grammar override for this file only.
function parse_program_keepgoing(path, max_errors, syntax = "auto")
  r = fs.readAllText(path)
  if typeof(r) == "error" then return r end if
  dialect = source_syntax(path, syntax)
  if dialect == "" then
    return FrontendParseResult(r, [], [parser.newParseError("syntax must be auto, classic or modern", 0, path)])
  end if
  incremental.recordSource(path, r, dialect)
  code = r
  source_for_tokens = r
  if dialect == "modern" then
    source_for_tokens = modern_parser.preprocess_compile_directives(code, path)
  else
    code = normalize_code_for_tokenizer(r)
    source_for_tokens = parser.preprocess_compile_directives(code, path)
  end if
  if typeof(source_for_tokens) == "struct" and typeof(try(source_for_tokens.message)) == "string" then
    return FrontendParseResult(code, [], [_normalize_frontend_error(source_for_tokens, path)])
  end if
  keep = void
  if dialect == "modern" then
    keep = modern_parser.parse_program_keepgoing(source_for_tokens, path, max_errors)
  else
    keep = parser.parse_program_keepgoing(source_for_tokens, path, max_errors)
  end if
  if typeof(keep) == "struct" then
    return FrontendParseResult(code, keep.program, _normalize_frontend_errors(keep.errors, path))
  end if
  return FrontendParseResult(code, [], [parser.newParseError("keepgoing parser returned invalid result", 0, path)])
end function
