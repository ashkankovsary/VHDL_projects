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

### Counting with a procedure

All four counters (`tick`, seconds, minutes and hours) work the same way, so the design uses one procedure, `incrementwrap`, for all of them.

| Parameter | Kind | Direction | Description |
|-----------|------|:---------:|-------------|
| `counter` | signal | inout | The counter to update |
| `wrapValue` | constant | in | Number of values the counter goes through, from 0 to `wrapValue - 1` |
| `wrapped` | variable | out | `true` only if the counter returned to 0 in this call |
| `enable` | constant | in | The counter changes only when this is `true` |

If `enable` is `true`, the counter increases by one, or returns to 0 after `wrapValue - 1`. If `enable` is `false`, the counter keeps its value and `wrapped` is `false`.

The clocked process calls the procedure four times and uses one variable, `wrap`, to connect the calls:

```vhdl
incrementwrap(tick, f, wrap, true);
incrementwrap(s_counter, 60, wrap, wrap);
incrementwrap(m_counter, 60, wrap, wrap);
incrementwrap(h_counter, 24, wrap, wrap);
```

`tick` is always enabled. Each of the other counters is enabled only when the counter before it has just wrapped.

The testbench sets `f` to 10 and generates a clock with a 2 ns period, so one second of the timer takes 20 ns of simulation time. It also applies a reset pulse from 60 ns to 62 ns, which includes the rising edge at 61 ns.

## Folder Structure

- `timer.vhd`: the timer design
- `timerTB.vhd`: the testbench
- `README.md`: project documentation

## What I Learned

- **`procedure`**: A named block of statements that can be called many times with different parameters. It does not return a value like a function; it can give results back through its `out` and `inout` parameters. In this project, one procedure replaces the nested `if` statements that updated the counters.
- **Sensitivity list and `wait`**: A process cannot have both. It either has a sensitivity list, which runs it again when one of the listed signals changes, or uses `wait` statements to control when it pauses and continues. This applies to every form of `wait`, such as `wait on` and `wait for`.
- **`out` and `inout` ports**: An `out` port sends a value out of the design. An `inout` port is bidirectional, so data can also come in through it. The time outputs of this timer only send data out, so `out` is the right choice.
- **Default delay**: A signal assignment without `after` has a delay of zero, so `s <= s_counter;` means the same as `s <= s_counter after 0 ns;`. The new value still does not appear instantly: it is applied one delta cycle later, a very small simulation step that does not advance the simulation time.

## Notes

- The order of the four procedure calls matters, because each call uses the `wrap` result of the call before it.
- A variable gets its new value immediately, so the next call can use `wrap` on the same clock edge. The counters are signals, so their new values are applied after the process suspends.
- Assign `wrapped` in every path of the procedure, including when `enable` is `false`. This makes the behavior clear to the reader instead of relying on a default value.
- The range of an output port should match the range of the signal connected to it. When only the ports had a range, GHDL did not compile the testbench, so the testbench signals use the same ranges as the ports.
- Inside a process, a signal does not get its new value immediately. The value is applied after the process suspends, so the following lines still read the old value. Copying a counter to an output right after changing it, inside the same clocked process, therefore leaves the output one update behind.
- Before VHDL-2008, an `out` port cannot be read inside the design. Using internal signals for the counters avoids this problem.
- Each output should be driven from only one place. If two processes assign the same signal, it gets two drivers, even if the two assignments never run at the same moment. The `integer` type does not allow multiple drivers.
- `'Z'` is not a way to solve this here. It is not an `integer` value, and it is meant for lines that are really shared, such as a bus.
- Giving an `integer` a `range` limits its allowed values. It also helps synthesis use only as many bits as needed.
- The range of `tick` depends on the generic (`0 to f - 1`). `f` has no default value, so it must be set with `generic map` in this testbench, and it must be at least 1.
- For the timer to count real seconds, `f` must match the clock frequency in Hz.
- Watch for copy mistakes in similar lines. An earlier version assigned `m_counter` to `h`. A mistake like this only becomes visible after the minutes or hours start changing, so a very short simulation can miss it.
- The clock in the testbench never stops, so run the simulation for a limited time. With the current values, seeing the time return from `23:59:59` to `00:00:00` takes about 1.73 ms of simulation time.
