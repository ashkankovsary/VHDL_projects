# Traffic Light Controller

A two-way traffic light controller written in VHDL as an 8-state state machine. It controls one traffic light for the north direction and one for the west direction, plus its testbench.

## Overview

**Generic**

- `f`: the number of clock cycles per second

**Inputs**

- `clk`: clock; the design works on its rising edge
- `r`: synchronous reset (active high)

**Outputs**

- `nr`, `ny`, `ng`: red, yellow and green lamps of the north light
- `wr`, `wy`, `wg`: red, yellow and green lamps of the west light

A lamp is on when its output is `'1'`. More than one lamp of the same light can be on at the same time.

**States**

The states repeat in this order:

| State | North light | West light | Duration |
|-------|-------------|------------|----------|
| `north_next` | Red | Red | 10 s |
| `north_start` | Red + Yellow | Red | 10 s |
| `north` | Green | Red | 1 min |
| `north_stop` | Yellow + Green | Red | 10 s |
| `west_next` | Red | Red | 10 s |
| `west_start` | Red | Red + Yellow | 10 s |
| `west` | Red | Green | 1 min |
| `west_stop` | Red | Yellow + Green | 10 s |

When `r` is `'1'` on a rising edge, the controller goes back to `north_next`, clears the timer and turns on both red lamps.

**Timing**

- Each duration is defined once as a constant. `north` and `west` (`tn`, `tw`) are in minutes; the others are in seconds.
- `tick` counts clock cycles. `counterVal` converts a time to the last value `tick` has to reach.
- `advanceTimer` moves the timer forward. It returns `true` and clears `tick` when the time is over.
- The range of `tick` is calculated from the longest duration, using the custom `maximum` and `larger` functions.

**Testbench**

The testbench sets `f` to 1 with a 1000 ms clock period, so one clock cycle is one second. It applies a reset after 107 clock periods and holds it for 10 periods.

## Folder Structure

- `traffic_lights.vhd`: the traffic light controller design
- `traffic_lightsTB.vhd`: the testbench

## What I Learned

- State machines with a custom type: `type` can define a list of named states. A signal of that type holds the current state, and `case` decides what the outputs are and when to move to the next state.
- `function`: a reusable block of code that returns a value. Parameters can have default values and can be passed by name, such as `advanceTimer(minute => 1)`.
- `impure function`: a function that can use things outside its own parameters, so the same call may give different results. Here, `advanceTimer` is declared inside the process, where it reads and updates the `tick` signal.

## Notes

- Inside a process, a signal does not change immediately. If it is assigned more than once in the same run, the last assignment wins.
- The simulator checks the range of every assigned value, even one that a later line would replace.
- A signal without an initial value starts at the leftmost value of its type. For a plain `integer`, that is a very large negative number, so a counter may seem stuck.
- `U` means uninitialized. The light outputs are `U` until the first rising edge of the clock.
- The reset is synchronous, so the reset pulse must be active during a rising edge. Writing its timing in terms of `period` helps with this.
- `f` and the clock period must match. For example, `f = 10` needs a period of 100 ms.
- Keep time units consistent. If you change which durations use minutes, update both the `case` statement and the `maximum` function. Its arguments are passed by position, so their order matters.
