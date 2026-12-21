// One alias for two packages inside a single file stays an error.
import liba.pkg_a as dup
import libb.pkg_b as dup

function main(args)
  return dup.a1(1)
end function
