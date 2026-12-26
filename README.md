<div align="center">

<img src="P1B.png" alt="Parameterized 8-bit ALU poster" width="800"/>

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0a0e17,60:0c4a6e,100:38bdf8&height=230&section=header&text=PARAMETERIZED%208-BIT%20ALU&fontSize=46&fontColor=ffffff&fontAlignY=38&desc=SystemVerilog%20RTL%20Design%20-%20Digital%20VLSI%20and%20ASIC&descSize=18&descColor=7dd3fc&descAlignY=60" alt="Parameterized 8-bit ALU banner" width="100%"/>

<b>A synthesis-ready, parameterized Arithmetic Logic Unit with 10 operations, verified by simulation and synthesized with Yosys.</b>

<br/>

![HDL](https://img.shields.io/badge/HDL-SystemVerilog-38bdf8?style=for-the-badge&labelColor=0a0e17)
![Simulator](https://img.shields.io/badge/Simulator-Verilator-7dd3fc?style=for-the-badge&labelColor=0a0e17)
![Waveform](https://img.shields.io/badge/Waveform-GTKWave-0ea5e9?style=for-the-badge&labelColor=0a0e17)
![Synthesis](https://img.shields.io/badge/Synthesis-Yosys-818cf8?style=for-the-badge&labelColor=0a0e17)

![Width](https://img.shields.io/badge/Data%20Width-8--bit%20(Parameterized)-38bdf8?style=flat-square&labelColor=0a0e17)
![Operations](https://img.shields.io/badge/Operations-10-22d3ee?style=flat-square&labelColor=0a0e17)
![Design](https://img.shields.io/badge/Design-Combinational-a78bfa?style=flat-square&labelColor=0a0e17)
![License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square&labelColor=0a0e17)

<br/>

[Overview](#overview) |
[At a Glance](#project-at-a-glance) |
[Background](#background-what-is-an-alu) |
[Operations](#supported-operations) |
[Architecture](#architecture) |
[Functional Description](#functional-description) |
[Interface](#interface) |
[Parameterization](#parameterization) |
[How It Works](#how-it-works) |
[Getting Started](#getting-started) |
[Verification](#verification) |
[Synthesis](#synthesis) |
[Applications](#applications) |
[FAQ](#faq) |
[License](#license)

</div>

---

## Overview

This project implements a **parameterized 8-bit Arithmetic Logic Unit (ALU)** in **SystemVerilog**.

The ALU takes two operands `a` and `b` and a 4-bit operation code `op`. It decodes the opcode, routes the operands through the matching functional unit (arithmetic, logic, shift or comparison) and returns the output on `result[WIDTH-1:0]`. The datapath width is controlled by a single parameter, `WIDTH` (default `8`), so the same RTL scales to other bit widths without edits.

The design is purely **combinational**, written in a **synthesis-friendly** style, simulated with **Verilator**, inspected in **GTKWave** and synthesized with **Yosys**.

<table>
<tr>
<td width="50%" valign="top">

#### Objectives
- Design a clean, reusable ALU core in SystemVerilog
- Make the datapath width configurable
- Support arithmetic, logic, shift and comparison operations
- Verify every operation with directed test vectors
- Inspect behavior through waveform analysis
- Produce a synthesized gate-level netlist and report

</td>
<td width="50%" valign="top">

#### Key Features
- Combinational SystemVerilog RTL
- Parameterized datapath width
- 10 operations across 4 functional units
- Operation-controlled result selection
- Simulation-based functional verification
- Waveform-based debug and analysis
- Synthesis-ready RTL structure
- Fully open-source toolchain

</td>
</tr>
</table>

---

## Project at a Glance

| Attribute | Detail |
|:--|:--|
| **Design type** | Parameterized 8-bit ALU |
| **Description language** | SystemVerilog (RTL) |
| **Logic style** | Combinational |
| **Data width** | 8-bit, configurable through `WIDTH` |
| **Inputs** | `a[WIDTH-1:0]`, `b[WIDTH-1:0]`, `op[3:0]` |
| **Main output** | `result[WIDTH-1:0]` |
| **Status flags** | `zero`, `carry`, `overflow` |
| **Operations** | 10 (2 arithmetic, 3 logic, 2 shift, 3 comparison) |
| **Functional units** | 4 (arithmetic, logic, shift, comparison) |
| **Simulation** | Verilator |
| **Waveform analysis** | GTKWave |
| **Synthesis** | Yosys |
| **License** | MIT |

---

## Background: What is an ALU?

An **Arithmetic Logic Unit (ALU)** is the combinational digital circuit at the heart of a processor datapath. It performs integer arithmetic, bitwise logic, shifts and comparisons on binary operands. A control input selects which operation is performed, and the result is passed on to registers, memory or other datapath blocks.

Every CPU, microcontroller and digital signal processing datapath contains one or more ALUs, which makes the ALU a fundamental building block in digital VLSI and ASIC design. Designing one covers the core skills of RTL design: parameterization, decoding, datapath structure, verification and synthesis.

---

## Supported Operations

| Unit | Operation | Expression | Description |
|:--|:--|:--|:--|
| **Arithmetic** | `ADD` | `a + b` | Binary addition |
| **Arithmetic** | `SUB` | `a - b` | Binary subtraction |
| **Logic** | `AND` | `a & b` | Bitwise AND |
| **Logic** | `OR` | `a \| b` | Bitwise OR |
| **Logic** | `XOR` | `a ^ b` | Bitwise exclusive OR |
| **Shift** | `SHL` | `a << n` | Logical left shift |
| **Shift** | `SHR` | `a >> n` | Logical right shift |
| **Comparison** | `EQUAL` | `a == b` | True when the operands are equal |
| **Comparison** | `GREATER` | `a > b` | True when `a` is greater than `b` |
| **Comparison** | `LESS` | `a < b` | True when `a` is less than `b` |

---

## Architecture

The ALU is organized as an input interface, an operation decoder, four parallel functional units and a result-selection stage. `a` and `b` feed every functional unit at the same time, and `op` decides which unit's result reaches the output.

#### Block diagram

```text
            +---------------------+
 a[7:0] --->|  ARITHMETIC UNIT    |---+
            |  ADD, SUB           |   |
            +---------------------+   |
            +---------------------+   |      +--------------------+
 b[7:0] --->|  LOGIC UNIT         |---+----->|  RESULT SELECTION  |----> result[WIDTH-1:0]
            |  AND, OR, XOR       |   |      |  case (op)         |
            +---------------------+   |      +--------------------+
            +---------------------+   |                ^
 (a and b   |  SHIFT UNIT         |---+                |
  feed all  |  SHL, SHR     |   |        +-----------------+
  units)    +---------------------+   |        |   OPERATION     |
            +---------------------+   |        |   DECODER       |
            |  COMPARISON UNIT    |---+        +-----------------+
            |  EQUAL, GT, LT      |                     ^
            +---------------------+                     |
                                                    op[3:0]
```

#### Data flow

```mermaid
flowchart TB
    IN["INPUT INTERFACE<br/>a[7:0], b[7:0], op[3:0]"]
    DEC["OPERATION DECODER<br/>decode OP"]
    AU["ARITHMETIC UNIT<br/>ADD, SUB"]
    LU["LOGIC UNIT<br/>AND, OR, XOR"]
    SU["SHIFT UNIT<br/>SHL, SHR"]
    CU["COMPARISON UNIT<br/>EQUAL, GREATER, LESS"]
    SEL["RESULT SELECTION<br/>case (op)"]
    OUT["result[WIDTH-1:0]"]

    IN --> DEC
    IN --> AU
    IN --> LU
    IN --> SU
    IN --> CU
    DEC --> SEL
    AU --> SEL
    LU --> SEL
    SU --> SEL
    CU --> SEL
    SEL --> OUT

    classDef io fill:#0c4a6e,stroke:#38bdf8,color:#e0f2fe,stroke-width:2px;
    classDef ctrl fill:#312e81,stroke:#818cf8,color:#e0e7ff,stroke-width:2px;
    classDef unit fill:#0f172a,stroke:#38bdf8,color:#e2e8f0,stroke-width:1.5px;
    classDef out fill:#064e3b,stroke:#34d399,color:#d1fae5,stroke-width:2px;
    class IN io;
    class DEC,SEL ctrl;
    class AU,LU,SU,CU unit;
    class OUT out;
```

#### Block breakdown

| # | Block | Role |
|:-:|:--|:--|
| `01` | **Input Interface** | Accepts `a[7:0]`, `b[7:0]` and `op[3:0]` |
| `02` | **Operation Decoder** | Decodes `op` to select the required ALU operation |
| `03` | **Arithmetic Unit** | Addition (`ADD`) and subtraction (`SUB`) |
| `04` | **Logic Unit** | Bitwise `AND`, `OR` and `XOR` |
| `05` | **Shift Unit** | Logical left shift (`SHL`) and right shift (`SHR`) |
| `06` | **Comparison Unit** | Equal (`EQUAL`), greater than (`GREATER`) and less than (`LESS`) |
| `07` | **Result Selection** | A `case` statement selects the output of the requested operation |
| `08` | **Parameterized RTL** | `WIDTH = 8` parameter enables a scalable datapath |
| `09` | **Testbench & Simulation** | Applies test vectors and checks arithmetic, logic, shift and comparison outputs |
| `10` | **Waveform Analysis & Synthesis** | Inspects waveforms in GTKWave and synthesizes the RTL with Yosys |

> **Final design block:** `a + b + op -> ALU -> result[WIDTH-1:0]`

---

## Functional Description

#### Arithmetic unit
Performs addition (`ADD`) and subtraction (`SUB`) of `a` and `b`. The result is `WIDTH` bits wide.

#### Logic unit
Performs bitwise `AND`, `OR` and `XOR` between `a` and `b`. Each result bit depends only on the bits at the same position in the two operands.

| `a` bit | `b` bit | `AND` | `OR` | `XOR` |
|:-:|:-:|:-:|:-:|:-:|
| 0 | 0 | 0 | 0 | 0 |
| 0 | 1 | 0 | 1 | 1 |
| 1 | 0 | 0 | 1 | 1 |
| 1 | 1 | 1 | 1 | 0 |

#### Shift unit
Performs a logical left shift (`SHL`) and a logical right shift (`SHR`). Logical shifts fill the vacated bit positions with zeros.

#### Comparison unit
Compares `a` and `b` and reports whether they are equal (`EQUAL`), whether `a` is greater (`GREATER`) or whether `a` is smaller (`LESS`).

#### Result selection
The outputs of all four units are available at the same time. A `case` statement on `op` selects the result of the requested operation and drives it onto `result[WIDTH-1:0]`.

---

## Interface

#### Parameters

| Parameter | Default | Description |
|:--|:-:|:--|
| `WIDTH` | `8` | Datapath width in bits. Controls the width of `a`, `b` and `result`. |

#### Ports

| Port | Direction | Width | Description |
|:--|:-:|:-:|:--|
| `a` | Input | `[WIDTH-1:0]` | First operand |
| `b` | Input | `[WIDTH-1:0]` | Second operand |
| `op` | Input | `[3:0]` | Operation select code |
| `result` | Output | `[WIDTH-1:0]` | Result of the selected operation |
| `zero` | Output | `1` | High when `result` is zero |
| `carry` | Output | `1` | Carry-out for addition; borrow indicator for subtraction |
| `overflow` | Output | `1` | Signed arithmetic overflow indicator |

The design is combinational, so it has no clock or reset port. `result` updates whenever `a`, `b` or `op` changes.

#### Opcode map

| Operation | `op[3:0]` |
|:--|:-:|
| `ADD` | `0000` |
| `SUB` | `0001` |
| `AND` | `0010` |
| `OR` | `0011` |
| `XOR` | `0100` |
| `SHL` | `0101` |
| `SHR` | `0110` |
| `EQUAL` | `0111` |
| `GREATER` | `1000` |
| `LESS` | `1001` |

---

## Parameterization

The `WIDTH` parameter sets the size of `a`, `b` and `result` in one place, so the whole datapath scales together.

| `WIDTH` | Operand size | Unsigned operand range |
|:-:|:--|:--|
| `8` (default) | 8-bit | `0` to `255` |
| `16` | 16-bit | `0` to `65,535` |
| `32` | 32-bit | `0` to `4,294,967,295` |

The RTL requires `WIDTH >= 2`. The 1662-vector regression is run at WIDTH=8; the exhaustive regression also covers WIDTH 4, 16 and 32. Override the parameter when instantiating the ALU:

```systemverilog
alu8 #(.WIDTH(16)) u_alu16 (
    .a(a), .b(b), .op(op), .result(r),
    .zero(zero), .carry(carry), .overflow(overflow)
);
```

---

## How It Works

1. **Apply inputs.** The operands `a` and `b` and the opcode `op` are driven onto the input interface.
2. **Decode.** The operation decoder reads `op` and identifies the requested operation.
3. **Compute.** The arithmetic, logic, shift and comparison units evaluate their operations on `a` and `b`.
4. **Select.** A `case` statement on `op` passes the result of the requested operation to the output.
5. **Output.** The selected value appears on `result[WIDTH-1:0]`.

#### Worked example

Inputs: `a = 25`, `b = 10`.

| Operation | Expected result |
|:--|:--|
| `ADD` | `35` (`8'b0010_0011`) |
| `SUB` | `15` (`8'b0000_1111`) |
| `AND` | `8` (`8'b0000_1000`) |
| `OR` | `27` (`8'b0001_1011`) |
| `XOR` | `19` (`8'b0001_0011`) |
| `EQUAL` | false |
| `GREATER` | true |
| `LESS` | false |

---

## Repository Structure

```text
parameterized-8-bit-alu/
├── assets/
├── docs/
├── specification/
├── rtl/alu8.sv
├── verification/
│   ├── tb_alu8.sv
│   ├── tb_exhaustive.sv
│   ├── check_model.py
│   ├── run_sim.sh
│   ├── run_exhaustive.sh
│   ├── exhaustive.log
│   ├── mutation_results.json
│   └── cocotb/
├── synthesis/
│   ├── run_synth.sh
│   ├── run_sky130.sh
│   ├── alu8_netlist.v
│   ├── alu8_sky130.v
│   ├── stat.txt
│   ├── sky130_stat.txt
│   └── yosys.log
├── sta/
│   ├── sta.tcl.in
│   └── reports/
├── screenshots/
├── scripts/
├── project.json
├── LICENSE
└── README.md
```

## Verification Screenshots

### Verification Results

![Verilator Lint](screenshots/01_lint_clean.png)
![RTL Simulation](screenshots/02_simulation_pass.png)
![GTKWave Waveform](screenshots/03_waveform.png)
![Python Validation](screenshots/04_validation_pass.png)
![Cocotb Regression](screenshots/05_cocotb_pass.png)

### Synthesis and Gate-Level Results

![Yosys Statistics](screenshots/08_yosys_stat.png)
![RTL Schematic](screenshots/09_schematic.png)
![Gate-Level Simulation](screenshots/10_gate_level_pass.png)

### EDA Playground

The EDA Playground version uses a separate copy of the testbench without CSV output.

![EDA Playground](screenshots/27_eda_playground.png)
![GitHub Repository](screenshots/28_github_repo.png)

---

## Technology Stack

| Tool | Role in this project |
|:--|:--|
| ![SystemVerilog](https://img.shields.io/badge/-SystemVerilog-38bdf8?style=flat-square&labelColor=0a0e17) | RTL design and testbench |
| ![Verilator](https://img.shields.io/badge/-Verilator-7dd3fc?style=flat-square&labelColor=0a0e17) | Compiles and simulates the design |
| ![GTKWave](https://img.shields.io/badge/-GTKWave-0ea5e9?style=flat-square&labelColor=0a0e17) | Views the simulation waveforms |
| ![Yosys](https://img.shields.io/badge/-Yosys-818cf8?style=flat-square&labelColor=0a0e17) | Synthesizes the RTL to a gate-level netlist |
| ![OpenSTA](https://img.shields.io/badge/-OpenSTA-a78bfa?style=flat-square&labelColor=0a0e17) | Static timing analysis of the sky130 mapping |
| ![sky130](https://img.shields.io/badge/-sky130-22d3ee?style=flat-square&labelColor=0a0e17) | SkyWater open-source standard-cell library |

---

## Getting Started

#### Prerequisites

| Tool | Purpose | Version |
|:--|:--|:--|
| Verilator | RTL simulation | 5.x or later |
| GTKWave | Waveform viewer | Any recent |
| Yosys | RTL synthesis | Any recent |
| Icarus Verilog | Cross-check and gate-level simulation | 12.0 used |
| Python 3 and cocotb | Reference model and regression | cocotb 1.9.2 |
| g++ and make | Build for Verilator | Any recent |

```bash
# Ubuntu / Debian
sudo apt update
sudo apt install verilator iverilog gtkwave yosys python3 g++ make
```

#### 1. Clone

```bash
git clone https://github.com/FLASHICON/parameterized-8-bit-alu.git
cd parameterized-8-bit-alu
```

#### 2. Simulate

```bash
bash verification/run_sim.sh
```

#### 3. View waveforms

```bash
gtkwave verification/waveform.vcd
```

#### 4. Synthesize

```bash
bash synthesis/run_synth.sh
```

---

## Verification


**Regression summary:** 1662 test vectors passed with 0 failures.

| Verification method | Result |
|---|---|
| Verilator simulation | PASS (1662/1662) |
| Icarus Verilog simulation | PASS (1662/1662) |
| Cocotb regression | PASS |
| Python model validation | PASS (1662/1662) |
| Gate-level simulation | PASS (1662/1662) |
| Verilator lint | PASS (0 warnings) |

The testbench applies directed and 1000 random test vectors to the ALU and checks the outputs of every functional unit. Results are then inspected as waveforms in GTKWave.

```mermaid
flowchart LR
    V["TEST VECTORS<br/>A, B, OP"] --> D["ALU<br/>(DUT)"]
    D --> R["ACTUAL<br/>R"]
    V --> E["EXPECTED<br/>VALUE"]
    R --> C{"COMPARE"}
    E --> C
    C -->|match| P["PASS"]
    C -->|mismatch| F["FAIL"]

    classDef io fill:#0c4a6e,stroke:#38bdf8,color:#e0f2fe,stroke-width:2px;
    classDef dut fill:#312e81,stroke:#818cf8,color:#e0e7ff,stroke-width:2px;
    classDef ok fill:#064e3b,stroke:#34d399,color:#d1fae5,stroke-width:2px;
    classDef bad fill:#7f1d1d,stroke:#f87171,color:#fee2e2,stroke-width:2px;
    class V,R,E io;
    class D,C dut;
    class P ok;
    class F bad;
```

#### Test plan

| Unit | Scenario | Example inputs | Expected (8-bit, unsigned) |
|:--|:--|:--|:--|
| Arithmetic | Normal addition | `25 + 10` | `35` |
| Arithmetic | Wrap-around on overflow | `255 + 1` | `0` |
| Arithmetic | Normal subtraction | `25 - 10` | `15` |
| Arithmetic | Wrap-around on underflow | `10 - 25` | `241` |
| Logic | Mixed bit patterns | `25 & 10`, `25 \| 10`, `25 ^ 10` | `8`, `27`, `19` |
| Logic | All zeros and all ones | `0` and `255` | Per truth table |
| Shift | Zero fill on vacated bits | Left and right shift of `a` | Zeros shifted in |
| Comparison | Equal operands | `a = b` | `EQUAL` true |
| Comparison | `a` greater than `b` | `25` vs `10` | `GREATER` true |
| Comparison | `a` less than `b` | `10` vs `25` | `LESS` true |
| Comparison | Boundary values | `0` vs `255` | `LESS` true |

#### Coverage matrix

| Unit | Operations checked | Result |
|:--|:--|:-:|
| Arithmetic | `ADD`, `SUB` | PASS |
| Logic | `AND`, `OR`, `XOR` | PASS |
| Shift | `SHL`, `SHR` | PASS |
| Comparison | `EQUAL`, `GREATER`, `LESS` | PASS |

#### Waveform analysis checklist

| Signal | What to confirm |
|:--|:--|
| `op` | Each opcode is applied in turn |
| `a`, `b` | Operand values change as the test vectors are applied |
| `result` | Output matches the expected value for the active `op` |
| Switching | `result` updates as soon as an input changes, with no clock needed |

#### Exhaustive regression and mutation test

Beyond the 1662-vector regression, `verification/tb_exhaustive.sv` compares `alu8` with an independent reference model on **every** input combination for the small widths and on random and corner vectors for the wide ones. It checks `result`, `zero`, `carry` and `overflow` on every vector, and it also covers the undefined opcodes 10 to 15.

| WIDTH | Vectors | Errors |
|:-:|:-:|:-:|
| 4 | 4,096 (all combinations) | `0` |
| 8 | 1,048,576 (all combinations) | `0` |
| 16 | 3,200,096 (corner and random) | `0` |
| 32 | 3,200,096 (corner and random) | `0` |

```bash
bash verification/run_exhaustive.sh      # writes verification/exhaustive.log
python3 scripts/mutation_test.py         # writes verification/mutation_results.json
```

**Mutation test:** `scripts/mutation_test.py` injects 16 single-line bugs into a copy of `rtl/alu8.sv` (stuck carry, swapped SUB operands, wrong overflow rule, arithmetic shift, off-by-one comparisons, inverted zero flag, wrong opcode number and others). The exhaustive regression detects **16 of 16** mutants, so the tests have no blind spot for these bug classes.

---

## Synthesis

The RTL is synthesized with **Yosys**. The flow reads the SystemVerilog source, elaborates the design hierarchy, maps it to generic logic cells, prints a cell statistics report and writes the gate-level netlist. The netlist and the report are stored in [`synthesis/`](synthesis/).

```mermaid
flowchart LR
    A["read_verilog -sv"] --> B["synth -top alu8"] --> C["stat"] --> D["write_verilog"]

    classDef step fill:#0f172a,stroke:#38bdf8,color:#e2e8f0,stroke-width:1.5px;
    class A,B,C,D step;
```

| Step | Command | Purpose |
|:--|:--|:--|
| Read | `read_verilog -sv` | Loads the SystemVerilog RTL |
| Synthesize | `synth -top alu8 -flatten; abc -g AND,NAND,OR,NOR,XOR,XNOR` | Elaborates and maps the design to generic gates |
| Report | `stat` | Prints cell and wire statistics |
| Export | `write_verilog` | Writes the gate-level netlist |

#### Results

| Metric | Value |
|:--|:-:|
| Top module | `alu8` |
| Data width | `8` |
| Total cells | `370` |
| AND gates | `105` |
| NAND gates | `177` |
| NOR gates | `17` |
| NOT gates | `15` |
| OR gates | `44` |
| XNOR gates | `7` |
| XOR gates | `5` |
| Wires / wire bits | `369 / 395` |
| Logic depth / critical path | 16 cells, 2.672 ns (sky130 mapping, see below) |
| Area | 1,204.9 µm² (sky130 mapping, see below) |

#### Mapping to the sky130 library and static timing

The same RTL is also mapped to the SkyWater **sky130_fd_sc_hd** library (typical corner) with Yosys and ABC, and timed with **OpenSTA** against a 4 ns virtual clock. Inputs and outputs have zero external delay, the input driver is a `buf_2` and each output sees a 5 fF load. The liberty file is not stored in the repository: pass its path in `SKY130_LIB`.

```bash
SKY130_LIB=/path/to/sky130_fd_sc_hd__tt_025C_1v80.lib bash synthesis/run_sky130.sh
```

| Metric | Value |
|:--|:-:|
| Library cells | `220` |
| Area | `1,204.9 µm²` |
| Worst setup slack at 4 ns | `+1.328 ns` (met) |
| Worst hold slack | `+0.277 ns` (met) |
| Critical path | `b[1]` to `zero`, 16 cells, 2.672 ns |
| Total power (no switching activity file) | `96 µW` |

Reports are in `sta/reports/`, the mapped netlist is `synthesis/alu8_sky130.v`. The design is purely combinational, so the numbers are input-to-output path delays.

---

## Design Considerations

| Aspect | Approach |
|:--|:--|
| **Logic style** | Purely combinational, with no clock, reset or internal state |
| **Scalability** | Single `WIDTH` parameter controls the whole datapath |
| **Structure** | Separate functional units merged by an operation-controlled `case` statement |
| **Synthesis** | Synthesis-ready RTL structure, targeting a Yosys flow |
| **Verification** | Simulation-based, with directed test vectors and waveform inspection |

#### Current limitations
- Regression covers WIDTH=8 only
- No pipelining, so the output is a direct combinational function of the inputs
- Verified through simulation only, with no formal verification

---

## Applications

- Processor and microcontroller datapaths
- Embedded and SoC compute blocks
- DSP datapath building blocks
- FPGA and ASIC prototyping of arithmetic units
- Teaching and reference design for digital VLSI and RTL coding

---

## Customization

#### Change the datapath width

Override `WIDTH` when instantiating the ALU:

```systemverilog
alu8 #(.WIDTH(32)) u_alu32 (
    .a(a), .b(b), .op(op), .result(r),
    .zero(zero), .carry(carry), .overflow(overflow)
);
```

#### Add a new operation

1. Pick an unused `op[3:0]` code and add it to the opcode map.
2. Implement the new operation in the matching functional unit.
3. Add the new case to the result-selection `case` statement.
4. Add test vectors for it in the testbench and re-run the simulation.

---

## Troubleshooting

| Problem | Likely cause | Fix |
|:--|:--|:--|
| `--binary` option not recognized | Verilator version is older than 5.x | Upgrade Verilator to 5.x or later |
| `waveform.vcd` is not generated | Tracing is not enabled | Build with `--trace` and make sure the testbench calls `$dumpfile` and `$dumpvars` |
| Yosys cannot find the top module | `-top` name does not match the module name | Use the exact module name `alu8` from `rtl/alu8.sv` |
| Simulation fails to start | Testbench top name mismatch | Make sure `--top-module` matches the testbench module name |
| Unexpected result on `SUB` | Operand ordering or unsigned wrap-around | Check the `a - b` order and remember results wrap at `WIDTH` bits |

---

## FAQ

**Why is the ALU combinational?**
An ALU has no need to hold state, so a combinational design keeps the logic simple and lets the output follow the inputs directly.

**Why is the design parameterized?**
A single `WIDTH` parameter lets the same RTL serve 8, 16, 32-bit or any other datapath, with no code changes.

**Does it have carry or overflow flags?**
Yes. The ALU provides zero, carry and overflow output flags.

**Why Verilator, GTKWave and Yosys?**
They are free, open-source tools that cover simulation, waveform viewing and synthesis, so the whole project can be reproduced without licenses.

---

## Learning Outcomes

- Writing parameterized, synthesis-friendly SystemVerilog RTL
- Structuring a datapath with decoding and result selection
- Building a testbench with directed test vectors
- Debugging a design through waveform analysis
- Running RTL synthesis and reading the resulting reports

---

## Design Flow

```mermaid
flowchart LR
    S1["Specification"] --> S2["RTL Architecture"]
    S2 --> S3["SystemVerilog Coding"]
    S3 --> S4["Testbench"]
    S4 --> S5["Simulation"]
    S5 --> S6["Waveform Analysis"]
    S6 --> S7["Functional Verification"]
    S7 --> S8["Synthesis"]
    S8 --> S9["Netlist & Report"]
    S9 --> S10["Documentation"]

    classDef step fill:#0f172a,stroke:#38bdf8,color:#e2e8f0,stroke-width:1.5px;
    class S1,S2,S3,S4,S5,S6,S7,S8,S9,S10 step;
```

<div align="center">

`DESIGN` | `SIMULATE` | `VERIFY` | `ANALYZE` | `SYNTHESIZE`

</div>

---

## Future Work

- Add arithmetic right shift and rotate operations
- Add a multiplier unit
- Add a registered (pipelined) output variant
- Run the design through an RTL-to-GDSII flow (OpenLane); a pre-layout sky130 mapping and timing are already included

---

## Contributing

Suggestions and improvements are welcome. Open an issue to discuss a change, or submit a pull request with a clear description of what it does and the simulation results that support it.

---

## References

- [Verilator](https://www.veripool.org/verilator/): open-source SystemVerilog simulator
- [GTKWave](https://gtkwave.sourceforge.net/): waveform viewer
- [Yosys Open SYnthesis Suite](https://yosyshq.net/yosys/): open-source RTL synthesis framework
- IEEE Std 1800: SystemVerilog language standard

---

## License

This project is licensed under the **MIT License**. See the [LICENSE](LICENSE) file for details.

---

## Project Links

- [Project Website](https://flashicon-first-project-of-dhruvalmistry.netlify.app)
- [EDA Playground](https://www.edaplayground.com/x/pKFW)
- [GitHub Repository](https://github.com/FLASHICON/parameterized-8-bit-alu)

---

## Author

<div align="center">

**Dhruval Mistry**

[LinkedIn](https://www.linkedin.com/in/dhruvalmistry07/)

[![GitHub](https://img.shields.io/badge/GitHub-dhruvalmistry07-38bdf8?style=for-the-badge&logo=github&labelColor=0a0e17)](https://github.com/dhruvalmistry07)

<br/>

<img src="https://capsule-render.vercel.app/api?type=waving&color=0:0a0e17,60:0c4a6e,100:38bdf8&height=110&section=footer" alt="footer" width="100%"/>

</div>
