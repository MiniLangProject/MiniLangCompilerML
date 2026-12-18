package libmid.mid

// `memory` names libb.pkg_b inside this file only. The entry file below reuses
// the same alias name for liba.pkg_a, which must not collide.
import libb.pkg_b as memory

function call(x)
  return memory.b1(x)
end function
