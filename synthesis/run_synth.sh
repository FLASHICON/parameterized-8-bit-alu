#!/usr/bin/env bash
# Run from the repo root: bash synthesis/run_synth.sh
set -eo pipefail
cd "$(dirname "$0")/.."
yosys -p "read_verilog -sv rtl/*.sv; synth -top alu8 -flatten; abc -g AND,NAND,OR,NOR,XOR,XNOR; opt_clean; stat; write_verilog -noattr synthesis/alu8_netlist.v" | tee synthesis/yosys.log
