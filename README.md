# FPGA Clocking and Timing

Clock division, generated-clock constraints and static timing analysis on an Artix-7 FPGA (Digilent Nexys A7-50T, `xc7a50ticsg324-1L`). Five sequential designs written in Verilog, verified with testbenches and post-implementation timing simulation in Vivado 2026.1, and tested on the board.

> Course project for **EHB 436E Digital System Design Applications**, Istanbul Technical University (Experiment IV: Sequential Design).

## Skills demonstrated

* **RTL design in Verilog:** flip-flops with synchronous and asynchronous reset, shift register, parameterized clock divider, multiplexed 7-segment display driver, binary-to-BCD conversion (Double Dabble), clock-enable based speed control
* **Verification:** testbenches that measure frequency, duty cycle and timing and print PASS/FAIL, a "virtual display" testbench that decodes the 7-segment outputs, parameter scaling to make long simulations practical
* **Timing closure:** primary and generated clock constraints, false paths, setup/hold analysis, critical path and maximum frequency
* **Gate-level verification:** post-implementation timing simulation with SDF delays, handling of GSR and setup/hold-safe stimulus
* **FPGA implementation:** pin constraints, mapping to FPGA primitives (FDRE, FDCE, FDSE, CARRY4, BUFG), utilization analysis, bitstream generation and hardware testing
* **Tools:** AMD Vivado (synthesis, implementation, XSim, timing reports), Digilent Nexys A7

## Designs

| Design | Description | Files |
|---|---|---|
| D flip-flops | Positive-edge D flip-flop with synchronous (FDRE) and asynchronous active-low (FDCE + LUT1) reset | `rtl/DFF_sync.v`, `rtl/DFF_async.v` |
| Shift register | 8-bit serial-in parallel-out register, clocked by a push button | `rtl/shift8.v` |
| Clock divider | Parameterized counter-based divider, f_out = f_in / (2 · CLK_DIV), 50 % duty cycle | `rtl/clk_divider.v` |
| Stopwatch | 0000 to 9999 s counter on four 7-segment displays: 1 Hz count clock, 200 Hz display multiplexing, Double Dabble BCD conversion | `rtl/stopwatch.v`, `rtl/bin2bcd.v` |
| Sliding LEDs | One lit LED moving across 16 LEDs at 10, 20 or 50 Hz or paused, using a single clock domain and a clock enable | `rtl/sliding_leds.v` |

Testbenches are in `sim/`, constraint files in `constraints/`.

## Results

| | Stopwatch | Sliding LEDs |
|---|---|---|
| Worst setup slack (WNS) | 5.664 ns | 4.990 ns |
| Worst hold slack (WHS) | 0.103 ns | 0.154 ns |
| Failing endpoints | 0 | 0 |
| Critical path | | 4.732 ns (61 % routing), f_max ≈ 200 MHz |
| Output delay in timing simulation | | 11.8 ns after the clock edge |

* **Generated clocks:** the divided clocks of the stopwatch are defined with `create_generated_clock`. Because the divider output is used both as a clock and as toggle data, Vivado reported a false hold violation of −59.6 ns; it was identified and removed with `set_false_path`.
* **Clock enable vs. derived clocks:** the stopwatch distributes its divided clocks over general routing (only one BUFG), while the sliding LED design keeps everything in one 100 MHz clock domain, which is the recommended FPGA practice.
* **Post-implementation simulation:** the gate-level simulation of the sliding LEDs shows the real output delay and sub-nanosecond glitches between LED bits that are invisible in behavioral simulation.
* **Clock divider:** 1 MHz, 100 Hz and 1 Hz outputs measured in simulation with exact periods and 50 % duty cycle.

All three board designs (shift register, stopwatch, sliding LEDs) were programmed on a Nexys A7-50T and worked as expected.

## Repository structure

| Folder | Contents |
|---|---|
| `rtl/` | Verilog design sources |
| `sim/` | Testbenches |
| `constraints/` | XDC files: pins, primary clock, generated clocks, false paths |
| `bitstreams/` | Bitstreams tested on the Nexys A7-50T |
| `report/` | Full project report (theory, code explanations, results and analysis) |

## Running

Open `DSDA_exp4.xpr` in Vivado, set the top module and testbench of the design you want to run, and enable only its XDC file. Generated Vivado folders (`*.runs`, `*.sim`, `*.cache`) are not stored in the repository; Vivado creates them again when a run is started.
