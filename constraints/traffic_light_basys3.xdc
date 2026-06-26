## =============================================================================
## traffic_light_basys3.xdc
## Xilinx Design Constraints — Basys3 (Artix-7 XC7A35T-1CPG236C)
## =============================================================================

## Clock — 100 MHz on-board oscillator
set_property PACKAGE_PIN W5      [get_ports clk]
set_property IOSTANDARD  LVCMOS33 [get_ports clk]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports clk]

## Reset — BTNC (active low — invert in XDC or in RTL)
set_property PACKAGE_PIN U18     [get_ports rst_n]
set_property IOSTANDARD  LVCMOS33 [get_ports rst_n]

## ===========================================================================
## Emergency Sensors — mapped to Slide Switches SW0-SW3
## SW0=North, SW1=South, SW2=East, SW3=West
## ===========================================================================
set_property PACKAGE_PIN V17     [get_ports {emergency[0]}]   ;# SW0 North
set_property PACKAGE_PIN V16     [get_ports {emergency[1]}]   ;# SW1 South
set_property PACKAGE_PIN W16     [get_ports {emergency[2]}]   ;# SW2 East
set_property PACKAGE_PIN W17     [get_ports {emergency[3]}]   ;# SW3 West
set_property IOSTANDARD  LVCMOS33 [get_ports {emergency[*]}]

## Pedestrian Request Buttons — SW4-SW7
set_property PACKAGE_PIN W15     [get_ports {ped_req[0]}]     ;# SW4 North ped
set_property PACKAGE_PIN V15     [get_ports {ped_req[1]}]     ;# SW5 South ped
set_property PACKAGE_PIN W14     [get_ports {ped_req[2]}]     ;# SW6 East ped
set_property PACKAGE_PIN W13     [get_ports {ped_req[3]}]     ;# SW7 West ped
set_property IOSTANDARD  LVCMOS33 [get_ports {ped_req[*]}]

## Traffic Density Sensors — SW8-SW11
set_property PACKAGE_PIN V2      [get_ports {traffic_dense[0]}]
set_property PACKAGE_PIN T3      [get_ports {traffic_dense[1]}]
set_property PACKAGE_PIN T2      [get_ports {traffic_dense[2]}]
set_property PACKAGE_PIN R3      [get_ports {traffic_dense[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {traffic_dense[*]}]

## ===========================================================================
## RGB LEDs — North light {R,Y,G} on LD0-LD2
##             South light reuses LD0-LD2 (same phase)
## Light colours mapped to nearest single-colour LEDs:
##   Red    → LD0
##   Yellow → LD1
##   Green  → LD2
## North-South (LD0-LD2), East-West (LD3-LD5)
## ===========================================================================
set_property PACKAGE_PIN U16     [get_ports {north_light[2]}] ;# LD0 = NS Red
set_property PACKAGE_PIN E19     [get_ports {north_light[1]}] ;# LD1 = NS Yellow
set_property PACKAGE_PIN U19     [get_ports {north_light[0]}] ;# LD2 = NS Green

set_property PACKAGE_PIN V19     [get_ports {east_light[2]}]  ;# LD3 = EW Red
set_property PACKAGE_PIN W18     [get_ports {east_light[1]}]  ;# LD4 = EW Yellow
set_property PACKAGE_PIN U15     [get_ports {east_light[0]}]  ;# LD5 = EW Green
set_property IOSTANDARD  LVCMOS33 [get_ports {north_light[*]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {south_light[*]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {east_light[*]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {west_light[*]}]

## Pedestrian Walk LEDs — LD8-LD11
set_property PACKAGE_PIN U14     [get_ports {ped_walk[0]}]
set_property PACKAGE_PIN V14     [get_ports {ped_walk[1]}]
set_property PACKAGE_PIN V13     [get_ports {ped_walk[2]}]
set_property PACKAGE_PIN V3      [get_ports {ped_walk[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {ped_walk[*]}]

## Emergency Active LED — LD12
set_property PACKAGE_PIN W3      [get_ports emergency_active]
set_property IOSTANDARD  LVCMOS33 [get_ports emergency_active]

## Debug state LEDs — LD13-LD15
set_property PACKAGE_PIN U3      [get_ports {state_dbg[0]}]
set_property PACKAGE_PIN P3      [get_ports {state_dbg[1]}]
set_property PACKAGE_PIN N3      [get_ports {state_dbg[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {state_dbg[*]}]

## ===========================================================================
## 7-Segment Display
## ===========================================================================
## Cathode segments {CA,CB,CC,CD,CE,CF,CG} → mapped to seg[6:0]
set_property PACKAGE_PIN W7      [get_ports {seg[6]}]   ;# CA (a)
set_property PACKAGE_PIN W6      [get_ports {seg[5]}]   ;# CB (b)
set_property PACKAGE_PIN U8      [get_ports {seg[4]}]   ;# CC (c)
set_property PACKAGE_PIN V8      [get_ports {seg[3]}]   ;# CD (d)
set_property PACKAGE_PIN U5      [get_ports {seg[2]}]   ;# CE (e)
set_property PACKAGE_PIN V5      [get_ports {seg[1]}]   ;# CF (f)
set_property PACKAGE_PIN U7      [get_ports {seg[0]}]   ;# CG (g)
set_property IOSTANDARD  LVCMOS33 [get_ports {seg[*]}]

## Digit anodes AN0-AN3 (active low)
set_property PACKAGE_PIN U2      [get_ports {an[0]}]
set_property PACKAGE_PIN U4      [get_ports {an[1]}]
set_property PACKAGE_PIN V4      [get_ports {an[2]}]
set_property PACKAGE_PIN W4      [get_ports {an[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {an[*]}]

## ===========================================================================
## Timing constraints
## ===========================================================================
set_false_path -from [get_ports {emergency[*]}]
set_false_path -from [get_ports {ped_req[*]}]
set_false_path -from [get_ports {traffic_dense[*]}]
set_false_path -from [get_ports rst_n]
