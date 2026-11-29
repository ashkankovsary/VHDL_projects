library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;

entity flip_flopTB is
end flip_flopTB;

architecture sim of flip_flopTB is
  constant f      : integer   := 100e6;
  constant period : time      := 1000 ms / f;
  signal clk      : std_logic := '0';
  signal reset    : std_logic := '0';
  signal input1   : std_logic := '0';
  signal output1  : std_logic;
begin
  FF : entity work.flip_flop(rtl) port map
    (
    clk => clk,
    r   => reset,
    i1  => input1,
    o1  => output1
    );

  clk <= not clk after period / 2;

  process
  begin
    input1 <= '1';
    wait for 13 ns;
    input1 <= '0';
    wait for 15 ns;
    input1 <= '1';
    wait for 21 ns;
    reset <= '1';
    wait for 20 ns;
    reset <= '0';
    wait for 14 ns;
    input1 <= '0';
    wait;
  end process;

end sim;