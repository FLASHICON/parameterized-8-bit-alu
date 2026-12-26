<div align="center">


<img src="assets/banner.svg" alt="Parameterized 8-bit ALU banner" width="100%"/>

<b>A parameterized SystemVerilog ALU with ten operations, flags and a self-checking testbench.</b>

<br/>

![HDL](https://img.shields.io/badge/HDL-SystemVerilog-38bdf8?style=for-the-badge&labelColor=0a0e17) ![Tool](https://img.shields.io/badge/Tool-Verilator-0ea5e9?style=for-the-badge&labelColor=0a0e17) ![Waveform](https://img.shields.io/badge/Waveform-GTKWave-7dd3fc?style=for-the-badge&labelColor=0a0e17) ![OS](https://img.shields.io/badge/OS-Linux%20Mint-87cf3e?style=for-the-badge&labelColor=0a0e17)

![Simulation](https://img.shields.io/badge/Simulation-Verilator-38bdf8?style=flat-square&labelColor=0a0e17) ![Flow](https://img.shields.io/badge/Flow-Yosys-0ea5e9?style=flat-square&labelColor=0a0e17) ![Flow](https://img.shields.io/badge/Flow-Python-0ea5e9?style=flat-square&labelColor=0a0e17) ![License](https://img.shields.io/badge/License-MIT-22c55e?style=flat-square&labelColor=0a0e17) ![Author](https://img.shields.io/badge/Author-dhruvalmistry07-7dd3fc?style=flat-square&labelColor=0a0e17)

<br/>

[Overview](#overview) | [Features](#key-features) | [Architecture](#architecture) | [Repository Layout](#repository-layout) | [Quick Start](#quick-start) | [Verification](#verification) | [Results](#results) | [Live Demo](#live-demo-and-media) | [Tools](#tools-and-environment) | [Author](#author)

</div>

---

## Overview

A parameterized SystemVerilog ALU with ten operations, flags and a self-checking testbench. The project is carried from specification to RTL, simulation, waveform evidence and, where it applies, synthesis and timing, using open-source tools on Linux Mint. Every result in this repository was produced by the scripts in this repository, and the logs, waveforms and screenshots next to them are the evidence.

This ALU performs arithmetic, logical, shift and comparison operations used in SoC datapath execution units. Its parameterized width supports different data sizes, while status flags report zero, carry/borrow and signed overflow. The combinational design avoids unnecessary clocking logic.
## Key Features

- Parameterized data width
- Ten operations: ADD SUB AND OR XOR LSHIFT RSHIFT EQUAL GREATER LESS
- Zero, carry and overflow style status flags
- Self-checking testbench with Python reference model
- Synthesized with Yosys and ABC

## Architecture

```mermaid
flowchart LR
    Spec["Specification"] --> RTL["RTL (SystemVerilog)"] --> TB["Self-checking testbench"] --> SIM["Verilator simulation"] --> WAVE["GTKWave waveform"] --> SYN["Yosys and ABC synthesis"] --> NET["Gate-level netlist"]
```

| File | Role |
|---|---|
| `alu8.sv` | ALU datapath and operation decoder |

| Port | Direction | Width | Purpose |
|---|---|---|---|
| `a` | Input | WIDTH | First operand |
| `b` | Input | WIDTH | Second operand and shift amount |
| `op` | Input | 4 bits | Selects one of ten ALU operations |
| `result` | Output | WIDTH | ALU operation result |
| `zero` | Output | 1 bit | High when result is zero |
| `carry` | Output | 1 bit | ADD carry-out or SUB borrow |
| `overflow` | Output | 1 bit | Signed overflow for ADD and SUB |

## Repository Layout

```text
parameterized-8-bit-alu/
  assets/            banner.svg, footer.svg
  specification/     requirements, interface and test plan
  rtl/               SystemVerilog source
  verification/      testbench, run_sim.sh, logs, waveforms, validation-results.csv
  synthesis/         Yosys scripts, netlist, reports, schematic images
  timing/            SDC constraints and timing reports (where used)
  screenshots/       numbered proof screenshots of every tool run
  docs/              notes and EDA Playground link
  scripts/           run_all.sh, check_readme.py
  LICENSE
  README.md
```

## Quick Start

```bash
git clone https://github.com/FLASHICON/parameterized-8-bit-alu.git
cd parameterized-8-bit-alu
bash scripts/run_all.sh
```

Single steps:

```bash
verilator --lint-only -Wall -sv rtl/*.sv --top-module alu8
bash verification/run_sim.sh
```

## Verification

Signals shown in the waveform: `a`, `b`, `op`, `result`, `zero`, `carry`.

| ID | Test | Result |
|---|---|---|
| T01 | Each of the 10 operations on directed vectors | PASS |
| T02 | Corner values 0x00 and 0xFF | PASS |
| T03 | Carry and borrow boundaries | PASS |
| T04 | Shift by every amount | PASS |
| T05 | Comparison equal/greater/less | PASS |
| T06 | Constrained-random vectors vs Python model | PASS |

Total tests: 1662 | Passed: 1662 | Failed: 0

Evidence files: `verification/simulation.log`, `verification/validation-results.csv`, `verification/waveform.png`.

## Results

| Metric | Result |
|---|---:|
| Simulation tests | 1662 passed, 0 failed |
| Synthesized cells | 370 |
| AND gates | 105 |
| NAND gates | 177 |
| NOR gates | 17 |
| NOT gates | 15 |
| OR gates | 44 |
| XNOR gates | 7 |
| XOR gates | 5 |

Area and worst slack: Not reported in the available synthesis report.

| Shows | Screenshot |
|---|---|
| Lint | <img src="screenshots/01_lint_clean.png" alt="Lint" width="360"/> |
| Compile and simulate | <img src="screenshots/02_simulation_pass.png" alt="Compile and simulate" width="360"/> |
| View waveform | <img src="screenshots/03_waveform.png" alt="View waveform" width="360"/> |
| Validation cases and CSV | <img src="screenshots/04_validation_pass.png" alt="Validation cases and CSV" width="360"/> |
| Automated regression | <img src="screenshots/05_cocotb_pass.png" alt="Automated regression" width="360"/> |
| Synthesize | <img src="screenshots/08_yosys_stat.png" alt="Synthesize" width="360"/> |
| Schematic view | <img src="screenshots/09_schematic.png" alt="Schematic view" width="360"/> |
| Gate-level re-simulation | <img src="screenshots/10_gate_level_pass.png" alt="Gate-level re-simulation" width="360"/> |
| EDA Playground run | <img src="screenshots/27_eda_playground.png" alt="EDA Playground run" width="360"/> |

## Live Demo and Media

| Item | Link |
|---|---|
| Project website | https://flashicon-first-project-of-dhruvalmistry.netlify.app |
| EDA Playground | https://www.edaplayground.com/x/pKFW |
| Video walkthrough | {{FILL: YouTube or LinkedIn video link}} |
| Repository | https://github.com/FLASHICON/parameterized-8-bit-alu |

## Tools and Environment

| Item | Value |
|---|---|
| Operating system | Linux Mint |
| Tools used | Verilator, GTKWave, VS Code, Yosys, Python |
| Tool versions | Verilator 5.020, Yosys 0.33, GTKWave 3.3.116 |

## Author

**Dhruval Mistry** | Digital VLSI Engineer

[GitHub](https://github.com/dhruvalmistry07) | [LinkedIn](https://www.linkedin.com/in/dhruvalmistry07/) | [Organisation](https://github.com/FLASHICON)

Released under the MIT License. See [LICENSE](LICENSE).

<div align="center">

<img src="assets/footer.svg" alt="footer" width="100%"/>

</div>
