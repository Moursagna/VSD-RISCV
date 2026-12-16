# Day 1 – Introduction to RISC-V ISA and GNU Compiler Toolchain

## Overview

Day 1 focused on RISC-V fundamentals, software-to-hardware abstraction, the GNU compiler toolchain, functional simulation and 64-bit integer representation. Practical experiments were performed in a preconfigured GitHub Codespaces Linux environment.

## 1. Introduction to RISC-V

### 1.1 Instruction Set Architecture (ISA)

RISC-V is an open-standard, modular instruction set architecture based on RISC principles. The ISA defines programmer-visible instructions, registers and architectural behavior. It is a contract between software and hardware, rather than a specification of a particular processor microarchitecture. RV64I is the 64-bit base integer instruction set and uses a load-store architecture.

### 1.2 From ISA to RTL and physical layout

Processor implementation progresses through ISA specification, microarchitecture, RTL design, logic synthesis, standard-cell mapping and physical design. RTL describes register-level behavior; the synthesized netlist describes interconnected logic cells; physical layout describes their placement and routing.

![ISA, RTL and physical layout](images/isa_to_rtl_to_layout.png)

*Figure 1: Lecture illustration connecting assembly instructions, PicoRV32 RTL and qflow layout.*

PicoRV32 is a 32-bit core, whereas the displayed disassembly is RV64. This illustration demonstrates abstraction levels, not execution of that RV64 binary on PicoRV32. RTL implementation and layout were introduced conceptually, not performed in this lab.

### 1.3 Software-to-hardware execution flow

![Software-to-hardware execution flow](images/software_to_hardware_flow.png)

*Figure 2: Application software, system software and hardware interaction.*

A conventional C toolchain follows this sequence:

```text
C source → Preprocessor → Compiler → Assembly
→ Assembler → Object file → Linker → Executable
```

The compiler translates source into assembly, the assembler encodes machine instructions, and the linker resolves symbols and combines objects and libraries. System software provides services such as memory management and I/O.

## 2. Lab work for RISC-V software toolchain

### 2.1 Native C program: sum of natural numbers

The first experiment accepts an integer N and accumulates the sum from 1 to N.

```c
#include <stdio.h>

int main()
{
    int i, sum = 0, n;
    printf("Enter n value : ");
    scanf("%d", &n);
    for (i = 1; i <= n; i++)
        sum = sum + i;
    printf("Sum from 1 to %d is %d \n", n, sum);
    return 0;
}
```

```bash
gcc sum1ton.c -o sum1ton_result
./sum1ton_result
```

The native compilation command is reconstructed from the partially obscured screenshot. The execution output is directly visible.

```text
Enter n value : 12
Sum from 1 to 12 is 78
```

![Native C summation execution](images/c_sum_execution.png)

*Figure 3: Native execution with N = 12.*

The expected sum is N(N+1)/2 = 12 × 13 / 2 = 78, matching the observed output.

### 2.2 RISC-V GCC cross-compilation

A separate fixed-input experiment used N = 15. The cross-compiler generates instructions for the RISC-V target instead of the native host architecture.

```bash
riscv64-unknown-elf-gcc -Ofast -mabi=lp64 -march=rv64i -o sum1ton.o sum1ton.c
```

| Option | Purpose |
|---|---|
| `riscv64-unknown-elf-gcc` | RISC-V ELF cross-compiler |
| `-Ofast` | Aggressive compiler optimization |
| `-mabi=lp64` | LP64 integer calling convention and data model |
| `-march=rv64i` | RV64 base integer ISA target |
| `-o sum1ton.o` | Output filename |

LP64 uses 32-bit `int`, 64-bit `long` and 64-bit pointers. Despite its `.o` suffix, the output is a linked executable because the command does not use `-c`.

### 2.3 Spike functional simulation

Spike models RISC-V architectural instruction behavior. The proxy kernel (`pk`) supplies runtime support for the application.

```bash
spike pk sum1ton.o
```

```text
bbl loader
Sum from 1 to 15 is 120
```

![RV64I compilation and Spike simulation](images/rv64i_compilation_and_spike.png)

*Figure 4: Successful RISC-V compilation and simulation.*

The expected sum is 15 × 16 / 2 = 120, matching the observed output.

### 2.4 Disassembly using GNU Objdump

```bash
riscv64-unknown-elf-objdump -d sum1ton.o | less
```

`-d` disassembles executable sections; `less` provides paginated viewing. The displayed format `elf64-littleriscv` identifies a 64-bit little-endian RISC-V ELF binary.

![RISC-V disassembly](images/sum1ton_riscv_disassembly.png)

*Figure 5: Machine-code encodings and disassembly of main.*

```asm
100b0: 00021537  lui  a0,0x21
100b4: ff010113  addi sp,sp,-16
100b8: 07800613  li   a2,120
100bc: 00f00593  li   a1,15
100c0: 18050513  addi a0,a0,384
100c4: 00113423  sd   ra,8(sp)
100c8: 340000ef  jal  ra,10408 <printf>
100cc: 00813083  ld   ra,8(sp)
100d0: 00000513  li   a0,0
100d4: 01010113  addi sp,sp,16
100d8: 00008067  ret
```

| Instruction | Operation |
|---|---|
| `lui` | Load upper immediate |
| `addi` | Add immediate |
| `li` | Load immediate (pseudo-instruction) |
| `sd` | Store doubleword |
| `ld` | Load doubleword |
| `jal` | Jump and link |
| `ret` | Return (pseudo-instruction) |

The displayed main function directly loads 15 and 120 rather than executing a summation loop. This is consistent with compile-time constant folding of a fixed-input calculation. The exact fixed-input source is not visible in the supplied screenshots.

### 2.5 LUI instruction encoding

`lui rd, immediate` is a U-type instruction. It places the 20-bit immediate in bits 31–12 of a 32-bit result, sets the low 12 bits to zero and sign-extends the result to XLEN in RV64.

![LUI instruction encoding](images/lui_instruction_encoding.png)

*Figure 6: U-type immediate encoding and sign extension.*

| Bits | Field |
|---|---|
| 31–12 | Immediate |
| 11–7 | Destination register |
| 6–0 | Opcode (`0110111`) |

In the practical disassembly:

```asm
lui  a0,0x21
addi a0,a0,384
```

The first instruction produces `0x21000`; the second adds `0x180`, yielding `0x21180`, the format-string address passed to `printf`.

### 2.6 Spike interactive debugging

```bash
spike -d pk sum1ton.o
```

At the Spike prompt, the following commands were used to reach `main` on hart 0 and inspect registers:

```text
until pc 0 100b0
reg 0 a0
reg 0 a1
reg 0 a2
reg 0 sp
```

Pressing Enter steps through individual instructions.

![Spike instruction stepping and register inspection](images/spike_instruction_and_register_debug.png)

*Figure 7: Register values before and after the first five instructions of main.*

| Register | Before | After |
|---|---|---|
| `a0` | `0x1` | `0x21180` |
| `a1` | `0x7f7e9b58` | `0xf` |
| `a2` | `0x0` | `0x78` |
| `sp` | `0x7f7e9b50` | `0x7f7e9b40` |

The argument registers contain the format-string address, 15 and 120 respectively. The stack pointer decreases by 16 bytes to allocate a stack frame. Spike verifies architectural behavior, not RTL pipeline timing or physical hardware timing.

## 3. Integer number representation

### 3.1 Data sizes

| Data unit | Bits | Bytes |
|---|---:|---:|
| Byte | 8 | 1 |
| Halfword | 16 | 2 |
| Word | 32 | 4 |
| Doubleword | 64 | 8 |

RV64 has XLEN = 64, meaning its integer registers are 64 bits wide.

### 3.2 Unsigned 64-bit integers

An unsigned N-bit integer represents values from 0 to 2^N − 1.

![Unsigned 64-bit representation](images/unsigned_64bit_representation.png)

*Figure 8: Lecture illustration of doublewords and unsigned representation.*

The correct maximum unsigned 64-bit value is **18,446,744,073,709,551,615**, or `0xFFFFFFFFFFFFFFFF` (64 binary ones). The decimal example in the lecture illustration is not the maximum; use the corrected value here.

### 3.3 Signed 64-bit integers

Two's complement represents signed N-bit integers in the range −2^(N−1) to 2^(N−1) − 1.

| Value | Decimal | Hexadecimal |
|---|---:|---|
| Maximum signed | 9223372036854775807 | `0x7FFFFFFFFFFFFFFF` |
| Minimum signed | -9223372036854775808 | `0x8000000000000000` |
| Negative one | -1 | `0xFFFFFFFFFFFFFFFF` |

Two's complement allows the same binary adder to perform signed and unsigned addition, with different interpretations and overflow conditions.

### 3.4 Practical verification of integer limits

```bash
riscv64-unknown-elf-gcc -Ofast -mabi=lp64 -march=rv64i -o unsignedHighest.o unsignedHighest.c
spike pk unsignedHighest.o

riscv64-unknown-elf-gcc -Ofast -mabi=lp64 -march=rv64i -o signedHighest.o signedHighest.c
spike pk signedHighest.o
```

![64-bit integer limits verification](images/64bit_integer_limits_verification.png)

*Figure 9: Signed and unsigned limits reported by Spike execution.*

| Data type | Limit | Observed result |
|---|---|---:|
| Unsigned long long int | Maximum | 18446744073709551615 |
| Signed long long int | Maximum | 9223372036854775807 |
| Signed long long int | Minimum | -9223372036854775808 |

All three reported values match the theoretical limits. The source files are not visible, so their exact implementation is not reproduced.

## Tools used

| Tool | Purpose |
|---|---|
| GitHub Codespaces | Linux development environment |
| GCC | Native C compilation |
| RISC-V GNU GCC | Cross-compilation |
| GNU Objdump | Binary disassembly |
| Spike | ISA simulation and debugging |
| Proxy kernel (pk) | Application runtime support |
| Vim | Source editing |

## Learning outcomes

- Understood ISA, microarchitecture, RTL and physical implementation abstraction levels.
- Practiced native and RISC-V cross-compilation, linking and functional simulation.
- Examined machine-code encodings, compiler optimization and U-type instructions.
- Inspected program counter progression, argument registers and stack pointer changes.
- Verified signed and unsigned 64-bit integer limits.

## Conclusion

Day 1 established the connection between high-level programs, machine instructions and processor architectural state. These fundamentals provide the basis for Day 2 studies of ABI, assembly function calls and processor verification.

## Acknowledgement

Theoretical illustrations are from VLSI System Design (VSD) training material. Practical screenshots document the Codespaces experiments. Lecture illustrations should be redistributed only with appropriate permission.

[Back to main repository](../README.md)
