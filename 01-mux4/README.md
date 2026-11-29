# 4-to-1 Multiplexer

A 4-to-1 multiplexer with a configurable data width, written in VHDL, together with its testbench.

## Overview

The multiplexer has four data inputs and uses a 2-bit select signal to choose which one is sent to the output.

| Port | Direction | Width | Description |
|------|:---------:|-------|-------------|
| `in1` to `in4` | in | `dataWidth` bits | Data inputs |
| `sel` | in | 2 bits | Select signal |
| `o` | out | `dataWidth` bits | Selected data |

| `sel` | `o` |
|:-----:|:---:|
| `"00"` | `in1` |
| `"01"` | `in2` |
| `"10"` | `in3` |
| `"11"` | `in4` |
| others | all `'X'` |

The design uses a `process` with a `case` statement. All data ports and `sel` are of type `UNSIGNED` from the `numeric_std` package.

The testbench sets `dataWidth` to 8 and gives the inputs the fixed values `AA`, `BB`, `CC` and `DD` (hex). `sel` starts at `"00"` and increases by 1 every 10 ns. After `"11"`, it wraps around to `"00"`.

## Folder Structure

- `MUX4.vhd`: the multiplexer design
- `MUX4TB.vhd`: the testbench
- `README.md`: project documentation

## What I Learned

- **Generics (`generic` and `generic map`)**: A generic is a parameter of an entity. Here, `dataWidth` sets the width of the data ports, so the design can be reused with different widths without editing its code. `generic map` gives the generic its value when the entity is instantiated.
- **Direct entity instantiation (`entity work.MUX4(rtl)`)**: This places an entity inside another design without a separate component declaration. `work` is the library the current design is compiled into, `MUX4` is the entity name, and `rtl` is the architecture to use.

## Notes

- `dataWidth` has no default value, so a value must be provided with `generic map` when instantiating `MUX4` in this testbench.
- The design is generic, but the testbench currently works with 8 bits only: `o` is declared with a fixed range, and the input values are 8-bit hex literals. Changing `dataWidth` alone is not enough.
- In the testbench process, the order of statements matters. `wait for 10 ns;` comes before `sel <= sel + 1;` so that `"00"` is held for the first 10 ns. In the reverse order, `sel` changes to `"01"` right at the start of the simulation.
- The `when others` branch is needed because each bit of `sel` is a `std_logic` value, which can be more than just `'0'` or `'1'` (for example `'U'`, `'X'` or `'Z'`).
- The testbench process repeats forever, so run the simulation for a limited time. At least 40 ns is needed to see all four selections.
