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

  signal s_index : unsigned(8 downto 0);

  signal s_lower_bound : unsigned(15 downto 0);  -- integer (only needed for debugging)  -- vhdl-linter-disable-line unused
  signal s_upper_bound : unsigned(15 downto 0);  -- integer (only needed for debugging)  -- vhdl-linter-disable-line unused
  signal s_pos         : unsigned(6 downto 0);   -- integer

  signal s_lower_sqrt : std_logic_vector(15 downto 0);  -- fixed point
  signal s_upper_sqrt : std_logic_vector(15 downto 0);  -- fixed point
  signal s_root_diff  : unsigned(15 downto 0);          -- fixed point

  signal s_root_pos     : unsigned(22 downto 0);  -- fixed point (15.8)
  signal s_root_pos_rel : unsigned(15 downto 0);  -- fixed point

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
      q_a       => s_lower_sqrt,
      q_b       => s_upper_sqrt
      );

  main_process : process(i_clock, i_reset)
  begin
    if i_reset then
      s_pos          <= (others => '0');
      o_output_valid <= '0';
    elsif rising_edge(i_clock) then
      if i_input_valid = '1' then
        -- Transfer pos to next cycle
        s_lower_bound <= unsigned(i_input and "1111111110000000");
        s_upper_bound <= unsigned(i_input and "1111111110000000") + "10000000";
        s_pos         <= unsigned(i_input(6 downto 0));
      end if;

      -- Output is valid on next iteration after input. (We need one iteration for computation.)
      o_output_valid <= i_input_valid;
    end if;
  end process;

  -- Calculate approximate root (at this point it is only dependend on s_upper_sqrt, s_lower_sqrt and s_pos.)
  -- (Can in theory be done in a single statement. Multiple Statements were used for readability and debugging purposes.)
  s_root_diff    <= unsigned(s_upper_sqrt) - unsigned(s_lower_sqrt);
  s_root_pos     <= s_root_diff * s_pos;
  s_root_pos_rel <= s_root_pos(22 downto 7);  -- right shift 7; division by 128
  o_output       <= std_logic_vector(unsigned(s_lower_sqrt) + s_root_pos_rel);

  -- Input is always ready, when output is ready.
  -- Small Problem: Input is ready for one cycle longer than it should be.
  -- Inherently unfixable (?) if we want to stream input on each cycle, since we would need to predict the output_ready for the next cycle.
  o_input_ready <= i_output_ready;
end rtl;
