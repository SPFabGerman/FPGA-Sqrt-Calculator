library ieee;
use ieee.std_logic_1164.all;

library design;

entity hex_decoder is
  port(
    -- LEDs
    i_Value        : in  std_logic_vector(3 downto 0);
    o_SevenSegment : out std_logic_vector(6 downto 0)
    );
end entity hex_decoder;

architecture rtl of hex_decoder is

begin

  p_Reference : process(all)
  begin
    case i_Value is
      when "0000" => o_SevenSegment <= not "0111111";  -- '0'
      when "0001" => o_SevenSegment <= not "0000110";  -- '1'
      when "0010" => o_SevenSegment <= not "1011011";  -- '2'
      when "0011" => o_SevenSegment <= not "1001111";  -- '3'
      when "0100" => o_SevenSegment <= not "1100110";  -- '4'
      when "0101" => o_SevenSegment <= not "1101101";  -- '5'
      when "0110" => o_SevenSegment <= not "1111101";  -- '6'
      when "0111" => o_SevenSegment <= not "0000111";  -- '7'
      when "1000" => o_SevenSegment <= not "1111111";  -- '8'
      when "1001" => o_SevenSegment <= not "1101111";  -- '9'
      when "1010" => o_SevenSegment <= not "1110111";  -- 'A'
      when "1011" => o_SevenSegment <= not "1111100";  -- 'b'
      when "1100" => o_SevenSegment <= not "0111001";  -- 'C'
      when "1101" => o_SevenSegment <= not "1011110";  -- 'd'
      when "1110" => o_SevenSegment <= not "1111001";  -- 'E'
      when "1111" => o_SevenSegment <= not "1110001";  -- 'F'
      when others => null;
    end case;
  end process p_Reference;
end architecture rtl;
