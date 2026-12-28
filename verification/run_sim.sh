#!/usr/bin/env bash
# Run from the repository root:  bash verification/run_sim.sh
set -eo pipefail
cd "$(dirname "$0")/.."
verilator --lint-only -Wall -sv rtl/alu8.sv --top-module alu8 2>&1 | tee verification/lint.log
echo "Lint finished with exit code 0" | tee -a verification/lint.log
verilator --binary --trace -Wall -sv --top-module tb_alu8 rtl/alu8.sv verification/tb_alu8.sv -Mdir verification/obj_dir
./verification/obj_dir/Vtb_alu8 | tee verification/simulation.log
python3 verification/check_model.py | tee verification/tb_validation.log
echo "Open the waveform:  gtkwave verification/waveform.vcd"
