// Copyright 2026 Nils Kopal. Licensed under the Apache License, Version 2.0.
// Compiled into each native library. Handles never expose managed pointers.
__ml_lib_values = array(32, void)
__ml_lib_versions = array(32, 0)
__ml_lib_links = array(32, 0)
__ml_lib_free = 1
__ml_lib_live = 0
__ml_lib_errors = []

/// Build the free-slot chain of the handle table; runs once when the library support code loads.
function __ml_lib_start()
  global __ml_lib_links
  for i = 1 to 30
    __ml_lib_links[i] = i + 1
  end for
  return void
end function
__ml_lib_start()

/// Verify that a handle addresses a live slot whose generation counter matches.
/// @param handle Encoded handle code to validate.
function synchronized __ml_lib_valid(handle)
  if handle == 0 then return true end if
  if typeof(handle) != "int" or handle < 0 then return false end if
  slot = handle & 1073741823
  if slot == 0 or slot >= len(__ml_lib_values) then return false end if
  return __ml_lib_links[slot] == -1 and __ml_lib_versions[slot] == (handle >> 30)
end function

/// Resolve a validated handle to the managed value stored in its slot.
/// @param handle Handle code whose slot should be read.
function synchronized __ml_lib_get(handle)
  if not __ml_lib_valid(handle) then return error(1601, "Invalid or released library handle") end if
  if handle == 0 then return void end if
  return try(__ml_lib_values[handle & 1073741823])
end function

/// Store a value in a free table slot, growing the table on demand, and return its encoded handle.
/// @param value Managed value to pin; void maps to handle 0.
function synchronized __ml_lib_pin(value)
  global __ml_lib_values, __ml_lib_versions, __ml_lib_links, __ml_lib_free, __ml_lib_live
  if typeof(value) == "void" then return 0 end if
  if __ml_lib_free == 0 then
    capacity = len(__ml_lib_values)
    if capacity >= 536870912 then return error(1602, "Library handle capacity exhausted") end if
    __ml_lib_values = __ml_lib_values + array(capacity, void)
    __ml_lib_versions = __ml_lib_versions + array(capacity, 0)
    __ml_lib_links = __ml_lib_links + array(capacity, 0)
    for i = capacity to capacity * 2 - 2
      __ml_lib_links[i] = i + 1
    end for
    __ml_lib_free = capacity
  end if
  slot = __ml_lib_free
  __ml_lib_free = __ml_lib_links[slot]
  __ml_lib_links[slot] = -1
  __ml_lib_versions[slot] = __ml_lib_versions[slot] + 1
  __ml_lib_values[slot] = try(value)
  __ml_lib_live = __ml_lib_live + 1
  return (__ml_lib_versions[slot] << 30) | slot
end function

/// Clear a slot's value and recycle it, retiring slots whose generation counter nears overflow.
/// @param handle Handle of the slot to release.
function synchronized __ml_lib_release(handle)
  global __ml_lib_values, __ml_lib_links, __ml_lib_free, __ml_lib_live
  if not __ml_lib_valid(handle) then return error(1601, "Invalid or released library handle") end if
  if handle == 0 then return 0 end if
  slot = handle & 1073741823
  __ml_lib_values[slot] = void
  // Retire a slot before its generation could overflow the signed61 handle.
  if __ml_lib_versions[slot] >= 1073741823 then
    __ml_lib_links[slot] = -2
  else
    __ml_lib_links[slot] = __ml_lib_free
    __ml_lib_free = slot
  end if
  __ml_lib_live = __ml_lib_live - 1
  return 0
end function

/// Create an additional handle for the value behind an existing handle.
/// @param handle Handle that should receive a second reference.
function synchronized __ml_lib_retain(handle)
  if not __ml_lib_valid(handle) then return error(1601, "Invalid or released library handle") end if
  value = try(__ml_lib_get(handle))
  return __ml_lib_pin(try(value))
end function

/// Record an error for a thread, reusing a free slot in the per-thread record table.
/// @param thread Thread identifier that owns the error.
/// @param value Error to store; void only clears the thread marker.
function synchronized __ml_lib_set_error(thread, value)
  global __ml_lib_errors
  empty = -1
  i = 0
  while i < len(__ml_lib_errors)
    if __ml_lib_errors[i][0] == thread then
      if typeof(value) == "void" then
        __ml_lib_errors[i][0] = 0
      end if
      __ml_lib_errors[i][1] = try(value)
      return 0
    end if
    if __ml_lib_errors[i][0] == 0 then empty = i end if
    i = i + 1
  end while
  if typeof(value) == "void" then return 0 end if
  record = [thread, void]
  record[1] = try(value)
  if empty >= 0 then
    __ml_lib_errors[empty] = record
  else
    __ml_lib_errors = __ml_lib_errors + [record]
  end if
  return 0
end function

/// Return the most recent error stored for a thread, or void when none exists.
/// @param thread Thread identifier to look up.
function synchronized __ml_lib_last_error(thread)
  i = 0
  while i < len(__ml_lib_errors)
    if __ml_lib_errors[i][0] == thread then return try(__ml_lib_errors[i][1]) end if
    i = i + 1
  end while
  return void
end function

/// Drop the stored error state of a thread by writing a void record.
/// @param thread Thread identifier whose error should be cleared.
function synchronized __ml_lib_clear_error(thread)
  __ml_lib_set_error(thread, void)
  return void
end function

/// Pass a boundary value through unchanged as the identity conversion.
/// @param value Value to return without modification.
function __ml_lib_identity(value)
  return try(value)
end function

/// Accept an integer at the library boundary and hand it back unchanged.
/// @param value Integer value to forward.
/// @returns The same integer value.
function __ml_lib_integer(value as int) returns int
  return value
end function

/// Forward a numeric boundary value, rejecting anything that is neither int nor float.
/// @param value Candidate numeric value.
function __ml_lib_float(value)
  if typeof(value) != "int" and typeof(value) != "float" then return error(1603, "Expected a numeric library value") end if
  return value
end function

/// Accept a boolean at the library boundary and hand it back unchanged.
/// @param value Boolean value to forward.
/// @returns The same boolean value.
function __ml_lib_bool(value as bool) returns bool
  return value
end function

/// Measure a string, bytes, or array boundary value and report its element count.
/// @param value Container whose length should be measured.
function __ml_lib_size(value)
  kind = typeof(value)
  if kind != "string" and kind != "bytes" and kind != "array" then return error(1603, "Expected a string, bytes or array library value") end if
  return len(value)
end function

/// Report the runtime type name of a boundary value.
/// @param value Value to inspect with the typeof operator.
function __ml_lib_type(value)
  return typeof(value)
end function

/// Test whether a boundary value carries an error result.
/// @param value Candidate error value to test.
function __ml_lib_is_error(value)
  return value is error
end function

/// Extract the numeric code of an error value, reporting 0 for non-errors.
/// @param value Value whose error code should be read.
function __ml_lib_error_code(value)
  if value is error then return value.code end if
  return 0
end function

/// Extract the message text of an error value, reporting an empty string for non-errors.
/// @param value Value whose error message should be read.
function __ml_lib_error_message(value)
  if value is error then return value.message end if
  return ""
end function

/// Copy count bytes from a native pointer into a freshly allocated bytes value.
/// @param pointer Native address of the input buffer.
/// @param count Number of bytes to copy.
function __ml_lib_bytes(pointer, count)
  if count < 0 or count > 2147483647 or (pointer == 0 and count > 0) then return error(1604, "Invalid native input buffer") end if
  result = bytes(count)
  if count > 0 then __ml_lib_memmove(nativeBytesPtr(result), pointer, count) end if
  return result
end function

/// Copy count native bytes and decode them into a string value.
/// @param pointer Native address of the UTF-8 input buffer.
/// @param count Number of bytes to decode.
function __ml_lib_string(pointer, count)
  return decode(__ml_lib_bytes(pointer, count))
end function

/// Write a bytes value into a native output buffer when the capacity allows it.
/// @param value Bytes value to copy out.
/// @param pointer Native address of the output buffer.
/// @param capacity Bytes available at the output address.
function __ml_lib_copy_bytes(value as bytes, pointer, capacity)
  count = len(value)
  if capacity < count or (pointer == 0 and count > 0) then return error(1604, "Native output buffer is too small") end if
  if count > 0 then __ml_lib_memmove(pointer, nativeBytesPtr(value), count) end if
  return count
end function

/// Encode a string as UTF-8 bytes and copy them into a native output buffer.
/// @param value String to encode and copy out.
/// @param pointer Native address of the output buffer.
/// @param capacity Bytes available at the output address.
function __ml_lib_copy_utf8(value as string, pointer, capacity)
  return __ml_lib_copy_bytes(bytes(value), pointer, capacity)
end function

/// Allocate a void-initialized array with a checked upper bound on its length.
/// @param count Number of elements for the new array.
function __ml_lib_array(count)
  if count < 0 or count > 134217727 then return error(1604, "Invalid native array length") end if
  return array(count, void)
end function

/// Read one element from a boundary array.
/// @param value Array to read from.
/// @param index Element position to fetch.
function __ml_lib_array_get(value as array, index)
  return try(value[index])
end function

/// Store one element into a boundary array and report success as 0.
/// @param value Array to write to.
/// @param index Element position to update.
/// @param item Value to store at the position.
function __ml_lib_array_set(value as array, index, item)
  value[index] = try(item)
  return 0
end function

/// Decode a native buffer of little-endian handle codes into managed argument values.
/// @param pointer Native address holding the handle codes.
/// @param count Number of handles to decode.
function __ml_lib_arguments(pointer, count)
  if count < 0 or count > 134217727 then return error(1604, "Invalid native argument count") end if
  raw = __ml_lib_bytes(pointer, count * 8)
  result = array(count, void)
  i = 0
  while i < count
    handle = 0
    j = 0
    while j < 8
      handle = handle | (raw[i * 8 + j] << (j * 8))
      j = j + 1
    end while
    if not __ml_lib_valid(handle) then return error(1601, "Invalid or released argument handle") end if
    result[i] = try(__ml_lib_get(handle))
    i = i + 1
  end while
  return result
end function

/// Resolve a NUL-terminated native export name and dispatch it with decoded handle arguments.
/// @param pointer Native address of the export name.
/// @param count Number of handle codes in the argument buffer.
/// @param arguments Native address holding the handle codes.
function __ml_lib_invoke(pointer, count, arguments)
  if pointer == 0 then return error(1604, "Missing native export name") end if
  name = __ml_lib_string(pointer, __ml_lib_strlen(pointer))
  values = __ml_lib_arguments(arguments, count)
  return try(__ml_lib_dispatch(name, values))
end function

/// Invoke a callable bridge value with arguments decoded from native handles.
/// @param callable Callable value to invoke.
/// @param count Number of handle codes in the argument buffer.
/// @param arguments Native address holding the handle codes.
function __ml_lib_call(callable, count, arguments)
  values = __ml_lib_arguments(arguments, count)
  return try(__ml_lib_dispatch_callable(callable, values))
end function
