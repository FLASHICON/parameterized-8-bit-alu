# Verification

## Run Tests

Main Verilator flow:
`bash verification/run_sim.sh`

Icarus simulation:
`iverilog -g2012 -s tb_alu8 -o /tmp/alu8_icarus.vvp rtl/alu8.sv verification/tb_alu8.sv && vvp /tmp/alu8_icarus.vvp`

Cocotb:
`make -C verification/cocotb SIM=verilator`

Python model:
`python3 verification/check_model.py`

Gate-level simulation:
`iverilog -g2012 -s tb_alu8 -o /tmp/alu8_gate.vvp /usr/share/yosys/simcells.v synthesis/alu8_netlist.v verification/tb_alu8.sv && vvp /tmp/alu8_gate.vvp`

## Evidence

- `lint.log`: Verilator lint results
- `simulation.log`: Verilator simulation results
- `simulation_icarus.log`: Icarus simulation results
- `gate_level.log`: Gate-level results
- `tb_validation.log`: Python model results
- `validation-results.csv`: Validation data
- `waveform.vcd`: GTKWave waveform data
- `../screenshots/03_waveform.png`: Waveform screenshot
- `waveform.png`: Copy of the GTKWave screenshot required for project evidence

## Results

| Test | Result |
|---|---|
| Verilator lint | PASS, 0 warnings |
| Verilator simulation | 1662 passed, 0 failed |
| Icarus simulation | 1662 passed, 0 failed |
| Cocotb regression | PASS |
| Python model | 1662 rows, 0 mismatches |
| Gate-level simulation | 1662 passed, 0 failed |

Full 1662-vector regression is configured for WIDTH=8.
