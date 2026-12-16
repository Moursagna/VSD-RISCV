# VSD-RISCV | RISC-V Architecture and VLSI Design

## Overview

This repository documents my learning and hands-on experiments as part of the **VLSI Analog and Mixed-Signal IP Design** core training conducted through **VLSI System Design (VSD)** under the **Anurag Institute Chip Design Program**.

The initial phase of the training focuses on RISC-V architecture, Instruction Set Architecture (ISA), GNU toolchain, assembly programming, Application Binary Interface (ABI), and processor-level functional simulation.

The objective is to develop a strong understanding of the hardware–software interface and establish a foundation for processor design, RTL implementation, functional verification, and ASIC design.

---

## Training Objectives

- Understand RISC-V architecture and its instruction set.
- Explore the relationship between application software, system software, and hardware.
- Compile C programs using native and RISC-V cross-compilers.
- Analyze RISC-V machine instructions through disassembly.
- Perform instruction-level simulation and debugging using Spike.
- Understand signed and unsigned integer representation.
- Study RISC-V register organization and ABI calling conventions.
- Integrate C programs with assembly language routines.
- Understand the fundamentals of processor functional verification.
- Establish a foundation for hardware implementation and VLSI design.

---

## Day-wise Training Progress

| Day | Module | Documentation |
|---|---|---|
| Day 01 | Introduction to RISC-V ISA and GNU Toolchain | [Day 01](./Day-01/README.md) |
| Day 02 | Introduction to ABI and Basic Verification Flow | [Day 02](./Day-02/README.md) |

### Day 01 – Introduction to RISC-V ISA and GNU Toolchain

The first module introduces RISC-V architecture, software-to-hardware abstraction, and practical usage of the RISC-V GNU toolchain.

**Topics covered:**

- Introduction to RISC-V Instruction Set Architecture
- Relationship between ISA, RTL implementation, and physical layout
- Software-to-hardware execution flow
- C programming and native compilation
- RISC-V GCC cross-compilation
- RV64I base integer instruction set
- Spike ISA simulation
- RISC-V executable disassembly using `objdump`
- LUI instruction encoding and immediate representation
- Instruction-level debugging and register analysis
- Signed and unsigned 64-bit integer representation
- Practical verification of integer limits

**Practical outcomes:**

- Successfully executed a C program to calculate the sum of natural numbers.
- Cross-compiled a C program targeting RV64I.
- Executed a RISC-V binary using Spike and the Proxy Kernel.
- Analyzed generated machine instructions and register contents.
- Verified signed and unsigned 64-bit integer limits.

[View detailed Day 01 documentation](./Day-01/README.md)

### Day 02 – Introduction to ABI and Basic Verification Flow

The second module focuses on the Application Binary Interface, register conventions, instruction formats, memory operations, and interoperability between C and RISC-V assembly language.

**Topics covered:**

- Application Programming Interface (API)
- Application Binary Interface (ABI)
- Relationship between API, ABI, ISA, and RTL
- RV64 register organization
- Memory addressing and doubleword operations
- Load, add, and store instructions
- R-type, I-type, and S-type instruction formats
- RISC-V ABI register mapping
- Caller-saved and callee-saved registers
- Function argument passing and return values
- Integration of C and assembly language
- Compilation and linking of C and assembly source files
- Introduction to basic functional verification flow

**Practical outcomes:**

- Studied RISC-V register usage and calling conventions.
- Analyzed memory addressing and instruction encoding.
- Compiled and linked C and RISC-V assembly source files.
- Successfully simulated the integrated program using Spike.
- Verified the summation of natural numbers from 1 to 9, obtaining 45.

[View detailed Day 02 documentation](./Day-02/README.md)

---

## Tools and Technologies

| Tool / Technology | Purpose |
|---|---|
| RISC-V ISA | Open-standard instruction set architecture |
| RV64I | 64-bit base integer instruction set |
| C | High-level programming and algorithm implementation |
| RISC-V Assembly | Low-level instruction programming |
| GCC | Native C compilation |
| RISC-V GNU Toolchain | Cross-compilation and linking |
| RISC-V Objdump | Executable disassembly and instruction analysis |
| Spike | RISC-V instruction set simulation and debugging |
| Proxy Kernel (PK) | Runtime support for RISC-V application execution |
| Linux | Command-line development environment |
| GitHub Codespaces | Cloud-based development environment |
| GitHub | Version control and technical documentation |

---

## Practical Results

| Experiment | Observed Result |
|---|---|
| Native C summation from 1 to 12 | 78 |
| RISC-V summation from 1 to 15 | 120 |
| Maximum unsigned 64-bit integer | 18446744073709551615 |
| Maximum signed 64-bit integer | 9223372036854775807 |
| Minimum signed 64-bit integer | -9223372036854775808 |
| Integrated C and assembly summation from 1 to 9 | 45 |

---

## Hardware–Software Abstraction

The training explores the relationship between software execution and hardware implementation through different abstraction levels:

```text
Application Program (C)
          |
          v
Compiler / Assembler / Linker
          |
          v
RISC-V Executable
          |
          v
Instruction Set Architecture (ISA)
          |
          v
Processor Microarchitecture
          |
          v
RTL Implementation
          |
          v
Logic Synthesis
          |
          v
Physical Design
          |
          v
Silicon Implementation
```

The ISA defines the architectural behavior visible to software, while the microarchitecture and RTL describe how that behavior is implemented in hardware.

The practical experiments documented so far focus primarily on software compilation, instruction execution, architectural behavior, and functional simulation. The subsequent hardware implementation stages represent the broader VLSI design context.

---

## Repository Structure

```text
VSD-RISCV/
|
|-- README.md
|
|-- Day-01/
|   |-- README.md
|   |-- images/
|
|-- Day-02/
    |-- README.md
    |-- images/
```

Each day contains detailed technical documentation, theoretical explanations, practical experiments, simulation results, and supporting screenshots.

---

## Key Learning Outcomes

Through the training completed so far, I have developed an understanding of:

- The relationship between high-level programming and processor instructions.
- RISC-V instruction encoding and architectural register organization.
- Compilation, cross-compilation, assembly, and linking.
- Instruction-level execution and register debugging.
- Integer representation and architectural data widths.
- Memory addressing and load/store architecture.
- ABI conventions and interoperability between C and assembly.
- The relationship between processor architecture, RTL, and physical implementation.

---

## Training Status

**Status: In Progress**

This repository will be continuously updated with additional concepts, practical experiments, source files, simulation results, and technical documentation as the training progresses.

---

## Acknowledgements

I would like to acknowledge:

- **VLSI System Design (VSD)** for the training content and practical learning environment.
- **Anurag University** for providing the opportunity to participate in the chip design training program.
- The open-source RISC-V community for its architecture specifications, development tools, and simulation ecosystem.

The lecture illustrations referenced in the day-wise documentation belong to their respective creators.

---

## Author

**Moursagna Rao**

Electronics and Communication Engineering

Anurag University

GitHub: [Moursagna](https://github.com/Moursagna)
