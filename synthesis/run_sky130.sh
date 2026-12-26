#!/usr/bin/env bash
# Maps alu8 to the SkyWater sky130 high-density library and runs OpenSTA.
# Run from the repo root:  SKY130_LIB=/path/to/sky130_fd_sc_hd__tt_025C_1v80.lib bash synthesis/run_sky130.sh
set -eo pipefail
cd "$(dirname "$0")/.."
LIB="${SKY130_LIB:?set SKY130_LIB to the sky130_fd_sc_hd tt liberty file}"
DONT="-dont_use sky130_fd_sc_hd__probe_p_8 -dont_use sky130_fd_sc_hd__probec_p_8 -dont_use sky130_fd_sc_hd__lpflow_* -dont_use sky130_fd_sc_hd__clkdlybuf* -dont_use sky130_fd_sc_hd__dlygate* -dont_use sky130_fd_sc_hd__dlymetal* -dont_use sky130_fd_sc_hd__ebufn* -dont_use sky130_fd_sc_hd__einv* -dont_use sky130_fd_sc_hd__sdf* -dont_use sky130_fd_sc_hd__dlclkp* -dont_use sky130_fd_sc_hd__sdlclkp*"
mkdir -p sta/reports
yosys -p "read_verilog -sv rtl/*.sv; read_liberty -overwrite -setattr liberty_cell -lib $LIB; hierarchy -check -top alu8; proc; flatten; opt -full; techmap; opt -fast; abc -D 4000 -constr synthesis/abc.constr -liberty $LIB $DONT; opt_clean; hilomap -singleton -hicell sky130_fd_sc_hd__conb_1 HI -locell sky130_fd_sc_hd__conb_1 LO; insbuf -buf sky130_fd_sc_hd__buf_2 A X; opt_clean -purge; check; tee -o synthesis/sky130_stat.txt stat -liberty $LIB; write_verilog -noattr -noexpr -nohex -nodec synthesis/alu8_sky130.v" > synthesis/sky130_yosys.log
sed "s#@LIB@#$LIB#" sta/sta.tcl.in > sta/.sta_run.tcl
sta -no_init -exit sta/.sta_run.tcl | tee sta/reports/sta_run.log
rm -f sta/.sta_run.tcl
grep -E "Number of cells|Chip area" synthesis/sky130_stat.txt
