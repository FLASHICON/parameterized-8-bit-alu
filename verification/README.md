# Verification

## How to Run

Verilator:
bash verification/run_sim.sh

Icarus Verilog:
iverilog -g2012 -o sim.vvp rtl/*.sv verification/tb_alu8.sv
vvp sim.vvp

Python validation:
python3 verification/check_model.py

## Evidence Files

- simulation.log: Verilator results
- simulation_icarus.log: Icarus results
- gate_level.log: Gate-level results
- validation-results.csv: Python validation data
- waveform.vcd: GTKWave waveform data
- waveform.png: Waveform image

## Test Results

| Test | Result |
|---|---|
| Icarus simulation | 1662 passed, 0 failed |
| Python model | 1662 rows, 0 mismatches |
| Gate-level simulation | PASS |
