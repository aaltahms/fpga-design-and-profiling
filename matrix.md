# A 3 × 3 multiplier on the Nexys A7

**December 2026 · University of Guelph team project**
[Four HLS schedules as CSV](measurements/matrix-december.csv) · [Interactive comparison](https://aaltahms.github.io/#fpga)

Our fastest HLS schedule used one DSP. Both schedules with three DSPs took twelve cycles longer. The interesting choice was whether we could afford the extra lookup tables to keep that one DSP busy.

## Size the accumulator first

An unsigned six-bit input can reach 63. A product fits in 12 bits, but the biggest dot product is 3 × 63² = 11,907. We kept 14 bits for the sum. For the first entry in our board example, 1 × 9 + 2 × 6 + 3 × 3 = 30. That gave us a simple value to check on the display, **C00 001E**.

## What changed when we rescheduled the C++ loop?

We targeted the Artix-7 xc7a100tcsg324-3 at 10 ns in Vivado HLS 2016.3. All four rows below are synthesis results for this project.

| Schedule | Latency (cycles) | Interval (cycles) | DSPs | LUTs | FFs | Estimated period |
|---|---:|---:|---:|---:|---:|---:|
| Baseline | 79 | 80 | 1 | 50 | 42 | 8.18 ns |
| Pipeline | **31** | **32** | 1 | 124 | 70 | 8.18 ns |
| Unroll | 43 | 44 | 3 | 50 | 79 | 8.18 ns |
| Unroll + partition | 43 | 44 | 3 | **25** | 73 | 9.12 ns |

Pipelining flattened the loops into 27 iterations. A new iteration could start every cycle. At the same target clock, a matrix took 31 cycles instead of 79, while the logic estimate rose from 50 to 124 LUTs. The matrix interval fell from 80 cycles to 32.

Partitioning the unrolled design halved the LUT estimate without changing its latency. Multiplexer LUTs fell from 13 to five. The 9.12 ns period estimate exceeds the 8.75 ns scheduling budget after clock uncertainty. That option still needs a routing check.

The two retained XSim C/RTL co-simulation reports each show four passing cases. The pipeline measured 31 cycles per result with a 32-cycle interval. Unrolling with partitioning measured 43 and 44. Blank cells in the CSV indicate no retained co-simulation result.

## What ran on the board?

We also implemented a serial VHDL datapath. It consumes one product per cycle for 27 cycles from input capture to completion. The surrounding logic loads the matrices from ROM and steps through entries on the display.

The routed board design met 100 MHz with **+0.629 ns setup slack** and **+0.150 ns hold slack**. The complete design used 648 LUTs, 562 flip-flops and no DSP blocks. The multiplier itself used 411 LUTs and 368 flip-flops. That core latency excludes the loader and display, so it measures a different boundary from the HLS transaction.

The figures above come from our December design report and retained synthesis and verification results. The [earlier 21-configuration lab](measurements/hls-configurations.csv) used a different baseline and target.
