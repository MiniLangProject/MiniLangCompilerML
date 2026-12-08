// Compare Apple ABI plans, physical signature identities and native bridge code
// with the Python sibling on any supported compiler build host.
import mlc.asm as a
import mlc.darwin_runtime as darwinrt
import mlc.darwin_abi as darwinabi

struct BridgeState
  asm,
end struct
struct NativeSignature
  params,
  ret_ty,
  variadic_fixed,
end struct
struct NativeParameter
  ty,
  is_out,
end struct

function main(args)
  params = ["i32", "u32", "bool", "i64", "u64", "ptr", "pointer", "i32", "u32", "bool", "double", "double"]
  sig = NativeSignature(params, "double", 2)
  print darwinabi.iat_label("/usr/lib/libSystem.B.dylib", "symbol__ä", sig)
  out_sig = NativeSignature([NativeParameter("double", true)], "void", -1)
  print darwinabi.signature_key(out_sig)
  plan = darwinrt.argument_plan(params)
  for each item in plan[0]
    print item[0][0] + ":" + item[0][1] + "/" + item[1][0] + ":" + item[1][1]
  end for
  print plan[1]
  state = BridgeState(a.new_arm64())
  darwinrt.emit_c_bridge(state, "bridge_fixed", "probe", params, "i32")
  darwinrt.emit_c_bridge(state, "bridge_variadic", "probe", params, "double", 2)
  darwinrt.emit_c_bridge(state, "bridge_errno", "probe", ["ptr"], "i64", -1, "", true)
  darwinrt.emit_c_bridge(state, "bridge_errno_i32", "probe", [], "i32", -1, "", true)
  darwinrt.emit_c_bridge(state, "bridge_errno_u32", "probe", [], "u32", -1, "", true)
  narrow = ["i8", "u8", "i16", "u16", "i32", "u32", "i8", "u8", "i16", "u16", "f32", "double", "f32", "f32", "f32", "f32", "f32", "f32", "f32"]
  darwinrt.emit_c_bridge(state, "bridge_narrow", "probe", narrow, "f32")
  darwinrt.emit_c_bridge(state, "bridge_promoted", "probe", narrow, "i8", 3)
  data = try(a.finish_native(state.asm, 0x100004000, ["__darwin_got_probe", "__darwin_got___error"], [0x100100000, 0x100100008]))
  if typeof(data) != "bytes" then
    print "FAIL: " + state.asm.native.error_message
    if typeof(data) == "error" then print data.message end if
    return 1
  end if
  digits = "0123456789abcdef"
  text = ""
  index = 0
  while index < len(data)
    text = text + digits[(data[index] >> 4) & 15] + digits[data[index] & 15]
    index = index + 1
  end while
  print text
  return 0
end function
