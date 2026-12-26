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

// Tokenizer, AST records and recursive-descent parser for MiniLang syntax.
//! Provides the mlc minilang_parser package.

package mlc.minilang_parser
import std.string as s
import std.string_builder as sb
import mlc.tools as t

#if TARGET_OS == "windows"
/// Returns parse strtod.
/// @internal
extern function _parse_strtod(text as cstr, endptr as ptr) from "msvcrt.dll" symbol "strtod" returns double
#else
/// Returns parse strtod.
/// @internal
#if TARGET_OS == "macos"
extern function _parse_strtod(text as cstr, endptr as ptr) from "/usr/lib/libSystem.B.dylib" symbol "strtod" returns double
#else
#if TARGET_OS == "minux"
extern function _parse_strtod(text as cstr, endptr as ptr) from "libc.so.1" symbol "strtod" returns double
#else
extern function _parse_strtod(text as cstr, endptr as ptr) from "libc.so.6" symbol "strtod" returns double
#endif
#endif
#endif

/// Parser failure with absolute source offset and originating filename.
struct ParseError
  /// Diagnostic message carried by `ParseError`.
  message,
  /// Pos associated with `ParseError`.
  pos,
  /// Filename associated with `ParseError`.
  filename,
end struct

/// Lexical token preserving raw value and absolute source offset.
struct Token
  /// Kind associated with `Token`.
  kind,
  /// Value associated with `Token`.
  value,
  /// Pos associated with `Token`.
  pos,
end struct

/// Structure-of-arrays token arena. Parser cursors are integer IDs; kinds use one byte and positions/text IDs use packed u32 columns. Identifier, keyword and operator spellings are module-local symbols instead of per-token strings.
struct TokenArena
  /// Kinds associated with `TokenArena`.
  kinds,
  /// Value ids associated with `TokenArena`.
  value_ids,
  /// Positions associated with `TokenArena`.
  positions,
  /// Texts associated with `TokenArena`.
  texts,
  /// Text index associated with `TokenArena`.
  text_index,
  /// Count associated with `TokenArena`.
  count,
  /// Allocated capacity of `TokenArena`.
  cap,
end struct

/// Converts tok text part.
/// @internal
function _tok_text_part(v)
  tv = typeof(v)
  if tv == "string" then return v end if
  if tv == "int" then return "" + v end if
  if tv == "bool" then return "" + v end if
  if tv == "float" then return "" + v end if
  if tv == "void" then return "void" end if
  return "<value>"
end function

/// Converts tok desc.
/// @internal
function _tok_desc(tok)
  k = _tok_kind(tok)
  v = _tok_value(tok)
  if typeof(k) != "string" or k == "" then return "<token>" end if
  return _tok_text_part(k) + ":" + _tok_text_part(v)
end function

/// Capacity-backed parser list tail used to avoid repeated array concatenation.
struct ParserChunkTail
  /// Backing data owned by `ParserChunkTail`.
  data,
  /// Number of populated entries in `ParserChunkTail`.
  used,
  /// Allocated capacity of `ParserChunkTail`.
  cap,
end struct

/// Internal marker that distinguishes spare capacity from a real void element.
struct ParserChunkVoidSentinel
  /// Tag associated with `ParserChunkVoidSentinel`.
  tag,
end struct

/// Expression AST. Every node carries source coordinates for later diagnostics.
struct Num
  /// Node kind associated with `Num`.
  node_kind,
  /// Value associated with `Num`.
  value,
  /// Pos associated with `Num`.
  _pos,
  /// Filename associated with `Num`.
  _filename,
end struct

/// Represents str.
struct Str
  /// Node kind associated with `Str`.
  node_kind,
  /// Value associated with `Str`.
  value,
  /// Pos associated with `Str`.
  _pos,
  /// Filename associated with `Str`.
  _filename,
end struct

/// Represents bool.
struct Bool
  /// Node kind associated with `Bool`.
  node_kind,
  /// Value associated with `Bool`.
  value,
  /// Pos associated with `Bool`.
  _pos,
  /// Filename associated with `Bool`.
  _filename,
end struct

/// Represents void lit.
struct VoidLit
  /// Node kind associated with `VoidLit`.
  node_kind,
  /// Pos associated with `VoidLit`.
  _pos,
  /// Filename associated with `VoidLit`.
  _filename,
end struct

/// Represents var.
struct Var
  /// Node kind associated with `Var`.
  node_kind,
  /// Name associated with `Var`.
  name,
  /// Pos associated with `Var`.
  _pos,
  /// Filename associated with `Var`.
  _filename,
end struct

/// Represents array lit.
struct ArrayLit
  /// Node kind associated with `ArrayLit`.
  node_kind,
  /// Items associated with `ArrayLit`.
  items,
  // Internal-only marker: a proven non-escaping variadic tail may live in the
  // caller's rooted expression stack instead of allocating a heap array.
  /// Stack variadic associated with `ArrayLit`.
  stack_variadic,
  /// Pos associated with `ArrayLit`.
  _pos,
  /// Filename associated with `ArrayLit`.
  _filename,
end struct

/// Represents unary.
struct Unary
  /// Node kind associated with `Unary`.
  node_kind,
  /// Op associated with `Unary`.
  op,
  /// Right associated with `Unary`.
  right,
  /// Pos associated with `Unary`.
  _pos,
  /// Filename associated with `Unary`.
  _filename,
end struct

/// Represents bin.
struct Bin
  /// Node kind associated with `Bin`.
  node_kind,
  /// Left associated with `Bin`.
  left,
  /// Op associated with `Bin`.
  op,
  /// Right associated with `Bin`.
  right,
  /// Pos associated with `Bin`.
  _pos,
  /// Filename associated with `Bin`.
  _filename,
end struct

/// Represents is type.
struct IsType
  /// Node kind associated with `IsType`.
  node_kind,
  /// Expr associated with `IsType`.
  expr,
  /// Type name associated with `IsType`.
  type_name,
  /// Negated associated with `IsType`.
  negated,
  /// Pos associated with `IsType`.
  _pos,
  /// Filename associated with `IsType`.
  _filename,
end struct

/// Runtime guard inserted at explicitly annotated type boundaries.
struct TypeGuard
  /// Node kind associated with `TypeGuard`.
  node_kind,
  /// Expr associated with `TypeGuard`.
  expr,
  /// Type name associated with `TypeGuard`.
  type_name,
  /// Optional associated with `TypeGuard`.
  optional,
  /// Pos associated with `TypeGuard`.
  _pos,
  /// Filename associated with `TypeGuard`.
  _filename,
  /// 1 for a fixed declaration, 2 for a checked write, 3 for a typed-array copy,
  /// 4 for a temporary empty reference slot inside a class factory.
  binding_write = 0,
end struct

/// Typed symbolic inline x64 assembly expression.
struct AsmExpr
  node_kind,
  args,
  names,
  types,
  optional,
  modes,
  result_type,
  result_optional,
  instructions,
  unsafe,
  _pos,
  _filename,
end struct

/// Lazy void coalescing (`left ?? right`).
struct Coalesce
  /// Node kind associated with `Coalesce`.
  node_kind,
  /// Left associated with `Coalesce`.
  left,
  /// Right associated with `Coalesce`.
  right,
  /// Pos associated with `Coalesce`.
  _pos,
  /// Filename associated with `Coalesce`.
  _filename,
end struct

/// Represents call.
struct Call
  /// Node kind associated with `Call`.
  node_kind,
  /// Callee associated with `Call`.
  callee,
  /// Args associated with `Call`.
  args,
  /// Arg names associated with `Call`.
  arg_names,
  /// Pos associated with `Call`.
  _pos,
  /// Filename associated with `Call`.
  _filename,
  /// Modern constructor spelling requires a statically resolved constructor.
  _modern_new = false,
end struct

/// Represents index.
struct Index
  /// Node kind associated with `Index`.
  node_kind,
  /// Target associated with `Index`.
  target,
  /// Index associated with `Index`.
  index,
  /// Pos associated with `Index`.
  _pos,
  /// Filename associated with `Index`.
  _filename,
end struct

/// Represents member.
struct Member
  /// Node kind associated with `Member`.
  node_kind,
  /// Target associated with `Member`.
  target,
  /// Name associated with `Member`.
  name,
  /// Pos associated with `Member`.
  _pos,
  /// Filename associated with `Member`.
  _filename,
end struct

/// Void-safe member access (`value?.member`).
struct SafeMember
  /// Node kind associated with `SafeMember`.
  node_kind,
  /// Target associated with `SafeMember`.
  target,
  /// Name associated with `SafeMember`.
  name,
  /// Pos associated with `SafeMember`.
  _pos,
  /// Filename associated with `SafeMember`.
  _filename,
end struct

/// Parser-only anonymous function lowered to an ordinary nested closure.
struct Lambda
  /// Node kind associated with `Lambda`.
  node_kind,
  /// Params associated with `Lambda`.
  params,
  /// Body associated with `Lambda`.
  body,
  /// Param types associated with `Lambda`.
  param_types,
  /// Param optional associated with `Lambda`.
  param_optional,
  /// Param defaults associated with `Lambda`.
  param_defaults,
  /// Variadic index associated with `Lambda`.
  variadic_index,
  /// Return type associated with `Lambda`.
  return_type,
  /// Return optional associated with `Lambda`.
  return_optional,
  /// Pos associated with `Lambda`.
  _pos,
  /// Filename associated with `Lambda`.
  _filename,
end struct

/// Compiler-internal expression used while emitting deferred calls.
struct DeferredCapture
  /// Node kind associated with `DeferredCapture`.
  node_kind,
  /// Offset associated with `DeferredCapture`.
  offset,
  /// Pos associated with `DeferredCapture`.
  _pos,
  /// Filename associated with `DeferredCapture`.
  _filename,
end struct

/// Statement/declaration AST shared by analysis and code generation.
struct Import
  /// Node kind associated with `Import`.
  node_kind,
  /// Path associated with `Import`.
  path,
  /// Alias associated with `Import`.
  alias,
  /// Module associated with `Import`.
  module,
  /// Pos associated with `Import`.
  _pos,
  /// Filename associated with `Import`.
  _filename,
end struct

/// Represents namespace decl.
struct NamespaceDecl
  /// Node kind associated with `NamespaceDecl`.
  node_kind,
  /// Name associated with `NamespaceDecl`.
  name,
  /// Pos associated with `NamespaceDecl`.
  _pos,
  /// Filename associated with `NamespaceDecl`.
  _filename,
end struct

/// Represents namespace def.
struct NamespaceDef
  /// Node kind associated with `NamespaceDef`.
  node_kind,
  /// Name associated with `NamespaceDef`.
  name,
  /// Body associated with `NamespaceDef`.
  body,
  /// Pos associated with `NamespaceDef`.
  _pos,
  /// Filename associated with `NamespaceDef`.
  _filename,
end struct

/// Represents print.
struct Print
  /// Node kind associated with `Print`.
  node_kind,
  /// Expr associated with `Print`.
  expr,
  /// Pos associated with `Print`.
  _pos,
  /// Filename associated with `Print`.
  _filename,
end struct

/// Represents assign.
struct Assign
  /// Node kind associated with `Assign`.
  node_kind,
  /// Name associated with `Assign`.
  name,
  /// Expr associated with `Assign`.
  expr,
  /// Declared type associated with `Assign`.
  declared_type,
  /// Declared optional associated with `Assign`.
  declared_optional,
  /// Pos associated with `Assign`.
  _pos,
  /// Filename associated with `Assign`.
  _filename,
end struct

/// Represents synchronized decl.
struct SynchronizedDecl
  /// Node kind associated with `SynchronizedDecl`.
  node_kind,
  /// Name associated with `SynchronizedDecl`.
  name,
  /// Expr associated with `SynchronizedDecl`.
  expr,
  /// Pos associated with `SynchronizedDecl`.
  _pos,
  /// Filename associated with `SynchronizedDecl`.
  _filename,
end struct

/// Represents synchronized block.
struct SynchronizedBlock
  /// Node kind associated with `SynchronizedBlock`.
  node_kind,
  /// Lock associated with `SynchronizedBlock`.
  lock,
  /// Body associated with `SynchronizedBlock`.
  body,
  /// Cleanup associated with `SynchronizedBlock`.
  cleanup,
  /// Pos associated with `SynchronizedBlock`.
  _pos,
  /// Filename associated with `SynchronizedBlock`.
  _filename,
end struct

/// Represents set member.
struct SetMember
  /// Node kind associated with `SetMember`.
  node_kind,
  /// Obj associated with `SetMember`.
  obj,
  /// Field associated with `SetMember`.
  field,
  /// Expr associated with `SetMember`.
  expr,
  /// Pos associated with `SetMember`.
  _pos,
  /// Filename associated with `SetMember`.
  _filename,
end struct

/// Represents set index.
struct SetIndex
  /// Node kind associated with `SetIndex`.
  node_kind,
  /// Target associated with `SetIndex`.
  target,
  /// Index associated with `SetIndex`.
  index,
  /// Expr associated with `SetIndex`.
  expr,
  /// Pos associated with `SetIndex`.
  _pos,
  /// Filename associated with `SetIndex`.
  _filename,
end struct

/// Represents const decl.
struct ConstDecl
  /// Node kind associated with `ConstDecl`.
  node_kind,
  /// Name associated with `ConstDecl`.
  name,
  /// Expr associated with `ConstDecl`.
  expr,
  /// Pos associated with `ConstDecl`.
  _pos,
  /// Filename associated with `ConstDecl`.
  _filename,
end struct

/// Represents expr stmt.
struct ExprStmt
  /// Node kind associated with `ExprStmt`.
  node_kind,
  /// Expr associated with `ExprStmt`.
  expr,
  /// Pos associated with `ExprStmt`.
  _pos,
  /// Filename associated with `ExprStmt`.
  _filename,
end struct

/// Represents function def.
struct FunctionDef
  /// Node kind associated with `FunctionDef`.
  node_kind,
  /// Name associated with `FunctionDef`.
  name,
  /// Params associated with `FunctionDef`.
  params,
  /// Body associated with `FunctionDef`.
  body,
  /// Whether `FunctionDef.is_static` indicates static.
  is_static,
  /// Whether `FunctionDef.is_inline` indicates inline.
  is_inline,
  /// Whether `FunctionDef.is_synchronized` indicates synchronized.
  is_synchronized,
  /// Param types associated with `FunctionDef`.
  param_types,
  /// Param optional associated with `FunctionDef`.
  param_optional,
  /// Param defaults associated with `FunctionDef`.
  param_defaults,
  /// Variadic index associated with `FunctionDef`.
  variadic_index,
  /// Return type associated with `FunctionDef`.
  return_type,
  /// Return optional associated with `FunctionDef`.
  return_optional,
  /// Whether `FunctionDef.is_async` indicates async.
  is_async,
  /// Whether `FunctionDef.is_iterator` indicates iterator.
  is_iterator,
  /// Ml locals associated with `FunctionDef`.
  _ml_locals,
  /// Ml globals declared associated with `FunctionDef`.
  _ml_globals_declared,
  /// Ml captures associated with `FunctionDef`.
  _ml_captures,
  /// Ml capture depth associated with `FunctionDef`.
  _ml_capture_depth,
  /// Ml nested functions associated with `FunctionDef`.
  _ml_nested_functions,
  /// Ml parent fn associated with `FunctionDef`.
  _ml_parent_fn,
  /// Ml boxed associated with `FunctionDef`.
  _ml_boxed,
  /// Ml env slots associated with `FunctionDef`.
  _ml_env_slots,
  /// Ml env index associated with `FunctionDef`.
  _ml_env_index,
  /// Ml capture index associated with `FunctionDef`.
  _ml_capture_index,
  /// Ml env hop associated with `FunctionDef`.
  _ml_env_hop,
  /// Pos associated with `FunctionDef`.
  _pos,
  /// Filename associated with `FunctionDef`.
  _filename,
  /// Cached variadic escape proof; void until analyzed, retained after body release.
  _ml_stack_variadic_safe,
  /// Canonical native function entry; assigned only after validated import metadata.
  _ml_native_key = void,
  /// Descriptor owning the imported implementation; never serialized as AST data.
  _ml_native_owner = void,
  attributes = [],
  _method_modifiers = void,
end struct

/// Represents return.
struct Return
  /// Node kind associated with `Return`.
  node_kind,
  /// Expr associated with `Return`.
  expr,
  /// Pos associated with `Return`.
  _pos,
  /// Filename associated with `Return`.
  _filename,
end struct

/// Represents yield.
struct Yield
  /// Node kind associated with `Yield`.
  node_kind,
  /// Expr associated with `Yield`.
  expr,
  /// Pos associated with `Yield`.
  _pos,
  /// Filename associated with `Yield`.
  _filename,
end struct

/// Represents defer.
struct Defer
  /// Node kind associated with `Defer`.
  node_kind,
  /// Expr associated with `Defer`.
  expr,
  /// Site id associated with `Defer`.
  site_id,
  /// Offsets associated with `Defer`.
  offsets,
  /// Capture kind associated with `Defer`.
  capture_kind,
  /// Pos associated with `Defer`.
  _pos,
  /// Filename associated with `Defer`.
  _filename,
end struct

/// Represents if.
struct If
  /// Node kind associated with `If`.
  node_kind,
  /// Cond associated with `If`.
  cond,
  /// Then body associated with `If`.
  then_body,
  /// Elifs associated with `If`.
  elifs,
  /// Else body associated with `If`.
  else_body,
  /// Pos associated with `If`.
  _pos,
  /// Filename associated with `If`.
  _filename,
end struct

/// Represents while.
struct While
  /// Node kind associated with `While`.
  node_kind,
  /// Cond associated with `While`.
  cond,
  /// Body associated with `While`.
  body,
  /// Pos associated with `While`.
  _pos,
  /// Filename associated with `While`.
  _filename,
end struct

/// Represents for.
struct For
  /// Node kind associated with `For`.
  node_kind,
  /// Var associated with `For`.
  var,
  /// Start associated with `For`.
  start,
  /// End expr associated with `For`.
  end_expr,
  /// Body associated with `For`.
  body,
  /// Pos associated with `For`.
  _pos,
  /// Filename associated with `For`.
  _filename,
end struct

/// Represents for each.
struct ForEach
  /// Node kind associated with `ForEach`.
  node_kind,
  /// Var associated with `ForEach`.
  var,
  /// Iterable associated with `ForEach`.
  iterable,
  /// Body associated with `ForEach`.
  body,
  /// Pos associated with `ForEach`.
  _pos,
  /// Filename associated with `ForEach`.
  _filename,
end struct

/// Represents break.
struct Break
  /// Node kind associated with `Break`.
  node_kind,
  /// Count associated with `Break`.
  count,
  /// Pos associated with `Break`.
  _pos,
  /// Filename associated with `Break`.
  _filename,
end struct

/// Represents continue.
struct Continue
  /// Node kind associated with `Continue`.
  node_kind,
  /// Pos associated with `Continue`.
  _pos,
  /// Filename associated with `Continue`.
  _filename,
end struct

/// Represents global decl.
struct GlobalDecl
  /// Node kind associated with `GlobalDecl`.
  node_kind,
  /// Names associated with `GlobalDecl`.
  names,
  /// Pos associated with `GlobalDecl`.
  _pos,
  /// Filename associated with `GlobalDecl`.
  _filename,
end struct

/// Represents do while.
struct DoWhile
  /// Node kind associated with `DoWhile`.
  node_kind,
  /// Body associated with `DoWhile`.
  body,
  /// Cond associated with `DoWhile`.
  cond,
  /// Pos associated with `DoWhile`.
  _pos,
  /// Filename associated with `DoWhile`.
  _filename,
end struct

/// Represents switch case.
struct SwitchCase
  /// Node kind associated with `SwitchCase`.
  node_kind,
  /// Kind associated with `SwitchCase`.
  kind,
  /// Values associated with `SwitchCase`.
  values,
  /// Range start associated with `SwitchCase`.
  range_start,
  /// Range end associated with `SwitchCase`.
  range_end,
  /// Body associated with `SwitchCase`.
  body,
  /// Pos associated with `SwitchCase`.
  _pos,
  /// Filename associated with `SwitchCase`.
  _filename,
end struct

/// Represents switch.
struct Switch
  /// Node kind associated with `Switch`.
  node_kind,
  /// Expr associated with `Switch`.
  expr,
  /// Cases associated with `Switch`.
  cases,
  /// Default body associated with `Switch`.
  default_body,
  /// Pos associated with `Switch`.
  _pos,
  /// Filename associated with `Switch`.
  _filename,
end struct

/// Represents struct def.
struct StructDef
  /// Node kind associated with `StructDef`.
  node_kind,
  /// Name associated with `StructDef`.
  name,
  /// Fields associated with `StructDef`.
  fields,
  /// Methods associated with `StructDef`.
  methods,
  /// Field types associated with `StructDef`.
  field_types,
  /// Field optional associated with `StructDef`.
  field_optional,
  /// Default initializer expressions parallel to fields.
  field_defaults,
  /// Interfaces associated with `StructDef`.
  interfaces,
  /// Extern field types associated with `StructDef`.
  _extern_field_types,
  /// Pos associated with `StructDef`.
  _pos,
  /// Filename associated with `StructDef`.
  _filename,
  /// Parent class before and after inheritance resolution.
  base,
  /// Whether this declaration uses class semantics.
  is_class,
  /// Names explicitly marked override in this declaration.
  override_methods,
  /// Qualified ancestor class names, nearest first.
  _class_ancestors,
  is_abstract,
  is_final,
  field_visibility,
  method_visibility,
  abstract_methods,
  final_methods,
  field_owners,
  method_hidden_names,
  qualified_name,
  constructor_min,
  constructor_max,
  is_binary,
  properties = [],
  events = [],
end struct

/// Compile-time structural contract with no runtime representation.
struct InterfaceDef
  /// Node kind associated with `InterfaceDef`.
  node_kind,
  /// Name associated with `InterfaceDef`.
  name,
  /// Methods associated with `InterfaceDef`.
  methods,
  /// Pos associated with `InterfaceDef`.
  _pos,
  /// Filename associated with `InterfaceDef`.
  _filename,
  /// Qualified interfaces inherited by this contract after resolution.
  bases,
end struct

/// Compact parser results for rich parameter and call-argument lists.
struct ParameterList
  /// Names associated with `ParameterList`.
  names,
  /// Types associated with `ParameterList`.
  types,
  /// Optionals associated with `ParameterList`.
  optionals,
  /// Defaults associated with `ParameterList`.
  defaults,
  /// Variadic index associated with `ParameterList`.
  variadic_index,
end struct

/// Represents call arguments.
struct CallArguments
  /// Values associated with `CallArguments`.
  values,
  /// Names associated with `CallArguments`.
  names,
end struct

/// Represents enum def.
struct EnumDef
  /// Node kind associated with `EnumDef`.
  node_kind,
  /// Name associated with `EnumDef`.
  name,
  /// Variants associated with `EnumDef`.
  variants,
  /// Values associated with `EnumDef`.
  values,
  /// Pos associated with `EnumDef`.
  _pos,
  /// Filename associated with `EnumDef`.
  _filename,
end struct

/// Represents extern param.
struct ExternParam
  /// Node kind associated with `ExternParam`.
  node_kind,
  /// Name associated with `ExternParam`.
  name,
  /// Ty associated with `ExternParam`.
  ty,
  /// Whether `ExternParam.is_out` indicates out.
  is_out,
end struct

/// Represents extern function def.
struct ExternFunctionDef
  /// Node kind associated with `ExternFunctionDef`.
  node_kind,
  /// Name associated with `ExternFunctionDef`.
  name,
  /// Params associated with `ExternFunctionDef`.
  params,
  /// Dll associated with `ExternFunctionDef`.
  dll,
  /// Symbol name associated with `ExternFunctionDef`.
  symbol_name,
  /// Ret ty associated with `ExternFunctionDef`.
  ret_ty,
  /// Fixed C argument count, or -1 for a non-variadic declaration.
  variadic_fixed,
  /// Pos associated with `ExternFunctionDef`.
  _pos,
  /// Filename associated with `ExternFunctionDef`.
  _filename,
end struct

/// Represents parse keep result.
struct ParseKeepResult
  /// Program associated with `ParseKeepResult`.
  program,
  /// Errors associated with `ParseKeepResult`.
  errors,
end struct

/// One typed value available while evaluating conditional-compilation directives.
struct CompileValue
  /// Name associated with `CompileValue`.
  name,
  /// Value associated with `CompileValue`.
  value,
end struct

/// Mutable state for one nested #if/#elif/#else group.
struct CompileFrame
  /// Parent active associated with `CompileFrame`.
  parent_active,
  /// Active associated with `CompileFrame`.
  active,
  /// Taken associated with `CompileFrame`.
  taken,
  /// Else seen associated with `CompileFrame`.
  else_seen,
  /// Pos associated with `CompileFrame`.
  pos,
end struct

/// Track compile external values compiler state.
_compile_external_values = []
/// Track compile target os compiler state.
_compile_target_os = "windows"
/// Target instruction set exposed to conditional compilation.
_compile_target_arch = "x64"
/// Track compile target abi compiler state.
_compile_target_abi = "win64"
/// Track compile target format compiler state.
_compile_target_format = "pe"

/// Track keywords compiler state.
_keywords =[
"print", "if", "then", "else", "end", "while", "loop", "true", "false", "and", "or", "not",
"function", "return", "global", "const", "for", "to", "each", "in", "break", "continue",
"switch", "case", "default", "struct", "class", "binary", "extends", "override", "abstract", "final", "private", "protected", "public", "enum", "are", "namespace", "import", "as", "package",
"extern", "from", "returns", "symbol", "out", "static", "inline", "synchronized", "void", "is", "defer",
"interface", "implements", "iterator", "yield", "async", "await", "operator", "div"
]

/// Creates new token.
/// @param kind Value supplied for `kind`.
/// @param value Value to process.
/// @param pos Value supplied for `pos`.
function newToken(kind, value, pos)
  return Token(kind, value, pos)
end function

/// Creates new parse error.
/// @param message Value supplied for `message`.
/// @param pos Value supplied for `pos`.
/// @param filename Value supplied for `filename`.
function newParseError(message, pos, filename)
  return ParseError(message, pos, filename)
end function

/// Keep compiler-internal closure fields centralized when surface syntax creates ordinary, lambda, iterator or async functions.
/// @internal
function _new_function_node(name, params, body, is_static, is_inline, is_synchronized, param_types, param_optional, param_defaults, variadic_index, return_type, return_optional, is_async, is_iterator, pos, filename)
  return FunctionDef("FunctionDef", name, params, body, is_static, is_inline, is_synchronized, param_types, param_optional, param_defaults, variadic_index, return_type, return_optional, is_async, is_iterator, [], [], [], [], [], 0, [], [], [], [], false, pos, filename, void)
end function

/// Parse or represent substr in the MiniLang front end.
/// @internal
function _substr(text, start, length)
  if typeof(text) != "string" then return "" end if
  if start < 0 then start = 0 end if
  if length <= 0 or start >= len(text) then return "" end if
  return s.substr(text, start, length)
end function

/// Parse or represent char code in the MiniLang front end.
/// @internal
function _charCode(ch)
  b = bytes(ch)
  if len(b) <= 0 then return -1 end if
  return b[0]
end function

/// Reports whether is digit.
/// @internal
function _isDigit(ch)
  c = _charCode(ch)
  return c >= 48 and c <= 57
end function

/// Reports whether is hex digit.
/// @internal
function _isHexDigit(ch)
  c = _charCode(ch)
  return (c >= 48 and c <= 57) or(c >= 65 and c <= 70) or(c >= 97 and c <= 102)
end function

/// Reports whether is alpha.
/// @internal
function _isAlpha(ch)
  c = _charCode(ch)
  return (c >= 65 and c <= 90) or(c >= 97 and c <= 122)
end function

/// Reports whether is ident start.
/// @internal
function _isIdentStart(ch as string) returns bool
  return _isAlpha(ch) or ch == "_"
end function

/// Reports whether is ident part.
/// @internal
function _isIdentPart(ch as string) returns bool
  return _isIdentStart(ch) or _isDigit(ch)
end function

/// Reports whether is keyword.
/// @internal
function _isKeyword(word)
  for i = 0 to len(_keywords) - 1
    if _keywords[i] == word then
      return true
    end if
  end for
  return false
end function

/// Parse or represent unknown char in the MiniLang front end.
/// @internal
function _unknownChar(code, pos)
  return ParseError("Unknown character: '" + _substr(code, pos, 10) + "'", pos, "")
end function

/// Compact discriminants stored in the token arena's byte kind column.
const TK_NL = 1
/// Track tk number.
const TK_NUMBER = 2
/// Track tk string.
const TK_STRING = 3
/// Track tk kw.
const TK_KW = 4
/// Track tk ident.
const TK_IDENT = 5
/// Track tk op.
const TK_OP = 6
/// Track tk dot.
const TK_DOT = 7
/// Track tk lparen.
const TK_LPAREN = 8
/// Track tk rparen.
const TK_RPAREN = 9
/// Track tk lbrack.
const TK_LBRACK = 10
/// Track tk rbrack.
const TK_RBRACK = 11
/// Track tk comma.
const TK_COMMA = 12
/// Track tk semi.
const TK_SEMI = 13
/// Track tk eof.
const TK_EOF = 14
/// Track parser chunk void sentinel compiler state.
_parser_chunk_void_sentinel = ParserChunkVoidSentinel(0x50A9)

/// Returns parser chunk wrap value.
/// @internal
function _parser_chunk_wrap_value(value)
  if typeof(value) == "void" then
    return _parser_chunk_void_sentinel
  end if
  return value
end function

/// Returns parser chunk unwrap value.
/// @internal
function _parser_chunk_unwrap_value(value)
  if typeof(value) == "struct" and value == _parser_chunk_void_sentinel then
    return
  end if
  if typeof(value) == "void" then
    return
  end if
  return value
end function

/// Returns parser chunk tail new.
/// @internal
function _parser_chunk_tail_new(cap)
  ccap = cap
  if typeof(ccap) != "int" or ccap <= 0 then ccap = 64 end if
  return ParserChunkTail(array(ccap, 0), 0, ccap)
end function

/// Returns parser chunk tail from array.
/// @internal
function _parser_chunk_tail_from_array(arr, cap)
  t = _parser_chunk_tail_new(cap)
  if typeof(arr) != "array" or len(arr) <= 0 then return t end if
  copy_n = len(arr)
  if copy_n > t.cap then copy_n = t.cap end if
  for i = 0 to copy_n - 1
    t.data[i] = _parser_chunk_wrap_value(arr[i])
  end for
  t.used = copy_n
  return t
end function

/// Returns parser chunk tail len.
/// @internal
function _parser_chunk_tail_len(tail)
  if typeof(tail) == "array" then return len(tail) end if
  if typeof(tail) != "struct" then return 0 end if
  if typeof(tail.used) != "int" or tail.used <= 0 then return 0 end if
  n = tail.used
  if typeof(tail.cap) == "int" and tail.cap >= 0 and n > tail.cap then n = tail.cap end if
  if typeof(tail.data) == "array" and n > len(tail.data) then n = len(tail.data) end if
  if n < 0 then n = 0 end if
  return n
end function

/// Returns parser chunk tail to array.
/// @internal
function _parser_chunk_tail_to_array(tail)
  if typeof(tail) == "array" then return tail end if
  if typeof(tail) != "struct" or typeof(tail.data) != "array" then return [] end if
  n = _parser_chunk_tail_len(tail)
  if n <= 0 then return [] end if
  has_void = false
  for i = 0 to n - 1
    cell = tail.data[i]
    if typeof(cell) == "struct" and cell == _parser_chunk_void_sentinel then
      has_void = true
      break
    end if
    if typeof(cell) == "void" then
      has_void = true
      break
    end if
  end for
  if has_void == false then
    outv = array(n, 0)
    for i = 0 to n - 1
      outv[i] = tail.data[i]
    end for
    return outv
  end if
  outv = array(n, void)
  for i = 0 to n - 1
    cell2 = tail.data[i]
    if typeof(cell2) == "struct" and cell2 == _parser_chunk_void_sentinel then continue end if
    if typeof(cell2) == "void" then continue end if
    outv[i] = cell2
  end for
  return outv
end function

/// Parse or represent chunked push in the MiniLang front end.
/// @internal
function _chunked_push(chunks, tail, value, cap)
  if typeof(chunks) != "array" then chunks = [] end if
  ccap = cap
  if typeof(ccap) != "int" or ccap <= 0 then ccap = 64 end if
  t = tail
  if typeof(t) == "array" then t = _parser_chunk_tail_from_array(t, ccap) end if
  if typeof(t) != "struct" or typeof(t.data) != "array" then t = _parser_chunk_tail_new(ccap) end if
  if typeof(t.cap) != "int" or t.cap <= 0 then t.cap = ccap end if
  if typeof(t.used) != "int" or t.used < 0 then t.used = 0 end if
  if t.cap != ccap then
    if t.used > 0 then
      chunks = chunks + [_parser_chunk_tail_to_array(t)]
    end if
    t = _parser_chunk_tail_new(ccap)
  end if
  if t.used >= ccap then
    chunks = chunks + [_parser_chunk_tail_to_array(t)]
    t = _parser_chunk_tail_new(ccap)
  end if
  t.data[t.used] = _parser_chunk_wrap_value(value)
  t.used = t.used + 1
  return [chunks, t]
end function

/// Parse or represent chunked merge balanced in the MiniLang front end.
/// @internal
function _chunked_merge_balanced(chunks)
  if typeof(chunks) != "array" then return [] end if
  if len(chunks) <= 0 then return [] end if
  total = 0
  for i = 0 to len(chunks) - 1
    if typeof(chunks[i]) == "array" then
      total = total + len(chunks[i])
    else
      total = total + 1
    end if
  end for
  if total <= 0 then return [] end if

  // Allocate the final token/node vector once. Native cell copies avoid the
  // transient full-size prefixes previously created by every concatenation.
  outv = array(total, 0)
  oi = 0
  for i = 0 to len(chunks) - 1
    part = chunks[i]
    if typeof(part) == "array" then
      copyArray(outv, oi, part, 0, len(part))
      oi = oi + len(part)
    else
      outv[oi] = part
      oi = oi + 1
    end if
  end for
  return outv
end function

/// Parse or represent chunked merge with tail in the MiniLang front end.
/// @internal
function _chunked_merge_with_tail(chunks, tail_arr)
  total = 0
  if typeof(tail_arr) == "array" then total = len(tail_arr) end if
  if typeof(chunks) == "array" and len(chunks) > 0 then
    for i = 0 to len(chunks) - 1
      part = chunks[i]
      if typeof(part) == "array" then total = total + len(part) else total = total + 1 end if
    end for
  end if
  if total <= 0 then return [] end if
  outv = array(total, 0)
  oi = 0
  if typeof(chunks) == "array" and len(chunks) > 0 then
    for i = 0 to len(chunks) - 1
      part = chunks[i]
      if typeof(part) == "array" then
        copyArray(outv, oi, part, 0, len(part))
        oi = oi + len(part)
      else
        outv[oi] = part
        oi = oi + 1
      end if
    end for
  end if
  if typeof(tail_arr) == "array" and len(tail_arr) > 0 then
    copyArray(outv, oi, tail_arr, 0, len(tail_arr))
  end if
  return outv
end function

/// Parse or represent chunked finish in the MiniLang front end.
/// @internal
function _chunked_finish(chunks, tail)
  if typeof(chunks) != "array" then chunks = [] end if
  tail_arr = _parser_chunk_tail_to_array(tail)
  if typeof(tail_arr) == "array" and len(tail_arr) > 0 then
    return _chunked_merge_with_tail(chunks, tail_arr)
  end if
  return _chunked_merge_balanced(chunks)
end function

/// Converts token kind name.
/// @internal
function _token_kind_name(kind_id)
  if kind_id == TK_NL then return "NL" end if
  if kind_id == TK_NUMBER then return "NUMBER" end if
  if kind_id == TK_STRING then return "STRING" end if
  if kind_id == TK_KW then return "KW" end if
  if kind_id == TK_IDENT then return "IDENT" end if
  if kind_id == TK_OP then return "OP" end if
  if kind_id == TK_DOT then return "DOT" end if
  if kind_id == TK_LPAREN then return "LPAREN" end if
  if kind_id == TK_RPAREN then return "RPAREN" end if
  if kind_id == TK_LBRACK then return "LBRACK" end if
  if kind_id == TK_RBRACK then return "RBRACK" end if
  if kind_id == TK_COMMA then return "COMMA" end if
  if kind_id == TK_SEMI then return "SEMI" end if
  if kind_id == TK_EOF then return "EOF" end if
  return ""
end function

/// Converts token arena new.
/// @internal
function _token_arena_new(source_len)
  // Typical MiniLang modules use about 0.21-0.31 tokens per source byte.
  // Three eighths leaves headroom for the densest compiler modules without
  // over-reserving the tagged value column; generated input can still grow.
  cap = (((source_len + 7) >> 3) * 3) + 16
  if cap < 64 then cap = 64 end if
  return TokenArena(bytes(cap, 0), bytes(cap * 4, 0), bytes(cap * 4, 0), t.arr_vec_new(256), t.fastmap_new(256), 0, cap)
end function

/// Converts token u32 write.
/// @internal
function _token_u32_write(buf, index, value)
  off = index << 2
  buf[off] = value & 0xFF
  buf[off + 1] = (value >> 8) & 0xFF
  buf[off + 2] = (value >> 16) & 0xFF
  buf[off + 3] = (value >> 24) & 0xFF
end function

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _token_u32_read(buf, index)
  off = index << 2
#if TARGET_ARCH == "x64"
  return asm unsafe x64(in buf as bytes, in off as int) returns int
    mov result, dword [buf.data + off]
  end asm
#else
  return buf[off] | (buf[off + 1] << 8) | (buf[off + 2] << 16) | (buf[off + 3] << 24)
#endif
end function

/// Converts token pos write.
/// @internal
function _token_pos_write(buf, index, value)
  _token_u32_write(buf, index, value)
end function

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _token_pos_read(buf, index)
  return _token_u32_read(buf, index)
end function

/// Converts token text store.
/// @internal
function _token_text_store(arena, kind, value)
  // Fixed punctuation is reconstructed from the kind and needs no pool slot.
  if kind == TK_NL or kind == TK_DOT or kind == TK_LPAREN or kind == TK_RPAREN then return [arena, 0] end if
  if kind == TK_LBRACK or kind == TK_RBRACK or kind == TK_COMMA or kind == TK_SEMI or kind == TK_EOF then return [arena, 0] end if

  text = value
  if typeof(text) != "string" then text = _tok_text_part(text) end if
  if kind == TK_IDENT or kind == TK_KW or kind == TK_OP then
    existing = t.fastmap_get(arena.text_index, text, -1)
    if typeof(existing) == "int" and existing >= 0 then return [arena, existing] end if
  end if

  id = t.arr_vec_count(arena.texts) + 1
  arena.texts = t.arr_vec_push(arena.texts, text)
  if kind == TK_IDENT or kind == TK_KW or kind == TK_OP then
    arena.text_index = t.fastmap_set(arena.text_index, text, id)
  end if
  return [arena, id]
end function

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _token_fixed_value(kind)
  if kind == TK_NL then return "\\n" end if
  if kind == TK_DOT then return "." end if
  if kind == TK_LPAREN then return "(" end if
  if kind == TK_RPAREN then return ")" end if
  if kind == TK_LBRACK then return "[" end if
  if kind == TK_RBRACK then return "]" end if
  if kind == TK_COMMA then return "," end if
  if kind == TK_SEMI then return ";" end if
  return ""
end function

/// Converts token arena grow.
/// @internal
function _token_arena_grow(arena)
  next_cap = arena.cap << 1
  next_kinds = bytes(next_cap, 0)
  next_value_ids = bytes(next_cap * 4, 0)
  next_positions = bytes(next_cap * 4, 0)
  if arena.count > 0 then
    copyBytes(next_kinds, 0, arena.kinds, 0, arena.count)
    copyBytes(next_value_ids, 0, arena.value_ids, 0, arena.count * 4)
    copyBytes(next_positions, 0, arena.positions, 0, arena.count * 4)
  end if
  arena.kinds = next_kinds
  arena.value_ids = next_value_ids
  arena.positions = next_positions
  arena.cap = next_cap
  return arena
end function

/// Converts token push.
/// @internal
function _token_push(arena, tail, kind, value, pos)
  a = arena
  if a.count >= a.cap then a = _token_arena_grow(a) end if
  stored = _token_text_store(a, kind, value)
  a = stored[0]
  value_id = stored[1]
  slot = a.count
  a.kinds[slot] = kind
  _token_u32_write(a.value_ids, slot, value_id)
  _token_pos_write(a.positions, slot, pos)
  a.count = slot + 1
  return [a, tail]
end function

/// Converts tokenize.
/// @param code Source code to process.
function tokenize(code)
  return _tokenize_surface(code, false)
end function

/// Tokenize modern spelling directly, preserving every original source offset.
///
/// Returns a TokenArena, or a ParseError describing a lexical failure.
/// @param code Modern source text to scan.
function tokenize_modern(code)
  return _tokenize_surface(code, true)
end function

/// Build positioned tokens for the selected Classic or Modern source grammar.
/// @internal
function _tokenize_surface(code, modern)
  if typeof(code) != "string" then
    return ParseError("tokenize expects source string, got " + _tok_text_part(code), 0, "")
  end if

  i = 0
  n = len(code)
  if modern and s.startsWith(code, "\uFEFF") then i = len("\uFEFF") end if
  token_chunks = _token_arena_new(n)
  token_tail = []
  while i < n
    ch = code[i]

    if ch == " " or ch == "\t" or (modern and (ch == "\r" or ch == "\n")) then
      i = i + 1
      continue
    end if
    if ch == "\n" then
      app = _token_push(token_chunks, token_tail, TK_NL, "\\n", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if

    // MiniDoc consumes declaration comments from the original source. Keep an
    // explicit branch for `///` so the syntax is part of the language contract,
    // while leaving documentation text out of the executable AST.
    if ch == "/" and i + 2 < n and code[i + 1] == "/" and code[i + 2] == "/" then
      i = i + 3
      while i < n and code[i] != "\n"
        i = i + 1
      end while
      continue
    end if

    if ch == "/" and i + 1 < n and code[i + 1] == "/" then
      i = i + 2
      while i < n and code[i] != "\n"
        i = i + 1
      end while
      continue
    end if

    if ch == "/" and i + 1 < n and code[i + 1] == "*" then
      i = i + 2
      closed = false
      while i + 1 < n
        if code[i] == "\n" and modern == false then
          app = _token_push(token_chunks, token_tail, TK_NL, "\\n", i)
          token_chunks = app[0]
          token_tail = app[1]
        end if
        if code[i] == "*" and code[i + 1] == "/" then
          i = i + 2
          closed = true
          break
        end if
        i = i + 1
      end while
      if closed == false then
        return _unknownChar(code, n - 1)
      end if
      continue
    end if

    if _isDigit(ch) then
      start = i
      if ch == "0" and i + 2 < n and(code[i + 1] == "x" or code[i + 1] == "X") and _isHexDigit(code[i + 2]) then
        i = i + 3
        while i < n and _isHexDigit(code[i])
          i = i + 1
        end while
        app = _token_push(token_chunks, token_tail, TK_NUMBER, _substr(code, start, i - start), start)
        token_chunks = app[0]
        token_tail = app[1]
        continue
      end if
      if ch == "0" and i + 2 < n and(code[i + 1] == "b" or code[i + 1] == "B") and(code[i + 2] == "0" or code[i + 2] == "1") then
        i = i + 3
        while i < n and(code[i] == "0" or code[i] == "1")
          i = i + 1
        end while
        app = _token_push(token_chunks, token_tail, TK_NUMBER, _substr(code, start, i - start), start)
        token_chunks = app[0]
        token_tail = app[1]
        continue
      end if
      while i < n and _isDigit(code[i])
        i = i + 1
      end while
      if i + 1 < n and code[i] == "." and _isDigit(code[i + 1]) then
        i = i + 1
        while i < n and _isDigit(code[i])
          i = i + 1
        end while
      end if
      if i < n and (code[i] == "e" or code[i] == "E") then
        exponent = i
        i = i + 1
        if i < n and (code[i] == "+" or code[i] == "-") then i = i + 1 end if
        if i >= n or not _isDigit(code[i]) then return ParseError("Invalid numeric exponent", exponent, "") end if
        while i < n and _isDigit(code[i])
          i = i + 1
        end while
        if i < n and (code[i] == "e" or code[i] == "E") then return ParseError("Invalid numeric exponent", i, "") end if
      end if
      app = _token_push(token_chunks, token_tail, TK_NUMBER, _substr(code, start, i - start), start)
      token_chunks = app[0]
      token_tail = app[1]
      continue
    end if

    if ch == "\"" then
      start = i
      i = i + 1
      closed = false
      while i < n
        c = code[i]
        if c == "\\" then
          if i + 1 >= n then
            return _unknownChar(code, start)
          end if
          i = i + 2
          continue
        end if
        if c == "\"" then
          i = i + 1
          closed = true
          break
        end if
        i = i + 1
      end while
      if closed == false then
        return _unknownChar(code, start)
      end if
      app = _token_push(token_chunks, token_tail, TK_STRING, _substr(code, start, i - start), start)
      token_chunks = app[0]
      token_tail = app[1]
      continue
    end if

    if ch == "@" and (not modern or (i + 1 < n and code[i + 1] == "[")) then
      app = _token_push(token_chunks, token_tail, TK_OP, "@", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if

    if modern and ch == "@" then
      start = i
      i = i + 1
      if i >= n or _isIdentStart(code[i]) == false then return ParseError("Expected identifier after '@'", start, "") end if
      word_start = i
      while i < n and _isIdentPart(code[i])
        i = i + 1
      end while
      name = _substr(code, word_start, i - word_start)
      if _isKeyword(name) then return ParseError("Escaped identifier must be a valid Classic identifier", start, "") end if
      app = _token_push(token_chunks, token_tail, TK_IDENT, name, start)
      token_chunks = app[0]
      token_tail = app[1]
      continue
    end if

    if _isIdentStart(ch) then
      start = i
      i = i + 1
      while i < n and _isIdentPart(code[i])
        i = i + 1
      end while
      text = _substr(code, start, i - start)
      is_keyword = _isKeyword(text)
      if modern and (text == "do" or text == "foreach" or text == "dynamic" or text == "checked" or text == "null" or text == "new") then is_keyword = true end if
      if is_keyword then
        app = _token_push(token_chunks, token_tail, TK_KW, text, start)
        token_chunks = app[0]
        token_tail = app[1]
      else
        app = _token_push(token_chunks, token_tail, TK_IDENT, text, start)
        token_chunks = app[0]
        token_tail = app[1]
      end if
      continue
    end if

    if i + 2 < n and ch == "." and code[i + 1] == "." and code[i + 2] == "." then
      app = _token_push(token_chunks, token_tail, TK_OP, "...", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 3
      continue
    end if

    if i + 2 < n then
      three = ch + code[i + 1] + code[i + 2]
      if three == "<<=" or three == ">>=" or (modern and three == "..=") then
        app = _token_push(token_chunks, token_tail, TK_OP, three, i)
        token_chunks = app[0]
        token_tail = app[1]
        i = i + 3
        continue
      end if
    end if

    if i + 1 < n then
      two = ch + code[i + 1]
      if modern and (two == "++" or two == "--") then
        app = _token_push(token_chunks, token_tail, TK_OP, two, i)
        token_chunks = app[0]
        token_tail = app[1]
        i = i + 2
        continue
      end if
      if modern and (two == "&&" or two == "||") then
        logical = "and"
        if two == "||" then logical = "or" end if
        app = _token_push(token_chunks, token_tail, TK_KW, logical, i)
        token_chunks = app[0]
        token_tail = app[1]
        i = i + 2
        continue
      end if
      if two == "==" or two == "!=" or two == ">=" or two == "<=" or two == "<<" or two == ">>" or two == "=>" or two == "??" or two == "?." or two == "+=" or two == "-=" or two == "*=" or two == "/=" or two == "%=" or two == "&=" or two == "|=" or two == "^=" then
        app = _token_push(token_chunks, token_tail, TK_OP, two, i)
        token_chunks = app[0]
        token_tail = app[1]
        i = i + 2
        continue
      end if
    end if

    if modern and ch == "!" then
      app = _token_push(token_chunks, token_tail, TK_KW, "not", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if modern and (ch == "{" or ch == "}" or ch == ":") then
      app = _token_push(token_chunks, token_tail, TK_OP, ch, i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == "." then
      app = _token_push(token_chunks, token_tail, TK_DOT, ".", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == "(" then
      app = _token_push(token_chunks, token_tail, TK_LPAREN, "(", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == ")" then
      app = _token_push(token_chunks, token_tail, TK_RPAREN, ")", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == "[" then
      app = _token_push(token_chunks, token_tail, TK_LBRACK, "[", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == "]" then
      app = _token_push(token_chunks, token_tail, TK_RBRACK, "]", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == "," then
      app = _token_push(token_chunks, token_tail, TK_COMMA, ",", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if
    if ch == ";" then
      app = _token_push(token_chunks, token_tail, TK_SEMI, ";", i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if

    if ch == "+" or ch == "-" or ch == "*" or ch == "/" or ch == "%" or ch == "=" or ch == "<" or ch == ">" or ch == "&" or ch == "|" or ch == "^" or ch == "~" or ch == "?" then
      app = _token_push(token_chunks, token_tail, TK_OP, ch, i)
      token_chunks = app[0]
      token_tail = app[1]
      i = i + 1
      continue
    end if

    return _unknownChar(code, i)
  end while

  app = _token_push(token_chunks, token_tail, TK_EOF, "", n)
  token_chunks = app[0]
  token_tail = app[1]
  return token_chunks
end function

/// Export packed lexer columns without retaining spare arena capacity.
/// @internal
function token_cache_export(tokens)
  if typeof(tokens) != "struct" or typeof(try(tokens.count)) != "int" then return void end if
  count = tokens.count
  return [slice(tokens.kinds, 0, count), slice(tokens.value_ids, 0, count * 4),
    slice(tokens.positions, 0, count * 4), t.arr_vec_finish(tokens.texts), count]
end function

/// Rebuild a bounded, data-only lexer arena from a validated cache record.
/// @internal
function token_cache_import(record)
  if typeof(record) != "array" or len(record) != 5 then return void end if
  count = record[4]
  if typeof(count) != "int" or count <= 0 or count > 4000000 then return void end if
  if typeof(record[0]) != "bytes" or len(record[0]) != count then return void end if
  if typeof(record[1]) != "bytes" or len(record[1]) != count * 4 then return void end if
  if typeof(record[2]) != "bytes" or len(record[2]) != count * 4 then return void end if
  if typeof(record[3]) != "array" then return void end if
  texts = t.arr_vec_new(len(record[3]) + 1)
  for each item in record[3]
    if typeof(item) != "string" then return void end if
    texts = t.arr_vec_push(texts, item)
  end for
  return TokenArena(record[0], record[1], record[2], texts, t.fastmap_new(8), count, count)
end function

/// Parse or represent repeat in the MiniLang front end.
/// @internal
function _repeat(text, n)
  // MiniLang's inclusive `for` range also visits descending bounds. An empty
  // physical line must therefore bypass the loop so directive pruning keeps
  // every following source byte at its original offset.
  if typeof(n) != "int" or n <= 0 then return "" end if
  rep = ""
  for i = 1 to n
    rep = rep + text
  end for
  return rep
end function

/// Parse or represent line col in the MiniLang front end.
/// @internal
function _line_col(source, pos)
  if pos < 0 then pos = 0 end if
  if pos > len(source) then pos = len(source) end if
  line = 1
  col = 1
  i = 0
  while i < pos
    if source[i] == "\n" then
      line = line + 1
      col = 1
    else
      col = col + 1
    end if
    i = i + 1
  end while
  return [line, col]
end function

/// Converts format error.
/// @param source Source value to process.
/// @param filename Value supplied for `filename`.
/// @param pos Value supplied for `pos`.
/// @param message Value supplied for `message`.
/// @param kind Value supplied for `kind`.
function format_error(source, filename, pos, message, kind)
  if pos < 0 then pos = 0 end if
  if pos > len(source) then pos = len(source) end if
  lc = _line_col(source, pos)
  line_no = lc[0]
  col_no = 1

  line_start = pos
  while line_start > 0 and source[line_start - 1] != "\n"
    line_start = line_start - 1
  end while
  line_end = pos
  while line_end < len(source) and source[line_end] != "\n"
    line_end = line_end + 1
  end while

  line_text = _substr(source, line_start, line_end - line_start)
  // Parser positions are UTF-8 byte offsets. User-facing columns count code
  // points, as in the Python frontend: continuation bytes occupy no column.
  if pos > line_start then
    line_bytes = bytes(line_text)
    for byte_index = 0 to pos - line_start - 1
      if (line_bytes[byte_index] & 192) != 128 then col_no = col_no + 1 end if
    end for
  end if
  caret = _repeat(" ", col_no - 1) + "^"

  return kind + ": " + message + "\n" +"  at " + filename + ":" + line_no + ":" + col_no + "\n" +"  " + line_text + "\n" +"  " + caret
end function

/// Track tokens compiler state.
_tokens =[]
/// Current surface grammar; every parse entry resets this state.
_modern_mode = false
/// Whether one virtual closing angle bracket remains from a nested type token.
/// @internal
_modern_pending_close = false
/// Token index whose >> spelling is exposed as the remaining virtual >.
/// @internal
_modern_split_index = -1
/// Whether Modern constructor syntax has been encountered for later validation.
/// @internal
_modern_constructor_syntax_seen = false
/// Per-source hygienic names for three-clause for lowering.
_modern_for_id = 0
/// Track i compiler state.
_i = 0
/// Track source compiler state.
_source = ""
/// Track filename compiler state.
_filename = ""
/// Track last error compiler state.
_last_error = 0
/// Track has last error compiler state.
_has_last_error = false
/// Track func depth compiler state.
_func_depth = 0
/// Track ns depth compiler state.
_ns_depth = 0
/// Track seen package compiler state.
_seen_package = false
/// Track seen nonpackage toplevel stmt compiler state.
_seen_nonpackage_toplevel_stmt = false
/// Whether this compilation has parsed a fixed variable declaration.
/// @internal
_typed_binding_declarations_seen = false
/// Whether this compilation uses typed-array headers.
/// @internal
_typed_array_syntax_seen = false
/// Track collect errors compiler state.
_collect_errors = false
/// Track max errors compiler state.
_max_errors = 50
/// Track errors compiler state.
_errors =[]

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _token_count(tokens)
  return tokens.count
end function

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _tok_kind_id(tok)
  /// Current tokens used by this routine.
  /// @internal
  global _tokens
  if typeof(tok) == "int" and tok >= 0 and tok < _tokens.count then return _tokens.kinds[tok] end if
  return TK_EOF
end function

/// Converts tok kind.
/// @internal
function _tok_kind(tok)
  return _token_kind_name(_tok_kind_id(tok))
end function

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _tok_value(tok)
  if _modern_mode and tok == _modern_split_index then return ">" end if
  /// Current tokens used by this routine.
  /// @internal
  global _tokens
  if typeof(tok) == "int" and tok >= 0 and tok < _tokens.count then
    kind = _tokens.kinds[tok]
    value_id = _token_u32_read(_tokens.value_ids, tok)
    if value_id <= 0 then return _token_fixed_value(kind) end if
    return t.arr_vec_get(_tokens.texts, value_id - 1, "")
  end if
  return
end function

/// Parse or represent inline in the MiniLang front end.
/// @internal
function inline _tok_pos(tok)
  if _modern_mode and tok == _modern_split_index then return _token_pos_read(_tokens.positions, tok) + 1 end if
  /// Current tokens used by this routine.
  /// @internal
  global _tokens
  if typeof(tok) == "int" and tok >= 0 and tok < _tokens.count then return _token_pos_read(_tokens.positions, tok) end if
  return 0
end function

/// Updates set error.
/// @internal
function _set_error(message, pos)
  /// Current last error used by this routine.
  /// @internal
  global _last_error, _has_last_error, _filename
  if _has_last_error then return end if
  _last_error = ParseError(message, pos, _filename)
  _has_last_error = true
end function

/// Releases or resets clear error.
/// @internal
function _clear_error()
  /// Current last error used by this routine.
  /// @internal
  global _last_error, _has_last_error
  _last_error = 0
  _has_last_error = false
end function

/// Reports whether has error.
/// @internal
function _has_error()
  /// Current has last error used by this routine.
  /// @internal
  global _has_last_error
  return _has_last_error
end function

/// Releases or resets reset.
/// @internal
function _reset(tokens, source, filename, collect_errors, max_errors)
  /// Current tokens used by this routine.
  /// @internal
  global _tokens, _i, _source, _filename, _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _collect_errors, _max_errors, _errors
  global _modern_mode, _modern_pending_close, _modern_split_index, _modern_for_id
  _modern_mode = false
  _modern_pending_close = false
  _modern_split_index = -1
  _modern_for_id = 0
  _tokens = tokens
  _i = 0
  _source = source
  _filename = filename
  _func_depth = 0
  _ns_depth = 0
  _seen_package = false
  _seen_nonpackage_toplevel_stmt = false
  _collect_errors = collect_errors
  _max_errors = max_errors
  _errors =[]
  _clear_error()
end function

/// Parse or represent peek in the MiniLang front end.
/// @internal
function _peek()
  /// Current tokens used by this routine.
  /// @internal
  global _tokens, _i
  count = _token_count(_tokens)
  if count <= 0 then return -1 end if
  if _i >= count then return count - 1 end if
  return _i
end function

/// Parse or represent peek2 in the MiniLang front end.
/// @internal
function _peek2()
  /// Current tokens used by this routine.
  /// @internal
  global _tokens, _i
  count = _token_count(_tokens)
  if count <= 0 then return -1 end if
  if _i + 1 < count then return _i + 1 end if
  return count - 1
end function

/// Parse or represent advance in the MiniLang front end.
/// @internal
function _advance()
  global _modern_pending_close
  if _modern_pending_close and _i == _modern_split_index then _modern_pending_close = false end if
  /// Current tokens used by this routine.
  /// @internal
  global _tokens, _i
  t = _peek()
  if _i < _token_count(_tokens) then _i = _i + 1 end if
  return t
end function

/// Parse or represent match kind in the MiniLang front end.
/// @internal
function _match_kind(kind)
  t = _peek()
  if _tok_kind_id(t) != kind then return false end if
  _advance()
  return true
end function

/// Parse or represent match value in the MiniLang front end.
/// @internal
function _match_value(kind, value)
  t = _peek()
  if _tok_kind_id(t) != kind then return false end if
  if _tok_value(t) != value then return false end if
  _advance()
  return true
end function

/// Parse or represent expect kind in the MiniLang front end.
/// @internal
function _expect_kind(kind)
  t = _peek()
  if _tok_kind_id(t) != kind then
    _set_error("Expected " + _token_kind_name(kind) + ", got " + _tok_kind(t) + ":" + _tok_value(t), _tok_pos(t))
    return
  end if
  return _advance()
end function

/// Parse or represent expect value in the MiniLang front end.
/// @internal
function _expect_value(kind, value)
  t = _peek()
  if _tok_kind_id(t) != kind or _tok_value(t) != value then
    _set_error("Expected " + _token_kind_name(kind) + " " + value + ", got " + _tok_kind(t) + ":" + _tok_value(t), _tok_pos(t))
    return
  end if
  return _advance()
end function

/// Parse or represent skip newlines in the MiniLang front end.
/// @internal
function _skip_newlines()
  while _match_kind(TK_NL)
  end while
end function

/// Parse or represent hex value in the MiniLang front end.
/// @internal
function _hex_value(ch)
  c = _charCode(ch)
  if c >= 48 and c <= 57 then return c - 48 end if
  if c >= 65 and c <= 70 then return c - 65 + 10 end if
  if c >= 97 and c <= 102 then return c - 97 + 10 end if
  return -1
end function

/// Parse or represent char from code in the MiniLang front end.
/// @internal
function _charFromCode(v)
  // Build the UTF-8 sequence used by MiniLang strings. This also keeps \x
  // escapes above ASCII aligned with Python's chr(...).encode("utf-8").
  if v < 0 or v > 0x10FFFF then return "" end if
  if v >= 0xD800 and v <= 0xDFFF then return "" end if
  b = bytes(0, 0)
  if v <= 0x7F then
    b = bytes(1, 0)
    b[0] = v
  else if v <= 0x7FF then
    b = bytes(2, 0)
    b[0] = 0xC0 | (v >> 6)
    b[1] = 0x80 | (v & 0x3F)
  else if v <= 0xFFFF then
    b = bytes(3, 0)
    b[0] = 0xE0 | (v >> 12)
    b[1] = 0x80 | ((v >> 6) & 0x3F)
    b[2] = 0x80 | (v & 0x3F)
  else
    b = bytes(4, 0)
    b[0] = 0xF0 | (v >> 18)
    b[1] = 0x80 | ((v >> 12) & 0x3F)
    b[2] = 0x80 | ((v >> 6) & 0x3F)
    b[3] = 0x80 | (v & 0x3F)
  end if
  d = decode(b)
  if typeof(d) != "string" then return "" end if
  return d
end function

/// Returns decode string raw.
/// @internal
function _decode_string_raw(raw, pos)
  // Preserve UTF-8 bytes while decoding escapes into one geometrically grown
  // buffer. Repeated immutable concatenation made long literals quadratic.
  decoded = sb.StringBuilder.withCapacity(len(raw))
  i = 0
  while i < len(raw)
    ch = raw[i]
    // Classic frontend normalization folds physical CRLF even in literals.
    // Preserve that value contract without changing Modern source offsets.
    if _modern_mode and ch == "\r" and i + 1 < len(raw) and raw[i + 1] == "\n" then
      decoded.appendString("\n")
      i = i + 2
      continue
    end if
    if ch != "\\" then
      decoded.appendString(ch)
      i = i + 1
      continue
    end if
    if i + 1 >= len(raw) then
      _set_error("Invalid escape at end of string", pos + i)
      return
    end if
    esc = raw[i + 1]
    if _modern_mode and esc == "\r" and i + 2 < len(raw) and raw[i + 2] == "\n" then
      decoded.appendString("\n")
      i = i + 3
      continue
    end if
    if esc == "n" then decoded.appendString("\n") ; i = i + 2 ; continue end if
    if esc == "r" then decoded.appendString("\r") ; i = i + 2 ; continue end if
    if esc == "t" then decoded.appendString("\t") ; i = i + 2 ; continue end if
    if esc == "0" then decoded.appendString("\0") ; i = i + 2 ; continue end if
    if esc == "\\" then decoded.appendString("\\") ; i = i + 2 ; continue end if
    if esc == "\"" then decoded.appendString("\"") ; i = i + 2 ; continue end if
    if esc == "x" then
      if i + 3 >= len(raw) then _set_error("Invalid \\x escape", pos + i) ; return end if
      h1 = _hex_value(raw[i + 2])
      h2 = _hex_value(raw[i + 3])
      if h1 < 0 or h2 < 0 then _set_error("Invalid \\x escape", pos + i) ; return end if
      decoded.appendString(_charFromCode(h1 * 16 + h2))
      i = i + 4
      continue
    end if
    if esc == "u" then
      if i + 5 >= len(raw) then _set_error("Invalid \\u escape", pos + i) ; return end if
      cp = 0
      for j = 2 to 5
        hd = _hex_value(raw[i + j])
        if hd < 0 then _set_error("Invalid \\u escape", pos + i) ; return end if
        cp = cp * 16 + hd
      end for
      uch = _charFromCode(cp)
      if uch == "" then _set_error("Invalid \\u escape", pos + i) ; return end if
      decoded.appendString(uch)
      i = i + 6
      continue
    end if
    if esc == "U" then
      if i + 9 >= len(raw) then _set_error("Invalid \\U escape", pos + i) ; return end if
      cp = 0
      for j = 2 to 9
        hd = _hex_value(raw[i + j])
        if hd < 0 then _set_error("Invalid \\U escape", pos + i) ; return end if
        cp = cp * 16 + hd
      end for
      uch = _charFromCode(cp)
      if uch == "" then _set_error("Invalid \\U escape", pos + i) ; return end if
      decoded.appendString(uch)
      i = i + 10
      continue
    end if
    // Keep the historical permissive fallback used by paths and regexes:
    // an unknown escape drops the backslash and retains the following value.
    decoded.appendString(esc)
    i = i + 2
  end while
  return decoded.toString()
end function

/// Parse or represent peek3 in the MiniLang front end.
/// @internal
function _peek3()
  /// Current tokens used by this routine.
  /// @internal
  global _tokens, _i
  count = _token_count(_tokens)
  if count <= 0 then return -1 end if
  if _i + 2 < count then return _i + 2 end if
  return count - 1
end function

/// Returns decode string token.
/// @internal
function _decode_string_token(tok)
  if _tok_kind_id(tok) != TK_STRING then
    _set_error("Expect STRING literal", _tok_pos(tok))
    return
  end if
  value = _tok_value(tok)
  raw = _substr(value, 1, len(value) - 2)
  return _decode_string_raw(raw, _tok_pos(tok))
end function

/// Returns parse base int.
/// @internal
function _parse_base_int(raw, start_index, base)
  v = 0
  for i = start_index to len(raw) - 1
    d = _hex_value(raw[i])
    if d < 0 or d >= base then return end if
    v = v * base + d
  end for
  return v
end function

/// Returns parse int literal.
/// @internal
function _parse_int_literal(raw)
  if _substr(raw, 0, 2) == "0x" or _substr(raw, 0, 2) == "0X" then
    return _parse_base_int(raw, 2, 16)
  end if
  if _substr(raw, 0, 2) == "0b" or _substr(raw, 0, 2) == "0B" then
    return _parse_base_int(raw, 2, 2)
  end if
  return toNumber(raw)
end function

/// Distinguish decimal float tokens from integer variadic argument counts.
/// @internal
function _match_number_has_dot(raw)
  if s.contains(raw, ".") then return true end if
  if _substr(raw, 0, 2) == "0x" or _substr(raw, 0, 2) == "0X" or _substr(raw, 0, 2) == "0b" or _substr(raw, 0, 2) == "0B" then return false end if
  return s.contains(raw, "e") or s.contains(raw, "E")
end function

/// Returns parse float literal.
/// @internal
function _parse_float_literal(raw)
  // Use the CRT's correctly-rounded binary64 conversion. The generic
  // MiniLang toFloat() parser can differ by one ULP for long decimals.
  return _parse_strtod(raw, void)
end function

/// Parse or represent precedence in the MiniLang front end.
/// @internal
function _precedence(op)
  if op == "??" then return 0 end if
  if op == "or" then return 1 end if
  if op == "and" then return 2 end if
  if op == "|" then return 3 end if
  if op == "^" then return 4 end if
  if op == "&" then return 5 end if
  if op == "==" or op == "!=" or op == "is" then return 6 end if
  if op == ">" or op == "<" or op == ">=" or op == "<=" then return 7 end if
  if op == "<<" or op == ">>" then return 8 end if
  if op == "+" or op == "-" then return 9 end if
  if op == "*" or op == "/" or op == "%" or op == "div" then return 10 end if
  return -1
end function

/// Maps one supported source operator and arity to its reserved static method.
/// @internal
function operator_method_name(op_symbol, arity)
  if arity == 1 then
    if op_symbol == "+" then return "__operator_pos" end if
    if op_symbol == "-" then return "__operator_neg" end if
    if op_symbol == "not" then return "__operator_not" end if
    if op_symbol == "~" then return "__operator_bitnot" end if
    return ""
  end if
  if arity != 2 then return "" end if
  if op_symbol == "+" then return "__operator_add" end if
  if op_symbol == "-" then return "__operator_sub" end if
  if op_symbol == "*" then return "__operator_mul" end if
  if op_symbol == "/" then return "__operator_div" end if
  if op_symbol == "%" then return "__operator_mod" end if
  if op_symbol == "==" then return "__operator_eq" end if
  if op_symbol == "!=" then return "__operator_ne" end if
  if op_symbol == "<" then return "__operator_lt" end if
  if op_symbol == "<=" then return "__operator_le" end if
  if op_symbol == ">" then return "__operator_gt" end if
  if op_symbol == ">=" then return "__operator_ge" end if
  if op_symbol == "&" then return "__operator_bitand" end if
  if op_symbol == "|" then return "__operator_bitor" end if
  if op_symbol == "^" then return "__operator_bitxor" end if
  if op_symbol == "<<" then return "__operator_shl" end if
  if op_symbol == ">>" then return "__operator_shr" end if
  return ""
end function

/// Returns the binary operator represented by a compound assignment token.
/// @internal
function _compound_assignment_base(op_symbol)
  if op_symbol == "+=" then return "+" end if
  if op_symbol == "-=" then return "-" end if
  if op_symbol == "*=" then return "*" end if
  if op_symbol == "/=" then return "/" end if
  if op_symbol == "%=" then return "%" end if
  if op_symbol == "&=" then return "&" end if
  if op_symbol == "|=" then return "|" end if
  if op_symbol == "^=" then return "^" end if
  if op_symbol == "<<=" then return "<<" end if
  if op_symbol == ">>=" then return ">>" end if
  return ""
end function

/// Returns parse expr list.
/// @internal
function _parse_expr_list(end_kind)
  items_chunks = []
  items_tail = []
  _skip_newlines()
  if _match_kind(end_kind) then return _chunked_finish(items_chunks, items_tail) end if
  while true
    it = _parse_expr(0)
    if _has_error() then return end if
    app = _chunked_push(items_chunks, items_tail, it, 32)
    items_chunks = app[0]
    items_tail = app[1]
    _skip_newlines()
    if _match_kind(TK_COMMA) then
      _skip_newlines()
      if _match_kind(end_kind) then break end if
      continue
    end if
    _expect_kind(end_kind)
    if _has_error() then return end if
    break
  end while
  return _chunked_finish(items_chunks, items_tail)
end function

/// Returns parse primary.
/// @internal
function _parse_primary()
  tok = _peek()
  if _modern_mode then
    if _modern_lambda_ahead() then return _modern_parse_lambda() end if
    if _tok_kind_id(tok) == TK_KW and _tok_value(tok) == "null" then
      _advance()
      return t.ast_leaf_new("VoidLit", 0, _tok_pos(tok), _filename)
    end if
    if _tok_kind_id(tok) == TK_KW and _tok_value(tok) == "new" then return _modern_parse_new() end if
  end if

  // Only recognize the angle-bracket form when it introduces a call.
  if _tok_kind_id(tok) == TK_IDENT and _tok_value(tok) == "array" and _tok_value(_peek2()) == "<" then
    close = tok + 3
    if _tok_value(close) == "?" then close = close + 1 end if
    if _tok_value(close) == ">" and _tok_kind_id(close + 1) == TK_LPAREN then
      _advance()
      name = _parse_array_type_suffix("array")
      if _has_error() then return end if
      _expect_kind(TK_LPAREN)
      value = _parse_expr(0)
      if _has_error() then return end if
      _expect_kind(TK_RPAREN)
      if _has_error() then return end if
      return TypeGuard("TypeGuard", value, name, false, _tok_pos(tok), _filename, 3)
    end if
  end if

  if _tok_kind_id(tok) == TK_IDENT and _tok_value(tok) == "asm" and (_tok_value(_peek2()) == "x64" or _tok_value(_peek2()) == "unsafe") then
    return _parse_asm_expr()
  end if

  if _tok_kind_id(tok) == TK_LPAREN then
    sp = _tok_pos(tok)
    _advance()
    e = _parse_expr(0)
    if _has_error() then return end if
    _expect_kind(TK_RPAREN)
    if _has_error() then return end if
    if typeof(e) == "struct" and typeof(e._pos) != "int" then e._pos = sp end if
    return e
  end if

  if _tok_kind_id(tok) == TK_LBRACK then
    sp = _tok_pos(tok)
    _advance()
    items = _parse_expr_list(TK_RBRACK)
    if _has_error() then return end if
    return ArrayLit("ArrayLit", items, false, sp, _filename)
  end if

  if _modern_mode == false and _tok_kind_id(tok) == TK_KW and _tok_value(tok) == "function" then
    sp = _tok_pos(tok)
    _advance()
    _expect_kind(TK_LPAREN)
    if _has_error() then return end if
    parsed = _parse_parameter_list()
    if _has_error() then return end if
    has_lambda_default = false
    if len(parsed.defaults) > 0 then
      for default_i = 0 to len(parsed.defaults) - 1
        if typeof(parsed.defaults[default_i]) != "void" then has_lambda_default = true break end if
      end for
    end if
    if parsed.variadic_index >= 0 or has_lambda_default then
      _set_error("Lambda parameters do not support default or variadic arguments", sp)
      return
    end if
    return_type = void
    return_optional = false
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "returns" then
      _advance()
      rt = _parse_type_ref()
      if _has_error() then return end if
      return_type = rt[0]
      return_optional = rt[1]
    end if
    _expect_value(TK_OP, "=>")
    if _has_error() then return end if
    value = _parse_expr(0)
    if _has_error() then return end if
    if typeof(return_type) == "string" then
      value = TypeGuard("TypeGuard", value, return_type, return_optional, sp, _filename)
    end if
    body = [Return("Return", value, sp, _filename)]
    return Lambda("Lambda", parsed.names, body, parsed.types, parsed.optionals, parsed.defaults, parsed.variadic_index, return_type, return_optional, sp, _filename)
  end if

  if (_tok_kind_id(tok) == TK_KW or _tok_kind_id(tok) == TK_IDENT) and _tok_value(tok) == "select" and _tok_kind_id(_peek2()) == TK_LPAREN then
    sp = _tok_pos(tok)
    _advance()
    _expect_kind(TK_LPAREN)
    if _has_error() then return end if
    parsed_args = _parse_call_arguments()
    if _has_error() then return end if
    if len(parsed_args.names) > 0 then
      for i = 0 to len(parsed_args.names) - 1
        if typeof(parsed_args.names[i]) == "string" then _set_error("select does not accept named arguments", sp) return end if
      end for
    end if
    callee = t.ast_leaf_new("Var", "__ml_select", sp, _filename)
    return Call("Call", callee, [ArrayLit("ArrayLit", parsed_args.values, false, sp, _filename)], [], sp, _filename)
  end if

  if _tok_kind_id(tok) == TK_NUMBER then
    sp = _tok_pos(tok)
    value = _tok_value(tok)
    _advance()
    if _is_float_literal(value) then
      return t.ast_leaf_new("Num", _parse_float_literal(value), sp, _filename)
    end if
    return t.ast_leaf_new("Num", _parse_int_literal(value), sp, _filename)
  end if

  if _tok_kind_id(tok) == TK_STRING then
    sp = _tok_pos(tok)
    value = _tok_value(tok)
    _advance()
    raw = _substr(value, 1, len(value) - 2)
    val = _decode_string_raw(raw, sp)
    if _has_error() then return end if
    return t.ast_leaf_new("Str", val, sp, _filename)
  end if

  if _tok_kind_id(tok) == TK_KW and(_tok_value(tok) == "true" or _tok_value(tok) == "false") then
    sp = _tok_pos(tok)
    value = _tok_value(tok)
    _advance()
    return t.ast_leaf_new("Bool", value == "true", sp, _filename)
  end if

  if _modern_mode == false and _tok_kind_id(tok) == TK_KW and _tok_value(tok) == "void" then
    sp = _tok_pos(tok)
    _advance()
    return t.ast_leaf_new("VoidLit", 0, sp, _filename)
  end if

  if _tok_kind_id(tok) == TK_IDENT then
    sp = _tok_pos(tok)
    value = _tok_value(tok)
    _advance()
    return t.ast_leaf_new("Var", value, sp, _filename)
  end if

  _set_error("Unexpected expression: " + _tok_desc(tok), _tok_pos(tok))
end function

/// Parse a typed symbolic inline x64 block.
/// @internal
function _parse_asm_expr()
  if _modern_mode then return _modern_parse_asm() end if
  start = _tok_pos(_expect_value(TK_IDENT, "asm"))
  if _has_error() then return end if
  unsafe = false
  if _tok_value(_peek()) == "unsafe" then _advance() unsafe = true end if
  arch = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  if _tok_value(arch) != "x64" then _set_error("Inline asm currently supports x64 only", _tok_pos(arch)) return end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  args = []
  names = []
  types = []
  optional = []
  modes = []
  _skip_newlines()
  if _match_kind(TK_RPAREN) == false then
    while true
      mode = _advance()
      if _tok_value(mode) != "in" and _tok_value(mode) != "inout" and _tok_value(mode) != "scratch" then
        _set_error("asm operand expects 'in', 'inout' or 'scratch'", _tok_pos(mode))
        return
      end if
      name_tok = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      name = _tok_value(name_tok)
      if name == "result" or _contains(names, name) then _set_error("duplicate or reserved asm operand name", _tok_pos(name_tok)) return end if
      _expect_value(TK_KW, "as")
      if _has_error() then return end if
      tref = _parse_type_ref()
      if _has_error() then return end if
      if _tok_value(mode) == "scratch" and (tref[0] != "int" and tref[0] != "bool" and tref[0] != "float" or tref[1]) then
        _set_error("asm scratch operands require int, bool or float", _tok_pos(name_tok))
        return
      end if
      if _tok_value(mode) == "scratch" then
        args = args + [t.ast_leaf_new("Num", 0, _tok_pos(name_tok), _filename)]
      else
        args = args + [t.ast_leaf_new("Var", name, _tok_pos(name_tok), _filename)]
      end if
      names = names + [name]
      types = types + [tref[0]]
      optional = optional + [tref[1]]
      modes = modes + [_tok_value(mode)]
      _skip_newlines()
      if _match_kind(TK_RPAREN) then break end if
      _expect_kind(TK_COMMA)
      if _has_error() then return end if
      _skip_newlines()
    end while
  end if
  result_type = "void"
  result_optional = false
  if _match_value(TK_KW, "returns") then
    tref = _parse_type_ref()
    if _has_error() then return end if
    result_type = tref[0]
    result_optional = tref[1]
  end if
  if _tok_kind_id(_peek()) != TK_NL then _set_error("asm header must end with a newline", _tok_pos(_peek())) return end if
  _skip_newlines()
  instructions = []
  while _tok_kind_id(_peek()) != TK_KW or _tok_value(_peek()) != "end"
    if _tok_kind_id(_peek()) == TK_EOF then _set_error("asm block is missing 'end asm'", start) return end if
    op = _advance()
    if _tok_kind_id(op) != TK_IDENT and _tok_kind_id(op) != TK_KW then
      _set_error("Expected asm instruction", _tok_pos(op))
      return
    end if
    operands = []
    while _tok_kind_id(_peek()) != TK_NL and _tok_kind_id(_peek()) != TK_EOF
      parts = ""
      while _tok_kind_id(_peek()) != TK_COMMA and _tok_kind_id(_peek()) != TK_NL and _tok_kind_id(_peek()) != TK_EOF
        parts = parts + _tok_value(_advance())
      end while
      if parts == "" then _set_error("empty asm operand", _tok_pos(_peek())) return end if
      operands = operands + [parts]
      if _match_kind(TK_COMMA) == false then break end if
    end while
    if len(operands) > 2 then _set_error("asm instructions support at most two operands", _tok_pos(op)) return end if
    instructions = instructions + [[_tok_value(op), operands]]
    _skip_newlines()
  end while
  _expect_value(TK_KW, "end")
  _expect_value(TK_IDENT, "asm")
  if _has_error() then return end if
  return AsmExpr("AsmExpr", args, names, types, optional, modes, result_type, result_optional, instructions, unsafe, start, _filename)
end function

/// Returns parse type ref.
/// @internal
function _parse_type_ref()
  tok = _peek()
  if _modern_mode and _modern_type_token(tok) == false then
    _set_error("Expected a type name (dynamic is only an omitted contract)", _tok_pos(tok))
    return
  end if
  if _tok_kind_id(tok) != TK_IDENT and _tok_kind_id(tok) != TK_KW then
    _set_error("Expected type name", _tok_pos(tok))
    return
  end if
  name = _tok_value(_advance())
  while _match_kind(TK_DOT)
    seg = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    name = name + "." + _tok_value(seg)
  end while
  name = _parse_array_type_suffix(name)
  if _has_error() then return end if
  optional = false
  if _modern_pending_close == false then optional = _match_value(TK_OP, "?") end if
  return [name, optional]
end function

/// Read the element contract without consuming an outer optional marker.
/// @internal
function _parse_array_type_suffix(name)
  global _typed_array_syntax_seen
  if s.toLowerAscii(name) != "array" or _match_value(TK_OP, "<") == false then return name end if
  token = _advance()
  key = binding_type_key(_tok_value(token))
  if _typed_array_element_code(key) == 0 then
    _set_error("Expected int, float, bool, string or bytes as array element type", _tok_pos(token))
    return ""
  end if
  suffix = ""
  if _match_value(TK_OP, "?") then suffix = "?" end if
  closed_type = false
  if _modern_mode then closed_type = _modern_type_close() else closed_type = _match_value(TK_OP, ">") end if
  if closed_type == false then
    _set_error("Expected '>' after array element type", _tok_pos(_peek()))
    return ""
  end if
  _typed_array_syntax_seen = true
  return "array<" + key + suffix + ">"
end function

/// Encode the primitive element type in the typed array header.
/// @internal
function _typed_array_element_code(name)
  if name == "int" then return 1 end if
  if name == "float" then return 2 end if
  if name == "bool" then return 3 end if
  if name == "string" then return 4 end if
  if name == "bytes" then return 5 end if
  return 0
end function

/// Return the array contract byte, including the optional-element bit.
/// @internal
function typed_array_code(name)
  if typeof(name) != "string" or s.startsWith(name, "array<") == false or s.endsWith(name, ">") == false then return 0 end if
  element = s.substr(name, 6, len(name) - 7)
  if s.endsWith(element, "?") then
    code = _typed_array_element_code(s.substr(element, 0, len(element) - 1))
    if code != 0 then return code | 128 end if
    return 0
  end if
  return _typed_array_element_code(element)
end function

/// Report whether generated stores must recognize typed array contracts.
/// @internal
function has_typed_arrays()
  return _typed_array_syntax_seen
end function

/// Returns parse parameter list.
/// @internal
function _parse_parameter_list()
  if _modern_mode then return _modern_parameters() end if
  names_chunks = []
  names_tail = []
  types_chunks = []
  types_tail = []
  optional_chunks = []
  optional_tail = []
  defaults_chunks = []
  defaults_tail = []
  variadic_index = -1
  saw_default = false
  index = 0
  _skip_newlines()
  if _match_kind(TK_RPAREN) then return ParameterList([], [], [], [], -1) end if
  while true
    name_tok = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    name = _tok_value(name_tok)
    ty = void
    optional = false
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "as" then
      _advance()
      tref = _parse_type_ref()
      if _has_error() then return end if
      ty = tref[0]
      optional = tref[1]
    end if
    variadic = _match_value(TK_OP, "...")
    default_value = void
    if _match_value(TK_OP, "=") then
      if variadic then _set_error("A variadic parameter cannot have a default value", _tok_pos(_peek())) return end if
      default_value = _parse_expr(0)
      if _has_error() then return end if
      saw_default = true
    else if saw_default and not variadic then
      _set_error("Required parameters cannot follow default parameters", _tok_pos(name_tok))
      return
    end if
    if variadic then variadic_index = index end if

    appn = _chunked_push(names_chunks, names_tail, name, 16)
    names_chunks = appn[0]
    names_tail = appn[1]
    appt = _chunked_push(types_chunks, types_tail, ty, 16)
    types_chunks = appt[0]
    types_tail = appt[1]
    appo = _chunked_push(optional_chunks, optional_tail, optional, 16)
    optional_chunks = appo[0]
    optional_tail = appo[1]
    appd = _chunked_push(defaults_chunks, defaults_tail, default_value, 16)
    defaults_chunks = appd[0]
    defaults_tail = appd[1]
    index = index + 1

    _skip_newlines()
    if _match_kind(TK_COMMA) then
      _skip_newlines()
      if _match_kind(TK_RPAREN) then break end if
      continue
    end if
    _expect_kind(TK_RPAREN)
    if _has_error() then return end if
    break
  end while
  names = _chunked_finish(names_chunks, names_tail)
  if variadic_index >= 0 and variadic_index != len(names) - 1 then
    _set_error("The variadic parameter must be last", _tok_pos(_peek()))
    return
  end if
  if len(names) > 1 then
    for i = 0 to len(names) - 2
      for j = i + 1 to len(names) - 1
        if names[i] == names[j] then _set_error("Duplicate function parameter", _tok_pos(_peek())) return end if
      end for
    end for
  end if
  return ParameterList(names, _chunked_finish(types_chunks, types_tail), _chunked_finish(optional_chunks, optional_tail), _chunked_finish(defaults_chunks, defaults_tail), variadic_index)
end function

/// Returns parse call arguments.
/// @internal
function _parse_call_arguments()
  values_chunks = []
  values_tail = []
  names_chunks = []
  names_tail = []
  named_seen = false
  named_symbol = "="
  if _modern_mode then named_symbol = ":" end if
  _skip_newlines()
  if _match_kind(TK_RPAREN) then return CallArguments([], []) end if
  while true
    arg_name = void
    if _tok_kind_id(_peek()) == TK_IDENT and _tok_kind_id(_peek2()) == TK_OP and _tok_value(_peek2()) == named_symbol then
      arg_name = _tok_value(_advance())
      _advance()
      named_seen = true
    else if named_seen then
      _set_error("Positional arguments cannot follow named arguments", _tok_pos(_peek()))
      return
    end if
    value = _parse_expr(0)
    if _has_error() then return end if
    appv = _chunked_push(values_chunks, values_tail, value, 16)
    values_chunks = appv[0]
    values_tail = appv[1]
    appn = _chunked_push(names_chunks, names_tail, arg_name, 16)
    names_chunks = appn[0]
    names_tail = appn[1]
    _skip_newlines()
    if _match_kind(TK_COMMA) then
      _skip_newlines()
      if _match_kind(TK_RPAREN) then break end if
      continue
    end if
    _expect_kind(TK_RPAREN)
    if _has_error() then return end if
    break
  end while
  return CallArguments(_chunked_finish(values_chunks, values_tail), _chunked_finish(names_chunks, names_tail))
end function

/// Parse or represent match number has dot in the MiniLang front end.
/// @internal
function _is_float_literal(text)
  if len(text) <= 0 then return false end if
  prefix = _substr(text, 0, 2)
  if prefix == "0x" or prefix == "0X" or prefix == "0b" or prefix == "0B" then return false end if
  for i = 0 to len(text) - 1
    if text[i] == "." or text[i] == "e" or text[i] == "E" then return true end if
  end for
  return false
end function

/// Reports whether contains dot.
/// @internal
function _containsDot(text)
  if len(text) <= 0 then return false end if
  for i = 0 to len(text) - 1
    if text[i] == "." then return true end if
  end for
  return false
end function

/// Returns parse postfix.
/// @internal
function _parse_postfix()
  expr = _parse_primary()
  if _has_error() then return end if
  while true
    tok = _peek()
    if _tok_kind_id(tok) == TK_LPAREN then
      sp = t.ast_pos(expr)
      if typeof(sp) != "int" then sp = _tok_pos(tok) end if
      _advance()
      parsed_args = _parse_call_arguments()
      if _has_error() then return end if
      expr = Call("Call", expr, parsed_args.values, parsed_args.names, sp, _filename)
      continue
    end if
    if _tok_kind_id(tok) == TK_LBRACK then
      sp = t.ast_pos(expr)
      if typeof(sp) != "int" then sp = _tok_pos(tok) end if
      _advance()
      _skip_newlines()
      idx = _parse_expr(0)
      if _has_error() then return end if
      _skip_newlines()
      _expect_kind(TK_RBRACK)
      if _has_error() then return end if
      expr = Index("Index", expr, idx, sp, _filename)
      continue
    end if
    if _tok_kind_id(tok) == TK_DOT then
      sp = t.ast_pos(expr)
      if typeof(sp) != "int" then sp = _tok_pos(tok) end if
      _advance()
      nm = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      expr = Member("Member", expr, _tok_value(nm), sp, _filename)
      continue
    end if
    if _tok_kind_id(tok) == TK_OP and _tok_value(tok) == "?." then
      sp = t.ast_pos(expr)
      if typeof(sp) != "int" then sp = _tok_pos(tok) end if
      _advance()
      nm = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      expr = SafeMember("SafeMember", expr, _tok_value(nm), sp, _filename)
      continue
    end if
    break
  end while
  return expr
end function

/// Returns parse unary.
/// @internal
function _parse_unary()
  t = _peek()
  if _tok_kind_id(t) == TK_OP and _tok_value(t) == "+" then
    sp = _tok_pos(t)
    _advance()
    _skip_newlines()
    r = _parse_unary()
    if _has_error() then return end if
    return Unary("Unary", "+", r, sp, _filename)
  end if
  if _tok_kind_id(t) == TK_OP and _tok_value(t) == "-" then
    sp = _tok_pos(t)
    _advance()
    _skip_newlines()
    r = _parse_unary()
    if _has_error() then return end if
    return Unary("Unary", "-", r, sp, _filename)
  end if
  if _tok_kind_id(t) == TK_OP and _tok_value(t) == "~" then
    sp = _tok_pos(t)
    _advance()
    _skip_newlines()
    r = _parse_unary()
    if _has_error() then return end if
    return Unary("Unary", "~", r, sp, _filename)
  end if
  if _tok_kind_id(t) == TK_KW and _tok_value(t) == "not" then
    if _modern_mode and _source[_tok_pos(t)] != "!" then
      _set_error("Use '!' for unary negation in Modern syntax", _tok_pos(t))
      return
    end if
    sp = _tok_pos(t)
    _advance()
    _skip_newlines()
    r = _parse_unary()
    if _has_error() then return end if
    return Unary("Unary", "not", r, sp, _filename)
  end if
  if _tok_kind_id(t) == TK_KW and _tok_value(t) == "await" then
    sp = _tok_pos(t)
    _advance()
    _skip_newlines()
    r = _parse_unary()
    if _has_error() then return end if
    callee = Var("Var", "__ml_await", sp, _filename)
    return Call("Call", callee, [r], [], sp, _filename)
  end if
  return _parse_postfix()
end function

/// Reports whether canonical type name.
/// @internal
function _canonical_type_name(raw_ty)
  if raw_ty == "integer" then return "int" end if
  if raw_ty == "boolean" then return "bool" end if
  if raw_ty == "str" then return "string" end if
  return raw_ty
end function

/// Reports whether is allowed type name.
/// @internal
function _is_allowed_type_name(ty)
  return ty == "int" or ty == "float" or ty == "bool" or ty == "string" or ty == "array" or ty == "bytes" or ty == "function" or ty == "struct" or ty == "enum" or ty == "error" or ty == "thread" or ty == "void" or ty == "unknown"
end function

/// Returns parse expr.
/// @internal
function _parse_expr(min_prec)
  left = _parse_unary()
  if _has_error() then return end if
  while true
    tok = _peek()
    op = ""
    if _tok_kind_id(tok) == TK_OP then op = _tok_value(tok) end if
    if _tok_kind_id(tok) == TK_KW and(_tok_value(tok) == "and" or _tok_value(tok) == "or" or _tok_value(tok) == "is" or _tok_value(tok) == "div") then op = _tok_value(tok) end if
    if op == "" then break end if
    if _modern_mode and (op == "and" or op == "or") and _source[_tok_pos(tok)] != "&" and _source[_tok_pos(tok)] != "|" then
      _set_error("Use '&&' or '||' in Modern expressions", _tok_pos(tok))
      return
    end if
    prec = _precedence(op)
    if prec < min_prec or prec < 0 then break end if
    _advance()
    _skip_newlines()

    if op == "is" then
      is_start = _tok_pos(tok)
      is_not = false
      if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "not" then
        if _modern_mode and _source[_tok_pos(_peek())] == "!" then _set_error("A negated type test uses 'is not Type'", _tok_pos(_peek())) return end if
        is_not = true
        _advance()
        _skip_newlines()
      end if

      ty_tok = _peek()
      if _modern_mode and _modern_type_token(ty_tok) == false then _set_error("Expected type name after 'is'", _tok_pos(ty_tok)) return end if
      if _tok_kind_id(ty_tok) != TK_IDENT and _tok_kind_id(ty_tok) != TK_KW then
        _set_error("Expected type name after 'is'", _tok_pos(ty_tok))
        return
      end if

      ty_raw = _tok_value(_advance())
      while _match_kind(TK_DOT)
        seg = _expect_kind(TK_IDENT)
        if _has_error() then return end if
        ty_raw = ty_raw + "." + _tok_value(seg)
      end while

      ty_raw = _parse_array_type_suffix(ty_raw)
      if _has_error() then return end if
      ty_l = s.toLowerAscii(ty_raw)
      ty_canon = ty_raw
      if _containsDot(ty_raw) == false then
        ty_canon = _canonical_type_name(ty_l)
      end if

      sp = t.ast_pos(left)
      if typeof(sp) != "int" then sp = is_start end if

      if _is_allowed_type_name(ty_canon) then
        tvar = t.ast_leaf_new("Var", "typeof", is_start, _filename)
        tcall = Call("Call", tvar,[left], [], sp, _filename)
        rhs = t.ast_leaf_new("Str", ty_canon, _tok_pos(ty_tok), _filename)
        cmp = t.ast_bin_new(tcall, "==", rhs, sp, _filename)
        if is_not then
          left = Unary("Unary", "not", cmp, sp, _filename)
        else
          left = cmp
        end if
      else
        left = IsType("IsType", left, ty_raw, is_not, sp, _filename)
      end if
      continue
    end if

    right = _parse_expr(prec + 1)
    if _has_error() then return end if
    sp = t.ast_pos(left)
    if typeof(sp) != "int" then sp = _tok_pos(tok) end if
    if op == "??" then
      left = Coalesce("Coalesce", left, right, sp, _filename)
    else
      left = t.ast_bin_new(left, op, right, sp, _filename)
    end if
  end while
  return left
end function

/// Returns parse ident list.
/// @internal
function _parse_ident_list(end_kind)
  items_chunks = []
  items_tail = []
  _skip_newlines()
  if _match_kind(end_kind) then return _chunked_finish(items_chunks, items_tail) end if
  while true
    t = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    app = _chunked_push(items_chunks, items_tail, _tok_value(t), 32)
    items_chunks = app[0]
    items_tail = app[1]
    _skip_newlines()
    if _match_kind(TK_COMMA) then
      _skip_newlines()
      if _match_kind(end_kind) then break end if
      continue
    end if
    _expect_kind(end_kind)
    if _has_error() then return end if
    break
  end while
  return _chunked_finish(items_chunks, items_tail)
end function

/// Parse or represent skip stmt seps in the MiniLang front end.
/// @internal
function _skip_stmt_seps()
  while true
    if _match_kind(TK_NL) then continue end if
    if _match_kind(TK_SEMI) then continue end if
    break
  end while
end function

/// Parse or represent expect block nl in the MiniLang front end.
/// @internal
function _expect_block_nl()
  if _match_kind(TK_NL) or _match_kind(TK_SEMI) then
    _skip_stmt_seps()
    return
  end if
end function

/// Reports whether is end of.
/// @internal
function _is_end_of(what)
  next_kind = _tok_kind_id(_peek2())
  return _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "end" and (next_kind == TK_KW or next_kind == TK_IDENT) and _tok_value(_peek2()) == what
end function

/// Parse or represent expect end of in the MiniLang front end.
/// @internal
function _expect_end_of(what)
  _expect_value(TK_KW, "end")
  if _has_error() then return end if
  tok = _peek()
  kind = _tok_kind_id(tok)
  if (kind != TK_KW and kind != TK_IDENT) or _tok_value(tok) != what then
    _set_error("Expected '" + what + "'", _tok_pos(tok))
    return
  end if
  _advance()
end function

/// Returns parse dotted name.
/// @internal
function _parse_dotted_name()
  t = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  out_name = _tok_value(t)
  while _match_kind(TK_DOT)
    seg = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    out_name = out_name + "." + _tok_value(seg)
  end while
  return out_name
end function

/// Parse or represent peek non nl in the MiniLang front end.
/// @internal
function _peek_non_nl()
  /// Current tokens used by this routine.
  /// @internal
  global _tokens, _i
  j = _i
  while j < _token_count(_tokens) and _tok_kind_id(j) == TK_NL
    j = j + 1
  end while
  if j >= _token_count(_tokens) then
    return _token_count(_tokens) - 1
  end if
  return j
end function

/// Returns parse extern param.
/// @internal
function _parse_extern_param()
  is_out = false
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "out" then
    is_out = true
    _advance()
  end if
  t = _peek()
  if _tok_kind_id(t) != TK_IDENT and _tok_kind_id(t) != TK_KW then
    _set_error("external parameter expects a type or '<name> as <type>'", _tok_pos(t))
    return
  end if
  first = _tok_value(_advance())
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "as" then
    _advance()
    ty_tok = _peek()
    if _tok_kind_id(ty_tok) != TK_IDENT and _tok_kind_id(ty_tok) != TK_KW then
      _set_error("external parameter expects a type name after 'as'", _tok_pos(ty_tok))
      return
    end if
    ty = _tok_value(_advance())
    return ExternParam("ExternParam", first, ty, is_out)
  end if
  return ExternParam("ExternParam", 0, first, is_out)
end function

/// Returns parse extern param list.
/// @internal
function _parse_extern_param_list(end_kind)
  items_chunks = []
  items_tail = []
  _skip_newlines()
  if _match_kind(end_kind) then return _chunked_finish(items_chunks, items_tail) end if
  while true
    p = _parse_extern_param()
    if _has_error() then return end if
    app = _chunked_push(items_chunks, items_tail, p, 32)
    items_chunks = app[0]
    items_tail = app[1]
    _skip_newlines()
    if _match_kind(TK_COMMA) then
      _skip_newlines()
      if _match_kind(end_kind) then break end if
      continue
    end if
    _expect_kind(end_kind)
    if _has_error() then return end if
    break
  end while
  return _chunked_finish(items_chunks, items_tail)
end function

/// Returns parse namespace def.
/// @internal
function _parse_namespace_def(start_pos)
  /// Current ns depth used by this routine.
  /// @internal
  global _ns_depth, _func_depth
  _expect_value(TK_KW, "namespace")
  if _has_error() then return end if
  if _func_depth > 0 then
    _set_error("'namespace' is only permitted at the top level", start_pos)
    return
  end if

  ns_name = _parse_dotted_name()
  if _has_error() then return end if
  _expect_block_nl()

  _ns_depth = _ns_depth + 1
  body_chunks = []
  body_tail = []
  _skip_stmt_seps()
  while not _is_end_of("namespace")
    if _tok_kind_id(_peek()) == TK_EOF then
      _set_error("namespace ends unexpectedly (missing 'end namespace'?)", _tok_pos(_peek()))
      break
    end if
    t = _peek()
    if _tok_kind_id(t) == TK_KW and _tok_value(t) == "import" then
      _set_error("'import' is not allowed inside a namespace", _tok_pos(t))
      if _collect_errors then
        _record_error(_last_error)
        _clear_error()
        _sync_stmt([], "namespace")
        if len(_errors) >= _max_errors then
          break
        end if
        _skip_stmt_seps()
        continue
      end if
      break
    end if

    if _tok_kind_id(t) == TK_KW and(_tok_value(t) == "function" or _tok_value(t) == "struct" or _tok_value(t) == "class" or _tok_value(t) == "binary" or _tok_value(t) == "abstract" or _tok_value(t) == "final" or _tok_value(t) == "interface" or _tok_value(t) == "enum" or _tok_value(t) == "namespace" or _tok_value(t) == "extern" or _tok_value(t) == "const") then
      if _collect_errors then
        st = _parse_stmt_recover([], "namespace")
        if st != 0 then
          app = _chunked_push(body_chunks, body_tail, st, 32)
          body_chunks = app[0]
          body_tail = app[1]
        else
          if len(_errors) >= _max_errors then
            break
          end if
        end if
      else
        st = _parse_stmt()
        if _has_error() then break end if
        app = _chunked_push(body_chunks, body_tail, st, 32)
        body_chunks = app[0]
        body_tail = app[1]
      end if
      _skip_stmt_seps()
      continue
    end if

    if _tok_kind_id(t) == TK_IDENT then
      st = 0
      if _collect_errors then
        st = _parse_stmt_recover([], "namespace")
        if st == 0 then
          if len(_errors) >= _max_errors then
            break
          end if
          _skip_stmt_seps()
          continue
        end if
      else
        st = _parse_stmt()
        if _has_error() then break end if
      end if
      if st.node_kind == "Assign" then
        app2 = _chunked_push(body_chunks, body_tail, st, 32)
        body_chunks = app2[0]
        body_tail = app2[1]
        _skip_stmt_seps()
        continue
      end if
      _set_error("Inside a namespace, only declarations/globals are allowed (e.g. 'x = ...')", _tok_pos(t))
      if _collect_errors then
        _record_error(_last_error)
        _clear_error()
        _sync_stmt([], "namespace")
        if len(_errors) >= _max_errors then
          break
        end if
        _skip_stmt_seps()
        continue
      end if
      break
    end if

    _set_error("Inside a namespace, only declarations are allowed", _tok_pos(t))
    if _collect_errors then
      _record_error(_last_error)
      _clear_error()
      _sync_stmt([], "namespace")
      if len(_errors) >= _max_errors then
        break
      end if
      _skip_stmt_seps()
      continue
    end if
    break
  end while
  _ns_depth = _ns_depth - 1
  if _has_error() then return end if
  _expect_end_of("namespace")
  if _has_error() then return end if
  return NamespaceDef("NamespaceDef", ns_name, _chunked_finish(body_chunks, body_tail), start_pos, _filename)
end function

/// Returns parse block until end.
/// @internal
function _parse_block_until_end(end_type, start_pos)
  stmts_chunks = []
  stmts_tail = []
  _skip_stmt_seps()
  while true
    if _is_end_of(end_type) then break end if
    if _tok_kind_id(_peek()) == TK_EOF then
      _set_error("Block ended unexpectedly (missing 'end " + end_type + "'?)", _tok_pos(_peek()))
      return
    end if
    if _collect_errors then
      st = _parse_stmt_recover([], end_type)
      if st != 0 then
        app = _chunked_push(stmts_chunks, stmts_tail, st, 64)
        stmts_chunks = app[0]
        stmts_tail = app[1]
      else
        if len(_errors) >= _max_errors then
          break
        end if
      end if
    else
      st = _parse_stmt()
      if _has_error() then return end if
      app2 = _chunked_push(stmts_chunks, stmts_tail, st, 64)
      stmts_chunks = app2[0]
      stmts_tail = app2[1]
    end if
    _skip_stmt_seps()
  end while
  return _chunked_finish(stmts_chunks, stmts_tail)
end function

/// Reports whether contains.
/// @internal
function _contains(arr, value)
  if len(arr) <= 0 then return false end if
  for i = 0 to len(arr) - 1
    if arr[i] == value then return true end if
  end for
  return false
end function

/// Parse or represent record error in the MiniLang front end.
/// @internal
function _record_error(err)
  /// Current errors used by this routine.
  /// @internal
  global _errors, _max_errors
  if typeof(err) != "struct" then return end if
  if len(_errors) >= _max_errors then return end if
  _errors = _errors +[err]
end function

/// Parse or represent sync stmt in the MiniLang front end.
/// @internal
function _sync_stmt(stop_keywords, end_type)
  /// Current i used by this routine.
  /// @internal
  global _i
  start_i = _i
  while true
    t = _peek()
    if _tok_kind_id(t) == TK_EOF then
      return
    end if

    if _tok_kind_id(t) == TK_NL or _tok_kind_id(t) == TK_SEMI then
      _skip_stmt_seps()
      return
    end if

    if _tok_kind_id(t) == TK_KW then
      if _contains(stop_keywords, _tok_value(t)) then
        return
      end if
      if _tok_value(t) == "end" or _tok_value(t) == "else" or _tok_value(t) == "case" or _tok_value(t) == "default" then
        return
      end if
      if typeof(end_type) == "string" and _is_end_of(end_type) then
        return
      end if
    end if

    _advance()
    if _i == start_i and _tok_kind_id(_peek()) != TK_EOF then
      _advance()
    end if
    start_i = _i
  end while
end function

/// Reports whether is case value continuation start.
/// @internal
function _is_case_value_continuation_start(tok)
  if _tok_kind_id(tok) == TK_NUMBER or _tok_kind_id(tok) == TK_STRING or _tok_kind_id(tok) == TK_LPAREN or _tok_kind_id(tok) == TK_LBRACK then
    return true
  end if
  if _tok_kind_id(tok) == TK_OP and(_tok_value(tok) == "-" or _tok_value(tok) == "~") then
    return true
  end if
  if _tok_kind_id(tok) == TK_KW and(_tok_value(tok) == "true" or _tok_value(tok) == "false" or _tok_value(tok) == "not") then
    return true
  end if
  return false
end function

/// Returns parse block until.
/// @internal
function _parse_block_until(stop_keywords, end_type, start_pos)
  stmts_chunks = []
  stmts_tail = []
  _skip_stmt_seps()
  while true
    t = _peek()
    if _tok_kind_id(t) == TK_KW and _contains(stop_keywords, _tok_value(t)) then break end if
    if typeof(end_type) == "string" and _is_end_of(end_type) then break end if
    if _tok_kind_id(t) == TK_EOF then
      if typeof(end_type) == "string" then
        _set_error("Block ended unexpectedly (missing 'end " + end_type + "'?)", _tok_pos(t))
      else
        _set_error("Block ended unexpectedly", _tok_pos(t))
      end if
      return
    end if
    if _collect_errors then
      st = _parse_stmt_recover(stop_keywords, end_type)
      if st != 0 then
        app = _chunked_push(stmts_chunks, stmts_tail, st, 64)
        stmts_chunks = app[0]
        stmts_tail = app[1]
      else
        if len(_errors) >= _max_errors then
          break
        end if
      end if
    else
      st = _parse_stmt()
      if _has_error() then return end if
      app2 = _chunked_push(stmts_chunks, stmts_tail, st, 64)
      stmts_chunks = app2[0]
      stmts_tail = app2[1]
    end if
    _skip_stmt_seps()
  end while
  return _chunked_finish(stmts_chunks, stmts_tail)
end function

/// Returns parse stmt.
/// @internal
/// Parse an inert attribute value with the same signed61 range as the wire format.
function _attribute_literal()
  tok = _advance()
  if _tok_kind_id(tok) == TK_STRING then return _decode_string_token(tok) end if
  word = _tok_value(tok)
  if word == "true" then return true end if
  if word == "false" then return false end if
  negative = word == "-"
  number = tok
  if negative then number = _advance() end if
  raw = _tok_value(number)
  if _tok_kind_id(number) != TK_NUMBER or _is_float_literal(raw) then
    _set_error("Function attribute arguments must be string, integer or boolean literals", _tok_pos(tok))
    return
  end if
  radix = 10
  start = 0
  prefix = s.toLowerAscii(_substr(raw, 0, 2))
  if prefix == "0x" then radix = 16; start = 2 end if
  if prefix == "0b" then radix = 2; start = 2 end if
  limit = -1152921504606846975
  if negative then limit = limit - 1 end if
  result = 0
  for index = start to len(raw) - 1
    digit = _hex_value(raw[index])
    if result < (limit + digit) / radix then
      _set_error("Function attribute integer is out of range", _tok_pos(tok))
      return
    end if
    result = result * radix - digit
  end for
  if negative then return result end if
  return -result
end function

/// Parse a run of consecutive `@name[literal, ...]` attribute clauses.
/// @internal
function _function_attributes()
  attributes = []
  while _match_value(TK_OP, "@")
    _expect_kind(TK_LBRACK)
    if _has_error() then return end if
    name = _parse_dotted_name()
    if _has_error() then return end if
    values = []
    if _match_kind(TK_LPAREN) then
      _skip_newlines()
      while not _match_kind(TK_RPAREN)
        values = values + [_attribute_literal()]
        if _has_error() then return end if
        _skip_newlines()
        if not _match_kind(TK_COMMA) then
          _expect_kind(TK_RPAREN)
          break
        end if
        _skip_newlines()
      end while
    end if
    _expect_kind(TK_RBRACK)
    if _has_error() then return end if
    attributes = attributes + [[name, values]]
    _skip_newlines()
  end while
  return attributes
end function

/// Parse attribute clauses followed by the function declaration they annotate.
/// @param start Token position of the leading `@`, used for error reporting.
/// @internal
function _attributed_function(start)
  attributes = _function_attributes()
  if _has_error() then return end if
  node = _parse_stmt()
  if _has_error() then return end if
  if t.ast_kind(node) != "FunctionDef" then
    _set_error("Attributes require a function declaration", start)
    return
  end if
  node.attributes = attributes
  return node
end function

/// Back an event with copy-on-write subscriptions and a private emitter.
/// @param name Event name used to derive the private slot and helper names.
/// @param parsed Parsed signature of the event declaration.
/// @param pos Token position reported for invalid event signatures.
function _event_members(name, parsed, pos)
  if parsed.variadic_index >= 0 then
    _set_error("Event parameters cannot be variadic or have defaults", pos)
    return
  end if
  for each default_value in parsed.defaults
    if default_value is not void then
      _set_error("Event parameters cannot be variadic or have defaults", pos)
      return
    end if
  end for
  slot = "__ml_event_" + name
  item = "_ml_subscriber"
  while _contains(parsed.names, item)
    item = item + "_"
  end while
  receiver = Var("Var", "this", 0, "")
  handlers = Member("Member", receiver, slot, 0, "")
  handler = Var("Var", "handler", 0, "")
  subscriber = Var("Var", item, 0, "")
  kept = Var("Var", "kept", 0, "")
  equal = Bin("Bin", subscriber, "==", handler, 0, "")
  not_equal = Bin("Bin", subscriber, "!=", handler, 0, "")
  same = If("If", equal, [Return("Return", void, 0, "")], [], [], 0, "")
  add = Bin("Bin", handlers, "+", ArrayLit("ArrayLit", [handler], false, 0, ""), 0, "")
  keep = Bin("Bin", kept, "+", ArrayLit("ArrayLit", [subscriber], false, 0, ""), 0, "")
  append = Assign("Assign", "kept", keep, void, false, 0, "")
  add_body = [ForEach("ForEach", item, handlers, [same], 0, ""), SetMember("SetMember", receiver, slot, add, 0, "")]
  remove_body = [Assign("Assign", "kept", ArrayLit("ArrayLit", [], false, 0, ""), void, false, 0, ""),
    ForEach("ForEach", item, handlers, [If("If", not_equal, [append], [], [], 0, "")], 0, ""),
    SetMember("SetMember", receiver, slot, kept, 0, "")]
  args = []
  for each param in parsed.names
    args = args + [Var("Var", param, 0, "")]
  end for
  fire = ExprStmt("ExprStmt", Call("Call", subscriber, args, [], 0, ""), 0, "")
  emit_body = [ForEach("ForEach", item, handlers, [fire], 0, "")]
  subscribe = _new_function_node("subscribe_" + name, ["handler"], add_body, false, false, true,
    ["function"], [false], [void], -1, void, false, false, false, pos, _filename)
  unsubscribe = _new_function_node("unsubscribe_" + name, ["handler"], remove_body, false, false, true,
    ["function"], [false], [void], -1, void, false, false, false, pos, _filename)
  emit = _new_function_node("emit_" + name, parsed.names, emit_body, false, false, false,
    parsed.types, parsed.optionals, parsed.defaults, -1, void, false, false, false, pos, _filename)
  return [slot, [subscribe, unsubscribe, emit]]
end function

/// Parse one statement, delegating to the modern parser when modern mode is active.
/// @internal
function _parse_stmt()
  if _modern_mode then return _modern_statement() end if
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt
  t = _peek()
  start_pos = _tok_pos(t)
  kind = _tok_kind_id(t)
  value = _tok_value(t)

  if kind == TK_OP and value == "@" then return _attributed_function(start_pos) end if

  if kind == TK_IDENT and value == "asm" and (_tok_value(_peek2()) == "x64" or _tok_value(_peek2()) == "unsafe") then
    expr = _parse_asm_expr()
    if _has_error() then return end if
    return ExprStmt("ExprStmt", expr, start_pos, _filename)
  end if

  if kind == TK_KW and value == "package" then
    return _parse_stmt_package(start_pos, t)
  end if

  if kind == TK_KW and value == "namespace" then
    return _parse_stmt_namespace(start_pos, t)
  end if

  if kind == TK_KW and value == "import" then
    return _parse_stmt_import(start_pos, t)
  end if

  if kind == TK_KW and value == "const" then
    return _parse_stmt_const(start_pos, t)
  end if

  if kind == TK_KW and value == "synchronized" then
    return _parse_stmt_synchronized(start_pos, t)
  end if

  if kind == TK_KW and value == "print" then
    return _parse_stmt_print(start_pos, t)
  end if

  if kind == TK_KW and value == "break" then
    return _parse_stmt_break(start_pos, t)
  end if

  if kind == TK_KW and value == "continue" then
    return _parse_stmt_continue(start_pos, t)
  end if

  if kind == TK_KW and value == "global" then
    return _parse_stmt_global(start_pos, t)
  end if

  if kind == TK_KW and value == "return" then
    return _parse_stmt_return(start_pos, t)
  end if

  if kind == TK_KW and value == "yield" then
    return _parse_stmt_yield(start_pos, t)
  end if

  if kind == TK_KW and value == "defer" then
    return _parse_stmt_defer(start_pos, t)
  end if

  if kind == TK_KW and value == "extern" then
    return _parse_stmt_extern(start_pos, t)
  end if

  if kind == TK_KW and(value == "struct" or value == "class" or value == "binary" or value == "abstract" or value == "final") then
    return _parse_stmt_struct(start_pos, t)
  end if

  if kind == TK_KW and value == "interface" then
    return _parse_stmt_interface(start_pos, t)
  end if

  if kind == TK_KW and value == "enum" then
    return _parse_stmt_enum(start_pos, t)
  end if

  is_lazy_iterator = kind == TK_IDENT and value == "lazy" and _tok_kind_id(_peek2()) == TK_KW and _tok_value(_peek2()) == "iterator" and _tok_kind_id(_peek3()) == TK_KW and _tok_value(_peek3()) == "function"
  if (kind == TK_KW and(value == "function" or value == "async" or value == "iterator")) or is_lazy_iterator then
    return _parse_stmt_function(start_pos, t)
  end if

  if kind == TK_KW and value == "loop" then
    return _parse_stmt_loop(start_pos, t)
  end if

  if (kind == TK_KW and value == "switch") or ((kind == TK_KW or kind == TK_IDENT) and value == "match" and _tok_kind_id(_peek2()) != TK_OP and _tok_kind_id(_peek2()) != TK_DOT) then
    return _parse_stmt_switch(start_pos, t)
  end if

  if kind == TK_KW and value == "if" then
    return _parse_stmt_if(start_pos, t)
  end if

  if kind == TK_KW and value == "while" then
    return _parse_stmt_while(start_pos, t)
  end if

  if kind == TK_KW and value == "for" then
    return _parse_stmt_for(start_pos, t)
  end if

  if kind == TK_IDENT then
    return _parse_stmt_ident(start_pos, t)
  end if

  _set_error("Unknown statement: " + _tok_desc(t), start_pos)
end function

/// Returns parse stmt package.
/// @internal
function _parse_stmt_package(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  if _func_depth > 0 or _ns_depth > 0 then
    _set_error("'package' is only allowed at top level", _tok_pos(t))
    return
  end if
  if _seen_package then
    _set_error("'package' may only appear once per file", _tok_pos(t))
    return
  end if
  if _seen_nonpackage_toplevel_stmt then
    _set_error("'package' must be the first statement in the file", _tok_pos(t))
    return
  end if
  _seen_package = true
  _advance()
  name = _parse_dotted_name()
  if _has_error() then return end if
  return NamespaceDecl("NamespaceDecl", name, start_pos, _filename)
end function

/// Returns parse stmt namespace.
/// @internal
function _parse_stmt_namespace(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  return _parse_namespace_def(start_pos)
end function

/// Returns parse stmt import.
/// @internal
function _parse_stmt_import(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  if _func_depth > 0 or _ns_depth > 0 then
    _set_error("'import' is only allowed at top level", _tok_pos(t))
    return
  end if
  _advance()
  module_name = 0
  path = ""
  if _tok_kind_id(_peek()) == TK_STRING then
    st = _advance()
    path = _decode_string_token(st)
    if _has_error() then return end if
  else
    module_name = _parse_dotted_name()
    if _has_error() then return end if
    path = _replaceDotsWithSlash(module_name) + ".ml"
  end if
  alias = 0
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "as" then
    _advance()
    a = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    alias = _tok_value(a)
  end if
  return Import("Import", path, alias, module_name, start_pos, _filename)
end function

/// Returns parse stmt const.
/// @internal
function _parse_stmt_const(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  n = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_value(TK_OP, "=")
  if _has_error() then return end if
  e = _parse_expr(0)
  if _has_error() then return end if
  return ConstDecl("ConstDecl", _tok_value(n), e, start_pos, _filename)
end function

/// Returns parse stmt synchronized.
/// @internal
function _parse_stmt_synchronized(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  if _match_kind(TK_LPAREN) then
    lock_expr = _parse_expr(0)
    if _has_error() then return end if
    _expect_kind(TK_RPAREN)
    if _has_error() then return end if
    _expect_block_nl()
    body = _parse_block_until_end("synchronized", start_pos)
    if _has_error() then return end if
    _expect_end_of("synchronized")
    if _has_error() then return end if
    return SynchronizedBlock("SynchronizedBlock", lock_expr, body, 0, start_pos, _filename)
  end if
  n = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_value(TK_OP, "=")
  if _has_error() then return end if
  e = _parse_expr(0)
  if _has_error() then return end if
  return SynchronizedDecl("SynchronizedDecl", _tok_value(n), e, start_pos, _filename)
end function

/// Returns parse stmt print.
/// @internal
function _parse_stmt_print(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  e = _parse_expr(0)
  if _has_error() then return end if
  return Print("Print", e, start_pos, _filename)
end function

/// Returns parse stmt break.
/// @internal
function _parse_stmt_break(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  if _tok_kind_id(_peek()) == TK_NUMBER and not _is_float_literal(_tok_value(_peek())) then
    nraw = _tok_value(_advance())
    n = _parse_int_literal(nraw)
    if typeof(n) != "int" then n = 1 end if
    if n < 1 then n = 1 end if
    return Break("Break", n, start_pos, _filename)
  end if
  return Break("Break", 1, start_pos, _filename)
end function

/// Returns parse stmt continue.
/// @internal
function _parse_stmt_continue(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  return Continue("Continue", start_pos, _filename)
end function

/// Returns parse stmt global.
/// @internal
function _parse_stmt_global(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  if _func_depth <= 0 then
    _set_error("'global' is only allowed inside functions", _tok_pos(t))
    return
  end if
  _advance()
  n0 = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  names_chunks = []
  names_tail = []
  appn0 = _chunked_push(names_chunks, names_tail, _tok_value(n0), 16)
  names_chunks = appn0[0]
  names_tail = appn0[1]
  while _match_kind(TK_COMMA)
    if _tok_kind_id(_peek()) == TK_NL or _tok_kind_id(_peek()) == TK_SEMI or _tok_kind_id(_peek()) == TK_EOF then
      break
    end if
    ni = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    appn = _chunked_push(names_chunks, names_tail, _tok_value(ni), 16)
    names_chunks = appn[0]
    names_tail = appn[1]
  end while
  return GlobalDecl("GlobalDecl", _chunked_finish(names_chunks, names_tail), start_pos, _filename)
end function

/// Returns parse stmt return.
/// @internal
function _parse_stmt_return(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  nxt = _peek()
  if _tok_kind_id(nxt) == TK_NL or _tok_kind_id(nxt) == TK_SEMI or _tok_kind_id(nxt) == TK_EOF then
    return Return("Return", 0, start_pos, _filename)
  end if
  if _tok_kind_id(nxt) == TK_KW and(_tok_value(nxt) == "end" or _tok_value(nxt) == "else" or _tok_value(nxt) == "case" or _tok_value(nxt) == "default") then
    return Return("Return", 0, start_pos, _filename)
  end if
  e = _parse_expr(0)
  if _has_error() then return end if
  return Return("Return", e, start_pos, _filename)
end function

/// Returns parse stmt yield.
/// @internal
function _parse_stmt_yield(start_pos, tok)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth
  if _func_depth <= 0 then _set_error("'yield' is only allowed inside iterator functions", start_pos) return end if
  _advance()
  nxt = _peek()
  if _tok_kind_id(nxt) == TK_NL or _tok_kind_id(nxt) == TK_SEMI or _tok_kind_id(nxt) == TK_EOF then
    return Yield("Yield", 0, start_pos, _filename)
  end if
  if _tok_kind_id(nxt) == TK_KW and(_tok_value(nxt) == "end" or _tok_value(nxt) == "else" or _tok_value(nxt) == "case" or _tok_value(nxt) == "default") then
    return Yield("Yield", 0, start_pos, _filename)
  end if
  value = _parse_expr(0)
  if _has_error() then return end if
  return Yield("Yield", value, start_pos, _filename)
end function

/// Returns parse stmt defer.
/// @internal
function _parse_stmt_defer(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  if _func_depth <= 0 then
    _set_error("'defer' is only allowed inside functions", _tok_pos(t))
    return
  end if
  _advance()
  e = _parse_expr(0)
  if _has_error() then return end if
  if typeof(e) != "struct" or try(e.node_kind) != "Call" then
    _set_error("'defer' expects a function or method call", start_pos)
    return
  end if
  return Defer("Defer", e, -1, [], "", start_pos, _filename)
end function

/// Returns parse stmt extern.
/// @internal
function _parse_stmt_extern(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  if _func_depth > 0 then
    _set_error("'extern' is only allowed at top-level / inside namespace", _tok_pos(t))
    return
  end if
  _advance()

  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "struct" then
    _advance()
    nm = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    _expect_block_nl()
    fields_chunks = []
    fields_tail = []
    field_tys_chunks = []
    field_tys_tail = []
    while not _is_end_of("struct")
      _skip_stmt_seps()
      if _is_end_of("struct") then break end if
      if _tok_kind_id(_peek()) == TK_EOF then
        _set_error("extern struct ended unexpectedly (missing 'end struct'?)", _tok_pos(_peek()))
        return
      end if
      fn = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      _expect_value(TK_KW, "as")
      if _has_error() then return end if
      ty_tok = _peek()
      if _tok_kind_id(ty_tok) != TK_IDENT and _tok_kind_id(ty_tok) != TK_KW then
        _set_error("extern struct field expects typename after 'as'", _tok_pos(ty_tok))
        return
      end if
      fty = _tok_value(_advance())
      appf = _chunked_push(fields_chunks, fields_tail, _tok_value(fn), 16)
      fields_chunks = appf[0]
      fields_tail = appf[1]
      appty = _chunked_push(field_tys_chunks, field_tys_tail, fty, 16)
      field_tys_chunks = appty[0]
      field_tys_tail = appty[1]
      _expect_block_nl()
    end while
    _expect_end_of("struct")
    if _has_error() then return end if
    return StructDef("StructDef", _tok_value(nm), _chunked_finish(fields_chunks, fields_tail), [], [], [], [], [], _chunked_finish(field_tys_chunks, field_tys_tail), start_pos, _filename, void, false, [], [], false, false, [], [], [], [], [], [], "", -1, -1, false)
  end if

  _expect_value(TK_KW, "function")
  if _has_error() then return end if
  nm = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  params = _parse_extern_param_list(TK_RPAREN)
  if _has_error() then return end if

  if not(_tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "from") then
    _set_error("extern function expects 'from \"...\"'", _tok_pos(_peek()))
    return
  end if
  _advance()

  dll_tok = _expect_kind(TK_STRING)
  if _has_error() then return end if
  dll = _decode_string_token(dll_tok)
  if _has_error() then return end if

  sym_name = 0
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "symbol" then
    _advance()
    st = _expect_kind(TK_STRING)
    if _has_error() then return end if
    sym_name = _decode_string_token(st)
    if _has_error() then return end if
  end if

  ret_ty = "int"
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "returns" then
    _advance()
    rt = _peek()
    if _tok_kind_id(rt) != TK_IDENT and _tok_kind_id(rt) != TK_KW then
      _set_error("returns expects typename", _tok_pos(rt))
      return
    end if
    ret_ty = _tok_value(_advance())
  end if

  variadic_fixed = -1
  if _tok_value(_peek()) == "variadic" then
    _advance()
    count_tok = _expect_kind(TK_NUMBER)
    if _has_error() then return end if
    if _match_number_has_dot(_tok_value(count_tok)) then
      _set_error("variadic expects an integer fixed-argument count", _tok_pos(count_tok))
      return
    end if
    variadic_fixed = _parse_int_literal(_tok_value(count_tok))
    if typeof(variadic_fixed) != "int" or variadic_fixed < 0 or variadic_fixed > len(params) then
      _set_error("variadic fixed-argument count exceeds the declared parameters", _tok_pos(count_tok))
      return
    end if
  end if
  return ExternFunctionDef("ExternFunctionDef", _tok_value(nm), params, dll, sym_name, ret_ty, variadic_fixed, start_pos, _filename)
end function

/// Returns parse stmt interface.
/// @internal
function _parse_stmt_interface(start_pos, tok)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth
  if _func_depth > 0 then _set_error("'interface' is only allowed at declaration scope", start_pos) return end if
  _advance()
  name_tok = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  bases = []
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "extends" then
    _advance()
    while true
      base_ref = _parse_type_ref()
      if _has_error() then return end if
      if base_ref[1] then _set_error("A base interface cannot be optional", _tok_pos(_peek())) return end if
      bases = bases + [base_ref[0]]
      if not _match_kind(TK_COMMA) then break end if
    end while
  end if
  _expect_block_nl()
  methods_chunks = []
  methods_tail = []
  while not _is_end_of("interface")
    _skip_stmt_seps()
    if _is_end_of("interface") then break end if
    attributes = _function_attributes()
    if _has_error() then return end if
    _expect_value(TK_KW, "function")
    if _has_error() then return end if
    mpos = _tok_pos(_peek())
    method_name = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    _expect_kind(TK_LPAREN)
    if _has_error() then return end if
    parsed = _parse_parameter_list()
    if _has_error() then return end if
    if len(parsed.defaults) > 0 then
      for i = 0 to len(parsed.defaults) - 1
        if typeof(parsed.defaults[i]) != "void" then _set_error("Interface methods cannot declare default values", mpos) return end if
      end for
    end if
    return_type = void
    return_optional = false
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "returns" then
      _advance()
      rt = _parse_type_ref()
      if _has_error() then return end if
      return_type = rt[0]
      return_optional = rt[1]
    end if
    method = _new_function_node(_tok_value(method_name), parsed.names, [], false, false, false, parsed.types, parsed.optionals, [], parsed.variadic_index, return_type, return_optional, false, false, mpos, _filename)
    method.attributes = attributes
    app = _chunked_push(methods_chunks, methods_tail, method, 16)
    methods_chunks = app[0]
    methods_tail = app[1]
    _expect_block_nl()
  end while
  _expect_end_of("interface")
  if _has_error() then return end if
  return InterfaceDef("InterfaceDef", _tok_value(name_tok), _chunked_finish(methods_chunks, methods_tail), start_pos, _filename, bases)
end function

/// Returns parse stmt struct.
/// @internal
function _parse_stmt_struct(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  is_binary = _tok_value(t) == "binary"
  if is_binary then
    _advance()
    t = _peek()
    if _tok_kind_id(t) != TK_KW or (_tok_value(t) != "struct" and _tok_value(t) != "class" and _tok_value(t) != "abstract" and _tok_value(t) != "final") then
      _set_error("'binary' must precede struct or class", _tok_pos(t))
      return
    end if
  end if
  class_modifier = ""
  if _tok_value(t) == "abstract" or _tok_value(t) == "final" then
    class_modifier = _tok_value(_advance())
    t = _peek()
    if _tok_kind_id(t) != TK_KW or _tok_value(t) != "class" then
      _set_error("'" + class_modifier + "' must precede a class", _tok_pos(t))
      return
    end if
  end if
  is_class = _tok_value(t) == "class"
  end_kind = "struct"
  if is_class then end_kind = "class" end if
  _advance()
  nm = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  base = void
  if is_class and _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "extends" then
    _advance()
    base_ref = _parse_type_ref()
    if _has_error() then return end if
    if base_ref[1] then _set_error("A base class cannot be optional", _tok_pos(_peek())) return end if
    base = base_ref[0]
  end if
  interfaces = []
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "implements" then
    _advance()
    while true
      iface = _parse_type_ref()
      if _has_error() then return end if
      if iface[1] then _set_error("An implemented interface cannot be optional", _tok_pos(_peek())) return end if
      interfaces = interfaces + [iface[0]]
      if not _match_kind(TK_COMMA) then break end if
    end while
  end if
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "are" then
    _advance()
  end if
  _expect_block_nl()

  fields_chunks = []
  fields_tail = []
  field_types_chunks = []
  field_types_tail = []
  field_optional_chunks = []
  field_optional_tail = []
  field_defaults_chunks = []
  field_defaults_tail = []
  methods_chunks = []
  methods_tail = []
  override_methods = []
  field_visibility = []
  method_visibility = []
  abstract_methods = []
  final_methods = []
  properties = []
  events = []
  while not _is_end_of(end_kind)
    _skip_stmt_seps()
    if _is_end_of(end_kind) then break end if
    if _tok_kind_id(_peek()) == TK_EOF then
      _set_error("struct ended unexpectedly (missing 'end struct'?)", _tok_pos(_peek()))
      return
    end if

    attributes = _function_attributes()
    if _has_error() then return end if
    visibility = "public"
    if _tok_kind_id(_peek()) == TK_KW and (_tok_value(_peek()) == "private" or _tok_value(_peek()) == "protected" or _tok_value(_peek()) == "public") then
      visibility = _tok_value(_advance())
      if not is_class then _set_error("Visibility modifiers require a class", _tok_pos(_peek())) return end if
    end if

    if _tok_value(_peek()) == "event" and _tok_kind_id(_peek2()) == TK_IDENT then
      event_pos = _tok_pos(_advance())
      if not is_class or is_binary or len(attributes) > 0 or visibility != "public" then
        _set_error("Events require an ordinary class and public declaration", event_pos)
        return
      end if
      event = _tok_value(_expect_kind(TK_IDENT))
      _expect_kind(TK_LPAREN)
      if _has_error() then return end if
      parameters = _parse_parameter_list()
      if _has_error() then return end if
      generated = _event_members(event, parameters, event_pos)
      if _has_error() then return end if
      _expect_block_nl()
      if _has_error() then return end if
      app = _chunked_push(fields_chunks, fields_tail, generated[0], 16)
      fields_chunks = app[0]
      fields_tail = app[1]
      app = _chunked_push(field_types_chunks, field_types_tail, void, 16)
      field_types_chunks = app[0]
      field_types_tail = app[1]
      app = _chunked_push(field_optional_chunks, field_optional_tail, false, 16)
      field_optional_chunks = app[0]
      field_optional_tail = app[1]
      app = _chunked_push(field_defaults_chunks, field_defaults_tail, ArrayLit("ArrayLit", [], false, 0, ""), 16)
      field_defaults_chunks = app[0]
      field_defaults_tail = app[1]
      field_visibility = field_visibility + ["private"]
      for each generated_method in generated[1]
        app = _chunked_push(methods_chunks, methods_tail, generated_method, 16)
        methods_chunks = app[0]
        methods_tail = app[1]
      end for
      method_visibility = method_visibility + [["subscribe_" + event, "public"], ["unsubscribe_" + event, "public"], ["emit_" + event, "private"]]
      events = events + [event]
      continue
    end if
    property_member = _tok_value(_peek()) == "property" and _tok_kind_id(_peek2()) == TK_IDENT
    if property_member then
      if not is_class or is_binary then
        _set_error("Properties require an ordinary class", _tok_pos(_peek()))
        return
      end if
      _advance()
      properties = properties + [_tok_value(_peek())]
    end if

    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "operator" then
      if visibility != "public" then _set_error("Operator methods must be public", _tok_pos(_peek())) return end if
      operator_pos = _tok_pos(_advance())
      operator_inline = false
      if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "inline" then
        _advance()
        operator_inline = true
      end if
      operator_tok = _peek()
      operator_symbol = ""
      if _tok_kind_id(operator_tok) == TK_OP or (_tok_kind_id(operator_tok) == TK_KW and _tok_value(operator_tok) == "not") then
        operator_symbol = _tok_value(_advance())
      else
        _set_error("Expected a supported operator after 'operator'", _tok_pos(operator_tok))
        return
      end if
      _expect_kind(TK_LPAREN)
      if _has_error() then return end if
      operator_params = _parse_parameter_list()
      if _has_error() then return end if
      operator_name_base = operator_method_name(operator_symbol, len(operator_params.names))
      if operator_name_base == "" then
        _set_error("Operator '" + operator_symbol + "' does not support " + len(operator_params.names) + " operand(s)", operator_pos)
        return
      end if
      if operator_params.variadic_index >= 0 then
        _set_error("Operator parameters cannot be variadic or have default values", operator_pos)
        return
      end if
      for operator_i = 0 to len(operator_params.names) - 1
        if typeof(operator_params.types[operator_i]) != "string" or operator_params.optionals[operator_i] then
          _set_error("Every operator operand requires a non-optional type", operator_pos)
          return
        end if
        if typeof(operator_params.defaults[operator_i]) != "void" then
          _set_error("Operator parameters cannot be variadic or have default values", operator_pos)
          return
        end if
      end for
      first_operator_type = operator_params.types[0]
      first_operator_dot = s.lastIndexOf(first_operator_type, ".")
      if first_operator_dot >= 0 then first_operator_type = s.substr(first_operator_type, first_operator_dot + 1, len(first_operator_type) - first_operator_dot - 1) end if
      if first_operator_type != _tok_value(nm) then
        _set_error("The first operator operand must have the owning struct type '" + _tok_value(nm) + "'", operator_pos)
        return
      end if
      if _tok_kind_id(_peek()) != TK_KW or _tok_value(_peek()) != "returns" then
        _set_error("Operator declarations require an explicit return type", _tok_pos(_peek()))
        return
      end if
      _advance()
      operator_return = _parse_type_ref()
      if _has_error() then return end if
      if operator_return[1] then
        _set_error("Operator return types cannot be optional", operator_pos)
        return
      end if
      operator_return_name = s.toLowerAscii(operator_return[0])
      if operator_return_name == "void" then
        _set_error("Operator return types cannot be void", operator_pos)
        return
      end if
      if (operator_symbol == "==" or operator_symbol == "!=" or operator_symbol == "<" or operator_symbol == "<=" or operator_symbol == ">" or operator_symbol == ">=" or operator_symbol == "not") and operator_return_name != "bool" and operator_return_name != "boolean" then
        _set_error("Operator '" + operator_symbol + "' must return bool", operator_pos)
        return
      end if
      same_operator_count = 0
      existing_methods = _chunked_finish(methods_chunks, methods_tail)
      if len(existing_methods) > 0 then
        for existing_i = 0 to len(existing_methods) - 1
          existing_method = existing_methods[existing_i]
          if s.startsWith(existing_method.name, operator_name_base + "__overload_") then
            same_operator_count = same_operator_count + 1
            same_signature = len(existing_method.param_types) == len(operator_params.types)
            if same_signature and len(operator_params.types) > 0 then
              for signature_i = 0 to len(operator_params.types) - 1
                if existing_method.param_types[signature_i] != operator_params.types[signature_i] then same_signature = false break end if
              end for
            end if
            if same_signature then
              _set_error("Duplicate operator '" + operator_symbol + "' signature", operator_pos)
              return
            end if
          end if
        end for
      end if
      operator_name = operator_name_base + "__overload_" + same_operator_count
      _expect_block_nl()
      _func_depth = _func_depth + 1
      operator_body = _parse_block_until_end("operator", operator_pos)
      _func_depth = _func_depth - 1
      if _has_error() then return end if
      _expect_end_of("operator")
      if _has_error() then return end if
      operator_node = _new_function_node(operator_name, operator_params.names, operator_body, true, operator_inline, false, operator_params.types, operator_params.optionals, operator_params.defaults, -1, operator_return[0], false, false, false, operator_pos, _filename)
      operator_node.attributes = attributes
      app_operator = _chunked_push(methods_chunks, methods_tail, operator_node, 16)
      methods_chunks = app_operator[0]
      methods_tail = app_operator[1]
      continue
    end if

    if _tok_kind_id(_peek()) == TK_KW and(_tok_value(_peek()) == "function" or _tok_value(_peek()) == "static" or _tok_value(_peek()) == "override" or _tok_value(_peek()) == "abstract" or _tok_value(_peek()) == "final") then
      mpos = _tok_pos(_peek())
      is_static = false
      is_override = false
      is_abstract_method = false
      is_final_method = false
      while _tok_kind_id(_peek()) == TK_KW and (_tok_value(_peek()) == "override" or _tok_value(_peek()) == "abstract" or _tok_value(_peek()) == "final")
        modifier = _tok_value(_advance())
        if not is_class then _set_error("'" + modifier + "' is only valid in a class", mpos) return end if
        if modifier == "override" then is_override = true end if
        if modifier == "abstract" then is_abstract_method = true end if
        if modifier == "final" then is_final_method = true end if
        _skip_newlines()
      end while
      if is_abstract_method and (is_final_method or is_override) then _set_error("An abstract method cannot be final or override", mpos) return end if
      if _tok_value(_peek()) == "static" then
        if is_override or is_abstract_method then _set_error("A static method cannot be abstract or override an instance method", mpos) return end if
        is_static = true
        _advance()
        _skip_newlines()
        _expect_value(TK_KW, "function")
        if _has_error() then return end if
      else
        _advance()
      end if

      is_inline = false
      is_synchronized = false
      while _tok_kind_id(_peek()) == TK_KW and(_tok_value(_peek()) == "inline" or _tok_value(_peek()) == "synchronized")
        modifier = _tok_value(_advance())
        if modifier == "inline" then
          if is_inline then _set_error("duplicate function modifier 'inline'", _tok_pos(_peek())) return end if
          is_inline = true
        else
          if is_synchronized then _set_error("duplicate function modifier 'synchronized'", _tok_pos(_peek())) return end if
          is_synchronized = true
        end if
      end while

      mn = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      if s.startsWith(_tok_value(mn), "__operator_") then
        _set_error("Method names beginning with '__operator_' are reserved", _tok_pos(mn))
        return
      end if
      _expect_kind(TK_LPAREN)
      if _has_error() then return end if
      parsed = _parse_parameter_list()
      if _has_error() then return end if
      method_return_type = void
      method_return_optional = false
      if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "returns" then
        _advance()
        mrt = _parse_type_ref()
        if _has_error() then return end if
        method_return_type = mrt[0]
        method_return_optional = mrt[1]
      end if
      _expect_block_nl()
      mb = []
      if not is_abstract_method then
        _func_depth = _func_depth + 1
        mb = _parse_block_until_end("function", mpos)
        _func_depth = _func_depth - 1
        if _has_error() then return end if
        _expect_end_of("function")
        if _has_error() then return end if
      end if
      if is_override then override_methods = override_methods + [_tok_value(mn)] end if
      if is_abstract_method then abstract_methods = abstract_methods + [_tok_value(mn)] end if
      if is_final_method then final_methods = final_methods + [_tok_value(mn)] end if
      method_name = _tok_value(mn)
      if is_class and method_name == _tok_value(nm) and typeof(method_return_type) == "void" then
        if is_static or is_inline or is_synchronized or is_override or is_abstract_method or is_final_method or parsed.variadic_index >= 0 then
          _set_error("A constructor only accepts visibility modifiers and fixed parameters", mpos)
          return
        end if
        method_name = _constructor_name(method_name, visibility, len(_chunked_finish(methods_chunks, methods_tail)))
        visibility = "public"
      end if
      method_visibility = method_visibility + [[method_name, visibility]]
      method = _new_function_node(method_name, parsed.names, mb, is_static, is_inline, is_synchronized, parsed.types, parsed.optionals, parsed.defaults, parsed.variadic_index, method_return_type, method_return_optional, false, false, mpos, _filename)
      method.attributes = attributes
      method._method_modifiers = [visibility, is_override, is_abstract_method, is_final_method]
      appm = _chunked_push(methods_chunks, methods_tail, method, 16)
      methods_chunks = appm[0]
      methods_tail = appm[1]
      continue
    end if

    if len(attributes) > 0 then
      _set_error("Attributes require a function declaration", _tok_pos(_peek()))
      return
    end if
    f = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    appf0 = _chunked_push(fields_chunks, fields_tail, _tok_value(f), 16)
    fields_chunks = appf0[0]
    fields_tail = appf0[1]
    field_visibility = field_visibility + [visibility]
    fty = void
    foptional = false
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "as" then
      _advance()
      ftref = _parse_type_ref()
      if _has_error() then return end if
      fty = ftref[0]
      foptional = ftref[1]
    end if
    fdefault = void
    if _tok_kind_id(_peek()) == TK_OP and _tok_value(_peek()) == "=" then
      _advance()
      fdefault = _parse_expr(0)
      if _has_error() then return end if
    end if
    appft0 = _chunked_push(field_types_chunks, field_types_tail, fty, 16)
    field_types_chunks = appft0[0]
    field_types_tail = appft0[1]
    appfo0 = _chunked_push(field_optional_chunks, field_optional_tail, foptional, 16)
    field_optional_chunks = appfo0[0]
    field_optional_tail = appfo0[1]
    appfd0 = _chunked_push(field_defaults_chunks, field_defaults_tail, fdefault, 16)
    field_defaults_chunks = appfd0[0]
    field_defaults_tail = appfd0[1]
    while not property_member and _match_kind(TK_COMMA)
      if _tok_kind_id(_peek()) == TK_NL then
        nxt = _peek_non_nl()
        if _tok_kind_id(nxt) != TK_IDENT then break end if
        _skip_newlines()
      end if
      if _tok_kind_id(_peek()) != TK_IDENT then break end if
      fi = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      appf = _chunked_push(fields_chunks, fields_tail, _tok_value(fi), 16)
      fields_chunks = appf[0]
      fields_tail = appf[1]
      field_visibility = field_visibility + [visibility]
      fty = void
      foptional = false
      if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "as" then
        _advance()
        ftref = _parse_type_ref()
        if _has_error() then return end if
        fty = ftref[0]
        foptional = ftref[1]
      end if
      fdefault = void
      if _tok_kind_id(_peek()) == TK_OP and _tok_value(_peek()) == "=" then
        _advance()
        fdefault = _parse_expr(0)
        if _has_error() then return end if
      end if
      appft = _chunked_push(field_types_chunks, field_types_tail, fty, 16)
      field_types_chunks = appft[0]
      field_types_tail = appft[1]
      appfo = _chunked_push(field_optional_chunks, field_optional_tail, foptional, 16)
      field_optional_chunks = appfo[0]
      field_optional_tail = appfo[1]
      appfd = _chunked_push(field_defaults_chunks, field_defaults_tail, fdefault, 16)
      field_defaults_chunks = appfd[0]
      field_defaults_tail = appfd[1]
    end while
    _expect_block_nl()
  end while

  _expect_end_of(end_kind)
  if _has_error() then return end if
  return StructDef(
    "StructDef",
    _tok_value(nm),
    _chunked_finish(fields_chunks, fields_tail),
    _chunked_finish(methods_chunks, methods_tail),
    _chunked_finish(field_types_chunks, field_types_tail),
    _chunked_finish(field_optional_chunks, field_optional_tail),
    _chunked_finish(field_defaults_chunks, field_defaults_tail),
    interfaces,
    [],
    start_pos,
    _filename,
    base,
    is_class,
    override_methods,
    [],
    class_modifier == "abstract",
    class_modifier == "final",
    field_visibility,
    method_visibility,
    abstract_methods,
    final_methods,
    [],
    [],
    "",
    -1,
    -1,
    is_binary,
    properties,
    events
  )
end function

/// Returns parse stmt enum.
/// @internal
function _parse_stmt_enum(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  nm = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "are" then
    _advance()
  end if
  _expect_block_nl()

  variants_chunks = []
  variants_tail = []
  values_chunks = []
  values_tail = []
  while not _is_end_of("enum")
    _skip_stmt_seps()
    if _is_end_of("enum") then break end if
    if _tok_kind_id(_peek()) == TK_EOF then
      _set_error("enum ended unexpectedly (missing 'end enum'?)", _tok_pos(_peek()))
      return
    end if
    vn = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    vv = void
    if _match_value(TK_OP, "=") then
      vv = _parse_expr(0)
      if _has_error() then return end if
    end if
    appv0 = _chunked_push(variants_chunks, variants_tail, _tok_value(vn), 32)
    variants_chunks = appv0[0]
    variants_tail = appv0[1]
    appval0 = _chunked_push(values_chunks, values_tail, vv, 32)
    values_chunks = appval0[0]
    values_tail = appval0[1]

    while _match_kind(TK_COMMA)
      if _tok_kind_id(_peek()) == TK_NL then
        nxt = _peek_non_nl()
        if _tok_kind_id(nxt) != TK_IDENT then break end if
        _skip_newlines()
      end if
      if _tok_kind_id(_peek()) != TK_IDENT then break end if
      vn2 = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      vv2 = void
      if _match_value(TK_OP, "=") then
        vv2 = _parse_expr(0)
        if _has_error() then return end if
      end if
      appv = _chunked_push(variants_chunks, variants_tail, _tok_value(vn2), 32)
      variants_chunks = appv[0]
      variants_tail = appv[1]
      appval = _chunked_push(values_chunks, values_tail, vv2, 32)
      values_chunks = appval[0]
      values_tail = appval[1]
    end while
    _expect_block_nl()
  end while

  _expect_end_of("enum")
  if _has_error() then return end if
  return EnumDef(
    "EnumDef",
    _tok_value(nm),
    _chunked_finish(variants_chunks, variants_tail),
    _chunked_finish(values_chunks, values_tail),
    start_pos,
    _filename
  )
end function

/// Returns parse stmt function.
/// @internal
function _parse_stmt_function(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  prefix = _tok_value(t)
  is_async = prefix == "async"
  is_lazy_iterator = prefix == "lazy"
  is_iterator = false
  if is_lazy_iterator then is_iterator = 2 else is_iterator = prefix == "iterator" end if
  _advance()
  if is_lazy_iterator then
    _expect_value(TK_KW, "iterator")
    if _has_error() then return end if
    _expect_value(TK_KW, "function")
    if _has_error() then return end if
  else if is_async or is_iterator then
    _expect_value(TK_KW, "function")
    if _has_error() then return end if
  end if
  is_inline = false
  is_synchronized = false
  while _tok_kind_id(_peek()) == TK_KW and(_tok_value(_peek()) == "inline" or _tok_value(_peek()) == "synchronized")
    modifier = _tok_value(_advance())
    if modifier == "inline" then
      if is_inline then _set_error("duplicate function modifier 'inline'", _tok_pos(_peek())) return end if
      is_inline = true
    else
      if is_synchronized then _set_error("duplicate function modifier 'synchronized'", _tok_pos(_peek())) return end if
      is_synchronized = true
    end if
  end while
  nm = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  parsed = _parse_parameter_list()
  if _has_error() then return end if
  return_type = void
  return_optional = false
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "returns" then
    _advance()
    rt = _parse_type_ref()
    if _has_error() then return end if
    return_type = rt[0]
    return_optional = rt[1]
  end if
  _expect_block_nl()
  _func_depth = _func_depth + 1
  body = _parse_block_until_end("function", start_pos)
  _func_depth = _func_depth - 1
  if _has_error() then return end if
  _expect_end_of("function")
  if _has_error() then return end if
  return _new_function_node(_tok_value(nm), parsed.names, body, false, is_inline, is_synchronized, parsed.types, parsed.optionals, parsed.defaults, parsed.variadic_index, return_type, return_optional, is_async, is_iterator, start_pos, _filename)
end function

/// Returns parse stmt loop.
/// @internal
function _parse_stmt_loop(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  /// Current i used by this routine.
  /// @internal
  global _i
  _advance()
  _expect_block_nl()
  body_chunks = []
  body_tail = []
  _skip_stmt_seps()
  while true
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "while" then
      save_i = _i
      _advance()
      cond = _parse_expr(0)
      if _has_error() then return end if
      _skip_stmt_seps()
      if _is_end_of("loop") then
        _expect_end_of("loop")
        if _has_error() then return end if
        return DoWhile("DoWhile", _chunked_finish(body_chunks, body_tail), cond, start_pos, _filename)
      end if
      _i = save_i
    end if

    if _is_end_of("loop") then
      _expect_end_of("loop")
      if _has_error() then return end if
      _expect_value(TK_KW, "while")
      if _has_error() then return end if
      cond = _parse_expr(0)
      if _has_error() then return end if
      return DoWhile("DoWhile", _chunked_finish(body_chunks, body_tail), cond, start_pos, _filename)
    end if

    if _tok_kind_id(_peek()) == TK_EOF then
      _set_error("loop ended unexpectedly (missing 'end loop'?)", _tok_pos(_peek()))
      return
    end if

    st = _parse_stmt()
    if _has_error() then return end if
    appb = _chunked_push(body_chunks, body_tail, st, 64)
    body_chunks = appb[0]
    body_tail = appb[1]
    _skip_stmt_seps()
  end while
end function

/// Returns parse stmt switch.
/// @internal
function _parse_stmt_switch(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  block_kind = _tok_value(t)
  _advance()
  ex = _parse_expr(0)
  if _has_error() then return end if
  _expect_block_nl()
  cases_chunks = []
  cases_tail = []
  default_body =[]

  while true
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "case" then
      case_pos = _tok_pos(_peek())
      _advance()

      if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "default" then
        _advance()
        _expect_block_nl()
        default_body = _parse_block_until_end("case", case_pos)
        if _has_error() then return end if
        _expect_end_of("case")
        if _has_error() then return end if
        _skip_stmt_seps()
        continue
      end if

      first = _parse_expr(0)
      if _has_error() then return end if

      if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "to" then
        _advance()
        end_expr = _parse_expr(0)
        if _has_error() then return end if
        _expect_block_nl()
        body = _parse_block_until_end("case", case_pos)
        if _has_error() then return end if
        _expect_end_of("case")
        if _has_error() then return end if
        appcr = _chunked_push(cases_chunks, cases_tail, SwitchCase("SwitchCase", "range", [], first, end_expr, body, case_pos, _filename), 32)
        cases_chunks = appcr[0]
        cases_tail = appcr[1]
        _skip_stmt_seps()
        continue
      end if

      vals_chunks = []
      vals_tail = []
      appv0 = _chunked_push(vals_chunks, vals_tail, first, 16)
      vals_chunks = appv0[0]
      vals_tail = appv0[1]
      while _match_kind(TK_COMMA)
        if _tok_kind_id(_peek()) == TK_NL then
          nxt = _peek_non_nl()
          if not _is_case_value_continuation_start(nxt) then
            break
          end if
          _skip_newlines()
        end if
        v = _parse_expr(0)
        if _has_error() then return end if
        appv = _chunked_push(vals_chunks, vals_tail, v, 16)
        vals_chunks = appv[0]
        vals_tail = appv[1]
      end while

      _expect_block_nl()
      body = _parse_block_until_end("case", case_pos)
      if _has_error() then return end if
      _expect_end_of("case")
      if _has_error() then return end if
      appcv = _chunked_push(
        cases_chunks,
        cases_tail,
        SwitchCase("SwitchCase", "values", _chunked_finish(vals_chunks, vals_tail), 0, 0, body, case_pos, _filename),
        32
      )
      cases_chunks = appcv[0]
      cases_tail = appcv[1]
      _skip_stmt_seps()
      continue
    end if

    break
  end while

  _expect_end_of(block_kind)
  if _has_error() then return end if
  return Switch("Switch", ex, _chunked_finish(cases_chunks, cases_tail), default_body, start_pos, _filename)
end function

/// Returns parse stmt if.
/// @internal
function _parse_stmt_if(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  cond = _parse_expr(0)
  if _has_error() then return end if
  _expect_value(TK_KW, "then")
  if _has_error() then return end if
  then_body = _parse_block_until(["else"], "if", start_pos)
  if _has_error() then return end if

  elifs_chunks = []
  elifs_tail = []
  else_body =[]
  while _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "else"
    _advance()
    if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "if" then
      _advance()
      ec = _parse_expr(0)
      if _has_error() then return end if
      _expect_value(TK_KW, "then")
      if _has_error() then return end if
      eb = _parse_block_until(["else"], "if", start_pos)
      if _has_error() then return end if
      appe = _chunked_push(elifs_chunks, elifs_tail, [ec, eb], 16)
      elifs_chunks = appe[0]
      elifs_tail = appe[1]
      continue
    end if
    else_body = _parse_block_until([], "if", start_pos)
    if _has_error() then return end if
    break
  end while

  _expect_end_of("if")
  if _has_error() then return end if
  return If("If", cond, then_body, _chunked_finish(elifs_chunks, elifs_tail), else_body, start_pos, _filename)
end function

/// Returns parse stmt while.
/// @internal
function _parse_stmt_while(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  cond = _parse_expr(0)
  if _has_error() then return end if
  _expect_block_nl()
  body = _parse_block_until_end("while", start_pos)
  if _has_error() then return end if
  _expect_end_of("while")
  if _has_error() then return end if
  return While("While", cond, body, start_pos, _filename)
end function

/// Returns parse stmt for.
/// @internal
function _parse_stmt_for(start_pos, t)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i
  _advance()
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "each" then
    _advance()
    vn = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    _expect_value(TK_KW, "in")
    if _has_error() then return end if
    it = _parse_expr(0)
    if _has_error() then return end if
    _expect_block_nl()
    body = _parse_block_until_end("for", start_pos)
    if _has_error() then return end if
    _expect_end_of("for")
    if _has_error() then return end if
    return ForEach("ForEach", _tok_value(vn), it, body, start_pos, _filename)
  end if
  vn = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_value(TK_OP, "=")
  if _has_error() then return end if
  st = _parse_expr(0)
  if _has_error() then return end if
  _expect_value(TK_KW, "to")
  if _has_error() then return end if
  en = _parse_expr(0)
  if _has_error() then return end if
  _expect_block_nl()
  body = _parse_block_until_end("for", start_pos)
  if _has_error() then return end if
  _expect_end_of("for")
  if _has_error() then return end if
  return For("For", _tok_value(vn), st, en, body, start_pos, _filename)
end function

/// Returns parse stmt ident.
/// @internal
function _parse_stmt_ident(start_pos, first_tok)
  /// Current func depth used by this routine.
  /// @internal
  global _func_depth, _ns_depth, _seen_package, _seen_nonpackage_toplevel_stmt, _i, _typed_binding_declarations_seen
  fixed_binding = _tok_value(first_tok) == "var" and _tok_kind_id(_peek2()) == TK_IDENT
  if fixed_binding then _advance() end if
  expr = _parse_postfix()
  if _has_error() then return end if
  declared_type = void
  declared_optional = false
  if t.ast_kind(expr) == "Var" and _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "as" then
    _advance()
    tref = _parse_type_ref()
    if _has_error() then return end if
    declared_type = tref[0]
    declared_optional = tref[1]
  end if
  assignment_symbol = ""
  compound_base = ""
  if _tok_kind_id(_peek()) == TK_OP then
    assignment_symbol = _tok_value(_peek())
    compound_base = _compound_assignment_base(assignment_symbol)
    if assignment_symbol == "=" or compound_base != "" then _advance() else assignment_symbol = "" end if
  end if
  if fixed_binding and (typeof(declared_type) != "string" or assignment_symbol != "=") then
    _set_error("A typed binding requires 'var name as Type = expression'", start_pos)
    return
  end if
  if fixed_binding then _typed_binding_declarations_seen = true end if
  if assignment_symbol != "" then
    rhs = _parse_expr(0)
    if _has_error() then return end if
    if assignment_symbol != "=" then
      if typeof(declared_type) == "string" then
        _set_error("A compound assignment cannot redeclare a variable type", start_pos)
        return
      end if
      if t.ast_kind(expr) != "Var" then
        _set_error("Compound assignment currently requires a variable target", start_pos)
        return
      end if
      rhs = Bin("Bin", expr, compound_base, rhs, start_pos, _filename)
    end if
    if t.ast_kind(expr) == "Var" then
      if typeof(declared_type) == "string" then
        marker = 0
        if fixed_binding then marker = 1 end if
        rhs = TypeGuard("TypeGuard", rhs, declared_type, declared_optional, start_pos, _filename, marker)
      end if
      return Assign("Assign", t.ast_name(expr), rhs, declared_type, declared_optional, start_pos, _filename)
    end if
    if t.ast_kind(expr) == "Member" then
      return SetMember("SetMember", expr.target, expr.name, rhs, start_pos, _filename)
    end if
    if t.ast_kind(expr) == "Index" then
      return SetIndex("SetIndex", expr.target, expr.index, rhs, start_pos, _filename)
    end if
    _set_error("Invalid assignment target (lvalue)", start_pos)
    return
  end if
  if typeof(declared_type) == "string" then
    _set_error("A typed variable declaration requires '='", start_pos)
    return
  end if
  if t.ast_kind(expr) == "Call" then
    return ExprStmt("ExprStmt", expr, start_pos, _filename)
  end if
  _set_error("Only assignments or function calls are allowed as a statement", start_pos)
  return
end function


/// Returns parse stmt recover.
/// @internal
function _parse_stmt_recover(stop_keywords, end_type)
  /// Current i used by this routine.
  /// @internal
  global _i
  start_i = _i
  st = _parse_stmt()
  if _has_error() then
    _record_error(_last_error)
    _clear_error()
    _sync_stmt(stop_keywords, end_type)
    if _i == start_i and _tok_kind_id(_peek()) != TK_EOF then
      _advance()
      _skip_stmt_seps()
    end if
    return 0
  end if
  return st
end function

/// Parse or represent replace dots with slash in the MiniLang front end.
/// @internal
function _replaceDotsWithSlash(name)
  if len(name) <= 0 then return "" end if
  slash_name = ""
  for i = 0 to len(name) - 1
    if name[i] == "." then
      slash_name = slash_name + "/"
    else
      slash_name = slash_name + name[i]
    end if
  end for
  return slash_name
end function

/// Returns parse expression.
///
/// Returns one expression AST node, or a ParseError for invalid or trailing tokens.
/// @param source Source value to process.
/// @param filename Value supplied for `filename`.
/// @param modern Select Modern spelling when true; otherwise use Classic grammar.
function parse_expression(source, filename, modern = false)
  global _modern_mode
  toks = _tokenize_surface(source, modern)
  if typeof(toks) == "struct" and typeof(try(toks.message)) == "string" then
    toks.filename = filename
    return toks
  end if
  _reset(toks, source, filename, false, 50)
  _modern_mode = modern
  _skip_newlines()
  e = _parse_expr(0)
  if _has_error() then return _last_error end if
  _skip_newlines()
  if _tok_kind_id(_peek()) != TK_EOF then
    return ParseError("Trailing tokens after expression", _tok_pos(_peek()), filename)
  end if
  return e
end function

/// Parse or represent compile is error in the MiniLang front end.
/// @internal
function _compile_is_error(value)
  return typeof(value) == "struct" and typeof(try(value.message)) == "string" and typeof(try(value.pos)) == "int"
end function

/// Parse or represent compile valid name in the MiniLang front end.
/// @internal
function _compile_valid_name(name)
  if typeof(name) != "string" or len(name) <= 0 or _isIdentStart(name[0]) == false then return false end if
  if len(name) > 1 then
    for i = 1 to len(name) - 1
      if _isIdentPart(name[i]) == false then return false end if
    end for
  end if
  return true
end function

/// Parse or represent compile value type in the MiniLang front end.
/// @internal
function _compile_value_type(value)
  ty = typeof(value)
  if ty == "bool" or ty == "int" or ty == "string" then return ty end if
  return ""
end function

/// Parse or represent compile is predefined in the MiniLang front end.
/// @internal
function _compile_is_predefined(name)
  return name == "TARGET_OS" or name == "TARGET_ARCH" or name == "TARGET_ABI" or name == "TARGET_FORMAT" or name == "POINTER_SIZE" or name == "MINILANG_VERSION"
end function

/// Parse or represent compile env find in the MiniLang front end.
/// @internal
function _compile_env_find(env, name)
  if typeof(env) != "array" or len(env) <= 0 then return -1 end if
  for i = 0 to len(env) - 1
    if typeof(env[i]) == "struct" and try(env[i].name) == name then return i end if
  end for
  return -1
end function

/// Parse or represent compile env has in the MiniLang front end.
/// @internal
function _compile_env_has(env, name)
  return _compile_env_find(env, name) >= 0
end function

/// Parse or represent compile env get in the MiniLang front end.
/// @internal
function _compile_env_get(env, name)
  idx = _compile_env_find(env, name)
  if idx < 0 then return void end if
  return env[idx].value
end function

/// Parse or represent compile env set in the MiniLang front end.
/// @internal
function _compile_env_set(env, name, value)
  idx = _compile_env_find(env, name)
  if idx >= 0 then
    item = env[idx]
    item.value = value
    env[idx] = item
    return env
  end if
  return env + [CompileValue(name, value)]
end function

/// Parse or represent compile predefined values in the MiniLang front end.
/// @internal
function _compile_predefined_values()
  return [
    CompileValue("TARGET_OS", _compile_target_os),
    CompileValue("TARGET_ARCH", _compile_target_arch),
    CompileValue("TARGET_ABI", _compile_target_abi),
    CompileValue("TARGET_FORMAT", _compile_target_format),
    CompileValue("POINTER_SIZE", 8),
    CompileValue("MINILANG_VERSION", "1.3.49")
  ]
end function

/// Select immutable values for subsequent source parses.
/// @param target Value supplied for `target`.
function set_compile_target(target)
  global _compile_target_arch
  _compile_target_arch = "x64"
  /// Current compile target os used by this routine.
  /// @internal
  global _compile_target_os
  /// Current compile target abi used by this routine.
  /// @internal
  global _compile_target_abi
  /// Current compile target format used by this routine.
  /// @internal
  global _compile_target_format
  normalized = s.toLowerAscii(s.trim("" + target))
  if normalized == "windows-x64" or normalized == "windows" or normalized == "win64" then
    _compile_target_os = "windows"
    _compile_target_abi = "win64"
    _compile_target_format = "pe"
    return true
  end if
  if normalized == "linux-x64" or normalized == "linux" or normalized == "linux64" or normalized == "minux-x64" then
    _compile_target_os = "linux"
    if normalized == "minux-x64" then _compile_target_os = "minux" end if
    _compile_target_abi = "sysv"
    _compile_target_format = "elf"
    return true
  end if
  if normalized == "macos-arm64" then
    _compile_target_os = "macos"
    _compile_target_arch = "arm64"
    _compile_target_abi = "darwin"
    _compile_target_format = "macho"
    return true
  end if
  return ParseError("unsupported target: " + normalized, 0, "<command-line>")
end function

/// Parse or represent compile node pos in the MiniLang front end.
/// @internal
function _compile_node_pos(expr, base_pos)
  p = t.ast_pos(expr)
  if typeof(p) != "int" then p = 0 end if
  return base_pos + p
end function

/// Parse or represent compile string compare in the MiniLang front end.
/// @internal
function _compile_string_compare(left, right)
  left_bytes = bytes(left)
  right_bytes = bytes(right)
  count = len(left_bytes)
  if len(right_bytes) < count then count = len(right_bytes) end if
  if count > 0 then
    for i = 0 to count - 1
      if left_bytes[i] < right_bytes[i] then return -1 end if
      if left_bytes[i] > right_bytes[i] then return 1 end if
    end for
  end if
  if len(left_bytes) < len(right_bytes) then return -1 end if
  if len(left_bytes) > len(right_bytes) then return 1 end if
  return 0
end function

/// Parse or represent compile eval node in the MiniLang front end.
/// @internal
function _compile_eval_node(expr, env, filename, base_pos)
  if t.ast_is_node(expr) == false then return ParseError("unsupported compile-time expression", base_pos, filename) end if
  kind = t.ast_kind(expr)
  pos = _compile_node_pos(expr, base_pos)
  if kind == "Bool" then return t.ast_value(expr) end if
  if kind == "Num" then
    if typeof(t.ast_value(expr)) == "int" then return t.ast_value(expr) end if
    return ParseError("compile-time values do not support floats", pos, filename)
  end if
  if kind == "Str" then return t.ast_value(expr) end if
  if kind == "Var" then
    expr_name = t.ast_name(expr)
    if _compile_env_has(env, expr_name) == false then
      return ParseError("unknown compile-time value: " + expr_name, pos, filename)
    end if
    return _compile_env_get(env, expr_name)
  end if
  if kind == "Call" and t.ast_kind(expr.callee) == "Var" and t.ast_name(expr.callee) == "defined" then
    if typeof(expr.args) != "array" or len(expr.args) != 1 or t.ast_is_node(expr.args[0]) == false then
      return ParseError("defined(...) expects one name or string", pos, filename)
    end if
    arg = expr.args[0]
    arg_kind = t.ast_kind(arg)
    if arg_kind == "Var" then return _compile_env_has(env, t.ast_name(arg)) end if
    if arg_kind == "Str" then return _compile_env_has(env, t.ast_value(arg)) end if
    return ParseError("defined(...) expects one name or string", pos, filename)
  end if
  if kind == "Unary" then
    value = _compile_eval_node(t.ast_right(expr), env, filename, base_pos)
    if _compile_is_error(value) then return value end if
    if t.ast_op(expr) == "not" and typeof(value) == "bool" then return value == false end if
    if t.ast_op(expr) == "-" and typeof(value) == "int" then return 0 - value end if
    if t.ast_op(expr) == "~" and typeof(value) == "int" then return ~value end if
    return ParseError("invalid compile-time unary operation: " + t.ast_op(expr), pos, filename)
  end if
  if kind == "Bin" then
    left = _compile_eval_node(t.ast_left(expr), env, filename, base_pos)
    if _compile_is_error(left) then return left end if
    if t.ast_op(expr) == "and" then
      if typeof(left) != "bool" then return ParseError("compile-time 'and' expects booleans", pos, filename) end if
      if left == false then return false end if
      right_and = _compile_eval_node(t.ast_right(expr), env, filename, base_pos)
      if _compile_is_error(right_and) then return right_and end if
      if typeof(right_and) != "bool" then return ParseError("compile-time 'and' expects booleans", pos, filename) end if
      return right_and
    end if
    if t.ast_op(expr) == "or" then
      if typeof(left) != "bool" then return ParseError("compile-time 'or' expects booleans", pos, filename) end if
      if left then return true end if
      right_or = _compile_eval_node(t.ast_right(expr), env, filename, base_pos)
      if _compile_is_error(right_or) then return right_or end if
      if typeof(right_or) != "bool" then return ParseError("compile-time 'or' expects booleans", pos, filename) end if
      return right_or
    end if

    right = _compile_eval_node(t.ast_right(expr), env, filename, base_pos)
    if _compile_is_error(right) then return right end if
    if t.ast_op(expr) == "==" or t.ast_op(expr) == "!=" then
      equal = typeof(left) == typeof(right) and left == right
      if t.ast_op(expr) == "==" then return equal end if
      return equal == false
    end if
    if t.ast_op(expr) == "<" or t.ast_op(expr) == "<=" or t.ast_op(expr) == ">" or t.ast_op(expr) == ">=" then
      if typeof(left) != typeof(right) or (typeof(left) != "int" and typeof(left) != "string") then
        return ParseError("compile-time '" + t.ast_op(expr) + "' expects matching int or string operands", pos, filename)
      end if
      if typeof(left) == "string" then
        ordering = _compile_string_compare(left, right)
        if t.ast_op(expr) == "<" then return ordering < 0 end if
        if t.ast_op(expr) == "<=" then return ordering <= 0 end if
        if t.ast_op(expr) == ">" then return ordering > 0 end if
        return ordering >= 0
      end if
      if t.ast_op(expr) == "<" then return left < right end if
      if t.ast_op(expr) == "<=" then return left <= right end if
      if t.ast_op(expr) == ">" then return left > right end if
      return left >= right
    end if
    if t.ast_op(expr) == "+" and typeof(left) == "string" and typeof(right) == "string" then return left + right end if
    if typeof(left) != "int" or typeof(right) != "int" then
      return ParseError("compile-time '" + t.ast_op(expr) + "' expects integer operands", pos, filename)
    end if
    if t.ast_op(expr) == "+" then return left + right end if
    if t.ast_op(expr) == "-" then return left - right end if
    if t.ast_op(expr) == "*" then return left * right end if
    if t.ast_op(expr) == "%" then
      if right == 0 then return ParseError("compile-time modulo by zero", pos, filename) end if
      return left % right
    end if
    if t.ast_op(expr) == "&" then return left & right end if
    if t.ast_op(expr) == "|" then return left | right end if
    if t.ast_op(expr) == "^" then return left ^ right end if
    if t.ast_op(expr) == "<<" or t.ast_op(expr) == ">>" then
      if right < 0 then return ParseError("negative compile-time shift count", pos, filename) end if
      if t.ast_op(expr) == "<<" then return left << (right & 63) end if
      return left >> (right & 63)
    end if
    return ParseError("unsupported compile-time operation: " + t.ast_op(expr), pos, filename)
  end if
  return ParseError("unsupported compile-time expression", pos, filename)
end function

/// Parse or represent compile eval in the MiniLang front end.
/// @internal
function _compile_eval(text, env, filename, base_pos, modern = false)
  expr = parse_expression(text, filename, modern)
  if _compile_is_error(expr) then
    expr.pos = base_pos + expr.pos
    return expr
  end if
  return _compile_eval_node(expr, env, filename, base_pos)
end function

/// Parse or represent compile numeric text in the MiniLang front end.
/// @internal
function _compile_numeric_text(raw)
  if typeof(raw) != "string" or len(raw) <= 0 then return false end if
  i = 0
  if raw[0] == "-" then
    if len(raw) <= 1 then return false end if
    i = 1
  end if
  return _isDigit(raw[i])
end function

/// Parse or represent compile parse cli value in the MiniLang front end.
/// @internal
function _compile_parse_cli_value(raw)
  raw = s.trim(raw)
  if raw == "true" then return true end if
  if raw == "false" then return false end if
  if raw == "" then return ParseError("compile definition value must not be empty", 0, "<command-line>") end if
  quoted = len(raw) >= 2 and raw[0] == "\"" and raw[len(raw) - 1] == "\""
  if quoted or _compile_numeric_text(raw) then
    value = _compile_eval(raw, [], "<command-line>", 0)
    if _compile_is_error(value) then return value end if
    if quoted and typeof(value) != "string" then return ParseError("quoted compile definition must be a string", 0, "<command-line>") end if
    if quoted == false and typeof(value) != "int" then return ParseError("invalid numeric compile definition", 0, "<command-line>") end if
    return value
  end if
  return raw
end function

/// Install command-line/project values. Later -D occurrences override earlier ones.
/// @param specs Value supplied for `specs`.
function set_compile_defines(specs)
  /// Current compile external values used by this routine.
  /// @internal
  global _compile_external_values
  values = []
  if typeof(specs) != "array" then specs = [] end if
  if len(specs) > 0 then
    for i = 0 to len(specs) - 1
      raw = specs[i]
      if typeof(raw) != "string" then return ParseError("compile definition must be a string", 0, "<command-line>") end if
      name = ""
      value = true
      eq = s.indexOf(raw, "=", 0)
      if typeof(eq) == "int" and eq >= 0 then
        name = s.trim(_substr(raw, 0, eq))
        value = _compile_parse_cli_value(_substr(raw, eq + 1, len(raw) - eq - 1))
        if _compile_is_error(value) then return value end if
      else
        name = s.trim(raw)
        value = true
      end if
      if _compile_valid_name(name) == false then return ParseError("invalid compile definition name: " + name, 0, "<command-line>") end if
      if _compile_is_predefined(name) then return ParseError("predefined compile value " + name + " cannot be overridden", 0, "<command-line>") end if
      values = _compile_env_set(values, name, value)
    end for
  end if
  _compile_external_values = values
  return true
end function

/// Parse or represent compile external has in the MiniLang front end.
/// @internal
function _compile_external_has(name)
  return _compile_env_has(_compile_external_values, name)
end function

/// Parse or represent compile ltrim index in the MiniLang front end.
/// @internal
function _compile_ltrim_index(line)
  i = 0
  if s.startsWith(line, "\uFEFF") then i = len("\uFEFF") end if
  while i < len(line) and (line[i] == " " or line[i] == "\t")
    i = i + 1
  end while
  return i
end function

/// Parse or represent compile split command in the MiniLang front end.
/// @internal
function _compile_split_command(body)
  body = s.trim(body)
  i = 0
  while i < len(body) and body[i] != " " and body[i] != "\t"
    i = i + 1
  end while
  command = s.toLowerAscii(_substr(body, 0, i))
  return [command, s.trim(_substr(body, i, len(body) - i))]
end function

/// Parse or represent compile block comment state in the MiniLang front end.
/// @internal
function _compile_lexical_state(line, previous)
  i = 0
  in_block = previous[0]
  in_string = previous[1]
  escaped = false
  while i < len(line)
    if in_block then
      close_pos = s.indexOf(line, "*/", i)
      if typeof(close_pos) != "int" or close_pos < 0 then return [true, in_string] end if
      in_block = false
      i = close_pos + 2
      continue
    end if
    ch = line[i]
    if in_string then
      if escaped then
        escaped = false
      else if ch == "\\" then
        escaped = true
      else if ch == "\"" then
        in_string = false
      end if
      i = i + 1
      continue
    end if
    if ch == "\"" then
      in_string = true
      i = i + 1
      continue
    end if
    if ch == "/" and i + 1 < len(line) and line[i + 1] == "/" then return [false, false] end if
    if ch == "/" and i + 1 < len(line) and line[i + 1] == "*" then
      in_block = true
      i = i + 2
      continue
    end if
    i = i + 1
  end while
  return [in_block, in_string]
end function

/// Parse or represent compile frames active in the MiniLang front end.
/// @internal
function _compile_frames_active(frames)
  if typeof(frames) != "array" or len(frames) <= 0 then return true end if
  return frames[len(frames) - 1].active
end function

/// Parse or represent compile frames pop in the MiniLang front end.
/// @internal
function _compile_frames_pop(frames)
  if typeof(frames) != "array" or len(frames) <= 1 then return [] end if
  kept = []
  for i = 0 to len(frames) - 2
    kept = kept + [frames[i]]
  end for
  return kept
end function

/// Parse or represent compile argument pos in the MiniLang front end.
/// @internal
function _compile_argument_pos(line, argument, line_start, hash_col)
  if argument == "" then return line_start + hash_col end if
  p = s.indexOf(line, argument, 0)
  if typeof(p) != "int" or p < 0 then p = hash_col + 1 end if
  return line_start + p
end function

/// Parse or represent compile option parts in the MiniLang front end.
/// @internal
function _compile_option_parts(argument, filename, argument_pos, modern = false)
  if modern then return _modern_option_parts(argument, filename, argument_pos) end if
  eq = s.indexOf(argument, "=", 0)
  if typeof(eq) != "int" or eq <= 0 or eq + 1 >= len(argument) then
    return ParseError("#option expects NAME: bool|int|string = expression", argument_pos, filename)
  end if
  left = s.trim(_substr(argument, 0, eq))
  value_text = s.trim(_substr(argument, eq + 1, len(argument) - eq - 1))
  colon = s.indexOf(left, ":", 0)
  if typeof(colon) != "int" or colon <= 0 or colon + 1 >= len(left) then
    return ParseError("#option expects NAME: bool|int|string = expression", argument_pos, filename)
  end if
  name = s.trim(_substr(left, 0, colon))
  declared_type = s.trim(_substr(left, colon + 1, len(left) - colon - 1))
  if _compile_valid_name(name) == false or (declared_type != "bool" and declared_type != "int" and declared_type != "string") or value_text == "" then
    return ParseError("#option expects NAME: bool|int|string = expression", argument_pos, filename)
  end if
  return [name, declared_type, value_text]
end function

/// Parse or represent compile maybe has directive in the MiniLang front end.
/// @internal
function _compile_maybe_has_directive(code)
  search_from = 0
  while search_from < len(code)
    pos = s.indexOf(code, "#", search_from)
    if typeof(pos) != "int" or pos < 0 then return false end if
    before = pos - 1
    while before >= 0 and (code[before] == " " or code[before] == "\t")
      before = before - 1
    end while
    if before < 0 or code[before] == "\n" then return true end if
    if before == len("\uFEFF") - 1 and s.startsWith(code, "\uFEFF") then return true end if
    search_from = pos + 1
  end while
  return false
end function

/// Evaluate line-oriented directives and retain every original byte offset.
///
/// Returns source with directives and inactive lines blanked to preserve offsets, or a ParseError.
/// @param code Source code to process.
/// @param filename Value supplied for `filename`.
/// @param modern Select Modern directive expression and option syntax when true.
function preprocess_compile_directives(code, filename, modern = false)
  if typeof(code) != "string" then return "" end if
  if _compile_maybe_has_directive(code) == false then return code end if
  env = _compile_predefined_values()
  if len(_compile_external_values) > 0 then
    for ei = 0 to len(_compile_external_values) - 1
      env = _compile_env_set(env, _compile_external_values[ei].name, _compile_external_values[ei].value)
    end for
  end if
  option_names = []
  frames = []
  chunks = []
  tail = []
  line_start = 0
  lexical_state = [false, false]
  lines = s.split(code, "\n")
  for li = 0 to len(lines) - 1
    line = lines[li]
    ending = ""
    if li + 1 < len(lines) then ending = "\n" end if
    active = _compile_frames_active(frames)
    hash_col = _compile_ltrim_index(line)
    stripped = _substr(line, hash_col, len(line) - hash_col)
    is_directive = len(stripped) > 0 and stripped[0] == "#" and (active == false or (lexical_state[0] == false and lexical_state[1] == false))
    blank = _repeat(" ", len(line)) + ending

    if is_directive == false then
      if active then
        app_line = t.arr_chunked_push(chunks, tail, line + ending, 256)
        chunks = app_line[0]
        tail = app_line[1]
        lexical_state = _compile_lexical_state(line, lexical_state)
      else
        app_blank = t.arr_chunked_push(chunks, tail, blank, 256)
        chunks = app_blank[0]
        tail = app_blank[1]
      end if
      line_start = line_start + len(line) + len(ending)
      continue
    end if

    app_directive = t.arr_chunked_push(chunks, tail, blank, 256)
    chunks = app_directive[0]
    tail = app_directive[1]
    split = _compile_split_command(_substr(stripped, 1, len(stripped) - 1))
    command = split[0]
    argument = split[1]
    directive_pos = line_start + hash_col
    argument_pos = _compile_argument_pos(line, argument, line_start, hash_col)

    if command == "if" then
      parent_active = active
      condition = false
      if parent_active then
        value_if = _compile_eval(argument, env, filename, argument_pos, modern)
        if _compile_is_error(value_if) then return value_if end if
        if typeof(value_if) != "bool" then return ParseError("#if expression must produce bool", argument_pos, filename) end if
        condition = value_if
      end if
      frames = frames + [CompileFrame(parent_active, parent_active and condition, parent_active and condition, false, directive_pos)]
    else if command == "elif" then
      if len(frames) <= 0 then return ParseError("#elif without matching #if", directive_pos, filename) end if
      fi = len(frames) - 1
      frame = frames[fi]
      if frame.else_seen then return ParseError("#elif is not allowed after #else", directive_pos, filename) end if
      condition_elif = false
      if frame.parent_active and frame.taken == false then
        value_elif = _compile_eval(argument, env, filename, argument_pos, modern)
        if _compile_is_error(value_elif) then return value_elif end if
        if typeof(value_elif) != "bool" then return ParseError("#elif expression must produce bool", argument_pos, filename) end if
        condition_elif = value_elif
      end if
      frame.active = frame.parent_active and frame.taken == false and condition_elif
      frame.taken = frame.taken or frame.active
      frames[fi] = frame
    else if command == "else" then
      if argument != "" then return ParseError("#else does not accept an expression", argument_pos, filename) end if
      if len(frames) <= 0 then return ParseError("#else without matching #if", directive_pos, filename) end if
      fe = len(frames) - 1
      frame_else = frames[fe]
      if frame_else.else_seen then return ParseError("duplicate #else", directive_pos, filename) end if
      frame_else.else_seen = true
      frame_else.active = frame_else.parent_active and frame_else.taken == false
      frame_else.taken = frame_else.taken or frame_else.active
      frames[fe] = frame_else
    else if command == "endif" then
      if argument != "" then return ParseError("#endif does not accept an expression", argument_pos, filename) end if
      if len(frames) <= 0 then return ParseError("#endif without matching #if", directive_pos, filename) end if
      frames = _compile_frames_pop(frames)
    else if command == "option" or command == "const" or command == "error" then
      if active then
        if command == "option" then
          parts = _compile_option_parts(argument, filename, argument_pos, modern)
          if _compile_is_error(parts) then return parts end if
          name_option = parts[0]
          declared_type = parts[1]
          default_text = parts[2]
          if _compile_is_predefined(name_option) then return ParseError("predefined compile value " + name_option + " cannot be declared as an option", argument_pos, filename) end if
          if _compile_env_has(option_names, name_option) then return ParseError("duplicate compile option: " + name_option, argument_pos, filename) end if
          default_offset = s.indexOf(line, default_text, 0)
          if typeof(default_offset) != "int" or default_offset < 0 then default_offset = hash_col end if
          default_value = _compile_eval(default_text, env, filename, line_start + default_offset, modern)
          if _compile_is_error(default_value) then return default_value end if
          option_names = option_names + [CompileValue(name_option, true)]
          selected_value = default_value
          if _compile_external_has(name_option) then selected_value = _compile_env_get(env, name_option) end if
          actual_type = _compile_value_type(selected_value)
          if actual_type != declared_type then return ParseError("compile option " + name_option + " expects " + declared_type + ", got " + actual_type, argument_pos, filename) end if
          env = _compile_env_set(env, name_option, selected_value)
        else if command == "const" then
          eq_const = s.indexOf(argument, "=", 0)
          if typeof(eq_const) != "int" or eq_const <= 0 or eq_const + 1 >= len(argument) then return ParseError("#const expects NAME = expression", argument_pos, filename) end if
          name_const = s.trim(_substr(argument, 0, eq_const))
          value_text = s.trim(_substr(argument, eq_const + 1, len(argument) - eq_const - 1))
          if _compile_valid_name(name_const) == false or value_text == "" then return ParseError("#const expects NAME = expression", argument_pos, filename) end if
          if _compile_env_has(env, name_const) then return ParseError("compile-time value already defined: " + name_const, argument_pos, filename) end if
          value_offset = s.indexOf(line, value_text, 0)
          if typeof(value_offset) != "int" or value_offset < 0 then value_offset = hash_col end if
          const_value = _compile_eval(value_text, env, filename, line_start + value_offset, modern)
          if _compile_is_error(const_value) then return const_value end if
          env = _compile_env_set(env, name_const, const_value)
        else
          error_value = _compile_eval(argument, env, filename, argument_pos, modern)
          if _compile_is_error(error_value) then return error_value end if
          if typeof(error_value) != "string" then return ParseError("#error expects a string expression", argument_pos, filename) end if
          return ParseError(error_value, directive_pos, filename)
        end if
      end if
    else
      unknown = command
      if unknown == "" then unknown = "<empty>" end if
      return ParseError("unknown compile directive: #" + unknown, directive_pos, filename)
    end if
    line_start = line_start + len(line) + len(ending)
  end for
  if len(frames) > 0 then return ParseError("unterminated #if (missing #endif)", frames[len(frames) - 1].pos, filename) end if
  return s.join(t.arr_chunked_finish(chunks, tail), "")
end function

/// Track language serial compiler state.
_language_serial = 0
/// Track language needs await compiler state.
_language_needs_await = false
/// Track language needs select compiler state.
_language_needs_select = false
/// Track language needs async pool compiler state.
_language_needs_async_pool = false
/// Track language async pool name compiler state.
_language_async_pool_name = "__ml_async_pool_global"
/// Track language await pos compiler state.
_language_await_pos = 0
/// Track language await file compiler state.
_language_await_file = ""
/// Track language select pos compiler state.
_language_select_pos = 0
/// Track language select file compiler state.
_language_select_file = ""
/// Track language failure compiler state.
_language_failure = ""

/// Parse or represent lang fail in the MiniLang front end.
/// @internal
function _lang_fail(message)
  /// Current language failure used by this routine.
  /// @internal
  global _language_failure
  if _language_failure == "" then _language_failure = message end if
end function

/// Parse or represent lang fresh in the MiniLang front end.
/// @internal
function _lang_fresh(stem)
  /// Current language serial used by this routine.
  /// @internal
  global _language_serial
  _language_serial = _language_serial + 1
  return "__ml_" + stem + "_" + _language_serial
end function

/// Parse or represent lang var in the MiniLang front end.
/// @internal
function _lang_var(name, node)
  return t.ast_leaf_new("Var", name, t.ast_pos(node), t.ast_filename(node))
end function

/// Parse or represent lang num in the MiniLang front end.
/// @internal
function _lang_num(value, node)
  return t.ast_leaf_new("Num", value, t.ast_pos(node), t.ast_filename(node))
end function

/// Parse or represent lang void in the MiniLang front end.
/// @internal
function _lang_void(node)
  return t.ast_leaf_new("VoidLit", 0, t.ast_pos(node), t.ast_filename(node))
end function

/// Parse or represent lang call in the MiniLang front end.
/// @internal
function _lang_call(name, args, node)
  // Calls introduced after source-line annotation intentionally have no own
  // line, matching the Python lowerer. Their surrounding source statement
  // remains responsible for runtime error locations.
  return Call("Call", _lang_var(name, node), args, [], t.ast_pos(node), "__ml_generated__")
end function

/// Parse or represent lang guard returns in the MiniLang front end.
/// @internal
function _lang_guard_returns(body, return_type, return_optional)
  if typeof(return_type) != "string" or typeof(body) != "array" then return body end if
  if len(body) <= 0 then return body end if
  for i = 0 to len(body) - 1
    st = body[i]
    kind = t.ast_kind(st)
    if kind == "Return" then
      value = try(st.expr)
      if return_type == "__ml_ctor$" then
        if t.ast_is_node(value) then _lang_fail("A constructor cannot return a value") end if
        continue
      end if
      if typeof(value) == "void" or value == 0 then value = _lang_void(st) end if
      st.expr = TypeGuard("TypeGuard", value, return_type, return_optional, t.ast_pos(st), t.ast_filename(st))
      body[i] = st
      continue
    end if
    if kind == "FunctionDef" then continue end if
    if kind == "If" then
      st.then_body = _lang_guard_returns(st.then_body, return_type, return_optional)
      if typeof(st.elifs) == "array" and len(st.elifs) > 0 then
        for j = 0 to len(st.elifs) - 1
          pair = st.elifs[j]
          pair[1] = _lang_guard_returns(pair[1], return_type, return_optional)
          st.elifs[j] = pair
        end for
      end if
      st.else_body = _lang_guard_returns(st.else_body, return_type, return_optional)
      body[i] = st
      continue
    end if
    if kind == "Switch" then
      if len(st.cases) > 0 then
        for j = 0 to len(st.cases) - 1
          cs = st.cases[j]
          cs.body = _lang_guard_returns(cs.body, return_type, return_optional)
          st.cases[j] = cs
        end for
      end if
      st.default_body = _lang_guard_returns(st.default_body, return_type, return_optional)
      body[i] = st
      continue
    end if
    if kind == "While" or kind == "DoWhile" or kind == "For" or kind == "ForEach" or kind == "SynchronizedBlock" then
      st.body = _lang_guard_returns(st.body, return_type, return_optional)
      body[i] = st
    end if
  end for
  return body
end function

/// Parse or represent lang apply parameter contracts in the MiniLang front end.
/// @internal
function _lang_apply_parameter_contracts(fn)
  guards = []
  if typeof(fn.params) == "array" and len(fn.params) > 0 then
    for i = 0 to len(fn.params) - 1
      ty = void
      optional = false
      if typeof(fn.param_types) == "array" and i < len(fn.param_types) then ty = fn.param_types[i] end if
      if typeof(fn.param_optional) == "array" and i < len(fn.param_optional) then optional = fn.param_optional[i] end if
      if typeof(ty) == "string" then
        value = _lang_var(fn.params[i], fn)
        guarded = TypeGuard("TypeGuard", value, ty, optional, t.ast_pos(fn), t.ast_filename(fn))
        // Parameter guards are compiler-generated statements. Keep their source
        // position empty so debug-line emission matches the Python compiler and
        // the first real source statement remains the active runtime location.
        guards = guards + [Assign("Assign", fn.params[i], guarded, ty, optional, t.ast_pos(fn), t.ast_filename(fn))]
      end if
    end for
  end if
  if len(guards) > 0 then fn.body = guards + fn.body end if
  return fn
end function

/// Parse or represent lang apply contracts in the MiniLang front end.
/// @internal
function _lang_apply_contracts(fn)
  fn = _lang_apply_parameter_contracts(fn)
  result = fn.return_type
  if s.startsWith(fn.name, "__ml_new$") then result = "__ml_ctor$" end if
  if fn.is_iterator == false then fn.body = _lang_guard_returns(fn.body, result, fn.return_optional) end if
  return fn
end function

/// Parse or represent lang lower expr in the MiniLang front end.
/// @internal
function _lang_lower_expr(expr, prelude)
  /// Current language needs await used by this routine.
  /// @internal
  global _language_needs_await, _language_needs_select, _language_await_pos, _language_await_file, _language_select_pos, _language_select_file, _language_current_base, _language_current_class
  if t.ast_is_node(expr) == false then return [expr, prelude] end if
  kind = t.ast_kind(expr)
  if kind == "AsmExpr" then
    if typeof(expr.args) == "array" and len(expr.args) > 0 then
      for i = 0 to len(expr.args) - 1
        lowered = _lang_lower_expr(expr.args[i], prelude)
        expr.args[i] = lowered[0]
        prelude = lowered[1]
      end for
    end if
    return [expr, prelude]
  end if
  if kind == "Lambda" then
    name = _lang_fresh("lambda")
    body = _lang_lower_block(expr.body, 1)
    fn = _new_function_node(name, expr.params, body, false, false, false, expr.param_types, expr.param_optional, expr.param_defaults, expr.variadic_index, expr.return_type, expr.return_optional, false, false, t.ast_pos(expr), t.ast_filename(expr))
    // The expression-bodied lambda parser already guarded its return value.
    // Only parameter contracts still need to be inserted at this stage.
    fn = _lang_apply_parameter_contracts(fn)
    prelude = prelude + [fn]
    return [_lang_var(name, expr), prelude]
  end if
  if kind == "Call" then
    if t.ast_kind(expr.callee) == "Member" and t.ast_kind(try(expr.callee.target)) == "Var" and t.ast_name(expr.callee.target) == "super" then
      owner = void
      inherited = void
      if typeof(_language_current_base) == "string" and _language_current_base != "" then
        alias = "__ml_super$" + expr.callee.name + "$" + len(expr.args)
        if typeof(_lang_class_find_method(_language_current_base, alias)) != "void" then expr.callee.name = alias end if
        owner = _lang_class_find_method_owner(_language_current_base, expr.callee.name)
        inherited = _lang_class_find_method(_language_current_base, expr.callee.name)
      end if
      if typeof(owner) != "string" or owner == "" then
        _lang_fail("No inherited method '" + expr.callee.name + "' for 'super'")
        return [expr, prelude]
      end if
      owner_item = _lang_find_struct_item(owner, "")
      if typeof(owner_item) != "void" and _lang_class_method_visibility(owner_item[2], expr.callee.name) == "private" then
        _lang_fail("Method '" + expr.callee.name + "' is private in the base class")
        return [expr, prelude]
      end if
      normalized_super = _lang_normalize_super_args(expr, inherited)
      if normalized_super[0] == false then
        _lang_fail(normalized_super[2])
        return [expr, prelude]
      end if
      // The explicit super call retains its source location. The hidden
      // receiver and owner reference are generated by the compiler.
      base_ref = Var("Var", owner, 0, "__ml_generated__")
      super_name = expr.callee.name
      if typeof(owner_item) != "void" then super_name = _lang_class_method_hidden(owner_item[2], super_name) end if
      expr.callee = Member("Member", base_ref, super_name, 0, "__ml_generated__")
      expr.args = [Var("Var", "this", 0, "__ml_generated__")] + normalized_super[1]
      expr.arg_names = array(len(expr.args), void)
    else if t.ast_kind(expr.callee) == "Member" and t.ast_kind(try(expr.callee.target)) == "Var" then
      receiver = _lang_receiver_type(t.ast_name(expr.callee.target))
      if receiver != "" then
        prefix = "__ml_overload$" + expr.callee.name + "$"
        alias = prefix + len(expr.args)
        overload = _lang_class_find_method(receiver, alias)
        if typeof(overload) != "void" and not overload.is_static then
          owner = _lang_class_find_method_owner(receiver, alias)
          value = expr.callee.target
          expr.callee = Member("Member", Var("Var", owner, 0, "__ml_generated__"), alias, 0, "__ml_generated__")
          expr.args = [value] + expr.args
          if len(expr.arg_names) > 0 then expr.arg_names = [void] + expr.arg_names end if
        else
          class_item = _lang_find_struct_item(receiver, "")
          if typeof(class_item) != "void" then
            for each candidate in class_item[2].methods
              if not candidate.is_static and s.startsWith(candidate.name, prefix) then
                _lang_fail("No matching method overload for " + expr.callee.name)
                return [expr, prelude]
              end if
            end for
          end if
        end if
      end if
    end if
    lowered = _lang_lower_expr(expr.callee, prelude)
    expr.callee = lowered[0]
    prelude = lowered[1]
    if typeof(expr.args) == "array" and len(expr.args) > 0 then
      for i = 0 to len(expr.args) - 1
        lowered = _lang_lower_expr(expr.args[i], prelude)
        expr.args[i] = lowered[0]
        prelude = lowered[1]
      end for
    end if
    if t.ast_kind(expr.callee) == "Var" and t.ast_name(expr.callee) == "__ml_await" then
      if _language_needs_await == false then
        _language_await_pos = t.ast_pos(expr)
        _language_await_file = t.ast_filename(expr)
      end if
      _language_needs_await = true
    end if
    if t.ast_kind(expr.callee) == "Var" and t.ast_name(expr.callee) == "__ml_select" then
      if _language_needs_select == false then
        _language_select_pos = t.ast_pos(expr)
        _language_select_file = t.ast_filename(expr)
      end if
      _language_needs_select = true
    end if
    return [expr, prelude]
  end if
  if kind == "Bin" then
    old_left = t.ast_left(expr)
    old_right = t.ast_right(expr)
    left_result = _lang_lower_expr(old_left, prelude)
    right_result = _lang_lower_expr(old_right, left_result[1])
    if left_result[0] == old_left and right_result[0] == old_right then return [expr, right_result[1]] end if
    return [t.ast_bin_new(left_result[0], t.ast_op(expr), right_result[0], t.ast_pos(expr), t.ast_filename(expr)), right_result[1]]
  end if
  if kind == "Coalesce" then
    left_result = _lang_lower_expr(expr.left, prelude)
    right_result = _lang_lower_expr(expr.right, left_result[1])
    expr.left = left_result[0]
    expr.right = right_result[0]
    return [expr, right_result[1]]
  end if
  if kind == "Unary" then
    lowered = _lang_lower_expr(expr.right, prelude)
    expr.right = lowered[0]
    return [expr, lowered[1]]
  end if
  if kind == "IsType" or kind == "TypeGuard" then
    lowered = _lang_lower_expr(expr.expr, prelude)
    expr.expr = lowered[0]
    return [expr, lowered[1]]
  end if
  if kind == "Member" or kind == "SafeMember" then
    lowered = _lang_lower_expr(expr.target, prelude)
    expr.target = lowered[0]
    receiver_type = ""
    if t.ast_kind(expr.target) == "Var" then receiver_type = _lang_receiver_type(t.ast_name(expr.target)) end if
    if receiver_type != "" then
      expr.name = _lang_access_typed_name(_language_current_class, receiver_type, expr.name)
    else
      expr.name = _lang_static_access_name(_language_current_class, _lang_member_qname(expr.target), expr.name)
    end if
    return [expr, lowered[1]]
  end if
  if kind == "Index" then
    lowered = _lang_lower_expr(expr.target, prelude)
    expr.target = lowered[0]
    lowered2 = _lang_lower_expr(expr.index, lowered[1])
    expr.index = lowered2[0]
    return [expr, lowered2[1]]
  end if
  if kind == "ArrayLit" then
    if len(expr.items) > 0 then
      for i = 0 to len(expr.items) - 1
        lowered = _lang_lower_expr(expr.items[i], prelude)
        expr.items[i] = lowered[0]
        prelude = lowered[1]
      end for
    end if
    return [expr, prelude]
  end if
  return [expr, prelude]
end function

/// Parse or represent lang iterator append in the MiniLang front end.
/// @internal
function _lang_iterator_append(yield_stmt, fn, names)
  buf = names[0]
  count = names[1]
  grown = names[2]
  copy_i = names[3]
  value = try(yield_stmt.expr)
  if typeof(value) == "void" or value == 0 then value = _lang_void(yield_stmt) end if
  if typeof(fn.return_type) == "string" then
    value = TypeGuard("TypeGuard", value, fn.return_type, fn.return_optional, t.ast_pos(yield_stmt), t.ast_filename(yield_stmt))
  end if
  len_buf = _lang_call("len", [_lang_var(buf, yield_stmt)], yield_stmt)
  double_cap = t.ast_bin_new(len_buf, "*", _lang_num(2, yield_stmt), t.ast_pos(yield_stmt), t.ast_filename(yield_stmt))
  allocate = _lang_call("array", [double_cap, _lang_void(yield_stmt)], yield_stmt)
  grow_assign = Assign("Assign", grown, allocate, 0, false, t.ast_pos(yield_stmt), "__ml_generated__")
  copy_value = Index("Index", _lang_var(buf, yield_stmt), _lang_var(copy_i, yield_stmt), t.ast_pos(yield_stmt), "__ml_generated__")
  copy_set = SetIndex("SetIndex", _lang_var(grown, yield_stmt), _lang_var(copy_i, yield_stmt), copy_value, t.ast_pos(yield_stmt), "__ml_generated__")
  copy_end = t.ast_bin_new(_lang_var(count, yield_stmt), "-", _lang_num(1, yield_stmt), t.ast_pos(yield_stmt), t.ast_filename(yield_stmt))
  copy_loop = For("For", copy_i, _lang_num(0, yield_stmt), copy_end, [copy_set], t.ast_pos(yield_stmt), "__ml_generated__")
  replace_buf = Assign("Assign", buf, _lang_var(grown, yield_stmt), 0, false, t.ast_pos(yield_stmt), "__ml_generated__")
  full = t.ast_bin_new(_lang_var(count, yield_stmt), "==", _lang_call("len", [_lang_var(buf, yield_stmt)], yield_stmt), t.ast_pos(yield_stmt), t.ast_filename(yield_stmt))
  grow_if = If("If", full, [grow_assign, copy_loop, replace_buf], [], [], t.ast_pos(yield_stmt), "__ml_generated__")
  store = SetIndex("SetIndex", _lang_var(buf, yield_stmt), _lang_var(count, yield_stmt), value, t.ast_pos(yield_stmt), "__ml_generated__")
  increment = t.ast_bin_new(_lang_var(count, yield_stmt), "+", _lang_num(1, yield_stmt), t.ast_pos(yield_stmt), t.ast_filename(yield_stmt))
  count_assign = Assign("Assign", count, increment, 0, false, t.ast_pos(yield_stmt), "__ml_generated__")
  return [grow_if, store, count_assign]
end function

/// Parse or represent lang rewrite yields in the MiniLang front end.
/// @internal
function _lang_rewrite_yields(body, fn, names)
  if typeof(body) != "array" or len(body) <= 0 then return [] end if
  result_items = []
  for i = 0 to len(body) - 1
    st = body[i]
    kind = t.ast_kind(st)
    if kind == "Yield" then
      result_items = result_items + _lang_iterator_append(st, fn, names)
      continue
    end if
    if kind == "Return" then
      _lang_fail("iterator functions use yield and cannot return a value")
      result_items = result_items + [st]
      continue
    end if
    if kind == "FunctionDef" then result_items = result_items + [st] continue end if
    if kind == "If" then
      st.then_body = _lang_rewrite_yields(st.then_body, fn, names)
      if len(st.elifs) > 0 then
        for j = 0 to len(st.elifs) - 1
          pair = st.elifs[j]
          pair[1] = _lang_rewrite_yields(pair[1], fn, names)
          st.elifs[j] = pair
        end for
      end if
      st.else_body = _lang_rewrite_yields(st.else_body, fn, names)
    else if kind == "Switch" then
      if len(st.cases) > 0 then
        for j = 0 to len(st.cases) - 1
          cs = st.cases[j]
          cs.body = _lang_rewrite_yields(cs.body, fn, names)
          st.cases[j] = cs
        end for
      end if
      st.default_body = _lang_rewrite_yields(st.default_body, fn, names)
    else if kind == "While" or kind == "DoWhile" or kind == "For" or kind == "ForEach" or kind == "SynchronizedBlock" then
      st.body = _lang_rewrite_yields(st.body, fn, names)
    end if
    result_items = result_items + [st]
  end for
  return result_items
end function

/// Parse or represent lang lower iterator in the MiniLang front end.
/// @internal
function _lang_lower_iterator(fn)
  if fn.is_async then _lang_fail("A function cannot be both async and iterator") return fn end if
  suffix = _lang_fresh("iter")
  buf = suffix + "_buf"
  count = suffix + "_count"
  grown = suffix + "_grown"
  copy_i = suffix + "_copy_i"
  result = suffix + "_result"
  names = [buf, count, grown, copy_i]
  original = _lang_rewrite_yields(fn.body, fn, names)
  init_buf = Assign("Assign", buf, _lang_call("array", [_lang_num(8, fn), _lang_void(fn)], fn), 0, false, t.ast_pos(fn), "__ml_generated__")
  init_count = Assign("Assign", count, _lang_num(0, fn), 0, false, t.ast_pos(fn), "__ml_generated__")
  result_alloc = Assign("Assign", result, _lang_call("array", [_lang_var(count, fn), _lang_void(fn)], fn), 0, false, t.ast_pos(fn), "__ml_generated__")
  copy_value = Index("Index", _lang_var(buf, fn), _lang_var(copy_i, fn), t.ast_pos(fn), "__ml_generated__")
  copy_set = SetIndex("SetIndex", _lang_var(result, fn), _lang_var(copy_i, fn), copy_value, t.ast_pos(fn), "__ml_generated__")
  copy_end = t.ast_bin_new(_lang_var(count, fn), "-", _lang_num(1, fn), t.ast_pos(fn), t.ast_filename(fn))
  copy_loop = For("For", copy_i, _lang_num(0, fn), copy_end, [copy_set], t.ast_pos(fn), "__ml_generated__")
  final_return = Return("Return", _lang_var(result, fn), t.ast_pos(fn), "__ml_generated__")
  fn.body = [init_buf, init_count] + original + [result_alloc, copy_loop, final_return]
  fn.is_iterator = false
  return fn
end function

/// Mutable construction state for a lazy iterator's pull-closure state machine. Integer state IDs keep suspension/resumption explicit and avoid materializing yielded elements in an intermediate array.
struct LazyIteratorState
  /// Fn associated with `LazyIteratorState`.
  fn,
  /// State name associated with `LazyIteratorState`.
  state_name,
  /// Blocks associated with `LazyIteratorState`.
  blocks,
  /// Persistent associated with `LazyIteratorState`.
  persistent,
  /// Globals declared associated with `LazyIteratorState`.
  globals_declared,
end struct

/// Parse or represent lang add unique in the MiniLang front end.
/// @internal
function _lang_add_unique(items, value)
  if _contains(items, value) == false then items = items + [value] end if
  return items
end function

/// Parse or represent lang sort strings in the MiniLang front end.
/// @internal
function _lang_sort_strings(items)
  result = []
  if typeof(items) != "array" then return result end if
  if len(items) > 0 then
    for i = 0 to len(items) - 1
      value = items[i]
      inserted = false
      next = []
      if len(result) > 0 then
        for j = 0 to len(result) - 1
          if inserted == false and _compile_string_compare(value, result[j]) < 0 then
            next = next + [value]
            inserted = true
          end if
          next = next + [result[j]]
        end for
      end if
      if inserted == false then next = next + [value] end if
      result = next
    end for
  end if
  return result
end function

/// Parse or represent lang lazy reserve in the MiniLang front end.
/// @internal
function _lang_lazy_reserve(state)
  state.blocks = state.blocks + [[]]
  return [state, len(state.blocks) - 1]
end function

/// Parse or represent lang lazy jump in the MiniLang front end.
/// @internal
function _lang_lazy_jump(state, target, node)
  generated_file = "__ml_generated__"
  target_node = t.ast_leaf_new("Num", target, 0, generated_file)
  assign_state = Assign("Assign", state.state_name, target_node, 0, false, 0, generated_file)
  return [assign_state, Continue("Continue", 0, generated_file)]
end function

/// Parse or represent lang lazy contains yield in the MiniLang front end.
/// @internal
function _lang_lazy_contains_yield(st)
  kind = t.ast_kind(st)
  if kind == "Yield" then return true end if
  if kind == "FunctionDef" then return false end if
  if kind == "If" then
    if typeof(st.then_body) == "array" and len(st.then_body) > 0 then
      for i = 0 to len(st.then_body) - 1
        if _lang_lazy_contains_yield(st.then_body[i]) then return true end if
      end for
    end if
    if typeof(st.elifs) == "array" and len(st.elifs) > 0 then
      for i = 0 to len(st.elifs) - 1
        branch = st.elifs[i][1]
        if len(branch) > 0 then
          for j = 0 to len(branch) - 1
            if _lang_lazy_contains_yield(branch[j]) then return true end if
          end for
        end if
      end for
    end if
    if typeof(st.else_body) == "array" and len(st.else_body) > 0 then
      for i = 0 to len(st.else_body) - 1
        if _lang_lazy_contains_yield(st.else_body[i]) then return true end if
      end for
    end if
    return false
  end if
  if kind == "Switch" then
    if typeof(st.cases) == "array" and len(st.cases) > 0 then
      for i = 0 to len(st.cases) - 1
        body = st.cases[i].body
        if len(body) > 0 then
          for j = 0 to len(body) - 1
            if _lang_lazy_contains_yield(body[j]) then return true end if
          end for
        end if
      end for
    end if
    if typeof(st.default_body) == "array" and len(st.default_body) > 0 then
      for i = 0 to len(st.default_body) - 1
        if _lang_lazy_contains_yield(st.default_body[i]) then return true end if
      end for
    end if
    return false
  end if
  body = try(st.body)
  if typeof(body) == "array" and len(body) > 0 then
    for i = 0 to len(body) - 1
      if _lang_lazy_contains_yield(body[i]) then return true end if
    end for
  end if
  return false
end function

/// Parse or represent lang lazy collect names in the MiniLang front end.
/// @internal
function _lang_lazy_collect_names(state, body)
  if typeof(body) != "array" or len(body) <= 0 then return state end if
  for i = 0 to len(body) - 1
    st = body[i]
    kind = t.ast_kind(st)
    if kind == "GlobalDecl" then
      if len(st.names) > 0 then
        for j = 0 to len(st.names) - 1
          state.globals_declared = _lang_add_unique(state.globals_declared, st.names[j])
        end for
      end if
      continue
    end if
    if kind == "Assign" or kind == "ConstDecl" or kind == "SynchronizedDecl" then
      state.persistent = _lang_add_unique(state.persistent, st.name)
    else if kind == "For" or kind == "ForEach" then
      state.persistent = _lang_add_unique(state.persistent, st.var)
    else if kind == "FunctionDef" then
      state.persistent = _lang_add_unique(state.persistent, st.name)
      continue
    end if
    if kind == "If" then
      state = _lang_lazy_collect_names(state, st.then_body)
      if len(st.elifs) > 0 then
        for j = 0 to len(st.elifs) - 1
          state = _lang_lazy_collect_names(state, st.elifs[j][1])
        end for
      end if
      state = _lang_lazy_collect_names(state, st.else_body)
    else if kind == "Switch" then
      if len(st.cases) > 0 then
        for j = 0 to len(st.cases) - 1
          state = _lang_lazy_collect_names(state, st.cases[j].body)
        end for
      end if
      state = _lang_lazy_collect_names(state, st.default_body)
    else
      nested = try(st.body)
      if typeof(nested) == "array" then state = _lang_lazy_collect_names(state, nested) end if
    end if
  end for
  return state
end function

/// Parse or represent lang lazy compile seq in the MiniLang front end.
/// @internal
function _lang_lazy_compile_seq(state, body, cont, break_target, continue_target)
  current = cont
  if typeof(body) != "array" or len(body) <= 0 then return [state, current] end if
  for reverse_i = 0 to len(body) - 1
    st = body[len(body) - reverse_i - 1]
    kind = t.ast_kind(st)
    if kind == "Yield" then
      generated_file = "__ml_generated__"
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      block = reserved[1]
      value = try(st.expr)
      if typeof(value) == "void" or value == 0 then value = t.ast_leaf_new("VoidLit", 0, 0, generated_file) end if
      if typeof(state.fn.return_type) == "string" then
        value = TypeGuard("TypeGuard", value, state.fn.return_type, state.fn.return_optional, t.ast_pos(st), t.ast_filename(st))
      end if
      state.blocks[block] = [Assign("Assign", state.state_name, t.ast_leaf_new("Num", current, 0, generated_file), 0, false, 0, generated_file), Return("Return", value, 0, generated_file)]
      current = block
      continue
    end if
    if kind == "Return" then
      _lang_fail("iterator functions use yield and cannot return a value")
      return [state, current]
    end if
    if kind == "Break" then
      if st.count != 1 or typeof(break_target) != "int" or break_target < 0 then
        _lang_fail("lazy iterators only support break for the innermost loop")
        return [state, current]
      end if
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      block = reserved[1]
      state.blocks[block] = _lang_lazy_jump(state, break_target, st)
      current = block
      continue
    end if
    if kind == "Continue" then
      if typeof(continue_target) != "int" or continue_target < 0 then
        _lang_fail("continue outside a lazy-iterator loop")
        return [state, current]
      end if
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      block = reserved[1]
      state.blocks[block] = _lang_lazy_jump(state, continue_target, st)
      current = block
      continue
    end if
    if kind == "If" then
      compiled = _lang_lazy_compile_seq(state, st.then_body, current, break_target, continue_target)
      state = compiled[0]
      then_entry = compiled[1]
      compiled = _lang_lazy_compile_seq(state, st.else_body, current, break_target, continue_target)
      state = compiled[0]
      else_entry = compiled[1]
      elif_entries = []
      if len(st.elifs) > 0 then
        for i = 0 to len(st.elifs) - 1
          compiled = _lang_lazy_compile_seq(state, st.elifs[i][1], current, break_target, continue_target)
          state = compiled[0]
          elif_entries = elif_entries + [[st.elifs[i][0], compiled[1]]]
        end for
      end if
      branch_elifs = []
      if len(elif_entries) > 0 then
        for i = 0 to len(elif_entries) - 1
          branch_elifs = branch_elifs + [[elif_entries[i][0], _lang_lazy_jump(state, elif_entries[i][1], st)]]
        end for
      end if
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      branch = reserved[1]
      state.blocks[branch] = [If("If", st.cond, _lang_lazy_jump(state, then_entry, st), branch_elifs, _lang_lazy_jump(state, else_entry, st), 0, "__ml_generated__")]
      current = branch
      continue
    end if
    if kind == "While" or kind == "DoWhile" then
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      cond_block = reserved[1]
      compiled = _lang_lazy_compile_seq(state, st.body, cond_block, current, cond_block)
      state = compiled[0]
      body_entry = compiled[1]
      state.blocks[cond_block] = [If("If", st.cond, _lang_lazy_jump(state, body_entry, st), [], _lang_lazy_jump(state, current, st), 0, "__ml_generated__")]
      if kind == "DoWhile" then current = body_entry else current = cond_block end if
      continue
    end if
    if kind == "For" then
      generated_file = "__ml_generated__"
      end_name = _lang_fresh("lazy_for_end")
      step_name = _lang_fresh("lazy_for_step")
      state.persistent = _lang_add_unique(state.persistent, st.var)
      state.persistent = _lang_add_unique(state.persistent, end_name)
      state.persistent = _lang_add_unique(state.persistent, step_name)
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      cond_block = reserved[1]
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      inc_block = reserved[1]
      compiled = _lang_lazy_compile_seq(state, st.body, inc_block, current, inc_block)
      state = compiled[0]
      body_entry = compiled[1]
      positive = t.ast_bin_new(t.ast_leaf_new("Var", step_name, 0, generated_file), ">", t.ast_leaf_new("Num", 0, 0, generated_file), 0, generated_file)
      within_up = t.ast_bin_new(t.ast_leaf_new("Var", st.var, 0, generated_file), "<=", t.ast_leaf_new("Var", end_name, 0, generated_file), 0, generated_file)
      within_down = t.ast_bin_new(t.ast_leaf_new("Var", st.var, 0, generated_file), ">=", t.ast_leaf_new("Var", end_name, 0, generated_file), 0, generated_file)
      up = t.ast_bin_new(positive, "and", within_up, 0, generated_file)
      down = t.ast_bin_new(Unary("Unary", "not", positive, 0, generated_file), "and", within_down, 0, generated_file)
      condition = t.ast_bin_new(up, "or", down, 0, generated_file)
      state.blocks[cond_block] = [If("If", condition, _lang_lazy_jump(state, body_entry, st), [], _lang_lazy_jump(state, current, st), 0, generated_file)]
      increment = t.ast_bin_new(t.ast_leaf_new("Var", st.var, 0, generated_file), "+", t.ast_leaf_new("Var", step_name, 0, generated_file), 0, generated_file)
      state.blocks[inc_block] = [Assign("Assign", st.var, increment, 0, false, 0, generated_file)] + _lang_lazy_jump(state, cond_block, st)
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      init_block = reserved[1]
      choose_step_cond = t.ast_bin_new(t.ast_leaf_new("Var", st.var, 0, generated_file), "<=", t.ast_leaf_new("Var", end_name, 0, generated_file), 0, generated_file)
      choose_step = If("If", choose_step_cond, [Assign("Assign", step_name, t.ast_leaf_new("Num", 1, 0, generated_file), 0, false, 0, generated_file)], [], [Assign("Assign", step_name, t.ast_leaf_new("Num", -1, 0, generated_file), 0, false, 0, generated_file)], 0, generated_file)
      state.blocks[init_block] = [Assign("Assign", st.var, st.start, 0, false, 0, generated_file), Assign("Assign", end_name, st.end_expr, 0, false, 0, generated_file), choose_step] + _lang_lazy_jump(state, cond_block, st)
      current = init_block
      continue
    end if
    if kind == "ForEach" then
      generated_file = "__ml_generated__"
      seq_name = _lang_fresh("lazy_each_seq")
      index_name = _lang_fresh("lazy_each_index")
      state.persistent = _lang_add_unique(state.persistent, st.var)
      state.persistent = _lang_add_unique(state.persistent, seq_name)
      state.persistent = _lang_add_unique(state.persistent, index_name)
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      cond_block = reserved[1]
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      inc_block = reserved[1]
      compiled = _lang_lazy_compile_seq(state, st.body, inc_block, current, inc_block)
      state = compiled[0]
      body_entry = compiled[1]
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      load_block = reserved[1]
      load_value = Index("Index", t.ast_leaf_new("Var", seq_name, 0, generated_file), t.ast_leaf_new("Var", index_name, 0, generated_file), 0, generated_file)
      state.blocks[load_block] = [Assign("Assign", st.var, load_value, 0, false, 0, generated_file)] + _lang_lazy_jump(state, body_entry, st)
      len_call = Call("Call", t.ast_leaf_new("Var", "len", 0, generated_file), [t.ast_leaf_new("Var", seq_name, 0, generated_file)], [], 0, generated_file)
      condition = t.ast_bin_new(t.ast_leaf_new("Var", index_name, 0, generated_file), "<", len_call, 0, generated_file)
      state.blocks[cond_block] = [If("If", condition, _lang_lazy_jump(state, load_block, st), [], _lang_lazy_jump(state, current, st), 0, generated_file)]
      increment = t.ast_bin_new(t.ast_leaf_new("Var", index_name, 0, generated_file), "+", t.ast_leaf_new("Num", 1, 0, generated_file), 0, generated_file)
      state.blocks[inc_block] = [Assign("Assign", index_name, increment, 0, false, 0, generated_file)] + _lang_lazy_jump(state, cond_block, st)
      reserved = _lang_lazy_reserve(state)
      state = reserved[0]
      init_block = reserved[1]
      state.blocks[init_block] = [Assign("Assign", seq_name, st.iterable, 0, false, 0, generated_file), Assign("Assign", index_name, t.ast_leaf_new("Num", 0, 0, generated_file), 0, false, 0, generated_file)] + _lang_lazy_jump(state, cond_block, st)
      current = init_block
      continue
    end if
    if (kind == "Switch" or kind == "SynchronizedBlock") and _lang_lazy_contains_yield(st) then
      _lang_fail("yield inside match/switch or synchronized is not supported by lazy iterators")
      return [state, current]
    end if
    if kind == "Defer" then
      _lang_fail("defer is not supported inside a lazy iterator")
      return [state, current]
    end if
    simple = st
    if kind == "ConstDecl" then simple = Assign("Assign", st.name, st.expr, 0, false, 0, "__ml_generated__") end if
    reserved = _lang_lazy_reserve(state)
    state = reserved[0]
    block = reserved[1]
    state.blocks[block] = [simple] + _lang_lazy_jump(state, current, st)
    current = block
  end for
  return [state, current]
end function

/// Parse or represent lang lower lazy iterator in the MiniLang front end.
/// @internal
function _lang_lower_lazy_iterator(fn)
  // Apply source-level contracts before moving writes into separate states.
  if has_typed_binding_declarations() then
    checked = try(apply_local_binding_contracts(fn, [], true))
    if typeof(checked) == "error" then
      _lang_fail(checked.message)
      return fn
    end if
  end if
  if fn.is_async then _lang_fail("A function cannot be both async and iterator") return fn end if
  state_name = _lang_fresh("lazy_state")
  next_name = _lang_fresh("lazy_next")
  state = LazyIteratorState(fn, state_name, [], [state_name], [])
  state = _lang_lazy_collect_names(state, fn.body)
  reserved = _lang_lazy_reserve(state)
  state = reserved[0]
  done = reserved[1]
  generated_file = "__ml_generated__"
  state.blocks[done] = [Return("Return", t.ast_leaf_new("VoidLit", 0, 0, generated_file), 0, generated_file)]
  compiled = _lang_lazy_compile_seq(state, fn.body, done, -1, -1)
  state = compiled[0]
  entry = compiled[1]
  cases = []
  if len(state.blocks) > 0 then
    for i = 0 to len(state.blocks) - 1
      cases = cases + [SwitchCase("SwitchCase", "values", [t.ast_leaf_new("Num", i, 0, generated_file)], 0, 0, state.blocks[i], 0, generated_file)]
    end for
  end if
  dispatch = Switch("Switch", t.ast_leaf_new("Var", state_name, 0, generated_file), cases, [Return("Return", t.ast_leaf_new("VoidLit", 0, 0, generated_file), 0, generated_file)], 0, generated_file)
  next_fn = _new_function_node(next_name, [], [While("While", t.ast_leaf_new("Bool", true, 0, generated_file), [dispatch], 0, generated_file)], false, false, false, [], [], [], -1, 0, false, false, false, t.ast_pos(fn), t.ast_filename(fn))
  initializers = []
  names = _lang_sort_strings(state.persistent)
  if len(names) > 0 then
    for i = 0 to len(names) - 1
      name = names[i]
      if name == state_name or _contains(fn.params, name) or _contains(state.globals_declared, name) then continue end if
      initializers = initializers + [Assign("Assign", name, _lang_void(fn), 0, false, t.ast_pos(fn), t.ast_filename(fn))]
    end for
  end if
  initializers = initializers + [Assign("Assign", state_name, _lang_num(entry, fn), 0, false, t.ast_pos(fn), t.ast_filename(fn))]
  fn.body = initializers + [next_fn, Return("Return", _lang_var(next_name, fn), t.ast_pos(fn), t.ast_filename(fn))]
  fn.return_type = 0
  fn.return_optional = false
  fn.is_iterator = false
  return fn
end function

/// Normalize primitive spellings while preserving qualified type names.
/// @internal
function binding_type_key(name)
  if s.contains(name, ".") then return name end if
  lower = s.toLowerAscii(name)
  if lower == "integer" then return "int" end if
  if lower == "boolean" then return "bool" end if
  if lower == "str" then return "string" end if
  if lower == "int" or lower == "float" or lower == "bool" or lower == "string" or lower == "array" or lower == "bytes" or lower == "function" or lower == "struct" or lower == "enum" or lower == "error" or lower == "thread" or lower == "void" or lower == "unknown" then
    return lower
  end if
  return name
end function

/// Keep an established type contract on a write before its store.
/// @internal
function guard_binding_write(st, contract, qualify = false)
  name = contract[0]
  optional = contract[1]
  qualified = contract[2]
  declared = try(st.declared_type)
  if typeof(declared) == "string" and declared != "" then
    key = binding_type_key(declared)
    if (key != binding_type_key(name) and key != binding_type_key(qualified)) or st.declared_optional != optional then
      return error(1600, "Cannot change the type of '" + st.name + "'")
    end if
    checked = st.expr
    if checked.binding_write == 0 then checked.binding_write = 2 end if
    return checked
  end if
  if qualify then name = qualified end if
  expr = st.expr
  if t.ast_kind(expr) == "TypeGuard" and expr.type_name == name and expr.optional == optional then
    if expr.binding_write == 0 then expr.binding_write = 2 end if
    return expr
  end if
  return TypeGuard("TypeGuard", expr, name, optional, t.ast_pos(st), t.ast_filename(st), 2)
end function

/// Distinguish fixed declarations from the original single-write contracts.
/// @internal
function declares_binding_type(st)
  return t.ast_kind(st) == "Assign" and t.ast_kind(st.expr) == "TypeGuard" and st.expr.binding_write == 1
end function

/// Resolve a local assignment in the current lexical frame chain.
/// Frames carry an untyped sentinel so shadowing also masks a contract.
/// @internal
function _binding_in_frames(frames, name)
  for each frame in frames
    value = t.fastmap_get(frame[0], name, void)
    if typeof(value) != "void" then return value end if
  end for
  return void
end function

/// Lower explicit and subsequent writes to source bindings.
/// @internal
function _binding_walk(body, frames, global_names, nested, consume_declarations, module_scope)
  if typeof(body) != "array" then return end if
  for each st in body
    kind = t.ast_kind(st)
    if kind == "GlobalDecl" then
      for each name in st.names
        global_names[0] = t.fastmap_set(global_names[0], name, true)
      end for
    else if kind == "Assign" or kind == "SynchronizedDecl" then
      name = st.name
      fixed = declares_binding_type(st)
      if module_scope == false and (t.fastmap_has(global_names[0], name) or s.contains(name, ".")) then
        if fixed then return error(1600, "Declare the type of global '" + name + "' at module scope") end if
        continue
      end if
      previous = _binding_in_frames(frames, name)
      if fixed and typeof(previous) != "void" then
        return error(1600, "Typed binding '" + name + "' requires a new variable at " + t.ast_filename(st) + ":" + t.ast_pos(st))
      end if
      if typeof(previous) == "array" then
        guarded = try(guard_binding_write(st, previous))
        if typeof(guarded) == "error" then
          return error(1600, guarded.message + " at " + t.ast_filename(st) + ":" + t.ast_pos(st))
        end if
        st.expr = guarded
      else if typeof(previous) == "void" then
        contract = false
        if fixed then
          contract = [st.declared_type, st.declared_optional, st.declared_type]
          if consume_declarations then
            decl_guard = st.expr
            decl_guard.binding_write = 2
          end if
        end if
        frames[0][0] = t.fastmap_set(frames[0][0], name, contract)
      end if
    else if kind == "FunctionDef" then
      if module_scope then continue end if
      previous = _binding_in_frames(frames, st.name)
      if typeof(previous) == "array" then
        return error(1600, "Function declaration would overwrite typed binding '" + st.name + "' at " + t.ast_filename(st) + ":" + t.ast_pos(st))
      end if
      if typeof(previous) == "void" then
        frames[0][0] = t.fastmap_set(frames[0][0], st.name, false)
      end if
      nested = t.arr_vec_push(nested, [st, frames])
    else if kind == "ConstDecl" then
      if t.fastmap_has(frames[0][0], st.name) == false then
        frames[0][0] = t.fastmap_set(frames[0][0], st.name, false)
      end if
    else if kind == "If" then
      _binding_walk(st.then_body, [[void]] + frames, global_names, nested, consume_declarations, module_scope)
      for each branch in st.elifs
        _binding_walk(branch[1], [[void]] + frames, global_names, nested, consume_declarations, module_scope)
      end for
      _binding_walk(st.else_body, [[void]] + frames, global_names, nested, consume_declarations, module_scope)
    else if kind == "Switch" then
      for each branch in st.cases
        _binding_walk(branch.body, [[void]] + frames, global_names, nested, consume_declarations, module_scope)
      end for
      _binding_walk(st.default_body, [[void]] + frames, global_names, nested, consume_declarations, module_scope)
    else if kind == "For" or kind == "ForEach" or kind == "ForEachArray" or kind == "ForEachString" then
      counter = t.fastmap_set(void, st.var, false)
      _binding_walk(st.body, [[counter]] + frames, global_names, nested, consume_declarations, module_scope)
    else if kind == "While" or kind == "DoWhile" or kind == "SynchronizedBlock" then
      _binding_walk(st.body, [[void]] + frames, global_names, nested, consume_declarations, module_scope)
    end if
  end for
end function

/// Resolve lexical writes before codegen makes copies for inlining.
/// @internal
function apply_local_binding_contracts(fn, inherited = [], consume_declarations = false)
  params = void
  if len(fn.params) > 0 then
    for pi = 0 to len(fn.params) - 1
      params = t.fastmap_set(params, fn.params[pi], false)
    end for
  end if
  captures = void
  if len(inherited) > 0 then
    for each name in fn._ml_captures
      depth = t.fastmap_get(fn._ml_capture_depth, name, 0)
      if depth <= 0 or depth > len(inherited) then continue end if
      found = _binding_in_frames(inherited[depth - 1], name)
      if typeof(found) != "void" then captures = t.fastmap_set(captures, name, found) end if
    end for
  end if
  globals_map = [void]
  for each name in fn._ml_globals_declared
    globals_map[0] = t.fastmap_set(globals_map[0], name, true)
  end for
  nested = t.arr_vec_new(4)
  _binding_walk(fn.body, [[params], [captures]], globals_map, nested, consume_declarations, false)
  for each item in t.arr_vec_finish(nested)
    apply_local_binding_contracts(item[0], [item[1]] + inherited, consume_declarations)
  end for
end function

/// Avoid an extra AST walk for programs using only the original syntax.
/// @internal
function has_typed_binding_declarations()
  return _typed_binding_declarations_seen
end function

/// Metadata imports replace parser visits, so retain their runtime contracts.
function enable_native_import_contracts()
  global _typed_binding_declarations_seen, _typed_array_syntax_seen
  _typed_binding_declarations_seen = true
  _typed_array_syntax_seen = true
  return
end function

/// Apply contracts to variables scoped to a module initializer block.
/// @internal
function apply_module_binding_contracts(program)
  return _binding_walk(program, [[void]], [void], void, false, true)
end function

/// Parse or represent lang lower async in the MiniLang front end.
/// @internal
function _lang_lower_async(fn)
  /// Current language needs async pool used by this routine.
  /// @internal
  global _language_needs_async_pool, _language_async_pool_name
  impl_name = _lang_fresh("async_impl")
  entry_name = _lang_fresh("async_entry")
  arg_name = _lang_fresh("async_args")
  _language_needs_async_pool = true
  // The wrapper has already packed a variadic tail, so the implementation ABI
  // is fixed even when the public declaration was variadic.
  impl = _new_function_node(impl_name, fn.params, fn.body, false, false, false, fn.param_types, fn.param_optional, [], -1, fn.return_type, fn.return_optional, false, false, t.ast_pos(fn), t.ast_filename(fn))
  forwarded = []
  if len(fn.params) > 0 then
    for i = 0 to len(fn.params) - 1
      forwarded = forwarded + [Index("Index", _lang_var(arg_name, fn), _lang_num(i, fn), t.ast_pos(fn), "__ml_generated__")]
    end for
  end if
  entry_call = Call("Call", _lang_var(impl_name, fn), forwarded, [], t.ast_pos(fn), "__ml_generated__")
  entry = _new_function_node(entry_name, [arg_name], [Return("Return", entry_call, t.ast_pos(fn), "__ml_generated__")], false, false, false, [], [], [], -1, 0, false, false, false, t.ast_pos(fn), t.ast_filename(fn))
  packed_items = []
  if len(fn.params) > 0 then
    for i = 0 to len(fn.params) - 1
      packed_items = packed_items + [_lang_var(fn.params[i], fn)]
    end for
  end if
  packed = ArrayLit("ArrayLit", packed_items, false, t.ast_pos(fn), "__ml_generated__")
  submit_member = Member("Member", _lang_var(_language_async_pool_name, fn), "Submit", t.ast_pos(fn), "__ml_generated__")
  submit_call = Call("Call", submit_member, [_lang_var(entry_name, fn), packed], [], t.ast_pos(fn), "__ml_generated__")
  wrapper_body = [Return("Return", submit_call, t.ast_pos(fn), "__ml_generated__")]
  // The public async function returns a job handle. Its declared return type
  // still describes the value produced by await, not the wrapper itself.
  wrapper = _new_function_node(fn.name, fn.params, wrapper_body, fn.is_static, false, false, fn.param_types, fn.param_optional, fn.param_defaults, fn.variadic_index, 0, false, false, false, t.ast_pos(fn), t.ast_filename(fn))
  return [impl, entry, wrapper]
end function

/// Parse or represent lang await helper in the MiniLang front end.
/// @internal
function _lang_await_helper()
  /// Current language await pos used by this routine.
  /// @internal
  global _language_await_pos, _language_await_file
  // This global helper precedes the merged modules. It must not belong to an
  // importing user's file, whose package directive still has to come first.
  node = _new_function_node("__ml_await", ["value"], [], false, false, false, [], [], [], -1, 0, false, false, false, 0, "__ml_generated__")
  value = _lang_var("value", node)
  cond = t.ast_bin_new(_lang_call("typeof", [value], node), "==", t.ast_leaf_new("Str", "thread", 0, "__ml_generated__"), 0, "__ml_generated__")
  is_job = IsType("IsType", value, "std.concurrent.thread_pool.ThreadPoolJob", false, 0, "__ml_generated__")
  join_call = ExprStmt("ExprStmt", Call("Call", Member("Member", value, "Join", 0, "__ml_generated__"), [], [], 0, "__ml_generated__"), 0, "__ml_generated__")
  result_call = Call("Call", Member("Member", value, "Result", 0, "__ml_generated__"), [], [], 0, "__ml_generated__")
  wait_job = ExprStmt("ExprStmt", Call("Call", Member("Member", value, "Wait", 0, "__ml_generated__"), [], [], 0, "__ml_generated__"), 0, "__ml_generated__")
  job_result = Call("Call", Member("Member", value, "GetResult", 0, "__ml_generated__"), [], [], 0, "__ml_generated__")
  node.body = [If("If", cond, [join_call, Return("Return", result_call, 0, "__ml_generated__")], [], [], 0, "__ml_generated__"), If("If", is_job, [wait_job, Return("Return", job_result, 0, "__ml_generated__")], [], [], 0, "__ml_generated__"), Return("Return", value, 0, "__ml_generated__")]
  return node
end function

/// Parse or represent lang select helper in the MiniLang front end.
/// @internal
function _lang_select_helper()
  /// Current language select pos used by this routine.
  /// @internal
  global _language_select_pos, _language_select_file
  node = _new_function_node("__ml_select", ["handles"], [], false, false, false, [], [], [], -1, 0, false, false, false, 0, "__ml_generated__")
  handles = _lang_var("handles", node)
  idx = _lang_var("__ml_select_i", node)
  handle = _lang_var("__ml_select_handle", node)
  valid = t.ast_bin_new(_lang_call("typeof", [handles], node), "==", t.ast_leaf_new("Str", "array", 0, "__ml_generated__"), 0, "__ml_generated__")
  nonempty = t.ast_bin_new(_lang_call("len", [handles], node), ">", _lang_num(0, node), 0, "__ml_generated__")
  both = t.ast_bin_new(valid, "and", nonempty, 0, "__ml_generated__")
  invalid = Unary("Unary", "not", both, 0, "__ml_generated__")
  assign_handle = Assign("Assign", "__ml_select_handle", Index("Index", handles, idx, 0, "__ml_generated__"), 0, false, 0, "__ml_generated__")
  is_thread = t.ast_bin_new(_lang_call("typeof", [handle], node), "==", t.ast_leaf_new("Str", "thread", 0, "__ml_generated__"), 0, "__ml_generated__")
  is_job = IsType("IsType", handle, "std.concurrent.thread_pool.ThreadPoolJob", false, 0, "__ml_generated__")
  valid_handle = t.ast_bin_new(is_thread, "or", is_job, 0, "__ml_generated__")
  invalid_handle = Unary("Unary", "not", valid_handle, 0, "__ml_generated__")
  alive_call = Call("Call", Member("Member", handle, "IsAlive", 0, "__ml_generated__"), [], [], 0, "__ml_generated__")
  completed_thread = t.ast_bin_new(is_thread, "and", Unary("Unary", "not", alive_call, 0, "__ml_generated__"), 0, "__ml_generated__")
  done_call = Call("Call", Member("Member", handle, "IsDone", 0, "__ml_generated__"), [], [], 0, "__ml_generated__")
  completed_job = t.ast_bin_new(is_job, "and", done_call, 0, "__ml_generated__")
  completed = t.ast_bin_new(completed_thread, "or", completed_job, 0, "__ml_generated__")
  check_loop = For("For", "__ml_select_i", _lang_num(0, node), t.ast_bin_new(_lang_call("len", [handles], node), "-", _lang_num(1, node), 0, "__ml_generated__"), [assign_handle, If("If", invalid_handle, [Return("Return", idx, 0, "__ml_generated__")], [], [], 0, "__ml_generated__"), If("If", completed, [Return("Return", idx, 0, "__ml_generated__")], [], [], 0, "__ml_generated__")], 0, "__ml_generated__")
  sleep_call = ExprStmt("ExprStmt", _lang_call("threadSleep", [_lang_num(1, node)], node), 0, "__ml_generated__")
  wait_loop = While("While", t.ast_leaf_new("Bool", true, 0, "__ml_generated__"), [check_loop, sleep_call], 0, "__ml_generated__")
  node.body = [If("If", invalid, [Return("Return", _lang_num(-1, node), 0, "__ml_generated__")], [], [], 0, "__ml_generated__"), wait_loop, Return("Return", _lang_num(-1, node), 0, "__ml_generated__")]
  return node
end function

/// Parse or represent lang lower stmt in the MiniLang front end.
/// @internal
function _lang_lower_stmt(st, function_depth)
  /// Base class currently being lowered for super calls.
  /// @internal
  global _language_current_base, _language_current_class, _language_current_receiver_types
  kind = t.ast_kind(st)
  prelude = []
  if kind == "NamespaceDef" then
    st.body = _lang_lower_block(st.body, function_depth)
  else if kind == "FunctionDef" then
    saved_function_receivers = _language_current_receiver_types
    if _language_has_method_overloads then _language_current_receiver_types = _lang_method_receivers(st, st.name, false) end if
    // Source functions received parameter guards during parsing. The Python
    // front end appends synthetic class factories after that pass, so their
    // field and initializer guards are the only checks in either compiler.
    if not s.startsWith(st.name, "__ml_ctor$") then st = _lang_apply_contracts(st) end if
    if typeof(st.param_defaults) == "array" and len(st.param_defaults) > 0 then
      for i = 0 to len(st.param_defaults) - 1
        if typeof(st.param_defaults[i]) != "void" then
          lowered_default = _lang_lower_expr(st.param_defaults[i], prelude)
          st.param_defaults[i] = lowered_default[0]
          prelude = lowered_default[1]
        end if
      end for
    end if
    st.body = _lang_lower_block(st.body, function_depth + 1)
    _language_current_receiver_types = saved_function_receivers
    if st.is_iterator then
      if st.is_iterator == 2 then st = _lang_lower_lazy_iterator(st) else st = _lang_lower_iterator(st) end if
    end if
    if st.is_async then
      if function_depth > 0 then _lang_fail("async functions must be declared at module or namespace scope") return [st] end if
      return prelude + _lang_lower_async(st)
    end if
  else if kind == "StructDef" then
    saved_base = _language_current_base
    saved_class = _language_current_class
    saved_receivers = _language_current_receiver_types
    _language_current_base = st.base
    _language_current_class = st.qualified_name
    if typeof(st.methods) == "array" and len(st.methods) > 0 then
      for i = 0 to len(st.methods) - 1
        method = _lang_apply_contracts(st.methods[i])
        _language_current_receiver_types = _lang_method_receivers(method, st.qualified_name)
        if typeof(method.param_defaults) == "array" and len(method.param_defaults) > 0 then
          for j = 0 to len(method.param_defaults) - 1
            if typeof(method.param_defaults[j]) != "void" then
              lowered_default = _lang_lower_expr(method.param_defaults[j], prelude)
              method.param_defaults[j] = lowered_default[0]
              prelude = lowered_default[1]
            end if
          end for
        end if
        method.body = _lang_lower_block(method.body, function_depth + 1)
        if method.is_iterator then
          if method.is_iterator == 2 then method = _lang_lower_lazy_iterator(method) else method = _lang_lower_iterator(method) end if
        end if
        st.methods[i] = method
      end for
    end if
    _language_current_base = saved_base
    _language_current_class = saved_class
    _language_current_receiver_types = saved_receivers
  else if kind == "If" then
    lowered = _lang_lower_expr(st.cond, prelude)
    st.cond = lowered[0]
    prelude = lowered[1]
    st.then_body = _lang_lower_block(st.then_body, function_depth)
    if len(st.elifs) > 0 then
      for i = 0 to len(st.elifs) - 1
        pair = st.elifs[i]
        lowered = _lang_lower_expr(pair[0], prelude)
        pair[0] = lowered[0]
        prelude = lowered[1]
        pair[1] = _lang_lower_block(pair[1], function_depth)
        st.elifs[i] = pair
      end for
    end if
    st.else_body = _lang_lower_block(st.else_body, function_depth)
  else if kind == "While" or kind == "DoWhile" then
    lowered = _lang_lower_expr(st.cond, prelude)
    st.cond = lowered[0]
    prelude = lowered[1]
    st.body = _lang_lower_block(st.body, function_depth)
  else if kind == "For" then
    lowered = _lang_lower_expr(st.start, prelude)
    st.start = lowered[0]
    lowered2 = _lang_lower_expr(st.end_expr, lowered[1])
    st.end_expr = lowered2[0]
    prelude = lowered2[1]
    st.body = _lang_lower_block(st.body, function_depth)
  else if kind == "ForEach" then
    lowered = _lang_lower_expr(st.iterable, prelude)
    st.iterable = lowered[0]
    prelude = lowered[1]
    st.body = _lang_lower_block(st.body, function_depth)
  else if kind == "SynchronizedBlock" then
    lowered = _lang_lower_expr(st.lock, prelude)
    st.lock = lowered[0]
    prelude = lowered[1]
    st.body = _lang_lower_block(st.body, function_depth)
  else if kind == "Switch" then
    lowered = _lang_lower_expr(st.expr, prelude)
    st.expr = lowered[0]
    prelude = lowered[1]
    if len(st.cases) > 0 then
      for i = 0 to len(st.cases) - 1
        cs = st.cases[i]
        if len(cs.values) > 0 then
          for j = 0 to len(cs.values) - 1
            lowered = _lang_lower_expr(cs.values[j], prelude)
            cs.values[j] = lowered[0]
            prelude = lowered[1]
          end for
        end if
        if typeof(cs.range_start) != "void" and cs.range_start != 0 then
          lowered = _lang_lower_expr(cs.range_start, prelude)
          cs.range_start = lowered[0]
          prelude = lowered[1]
          lowered = _lang_lower_expr(cs.range_end, prelude)
          cs.range_end = lowered[0]
          prelude = lowered[1]
        end if
        cs.body = _lang_lower_block(cs.body, function_depth)
        st.cases[i] = cs
      end for
    end if
    st.default_body = _lang_lower_block(st.default_body, function_depth)
  else
    if kind == "SetMember" then
      if t.ast_kind(st.obj) == "Var" then
        receiver_type = _lang_receiver_type(t.ast_name(st.obj))
        if receiver_type != "" then st.field = _lang_access_typed_name(_language_current_class, receiver_type, st.field) end if
      end if
      lowered = _lang_lower_expr(st.obj, prelude)
      st.obj = lowered[0]
      prelude = lowered[1]
    end if
    if kind == "Assign" or kind == "SynchronizedDecl" or kind == "ConstDecl" or kind == "Print" or kind == "ExprStmt" or kind == "Return" or kind == "Yield" or kind == "Defer" or kind == "SetMember" or kind == "SetIndex" then
      expr_value = st.expr
      if typeof(expr_value) != "void" and expr_value != 0 then
        lowered = _lang_lower_expr(expr_value, prelude)
        st.expr = lowered[0]
        prelude = lowered[1]
      end if
    end if
    if kind == "SetIndex" then
      lowered = _lang_lower_expr(st.target, prelude)
      st.target = lowered[0]
      lowered2 = _lang_lower_expr(st.index, lowered[1])
      st.index = lowered2[0]
      prelude = lowered2[1]
    end if
  end if
  return prelude + [st]
end function

/// Parse or represent lang lower block in the MiniLang front end.
/// @internal
function _lang_lower_block(body, function_depth)
  if typeof(body) != "array" or len(body) <= 0 then return [] end if
  chunks = []
  tail = []
  for i = 0 to len(body) - 1
    items = _lang_lower_stmt(body[i], function_depth)
    if len(items) > 0 then
      for j = 0 to len(items) - 1
        app = _chunked_push(chunks, tail, items[j], 64)
        chunks = app[0]
        tail = app[1]
      end for
    end if
  end for
  return _chunked_finish(chunks, tail)
end function

/// Track language interfaces compiler state.
_language_interfaces = []
/// Track language structs compiler state.
_language_structs = []
/// Names of classes whose inheritance has been resolved.
_language_expanded_classes = []
/// Base class for the method currently passing through expression lowering.
_language_current_base = void
_language_current_class = void
_language_current_receiver_types = []
_language_has_method_overloads = false
/// Import aliases used while resolving class and interface declarations.
_language_import_aliases = []

/// Membership helper for declaration names.
/// @internal
function _lang_arr_has(items, wanted)
  if typeof(items) != "array" or len(items) <= 0 then return false end if
  for i = 0 to len(items) - 1
    if items[i] == wanted then return true end if
  end for
  return false
end function

/// Parse or represent lang collect contracts in the MiniLang front end.
/// @internal
function _lang_collect_contracts(body, prefix, packages = void, nested = false)
  /// Current language interfaces used by this routine.
  /// @internal
  global _language_interfaces, _language_structs
  if typeof(body) != "array" or len(body) <= 0 then return end if
  if typeof(packages) == "void" then
    packages = t.fastmap_new(32)
    for pi = 0 to len(body) - 1
      declaration = body[pi]
      if t.ast_kind(declaration) == "NamespaceDecl" then
        packages = t.fastmap_set(packages, t.ast_filename(declaration), declaration.name + ".")
      end if
    end for
  end if
  for i = 0 to len(body) - 1
    st = body[i]
    kind = t.ast_kind(st)
    scope = prefix
    if not nested then scope = t.fastmap_get(packages, t.ast_filename(st), "") end if
    if kind == "NamespaceDef" then
      _lang_collect_contracts(st.body, scope + st.name + ".", packages, true)
    else if kind == "InterfaceDef" then
      _language_interfaces = _language_interfaces + [[scope + st.name, st]]
    else if kind == "StructDef" then
      st.qualified_name = scope + st.name
      _language_structs = _language_structs + [[scope + st.name, scope, st]]
    end if
  end for
end function

/// Resolve declaration aliases with the same bounded expansion as codegen.
/// @internal
function _lang_resolve_import_alias(name)
  if typeof(name) != "string" or len(_language_import_aliases) <= 0 then return name end if
  for step = 0 to 7
    dot = s.indexOf(name, ".", 0)
    if typeof(dot) != "int" or dot < 0 then break end if
    first = s.substr(name, 0, dot)
    target = ""
    for ai = 0 to len(_language_import_aliases) - 1
      alias = _language_import_aliases[ai]
      if alias.key == first then target = alias.value break end if
    end for
    if target == "" then break end if
    name = target + s.substr(name, dot, len(name) - dot)
  end for
  return name
end function

/// Find a class or struct declaration using the same namespace preference as interfaces.
/// @internal
function _lang_find_struct_item(raw_name, prefix)
  raw_name = _lang_resolve_import_alias(raw_name)
  local_name = prefix + raw_name
  unique = void
  if len(_language_structs) <= 0 then return void end if
  for i = 0 to len(_language_structs) - 1
    if _language_structs[i][0] == local_name then return _language_structs[i] end if
  end for
  for i = 0 to len(_language_structs) - 1
    if _language_structs[i][0] == raw_name then return _language_structs[i] end if
  end for
  for i = 0 to len(_language_structs) - 1
    item = _language_structs[i]
    full = item[0]
    last_dot = s.lastIndexOf(full, ".")
    simple = full
    if typeof(last_dot) == "int" and last_dot >= 0 then simple = s.substr(full, last_dot + 1, len(full) - last_dot - 1) end if
    if simple == raw_name then
      if typeof(unique) != "void" then return void end if
      unique = item
    end if
  end for
  return unique
end function

/// Find an effective method in a class hierarchy.
/// @internal
function _lang_class_find_method(qname, method_name)
  item = _lang_find_struct_item(qname, "")
  if typeof(item) == "void" then return void end if
  st = item[2]
  if typeof(st.methods) == "array" and len(st.methods) > 0 then
    for i = 0 to len(st.methods) - 1
      if st.methods[i].name == method_name then return st.methods[i] end if
    end for
  end if
  if typeof(st.base) == "string" and st.base != "" then return _lang_class_find_method(st.base, method_name) end if
  return void
end function

/// Return the class that originally declared an effective method.
/// @internal
function _lang_class_find_method_owner(qname, method_name)
  item = _lang_find_struct_item(qname, "")
  if typeof(item) == "void" then return void end if
  st = item[2]
  if typeof(st.methods) == "array" and len(st.methods) > 0 then
    for i = 0 to len(st.methods) - 1
      if st.methods[i].name == method_name then return item[0] end if
    end for
  end if
  if typeof(st.base) == "string" and st.base != "" then return _lang_class_find_method_owner(st.base, method_name) end if
  return void
end function

/// Lookup source visibility for a method declared by this class.
/// @internal
function _lang_class_method_visibility(st, name)
  pairs = st.method_visibility
  if typeof(pairs) == "array" and len(pairs) > 0 then
    for i = 0 to len(pairs) - 1
      if pairs[i][0] == name then return pairs[i][1] end if
    end for
  end if
  return "public"
end function

/// Physical dispatch name used for a source method.
/// @internal
function _lang_class_method_hidden(st, name)
  pairs = st.method_hidden_names
  if typeof(pairs) == "array" and len(pairs) > 0 then
    for i = 0 to len(pairs) - 1
      if pairs[i][0] == name then return pairs[i][1] end if
    end for
  end if
  return name
end function

/// Map member access from a class body to its hidden physical name.
/// @internal
function _lang_access_name(qname, raw)
  if typeof(qname) != "string" or qname == "" then return raw end if
  item = _lang_find_struct_item(qname, "")
  if typeof(item) == "void" then return raw end if
  st = item[2]
  if typeof(st.fields) == "array" and len(st.fields) > 0 then
    for i = 0 to len(st.fields) - 1
      if st.fields[i] != raw then continue end if
      vis = "public"
      owner = qname
      if i < len(st.field_visibility) then vis = st.field_visibility[i] end if
      if i < len(st.field_owners) then owner = st.field_owners[i] end if
      if vis == "private" and owner != qname then return raw end if
      if vis != "public" then return "__ml_hidden$" + owner + "$" + raw end if
      return raw
    end for
  end if
  owner = _lang_class_find_method_owner(qname, raw)
  if typeof(owner) != "string" or owner == "" then return raw end if
  owner_item = _lang_find_struct_item(owner, "")
  if typeof(owner_item) == "void" then return raw end if
  vis = _lang_class_method_visibility(owner_item[2], raw)
  if vis == "private" and owner != qname then return raw end if
  return _lang_class_method_hidden(owner_item[2], raw)
end function

/// Resolve a source class name using the current namespace.
/// @internal
function _lang_resolve_class_type(raw, current)
  if typeof(raw) != "string" or raw == "" then return "" end if
  prefix = ""
  if typeof(current) == "string" then
    last_dot = s.lastIndexOf(current, ".")
    if typeof(last_dot) == "int" and last_dot >= 0 then prefix = s.substr(current, 0, last_dot + 1) end if
  end if
  item = _lang_find_struct_item(raw, prefix)
  if typeof(item) == "void" or item[2].is_class != true then return "" end if
  return item[0]
end function

/// Lookup a statically known instance receiver in the current method.
/// @internal
function _lang_receiver_get(pairs, name)
  if typeof(pairs) != "array" or len(pairs) <= 0 then return "" end if
  for i = 0 to len(pairs) - 1
    if pairs[i][0] == name then return pairs[i][1] end if
  end for
  return ""
end function
/// @internal
function _lang_receiver_type(name)
  return _lang_receiver_get(_language_current_receiver_types, name)
end function

/// Record a receiver type without creating duplicate names.
/// @internal
function _lang_receiver_set(pairs, name, qname)
  if len(pairs) > 0 then
    for i = 0 to len(pairs) - 1
      if pairs[i][0] == name then pairs[i] = [name, qname] return pairs end if
    end for
  end if
  return pairs + [[name, qname]]
end function

/// Collect writes to method locals so aliases are accepted only when stable.
/// @internal
function _lang_method_writes(body)
  writes = []
  if typeof(body) != "array" or len(body) <= 0 then return writes end if
  for i = 0 to len(body) - 1
    st = body[i]
    kind = t.ast_kind(st)
    if kind == "FunctionDef" then continue end if
    if kind == "Assign" then writes = writes + [[st.name, st.expr, st.declared_type]] end if
    nested = try(st.body)
    if typeof(nested) == "array" then writes = writes + _lang_method_writes(nested) end if
    nested = try(st.then_body)
    if typeof(nested) == "array" then writes = writes + _lang_method_writes(nested) end if
    nested = try(st.else_body)
    if typeof(nested) == "array" then writes = writes + _lang_method_writes(nested) end if
    branches = try(st.elifs)
    if typeof(branches) == "array" and len(branches) > 0 then
      for bi = 0 to len(branches) - 1
        writes = writes + _lang_method_writes(branches[bi][1])
      end for
    end if
  end for
  return writes
end function

/// Infer stable class references from method parameters and local aliases.
/// @internal
function _lang_method_receivers(method, current, has_this = true)
  known = []
  if has_this then known = [["this", current]] end if
  writes = _lang_method_writes(method.body)
  if len(method.params) > 0 then
    for pi = 0 to len(method.params) - 1
      name = method.params[pi]
      changed = false
      if len(writes) > 0 then
        for wi = 0 to len(writes) - 1
          if writes[wi][0] == name then changed = true break end if
        end for
      end if
      if changed then continue end if
      declared = void
      if pi < len(method.param_types) then declared = method.param_types[pi] end if
      qname = _lang_resolve_class_type(declared, current)
      if qname != "" then known = _lang_receiver_set(known, name, qname) end if
    end for
  end if
  if len(writes) > 0 then
    for pass = 0 to len(writes) - 1
      for wi = 0 to len(writes) - 1
        entry = writes[wi]
        name = entry[0]
        count = 0
        for ci = 0 to len(writes) - 1
          if writes[ci][0] == name then count = count + 1 end if
        end for
        if count != 1 then continue end if
        qname = _lang_resolve_class_type(entry[2], current)
        if qname == "" and t.ast_kind(entry[1]) == "Var" then qname = _lang_receiver_get(known, t.ast_name(entry[1])) end if
        if qname == "" and t.ast_kind(entry[1]) == "Call" then qname = _lang_resolve_class_type(_lang_member_qname(entry[1].callee), current) end if
        if qname != "" then known = _lang_receiver_set(known, name, qname) end if
      end for
    end for
  end if
  return known
end function

/// Resolve nonpublic access against the declaring class and its ancestors.
/// @internal
function _lang_access_typed_name(current, receiver, raw)
  item = _lang_find_struct_item(receiver, "")
  if typeof(item) == "void" then return raw end if
  st = item[2]
  owner = ""
  owner_item = void
  vis = "public"
  if typeof(st.fields) == "array" and len(st.fields) > 0 then
    for fi = 0 to len(st.fields) - 1
      if st.fields[fi] != raw then continue end if
      owner = receiver
      if fi < len(st.field_owners) then owner = st.field_owners[fi] end if
      if fi < len(st.field_visibility) then vis = st.field_visibility[fi] end if
      break
    end for
  end if
  method_member = false
  if owner == "" then
    owner = _lang_class_find_method_owner(receiver, raw)
    if typeof(owner) != "string" or owner == "" then return raw end if
    owner_item = _lang_find_struct_item(owner, "")
    if typeof(owner_item) == "void" then return raw end if
    vis = _lang_class_method_visibility(owner_item[2], raw)
    method_member = true
  end if
  if vis == "private" and current != owner then
    _lang_fail("Member '" + raw + "' is private in " + owner)
    return raw
  end if
  if vis == "protected" and current != owner then
    current_item = _lang_find_struct_item(current, "")
    if typeof(current_item) == "void" or not _lang_arr_has(current_item[2]._class_ancestors, owner) then
      _lang_fail("Member '" + raw + "' is protected in " + owner)
      return raw
    end if
  end if
  if method_member then return _lang_class_method_hidden(owner_item[2], raw) end if
  if vis == "public" then return raw end if
  return "__ml_hidden$" + owner + "$" + raw
end function

/// Read a qualified class name from a member chain.
/// @internal
function _lang_member_qname(expr)
  kind = t.ast_kind(expr)
  if kind == "Var" then return t.ast_name(expr) end if
  if kind == "Member" then
    prefix = _lang_member_qname(expr.target)
    if typeof(prefix) == "string" and prefix != "" then return prefix + "." + expr.name end if
  end if
  return ""
end function

/// Resolve a private or protected static call made from its declaring class.
/// @internal
function _lang_static_access_name(qname, receiver, raw)
  target = _lang_resolve_class_type(receiver, qname)
  if target == "" then return raw end if
  method = _lang_class_find_method(target, raw)
  if typeof(method) == "void" or method.is_static != true then return raw end if
  current = ""
  if typeof(qname) == "string" then current = qname end if
  return _lang_access_typed_name(current, target, raw)
end function

/// Normalize a super call against the inherited source signature.
/// @internal
function _lang_normalize_super_args(expr, method)
  supplied = expr.args
  if typeof(supplied) != "array" then supplied = [] end if
  names = expr.arg_names
  if typeof(names) != "array" then names = [] end if
  params = method.params
  defaults = method.param_defaults
  variadic = method.variadic_index
  if typeof(variadic) != "int" then variadic = -1 end if
  fixed = len(params)
  if variadic >= 0 then fixed = variadic end if
  slots = array(fixed, void)
  extras = []
  next_pos = 0
  if len(supplied) > 0 then
    for i = 0 to len(supplied) - 1
      name = void
      if i < len(names) then name = names[i] end if
      if typeof(name) != "string" then
        while next_pos < fixed and typeof(slots[next_pos]) != "void"
          next_pos = next_pos + 1
        end while
        if next_pos < fixed then
          slots[next_pos] = supplied[i]
          next_pos = next_pos + 1
        else if variadic >= 0 then
          extras = extras + [supplied[i]]
        else
          return [false, [], "Too many arguments for super." + method.name]
        end if
      else
        index = -1
        if len(params) > 0 then
          for j = 0 to len(params) - 1
            if params[j] == name then index = j break end if
          end for
        end if
        if index < 0 then return [false, [], "Unknown named argument '" + name + "' for super." + method.name] end if
        if index == variadic then return [false, [], "Variadic parameter '" + name + "' cannot be supplied by name"] end if
        if typeof(slots[index]) != "void" then return [false, [], "Argument '" + name + "' was supplied more than once"] end if
        slots[index] = supplied[i]
      end if
    end for
  end if
  if fixed > 0 then
    for i = 0 to fixed - 1
      if typeof(slots[i]) == "void" then
        default_value = void
        if typeof(defaults) == "array" and i < len(defaults) then default_value = defaults[i] end if
        if typeof(default_value) == "void" then return [false, [], "Missing required argument '" + params[i] + "' for super." + method.name] end if
        slots[i] = default_value
      end if
    end for
  end if
  if variadic >= 0 then slots = slots + [ArrayLit("ArrayLit", extras, false, 0, "__ml_generated__")] end if
  return [true, slots, ""]
end function

/// Resolve a class before contracts are checked and ordinary structs are collected.
/// @internal
function _lang_expand_class(item, visiting)
  /// Resolved class names for this compilation.
  /// @internal
  global _language_expanded_classes
  qname = item[0]
  st = item[2]
  if _lang_arr_has(_language_expanded_classes, qname) then return "" end if
  if _lang_arr_has(visiting, qname) then return "Cyclic class inheritance involving " + qname end if
  if typeof(st.base) != "string" or st.base == "" then
    if typeof(st.override_methods) == "array" and len(st.override_methods) > 0 then return "Method '" + st.override_methods[0] + "' has no base method to override" end if
    chain_error = _prepare_constructor_chains(st, qname, void)
    if chain_error != "" then return chain_error end if
    st._class_ancestors = []
    st.field_owners = array(len(st.fields), qname)
    st.method_hidden_names = []
    if typeof(st.methods) == "array" and len(st.methods) > 0 then
      for mi = 0 to len(st.methods) - 1
        raw = st.methods[mi].name
        vis = _lang_class_method_visibility(st, raw)
        hidden = raw
        if vis != "public" then hidden = "__ml_hidden$" + qname + "$" + raw end if
        st.method_hidden_names = st.method_hidden_names + [[raw, hidden]]
      end for
    end if
    _language_expanded_classes = _language_expanded_classes + [qname]
    return ""
  end if
  base_item = _lang_find_struct_item(st.base, item[1])
  if typeof(base_item) == "void" then return "Unknown or ambiguous base class '" + st.base + "' for " + qname end if
  base = base_item[2]
  if base.is_class != true then return "'" + base_item[0] + "' is not a class" end if
  if st.is_binary == true or base.is_binary == true then return "binary classes cannot participate in inheritance" end if
  if base.is_final == true then return "Cannot extend final class '" + base_item[0] + "'" end if
  error_text = _lang_expand_class(base_item, visiting + [qname])
  if error_text != "" then return error_text end if
  st.base = base_item[0]
  chain_error = _prepare_constructor_chains(st, qname, base)
  if chain_error != "" then return chain_error end if
  st._class_ancestors = [base_item[0]] + base._class_ancestors
  if typeof(st.fields) == "array" and len(st.fields) > 0 then
    for i = 0 to len(st.fields) - 1
      if _lang_arr_has(base.fields, st.fields[i]) then return "Field '" + st.fields[i] + "' already exists in base class " + base_item[0] end if
    end for
  end if
  if typeof(st.methods) == "array" and len(st.methods) > 0 then
    for i = 0 to len(st.methods) - 1
      method = st.methods[i]
      inherited = _lang_class_find_method(base_item[0], method.name)
      inherited_owner = _lang_class_find_method_owner(base_item[0], method.name)
      overridden = _lang_arr_has(st.override_methods, method.name)
      if typeof(inherited) != "void" and inherited.is_static and method.is_static and (s.startsWith(method.name, "__ml_method$") or s.startsWith(method.name, "__ml_overload$")) then continue end if
      if typeof(inherited_owner) == "string" and inherited_owner != "" then
        inherited_item = _lang_find_struct_item(inherited_owner, "")
        if typeof(inherited_item) != "void" and _lang_class_method_visibility(inherited_item[2], method.name) == "private" then return "Cannot override private method '" + method.name + "'" end if
        if typeof(inherited_item) != "void" and _lang_arr_has(inherited_item[2].final_methods, method.name) then return "Cannot override final method '" + method.name + "'" end if
        if typeof(inherited_item) != "void" and _lang_class_method_visibility(st, method.name) != _lang_class_method_visibility(inherited_item[2], method.name) then return "Override of '" + method.name + "' must preserve visibility" end if
      end if
      if typeof(inherited) == "void" and overridden then return "Method '" + method.name + "' has no base method to override" end if
      if typeof(inherited) != "void" and not overridden then return "Method '" + method.name + "' overrides a base method; add 'override'" end if
      if typeof(inherited) != "void" and overridden then
        if method.is_static or inherited.is_static or not _lang_interface_signature_matches(inherited, method) then return "Incompatible override of '" + method.name + "'" end if
      end if
    end for
  end if
  st.fields = base.fields + st.fields
  st.field_owners = base.field_owners + array(len(st.fields) - len(base.fields), qname)
  st.field_types = base.field_types + st.field_types
  st.field_optional = base.field_optional + st.field_optional
  st.field_defaults = base.field_defaults + st.field_defaults
  st.field_visibility = base.field_visibility + st.field_visibility
  st.interfaces = base.interfaces + st.interfaces
  st.method_hidden_names = []
  if typeof(st.methods) == "array" and len(st.methods) > 0 then
    for mi = 0 to len(st.methods) - 1
      raw = st.methods[mi].name
      vis = _lang_class_method_visibility(st, raw)
      hidden = raw
      inherited_owner = _lang_class_find_method_owner(base_item[0], raw)
      if typeof(inherited_owner) == "string" and inherited_owner != "" then
        inherited_item = _lang_find_struct_item(inherited_owner, "")
        if typeof(inherited_item) != "void" then hidden = _lang_class_method_hidden(inherited_item[2], raw) end if
      else if vis != "public" then
        hidden = "__ml_hidden$" + qname + "$" + raw
      end if
      st.method_hidden_names = st.method_hidden_names + [[raw, hidden]]
    end for
  end if
  _language_expanded_classes = _language_expanded_classes + [qname]
  return ""
end function

/// Parameter signatures identify implementation slots independently of return types.
/// @internal
function _overload_signature(method)
  key = ""
  if len(method.params) > 0 then
    for i = 0 to len(method.params) - 1
      ty = method.param_types[i]
      if typeof(ty) != "string" then ty = "" end if
      key = key + "$" + binding_type_key(ty)
      if method.param_optional[i] then key = key + "?" end if
    end for
  end if
  return key
end function

/// Build an arity-specific dispatcher with virtual or base-only calls.
/// @internal
function _method_dispatch(name, methods, arity, direct, origin, static_method)
  eligible = []
  for each entry in methods
    method = entry[1]
    matches = len(method.params) >= arity
    if matches and arity < len(method.params) then
      for j = arity to len(method.params) - 1
        if typeof(method.param_defaults[j]) == "void" then matches = false break end if
      end for
    end if
    mods = method._method_modifiers
    if matches and not (direct and typeof(mods) == "array" and mods[2]) then eligible = eligible + [entry] end if
  end for
  params = []
  args = []
  indices = []
  if arity > 0 then
    for i = 0 to arity - 1
      param = "__ml_arg$" + i
      if len(eligible) > 0 then
        param = eligible[0][1].params[i]
        for each entry in eligible
          if entry[1].params[i] != param then param = "__ml_arg$" + i break end if
        end for
      end if
      params = params + [param]
      args = args + [Var("Var", param, 0, "")]
      indices = indices + [i]
    end for
  end if
  choice = "__ml_method$choice"
  score = "__ml_method$score"
  body = [_ctor_assign(choice, -1), _ctor_assign(score, -65536)]
  cases = []
  i = -1
  for each entry in eligible
    i = i + 1
    method = entry[1]
    cond = t.ast_leaf_new("Bool", true, 0, "")
    for each j in indices
      if typeof(method.param_types[j]) != "string" then continue end if
      ty = binding_type_key(method.param_types[j])
      arg = args[j]
      test = void
      if _is_allowed_type_name(ty) then
        type_call = Call("Call", Var("Var", "typeof", 0, ""), [arg], [], 0, "")
        test = t.ast_bin_new(type_call, "==", t.ast_leaf_new("Str", ty, 0, ""), 0, "")
      else
        test = IsType("IsType", arg, ty, false, 0, "")
      end if
      if method.param_optional[j] then
        empty = t.ast_bin_new(arg, "==", t.ast_leaf_new("VoidLit", 0, 0, ""), 0, "")
        test = t.ast_bin_new(test, "or", empty, 0, "")
      end if
      cond = t.ast_bin_new(cond, "and", test, 0, "")
    end for
    rank = _ctor_rank(method, indices)
    value = t.ast_leaf_new("Num", rank, 0, "")
    previous = Var("Var", score, 0, "")
    better = t.ast_bin_new(value, ">", previous, 0, "")
    tie = t.ast_bin_new(value, "==", previous, 0, "")
    selected = If("If", better, [_ctor_assign(score, rank), _ctor_assign(choice, i)], [[tie, [_ctor_assign(choice, -2)]]], [], 0, "")
    body = body + [If("If", cond, [selected], [], [], 0, "")]
    this_ref = Var("Var", "this", 0, "")
    target = Member("Member", this_ref, method.name, 0, "")
    values = args
    if arity < len(method.params) then
      for j = arity to len(method.params) - 1
        values = values + [method.param_defaults[j]]
      end for
    end if
    if direct or static_method then
      target = Member("Member", Var("Var", entry[0], 0, ""), method.name, 0, "")
      if not static_method then values = [this_ref] + values end if
    end if
    invoke = Return("Return", Call("Call", target, values, [], 0, ""), 0, "")
    at_case = t.ast_bin_new(Var("Var", choice, 0, ""), "==", t.ast_leaf_new("Num", i, 0, ""), 0, "")
    cases = cases + [If("If", at_case, [invoke], [], [], 0, "")]
  end for
  ambiguous = t.ast_bin_new(Var("Var", choice, 0, ""), "==", t.ast_leaf_new("Num", -2, 0, ""), 0, "")
  body = body + cases + [If("If", ambiguous, [_ctor_error("Ambiguous method overload for " + name)], [], [], 0, ""), _ctor_error("No matching method overload for " + name)]
  prefix = "__ml_overload$"
  if direct then prefix = "__ml_super$" end if
  return _new_function_node(prefix + name + "$" + arity, params, body, static_method, false, false, array(arity, void), array(arity, false), array(arity, void), -1, void, false, false, false, origin._pos, origin._filename)
end function

/// Build dispatchers from inherited signature slots, in declaration order.
/// @internal
function _build_overload_family(item, raw, graph, own, cache, static_method)
  owner = item[0]
  st = item[2]
  if t.fastmap_get(cache[0], owner, false) != false then return end if
  base = t.fastmap_get(graph, owner, void)
  methods = []
  base_arities = []
  if typeof(base) == "array" then
    _build_overload_family(base, raw, graph, own, cache, static_method)
    for each entry in t.fastmap_get(cache[0], base[0], [])
      methods = methods + [entry]
    end for
    base_arities = t.fastmap_get(cache[1], base[0], [])
  end if
  for each method in t.fastmap_get(own, owner, [])
    replaced = false
    if len(methods) > 0 then
      for i = 0 to len(methods) - 1
        if methods[i][1].name == method.name then
          methods[i] = [owner, method]
          replaced = true
          break
        end if
      end for
    end if
    if not replaced then methods = methods + [[owner, method]] end if
  end for
  cache[0] = t.fastmap_set(cache[0], owner, methods)
  all_arities = []
  max_arity = 0
  for each entry in methods
    if len(entry[1].params) > max_arity then max_arity = len(entry[1].params) end if
    minimum = 0
    for each default_expr in entry[1].param_defaults
      if typeof(default_expr) == "void" then minimum = minimum + 1 end if
    end for
    for i = minimum to len(entry[1].params)
      if not _lang_arr_has(all_arities, i) then all_arities = all_arities + [i] end if
    end for
  end for
  cache[1] = t.fastmap_set(cache[1], owner, all_arities)
  for arity = 0 to max_arity
    if not _lang_arr_has(all_arities, arity) then continue end if
    modes = [false, true]
    if static_method then modes = [false] end if
    for each direct in modes
      dispatcher = _method_dispatch(raw, methods, arity, direct, st, static_method)
      st.methods = st.methods + [dispatcher]
      if not static_method and _lang_arr_has(base_arities, arity) then st.override_methods = st.override_methods + [dispatcher.name] end if
    end for
  end for
end function

/// Lower overloaded instance methods before ordinary inheritance validation.
/// @internal
function _lang_lower_method_overloads()
  /// @internal
  global _language_structs, _language_has_method_overloads
  graph = t.fastmap_new(32)
  roots = t.fastmap_new(32)
  groups = t.fastmap_new(32)
  order = []
  for each item in _language_structs
    if not item[2].is_class then continue end if
    st = item[2]
    base = void
    if typeof(st.base) == "string" and st.base != "" then base = _lang_find_struct_item(st.base, item[1]) end if
    if typeof(base) == "array" and base[2].is_class then graph = t.fastmap_set(graph, item[0], base) end if
  end for
  for each item in _language_structs
    if not item[2].is_class then continue end if
    root = item[0]
    chain = []
    current = item
    while typeof(current) == "array"
      root = current[0]
      if _lang_arr_has(chain, root) then return "" end if
      chain = chain + [root]
      current = t.fastmap_get(graph, root, void)
    end while
    roots = t.fastmap_set(roots, item[0], root)
    for each method in item[2].methods
      raw = method.name
      if raw == "init" or s.startsWith(raw, "__ml_") or s.startsWith(raw, "__operator_") then continue end if
      key = root + "$" + raw
      group = t.fastmap_get(groups, key, void)
      if typeof(group) == "void" then
        order = order + [[key, root, raw]]
        group = []
      end if
      groups = t.fastmap_set(groups, key, group + [[item, method]])
    end for
  end for
  for each group_info in order
    key = group_info[0]
    root = group_info[1]
    raw = group_info[2]
    group = t.fastmap_get(groups, key, [])
    signatures = []
    introduced = []
    owners = []
    local_duplicate = false
    for each entry in group
      owner = entry[0][0]
      if _lang_arr_has(owners, owner) then local_duplicate = true end if
      owners = owners + [owner]
      method = entry[1]
      sig = _overload_signature(method)
      if not _lang_arr_has(signatures, sig) then signatures = signatures + [sig] end if
      mods = method._method_modifiers
      if (typeof(mods) != "array" or not mods[1]) and not _lang_arr_has(introduced, sig) then introduced = introduced + [sig] end if
    end for
    if not local_duplicate and len(introduced) <= 1 then continue end if
    _language_has_method_overloads = true
    own = t.fastmap_new(8)
    static_method = group[0][1].is_static
    for each entry in group
      item = entry[0]
      owner = item[0]
      st = item[2]
      method = entry[1]
      mods = method._method_modifiers
      if method.is_static != static_method or method.variadic_index >= 0 or (typeof(mods) == "array" and mods[0] != "public") then
        return "Overloaded method '" + raw + "' requires public, fixed parameters and one method kind"
      end if
      methods = t.fastmap_get(own, owner, [])
      if len(methods) == 0 then
        overrides = []
        for each old in st.override_methods
          if old != raw then overrides = overrides + [old] end if
        end for
        st.override_methods = overrides
        abstracts = []
        for each old in st.abstract_methods
          if old != raw then abstracts = abstracts + [old] end if
        end for
        st.abstract_methods = abstracts
        finals = []
        for each old in st.final_methods
          if old != raw then finals = finals + [old] end if
        end for
        st.final_methods = finals
      end if
      sig = _overload_signature(method)
      slot = 0
      while signatures[slot] != sig
        slot = slot + 1
      end while
      unique = "__ml_method$" + raw + "$" + slot
      for each previous in methods
        if previous.name == unique then return "Duplicate overload of method '" + raw + "'" end if
      end for
      method.name = unique
      own = t.fastmap_set(own, owner, methods + [method])
      if typeof(mods) == "array" then
        if mods[1] then st.override_methods = st.override_methods + [unique] end if
        if mods[2] then st.abstract_methods = st.abstract_methods + [unique] end if
        if mods[3] then st.final_methods = st.final_methods + [unique] end if
      end if
    end for
    cache = [t.fastmap_new(8), t.fastmap_new(8)]
    for each item in _language_structs
      if t.fastmap_get(roots, item[0], "") == root then _build_overload_family(item, raw, graph, own, cache, static_method) end if
    end for
  end for
  return ""
end function

/// Resolve all class hierarchies before interface validation and codegen.
/// @internal
function _lang_expand_classes(program)
  /// Collected declarations for this compilation.
  /// @internal
  global _language_interfaces, _language_structs, _language_expanded_classes
  _language_interfaces = []
  _language_structs = []
  _language_expanded_classes = []
  _lang_collect_contracts(program, "")
  if len(_language_structs) <= 0 then return "" end if
  overload_error = _lang_lower_method_overloads()
  if overload_error != "" then return overload_error end if
  for i = 0 to len(_language_structs) - 1
    item = _language_structs[i]
    if item[2].is_class == true then
      error_text = _lang_expand_class(item, [])
      if error_text != "" then return error_text end if
    end if
  end for
  for i = 0 to len(_language_structs) - 1
    item = _language_structs[i]
    st = item[2]
    if st.is_class != true then continue end if
    if st.is_abstract == true and st.is_final == true then return "A class cannot be both abstract and final" end if
    if typeof(st.methods) == "array" and len(st.methods) > 0 then
      for mi = 0 to len(st.methods) - 1
        method = st.methods[mi]
        if _lang_arr_has(st.abstract_methods, method.name) and st.is_abstract != true then return "Abstract method '" + method.name + "' requires an abstract class" end if
        if method.name == "init" then
          if method.variadic_index >= 0 or (typeof(method.return_type) == "string" and method.return_type != "void") or _lang_arr_has(st.abstract_methods, "init") or _lang_class_method_visibility(st, "init") != "public" then
            return "Class initializer init must be public, nonvariadic and return void"
          end if
        end if
      end for
    end if
    if st.is_abstract == true then continue end if
    hierarchy = [item[0]] + st._class_ancestors
    if len(hierarchy) > 0 then
      for hi = 0 to len(hierarchy) - 1
        ancestor_item = _lang_find_struct_item(hierarchy[hi], "")
        if typeof(ancestor_item) == "void" then continue end if
        abstract_names = ancestor_item[2].abstract_methods
        if typeof(abstract_names) != "array" or len(abstract_names) <= 0 then continue end if
        for ai = 0 to len(abstract_names) - 1
          owner = _lang_class_find_method_owner(item[0], abstract_names[ai])
          owner_item = _lang_find_struct_item(owner, "")
          if typeof(owner_item) != "void" and _lang_arr_has(owner_item[2].abstract_methods, abstract_names[ai]) then return "Class " + item[0] + " must implement abstract method '" + abstract_names[ai] + "'" end if
        end for
      end for
    end if
  end for
  return ""
end function

/// Parse or represent lang find interface in the MiniLang front end.
/// @internal
function _lang_find_interface(raw_name, prefix)
  if len(_language_interfaces) <= 0 then return void end if
  raw_name = _lang_resolve_import_alias(raw_name)
  local_name = prefix + raw_name
  unique = void
  for i = 0 to len(_language_interfaces) - 1
    if _language_interfaces[i][0] == local_name then return _language_interfaces[i][1] end if
  end for
  for i = 0 to len(_language_interfaces) - 1
    if _language_interfaces[i][0] == raw_name then return _language_interfaces[i][1] end if
  end for
  for i = 0 to len(_language_interfaces) - 1
    item = _language_interfaces[i]
    full = item[0]
    simple = full
    last_dot = s.lastIndexOf(full, ".")
    if typeof(last_dot) == "int" and last_dot >= 0 then simple = s.substr(full, last_dot + 1, len(full) - last_dot - 1) end if
    if simple == raw_name then
      if typeof(unique) != "void" then return void end if
      unique = item[1]
    end if
  end for
  return unique
end function

/// Resolve an interface reference to its qualified declaration name.
/// @internal
function _lang_interface_qname(raw_name, prefix)
  raw_name = _lang_resolve_import_alias(raw_name)
  local_name = prefix + raw_name
  unique = ""
  if len(_language_interfaces) <= 0 then return "" end if
  for i = 0 to len(_language_interfaces) - 1
    if _language_interfaces[i][0] == local_name then return local_name end if
  end for
  for i = 0 to len(_language_interfaces) - 1
    if _language_interfaces[i][0] == raw_name then return raw_name end if
  end for
  for i = 0 to len(_language_interfaces) - 1
    full = _language_interfaces[i][0]
    simple = full
    last_dot = s.lastIndexOf(full, ".")
    if typeof(last_dot) == "int" and last_dot >= 0 then simple = s.substr(full, last_dot + 1, len(full) - last_dot - 1) end if
    if simple == raw_name then
      if unique != "" then return "" end if
      unique = full
    end if
  end for
  return unique
end function

/// Names retained for runtime interface type checks after declarations are lowered.
function language_interface_names()
  names = []
  if len(_language_interfaces) > 0 then
    for i = 0 to len(_language_interfaces) - 1
      names = names + [_language_interfaces[i][0]]
    end for
  end if
  return names
end function

/// Check whether a late plugin can supply an interface method missing in the host.
/// @param name Method name to look for.
/// @param arity Number of declared parameters the candidate method must accept.
function is_interface_method(name, arity)
  for each entry in _language_interfaces
    for each method in entry[1].methods
      if method.name == name and len(method.params) == arity then return true end if
    end for
  end for
  return false
end function

/// Parse or represent lang interface signature matches in the MiniLang front end.
/// @internal
function _lang_interface_signature_matches(required, actual)
  if try(actual.is_static) == true then return false end if
  if len(actual.params) != len(required.params) or actual.variadic_index != required.variadic_index then return false end if
  count = len(required.params)
  if count > 0 then
    for i = 0 to count - 1
      required_type = void
      actual_type = void
      required_optional = false
      actual_optional = false
      if typeof(required.param_types) == "array" and i < len(required.param_types) then required_type = required.param_types[i] end if
      if typeof(actual.param_types) == "array" and i < len(actual.param_types) then actual_type = actual.param_types[i] end if
      if typeof(required.param_optional) == "array" and i < len(required.param_optional) then required_optional = required.param_optional[i] end if
      if typeof(actual.param_optional) == "array" and i < len(actual.param_optional) then actual_optional = actual.param_optional[i] end if
      if required_type != actual_type or required_optional != actual_optional then return false end if
    end for
  end if
  if try(required.return_type) != try(actual.return_type) then return false end if
  if try(required.return_optional) != try(actual.return_optional) then return false end if
  return true
end function

/// Expand inherited interface requirements and reject cycles or conflicts.
/// @internal
function _lang_expand_interface(qname, path)
  /// Interfaces already flattened in this compilation.
  /// @internal
  global _language_expanded_interfaces
  if _lang_arr_has(_language_expanded_interfaces, qname) then return "" end if
  if _lang_arr_has(path, qname) then return "Cyclic interface inheritance involving " + qname end if
  iface = _lang_find_interface(qname, "")
  if typeof(iface) == "void" then return "Unknown interface '" + qname + "'" end if
  prefix = ""
  last_dot = s.lastIndexOf(qname, ".")
  if typeof(last_dot) == "int" and last_dot >= 0 then prefix = s.substr(qname, 0, last_dot + 1) end if
  merged = []
  ancestors = []
  bases = iface.bases
  if typeof(bases) == "array" and len(bases) > 0 then
    for bi = 0 to len(bases) - 1
      base_name = _lang_interface_qname(bases[bi], prefix)
      if base_name == "" then return "Unknown or ambiguous interface '" + bases[bi] + "'" end if
      error_text = _lang_expand_interface(base_name, path + [qname])
      if error_text != "" then return error_text end if
      base = _lang_find_interface(base_name, "")
      ancestors = ancestors + [base_name] + base.bases
      if len(base.methods) > 0 then
        for mi = 0 to len(base.methods) - 1
          method = base.methods[mi]
          old = void
          if len(merged) > 0 then
            for oi = 0 to len(merged) - 1
              if merged[oi].name == method.name then old = merged[oi] break end if
            end for
          end if
          if typeof(old) != "void" and not _lang_interface_signature_matches(old, method) then return "Conflicting inherited interface method '" + method.name + "'" end if
          if typeof(old) == "void" then merged = merged + [method] end if
        end for
      end if
    end for
  end if
  if len(iface.methods) > 0 then
    for mi = 0 to len(iface.methods) - 1
      method = iface.methods[mi]
      old = void
      old_index = -1
      if len(merged) > 0 then
        for oi = 0 to len(merged) - 1
          if merged[oi].name == method.name then old = merged[oi] old_index = oi break end if
        end for
      end if
      if typeof(old) != "void" and not _lang_interface_signature_matches(old, method) then return "Interface method '" + method.name + "' conflicts with its base signature" end if
      if old_index >= 0 then merged[old_index] = method else merged = merged + [method] end if
    end for
  end if
  iface.methods = merged
  unique_ancestors = []
  if len(ancestors) > 0 then
    for ai = 0 to len(ancestors) - 1
      if not _lang_arr_has(unique_ancestors, ancestors[ai]) then unique_ancestors = unique_ancestors + [ancestors[ai]] end if
    end for
  end if
  iface.bases = unique_ancestors
  _language_expanded_interfaces = _language_expanded_interfaces + [qname]
  return ""
end function

/// Parse or represent lang validate interfaces in the MiniLang front end.
/// @internal
function _lang_validate_interfaces(program)
  /// Current language interfaces used by this routine.
  /// @internal
  global _language_interfaces, _language_structs, _language_expanded_interfaces
  _language_interfaces = []
  _language_structs = []
  _language_expanded_interfaces = []
  _lang_collect_contracts(program, "")
  if len(_language_interfaces) > 0 then
    for ii = 0 to len(_language_interfaces) - 1
      error_text = _lang_expand_interface(_language_interfaces[ii][0], [])
      if error_text != "" then return error_text end if
    end for
  end if
  if len(_language_structs) <= 0 then return "" end if
  for i = 0 to len(_language_structs) - 1
    item = _language_structs[i]
    struct_name = item[0]
    prefix = item[1]
    st = item[2]
    if typeof(st.interfaces) != "array" or len(st.interfaces) <= 0 then continue end if
    resolved_interfaces = []
    for j = 0 to len(st.interfaces) - 1
      raw_name = st.interfaces[j]
      iface = _lang_find_interface(raw_name, prefix)
      if typeof(iface) == "void" then return "Unknown interface '" + raw_name + "' implemented by " + struct_name end if
      resolved_name = _lang_interface_qname(raw_name, prefix)
      if not _lang_arr_has(resolved_interfaces, resolved_name) then resolved_interfaces = resolved_interfaces + [resolved_name] end if
      if len(iface.bases) > 0 then
        for abi = 0 to len(iface.bases) - 1
          if not _lang_arr_has(resolved_interfaces, iface.bases[abi]) then resolved_interfaces = resolved_interfaces + [iface.bases[abi]] end if
        end for
      end if
      if len(iface.methods) <= 0 then continue end if
      for k = 0 to len(iface.methods) - 1
        required = iface.methods[k]
        actual = _lang_class_find_method(struct_name, required.name)
        if typeof(actual) == "void" then
          overload_prefix = "__ml_method$" + required.name + "$"
          declaration = item
          while typeof(declaration) != "void" and typeof(actual) == "void"
            for each candidate in declaration[2].methods
              if s.startsWith(candidate.name, overload_prefix) and _lang_interface_signature_matches(required, candidate) then
                actual = _lang_class_find_method(struct_name, candidate.name)
                break
              end if
            end for
            base = declaration[2].base
            declaration = void
            if typeof(base) == "string" and base != "" then declaration = _lang_find_struct_item(base, "") end if
          end while
        end if
        if typeof(actual) == "void" then return "Struct " + struct_name + " does not implement " + raw_name + "." + required.name end if
        actual_owner = _lang_class_find_method_owner(struct_name, actual.name)
        actual_item = _lang_find_struct_item(actual_owner, "")
        if typeof(actual_item) != "void" and _lang_class_method_visibility(actual_item[2], required.name) != "public" then
          return "Method " + struct_name + "." + actual.name + " has an incompatible interface signature"
        end if
        if _lang_interface_signature_matches(required, actual) == false then
          return "Method " + struct_name + "." + actual.name + " has an incompatible interface signature"
        end if
      end for
    end for
    st.interfaces = resolved_interfaces
  end for
  return ""
end function

/// Hide nonpublic class members after lexical access has been resolved.
/// @internal
function _lang_mangle_classes()
  if len(_language_structs) <= 0 then return end if
  for si = 0 to len(_language_structs) - 1
    item = _language_structs[si]
    st = item[2]
    if st.is_class != true then continue end if
    if typeof(st.fields) == "array" and len(st.fields) > 0 then
      for fi = 0 to len(st.fields) - 1
        vis = "public"
        owner = item[0]
        if fi < len(st.field_visibility) then vis = st.field_visibility[fi] end if
        if fi < len(st.field_owners) then owner = st.field_owners[fi] end if
        if vis != "public" then st.fields[fi] = "__ml_hidden$" + owner + "$" + st.fields[fi] end if
      end for
    end if
    if typeof(st.methods) == "array" and len(st.methods) > 0 then
      for mi = 0 to len(st.methods) - 1
        st.methods[mi].name = _lang_class_method_hidden(st, st.methods[mi].name)
      end for
    end if
    if typeof(st.abstract_methods) == "array" and len(st.abstract_methods) > 0 then
      for ai = 0 to len(st.abstract_methods) - 1
        st.abstract_methods[ai] = _lang_class_method_hidden(st, st.abstract_methods[ai])
      end for
    end if
  end for
end function

/// Keep overloaded constructor bodies distinct in the shared method AST.
/// @internal
function _constructor_name(owner, visibility, index)
  return "__ml_new$" + visibility + "$" + owner + "$" + index
end function

/// Collect only constructors declared on this class, excluding inherited methods.
/// @param st Class declaration whose own constructors are collected.
function named_constructors(st)
  result = []
  for each method in st.methods
    if s.startsWith(method.name, "__ml_new$") then result = result + [method] end if
  end for
  return result
end function

/// Preserve source signatures before codegen hoists methods and inserts this.
/// @param st Class declaration whose constructor signatures are copied.
function constructor_signatures(st)
  result = []
  for each method in named_constructors(st)
    signature = _new_function_node(method.name, method.params, [], false, false, false, method.param_types, method.param_optional, method.param_defaults, -1, void, false, false, false, t.ast_pos(method), t.ast_filename(method))
    result = result + [signature]
  end for
  return result
end function

/// Visibility level required to select the constructor body.
/// @param method Lowered constructor method with its encoded visibility.
function constructor_access(method)
  if s.startsWith(method.name, "__ml_new$private$") then return 2 end if
  if s.startsWith(method.name, "__ml_new$protected$") then return 1 end if
  return 0
end function

/// @internal
function _ctor_literal_type(expr, context)
  kind = t.ast_kind(expr)
  if kind == "Num" then return typeof(t.ast_value(expr)) end if
  if kind == "Str" then return "string" end if
  if kind == "Bool" then return "bool" end if
  if kind == "VoidLit" then return "void" end if
  if kind == "ArrayLit" then return "array" end if
  if kind == "Unary" and (expr.op == "+" or expr.op == "-") then return _ctor_literal_type(expr.right, context) end if
  if kind == "Var" and typeof(context) == "struct" and len(context.params) > 0 then
    for i = 0 to len(context.params) - 1
      if context.params[i] == t.ast_name(expr) then return context.param_types[i] end if
    end for
  end if
  return void
end function

/// Typed parameters beat dynamic ones. Prefer fewer defaults on a tie.
/// @internal
function _ctor_rank(method, indices)
  total = 0
  for each index in indices
    if typeof(method.param_types[index]) == "string" then
      total = total + 2
      if method.param_optional[index] then total = total - 1 end if
    end if
  end for
  return total * 65536 - len(method.params)
end function

/// Match arguments without evaluating them. A void target with no diagnostic
/// requests the fixed-arity runtime dispatcher for dynamic arguments.
/// @param methods Candidate constructor signatures.
/// @param call Constructor call AST with positional and named arguments.
/// @param access Maximum visibility level available to the caller.
/// @param context Optional class context used to resolve the types of member arguments.
function resolve_constructor(methods, call, access, context = void)
  count = 0
  best = -65536
  tied = false
  target = void
  unknown_value = false
  names = call.arg_names
  for each method in methods
    if constructor_access(method) > access or len(call.args) > len(method.params) then continue end if
    indices = []
    matches = true
    if len(call.args) > 0 then
      for i = 0 to len(call.args) - 1
        j = i
        if typeof(names) == "array" and i < len(names) and typeof(names[i]) == "string" then
          j = -1
          for k = 0 to len(method.params) - 1
            if method.params[k] == names[i] then j = k break end if
          end for
        end if
        if j < 0 or _lang_arr_has(indices, j) then matches = false break end if
        indices = indices + [j]
        ty = method.param_types[j]
        actual = _ctor_literal_type(call.args[i], context)
        if typeof(actual) != "string" then
          unknown_value = true
        else if typeof(ty) == "string" and binding_type_key(actual) != binding_type_key(ty) then
          if not ((actual == "void" and method.param_optional[j]) or (actual == "array" and s.startsWith(ty, "array<"))) then
            matches = false
            break
          end if
        end if
      end for
    end if
    if not matches then continue end if
    if len(method.param_defaults) > 0 then
      for i = 0 to len(method.param_defaults) - 1
        if typeof(method.param_defaults[i]) == "void" and not _lang_arr_has(indices, i) then matches = false break end if
      end for
    end if
    if not matches then continue end if
    count = count + 1
    score = _ctor_rank(method, indices)
    if score > best then
      best = score
      target = method
      tied = false
    else if score == best then
      tied = true
    end if
  end for
  if count == 0 then return [void, "No accessible matching constructor"] end if
  if count > 1 and unknown_value and typeof(context) != "struct" then return [void, ""] end if
  if tied then return [void, "Ambiguous constructor"] end if
  return [target, ""]
end function

/// Bind delegation before ordinary super/member resolution. Constructors call
/// another body on the same instance and never allocate a second receiver.
/// @internal
function _prepare_constructor_chains(st, qname, base)
  methods = named_constructors(st)
  parents = []
  if typeof(base) == "struct" then parents = named_constructors(base) end if
  for each method in st.methods
    if method.name != "init" then continue end if
    if len(methods) > 0 then return "Cannot combine init and class-named constructors" end if
    // Legacy initializers must also respect the base constructor's access.
    if len(parents) > 0 then methods = [method] end if
  end for
  if len(methods) == 0 and len(parents) > 0 then
    internal = _constructor_name(st.name, "public", len(st.methods))
    implicit = _new_function_node(internal, [], [], false, false, false, [], [], [], -1, void, false, false, false, t.ast_pos(st), t.ast_filename(st))
    st.methods = st.methods + [implicit]
    methods = [implicit]
  end if
  if len(methods) == 0 then return "" end if
  signatures = []
  edges = []
  for each method in methods
    sig = ""
    if len(method.params) > 0 then
      for i = 0 to len(method.params) - 1
        sig = sig + "$"
        if typeof(method.param_types[i]) == "string" then sig = sig + binding_type_key(method.param_types[i]) end if
        if method.param_optional[i] then sig = sig + "?" end if
      end for
    end if
    if _lang_arr_has(signatures, sig) then return "Duplicate constructor signature for " + qname end if
    signatures = signatures + [sig]
    chain = void
    rest = []
    for each stmt in method.body
      if t.ast_kind(stmt) == "ExprStmt" and t.ast_kind(stmt.expr) == "Call" and t.ast_kind(stmt.expr.callee) == "Var" and (t.ast_name(stmt.expr.callee) == "this" or t.ast_name(stmt.expr.callee) == "super") then
        if len(rest) > 0 or typeof(chain) != "void" then return "Constructor delegation must be the first statement" end if
        chain = stmt.expr
      else
        rest = rest + [stmt]
      end if
    end for
    if typeof(chain) == "void" then
      if typeof(base) != "struct" then continue end if
      chain = Call("Call", Var("Var", "super", 0, ""), [], [], 0, "")
    end if
    method.body = rest
    same = t.ast_name(chain.callee) == "this"
    owner = st.base
    candidates = parents
    access = 1
    if same then
      owner = qname
      candidates = methods
      access = 2
    end if
    if typeof(owner) != "string" or owner == "" then return "super(...) requires a base class" end if
    target = void
    if len(candidates) == 0 then
      target = _lang_class_find_method(owner, "init")
      if typeof(target) == "void" then
        // The base uses its implicit public-field constructor. The raw
        // allocation already evaluated defaults, so only assign supplied fields.
        if len(chain.args) > 0 then
          fields = []
          defaults = []
          if len(base.fields) > 0 then
            for fi = 0 to len(base.fields) - 1
              if base.field_visibility[fi] != "public" then continue end if
              fields = fields + [base.fields[fi]]
              defaults = defaults + [Var("Var", "__ml_skip$", 0, "")]
            end for
          end if
          signature = _new_function_node(owner, fields, [], false, false, false, [], [], defaults, -1, void, false, false, false, 0, "")
          values = _lang_normalize_super_args(chain, signature)
          if not values[0] then return values[2] end if
          assignments = []
          for fi = 0 to len(fields) - 1
            value = values[1][fi]
            if t.ast_kind(value) == "Var" and t.ast_name(value) == "__ml_skip$" then continue end if
            assignments = assignments + [SetMember("SetMember", Var("Var", "this", 0, ""), fields[fi], value, 0, "")]
          end for
          method.body = assignments + rest
        end if
        continue
      end if
      owner = _lang_class_find_method_owner(owner, "init")
    else
      resolution = resolve_constructor(candidates, chain, access, method)
      if resolution[1] != "" then return resolution[1] + " for " + owner end if
      target = resolution[0]
    end if
    if same then edges = edges + [[method.name, target.name]] end if
    normalized = _lang_normalize_super_args(chain, target)
    if not normalized[0] then return normalized[2] end if
    callee = Member("Member", Var("Var", owner, 0, ""), target.name, 0, "")
    invocation = Call("Call", callee, [Var("Var", "this", 0, "")] + normalized[1], [], 0, "")
    method.body = [ExprStmt("ExprStmt", invocation, 0, "")] + rest
  end for
  for each edge in edges
    current = edge[0]
    seen = []
    while current != ""
      if _lang_arr_has(seen, current) then return "Cyclic constructor delegation in " + qname end if
      seen = seen + [current]
      following = ""
      for each link in edges
        if link[0] == current then following = link[1] break end if
      end for
      current = following
    end while
  end for
  return ""
end function

/// @internal
function _ctor_default(ty, optional)
  if typeof(ty) != "string" or optional then return t.ast_leaf_new("VoidLit", 0, 0, "") end if
  ty = binding_type_key(ty)
  if _lang_arr_has(["int", "u8", "i8", "u16", "i16", "u32", "i32", "u64", "i64"], ty) then return t.ast_leaf_new("Num", 0, 0, "") end if
  if ty == "float" or ty == "f32" or ty == "f64" then return t.ast_leaf_new("Num", 0.0, 0, "") end if
  if ty == "bool" then return t.ast_leaf_new("Bool", false, 0, "") end if
  if ty == "string" then return t.ast_leaf_new("Str", "", 0, "") end if
  return void
end function

/// @internal
function _ctor_error(message)
  args = [t.ast_leaf_new("Num", 1308, 0, ""), t.ast_leaf_new("Str", message, 0, "")]
  return Return("Return", Call("Call", Var("Var", "error", 0, ""), args, [], 0, ""), 0, "")
end function

/// @internal
function _ctor_assign(name, value)
  return Assign("Assign", name, t.ast_leaf_new("Num", value, 0, ""), void, false, 0, "")
end function

/// @internal
function _ctor_choice(index)
  return t.ast_bin_new(Var("Var", "__ml_choice", 0, ""), "==", t.ast_leaf_new("Num", index, 0, ""), 0, "")
end function

/// Class values and dynamic calls evaluate arguments once before type selection.
/// @internal
function _ctor_dispatch(qname, st, methods, arity, access)
  prefix = "__ml_ctor$" + qname + "$"
  params = []
  args = []
  indices = []
  eligible = []
  for each method in methods
    if constructor_access(method) > access or len(method.params) < arity then continue end if
    matches = true
    if arity < len(method.params) then
      for j = arity to len(method.params) - 1
        if typeof(method.param_defaults[j]) == "void" then matches = false break end if
      end for
    end if
    if matches then eligible = eligible + [method] end if
  end for
  // Preserve shared parameter names for named calls with dynamic arguments.
  if arity > 0 then
    for i = 0 to arity - 1
      param = "__ml_arg$" + i
      if len(eligible) > 0 then
        param = eligible[0].params[i]
        for each candidate in eligible
          if candidate.params[i] != param then param = "__ml_arg$" + i break end if
        end for
      end if
      params = params + [param]
      args = args + [Var("Var", params[i], 0, "")]
      indices = indices + [i]
    end for
  end if
  body = [_ctor_assign("__ml_choice", -1), _ctor_assign("__ml_score", -65536)]
  cases = []
  i = -1
  for each method in eligible
    i = i + 1
    values = args
    if arity < len(method.params) then
      for j = arity to len(method.params) - 1
        values = values + [method.param_defaults[j]]
      end for
    end if
    cond = t.ast_leaf_new("Bool", true, 0, "")
    for each j in indices
      if typeof(method.param_types[j]) != "string" then continue end if
      ty = binding_type_key(method.param_types[j])
      arg = args[j]
      test = void
      if _is_allowed_type_name(ty) then
        type_call = Call("Call", Var("Var", "typeof", 0, ""), [arg], [], 0, "")
        test = t.ast_bin_new(type_call, "==", t.ast_leaf_new("Str", ty, 0, ""), 0, "")
      else
        test = IsType("IsType", arg, ty, false, 0, "")
      end if
      if method.param_optional[j] then
        empty = t.ast_bin_new(arg, "==", t.ast_leaf_new("VoidLit", 0, 0, ""), 0, "")
        test = t.ast_bin_new(test, "or", empty, 0, "")
      end if
      cond = t.ast_bin_new(cond, "and", test, 0, "")
    end for
    rank = _ctor_rank(method, indices)
    score = t.ast_leaf_new("Num", rank, 0, "")
    previous = Var("Var", "__ml_score", 0, "")
    better = t.ast_bin_new(score, ">", previous, 0, "")
    tie = t.ast_bin_new(score, "==", previous, 0, "")
    select_body = [_ctor_assign("__ml_score", rank), _ctor_assign("__ml_choice", i)]
    select_if = If("If", better, select_body, [[tie, [_ctor_assign("__ml_choice", -2)]]], [], 0, "")
    body = body + [If("If", cond, [select_if], [], [], 0, "")]
    invoke = Return("Return", Call("Call", Var("Var", prefix + method.name, 0, ""), values, [], 0, ""), 0, "")
    cases = cases + [If("If", _ctor_choice(i), [invoke], [], [], 0, "")]
  end for
  body = body + cases
  body = body + [If("If", _ctor_choice(-2), [_ctor_error("Ambiguous constructor for " + qname)], [], [], 0, "")]
  body = body + [_ctor_error("No accessible matching constructor for " + qname)]
  if access > 0 then prefix = prefix + "access" + access + "$" end if
  return _new_function_node(prefix + arity, params, body, false, false, false, array(arity, void), array(arity, false), [], -1, void, false, false, false, t.ast_pos(st), t.ast_filename(st))
end function

/// Construct the raw instance once, then invoke the selected body.
/// @internal
function _named_factories(qname, st, methods)
  generated = []
  maximum = 0
  minimum = -1
  levels = [0]
  for each method in methods
    if len(method.params) > maximum then maximum = len(method.params) end if
    access = constructor_access(method)
    if access == 0 then
      required = 0
      for each value in method.param_defaults
        if typeof(value) == "void" then required = required + 1 end if
      end for
      if minimum < 0 or required < minimum then minimum = required end if
    else
      levels = levels + [access]
    end if
    fields = []
    checks = []
    instance = Var("Var", "__ml_instance$", 0, "")
    if len(st.fields) > 0 then
      for i = 0 to len(st.fields) - 1
        value = st.field_defaults[i]
        if typeof(value) == "void" then value = _ctor_default(st.field_types[i], st.field_optional[i]) end if
        if typeof(value) == "void" then
          // Only the internal placeholder bypasses the initial field guard.
          value = TypeGuard("TypeGuard", t.ast_leaf_new("VoidLit", 0, 0, ""), "void", false, 0, "", 4)
          field_name = st.fields[i]
          if st.field_visibility[i] != "public" then field_name = "__ml_hidden$" + st.field_owners[i] + "$" + field_name end if
          missing = t.ast_bin_new(Member("Member", instance, field_name, 0, ""), "==", t.ast_leaf_new("VoidLit", 0, 0, ""), 0, "")
          checks = checks + [If("If", missing, [_ctor_error("Uninitialized field " + field_name)], [], [], 0, "")]
        end if
        fields = fields + [value]
      end for
    end if
    raw = Call("Call", Var("Var", qname, 0, ""), fields, ["__ml_raw_ctor$"], 0, "")
    args = [instance]
    for each param in method.params
      args = args + [Var("Var", param, 0, "")]
    end for
    callee = Member("Member", Var("Var", qname, 0, ""), method.name, 0, "")
    invoke = Call("Call", callee, args, [], 0, "")
    body = [Assign("Assign", "__ml_instance$", raw, void, false, 0, ""), ExprStmt("ExprStmt", invoke, 0, "")]
    body = body + checks + [Return("Return", instance, 0, "")]
    name = "__ml_ctor$" + qname + "$" + method.name
    fn = _new_function_node(name, method.params, body, false, false, false, method.param_types, method.param_optional, method.param_defaults, -1, void, false, false, false, t.ast_pos(method), t.ast_filename(method))
    generated = generated + [fn]
  end for
  if minimum < 0 then
    if maximum == 0 then maximum = 1 end if
    minimum = maximum
  end if
  st.constructor_min = minimum
  st.constructor_max = maximum
  for access = 0 to 2
    if not _lang_arr_has(levels, access) then continue end if
    first = 0
    if access == 0 then first = minimum end if
    for arity = first to maximum
      generated = generated + [_ctor_dispatch(qname, st, methods, arity, access)]
    end for
  end for
  return generated
end function

/// Generate one constructor body and fixed-arity entry points for class values.
/// @internal
function _lang_make_class_factories()
  generated = []
  if len(_language_structs) <= 0 then return ["", generated] end if
  for si = 0 to len(_language_structs) - 1
    item = _language_structs[si]
    st = item[2]
    if st.is_class != true or st.is_abstract == true then continue end if
    qname = item[0]
    pos = t.ast_pos(st)
    filename = t.ast_filename(st)
    internal_pos = 0
    internal_filename = ""
    constructors = named_constructors(st)
    if len(constructors) > 0 then
      generated = generated + _named_factories(qname, st, constructors)
      continue
    end if
    initializer = _lang_class_find_method(qname, "init")
    params = []
    types = []
    optionals = []
    defaults = []
    if typeof(initializer) != "void" then
      if initializer.variadic_index >= 0 then return ["Class initializer init cannot be variadic", []] end if
      params = initializer.params
      types = initializer.param_types
      optionals = initializer.param_optional
      defaults = initializer.param_defaults
    else
      if len(st.fields) > 0 then
        for fi = 0 to len(st.fields) - 1
          if st.field_visibility[fi] != "public" then continue end if
          params = params + [st.fields[fi]]
          field_type = st.field_types[fi]
          if st.is_binary then
            field_type = void
          end if
          types = types + [field_type]
          optionals = optionals + [st.field_optional[fi]]
          defaults = defaults + [st.field_defaults[fi]]
        end for
      end if
    end if
    maximum = len(params)
    while len(defaults) < maximum
      defaults = defaults + [void]
    end while
    minimum = 0
    if maximum > 0 then
      for pi = maximum - 1 to 0
        if typeof(defaults[pi]) == "void" then minimum = pi + 1 break end if
      end for
    end if
    st.constructor_min = minimum
    st.constructor_max = maximum
    field_values = []
    if len(st.fields) > 0 then
      for fi = 0 to len(st.fields) - 1
        if typeof(initializer) == "void" and st.field_visibility[fi] == "public" then
          field_values = field_values + [Var("Var", st.fields[fi], internal_pos, internal_filename)]
        else
          field_default = st.field_defaults[fi]
          if typeof(field_default) == "void" and typeof(initializer) != "void" then
            field_default = _ctor_default(st.field_types[fi], st.field_optional[fi])
          end if
          if typeof(field_default) == "void" then return ["Field '" + st.fields[fi] + "' needs a default for class construction", []] end if
          field_values = field_values + [field_default]
        end if
      end for
    end if
    full_name = "__ml_ctor$" + qname + "$" + maximum
    raw_call = Call("Call", Var("Var", qname, internal_pos, internal_filename), field_values, ["__ml_raw_ctor$"], internal_pos, internal_filename)
    body = [Assign("Assign", "__ml_instance", raw_call, void, false, internal_pos, internal_filename)]
    if typeof(initializer) != "void" then
      owner = _lang_class_find_method_owner(qname, "init")
      init_args = [Var("Var", "__ml_instance", internal_pos, internal_filename)]
      if maximum > 0 then
        for pi = 0 to maximum - 1
          init_args = init_args + [Var("Var", params[pi], internal_pos, internal_filename)]
        end for
      end if
      init_call = Call("Call", Member("Member", Var("Var", owner, internal_pos, internal_filename), "init", internal_pos, internal_filename), init_args, [], internal_pos, internal_filename)
      body = body + [ExprStmt("ExprStmt", init_call, internal_pos, internal_filename)]
    end if
    body = body + [Return("Return", Var("Var", "__ml_instance", internal_pos, internal_filename), internal_pos, internal_filename)]
    full_fn = _new_function_node(full_name, params, body, false, false, false, types, optionals, defaults, -1, void, false, false, false, pos, filename)
    generated = generated + [full_fn]
    if minimum < maximum then
      for arity = minimum to maximum - 1
        name = "__ml_ctor$" + qname + "$" + arity
        supplied = []
        variant_params = []
        variant_types = []
        variant_optionals = []
        if arity > 0 then
          for pi = 0 to arity - 1
            variant_params = variant_params + [params[pi]]
            variant_types = variant_types + [types[pi]]
            variant_optionals = variant_optionals + [optionals[pi]]
            supplied = supplied + [Var("Var", params[pi], internal_pos, internal_filename)]
          end for
        end if
        for pi = arity to maximum - 1
          supplied = supplied + [defaults[pi]]
        end for
        forward = Call("Call", Var("Var", full_name, internal_pos, internal_filename), supplied, [], internal_pos, internal_filename)
        variant_body = [Return("Return", forward, internal_pos, internal_filename)]
        generated = generated + [_new_function_node(name, variant_params, variant_body, false, false, false, variant_types, variant_optionals, [], -1, void, false, false, false, pos, filename)]
      end for
    end if
  end for
  return ["", generated]
end function

/// Parse or represent lang remove interfaces in the MiniLang front end.
/// @internal
function _lang_remove_interfaces(body)
  if typeof(body) != "array" or len(body) <= 0 then return [] end if
  result_items = []
  for i = 0 to len(body) - 1
    st = body[i]
    if t.ast_kind(st) == "InterfaceDef" then continue end if
    if t.ast_kind(st) == "NamespaceDef" then st.body = _lang_remove_interfaces(st.body) end if
    result_items = result_items + [st]
  end for
  return result_items
end function

/// Parse or represent prepare language features in the MiniLang front end.
/// @param program Value supplied for `program`.
/// @param import_aliases Alias entries mapping import prefixes to their real targets.
function prepare_language_features(program, import_aliases = void)
  /// Current language serial used by this routine.
  /// @internal
  global _language_serial, _language_needs_await, _language_needs_select, _language_needs_async_pool, _language_async_pool_name, _language_await_pos, _language_await_file, _language_select_pos, _language_select_file, _language_failure, _language_current_base, _language_current_class, _language_current_receiver_types, _language_import_aliases, _language_has_method_overloads
  _language_serial = 0
  _language_needs_await = false
  _language_needs_select = false
  _language_needs_async_pool = false
  _language_await_pos = 0
  _language_await_file = ""
  _language_select_pos = 0
  _language_select_file = ""
  _language_failure = ""
  _language_current_base = void
  _language_current_class = void
  _language_current_receiver_types = []
  _language_has_method_overloads = false
  _language_import_aliases = import_aliases
  if typeof(_language_import_aliases) != "array" then _language_import_aliases = [] end if
  validation = _lang_expand_classes(program)
  if validation != "" then return error(1600, validation) end if
  validation = _lang_validate_interfaces(program)
  if validation != "" then return error(1600, validation) end if
  factories = _lang_make_class_factories()
  if factories[0] != "" then return error(1600, factories[0]) end if
  lowered = _lang_lower_block(program + factories[1], 0)
  if _language_failure != "" then return error(1600, _language_failure) end if
  _lang_mangle_classes()
  lowered = _lang_remove_interfaces(lowered)
  helpers = []
  if _language_needs_await then helpers = helpers + [_lang_await_helper()] end if
  if _language_needs_select then helpers = helpers + [_lang_select_helper()] end if
  if _language_needs_async_pool then
    // The pool initializer is generated infrastructure. A neutral source
    // position avoids attributing its machine code to a user's await line and
    // keeps the Python and self-hosted debug tables byte-identical.
    generated_file = "__ml_generated__"
    std_var = t.ast_leaf_new("Var", "std", 0, generated_file)
    std_member = Member("Member", std_var, "concurrent", 0, generated_file)
    concurrent_member = Member("Member", std_member, "thread_pool", 0, generated_file)
    pool_type = Member("Member", concurrent_member, "ThreadPool", 0, generated_file)
    pool_new = Member("Member", pool_type, "new", 0, generated_file)
    pool_count = t.ast_leaf_new("Num", 4, 0, generated_file)
    pool_init = Assign("Assign", _language_async_pool_name, Call("Call", pool_new, [pool_count], [], 0, generated_file), 0, false, 0, generated_file)
    helpers = [pool_init] + helpers
  end if
  return helpers + lowered
end function

/// Returns parse program.
/// @param source Source value to process.
/// @param filename Value supplied for `filename`.
function parse_program(source, filename)
  toks = tokenize(source)
  return parse_program_tokens(source, filename, toks)
end function

/// Parse caller-supplied tokens, used by the persistent lexer cache.
/// @param source Original source text.
/// @param filename Source filename for diagnostics.
/// @param toks Token arena supplied by the lexer cache.
function parse_program_tokens(source, filename, toks)
  if typeof(toks) == "struct" and typeof(try(toks.message)) == "string" then
    toks.filename = filename
    return toks
  end if
  _reset(toks, source, filename, false, 50)
  stmts_chunks = []
  stmts_tail = []
  _skip_stmt_seps()
  while _tok_kind_id(_peek()) != TK_EOF
    st = _parse_stmt()
    if _has_error() then return _last_error end if
    app = _chunked_push(stmts_chunks, stmts_tail, st, 128)
    stmts_chunks = app[0]
    stmts_tail = app[1]
    if _func_depth == 0 and st.node_kind != "NamespaceDecl" then
      _seen_nonpackage_toplevel_stmt = true
    end if
    _skip_stmt_seps()
  end while
  return _chunked_finish(stmts_chunks, stmts_tail)
end function

/// Returns parse program keepgoing.
/// @param source Source value to process.
/// @param filename Value supplied for `filename`.
/// @param max_errors Value supplied for `max_errors`.
function parse_program_keepgoing(source, filename, max_errors)
  toks = tokenize(source)
  if typeof(toks) == "struct" and typeof(try(toks.message)) == "string" then
    toks.filename = filename
    return ParseKeepResult([], [toks])
  end if

  limit = max_errors
  if typeof(limit) != "int" or limit <= 0 then
    limit = 50
  end if

  _reset(toks, source, filename, true, limit)

  stmts_chunks = []
  stmts_tail = []
  _skip_stmt_seps()
  while _tok_kind_id(_peek()) != TK_EOF
    st = _parse_stmt_recover([], 0)
    if st != 0 then
      app = _chunked_push(stmts_chunks, stmts_tail, st, 128)
      stmts_chunks = app[0]
      stmts_tail = app[1]
      if _func_depth == 0 and st.node_kind != "NamespaceDecl" then
        _seen_nonpackage_toplevel_stmt = true
      end if
    else
      if len(_errors) >= _max_errors then
        break
      end if
    end if
    _skip_stmt_seps()
  end while

  if _has_error() then
    _record_error(_last_error)
    _clear_error()
  end if

  return ParseKeepResult(_chunked_finish(stmts_chunks, stmts_tail), _errors)
end function

// Modern surface grammar. These routines create the same AST nodes as the
// Classic parser; all binding, type, lowering and runtime passes stay shared.
/// Recognize a contextual word while excluding escaped identifiers.
/// @internal
function _modern_word(word)
  tok = _peek()
  if _tok_value(tok) != word then return false end if
  pos = _tok_pos(tok)
  return pos >= len(_source) or _source[pos] != "@"
end function

/// Consume a type-closing angle bracket, virtually splitting a nested >> token.
/// @internal
function _modern_type_close()
  global _modern_pending_close, _modern_split_index
  if _match_value(TK_OP, ">") then return true end if
  if _tok_kind_id(_peek()) == TK_OP and _tok_value(_peek()) == ">>" then
    // Consume the first close virtually; the second remains an ordinary '>'
    // token for either an enclosing type or the shared expression parser.
    // The cached arena is never mutated.
    _modern_split_index = _peek()
    _modern_pending_close = true
    return true
  end if
  return false
end function

/// Require a closing angle bracket and report its source position when missing.
/// @internal
function _modern_require_type_close()
  if _modern_type_close() == false then _set_error("Expected '>' after type", _tok_pos(_peek())) end if
end function

/// Recognize identifier and keyword tokens accepted as Modern type names.
/// @internal
function _modern_type_token(tok)
  if _tok_kind_id(tok) == TK_IDENT then return true end if
  if _tok_kind_id(tok) != TK_KW then return false end if
  word = _tok_value(tok)
  return word == "void" or word == "function" or word == "struct" or word == "enum"
end function

/// Parse a type contract or map dynamic to an unconstrained binding.
/// @internal
function _modern_contract()
  if _tok_kind_id(_peek()) == TK_KW and _tok_value(_peek()) == "dynamic" then
    _advance()
    return [void, false]
  end if
  return _parse_type_ref()
end function

// Pure, non-mutating lookahead. No op_symbol table or speculative AST is needed.
/// Look ahead to the token after a type without advancing the parser cursor.
/// @internal
function _modern_type_end(index)
  kind = _tok_kind_id(index)
  word = _tok_value(index)
  if kind != TK_IDENT and (kind != TK_KW or (word != "dynamic" and word != "void" and word != "function" and word != "struct" and word != "enum")) then return -1 end if
  j = index + 1
  while _tok_kind_id(j) == TK_DOT
    if _tok_kind_id(j + 1) != TK_IDENT then return -1 end if
    j = j + 2
  end while
  if word == "array" and _tok_value(j) == "<" then
    j = j + 1
    if _tok_kind_id(j) != TK_IDENT and _tok_kind_id(j) != TK_KW then return -1 end if
    j = j + 1
    if _tok_value(j) == "?" then j = j + 1 end if
    if _tok_value(j) != ">" then return -1 end if
    j = j + 1
  end if
  if _tok_value(j) == "?" then j = j + 1 end if
  return j
end function

/// Distinguish typed lambda headers from ordinary parenthesized expressions.
/// @internal
function _modern_lambda_ahead()
  j = _peek()
  if _tok_kind_id(j) != TK_LPAREN then
    j = _modern_type_end(j)
    if j < 0 or _tok_kind_id(j) != TK_LPAREN then return false end if
  end if
  j = j + 1
  if _tok_kind_id(j) == TK_RPAREN then return _tok_value(j + 1) == "=>" end if
  while true
    j = _modern_type_end(j)
    if j < 0 or _tok_kind_id(j) != TK_IDENT then return false end if
    j = j + 1
    if _tok_kind_id(j) == TK_RPAREN then return _tok_value(j + 1) == "=>" end if
    if _tok_kind_id(j) != TK_COMMA then return false end if
    j = j + 1
    if _tok_kind_id(j) == TK_RPAREN then return _tok_value(j + 1) == "=>" end if
  end while
end function

/// Collect type-first parameters and enforce default and variadic ordering.
/// @internal
function _modern_parameters()
  names = []
  types = []
  optionals = []
  defaults = []
  variadic_index = -1
  saw_default = false
  if _match_kind(TK_RPAREN) then return ParameterList(names, types, optionals, defaults, -1) end if
  while true
    tref = _modern_contract()
    if _has_error() then return end if
    variadic = _match_value(TK_OP, "...")
    name_tok = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    name = _tok_value(name_tok)
    if _contains(names, name) then _set_error("Duplicate function parameter", _tok_pos(name_tok)) return end if
    if variadic_index >= 0 then _set_error("The variadic parameter must be last", _tok_pos(name_tok)) return end if
    default_value = void
    if _match_value(TK_OP, "=") then
      if variadic then _set_error("A variadic parameter cannot have a default value", _tok_pos(name_tok)) return end if
      default_value = _parse_expr(0)
      if _has_error() then return end if
      saw_default = true
    else if saw_default and variadic == false then
      _set_error("Required parameters cannot follow default parameters", _tok_pos(name_tok))
      return
    end if
    if variadic then variadic_index = len(names) end if
    names = names + [name]
    types = types + [tref[0]]
    optionals = optionals + [tref[1]]
    defaults = defaults + [default_value]
    if _match_kind(TK_COMMA) then
      if _match_kind(TK_RPAREN) then break end if
      continue
    end if
    _expect_kind(TK_RPAREN)
    if _has_error() then return end if
    break
  end while
  return ParameterList(names, types, optionals, defaults, variadic_index)
end function

/// Build a shared Lambda node from a Modern expression-bodied declaration.
/// @internal
function _modern_parse_lambda()
  start = _tok_pos(_peek())
  result = [void, false]
  if _tok_kind_id(_peek()) != TK_LPAREN then result = _modern_contract() end if
  if _has_error() then return end if
  _expect_kind(TK_LPAREN)
  parsed = _modern_parameters()
  if _has_error() then return end if
  if parsed.variadic_index >= 0 then _set_error("Lambda parameters cannot be variadic", start) return end if
  for each default_value in parsed.defaults
    if typeof(default_value) != "void" then _set_error("Lambda parameters cannot have defaults", start) return end if
  end for
  _expect_value(TK_OP, "=>")
  if _has_error() then return end if
  value = _parse_expr(0)
  if _has_error() then return end if
  if typeof(result[0]) == "string" then value = TypeGuard("TypeGuard", value, result[0], result[1], start, _filename) end if
  return Lambda("Lambda", parsed.names, [Return("Return", value, start, _filename)], parsed.types, parsed.optionals, parsed.defaults, parsed.variadic_index, result[0], result[1], start, _filename)
end function

/// Mark a qualified constructor call for later static constructor validation.
/// @internal
function _modern_parse_new()
  global _modern_constructor_syntax_seen
  _modern_constructor_syntax_seen = true
  start = _tok_pos(_advance())
  tok = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  callee = t.ast_leaf_new("Var", _tok_value(tok), _tok_pos(tok), _filename)
  while _match_kind(TK_DOT)
    member = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    callee = Member("Member", callee, _tok_value(member), _tok_pos(tok), _filename)
  end while
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  parsed = _parse_call_arguments()
  if _has_error() then return end if
  call = Call("Call", callee, parsed.values, parsed.names, start, _filename)
  call._modern_new = true
  return call
end function

/// Require the statement terminator used by the Modern grammar.
/// @internal
function _modern_semicolon()
  _expect_kind(TK_SEMI)
end function

/// Parse an expression enclosed by the required condition parentheses.
/// @internal
function _modern_condition()
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  value = _parse_expr(0)
  if _has_error() then return end if
  _expect_kind(TK_RPAREN)
  return value
end function

/// Skip an invalid statement to a semicolon or enclosing brace boundary.
/// @internal
function _modern_sync()
  depth = 0
  while _tok_kind_id(_peek()) != TK_EOF
    if _tok_value(_peek()) == "}" and depth == 0 then return end if
    if _tok_value(_peek()) == "{" then depth = depth + 1 end if
    if _tok_value(_peek()) == "}" then depth = depth - 1 end if
    if _tok_kind_id(_advance()) == TK_SEMI and depth == 0 then return end if
  end while
end function

/// Collect brace-delimited statements, enforcing namespace restrictions and recovery.
/// @internal
function _modern_body(namespace_body = false)
  _expect_value(TK_OP, "{")
  if _has_error() then return end if
  chunks = []
  tail = []
  while _match_value(TK_OP, "}") == false
    if _tok_kind_id(_peek()) == TK_EOF then _set_error("Block is missing '}'", _tok_pos(_peek())) return end if
    if _match_kind(TK_SEMI) then continue end if
    start = _tok_pos(_peek())
    stmt = _modern_statement()
    if _has_error() == false and namespace_body then
      kind = stmt.node_kind
      allowed = kind == "Assign" or kind == "FunctionDef" or kind == "StructDef" or kind == "InterfaceDef" or kind == "EnumDef" or kind == "NamespaceDef" or kind == "ExternFunctionDef" or kind == "ConstDecl"
      if kind == "FunctionDef" and (stmt.is_async or stmt.is_iterator) then allowed = false end if
      if allowed == false then _set_error("Inside a namespace, only declarations and global assignments are allowed", start) end if
    end if
    if _has_error() then
      if _collect_errors == false then return end if
      _record_error(_last_error)
      _clear_error()
      _modern_sync()
      if len(_errors) >= _max_errors then return _chunked_finish(chunks, tail) end if
    else
      app = _chunked_push(chunks, tail, stmt, 64)
      chunks = app[0]
      tail = app[1]
    end if
  end while
  return _chunked_finish(chunks, tail)
end function

/// Check whether following modifiers establish a lazy iterator declaration.
/// @internal
function _modern_lazy_modifier_ahead()
  j = _peek() + 1
  while _tok_kind_id(j) != TK_EOF
    word = _tok_value(j)
    if word == "iterator" then return true end if
    if word != "inline" and word != "synchronized" and word != "async" and word != "lazy" then return false end if
    j = j + 1
  end while
  return false
end function

/// Collect unescaped declaration modifiers and reject duplicate spellings.
/// @internal
function _modern_modifiers()
  result = []
  while true
    word = _tok_value(_peek())
    is_modifier = _modern_word(word) and (word == "inline" or word == "synchronized" or word == "static" or word == "async" or word == "iterator" or (word == "lazy" and (_contains(result, "iterator") or _modern_lazy_modifier_ahead())) or word == "override" or word == "abstract" or word == "final" or word == "public" or word == "protected" or word == "private")
    if is_modifier == false then break end if
    pos = _tok_pos(_advance())
    if _contains(result, word) then _set_error("Duplicate modifier '" + word + "'", pos) return end if
    result = result + [word]
  end while
  return result
end function

/// Build function or method declarations with parameter contracts and modifier checks.
/// @internal
function _modern_function(start, modifiers, result, name, method = false, signature = false, constructor = false)
  global _func_depth
  is_async = _contains(modifiers, "async")
  is_iterator = _contains(modifiers, "iterator")
  if _contains(modifiers, "lazy") then
    if is_iterator == false then _set_error("'lazy' requires 'iterator'", start) return end if
    is_iterator = 2
  end if
  if is_async and is_iterator then _set_error("An async function cannot be an iterator", start) return end if
  if method and (is_async or is_iterator) then _set_error("Methods cannot be async or iterator", start) return end if
  if method == false then
    for each modifier in modifiers
      if modifier != "inline" and modifier != "synchronized" and modifier != "async" and modifier != "iterator" and modifier != "lazy" then _set_error("Invalid function modifier '" + modifier + "'", start) return end if
    end for
  end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  parsed = _modern_parameters()
  if _has_error() then return end if
  if signature then
    for each item in parsed.defaults
      if typeof(item) != "void" then _set_error("Interface methods cannot declare default values", start) return end if
    end for
  end if
  chain = []
  if constructor then
    for each modifier in modifiers
      if modifier != "public" and modifier != "protected" and modifier != "private" then
        _set_error("A constructor only accepts visibility modifiers and fixed parameters", start)
        return
      end if
    end for
    if parsed.variadic_index >= 0 then _set_error("A constructor only accepts visibility modifiers and fixed parameters", start) return end if
    if _match_value(TK_OP, ":") then
      target = _tok_value(_advance())
      if target != "this" and target != "super" then _set_error("Expected this(...) or super(...) after ':'", start) return end if
      _expect_kind(TK_LPAREN)
      if _has_error() then return end if
      args = _parse_call_arguments()
      if _has_error() then return end if
      call = Call("Call", Var("Var", target, start, _filename), args.values, args.names, start, _filename)
      chain = [ExprStmt("ExprStmt", call, start, _filename)]
    end if
  end if
  body = []
  if signature or _contains(modifiers, "abstract") then
    _modern_semicolon()
  else
    _func_depth = _func_depth + 1
    body = _modern_body()
    _func_depth = _func_depth - 1
  end if
  if _has_error() then return end if
  if len(chain) > 0 then body = chain + body end if
  defaults = parsed.defaults
  if signature then defaults = [] end if
  return _new_function_node(name, parsed.names, body, _contains(modifiers, "static"), _contains(modifiers, "inline"), _contains(modifiers, "synchronized"), parsed.types, parsed.optionals, defaults, parsed.variadic_index, result[0], result[1], is_async, is_iterator, start, _filename)
end function

/// Build an assignment carrying its one-write or persistent type-contract marker.
/// @internal
function _modern_binding(start, result, marker, require_semicolon = true)
  global _typed_binding_declarations_seen
  name = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_value(TK_OP, "=")
  if _has_error() then return end if
  value = _parse_expr(0)
  if _has_error() then return end if
  if require_semicolon then _modern_semicolon() end if
  if _has_error() then return end if
  if typeof(result[0]) == "string" then
    value = TypeGuard("TypeGuard", value, result[0], result[1], start, _filename, marker)
    if marker == 1 then _typed_binding_declarations_seen = true end if
  end if
  return Assign("Assign", _tok_value(name), value, result[0], result[1], start, _filename)
end function

/// Lower variable-only increment and decrement statements to ordinary assignments.
/// @internal
function _modern_increment(start, target, op_symbol)
  if t.ast_kind(target) != "Var" then
    _set_error("Increment and decrement require a variable target", start)
    return
  end if
  arithmetic = "+"
  if op_symbol == "--" then arithmetic = "-" end if
  one = t.ast_leaf_new("Num", 1, start, _filename)
  value = Bin("Bin", target, arithmetic, one, start, _filename)
  return Assign("Assign", t.ast_name(target), value, void, false, start, _filename)
end function

/// Parse assignments, calls and increments with an optional statement terminator.
/// @internal
function _modern_assignment(start, require_semicolon = true)
  if _tok_value(_peek()) == "++" or _tok_value(_peek()) == "--" then
    prefix = _tok_value(_advance())
    target = _parse_postfix()
    if _has_error() then return end if
    node = _modern_increment(start, target, prefix)
    if _has_error() then return end if
    if require_semicolon then _modern_semicolon() end if
    return node
  end if
  if _tok_kind_id(_peek()) != TK_IDENT and _modern_word("new") == false then
    _set_error("Expected a Modern assignment, call or increment/decrement", start)
    return
  end if
  value = _parse_postfix()
  if _has_error() then return end if
  op_symbol = _tok_value(_peek())
  if op_symbol == "++" or op_symbol == "--" then
    _advance()
    node = _modern_increment(start, value, op_symbol)
    if _has_error() then return end if
    if require_semicolon then _modern_semicolon() end if
    return node
  end if
  compound = _compound_assignment_base(op_symbol)
  if _tok_kind_id(_peek()) == TK_OP and (op_symbol == "=" or compound != "") then
    _advance()
    rhs = _parse_expr(0)
    if _has_error() then return end if
    kind = t.ast_kind(value)
    if compound != "" then
      if kind != "Var" then _set_error("Compound assignment currently requires a variable target", start) return end if
      rhs = Bin("Bin", value, compound, rhs, start, _filename)
    end if
    if require_semicolon then _modern_semicolon() end if
    if _has_error() then return end if
    if kind == "Var" then return Assign("Assign", t.ast_name(value), rhs, void, false, start, _filename) end if
    if kind == "Member" then return SetMember("SetMember", value.target, value.name, rhs, start, _filename) end if
    if kind == "Index" then return SetIndex("SetIndex", value.target, value.index, rhs, start, _filename) end if
    _set_error("Invalid assignment target (lvalue)", start)
    return
  end if
  if t.ast_kind(value) != "Call" then _set_error("Only assignments or function calls are allowed as a statement", start) return end if
  if require_semicolon then _modern_semicolon() end if
  if _has_error() then return end if
  return ExprStmt("ExprStmt", value, start, _filename)
end function

// Header clauses share ordinary MiniLang assignments/calls; a comma sequences
// complete statements here, never a new value-producing comma expression.
/// Read ordered comma-separated assignment, call or increment statements in a loop header.
/// @internal
function _modern_for_statements(terminator)
  statements = []
  if _tok_kind_id(_peek()) == terminator then return statements end if
  while true
    start = _tok_pos(_peek())
    statement = _modern_assignment(start, false)
    if _has_error() then return end if
    statements = statements + [statement]
    if _match_kind(TK_COMMA) == false then break end if
    if _tok_kind_id(_peek()) == terminator then
      _set_error("Expected a for-header statement after ','", _tok_pos(_peek()))
      return
    end if
  end while
  return statements
end function

/// Read a loop initializer as shared-contract declarations or ordinary header statements.
/// @internal
function _modern_for_initializers()
  statements = []
  if _tok_kind_id(_peek()) == TK_SEMI then return statements end if
  result = [void, false]
  marker = 1
  declaration = false
  if _modern_word("checked") then
    declaration = true
    marker = 0
    _advance()
    _expect_value(TK_OP, "<")
    if _has_error() then return end if
    result = _parse_type_ref()
    if _has_error() then return end if
    _modern_require_type_close()
    if _has_error() then return end if
  else
    type_end = _modern_type_end(_peek())
    if type_end >= 0 and _tok_kind_id(type_end) == TK_IDENT then
      declaration = true
      result = _modern_contract()
      if _has_error() then return end if
    end if
  end if
  if declaration == false then return _modern_for_statements(TK_SEMI) end if
  while true
    start = _tok_pos(_peek())
    statement = _modern_binding(start, result, marker, false)
    if _has_error() then return end if
    statements = statements + [statement]
    if _match_kind(TK_COMMA) == false then break end if
    if _tok_kind_id(_peek()) == TK_SEMI then
      _set_error("Expected a for-header declaration after ','", _tok_pos(_peek()))
      return
    end if
  end while
  return statements
end function

// A three-clause loop is lowered directly to existing scoped If/While nodes.
// The first-pass flag puts updates at the next iteration's entry: continue
// reaches them once, while break/return/error propagation leave without them.
// If(cond) preserves MiniLang truthiness (including overloaded ! being inert)
// and gives the user body its own scope, separate from initializer/update names.
/// Lower a three-clause loop to scoped If and While nodes with continue-safe updates.
/// @internal
function _modern_cfor(start)
  global _modern_for_id
  _modern_for_id = _modern_for_id + 1
  hidden = "$ml2_for_first_" + _modern_for_id
  initializers = _modern_for_initializers()
  if _has_error() then return end if
  _expect_kind(TK_SEMI)
  if _has_error() then return end if
  condition = t.ast_leaf_new("Bool", true, start, _filename)
  if _tok_kind_id(_peek()) != TK_SEMI then condition = _parse_expr(0) end if
  if _has_error() then return end if
  _expect_kind(TK_SEMI)
  if _has_error() then return end if
  updates = _modern_for_statements(TK_RPAREN)
  if _has_error() then return end if
  _expect_kind(TK_RPAREN)
  if _has_error() then return end if
  body = _modern_body()
  if _has_error() then return end if
  first_value = t.ast_leaf_new("Bool", true, start, _filename)
  first_init = Assign("Assign", hidden, first_value, void, false, start, _filename)
  first_ref = t.ast_leaf_new("Var", hidden, start, _filename)
  // This branch only runs with the private flag true. Reading it before its
  // write also makes the existing lazy-iterator closure analysis capture it.
  first_done = Assign("Assign", hidden, Unary("Unary", "not", first_ref, start, _filename), void, false, start, _filename)
  update_branch = If("If", first_ref, [first_done], [], updates, start, _filename)
  body_branch = If("If", condition, body, [], [Break("Break", 1, start, _filename)], start, _filename)
  loop_node = While("While", t.ast_leaf_new("Bool", true, start, _filename), [update_branch, body_branch], start, _filename)
  return If("If", t.ast_leaf_new("Bool", true, start, _filename), initializers + [first_init, loop_node], [], [], start, _filename)
end function

/// Dispatch Modern declarations and control flow into the shared statement AST.
/// @internal
function _modern_statement()
  global _func_depth, _ns_depth
  tok = _peek()
  start = _tok_pos(tok)
  word = _tok_value(tok)
  if _tok_kind_id(tok) == TK_OP and word == "@" then return _attributed_function(start) end if
  if _modern_word("if") then
    _advance()
    cond = _modern_condition()
    if _has_error() then return end if
    yes = _modern_body()
    if _has_error() then return end if
    elifs = []
    no = []
    while _modern_word("else")
      _advance()
      if _modern_word("if") then
        _advance()
        ec = _modern_condition()
        if _has_error() then return end if
        eb = _modern_body()
        if _has_error() then return end if
        elifs = elifs + [[ec, eb]]
      else
        no = _modern_body()
        if _has_error() then return end if
        break
      end if
    end while
    return If("If", cond, yes, elifs, no, start, _filename)
  end if
  if _modern_word("while") then
    _advance()
    cond = _modern_condition()
    if _has_error() then return end if
    body = _modern_body()
    if _has_error() then return end if
    return While("While", cond, body, start, _filename)
  end if
  if _modern_word("do") then
    _advance()
    body = _modern_body()
    if _has_error() then return end if
    _expect_value(TK_KW, "while")
    if _has_error() then return end if
    cond = _modern_condition()
    if _has_error() then return end if
    _modern_semicolon()
    if _has_error() then return end if
    return DoWhile("DoWhile", body, cond, start, _filename)
  end if
  if _modern_word("for") or _modern_word("foreach") then
    is_each = word == "foreach"
    _advance()
    _expect_kind(TK_LPAREN)
    if _has_error() then return end if
    if is_each == false and (_tok_kind_id(_peek()) != TK_IDENT or _tok_value(_peek2()) != "in") then
      return _modern_cfor(start)
    end if
    name = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    _expect_value(TK_KW, "in")
    if _has_error() then return end if
    first = _parse_expr(0)
    if _has_error() then return end if
    last = 0
    if is_each == false then
      _expect_value(TK_OP, "..=")
      if _has_error() then return end if
      last = _parse_expr(0)
      if _has_error() then return end if
    end if
    _expect_kind(TK_RPAREN)
    if _has_error() then return end if
    body = _modern_body()
    if _has_error() then return end if
    if is_each then return ForEach("ForEach", _tok_value(name), first, body, start, _filename) end if
    return For("For", _tok_value(name), first, last, body, start, _filename)
  end if
  if _modern_word("switch") or (_modern_word("match") and _tok_kind_id(_peek2()) == TK_LPAREN and _modern_match_ahead()) then return _modern_switch(start) end if
  if _modern_word("package") then
    node = _parse_stmt_package(start, tok)
    if _has_error() then return end if
    _modern_semicolon()
    return node
  end if
  if _modern_word("import") then
    node = _parse_stmt_import(start, tok)
    if _has_error() then return end if
    _modern_semicolon()
    return node
  end if
  if _modern_word("namespace") then
    if _func_depth > 0 then _set_error("'namespace' is only permitted at the top level", start) return end if
    _advance()
    name = _parse_dotted_name()
    if _has_error() then return end if
    _ns_depth = _ns_depth + 1
    body = _modern_body(true)
    _ns_depth = _ns_depth - 1
    if _has_error() then return end if
    return NamespaceDef("NamespaceDef", name, body, start, _filename)
  end if
  if _modern_word("const") then
    node = _parse_stmt_const(start, tok)
    if _has_error() then return end if
    _modern_semicolon()
    return node
  end if
  if _modern_word("synchronized") and _tok_kind_id(_peek2()) == TK_LPAREN then
    _advance()
    lock_value = _modern_condition()
    if _has_error() then return end if
    body = _modern_body()
    if _has_error() then return end if
    return SynchronizedBlock("SynchronizedBlock", lock_value, body, 0, start, _filename)
  end if
  if _modern_word("synchronized") and _tok_kind_id(_peek2()) == TK_IDENT and _tok_value(_peek3()) == "=" then
    node = _parse_stmt_synchronized(start, tok)
    if _has_error() then return end if
    _modern_semicolon()
    return node
  end if
  if _modern_word("print") then
    _advance()
    expr = _modern_condition()
    if _has_error() then return end if
    _modern_semicolon()
    if _has_error() then return end if
    return Print("Print", expr, start, _filename)
  end if
  if _modern_word("break") or _modern_word("continue") or _modern_word("global") or _modern_word("return") or _modern_word("yield") or _modern_word("defer") then
    node = 0
    if word == "break" then node = _parse_stmt_break(start, tok) end if
    if word == "continue" then node = _parse_stmt_continue(start, tok) end if
    if word == "global" then node = _parse_stmt_global(start, tok) end if
    if word == "return" then node = _parse_stmt_return(start, tok) end if
    if word == "yield" then node = _parse_stmt_yield(start, tok) end if
    if word == "defer" then node = _parse_stmt_defer(start, tok) end if
    if _has_error() then return end if
    _modern_semicolon()
    return node
  end if
  if _modern_word("extern") then return _modern_extern(start) end if
  if _modern_word("struct") or _modern_word("class") or _modern_word("binary") or _modern_word("abstract") or _modern_word("final") then
    // 'struct' also names a contract; distinguish its declaration header.
    if word != "struct" or (_tok_kind_id(_peek2()) == TK_IDENT and _tok_value(_peek3()) != "=" and _tok_kind_id(_peek3()) != TK_LPAREN) then return _modern_struct(start) end if
  end if
  if _modern_word("interface") then return _modern_interface(start) end if
  if _modern_word("enum") and _tok_value(_peek3()) == "{" then return _modern_enum(start) end if
  if _modern_word("checked") then
    _advance()
    _expect_value(TK_OP, "<")
    if _has_error() then return end if
    result = _parse_type_ref()
    if _has_error() then return end if
    _modern_require_type_close()
    if _has_error() then return end if
    return _modern_binding(start, result, 0)
  end if
  if _tok_kind_id(tok) == TK_IDENT and word == "asm" and (_tok_value(_peek2()) == "x64" or _tok_value(_peek2()) == "unsafe") then
    expr = _parse_asm_expr()
    if _has_error() then return end if
    _modern_semicolon()
    if _has_error() then return end if
    return ExprStmt("ExprStmt", expr, start, _filename)
  end if
  declaration_end = _modern_type_end(_peek())
  has_modifiers = _modern_word("inline") or _modern_word("async") or _modern_word("iterator") or _modern_word("synchronized") or (_modern_word("lazy") and _modern_lazy_modifier_ahead())
  if has_modifiers or (declaration_end >= 0 and _tok_kind_id(declaration_end) == TK_IDENT) then
    modifiers = []
    if has_modifiers then modifiers = _modern_modifiers() end if
    if _has_error() then return end if
    result = _modern_contract()
    if _has_error() then return end if
    if _tok_kind_id(_peek2()) == TK_LPAREN then
      name = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      return _modern_function(start, modifiers, result, _tok_value(name))
    end if
    if len(modifiers) > 0 then _set_error("Function modifiers require a function declaration", start) return end if
    return _modern_binding(start, result, 1)
  end if
  if _tok_kind_id(tok) == TK_IDENT or _modern_word("new") or word == "++" or word == "--" then return _modern_assignment(start) end if
  _set_error("Unknown Modern statement: " + _tok_desc(tok), start)
end function

/// Distinguish a match statement from a call by its following brace-delimited body.
/// @internal
function _modern_match_ahead()
  j = _peek() + 1
  depth = 0
  while _tok_kind_id(j) != TK_EOF
    if _tok_kind_id(j) == TK_LPAREN then depth = depth + 1 end if
    if _tok_kind_id(j) == TK_RPAREN then
      depth = depth - 1
      if depth == 0 then return _tok_value(j + 1) == "{" end if
    end if
    j = j + 1
  end while
  return false
end function

/// Collect value or inclusive-range cases and a default block into a Switch node.
/// @internal
function _modern_switch(start)
  _advance()
  value = _modern_condition()
  if _has_error() then return end if
  _expect_value(TK_OP, "{")
  if _has_error() then return end if
  cases = []
  default_body = []
  while _match_value(TK_OP, "}") == false
    if _match_kind(TK_SEMI) then continue end if
    case_pos = _tok_pos(_peek())
    if _match_value(TK_KW, "default") then
      _expect_value(TK_OP, ":")
      if _has_error() then return end if
      default_body = _modern_body()
      if _has_error() then return end if
      continue
    end if
    _expect_value(TK_KW, "case")
    if _has_error() then return end if
    first = _parse_expr(0)
    if _has_error() then return end if
    kind = "values"
    values = [first]
    last = 0
    if _match_value(TK_OP, "..=") then
      kind = "range"
      values = []
      last = _parse_expr(0)
      if _has_error() then return end if
    else
      while _match_kind(TK_COMMA)
        if _tok_value(_peek()) == ":" then break end if
        item = _parse_expr(0)
        if _has_error() then return end if
        values = values + [item]
      end while
    end if
    _expect_value(TK_OP, ":")
    if _has_error() then return end if
    body = _modern_body()
    if _has_error() then return end if
    range_start = 0
    if kind == "range" then range_start = first end if
    cases = cases + [SwitchCase("SwitchCase", kind, values, range_start, last, body, case_pos, _filename)]
  end while
  return Switch("Switch", value, cases, default_body, start, _filename)
end function

/// Parse inherited interfaces and type-first method signatures at declaration scope.
/// @internal
function _modern_interface(start)
  if _func_depth > 0 then _set_error("'interface' is only allowed at declaration scope", start) return end if
  _advance()
  name = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  bases = []
  if _match_value(TK_KW, "extends") then
    while true
      base = _parse_type_ref()
      if _has_error() then return end if
      if base[1] then _set_error("A base interface cannot be optional", start) return end if
      bases = bases + [base[0]]
      if _match_kind(TK_COMMA) == false then break end if
    end while
  end if
  _expect_value(TK_OP, "{")
  if _has_error() then return end if
  methods = []
  while _match_value(TK_OP, "}") == false
    if _match_kind(TK_SEMI) then continue end if
    mpos = _tok_pos(_peek())
    attributes = _function_attributes()
    if _has_error() then return end if
    result = _modern_contract()
    if _has_error() then return end if
    method_name = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    method = _modern_function(mpos, [], result, _tok_value(method_name), true, true)
    if _has_error() then return end if
    method.attributes = attributes
    methods = methods + [method]
  end while
  return InterfaceDef("InterfaceDef", _tok_value(name), methods, start, _filename, bases)
end function

/// Collect struct or class members, inheritance, layout and visibility metadata.
/// @internal
function _modern_struct(start)
  is_binary = _match_value(TK_KW, "binary")
  class_modifier = ""
  if _modern_word("abstract") or _modern_word("final") then class_modifier = _tok_value(_advance()) end if
  kind_tok = _advance()
  kind = _tok_value(kind_tok)
  is_class = kind == "class"
  if (kind != "class" and kind != "struct") or (class_modifier != "" and is_class == false) then
    _set_error("Expected a struct or class declaration", _tok_pos(kind_tok))
    return
  end if
  name_tok = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  name = _tok_value(name_tok)
  base = void
  if is_class and _match_value(TK_KW, "extends") then
    tref = _parse_type_ref()
    if _has_error() then return end if
    if tref[1] then _set_error("A base class cannot be optional", start) return end if
    base = tref[0]
  end if
  interfaces = []
  if _match_value(TK_KW, "implements") then
    while true
      iface = _parse_type_ref()
      if _has_error() then return end if
      if iface[1] then _set_error("An implemented interface cannot be optional", start) return end if
      interfaces = interfaces + [iface[0]]
      if _match_kind(TK_COMMA) == false then break end if
    end while
  end if
  _expect_value(TK_OP, "{")
  if _has_error() then return end if
  fields = []
  field_types = []
  field_optionals = []
  field_defaults = []
  field_visibility = []
  methods = []
  method_visibility = []
  overrides = []
  abstract_methods = []
  final_methods = []
  properties = []
  events = []
  while _match_value(TK_OP, "}") == false
    if _match_kind(TK_SEMI) then continue end if
    if _tok_kind_id(_peek()) == TK_EOF then _set_error("Type body is missing '}'", _tok_pos(_peek())) return end if
    member_pos = _tok_pos(_peek())
    attributes = _function_attributes()
    if _has_error() then return end if
    modifiers = _modern_modifiers()
    if _has_error() then return end if
    visibility = "public"
    visibility_seen = false
    for each modifier in modifiers
      if modifier == "public" or modifier == "private" or modifier == "protected" then
        if visibility_seen then _set_error("Duplicate visibility modifier", member_pos) return end if
        if is_class == false then _set_error("Visibility modifiers require a class", member_pos) return end if
        visibility = modifier
        visibility_seen = true
      end if
      if is_class == false and (modifier == "override" or modifier == "abstract" or modifier == "final") then _set_error("'" + modifier + "' is only valid in a class", member_pos) return end if
    end for
    if is_class and _tok_kind_id(_peek()) == TK_IDENT and _tok_value(_peek()) == name and _tok_kind_id(_peek2()) == TK_LPAREN then
      _advance()
      internal = _constructor_name(name, visibility, len(methods))
      node = _modern_function(member_pos, modifiers, [void, false], internal, true, false, true)
      if _has_error() then return end if
      node.attributes = attributes
      methods = methods + [node]
      method_visibility = method_visibility + [[internal, "public"]]
      continue
    end if
    if _modern_word("event") and _tok_kind_id(_peek2()) == TK_IDENT then
      _advance()
      if not is_class or is_binary or len(attributes) > 0 or len(modifiers) > 0 then
        _set_error("Events require an ordinary class and public declaration", member_pos)
        return
      end if
      event = _tok_value(_expect_kind(TK_IDENT))
      _expect_kind(TK_LPAREN)
      if _has_error() then return end if
      parameters = _modern_parameters()
      if _has_error() then return end if
      generated = _event_members(event, parameters, member_pos)
      if _has_error() then return end if
      _modern_semicolon()
      if _has_error() then return end if
      fields = fields + [generated[0]]
      field_types = field_types + [void]
      field_optionals = field_optionals + [false]
      field_defaults = field_defaults + [ArrayLit("ArrayLit", [], false, 0, "")]
      field_visibility = field_visibility + ["private"]
      methods = methods + generated[1]
      method_visibility = method_visibility + [["subscribe_" + event, "public"], ["unsubscribe_" + event, "public"], ["emit_" + event, "private"]]
      events = events + [event]
      continue
    end if
    property_member = false
    if _modern_word("property") then
      type_end = _modern_type_end(_peek2())
      property_member = type_end >= 0 and _tok_kind_id(type_end) == TK_IDENT
    end if
    if property_member then
      if not is_class or is_binary then
        _set_error("Properties require an ordinary class", member_pos)
        return
      end if
      _advance()
    end if
    result = _modern_contract()
    if _has_error() then return end if
    if _match_value(TK_KW, "operator") then
      if visibility != "public" then _set_error("Operator methods must be public", member_pos) return end if
      for each modifier in modifiers
        if modifier != "inline" and modifier != "public" then _set_error("Invalid operator modifier", member_pos) return end if
      end for
      node = _modern_operator(member_pos, name, result, modifiers, methods)
      if _has_error() then return end if
      node.attributes = attributes
      methods = methods + [node]
      continue
    end if
    member_tok = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    member_name = _tok_value(member_tok)
    if _tok_kind_id(_peek()) == TK_LPAREN then
      if property_member then
        _set_error("Expected a property initializer or ';'", member_pos)
        return
      end if
      if s.startsWith(member_name, "__operator_") then _set_error("Method names beginning with '__operator_' are reserved", member_pos) return end if
      is_override = _contains(modifiers, "override")
      is_abstract = _contains(modifiers, "abstract")
      is_final = _contains(modifiers, "final")
      if is_abstract and (is_final or is_override) then _set_error("An abstract method cannot be final or override", member_pos) return end if
      if _contains(modifiers, "static") and (is_override or is_abstract) then _set_error("A static method cannot be abstract or override an instance method", member_pos) return end if
      node = _modern_function(member_pos, modifiers, result, member_name, true)
      if _has_error() then return end if
      node.attributes = attributes
      node._method_modifiers = [visibility, is_override, is_abstract, is_final]
      methods = methods + [node]
      method_visibility = method_visibility + [[member_name, visibility]]
      if is_override then overrides = overrides + [member_name] end if
      if is_abstract then abstract_methods = abstract_methods + [member_name] end if
      if is_final then final_methods = final_methods + [member_name] end if
    else
      if len(attributes) > 0 then
        _set_error("Attributes require a function declaration", member_pos)
        return
      end if
      if property_member then properties = properties + [member_name] end if
      for each modifier in modifiers
        if modifier != "public" and modifier != "private" and modifier != "protected" then _set_error("Invalid field modifier '" + modifier + "'", member_pos) return end if
      end for
      default_value = void
      if _match_value(TK_OP, "=") then
        default_value = _parse_expr(0)
        if _has_error() then return end if
      end if
      _modern_semicolon()
      if _has_error() then return end if
      fields = fields + [member_name]
      field_types = field_types + [result[0]]
      field_optionals = field_optionals + [result[1]]
      field_defaults = field_defaults + [default_value]
      field_visibility = field_visibility + [visibility]
    end if
  end while
  return StructDef("StructDef", name, fields, methods, field_types, field_optionals, field_defaults, interfaces, [], start, _filename, base, is_class, overrides, [], class_modifier == "abstract", class_modifier == "final", field_visibility, method_visibility, abstract_methods, final_methods, [], [], "", -1, -1, is_binary, properties, events)
end function

/// Validate typed operator signatures and create uniquely named static method nodes.
/// @internal
function _modern_operator(start, owner, result, modifiers, methods)
  global _func_depth
  op_tok = _advance()
  op_symbol = _tok_value(op_tok)
  if _tok_kind_id(op_tok) != TK_OP and op_symbol != "not" then _set_error("Expected a supported operator", _tok_pos(op_tok)) return end if
  if op_symbol == "not" and _source[_tok_pos(op_tok)] != "!" then _set_error("Use '!' for the Modern not operator", _tok_pos(op_tok)) return end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  parsed = _modern_parameters()
  if _has_error() then return end if
  base_name = operator_method_name(op_symbol, len(parsed.names))
  if base_name == "" then _set_error("Operator '" + op_symbol + "' does not support " + len(parsed.names) + " operand(s)", start) return end if
  if parsed.variadic_index >= 0 then _set_error("Operator parameters cannot be variadic or have default values", start) return end if
  for i = 0 to len(parsed.names) - 1
    if typeof(parsed.types[i]) != "string" or parsed.optionals[i] then _set_error("Every operator operand requires a non-optional type", start) return end if
    if typeof(parsed.defaults[i]) != "void" then _set_error("Operator parameters cannot be variadic or have default values", start) return end if
  end for
  first_type = parsed.types[0]
  dot = s.lastIndexOf(first_type, ".")
  if dot >= 0 then first_type = s.substr(first_type, dot + 1, len(first_type) - dot - 1) end if
  if first_type != owner then _set_error("The first operator operand must have the owning struct type '" + owner + "'", start) return end if
  if typeof(result[0]) != "string" or result[1] then _set_error("Operator declarations require an explicit non-optional return type", start) return end if
  result_name = s.toLowerAscii(result[0])
  if result_name == "void" then _set_error("Operator return types cannot be void", start) return end if
  if (op_symbol == "==" or op_symbol == "!=" or op_symbol == "<" or op_symbol == "<=" or op_symbol == ">" or op_symbol == ">=" or op_symbol == "not") and result_name != "bool" and result_name != "boolean" then _set_error("Operator '" + op_symbol + "' must return bool", start) return end if
  count = 0
  for each existing in methods
    if s.startsWith(existing.name, base_name + "__overload_") then
      count = count + 1
      same = len(existing.param_types) == len(parsed.types)
      if same then
        for i = 0 to len(parsed.types) - 1
          if existing.param_types[i] != parsed.types[i] then same = false break end if
        end for
      end if
      if same then _set_error("Duplicate operator '" + op_symbol + "' signature", start) return end if
    end if
  end for
  _func_depth = _func_depth + 1
  body = _modern_body()
  _func_depth = _func_depth - 1
  if _has_error() then return end if
  return _new_function_node(base_name + "__overload_" + count, parsed.names, body, true, _contains(modifiers, "inline"), false, parsed.types, parsed.optionals, parsed.defaults, -1, result[0], false, false, false, start, _filename)
end function

/// Preserve enum variant names and explicit value expressions in an EnumDef node.
/// @internal
function _modern_enum(start)
  _advance()
  name = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_value(TK_OP, "{")
  if _has_error() then return end if
  variants = []
  values = []
  while _match_kind(TK_SEMI)
  end while
  if _match_value(TK_OP, "}") == false then
    while true
      variant = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      value = void
      if _match_value(TK_OP, "=") then
        value = _parse_expr(0)
        if _has_error() then return end if
      end if
      variants = variants + [_tok_value(variant)]
      values = values + [value]
      while _match_kind(TK_SEMI)
      end while
      if _match_value(TK_OP, "}") then break end if
      _expect_kind(TK_COMMA)
      if _has_error() then return end if
      while _match_kind(TK_SEMI)
      end while
      if _match_value(TK_OP, "}") then break end if
    end while
  end if
  return EnumDef("EnumDef", _tok_value(name), variants, values, start, _filename)
end function

/// Read an identifier or keyword spelling for a foreign-function ABI type.
/// @internal
function _modern_abi_type()
  tok = _advance()
  if _tok_kind_id(tok) != TK_IDENT and _tok_kind_id(tok) != TK_KW then _set_error("Expected ABI type name", _tok_pos(tok)) return end if
  return _tok_value(tok)
end function

/// Parse foreign function signatures or native struct field layouts.
/// @internal
function _modern_extern(start)
  if _func_depth > 0 then _set_error("'extern' is only allowed at top-level / inside namespace", start) return end if
  _advance()
  if _match_value(TK_KW, "struct") then
    name = _expect_kind(TK_IDENT)
    if _has_error() then return end if
    _expect_value(TK_OP, "{")
    if _has_error() then return end if
    fields = []
    types = []
    while _match_value(TK_OP, "}") == false
      if _match_kind(TK_SEMI) then continue end if
      field_type = _modern_abi_type()
      if _has_error() then return end if
      field_name = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      _modern_semicolon()
      if _has_error() then return end if
      fields = fields + [_tok_value(field_name)]
      types = types + [field_type]
    end while
    return StructDef("StructDef", _tok_value(name), fields, [], [], [], [], [], types, start, _filename, void, false, [], [], false, false, [], [], [], [], [], [], "", -1, -1, false)
  end if
  result = _modern_abi_type()
  if _has_error() then return end if
  name = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  params = []
  if _match_kind(TK_RPAREN) == false then
    while true
      is_out = _match_value(TK_KW, "out")
      ty = _modern_abi_type()
      if _has_error() then return end if
      parameter_name = 0
      if _tok_kind_id(_peek()) == TK_IDENT then parameter_name = _tok_value(_advance()) end if
      params = params + [ExternParam("ExternParam", parameter_name, ty, is_out)]
      if _match_kind(TK_COMMA) then
        if _match_kind(TK_RPAREN) then break end if
        continue
      end if
      _expect_kind(TK_RPAREN)
      if _has_error() then return end if
      break
    end while
  end if
  _expect_value(TK_KW, "from")
  if _has_error() then return end if
  dll_tok = _expect_kind(TK_STRING)
  if _has_error() then return end if
  dll = _decode_string_token(dll_tok)
  if _has_error() then return end if
  op_symbol = 0
  if _match_value(TK_KW, "symbol") then
    symbol_tok = _expect_kind(TK_STRING)
    if _has_error() then return end if
    op_symbol = _decode_string_token(symbol_tok)
    if _has_error() then return end if
  end if
  variadic_fixed = -1
  if _tok_value(_peek()) == "variadic" then
    _advance()
    count_tok = _expect_kind(TK_NUMBER)
    if _has_error() then return end if
    if _match_number_has_dot(_tok_value(count_tok)) then
      _set_error("variadic expects an integer fixed-argument count", _tok_pos(count_tok))
      return
    end if
    variadic_fixed = _parse_int_literal(_tok_value(count_tok))
    if typeof(variadic_fixed) != "int" or variadic_fixed < 0 or variadic_fixed > len(params) then
      _set_error("variadic fixed-argument count exceeds the declared parameters", _tok_pos(count_tok))
      return
    end if
  end if
  _modern_semicolon()
  if _has_error() then return end if
  return ExternFunctionDef("ExternFunctionDef", _tok_value(name), params, dll, op_symbol, result, variadic_fixed, start, _filename)
end function

/// Collect Modern x64 assembly operands, result contracts and instruction records.
/// @internal
function _modern_parse_asm()
  start = _tok_pos(_advance())
  unsafe = false
  if _tok_value(_peek()) == "unsafe" then _advance() unsafe = true end if
  arch = _expect_kind(TK_IDENT)
  if _has_error() then return end if
  if _tok_value(arch) != "x64" then _set_error("Inline asm currently supports x64 only", _tok_pos(arch)) return end if
  result = ["void", false]
  if _match_value(TK_OP, "<") then
    result = _parse_type_ref()
    if _has_error() then return end if
    _modern_require_type_close()
    if _has_error() then return end if
  end if
  _expect_kind(TK_LPAREN)
  if _has_error() then return end if
  args = []
  names = []
  types = []
  optionals = []
  modes = []
  if _match_kind(TK_RPAREN) == false then
    while true
      mode = _advance()
      mode_name = _tok_value(mode)
      if mode_name != "in" and mode_name != "inout" and mode_name != "scratch" then _set_error("asm operand expects 'in', 'inout' or 'scratch'", _tok_pos(mode)) return end if
      tref = _parse_type_ref()
      if _has_error() then return end if
      name_tok = _expect_kind(TK_IDENT)
      if _has_error() then return end if
      name = _tok_value(name_tok)
      if name == "result" or _contains(names, name) then _set_error("duplicate or reserved asm operand name", _tok_pos(name_tok)) return end if
      if mode_name == "scratch" and ((tref[0] != "int" and tref[0] != "bool" and tref[0] != "float") or tref[1]) then _set_error("asm scratch operands require int, bool or float", _tok_pos(name_tok)) return end if
      if mode_name == "scratch" then
        args = args + [t.ast_leaf_new("Num", 0, _tok_pos(name_tok), _filename)]
      else
        args = args + [t.ast_leaf_new("Var", name, _tok_pos(name_tok), _filename)]
      end if
      names = names + [name]
      types = types + [tref[0]]
      optionals = optionals + [tref[1]]
      modes = modes + [mode_name]
      if _match_kind(TK_RPAREN) then break end if
      _expect_kind(TK_COMMA)
      if _has_error() then return end if
    end while
  end if
  _expect_value(TK_OP, "{")
  if _has_error() then return end if
  instructions = []
  while _match_value(TK_OP, "}") == false
    op = _advance()
    if _tok_kind_id(op) != TK_IDENT and _tok_kind_id(op) != TK_KW then _set_error("Expected asm instruction", _tok_pos(op)) return end if
    if _isIdentStart(_source[_tok_pos(op)]) == false then _set_error("asm instructions use mnemonic names, not expression operators", _tok_pos(op)) return end if
    operands = []
    while _tok_kind_id(_peek()) != TK_SEMI
      parts = ""
      while _tok_kind_id(_peek()) != TK_COMMA and _tok_kind_id(_peek()) != TK_SEMI
        if _tok_kind_id(_peek()) == TK_EOF or _tok_value(_peek()) == "}" then _set_error("asm instruction requires ';'", _tok_pos(_peek())) return end if
        parts = parts + _tok_value(_advance())
      end while
      if parts == "" then _set_error("empty asm operand", _tok_pos(_peek())) return end if
      operands = operands + [parts]
      if _match_kind(TK_COMMA) == false then break end if
      if _tok_kind_id(_peek()) == TK_SEMI then _set_error("empty asm operand", _tok_pos(_peek())) return end if
    end while
    _modern_semicolon()
    if _has_error() then return end if
    if len(operands) > 2 then _set_error("asm instructions support at most two operands", _tok_pos(op)) return end if
    instructions = instructions + [[_tok_value(op), operands]]
  end while
  return AsmExpr("AsmExpr", args, names, types, optionals, modes, result[0], result[1], instructions, unsafe, start, _filename)
end function

/// Split a type-first compile option into its name, declared type and default expression.
/// @internal
function _modern_option_parts(argument, filename, pos)
  eq = s.indexOf(argument, "=", 0)
  if typeof(eq) != "int" or eq <= 0 or eq + 1 >= len(argument) then return ParseError("#option expects bool|int|string NAME = expression", pos, filename) end if
  left = s.trim(_substr(argument, 0, eq))
  i = 0
  while i < len(left) and left[i] != " " and left[i] != "\t"
    i = i + 1
  end while
  ty = _substr(left, 0, i)
  name = s.trim(_substr(left, i, len(left) - i))
  value = s.trim(_substr(argument, eq + 1, len(argument) - eq - 1))
  if (ty != "bool" and ty != "int" and ty != "string") or _compile_valid_name(name) == false or value == "" then return ParseError("#option expects bool|int|string NAME = expression", pos, filename) end if
  return [name, ty, value]
end function

/// Parse positioned Modern tokens into shared program statements with optional recovery.
///
/// Returns a statement array or first ParseError, or a ParseKeepResult in recovery mode.
/// @param source Original source text corresponding to the supplied tokens.
/// @param filename Source filename attached to AST nodes and diagnostics.
/// @param tokens TokenArena from the Modern lexer, or its ParseError result.
/// @param collect_errors Recover after syntax errors and return a ParseKeepResult when true.
/// @param max_errors Diagnostic limit in recovery mode; invalid or non-positive values use 50.
function parse_modern_program_tokens(source, filename, tokens, collect_errors = false, max_errors = 50)
  global _modern_mode, _seen_nonpackage_toplevel_stmt, _i
  if typeof(tokens) == "struct" and typeof(try(tokens.message)) == "string" then
    tokens.filename = filename
    if collect_errors then return ParseKeepResult([], [tokens]) end if
    return tokens
  end if
  limit = max_errors
  if typeof(limit) != "int" or limit <= 0 then limit = 50 end if
  _reset(tokens, source, filename, collect_errors, limit)
  _modern_mode = true
  chunks = []
  tail = []
  while _tok_kind_id(_peek()) != TK_EOF
    if _match_kind(TK_SEMI) then continue end if
    before = _i
    stmt = _modern_statement()
    if _has_error() then
      if collect_errors == false then
        _modern_mode = false
        return _last_error
      end if
      _record_error(_last_error)
      _clear_error()
      _modern_sync()
      if _i == before or _tok_value(_peek()) == "}" then _advance() end if
      if len(_errors) >= limit then break end if
    else
      app = _chunked_push(chunks, tail, stmt, 128)
      chunks = app[0]
      tail = app[1]
      if stmt.node_kind != "NamespaceDecl" then _seen_nonpackage_toplevel_stmt = true end if
    end if
  end while
  _modern_mode = false
  program = _chunked_finish(chunks, tail)
  if collect_errors then return ParseKeepResult(program, _errors) end if
  return program
end function

/// Report constructor syntax requiring validation before optimization.
///
/// Returns whether Modern new syntax has been encountered by the parser.
function has_modern_constructors()
  return _modern_constructor_syntax_seen
end function
