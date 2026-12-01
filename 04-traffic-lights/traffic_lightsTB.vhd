library ieee;
use ieee.std_logic_1164.all;

entity traffic_lightsTB is
end traffic_lightsTB;

architecture sim of traffic_lightsTB is
  constant f          : integer   := 1;
  constant period     : time      := 1000 ms;
  signal clk          : std_logic := '0';
  signal reset        : std_logic := '0';
  signal north_red    : std_logic;
  signal north_yellow : std_logic;
  signal north_green  : std_logic;
  signal west_red     : std_logic;
  signal west_yellow  : std_logic;
  signal west_green   : std_logic;
begin
  trafic_lights : entity work.traffic_lights(rtl)
    generic map(
      f => f
    )
    port map
    (
      clk => clk,
      r   => reset,
      nr  => north_red,
      ny  => north_yellow,
      ng  => north_green,
      wr  => west_red,
      wy  => west_yellow,
      wg  => west_green

    );

  clk <= not clk after period / 2;

  process
  begin
    wait for period * 107;
    reset <= '1';
    wait for period * 10;
    reset <= '0';
    wait;
  end process;

end sim;