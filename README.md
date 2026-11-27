# Single-Cycle RISC-V Processor (RV32I subset) in Verilog

A 32-bit single-cycle RISC-V processor written from scratch in Verilog. Every module was verified on its own with a self-checking testbench, and the complete core runs hand-assembled RISC-V machine code programs in simulation.

![Waveform of the CPU running the test program](docs/waveform.png.jpg)

## Supported instructions

| Type | Instructions |
|---|---|
| R-type (register–register) | `add`, `sub`, `and`, `or`, `slt` |
| I-type (immediate) | `addi` |
| Load / store | `lw`, `sw` |
| Branch | `beq` |
| Jump | `jal` |

## Architecture

The design follows the classic single-cycle datapath (Harris & Harris, *Digital Design and Computer Architecture: RISC-V Edition*). Each instruction completes in one clock cycle.

| Module | File | Description |
|---|---|---|
| Top level | `rtl/riscv_top.v` | Datapath: PC register, PC+4 and branch-target adders, SrcB / Result / PCNext muxes, branch logic |
| ALU | `rtl/alu.v` | ADD, SUB, AND, OR, SLT (signed) with a zero flag for branches |
| Register file | `rtl/regfile.v` | 32 × 32-bit registers, 2 asynchronous read ports, 1 synchronous write port, `x0` hard-wired to 0 |
| Immediate generator | `rtl/immgen.v` | Extracts and sign-extends I, S, B and J-type immediates |
| Control unit | `rtl/control.v` | Main decoder (opcode → control signals) and ALU decoder (funct3/funct7 → ALU operation) |
| Instruction memory | `rtl/imem.v` | 256-word ROM loaded from a hex file with `$readmemh` |
| Data memory | `rtl/dmem.v` | 256-word RAM, asynchronous read, synchronous write |

Key design points:
- Separate instruction and data memories, so an instruction fetch and a data access can happen in the same cycle.
- Register fields (`rs1`, `rs2`, `rd`) are sliced from fixed bit positions for every format; control signals decide which results are used.
- Next-PC selection: `PCSrc = (Branch AND Zero) OR Jump`.

## Repository structure

```
rtl/        Verilog source for the processor
tb/         Self-checking testbenches (one per module + full CPU)
programs/   Test programs in hex machine code
docs/       Waveform screenshots
```

## Running the simulation

Requires [Icarus Verilog](https://github.com/steveicarus/iverilog) and [GTKWave](https://gtkwave.sourceforge.net/) (both included in [OSS CAD Suite](https://github.com/YosysHQ/oss-cad-suite-build)).

Full CPU:
```
iverilog -o cpu_sim rtl/riscv_top.v rtl/alu.v rtl/regfile.v rtl/immgen.v rtl/control.v rtl/imem.v rtl/dmem.v tb/tb_cpu.v
vvp cpu_sim
gtkwave dump.vcd
```

Individual modules, for example the ALU:
```
iverilog -o alu_sim rtl/alu.v tb/tb_alu.v
vvp alu_sim
```

## Verification

**Unit tests:** each module has its own self-checking testbench that compares outputs against expected values and prints `pass` / `FAIL`:
- ALU: every operation, including signed comparison and the zero flag
- Register file: read/write, `x0` stays zero, no write when write-enable is low
- Immediate generator: positive and negative immediates for all four formats
- Control unit: control signals for all 10 instructions
- Memories: instruction fetch at word-aligned addresses, data store/load, address isolation

**System test:** `programs/prog.hex` runs every supported instruction, including a taken branch, a not-taken branch and a jump. "Trap" instructions are placed where execution should be skipped, so a broken branch or jump is detected. The testbench then checks the final register values, data memory and the halt PC.

| Instruction | Expected result |
|---|---|
| `addi x1, x0, 5` / `addi x2, x0, 12` | x1 = 5, x2 = 12 |
| `sub x3, x2, x1` | x3 = 7 |
| `and x4, x1, x2` / `or x5, x1, x2` | x4 = 4, x5 = 13 |
| `slt x6, x1, x2` | x6 = 1 |
| `sw x3, 8(x0)` then `lw x7, 8(x0)` | mem[8] = 7, x7 = 7 |
| `beq x3, x7, 8` (taken) | skips `addi x8, x0, 99` → x8 = 0 |
| `jal x9, 8` | x9 = 44 (return address), skips `addi x10, x0, 99` → x10 = 0 |
| `beq x1, x2, 8` (not taken) | falls through to `addi x11, x0, 1` → x11 = 1 |
| `beq x0, x0, 0` | halt loop, PC stays at 56 |

All checks pass.

## Future work

- Remaining RV32I instructions (`xor`, shifts, `sltu`, other branches, `lui`, `auipc`, `jalr`, byte/halfword loads and stores)
- Running the official `riscv-tests` suite
- 5-stage pipelined version with forwarding and hazard detection

## Reference

S. Harris and D. Harris, *Digital Design and Computer Architecture: RISC-V Edition*, Morgan Kaufmann.
