# D Flip-Flop with Synchronous Reset

A D flip-flop with a synchronous reset, written in VHDL, together with its testbench.

## Overview

On each rising edge of the clock, the flip-flop copies the input to the output. If the reset is `'1'` at that edge, the output becomes `'0'` instead.

| Port | Direction | Description |
|------|:---------:|-------------|
| `clk` | in | Clock |
| `r` | in | Synchronous reset, active when `'1'` |
| `i1` | in | Data input |
| `o1` | out | Data output |

| Clock | `r` | `o1` |
|-------|:---:|:----:|
| Rising edge | `'1'` | `'0'` |
| Rising edge | `'0'` | `i1` |
| No rising edge | any | keeps its value |

All ports are of type `std_logic`.

The testbench generates a clock from a frequency constant `f` (100 MHz), which gives a 10 ns period. A separate process changes the data input and the reset at different times, then stops with `wait;`.

## Folder Structure

- `flip_flop.vhd`: the flip-flop design
- `flip_flopTB.vhd`: the testbench
- `README.md`: project documentation

## What I Learned

- **Rising edge (`rising_edge`)**: A rising edge is the moment a signal goes from `'0'` to `'1'`. `rising_edge(clk)` is true only at that moment, so the code inside the `if` runs only on the rising edges of the clock.
- **Synchronous reset**: A reset that takes effect only on a clock edge. In the code, `r` is checked inside the `rising_edge` condition, so setting `r` to `'1'` does not change the output until the next rising edge.
- **`after`**: Schedules a new signal value for a later time. `clk <= not clk after period / 2;` inverts the clock every half period, again and again. It is used here to generate the clock in the testbench.
- **The `time` type**: A type for time values with units, such as `ms` or `ns`. A `time` value can be divided by an integer, so `1000 ms / f` calculates the clock period from the frequency.
- **Statements outside a process**: Not everything has to be inside a `process`. A signal assignment such as the clock line can be written directly in the architecture, between `begin` and `end`. This is called a concurrent statement. It runs whenever a signal on its right side changes.

## Notes

- Because the reset is synchronous, only `clk` is needed in the sensitivity list of the design process.
- A reset pulse that starts and ends between two rising edges has no effect.
- `o1` has no initial value, so in simulation it is `'U'` (uninitialized) until the first rising edge.
- `clk` needs an initial value (`'0'` here). Without it, it would start as `'U'`, and `not 'U'` is still `'U'`, so the clock would never toggle.
- `after` does not pause a process, but `wait for` does. An earlier version of the clock used both inside a process (`wait for 10 ns;` followed by the `after` assignment). The clock then toggled every 10 ns, so its period was 20 ns instead of 10 ns.
- `wait;` stops only the process it is in. The clock keeps running, so run the simulation for a limited time.
