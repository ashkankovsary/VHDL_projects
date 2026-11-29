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
begin

  process (clk)
  begin
    if rising_edge(clk) then
      if r = '1' then
        tick      <= 0;
        s_counter <= 0;
        m_counter <= 0;
        h_counter <= 0;
      else
        if tick = f - 1 then
          tick <= 0;
          if s_counter = 59 then
            s_counter <= 0;
            if m_counter = 59 then
              m_counter <= 0;
              if h_counter = 23 then
                h_counter <= 0;
              else
                h_counter <= h_counter + 1;
              end if;
            else
              m_counter <= m_counter + 1;
            end if;
          else
            s_counter <= s_counter + 1;
          end if;
        else
          tick <= tick + 1;
        end if;
      end if;
    end if;
  end process;

  s <= s_counter;
  m <= m_counter;
  h <= h_counter;

end rtl;