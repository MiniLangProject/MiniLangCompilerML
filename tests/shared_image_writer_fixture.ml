// Writer parity fixture: no generated runtime is needed by its output images.
import mlc.elf as elf
import mlc.pe as pe
import mlc.sysv_runtime as sysv
import mlc.tools as t
import std.fs as fs

function main(args)
  if len(args) != 1 then return 2 end if
  prefix = args[0]
  text = bytes([0x48, 0x8B, 0x05, 0, 0, 0, 0, 0x48, 0x8B, 0, 0xC3, 0xFF, 0x25, 0, 0, 0, 0])
  exports = [["value", 0, 11], ["length", 11, 6]]
  imports = [sysv.DynamicImport("libc.so.6", "strlen", 8)]
  rdata = bytes(8, 0)
  data = t.u64(123456789) + t.u64(0)
  size = elf.shared_dynamic_size("libwriter.so", exports, imports, 1)
  layout = elf.plan_shared_elf64(len(text), len(rdata), len(data), size)
  copyBytes(text, 3, t.u32(layout.rdata_off - (layout.text_off + 7)), 0, 4)
  copyBytes(text, 13, t.u32(layout.data_off + 8 - (layout.text_off + 17)), 0, 4)
  image = elf.build_runtime_shared_elf64(text, rdata, data, 4096, "libwriter.so", exports, imports,
                                       [[layout.rdata_off, layout.data_off]])
  if fs.writeAllBytes(prefix + ".so", image) != true then return 3 end if
  relocs = pe.build_base_relocations([0x2008, 0x1008, 0x1000, 0x1008])
  if fs.writeAllBytes(prefix + ".reloc", relocs) != true then return 4 end if
  edata = pe.build_exports("writer.dll", exports, 0x1000, 0x7000)
  if fs.writeAllBytes(prefix + ".edata", edata) != true then return 5 end if
  return 0
end function
