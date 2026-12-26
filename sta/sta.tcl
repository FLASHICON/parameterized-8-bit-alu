# OpenSTA run. From the repository root:  sta -no_init -exit sta/sta.tcl
read_liberty lib/sky130hd_tt.lib
read_verilog synth/alu_sky130.v
link_design alu
create_clock -name vclk -period 4.0
set_input_delay 0 -clock vclk [all_inputs]
set_output_delay 0 -clock vclk [all_outputs]
set_driving_cell -lib_cell sky130_fd_sc_hd__buf_2 -pin X [all_inputs]
set_load 0.005 [all_outputs]
report_checks -path_delay max -format full_clock_expanded -digits 3 > sta/reports/setup_worst.rpt
report_checks -path_delay min -format full_clock_expanded -digits 3 > sta/reports/hold_worst.rpt
report_checks -path_delay max -group_path_count 20 -unique_paths_to_endpoint -format end -digits 3 > sta/reports/endpoints.rpt
report_tns -digits 3 > sta/reports/tns.rpt
report_wns -digits 3 > sta/reports/wns.rpt
report_worst_slack -max -digits 3 > sta/reports/worst_slack_max.rpt
report_worst_slack -min -digits 3 > sta/reports/worst_slack_min.rpt
report_power > sta/reports/power.rpt
report_design_area > sta/reports/area.rpt
