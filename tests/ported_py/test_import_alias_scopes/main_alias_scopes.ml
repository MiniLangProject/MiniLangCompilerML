import liba.pkg_a as memory
import libmid.mid as mid

function main(args)
  if memory.a1(41) != 42 then return 1 end if
  if mid.call(40) != 42 then return 1 end if
  return 0
end function
