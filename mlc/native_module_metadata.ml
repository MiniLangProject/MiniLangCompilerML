// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
//! Canonical, data-only native import interfaces and compatibility identities.
package mlc.native_module_metadata
import mlc.native_module as native_module_wire
import mlc.native_module_ast as native_module_ast
import mlc.tools as t
import mlc.library_types as native_library_types
import mlc.minilang_parser as parser
import std.checksum.crc32 as crc32
import std.checksum.crc32c as crc32c
import std.string as s
import std.sort as native_sort

/// Build error 1661 carrying the given validation message.
/// @param message Text stored in the returned error value.
function _error(message)
  return error(1661, message)
end function

/// Spell a module record id as the synthetic filename used inside canonical ASTs.
/// @param id Module record identifier such as f:name or p:package.
function canonical_filename(id)
  return "<native:" + id + ">"
end function

/// Format a value as eight lowercase hexadecimal digits.
/// @param value Integer to render in base 16.
function _hex32(value)
  digits = "0123456789abcdef"
  result = ""
  shift = 28
  while shift >= 0
    result = result + digits[(value >> shift) & 15]
    shift = shift - 4
  end while
  return result
end function

/// Derive the v1 descriptor getter export name from both checksums of a record id.
/// @param id Module record identifier whose checksums build the symbol.
function getter_symbol(id)
  value = bytes(id)
  return "__ml_native_" + _hex32(crc32.compute(value)) + _hex32(crc32c.compute(value)) + "_v1"
end function

/// Checksum the wire encoding of a value into a CRC32/CRC32C pair, or propagate an encoding error.
/// @param value Data to encode and checksum.
function identity(value)
  encoded = try(native_module_wire.encode_data(value))
  if typeof(encoded) == "error" then return encoded end if
  return [crc32.compute(encoded), crc32c.compute(encoded)]
end function

/// Compare two two-element checksum pairs for equality.
/// @param left First checksum pair.
/// @param right Second checksum pair.
function same_identity(left, right)
  return typeof(left) == "array" and typeof(right) == "array" and len(left) == 2 and len(right) == 2 and left[0] == right[0] and left[1] == right[1]
end function

/// Accept only integers inside the unsigned 32-bit checksum range.
/// @param value Candidate checksum value.
function _valid_crc(value)
  return typeof(value) == "int" and value >= 0 and value <= 0xFFFFFFFF
end function

/// Operate on portable AST data, so compact arena nodes remain untouched.
/// @param value Portable AST value to canonicalize.
/// @param filename Synthetic filename written into _filename fields.
function _canonical(value, filename)
  if typeof(value) != "array" then return value end if
  // The items array is a payload, not another tagged record. In particular,
  // ordinary names such as ["node", "x", "y"] must not become an AST node.
  if len(value) == 2 and value[0] == "array" then
    items = value[1]
    result = array(len(items))
    if len(items) > 0 then
      for i = 0 to len(items) - 1
        result[i] = _canonical(items[i], filename)
      end for
    end if
    return ["array", result]
  end if
  if len(value) == 3 and value[0] == "node" then
    fields = value[2]
    result = array(len(fields))
    if len(fields) > 0 then
      for i = 0 to len(fields) - 1
        pair = fields[i]
        child = pair[1]
        if pair[0] == "_filename" then
          child = filename
        else if pair[0] == "_pos" then
          child = 0
        else
          child = _canonical(child, filename)
        end if
        result[i] = [pair[0], child]
      end for
    end if
    return ["node", value[1], result]
  end if
  result = array(len(value))
  if len(value) > 0 then
    for i = 0 to len(value) - 1
      result[i] = _canonical(value[i], filename)
    end for
  end if
  return result
end function

/// Preserve fixed binding declarations without retaining their initializer.
/// @param value Declaration expression that may carry a fixed-binding guard.
/// @param filename Synthetic filename for the placeholder node.
function _global_placeholder(value, filename)
  placeholder = ["node", "VoidLit", [["_pos", 0], ["_filename", filename]]]
  if typeof(value) != "array" or len(value) != 3 or value[0] != "node" or value[1] != "TypeGuard" then return placeholder end if
  fixed = false
  for each pair in value[2]
    if pair[0] == "binding_write" and pair[1] == 1 then fixed = true end if
  end for
  if not fixed then return placeholder end if
  fields = []
  for each pair in value[2]
    if pair[0] == "expr" then
      fields = fields + [["expr", placeholder]]
    else
      fields = fields + [pair]
    end if
  end for
  return ["node", "TypeGuard", fields]
end function

/// Keep callable contracts/defaults and declarations, never user function bodies.
/// @param value Portable AST value to strip down to its interface.
/// @param filename Synthetic filename used for placeholder nodes.
/// @param declarations Whether declaration initializers become placeholders.
function _interface(value, filename, declarations = true)
  if typeof(value) != "array" then return value end if
  if len(value) == 2 and value[0] == "array" then
    items = value[1]
    result = array(len(items))
    if len(items) > 0 then
      for i = 0 to len(items) - 1
        result[i] = _interface(items[i], filename, declarations)
      end for
    end if
    return ["array", result]
  end if
  if len(value) == 3 and value[0] == "node" then
    kind = value[1]
    fields = value[2]
    result = array(len(fields))
    if len(fields) > 0 then
      for i = 0 to len(fields) - 1
        pair = fields[i]
        child = pair[1]
        if kind == "FunctionDef" and pair[0] == "body" then
          child = ["array", []]
        else if declarations and (kind == "Assign" or kind == "SynchronizedDecl") and pair[0] == "expr" then
          child = _global_placeholder(child, filename)
        else
          child = _interface(child, filename, kind == "NamespaceDef" and pair[0] == "body")
        end if
        result[i] = [pair[0], child]
      end for
    end if
    return ["node", kind, result]
  end if
  result = array(len(value))
  if len(value) > 0 then
    for i = 0 to len(value) - 1
      result[i] = _interface(value[i], filename, false)
    end for
  end if
  return result
end function

/// Match Python's parse-time contracts on an independent portable AST copy.
/// The real native parser applies these later, during language lowering.
/// @param value Portable AST value to contract-check.
/// @param in_interface True while traversing an interface body without implementations.
function _source_contracts(value, in_interface = false)
  if typeof(value) != "array" then return value end if
  // Traverse each array element in its own record context. Interpreting the
  // payload container as a node corrupts three-parameter/field name lists
  // beginning with "node" and can also rewrite their content identities.
  if len(value) == 2 and value[0] == "array" then
    items = value[1]
    result = array(len(items))
    if len(items) > 0 then
      for i = 0 to len(items) - 1
        child = try(_source_contracts(items[i], in_interface))
        if typeof(child) == "error" then return child end if
        result[i] = child
      end for
    end if
    return ["array", result]
  end if
  if len(value) == 3 and value[0] == "node" then
    kind = value[1]
    fields = value[2]
    result = array(len(fields))
    for i = 0 to len(fields) - 1
      pair = fields[i]
      child = try(_source_contracts(pair[1], in_interface or kind == "InterfaceDef"))
      if typeof(child) == "error" then return child end if
      result[i] = [pair[0], child]
    end for
    node = ["node", kind, result]
    if kind == "FunctionDef" and not in_interface then
      fn = try(native_module_ast.restore(node))
      if typeof(fn) == "error" then return fn end if
      fn = parser._lang_apply_parameter_contracts(fn)
      fn.body = parser._lang_guard_returns(fn.body, fn.return_type, fn.return_optional)
      return native_module_ast.project(fn)
    end if
    return node
  end if
  result = array(len(value))
  if len(value) > 0 then
    for i = 0 to len(value) - 1
      child = try(_source_contracts(value[i], in_interface))
      if typeof(child) == "error" then return child end if
      result[i] = child
    end for
  end if
  return result
end function

/// Project a module program into one canonical declaration record with content checksums.
/// @param id Module record identifier.
/// @param package_name Package the record belongs to; empty selects the public package.
/// @param program Projected AST of the module source.
function source_record(id, package_name, program)
  projected = try(native_module_ast.project(program))
  if typeof(projected) == "error" then return projected end if
  projected = try(_source_contracts(projected))
  if typeof(projected) == "error" then return projected end if
  filename = canonical_filename(id)
  full = _canonical(projected, filename)
  content_id = try(identity(full))
  if typeof(content_id) == "error" then return content_id end if
  public_package = package_name
  if package_name == "" then public_package = void end if
  return [id, public_package, _interface(full, filename), content_id]
end function

/// Compare two strings by raw byte order, shorter first on ties.
/// @param left First string.
/// @param right Second string.
function _string_less(left, right)
  first = bytes(left)
  second = bytes(right)
  count = len(first)
  if len(second) < count then count = len(second) end if
  if count > 0 then
    for index = 0 to count - 1
      if first[index] < second[index] then return true end if
      if first[index] > second[index] then return false end if
    end for
  end if
  return len(first) < len(second)
end function

/// Order table entries by comparing only their key fields.
/// @param left First entry whose key drives the comparison.
/// @param right Second entry whose key drives the comparison.
function _entry_less(left, right)
  return _string_less(left[0], right[0])
end function

/// Sort declaration records by identifier for deterministic output.
/// @param records Records to order.
function sorted_records(records)
  return native_sort.sortBy(records, _entry_less)
end function

/// Checksum the versioned API manifest built from target, entry, records, aliases, and dependencies.
/// @param target Compilation target name included in the checksum.
/// @param entry_id Entry record identifier.
/// @param records Declaration records reduced to id, package, and interface.
/// @param aliases Import alias pairs.
/// @param dependencies Native dependency identities.
function api_identity(target, entry_id, records, aliases, dependencies)
  api_records = array(len(records))
  if len(records) > 0 then
    for i = 0 to len(records) - 1
      row = records[i]
      api_records[i] = [row[0], row[1], row[2]]
    end for
  end if
  return identity([1, target, entry_id, api_records, aliases, dependencies])
end function

/// Read one named field from a projected node, falling back when it is absent.
/// @param node Projected AST node to inspect.
/// @param name Field key to look for.
/// @param fallback Value returned when the field is missing.
function _projected_field(node, name, fallback)
  if typeof(node) != "array" or len(node) != 3 or node[0] != "node" then return fallback end if
  for each pair in node[2]
    if pair[0] == name then return pair[1] end if
  end for
  return fallback
end function

/// Record every name declared by namespace and type declarations into the known map.
/// @param value Declaration array to walk.
/// @param prefix Current namespace prefix.
/// @param known One-element container holding the fastmap of known names.
function _declared_names(value, prefix, known)
  if typeof(value) != "array" or len(value) != 2 or value[0] != "array" then return end if
  for each node in value[1]
    if typeof(node) != "array" or len(node) != 3 or node[0] != "node" then continue end if
    name = _projected_field(node, "name", "")
    if node[1] == "NamespaceDecl" then
      prefix = name + "."
    else if node[1] == "NamespaceDef" then
      _declared_names(_projected_field(node, "body", void), prefix + name + ".", known)
    else if typeof(name) == "string" and name != "" then
      qualified = name
      if not s.contains(name, ".") then qualified = prefix + name end if
      known[0] = t.fastmap_set(known[0], qualified, true)
    end if
  end for
end function

/// Preserve globals created only by directives inside opaque function bodies.
/// Actual probe bindings already implement namespace/package/root resolution.
/// @param state Compiler state whose API checksum may need refreshing.
/// @param snapshot Metadata snapshot whose records gain synthetic global declarations.
function enrich_globals(state, snapshot)
  config = snapshot[0]
  metadata = snapshot[1]
  records = metadata[4]
  by_file = t.fastmap_new(32)
  known = [t.fastmap_new(64)]
  for each record in records
    by_file = t.fastmap_set(by_file, canonical_filename(record[0]), record)
    _declared_names(record[2], "", known)
  end for
  root = state.scope_stack[0]
  if t.arr_vec_is(root) then root = t.arr_vec_finish(root) end if
  additions = []
  for each binding in root
    node = try(binding.decl_node)
    if binding.kind != "global" or t.ast_kind(node) != "GlobalDecl" or t.fastmap_has(known[0], binding.name) then continue end if
    filename = t.fastmap_get(config.canonical_file_map, t.ast_filename(node), "")
    if t.fastmap_has(by_file, filename) then
      additions = additions + [[binding.name, filename]]
      known[0] = t.fastmap_set(known[0], binding.name, true)
    end if
  end for
  native_sort.sortBy(additions, _entry_less)
  for each addition in additions
    name = addition[0]
    filename = addition[1]
    value = parser.VoidLit("VoidLit", 0, filename)
    declaration = parser.Assign("Assign", name, value, void, false, 0, filename)
    projected = try(native_module_ast.project(declaration))
    if typeof(projected) == "error" then return projected end if
    record = t.fastmap_get(by_file, filename, void)
    record[2][1] = record[2][1] + [projected]
  end for
  if len(additions) > 0 then
    api = try(api_identity(metadata[2], metadata[3], records, metadata[5], config.dependencies))
    if typeof(api) == "error" then return api end if
    config.api_crc32 = api[0]
    config.api_crc32c = api[1]
  end if
  return snapshot
end function

/// Validate the envelope before restoring AST records or following dependencies.
/// @param metadata Seven-element module envelope to validate.
/// @param target Expected compilation target name.
function validate(metadata, target)
  if typeof(metadata) != "array" or len(metadata) != 7 then return _error("Malformed MiniLang native module envelope") end if
  if metadata[0] != "MiniLang-native-module" or metadata[1] != 1 then return _error("Unsupported MiniLang native module schema") end if
  if metadata[2] != target then return _error("MiniLang module metadata target does not match " + target) end if
  entry_id = metadata[3]
  records = metadata[4]
  aliases = metadata[5]
  abi = metadata[6]
  if typeof(entry_id) != "string" or entry_id == "" or s.contains(entry_id, "\0") or typeof(records) != "array" or len(records) == 0 or len(records) > 10000 or typeof(aliases) != "array" then return _error("Malformed MiniLang module records") end if
  if typeof(abi) != "array" or len(abi) != 6 then return _error("Malformed MiniLang module ABI manifest") end if
  if abi[0] != getter_symbol(entry_id) or not _valid_crc(abi[1]) or not _valid_crc(abi[2]) or not _valid_crc(abi[3]) then return _error("Invalid MiniLang module ABI identity") end if
  if typeof(abi[4]) != "array" or typeof(abi[5]) != "array" then return _error("Malformed MiniLang module ABI dependencies") end if
  seen = t.fastmap_new(32)
  found_entry = false
  previous = ""
  for each record in records
    if typeof(record) != "array" or len(record) != 4 then return _error("Malformed MiniLang module declaration record") end if
    id = record[0]
    pkg = record[1]
    if typeof(pkg) == "void" then pkg = "" end if
    content = record[3]
    if typeof(id) != "string" or typeof(pkg) != "string" or s.contains(id, "\0") or s.contains(pkg, "\0") or typeof(record[2]) != "array" then return _error("Invalid MiniLang module declaration identity") end if
    if (pkg != "" and id != "p:" + pkg) or (pkg == "" and (not s.startsWith(id, "f:") or len(id) <= 2)) then return _error("Inconsistent MiniLang module package identity") end if
    if typeof(content) != "array" or len(content) != 2 or not _valid_crc(content[0]) or not _valid_crc(content[1]) then return _error("Invalid MiniLang module content identity") end if
    if t.fastmap_has(seen, id) or (previous != "" and _string_less(id, previous)) then return _error("Duplicate or unordered MiniLang module record") end if
    previous = id
    seen = t.fastmap_set(seen, id, true)
    if id == entry_id then found_entry = true end if
  end for
  if not found_entry then return _error("MiniLang module entry declaration is missing") end if
  previous = ""
  for each alias in aliases
    if typeof(alias) != "array" or len(alias) != 2 or typeof(alias[0]) != "string" or typeof(alias[1]) != "string" or alias[0] == "" or alias[1] == "" or s.contains(alias[0], "\0") or s.contains(alias[1], "\0") then return _error("Invalid MiniLang module import alias") end if
    if previous != "" and (alias[0] == previous or _string_less(alias[0], previous)) then return _error("Duplicate or unordered MiniLang module import alias") end if
    previous = alias[0]
  end for
  seen = t.fastmap_new(32)
  for each dependency in abi[4]
    if typeof(dependency) != "array" or len(dependency) != 4 then return _error("Malformed MiniLang native dependency") end if
    if typeof(dependency[0]) != "string" or dependency[0] == "" or s.contains(dependency[0], "/") or s.contains(dependency[0], "\\") or s.contains(dependency[0], "\0") or dependency[0] == "." or dependency[0] == ".." then return _error("MiniLang native dependency must name a sibling library") end if
    if typeof(dependency[1]) != "string" or dependency[1] == "" or not _valid_crc(dependency[2]) or not _valid_crc(dependency[3]) then return _error("Invalid MiniLang dependency ABI identity") end if
    if (target == "linux-x64" and not s.endsWith(dependency[0], ".so")) or (target == "windows-x64" and not s.endsWith(s.toLowerAscii(dependency[0]), ".dll")) then return _error("MiniLang native dependency has the wrong target suffix") end if
    if t.fastmap_has(seen, dependency[1]) then return _error("Duplicate MiniLang native dependency") end if
    seen = t.fastmap_set(seen, dependency[1], true)
  end for
  for each key in abi[5]
    if typeof(key) != "string" or key == "" or s.contains(key, "\0") then return _error("Invalid MiniLang semantic binding key") end if
  end for
  actual = try(api_identity(target, entry_id, records, aliases, abi[4]))
  if typeof(actual) == "error" then return actual end if
  if actual[0] != abi[1] or actual[1] != abi[2] then return _error("MiniLang module interface ABI checksum mismatch") end if
  return true
end function

/// Native declarations may contain bindings, but no host-side initialization code.
/// @param program Declaration array of the native interface.
/// @param id Module record identifier used for filename checks.
/// @param package_name Package the interface must declare; void selects the empty package.
function validate_interface(program, id, package_name)
  if typeof(program) != "array" then return _error("MiniLang native interface is not a declaration array") end if
  filename = canonical_filename(id)
  if typeof(package_name) == "void" then package_name = "" end if
  found_package = ""
  for each node in program
    kind = t.ast_kind(node)
    if kind == "NamespaceDecl" then found_package = node.name end if
    if t.ast_filename(node) != filename then return _error("MiniLang native declaration has an inconsistent filename") end if
    if kind == "NamespaceDef" then
      nested = try(validate_interface(node.body, id, ""))
      if typeof(nested) == "error" then return nested end if
    else if kind == "FunctionDef" then
      if typeof(node.body) != "array" or len(node.body) != 0 then return _error("MiniLang native interface contains a function implementation") end if
    else if kind == "StructDef" or kind == "InterfaceDef" then
      for each method in node.methods
        if t.ast_kind(method) != "FunctionDef" or typeof(method.body) != "array" or len(method.body) != 0 then return _error("MiniLang native interface contains a method implementation") end if
      end for
    else if kind == "Assign" or kind == "SynchronizedDecl" then
      initializer = node.expr
      if t.ast_kind(initializer) == "TypeGuard" and initializer.binding_write == 1 then initializer = initializer.expr end if
      if t.ast_kind(initializer) != "VoidLit" then return _error("MiniLang native interface contains an initializer implementation") end if
    else if kind != "NamespaceDecl" and kind != "EnumDef" and kind != "ConstDecl" and kind != "ExternFunctionDef" and kind != "ExternFunctionDecl" then
      return _error("Unsupported MiniLang native interface declaration: " + kind)
    end if
  end for
  if found_package != package_name then return _error("MiniLang native interface package does not match its record") end if
  return true
end function

/// Mark executable declarations only; interface requirements have no entry point.
/// @param program Declaration program to rewrite.
/// @param prefix Name prefix applied to generated native keys.
/// @param owner Owner record attached to every marked function.
function mark_functions(program, prefix, owner)
  for each node in program
    kind = t.ast_kind(node)
    if kind == "NamespaceDef" then
      mark_functions(node.body, prefix + node.name + ".", owner)
    else if kind == "FunctionDef" then
      node._ml_native_key = prefix + node.name
      node._ml_native_owner = owner
      if node.is_async or node.is_iterator then node.return_type = void; node.return_optional = false end if
      node.is_async = false
      node.is_iterator = false
      node.is_inline = false
      node.body = []
    else if kind == "StructDef" then
      for each method in node.methods
        qualifier = prefix + node.name + "."
        if method.is_static then qualifier = qualifier + "__static__." end if
        method._ml_native_key = qualifier + method.name
        method._ml_native_owner = owner
        if method.is_async or method.is_iterator then method.return_type = void; method.return_optional = false end if
        method.is_async = false
        method.is_iterator = false
        method.is_inline = false
        method.body = []
      end for
    end if
  end for
  native_library_types.normalize(program)
  parser.enable_native_import_contracts()
  return program
end function
