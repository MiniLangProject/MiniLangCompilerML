// Module address slots preserve the ordinary encoder and precise GC temporaries.
import mlc.asm as a
import mlc.tools as tools

function sharedBuilder()
  builder = a.newAsmBuilder()
  builder.shared_data_slots = tools.fastmap_set(0, "remote", "slot")
  builder.shared_data_slots = tools.fastmap_set(builder.shared_data_slots, "slot", "must_not_recurse")
  builder.shared_call_slots = tools.fastmap_set(0, "fn_remote", "slot")
  builder.shared_call_slots = tools.fastmap_set(builder.shared_call_slots, "slot", "must_not_recurse")
  return a.mark(builder, "slot")
end function

function check(name, builder, expected)
  actual = hex(a.finalize(builder))
  if actual != expected then
    print "FAIL: " + name + " expected=" + expected + " actual=" + actual
    return 1
  end if
  return 0
end function

function main(args)
  failures = 0
  vectors = [
    ["load eax", a.mov_eax_rip_dword, "488b05f9ffffff8b00"],
    ["load rax", a.mov_rax_rip_qword, "488b05f9ffffff488b00"],
    ["load rdx", a.mov_rdx_rip_qword, "488b15f9ffffff488b12"],
    ["store eax", a.mov_rip_dword_eax, "41524c8b15f7ffffff418902415a"],
    ["store rax", a.mov_rip_qword_rax, "41524c8b15f7ffffff498902415a"],
    ["store rdx", a.mov_rip_qword_rdx, "41524c8b15f7ffffff498912415a"],
    ["store r11", a.mov_rip_qword_r11, "41524c8b15f7ffffff4d891a415a"],
    ["store r8", a.mov_rip_qword_r8, "41524c8b15f7ffffff4d8902415a"],
    ["store r9", a.mov_rip_qword_r9, "41524c8b15f7ffffff4d890a415a"],
    ["address rax", a.lea_rax_rip, "488b05f9ffffff"],
    ["address rdx", a.lea_rdx_rip, "488b15f9ffffff"],
    ["address r8", a.lea_r8_rip, "4c8b05f9ffffff"],
    ["address r9", a.lea_r9_rip, "4c8b0df9ffffff"],
    ["address r11", a.lea_r11_rip, "4c8b1df9ffffff"]
  ]
  for each vector in vectors
    emit = vector[1]
    builder = emit(sharedBuilder(), "remote")
    failures = failures + check(vector[0], builder, vector[2])
    patches = a.get_patches(builder)
    if len(patches) != 1 then
      failures = failures + 1
    else
      if patches[0].target != "slot" or patches[0].kind != "rip32" then failures = failures + 1 end if
    end if
  end for
  failures = failures + check("call", a.call(sharedBuilder(), "fn_remote"), "ff15faffffff")
  failures = failures + check("tailcall", a.jmp(sharedBuilder(), "fn_remote"), "ff25faffffff")
  failures = failures + check("conditional tailcall", a.jcc(sharedBuilder(), "ne", "fn_remote"), "7406ff25f8ffffff")
  failures = failures + check("explicit slot call", a.call_rip_qword(sharedBuilder(), "slot"), "ff15faffffff")
  failures = failures + check("code address", a.lea_r64_rip(sharedBuilder(), "r10", "fn_remote"), "4c8b15f9ffffff")

  builder = a.call(sharedBuilder(), "fn_remote")
  calls = a.get_calls(builder)
  helpers = a.get_tracked_helpers(builder)
  if len(calls) != 1 or calls[0] != "fn_remote" then failures = failures + 1 end if
  if len(helpers) != 1 or helpers[0] != "fn_remote" then failures = failures + 1 end if

  for each emit in [a.mov_rax_rip_qword, a.mov_rdx_rip_qword, a.mov_rip_qword_rax, a.mov_rip_qword_rdx, a.mov_rip_qword_r11, a.mov_rip_qword_r8, a.mov_rip_qword_r9]
    normal = emit(a.newAsmBuilder(), "gc_tmp3")
    shared = sharedBuilder()
    shared.shared_data_slots = tools.fastmap_set(shared.shared_data_slots, "gc_tmp3", "must_not_use_global_root")
    shared = emit(shared, "gc_tmp3")
    if hex(a.finalize(normal)) != hex(a.finalize(shared)) then failures = failures + 1 end if
    if len(a.get_patches(shared)) != 0 then failures = failures + 1 end if
  end for

  normal = a.mark(a.newAsmBuilder(), "local")
  failures = failures + check("default call", a.call(normal, "local"), "e8fbffffff")
  normal = a.mark(a.newAsmBuilder(), "local")
  failures = failures + check("default load", a.mov_rax_rip_qword(normal, "local"), "488b05f9ffffff")
  normal = a.mark(a.newAsmBuilder(), "local")
  failures = failures + check("default store", a.mov_rip_qword_rax(normal, "local"), "488905f9ffffff")
  normal = a.mark(a.newAsmBuilder(), "local")
  failures = failures + check("default address", a.lea_r64_rip(normal, "r10", "local"), "4c8d15f9ffffff")

  builder = a.newAsmBuilder()
  builder.shared_data_slots = tools.fastmap_set(0, "remote", "slot")
  builder = a.jcc(builder, "e", "done")
  builder = a.mov_rax_rip_qword(builder, "remote")
  builder = a.mark(builder, "done")
  builder = a.mark(builder, "slot")
  failures = failures + check("forward relaxation", builder, "740a488b0503000000488b00")
  if failures != 0 then return failures end if
  print "OK: shared runtime assembler slots"
  return 0
end function
