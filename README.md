# FPGA design and profiling

**[Start with the Nexys A7 matrix multiplier](matrix.md)**. The pipelined design took 31 cycles with one DSP. Unrolling the product loop used three DSPs and took 43 cycles. The design note walks through the schedule, the cost in logic and what we verified on the board.

These University of Guelph team projects cover structural VHDL, static timing, hardware/software profiling and high-level synthesis. The individual experiments below include RTL, simulation tests and measurements.

| Project | Hardware or tool | Evidence |
| --- | --- | --- |
| 3 × 3 matrix multiplier | Nexys A7, VHDL and C++ HLS | [Board results and four schedules](matrix.md) |
| Four-bit arithmetic unit and two-lane SIMD core | Artix-7, Nexys A7, VHDL | [RTL](simd/rtl/) · [Testbenches](simd/test/) |
| Adder architecture comparison | Vivado, 100 MHz target | [Slack for nine configurations](measurements/adder-timing.csv) |
| Matrix profiling and AXI peripherals | Cortex-A9, MicroBlaze, ZedBoard | [Three workload sizes](measurements/zynq-profile.csv) |
| HLS accelerator exploration | Vivado HLS, ZedBoard target | [21 multiplier configurations](measurements/hls-configurations.csv) |

## A four-bit ALU becomes a two-lane processor

**Situation.** Our first arithmetic unit operated on one pair of four-bit operands. We wanted one instruction to operate on two independent pairs.

**Task.** Reuse the arithmetic stages, add operand storage for each lane, and verify both results when the instruction or operand address changes.

**Action.** We chained four one-bit stages in each ALU. A shared three-bit instruction drives two ALUs, and four operand memories supply the two pairs of inputs. The board wrapper handles the switches, iteration control, and seven-segment display separately from the arithmetic core.

**Result.** The single-lane board design used 21 LUTs and 20 registers after implementation. The two-lane top synthesized to 119 LUTs and 70 registers. The original SIMD testbench passes 18 directed output assertions. An exhaustive check added for this portfolio verifies the four result bits and carry across **2,048** operand/opcode combinations.

From the repository root, run the original SIMD testbench and the new arithmetic regression with NVC. The script also elaborates the board-level top. Tested with NVC 1.23. [Earlier six-bit FPGA adder project](https://github.com/aaltahms/hierarchical-6-bit-fpga-adder)

```sh
./simd/verify.sh
```

## Choosing an adder for 100 MHz

**Situation.** A correct sum in simulation does not establish that its carry path meets a clock deadline. **Task.** Compare ripple-carry, carry-select, and carry-lookahead designs at 16, 32, and 64 bits. **Action.** Our team registered the arithmetic paths, ran directed functional tests, and compared the timing evidence at a 10 ns clock target. **Result.** All nine variants passed the directed tests. Carry-select had positive setup slack at every width, including **+1.608 ns at 64 bits**. Ripple-carry dropped from **+0.585 ns at 16 bits** to **−24.692 ns at 64 bits**. The 64-bit carry-lookahead result still had unplaced paths and is preliminary. [Timing data and implementation stages](measurements/adder-timing.csv)

## Finding the Zynq bottleneck

**Situation.** The same matrix program spent its time very differently as its inputs grew. **Task.** Find which operations warranted acceleration and verify that processor software could exchange values with a custom arithmetic peripheral. **Action.** We profiled three matrix sizes on the Cortex-A9, mapped MicroBlaze switches and LEDs through AXI GPIO, and exercised a 32-bit AXI4-Lite arithmetic peripheral from C. **Result.** UART accounted for **93.23%** of samples at 16 × 16. At 64 × 64, multiplication took **59.71%**, or 10.880 ms of the 18.220 ms sample total. Board captures showed the expected sum and product for operands 2 and 3. Eighteen software matrix-addition cases passed. [Profiling data](measurements/zynq-profile.csv)

## Trading DSP blocks for clock cycles

**Situation.** A baseline 3 × 3 matrix multiplier shared one DSP block across the product loop. **Task.** Determine which HLS directives improved latency and what extra hardware they cost. **Action.** Our team compared 21 configurations and checked the baseline and optimized outputs in C/RTL co-simulation. Unrolling the inner loop supplied parallel multipliers. Partitioning both input arrays supplied enough operands to feed them.

**Result.** The combined design reduced maximum latency from **106 to 34 cycles** while increasing DSP use from **one to three**. Unrolling alone gave 52 cycles and partitioning alone gave 79 in the HLS report. The table distinguishes clock estimates from cycle counts. The separately routed baseline met its 10 ns target. [Configuration data](measurements/hls-configurations.csv)

![Baseline 106 cycles, partitioning 79, unrolling 52, and their combination 34.](measurements/hls-latency.svg)

| Configuration | Directives | Latency | DSPs | LUTs |
| --- | --- | ---: | ---: | ---: |
| Baseline | None | 106 cycles | 1 | 52 |
| A | Unroll product loop by 3 | 52 cycles | 3 | 63 |
| E | Partition both input arrays | 79 cycles | 1 | 122 |
| AE | Combine A and E | 34 cycles | 3 | 69 |

In the full CSV, B requests pipelining of the product loop, C requests top-level dataflow, and D requests inlining. In a separate 8 × 8 DCT comparison, the fastest cycle schedule took 495 cycles and could accept another block after 114. Its estimated clock period exceeded the target. In an image-filter study, two-entry FIFOs removed the estimated block RAM use, but RTL packaging stopped before export.
