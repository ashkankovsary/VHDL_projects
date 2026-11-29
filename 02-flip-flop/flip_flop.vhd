library ieee;
use ieee.std_logic_1164.all;
use ieee.NUMERIC_STD.all;

entity flip_flop is
  port (
    clk : in std_logic;
    r   : in std_logic;
    i1  : in std_logic;
    o1  : out std_logic
  );
end flip_flop;

architecture rtl of flip_flop is
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if r = '1' then
        o1 <= '0';
      else
        o1 <= i1;
      end if;
    end if;
  end process;

end rtl;