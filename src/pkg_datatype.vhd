library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

package pkg_datatype is
  type t_SLV_Array
    is array(natural range <>)
    of std_logic_vector;
  type t_SLV_2Darray
    is array(natural range <>, natural range <>)
    of std_logic_vector;
  type t_SLV_Array_of_array
    is array(natural range <>)
    of t_SLV_array;
  type t_SLV_3DArray
    is array(natural range <>, natural range <>, natural range <>)
    of std_logic_vector;
  type t_Unsigned_Array
    is array(natural range <>)
    of unsigned;

  function fu_CalcWidth(N : natural) return natural;

end pkg_datatype;

package body pkg_datatype is

  --function which calculates a bit width
  --from a number with zero correction
  function fu_CalcWidth(N : natural) return natural is
    variable v_Width : natural;
  begin
    v_Width := 0;
    if N >= 2 then
      v_Width := integer(ceil(log2(real(N))));
    elsif N <= 1 then
      -- correction for width calculation for 0 and 1
      -- because log2(0) is undefined and log2(1) is 0
      -- but in both cases the expected bit width is 1
      v_Width := 1;
    end if;
    return v_Width;
  end function fu_CalcWidth;

end package body pkg_datatype;
