# Timer

A timer that counts seconds, minutes and hours, written in VHDL, together with its testbench.

## Overview

The timer counts clock cycles. After every `f` cycles, it advances the time by one second.

| Name | Kind | Direction | Type / Range | Description |
|------|------|:---------:|--------------|-------------|
| `f` | generic | - | `integer` | Number of clock cycles per second of the timer |
| `clk` | port | in | `std_logic` | Clock |
| `r` | port | in | `std_logic` | Synchronous reset, active when `'1'` |
| `s` | port | out | `integer`, 0 to 59 | Seconds |
| `m` | port | out | `integer`, 0 to 59 | Minutes |
| `h` | port | out | `integer`, 0 to 23 | Hours |

On each rising edge of the clock:

- If `r` is `'1'`, the cycle counter and the time are set to zero.
- Otherwise, the internal signal `tick` counts the clock cycles from 0 to `f - 1`.
- When `tick` reaches `f - 1`, it returns to 0 and the seconds increase by one.
- After 59 seconds, the seconds return to 0 and the minutes increase by one.
- After 59 minutes, the minutes return to 0 and the hours increase by one.
- After `23:59:59`, the time returns to `00:00:00`.

The design keeps the time in three internal signals (`s_counter`, `m_counter` and `h_counter`). A clocked process updates them, and three concurrent statements copy them to the outputs.

The testbench sets `f` to 10 and generates a clock with a 2 ns period, so one second of the timer takes 20 ns of simulation time. It also applies a reset pulse from 60 ns to 62 ns, which includes the rising edge at 61 ns.

## Folder Structure

- `timer.vhd`: the timer design
- `timerTB.vhd`: the testbench
- `README.md`: project documentation

## What I Learned

- **Sensitivity list and `wait`**: A process cannot have both. It either has a sensitivity list, which runs it again when one of the listed signals changes, or uses `wait` statements to control when it pauses and continues. This applies to every form of `wait`, such as `wait on` and `wait for`.
- **`out` and `inout` ports**: An `out` port sends a value out of the design. An `inout` port is bidirectional, so data can also come in through it. The time outputs of this timer only send data out, so `out` is the right choice.
- **Default delay**: A signal assignment without `after` has a delay of zero, so `s <= s_counter;` means the same as `s <= s_counter after 0 ns;`. The new value still does not appear instantly: it is applied one delta cycle later, a very small simulation step that does not advance the simulation time.

## Notes

- Inside a process, a signal does not get its new value immediately. The value is applied after the process suspends, so the following lines still read the old value. Copying a counter to an output right after changing it, inside the same clocked process, therefore leaves the output one update behind.
- Before VHDL-2008, an `out` port cannot be read inside the design. Using internal signals for the counters avoids this problem.
- Each output should be driven from only one place. If two processes assign the same signal, it gets two drivers, even if the two assignments never run at the same moment. The `integer` type does not allow multiple drivers.
- `'Z'` is not a way to solve this here. It is not an `integer` value, and it is meant for lines that are really shared, such as a bus.
- Giving an `integer` a `range` limits its allowed values. It also helps synthesis use only as many bits as needed.
- The range of `tick` depends on the generic (`0 to f - 1`). `f` has no default value, so it must be set with `generic map` in this testbench, and it must be at least 1.
- For the timer to count real seconds, `f` must match the clock frequency in Hz.
- Watch for copy mistakes in similar lines. An earlier version assigned `m_counter` to `h`. A mistake like this only becomes visible after the minutes or hours start changing, so a very short simulation can miss it.
- The clock in the testbench never stops, so run the simulation for a limited time. With the current values, seeing the time return from `23:59:59` to `00:00:00` takes about 1.73 ms of simulation time.
