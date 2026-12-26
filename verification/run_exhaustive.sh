#!/usr/bin/env bash
# Exhaustive and random regression of alu8 against an independent reference model.
# Run from the repo root:  bash verification/run_exhaustive.sh
set -eo pipefail
cd "$(dirname "$0")/.."
: > verification/exhaustive.log
for W in 4 8 16 32; do
  rm -rf /tmp/alu8_exh_$W
  verilator --binary --timing -Wno-fatal -GWIDTH=$W -sv --top-module tb_exhaustive rtl/*.sv verification/tb_exhaustive.sv -Mdir /tmp/alu8_exh_$W > /dev/null 2>&1
  /tmp/alu8_exh_$W/Vtb_exhaustive | grep -E "EXHAUSTIVE|MISMATCH" | tee -a verification/exhaustive.log
done
! grep -q FAILED verification/exhaustive.log
