library ieee;
use ieee.std_logic_1164.all;

entity timerTB is
end timerTB;

architecture sim of timerTB is
  constant f      : integer   := 10;
  constant period : time      := 2 ns;
  signal clk      : std_logic := '0';
  signal reset    : std_logic := '0';
  signal second   : integer range 0 to 59;
  signal minute   : integer range 0 to 59;
  signal hour     : integer range 0 to 23;
begin
  Timer : entity work.timer(rtl)
    generic map(
      f => f
    )
    port map
    (
      clk => clk,
      r   => reset,
      s   => second,
      m   => minute,
      h   => hour
    );

  clk <= not clk after period / 2;

  process
  begin
    wait for 60 ns;
    reset <= '1';
    wait for 2 ns;
    reset <= '0';
    wait;
  end process;

end sim;