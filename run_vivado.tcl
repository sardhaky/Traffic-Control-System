# =============================================================================
# run_vivado.tcl
# Complete Vivado flow: create project → simulate → synthesise → implement
# Usage: vivado -mode batch -source run_vivado.tcl
# =============================================================================

set PROJECT_NAME  traffic_light
set PROJECT_DIR   [pwd]/vivado_project
set PART          xc7a35tcpg236-1   ;# Basys3 / Artix-7

# -----------------------------------------------------------------------
# 1. Create project
# -----------------------------------------------------------------------
create_project $PROJECT_NAME $PROJECT_DIR -part $PART -force

set_property target_language Verilog [current_project]
set_property default_lib     work    [current_project]

# -----------------------------------------------------------------------
# 2. Add source files
# -----------------------------------------------------------------------
set SRC_DIR [file normalize [file dirname [info script]]]/src
set SIM_DIR [file normalize [file dirname [info script]]]/sim
set CON_DIR [file normalize [file dirname [info script]]]/constraints

add_files -norecurse [glob $SRC_DIR/*.v]
set_property file_type {Verilog} [get_files $SRC_DIR/traffic_light_top.v]

# Testbench — simulation only
add_files -fileset sim_1 -norecurse $SIM_DIR/tb_traffic_light.v
set_property top tb_traffic_light [get_fileset sim_1]

# Constraints
add_files -fileset constrs_1 $CON_DIR/traffic_light_basys3.xdc

# Top module
set_property top traffic_light_top [current_fileset]

# -----------------------------------------------------------------------
# 3. Simulation (XSim)
# -----------------------------------------------------------------------
puts "\n===  Running Behavioural Simulation  ==="
set_property -name {xsim.simulate.runtime} -value {1ms} -objects [get_filesets sim_1]

launch_simulation
run 1ms
close_sim

# -----------------------------------------------------------------------
# 4. Synthesis
# -----------------------------------------------------------------------
puts "\n===  Running Synthesis  ==="
synth_design -top traffic_light_top -part $PART

# Timing and resource summary
report_timing_summary -file $PROJECT_DIR/timing_summary.rpt
report_utilization    -file $PROJECT_DIR/utilization.rpt

# -----------------------------------------------------------------------
# 5. Implementation
# -----------------------------------------------------------------------
puts "\n===  Running Implementation  ==="
opt_design
place_design
route_design

report_timing_summary -file $PROJECT_DIR/timing_impl.rpt
report_utilization    -file $PROJECT_DIR/utilization_impl.rpt

# -----------------------------------------------------------------------
# 6. Generate bitstream
# -----------------------------------------------------------------------
puts "\n===  Generating Bitstream  ==="
write_bitstream -force $PROJECT_DIR/$PROJECT_NAME.bit

puts "\n===  DONE — bitstream at $PROJECT_DIR/$PROJECT_NAME.bit  ==="
