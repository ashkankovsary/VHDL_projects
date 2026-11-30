library ieee;
use ieee.std_logic_1164.all;

entity timer is
  generic (
    f : integer
  );
  port (
    clk : in std_logic;
    r   : in std_logic;
    s   : out integer range 0 to 59 := 0;
    m   : out integer range 0 to 59 := 0;
    h   : out integer range 0 to 23 := 0
  );
end timer;

architecture rtl of timer is
  signal s_counter : integer range 0 to 59    := 0;
  signal m_counter : integer range 0 to 59    := 0;
  signal h_counter : integer range 0 to 23    := 0;
  signal tick      : integer range 0 to f - 1 := 0;

  procedure incrementwrap (signal counter : inout integer;
  constant wrapValue                      : in integer;
  variable wrapped                        : out boolean;
  constant enable                         : in boolean
  ) is
begin
  if enable then
    if counter = wrapValue - 1 then
      wrapped := true;
      counter <= 0;
    else
      wrapped := false;
      counter <= counter + 1;
    end if;
  else
    wrapped := false;
  end if;
end procedure;

begin

process (clk)
  variable wrap : boolean;
begin
  if rising_edge(clk) then
    if r = '1' then
      tick      <= 0;
      s_counter <= 0;
      m_counter <= 0;
      h_counter <= 0;
    else
      incrementwrap(tick, f, wrap, true);
      incrementwrap(s_counter, 60, wrap, wrap);
      incrementwrap(m_counter, 60, wrap, wrap);
      incrementwrap(h_counter, 24, wrap, wrap);
    end if;
  end if;
end process;

s <= s_counter;
m <= m_counter;
h <= h_counter;

end rtl;