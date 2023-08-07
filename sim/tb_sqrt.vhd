library vunit_lib;
context vunit_lib.vunit_context;

library design;

library ieee;
use ieee.std_logic_1164.all;
use ieee.numeric_std.all;
use ieee.math_real.all;

library osvvm;
context osvvm.OsvvmContext;
use osvvm.TbUtilPkg.all;
use osvvm.RandomPkg.RandomPType;


library altera_mf;
use altera_mf.all;


entity tb_sqrt is
  generic (
    runner_cfg      : string;
    width           : positive := 32;
    n_channels      : integer  := 1;
    n_frames        : integer  := 1;
    g_PERIOD        : time     := 1 sec / 50000000  --50 MHz
    );
end entity;

architecture tb of tb_sqrt is

  constant c_REF_PATH : string := "./";

  -- tb stuff
  -- shared variable input : integer_array_t;
  -- shared variable ref : integer_array_t;

  type t_file is file of character;

  procedure readBinaryFile(file f : t_file; value : out std_ulogic_vector; readLength : out natural) is
    variable readByte : character;
  begin
    value      := (value'range => '0');
    readLength := 0;
    while readLength < value'length and not endfile(f) loop
      read(f, readByte);
      value(value'left - readLength downto value'length - readLength - 8) := std_ulogic_vector(to_unsigned(character'pos(readByte), 8));

      readLength := readLength + 8;
    end loop;
  end procedure;

  impure function fileLength(fileName : string) return integer is
    file testFile    : t_file;
    variable counter : integer := 0;
    variable c       : character;
  begin
    file_open(testFile, fileName);
    while not endfile(testFile) loop
      read(testFile, c);
      counter := counter + 1;
    end loop;
    file_close(testFile);
    return counter;
  end function;

  -- inputs
  constant c_INPUTS_FILE_NAME    : string  := c_REF_PATH & "input.bin";
  constant c_INPUTS_FILE_LENGTH  : integer := fileLength(c_INPUTS_FILE_NAME) / (n_channels * 4);  --number of words
  constant c_INPUTS_FRAME_LENGTH : integer := c_INPUTS_FILE_LENGTH / n_frames;

  file inputsFile : t_file;

  -- ref
  constant c_REF_FILE_NAME   : string  := c_REF_PATH & "output.bin";
  constant c_REF_FILE_LENGTH : integer := fileLength(c_REF_FILE_NAME) / (n_channels * 4);  --number of words
  file refFile               : t_file;

  ----------------------------------------------------------

  signal clock : std_logic;
  signal reset : std_logic;

  signal push_data  : std_logic_vector (width - 1 downto 0);
  signal push_valid : std_logic;
  signal push_ready : std_logic;
  signal push_fire  : std_logic;
  signal pop_data   : std_logic_vector (width - 1 downto 0);
  signal pop_data_16   : std_logic_vector (15 downto 0);
  signal pop_valid  : std_logic;
  signal pop_ready  : std_logic;
  signal pop_fire   : std_logic;

  signal ref_done   : std_logic;
  signal input_done : std_logic;

begin
  g_clk   : CreateClock(clock, g_PERIOD);
  g_reset : CreateReset(reset, '1', clock, 100 ns, 0 ps);

  push_fire <= push_ready and push_valid;
  pop_fire  <= pop_ready and pop_valid;

  stimuli : process
    -- inputs
    variable inputs        : std_ulogic_vector(32 * n_channels - 1 downto 0);
    variable inputs_length : natural;
    variable inputs_read   : natural := 0;

  begin
    report("inputs file length : " & to_string(c_INPUTS_FILE_LENGTH));
    test_runner_setup(runner, runner_cfg);

    -- open input
    push_valid <= '0';
    input_done <= '0';

    file_open(inputsFile, c_INPUTS_FILE_NAME);
    WaitForLevel(reset, '0');
    WaitForClock(clock);

    -- write inputs

    report("start writing inputs...");
    while inputs_read < c_INPUTS_FRAME_LENGTH * (+ 1) loop
      readBinaryFile(inputsFile, inputs, inputs_length);
      push_data   <= inputs;
      push_valid  <= '1';
      WaitForClock(clock, push_fire);
      inputs_read := inputs_read + inputs_length / (n_channels * 32);
      report(to_string(inputs_read) & " ; " & to_string(inputs_length / (n_channels *32)) & " ; " & to_string(c_INPUTS_FILE_LENGTH));

    end loop;
    push_valid <= '0';
    report("...done writing inputs");
    input_done <= '1';

    -- end loop;

    WaitForLevel(ref_done);
    WaitForClock(clock, 10);
    test_runner_cleanup(runner);
  end process;


  compare_results : process
    -- ref
    variable ref        : std_ulogic_vector(32 * n_channels - 1 downto 0);
    variable ref_length : natural;
    variable ref_read   : natural := 0;
  begin
    ref_done  <= '0';
    pop_ready <= '0';

    WaitForLevel(reset, '0');
    WaitForClock(clock);


    -- WaitForLevel(input_done);

    -- read ref
    file_open(refFile, c_REF_FILE_NAME);

    report("start comparing to ref...");
    while ref_read < c_REF_FILE_LENGTH loop
      pop_ready <= '1';
      WaitForClock(clock, pop_fire);
      readBinaryFile(refFile, ref, ref_length);

      -- report("Comparing: " & to_string(pop_data) & " and " & to_string(ref));
      check_equal(pop_data, ref);
      assert ref = pop_data report "ERROR: " & to_string(ref) & " != " & to_string(pop_data) severity error;

      ref_read := ref_read + ref_length / (n_channels * 32);
    end loop;

    pop_ready <= '0';
    report("...done comparing to ref");
    file_close(refFile);
    ref_done  <= '1';

    WaitForClock(clock, 10);


  end process;  -- compare_results

  DUT : entity design.sqrt_calc
    port map (
      i_reset      => reset,
      i_clock      => clock,
      i_input  => push_data(15 downto 0),
      i_input_valid => push_valid,
      o_input_ready => push_ready,
      o_output   => pop_data_16,
      o_output_valid  => pop_valid,
      i_output_ready  => pop_ready
      );

  pop_data <= x"0000" & pop_data_16;

end architecture;
