# Assignment 2 — Student-ID-Based Pipelined Arithmetic Using TL-Verilog

## Objective
Implement and simulate a personalized three-stage arithmetic pipeline in Makerchip, with correctly aligned data and valid signals.

## Student ID and parameter derivation

Original ID: `24EG104A38`. Removing letters gives `2410438`. I selected the last five numerical digits, `10438`, as permitted by the instructor.

| Parameter | Derivation | Value |
|---|---|---:|
| A | First two digits | 10 |
| B | Middle digit | 4 |
| C | Last two digits | 38 |
| D | 1 + 0 + 4 + 3 + 8 | 16 |

The last digit (8) selects Y = (A+B+C) × D. The second-last digit (3) selects three stages. The first digit (1) selects input acceptance every cycle during normal operation.

## Manual calculation

Y = (10 + 4 + 38) × 16 = 52 × 16 = **832** = `0x340` = `1101000000` (binary).

## Pipeline architecture

| Stage | Function | Decimal result |
|---|---|---:|
| @0 | Operands, reset and input valid | — |
| @1 | sum1 = A + B | 14 |
| @2 | sum2 = sum1 + C | 52 |
| @3 | Y = sum2 × D | 832 |

One arithmetic operation is assigned to each processing stage to reduce combinational depth per stage. TL-Verilog automatically stages earlier signals when they are referenced at later stages, including C, D and the valid/reset signals. The input reference @0 is not an additional arithmetic stage. The input-to-output latency is three cycles; steady-state throughput is one result per cycle. Equal stage delays are not guaranteed.

![Generated Makerchip pipeline diagram](images/pipeline_diagram.png)

## Signal widths

| Signal | Width (bits) | Maximum ID-derived value |
|---|---:|---:|
| A | 7 | 99 |
| B | 4 | 9 |
| C | 7 | 99 |
| D | 6 | 45 |
| sum1 | 8 | 108 |
| sum2 | 8 | 207 |
| Y | 14 | 9315 |
| Valid/reset/error | 1 | 1 |

The maximum result for the specified ID format is (99+9+99)×45 = 9315, which fits in 14 unsigned bits. These widths cover ID-derived operands, not every arbitrary combination of values representable by the input buses.

## TL-Verilog implementation

[Complete TL-Verilog source](src/pipelined_arithmetic.tlv)

At @0, `valid_in = !reset`. At each subsequent stage, the preceding valid bit is combined with the transaction-aligned reset. Reset is defined at @0 and automatically staged; this is not an immediate global pipeline flush. The arithmetic datapath is not gated by valid.

The stage-3 checker asserts error only when valid_out is high and Y differs from 832. Makerchip failure is driven by error, and success requires the cycle counter to reach at least 20 with a correct valid result.

## Simulation and waveform analysis

![Makerchip waveform](images/pipeline_waveform.png)

The waveform displays hexadecimal values. The observed arithmetic transitions are `0xE` (14), `0x34` (52) and `0x340` (832) in successive stages during startup. After reset release, valid_in, valid_s1, valid_s2 and valid_out become high one cycle apart and remain high in steady state. Error remains low in the displayed waveform.

| Cycle relative to reset release | valid_in | valid_s1 | valid_s2 | valid_out | Meaning |
|---:|---:|---:|---:|---:|---|
| -1 | 0 | 0 | 0 | 0 | Reset |
| 0 | 1 | 0 | 0 | 0 | Input accepted |
| 1 | 1 | 1 | 0 | 0 | First valid addition |
| 2 | 1 | 1 | 1 | 0 | Second valid addition |
| 3 | 1 | 1 | 1 | 1 | First post-reset valid output |
| 4 onward | 1 | 1 | 1 | 1 | One valid result per cycle |

The actual waveform also shows an initial pre-reset transient. Since the operands are constant and arithmetic is not gated, Y already equals 832 before the first post-reset valid output. Only valid_out determines whether the result is meaningful. The constant operands do not independently test ordering of distinct data transactions.

## Simulation log

![Successful simulation log](images/simulation_log.png)

The observed Makerchip log reports `Simulation PASSED!!!`, TLV exit code 0, Verilator 5.054, 28 signal declarations and 15 flops/latches in SandPiper statistics. SandPiper reports generating 76% of the HDL code. These are compiler statistics, not synthesized physical cell counts.

## Reproduction

Open [Makerchip](https://makerchip.com/ide/), paste the complete TL-Verilog source into the editor, compile and simulate, then inspect the waveform, diagram and log.

## Conclusion

The simulated output matches the manually calculated result of 832. The waveform confirms three-cycle post-reset valid propagation and continuous output validity after pipeline filling. This is functional RTL verification for the assigned constant operands; synthesis and physical implementation are outside the scope of this assignment.


