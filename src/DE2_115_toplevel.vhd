library ieee;
use ieee.std_logic_1164.all;

library design;
use design.pkg_datatype.t_SLV_Array;

entity DE2_115_toplevel is
  -- generic(
  --   g_WIDTH : positive := 16
  --   );
  port(
    i_CLOCK_50 : in  std_logic;
    -- LEDs
    o_LEDG     : out std_logic_vector(8 downto 0);  -- use s_LEDG because output is registered
    o_LEDR     : out std_logic_vector(17 downto 0);  -- use s_LEDR because output is registered
    -- Switches
    i_SW       : in  std_logic_vector(17 downto 0);
    -- Keys
    i_KEY      : in  std_logic_vector(3 downto 0);
    -- 7 Segment Displays
    o_HEX0     : out std_logic_vector(6 downto 0);
    o_HEX1     : out std_logic_vector(6 downto 0);
    o_HEX2     : out std_logic_vector(6 downto 0);
    o_HEX3     : out std_logic_vector(6 downto 0);
    o_HEX4     : out std_logic_vector(6 downto 0);
    o_HEX5     : out std_logic_vector(6 downto 0);
    o_HEX6     : out std_logic_vector(6 downto 0);
    o_HEX7     : out std_logic_vector(6 downto 0)
    );
end entity DE2_115_toplevel;

architecture rtl of DE2_115_toplevel is
  -- into the register process
  signal s_LEDG     : std_logic_vector(8 downto 0);
  signal s_LEDR     : std_logic_vector(17 downto 0);
  signal r_SW       : std_logic_vector(17 downto 0);
  signal r_KEY      : std_logic_vector(3 downto 0);
  signal pll_clock  : std_logic;
  signal pll_locked : std_logic;

  -- registers

  -- enter your signals here
  signal s_HEX    : t_SLV_Array(0 to 7)(6 downto 0);
  signal r_HEX    : t_SLV_Array(0 to 7)(6 downto 0);

  signal s_out : std_logic_vector(15 downto 0);
  signal r_out : std_logic_vector(15 downto 0);
  attribute preserve : boolean;
  attribute preserve of r_out : signal is true;

begin
  o_HEX0 <= r_HEX(0);
  o_HEX1 <= r_HEX(1);
  o_HEX2 <= r_HEX(2);
  o_HEX3 <= r_HEX(3);
  o_HEX4 <= r_HEX(4);
  o_HEX5 <= r_HEX(5);
  o_HEX6 <= r_HEX(6);
  o_HEX7 <= r_HEX(7);

  -- enter your code here

  pll_inst : entity work.pll
    port map (
      areset => not i_KEY(0),
      inclk0 => i_CLOCK_50,
      c0     => pll_clock,
      locked => pll_locked
      );



  regproc : process(pll_clock, pll_locked)
  begin
    if rising_edge(pll_clock) then
      r_HEX <= s_HEX;
      r_out <= s_out;
      r_SW <= i_SW;
    end if;
  end process;  -- regproc

  s_HEX(0) <= r_out(6 downto 0);
  s_HEX(1) <= r_out(15 downto 9);

  -- hex1gen : for i in 0 to (g_WIDTH-1)/4 generate
  --   inst_hex_decoder1 : entity design.hex_decoder
  --     port map (
  --       i_Value        => r_res(4*i+3 downto 4*i),
  --       o_SevenSegment => s_HEX(i)
  --       );
  -- end generate;  -- hex1gen

  -- hex2gen : for i in 0 to (g_WIDTH-1)/4 generate
  --   signal mux_in : std_logic_vector(3 downto 0);
  -- begin

  --   mux_in <= r_a(4*i+3 downto 4*i) when i_SW(16)='0' else r_b(4*i+3 downto 4*i);

  --   inst_hex_decoder2 : entity design.hex_decoder
  --     port map (
  --       i_Value        => mux_in,
  --       o_SevenSegment => s_HEX(i+4)
  --       );


  -- end generate;  -- hex2gen

  sqrt_calc : entity design.sqrt_calc
    port map (
      i_reset        => not pll_locked,
      i_clock        => pll_clock,
      i_input        => r_SW(15 downto 0),
      i_input_valid  => '1',
      o_input_ready  => open,
      o_output       => s_out,
      o_output_valid => open,
      i_output_ready => '1'
      );


end architecture rtl;

