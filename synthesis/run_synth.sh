#!/usr/bin/env bash
# Run from the repo root: bash synthesis/run_synth.sh
set -eo pipefail
cd "$(dirname "$0")/.."

# Gate-level netlist, full log and cell statistics
yosys -p "read_verilog -sv rtl/*.sv; synth -top alu8 -flatten; abc -g AND,NAND,OR,NOR,XOR,XNOR; opt_clean; tee -o synthesis/stat.txt stat; write_verilog -noattr synthesis/alu8_netlist.v" | tee synthesis/yosys.log

# RTL schematic
yosys -q -p "read_verilog -sv rtl/*.sv; hierarchy -top alu8; proc; opt; show -format dot -prefix synthesis/alu8_rtl alu8"
dot -Tsvg synthesis/alu8_rtl.dot -o synthesis/alu8_rtl.svg
dot -Tpng synthesis/alu8_rtl.dot -o synthesis/alu8_rtl.png

cat synthesis/stat.txt
