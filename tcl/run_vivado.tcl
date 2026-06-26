# ============================================================
# run_vivado.tcl
# Vivado batch script — simulation + full implementation
#
# Usage (from project root):
#   vivado -mode batch -source tcl/run_vivado.tcl
# ============================================================

set PROJ_NAME  "traffic_light"
set PART       "xc7a35tcpg236-1"    ;# Basys3 Artix-7
set TOP_SIM    "tb_traffic_light"
set TOP_IMPL   "traffic_light_top"
set WORK_DIR   "./vivado_proj"

# ── Create project ──────────────────────────────────────────
create_project ${PROJ_NAME} ${WORK_DIR} -part ${PART} -force

# ── Add RTL sources ─────────────────────────────────────────
add_files -norecurse {
    rtl/clk_divider.v
    rtl/traffic_light_fsm.v
    rtl/seg7_driver.v
    rtl/traffic_light_top.v
}
set_property top ${TOP_IMPL} [current_fileset]

# ── Add testbench ───────────────────────────────────────────
add_files -fileset sim_1 -norecurse sim/tb_traffic_light.v
set_property top            ${TOP_SIM} [get_filesets sim_1]
set_property top_lib        xil_defaultlib [get_filesets sim_1]

# ── Add constraints ─────────────────────────────────────────
add_files -fileset constrs_1 -norecurse constraints/traffic_light.xdc

# ── Simulation ──────────────────────────────────────────────
puts "=========================================="
puts "  Running Behavioural Simulation (XSim)"
puts "=========================================="
launch_simulation -simset sim_1 -mode behavioral
run 200us
close_sim

# ── Synthesis ───────────────────────────────────────────────
puts "=========================================="
puts "  Running Synthesis"
puts "=========================================="
launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] != "100%"} {
    error "Synthesis failed — check reports"
}
open_run synth_1

# Utilisation and timing report after synthesis
report_utilization -file ${WORK_DIR}/reports/utilization_synth.rpt
report_timing_summary -file ${WORK_DIR}/reports/timing_synth.rpt

# ── Implementation ──────────────────────────────────────────
puts "=========================================="
puts "  Running Implementation"
puts "=========================================="
launch_runs impl_1 -to_step write_bitstream -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] != "100%"} {
    error "Implementation failed — check reports"
}

# ── Reports ─────────────────────────────────────────────────
file mkdir ${WORK_DIR}/reports
open_run impl_1
report_utilization    -file ${WORK_DIR}/reports/utilization_impl.rpt
report_timing_summary -file ${WORK_DIR}/reports/timing_impl.rpt
report_power          -file ${WORK_DIR}/reports/power_impl.rpt

puts "=========================================="
puts "  Bitstream location:"
puts "  ${WORK_DIR}/${PROJ_NAME}.runs/impl_1/${TOP_IMPL}.bit"
puts "=========================================="
puts "  Done. Open Vivado Hardware Manager to program Basys3."
puts "=========================================="
