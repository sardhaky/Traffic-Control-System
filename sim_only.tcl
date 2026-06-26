# =============================================================================
# sim_only.tcl
# Quick simulation run without synthesis/implementation
# Usage: vivado -mode batch -source sim_only.tcl
# =============================================================================

set PROJECT_NAME traffic_light_sim
set PROJECT_DIR  [pwd]/vivado_sim
set PART         xc7a35tcpg236-1

create_project $PROJECT_NAME $PROJECT_DIR -part $PART -force
set_property target_language Verilog [current_project]

# Add RTL sources
set SRC_DIR [file normalize [file dirname [info script]]]/src
set SIM_DIR [file normalize [file dirname [info script]]]/sim

add_files -norecurse [glob $SRC_DIR/*.v]
add_files -fileset sim_1 -norecurse $SIM_DIR/tb_traffic_light.v

set_property top             tb_traffic_light [get_fileset sim_1]
set_property top_lib         work             [get_fileset sim_1]

# Launch simulation
launch_simulation -simset sim_1 -mode behavioral

# Run the simulation
run 2ms

# Save waveform database
write_vcd -force $PROJECT_DIR/traffic_light_sim.vcd

puts "\n=== Simulation complete — VCD written to $PROJECT_DIR/traffic_light_sim.vcd ==="
close_sim
