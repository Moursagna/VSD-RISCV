# Day 2 – Introduction to ABI and Basic Verification Flow

## Overview

Day 2 focused on the Application Binary Interface (ABI), RISC-V register organization, memory addressing, base integer instruction formats and integration of C programs with assembly routines. The practical experiment used the RISC-V GNU toolchain and Spike in GitHub Codespaces.

## Table of Contents

- [1. Application Binary Interface](#1-application-binary-interface)
- [2. Lab Work Using ABI Function Calls](#2-lab-work-using-abi-function-calls)
- [3. Basic Verification Flow](#3-basic-verification-flow)
- [Tools Used](#tools-used)
- [Learning Outcomes](#learning-outcomes)

---

## 1. Application Binary Interface

### 1.1 Introduction to API, ABI and ISA

An Application Binary Interface (ABI) defines conventions that allow separately compiled binary components to interoperate. These include register usage, function argument passing, return values, stack alignment and data representation.

![API, ABI, ISA and RTL interfaces](images/api_abi_isa_rtl_interfaces.png)

*Figure 1 – Software and hardware abstraction boundaries (VSD lecture illustration).*

| Abstraction | Purpose |
|---|---|
| API | Source-level interface to functions and libraries |
| ABI | Binary-level conventions for interoperability |
| ISA | Programmer-visible instructions and architectural state |
| RTL | Hardware implementation of register transfers and digital logic |

An operating system may also define a system-call ABI for requesting kernel services. The function calling convention is distinct from the system-call convention. The ISA specifies what instructions do, while the ABI specifies how software uses architectural resources consistently.

### 1.2 Memory Allocation and Register Organization

RV64I provides 32 integer registers (`x0`–`x31`), each 64 bits wide (XLEN = 64). Register `x0` always reads as zero. Memory is byte-addressable, and load/store instructions transfer data between memory and registers.

| Data unit | Bits | Bytes |
|---|---:|---:|
| Byte | 8 | 1 |
| Halfword | 16 | 2 |
| Word | 32 | 4 |
| Doubleword | 64 | 8 |

![Memory addressing and load doubleword](images/memory_addressing_and_ld.png)

*Figure 2 – Base-plus-offset addressing and doubleword loading.*

The lecture example uses:

```assembly
ld x8, 16(x23)
```

- `x8` is the destination register (`rd`).
- `x23` is the base address register (`rs1`).
- `16` is the signed immediate offset in bytes.
- `ld` loads eight bytes from memory into the destination register.

If `x23 = 0`, the effective address is 16, and bytes at addresses 16 through 23 form the loaded doubleword. In the illustrated little-endian arrangement, the lowest-addressed byte occupies the least significant eight bits of the register.

For an array of 64-bit elements, element `i` is located at `base + 8*i`. The example therefore accesses the third element of a zero-indexed array. The address zero is illustrative; an actual application must use a valid mapped address.

### 1.3 Load, Add and Store Instructions

RISC-V follows a load-store architecture: arithmetic instructions operate on registers, while explicit load and store instructions access memory.

```assembly
ld  x8, 16(x23)
add x8, x24, x8
sd  x8, 8(x23)
```

The sequence loads a doubleword, adds the value in `x24`, and stores the result at the base address plus eight bytes.

![Load, add and store instruction formats](images/load_add_store_instruction_formats.png)

*Figure 3 – I-type, R-type and S-type instruction encoding.*

| Instruction | Format | Operation |
|---|---|---|
| `ld` | I-type | Load a 64-bit value from memory |
| `add` | R-type | Add two register values modulo 2^64 |
| `sd` | S-type | Store a 64-bit register value to memory |

#### Instruction Encoding

The base RV64I instructions shown above are 32 bits wide, even though the integer registers are 64 bits wide.

| Format | Bits 31–25 | Bits 24–20 | Bits 19–15 | Bits 14–12 | Bits 11–7 | Bits 6–0 |
|---|---|---|---|---|---|---|
| R-type | funct7 | rs2 | rs1 | funct3 | rd | opcode |
| I-type | imm[11:5] | imm[4:0] | rs1 | funct3 | rd | opcode |
| S-type | imm[11:5] | rs2 | rs1 | funct3 | imm[4:0] | opcode |

For the I-type load, the immediate is a contiguous 12-bit field. For the S-type store, the immediate is split into two fields because a store requires two source registers and no destination register.

| Instruction | Opcode | funct3 | funct7 (where applicable) |
|---|---|---|---|
| `ld` | `0000011` | `011` | — |
| `add` | `0110011` | `000` | `0000000` |
| `sd` | `0100011` | `011` | — |

These fields are decoded by the processor's instruction decoder to control register-file access, immediate generation, ALU operations and memory access.

### 1.4 RISC-V ABI Register Mapping

The ABI assigns conventional names and responsibilities to the architectural registers. These names are aliases, not additional hardware registers.

![RISC-V ABI register mapping](images/riscv_abi_register_mapping.png)

*Figure 4 – Lecture illustration of register conventions. The corrected mapping is provided below.*

| Registers | ABI names | Usage | Preserved across calls? |
|---|---|---|---|
| x0 | zero | Hardwired zero | Immutable |
| x1 | ra | Return address | No |
| x2 | sp | Stack pointer | Yes |
| x3 | gp | Global pointer | Fixed / unallocatable |
| x4 | tp | Thread pointer | Fixed / unallocatable |
| x5–x7 | t0–t2 | Temporaries | No |
| x8 | s0/fp | Saved register / optional frame pointer | Yes |
| x9 | s1 | Saved register | Yes |
| x10–x11 | a0–a1 | Arguments and return values | No |
| x12–x17 | a2–a7 | Arguments | No |
| x18–x27 | s2–s11 | Saved registers | Yes |
| x28–x31 | t3–t6 | Temporaries | No |

**Technical correction:** The lecture slide labels `t3–t6` as callee-saved. They are actually caller-saved registers.

Caller-saved registers may be overwritten by a called function; the caller must preserve any values it needs afterward. A callee must restore any callee-saved registers it modifies. Under the standard LP64 calling convention, the stack pointer must be 16-byte aligned on procedure entry and remain aligned during execution.

---

## 2. Lab Work Using ABI Function Calls

### 2.1 Summation Algorithm Using Assembly

The lab introduced rewriting the computational portion of a C program as a RISC-V assembly routine. C handles the application-level interface, while assembly implements the arithmetic algorithm.

The objective was to calculate the sum of natural numbers from 1 to 9:

$$
S = \sum_{i=1}^{9} i = \frac{9(9+1)}{2} = 45
$$

A loop-based implementation can initialize an accumulator to zero, add each integer to it, increment the counter and terminate after the final integer. This describes the algorithm conceptually; the exact assembly source is not visible in the available lab screenshot.

### 2.2 C and Assembly Function Integration

The standard integer calling convention passes up to eight integer arguments in `a0`–`a7`. A single integer result is normally returned in `a0`. The `ra` register holds the return address when a conventional function call is made.

```text
Main C program
      |
      | Arguments in a0, a1, ...
      v
Assembly function
      |
      | Result in a0
      v
Main C program
```

For interoperability, the C function declaration must agree with the assembly routine's symbol name and calling convention. An assembly routine must preserve the required callee-saved registers and restore its stack frame if it allocates one.

The lab used two source files:

| File | Purpose |
|---|---|
| `1to9_custom.c` | C application source |
| `load.S` | Assembly source linked with the C application |

The `.S` extension conventionally denotes assembly source that is passed through the C preprocessor before assembly.

### 2.3 Compilation, Linking and Spike Simulation

The following command was observed in the practical session:

```bash
riscv64-unknown-elf-gcc -Ofast -mabi=lp64 -march=rv64i -o 1to9_custom.o 1to9_custom.c load.S
```

| Option | Purpose |
|---|---|
| `riscv64-unknown-elf-gcc` | RISC-V GNU cross-compiler driver |
| `-Ofast` | Aggressive compiler optimization |
| `-mabi=lp64` | LP64 integer ABI |
| `-march=rv64i` | RV64I base integer ISA target |
| `-o 1to9_custom.o` | Output executable filename |

The compiler driver compiles the C source, assembles the assembly source and links the resulting objects with required runtime components. Despite the `.o` suffix, the output is a linked executable because `-c` was not specified.

#### Simulation Command

```bash
spike pk 1to9_custom.o
```

#### Observed Output

```text
bbl loader
Sum of number from 1 to 9 is 45
```

![C and assembly integration lab](images/c_assembly_sum_lab.png)

*Figure 5 – Cross-compilation, Spike execution and disassembly command in GitHub Codespaces.*

The observed output matches the expected mathematical result of 45, confirming correct functional behavior for this test case.

#### Executable Disassembly

```bash
riscv64-unknown-elf-objdump -d 1to9_custom.o | less
```

This command disassembles executable sections and displays them through the `less` pager. It can be used to inspect function calls, argument registers, arithmetic instructions, branches and return instructions.

The screenshot confirms that the disassembly command was invoked, but does not show the resulting instruction listing. Therefore, no specific assembly instructions or register traces are claimed as observed for this lab.

---

## 3. Basic Verification Flow

### 3.1 Functional Verification at the ISA Level

The completed Spike experiment provides an initial functional check of the compiled RISC-V application.

```text
C and assembly source
        |
        v
RISC-V compilation and linking
        |
        v
RISC-V ELF executable
        |
        v
Spike functional simulation
        |
        v
Compare observed and expected output
```

| Test | Expected output | Observed output | Result |
|---|---:|---:|---|
| Sum from 1 to 9 | 45 | 45 | Pass |

This is a single functional test, not exhaustive verification of the summation routine or processor.

### 3.2 Relationship to RTL Verification

Spike models architectural instruction behavior. RTL simulation instead evaluates the behavior of a specific hardware implementation, including its clocked state transitions and datapath/control logic.

A basic processor verification methodology can use an ISA simulator as a reference model, execute an equivalent program on an RTL processor, and compare architectural results such as register updates and memory writes. The RTL test environment must support the executable's ISA, memory map and runtime requirements.

| Verification level | Purpose |
|---|---|
| ISA simulation | Check architectural program behavior |
| RTL simulation | Check a specific hardware implementation |
| Gate-level simulation | Evaluate behavior of the synthesized netlist |
| Static timing analysis | Check timing constraints without functional stimulus |

**Progress status:** The C/assembly compilation and Spike simulation are evidenced by the available screenshot. A separate RTL processor verification lab is not evidenced by the supplied images and is not recorded as completed.

---

## Tools Used

| Tool | Purpose |
|---|---|
| GitHub Codespaces | Linux development environment |
| RISC-V GNU GCC | Cross-compilation, assembly and linking |
| RISC-V GNU Objdump | Executable disassembly |
| Spike | Functional ISA simulation |
| RISC-V Proxy Kernel (pk) | Application runtime support |
| GitHub | Version control and documentation |

## Learning Outcomes

- Understood the distinction between API, ABI, ISA and RTL.
- Studied the RV64 integer register file and byte-addressable memory.
- Understood base-plus-offset addressing and doubleword loads and stores.
- Examined I-type, R-type and S-type instruction encodings.
- Studied argument registers, return values and caller/callee preservation conventions.
- Compiled and linked C and assembly source files into a RISC-V executable.
- Verified the summation result using Spike.
- Understood the distinction between ISA-level functional simulation and RTL verification.

## Conclusion

Day 2 established the connection between software calling conventions, instruction encoding, register usage and processor hardware. The C and assembly integration experiment demonstrated successful execution of a mixed-language RISC-V application and verified its expected output. These concepts provide a foundation for further processor verification and RTL implementation studies.

## Acknowledgement

This documentation is based on the VSDIAT RISC-V chip design training. Theoretical illustrations are attributed to VLSI System Design (VSD). The practical screenshot records the GitHub Codespaces lab session.

---

[Back to Main Repository](../README.md) | [Day 1](../Day-01/README.md)
