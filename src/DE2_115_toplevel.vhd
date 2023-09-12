-- vhdl-linter-disable type-resolved
library ieee;
use ieee.std_logic_1164.all;

library design;
use design.pkg_datatype.t_SLV_Array;

entity DE2_115_toplevel is
  -- generic(
  --   g_WIDTH : positive := 16
  --   );
  port(
    i_CLOCK_50 : in std_logic;

    o_LEDG : out std_logic_vector(8 downto 0);  -- vhdl-linter-disable-line unused
    o_LEDR : out std_logic_vector(17 downto 0);

    -- Switches & Keys
    i_KEY : in std_logic_vector(3 downto 0);
    i_SW  : in std_logic_vector(17 downto 0);

    -- 7 Segment Displays
    o_HEX0 : out std_logic_vector(6 downto 0);
    o_HEX1 : out std_logic_vector(6 downto 0);
    o_HEX2 : out std_logic_vector(6 downto 0);
    o_HEX3 : out std_logic_vector(6 downto 0);
    o_HEX4 : out std_logic_vector(6 downto 0);
    o_HEX5 : out std_logic_vector(6 downto 0);
    o_HEX6 : out std_logic_vector(6 downto 0);
    o_HEX7 : out std_logic_vector(6 downto 0)
    );
end entity DE2_115_toplevel;

architecture rtl of DE2_115_toplevel is
  -- pll signals
  signal pll_clock  : std_logic;
  signal pll_locked : std_logic;

  -- calculation signals and registers
  signal r_sqrt_calc_in  : std_logic_vector(15 downto 0);
  signal s_sqrt_calc_out : std_logic_vector(15 downto 0);
  signal r_sqrt_calc_out : std_logic_vector(15 downto 0);

  -- registers for hex decoder output
  signal s_HEX : t_SLV_Array(0 to 7)(6 downto 0);
  signal r_HEX : t_SLV_Array(0 to 7)(6 downto 0);

begin

  -- Setup Clock
  pll_inst : entity work.pll
    port map (
      areset => not i_KEY(0),
      inclk0 => i_CLOCK_50,
      c0     => pll_clock,
      locked => pll_locked
      );


  -- Allow Hex Displays to be accesed via a single register signal
  o_HEX0 <= r_HEX(0);
  o_HEX1 <= r_HEX(1);
  o_HEX2 <= r_HEX(2);
  o_HEX3 <= r_HEX(3);
  o_HEX4 <= r_HEX(4);
  o_HEX5 <= r_HEX(5);
  o_HEX6 <= r_HEX(6);
  o_HEX7 <= r_HEX(7);

  o_LEDR <= i_SW;


  -- Register management
  regproc : process(pll_clock, pll_locked)
  begin
    if rising_edge(pll_clock) then
      r_sqrt_calc_in  <= i_SW(15 downto 0);
      r_sqrt_calc_out <= s_sqrt_calc_out;
      r_HEX           <= s_HEX;
    end if;
  end process;


  -- Sqrt Calculation Unit
  sqrt_calc : entity design.sqrt_calc
    port map (
      i_reset        => not pll_locked,
      i_clock        => pll_clock,
      i_input        => r_sqrt_calc_in,
      i_input_valid  => '1',
      o_input_ready  => open,
      o_output       => s_sqrt_calc_out,
      o_output_valid => open,
      i_output_ready => '1'
      );


  -- Display Output as Hex Numbers
  hex_gen : for i in 0 to 3 generate
    inst_hex_decoder : entity design.hex_decoder
      port map (
        i_Value        => r_sqrt_calc_out(4*i+3 downto 4*i),
        o_SevenSegment => s_HEX(i)
        );
  end generate;

  -- Disable extra HEX Displays
  s_HEX(4) <= "1111111";
  s_HEX(5) <= "1111111";
  s_HEX(6) <= "1111111";
  s_HEX(7) <= "1111111";

end architecture rtl;

