library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;

entity MUX4 is
  generic (
    dataWidth : integer
  );
  port (
    in1 : in UNSIGNED(dataWidth - 1 downto 0);
    in2 : in UNSIGNED(dataWidth - 1 downto 0);
    in3 : in UNSIGNED(dataWidth - 1 downto 0);
    in4 : in UNSIGNED(dataWidth - 1 downto 0);

    sel : in UNSIGNED(1 downto 0);

    o : out UNSIGNED(dataWidth - 1 downto 0)
  );
end MUX4;

architecture rtl of MUX4 is
begin
  process (in1, in2, in3, in4, sel)
  begin
    case sel is
      when "00" =>
        o <= in1;
      when "01" =>
        o <= in2;
      when "10" =>
        o <= in3;
      when "11" =>
        o <= in4;
      when others  =>
        o <= (others => 'X');
    end case;
  end process;
end rtl;