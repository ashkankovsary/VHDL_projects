library ieee;
use ieee.std_logic_1164.all;

entity traffic_lights is
  generic (
    f : integer
  );
  port (
    clk : in std_logic;
    r   : in std_logic;
    nr  : out std_logic;
    ny  : out std_logic;
    ng  : out std_logic;
    wr  : out std_logic;
    wy  : out std_logic;
    wg  : out std_logic
  );
end traffic_lights;

architecture rtl of traffic_lights is

  type stage_type is (north_next, north_start, north, north_stop,
    west_next, west_start, west, west_stop);

  constant tn_next  : integer := 10; --second
  constant tn_start : integer := 10; --second
  constant tn       : integer := 1; --minute
  constant tn_stop  : integer := 10; --second
  constant tw_next  : integer := 10; --second
  constant tw_start : integer := 10; --second
  constant tw       : integer := 1; --minute
  constant tw_stop  : integer := 10; --second

  function counterVal (second : integer := 0;
    minute                      : integer := 0) return integer is
    variable total_second       : integer;
  begin
    total_second := minute * 60 + second;
    return total_second * f - 1;
  end function;

  function larger (assignedVal : integer;
    mainVal                      : integer) return integer is
  begin
    if assignedVal > mainVal then
      return assignedVal;
    else
      return mainVal;
    end if;
  end function;

  function maximum (t1 : integer := 0;
    t2                   : integer := 0;
    t3                   : integer := 0;
    t4                   : integer := 0;
    t5                   : integer := 0;
    t6                   : integer := 0;
    t7                   : integer := 0;
    t8                   : integer := 0
  ) return integer is
    variable max : integer := 0;
  begin
    max := larger(counterVal(second => t1), max);
    max := larger(counterVal(second => t2), max);
    max := larger(counterVal(minute => t3), max);
    max := larger(counterVal(second => t4), max);
    max := larger(counterVal(second => t5), max);
    max := larger(counterVal(second => t6), max);
    max := larger(counterVal(minute => t7), max);
    max := larger(counterVal(second => t8), max);
    return max;
  end function;

  signal stage : stage_type                                                                                 := north_next;
  signal tick  : integer range 0 to maximum(tn_next, tn_start, tn, tn_stop, tw_next, tw_start, tw, tw_stop) := 0;

begin
  process (clk)

    impure function advanceTimer (second : integer := 0;
      minute                               : integer := 0
    ) return boolean is
    begin
      if tick = counterVal(second => second, minute => minute) then
        tick <= 0;
        return true;
      else
        tick <= tick + 1;
        return false;
      end if;
    end function;

  begin
    if rising_edge(clk) then
      if r = '1' then
        stage <= north_next;
        nr    <= '1';
        ny    <= '0';
        ng    <= '0';
        wr    <= '1';
        wy    <= '0';
        wg    <= '0';
        tick  <= 0;
      else
        nr <= '0';
        ny <= '0';
        ng <= '0';
        wr <= '0';
        wy <= '0';
        wg <= '0';
        case stage is
          when north_next =>
            nr <= '1';
            wr <= '1';
            if advanceTimer(second => tn_next) then
              stage <= north_start;
            end if;
          when north_start =>
            nr <= '1';
            ny <= '1';
            wr <= '1';
            if advanceTimer(second => tn_start) then
              stage <= north;
            end if;
          when north =>
            ng <= '1';
            wr <= '1';
            if advanceTimer(minute => tn) then
              stage <= north_stop;
            end if;
          when north_stop =>
            ng <= '1';
            ny <= '1';
            wr <= '1';
            if advanceTimer(second => tn_stop) then
              stage <= west_next;
            end if;
          when west_next =>
            nr <= '1';
            wr <= '1';
            if advanceTimer(second => tw_next) then
              stage <= west_start;
            end if;
          when west_start =>
            nr <= '1';
            wr <= '1';
            wy <= '1';
            if advanceTimer(second => tw_start) then
              stage <= west;
            end if;
          when west =>
            nr <= '1';
            wg <= '1';
            if advanceTimer(minute => tw) then
              stage <= west_stop;
            end if;
          when west_stop =>
            nr <= '1';
            wg <= '1';
            wy <= '1';
            if advanceTimer(second => tw_stop) then
              stage <= north_next;
            end if;
        end case;
      end if;
    end if;

  end process;

end rtl;