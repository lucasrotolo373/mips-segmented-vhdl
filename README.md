# Pipelined 32-bit MIPS Processor in VHDL

> 5-stage pipelined MIPS processor implementation in VHDL with hazard handling and branch support.

## Overview

This project implements a fully pipelined 32-bit MIPS processor in VHDL with 5-stage segmentation. The design follows the classic Patterson & Hennessy architecture with pipeline registers between each stage, a dedicated control unit, and a separate ALU control decoder.

The processor was designed and simulated as part of the Computer Architecture course at UNICEN.

## Pipeline Stages

| Stage | Description |
|-------|-------------|
| IF | Instruction Fetch — PC register, +4 adder, instruction memory interface |
| ID | Instruction Decode — control unit, register file read, sign extension |
| EX | Execute — ALU, ALU control, branch address calculation |
| MEM | Memory Access — data memory interface, branch resolution |
| WB | Write Back — register file write, MEM/ALU result mux |

## Design Decisions

**Double-edge clocking on register file:** The register file writes on the falling edge of the clock while pipeline registers advance on the rising edge. This resolves the WB→ID data hazard in a single cycle without additional forwarding logic — the write completes in the first half of the cycle and the read sees the updated value in the same cycle.

**Branch resolution in MEM stage:** Branch decisions are resolved at the end of the MEM stage using the zero flag from the ALU and the branch control signals. Both BEQ and BNE are supported via separate `Branch` and `Branch_NQ` control signals.

**ALU control decoding:** A two-level control scheme is used. The main control unit generates a 2-bit `AluOp` signal. The ALU control process decodes `AluOp` together with the function field (`funct`) of R-type instructions to generate the 3-bit ALU control signal.

## Supported Instructions

| Instruction | Type | Opcode |
|-------------|------|--------|
| ADD, SUB, AND, OR, SLT | R-type | 000000 |
| LW | I-type | 100011 |
| SW | I-type | 101011 |
| BEQ | I-type | 000100 |
| BNE | I-type | 000101 |
| LUI | I-type | 001111 |

## ALU Operations

| Control | Operation |
|---------|-----------|
| 000 | AND |
| 001 | OR |
| 010 | ADD |
| 110 | SUB |
| 111 | SLT (set less than) |
| 100 | LUI (load upper immediate) |

## Repository Structure

    mips-segmented-vhdl/
    ├── src/
    │   ├── design.vhd           # Top-level processor (pipeline registers + control unit)
    │   ├── ALU.vhd              # Arithmetic Logic Unit
    │   ├── Banco_Registros.vhd  # 32x32-bit register file
    │   └── memory.vhd           # Byte-addressable memory with ELF file loader
    └── sim/
        └── (simulation files)

## Memory

The memory component is byte-addressable and big-endian. On startup it loads a hex instruction file (configurable via `C_ELF_FILENAME` generic) into a 1024-byte array. Both instruction and data memory use the same component instantiated twice in the testbench.

## Author

Lucas Rotolo — Computer Architecture, UNICEN (2024)
