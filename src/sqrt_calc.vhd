-- vhdl-linter-disable type-resolved
library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;

library design;
use design.pkg_Datatype.all;

library altera_mf;
use altera_mf.all;

entity sqrt_calc is
  port
    (
      i_reset        : in  std_logic;
      i_clock        : in  std_logic;
      -- input stream
      i_input        : in  std_logic_vector (15 downto 0);
      i_input_valid  : in  std_logic;
      o_input_ready  : out std_logic;
      -- output stream
      o_output       : out std_logic_vector (15 downto 0);
      o_output_valid : out std_logic;
      i_output_ready : in  std_logic
      );
end sqrt_calc;

architecture rtl of sqrt_calc is
  -- Use arrays / vectors for values that need to be saved over multiple cycles
  -- Index denotes current cycle

  -- Control signals
  signal s_output_valid : std_logic_vector(3 downto 0);

  -- Signals to save input
  signal s_index : unsigned(8 downto 0);
  signal s_pos   : t_Unsigned_Array(3 downto 0)(6 downto 0);  -- integer

  -- Signals to calculate output
  signal s_lower_sqrt : t_SLV_Array(3 downto 1)(15 downto 0);  -- fixed point
  signal s_upper_sqrt : std_logic_vector(15 downto 0);         -- fixed point
  signal s_root_diff  : unsigned(15 downto 0);  -- fixed point
  signal s_root_pos   : unsigned(22 downto 0);  -- fixed point (15.8)

begin

  -- Calculate index to be used in table and look up sqrt approximation.
  s_index <= unsigned(i_input(15 downto 7));

  sqrt_table_inst : entity design.sqrt_table
    port map (
      address_a => std_logic_vector(s_index),
      address_b => std_logic_vector(s_index+1),
      clock     => i_clock,
      data_a    => (others => '0'),
      data_b    => (others => '0'),
      rden_a    => i_input_valid,
      rden_b    => i_input_valid,
      wren_a    => '0',
      wren_b    => '0',
      q_a       => s_lower_sqrt(1),
      q_b       => s_upper_sqrt
      );



  main_process : process(i_clock, i_reset)
  begin
    if i_reset then

      o_output        <= (others => '0');
      o_output_valid  <= '0';
      s_lower_sqrt(2) <= (others => '0');
      s_lower_sqrt(3) <= (others => '0');
      s_output_valid  <= (others => '0');
      s_pos           <= (others => (others => '0'));
      s_root_diff     <= (others => '0');
      s_root_pos      <= (others => '0');

    elsif rising_edge(i_clock) then

      -- Transfer Values to next cycle
      transferloop : for i in 1 to 3 loop
        s_pos(i)          <= s_pos(i-1);
        s_output_valid(i) <= s_output_valid(i-1);
      end loop;
      s_lower_sqrt(2) <= s_lower_sqrt(1);
      s_lower_sqrt(3) <= s_lower_sqrt(2);

      -- Setup before Lookup (Register input)
      s_pos(0)          <= unsigned(i_input(6 downto 0));
      s_output_valid(0) <= i_input_valid;  -- Used to keep track of when output is valid

      -- Cycle 0: Lookup (see above)

      -- Cycle 1: after Lookup
      s_root_diff <= unsigned(s_upper_sqrt) - unsigned(s_lower_sqrt(1));

      -- Cycle 2
      s_root_pos <= s_root_diff * s_pos(2);

      -- Cycle 3
      o_output       <= std_logic_vector(unsigned(s_lower_sqrt(3)) + s_root_pos(22 downto 7));  -- Use (22 downto 7) for right shift by 7 / division by 128
      o_output_valid <= s_output_valid(3);

    end if;
  end process;

  -- Input is always ready, when output is ready.
  -- Small Problem: Input is ready for longer then it should be.
  -- Inherently unfixable (?) if we want to stream input on each cycle, since we would need to predict the output_ready for the next cycle.
  o_input_ready <= i_output_ready;
end rtl;
