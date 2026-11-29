library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;

entity MUX4TB is
end MUX4TB;

architecture sim of MUX4TB is
  constant dataWidth : integer := 8;

  signal in1 : UNSIGNED(dataWidth - 1 downto 0) := X"AA";
  signal in2 : UNSIGNED(dataWidth - 1 downto 0) := X"BB";
  signal in3 : UNSIGNED(dataWidth - 1 downto 0) := X"CC";
  signal in4 : UNSIGNED(dataWidth - 1 downto 0) := X"DD";

  signal sel : UNSIGNED(1 downto 0) := "00";

  signal o : UNSIGNED(7 downto 0);
begin

  i_mux : entity work.MUX4(rtl)
    generic map(
      dataWidth => dataWidth
    )
    port map
    (
      in1 => in1,
      in2 => in2,
      in3 => in3,
      in4 => in4,

      sel => sel,

      o => o
    );

  process
  begin
    wait for 10 ns;
    sel <= sel + 1;
  end process;
end sim;