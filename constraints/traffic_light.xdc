## ============================================================
## traffic_light.xdc
## Basys3 (Artix-7 XC7A35T) constraint file
## ============================================================

## Clock — 100 MHz on-board oscillator
set_property PACKAGE_PIN W5  [get_ports CLK100MHZ]
set_property IOSTANDARD  LVCMOS33 [get_ports CLK100MHZ]
create_clock -add -name sys_clk_pin -period 10.00 -waveform {0 5} [get_ports CLK100MHZ]

## ── Reset ────────────────────────────────────────────────────
## btnC (center button)
set_property PACKAGE_PIN U18 [get_ports btnC]
set_property IOSTANDARD  LVCMOS33 [get_ports btnC]

## ── Switches ─────────────────────────────────────────────────
## sw[0] = EMERGENCY
set_property PACKAGE_PIN V17 [get_ports {sw[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[0]}]

## sw[1] = PEDESTRIAN REQUEST
set_property PACKAGE_PIN V16 [get_ports {sw[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[1]}]

## sw[2] = DENSE NS
set_property PACKAGE_PIN W16 [get_ports {sw[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[2]}]

## sw[3] = DENSE EW
set_property PACKAGE_PIN W17 [get_ports {sw[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {sw[3]}]

## ── LEDs ─────────────────────────────────────────────────────
## led[7] = NS RED
set_property PACKAGE_PIN U16 [get_ports {led[7]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[7]}]

## led[6] = NS YELLOW
set_property PACKAGE_PIN E19 [get_ports {led[6]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[6]}]

## led[5] = NS GREEN
set_property PACKAGE_PIN U19 [get_ports {led[5]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[5]}]

## led[4] = EW RED
set_property PACKAGE_PIN V19 [get_ports {led[4]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[4]}]

## led[3] = EW YELLOW
set_property PACKAGE_PIN W18 [get_ports {led[3]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[3]}]

## led[2] = EW GREEN
set_property PACKAGE_PIN U15 [get_ports {led[2]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[2]}]

## led[1] = PEDESTRIAN WALK
set_property PACKAGE_PIN U14 [get_ports {led[1]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[1]}]

## led[0] = EMERGENCY INDICATOR
set_property PACKAGE_PIN V14 [get_ports {led[0]}]
set_property IOSTANDARD  LVCMOS33 [get_ports {led[0]}]

## ── 7-Segment Display ─────────────────────────────────────────
set_property PACKAGE_PIN W7  [get_ports {seg[6]}]
set_property PACKAGE_PIN W6  [get_ports {seg[5]}]
set_property PACKAGE_PIN U8  [get_ports {seg[4]}]
set_property PACKAGE_PIN V8  [get_ports {seg[3]}]
set_property PACKAGE_PIN U5  [get_ports {seg[2]}]
set_property PACKAGE_PIN V5  [get_ports {seg[1]}]
set_property PACKAGE_PIN U7  [get_ports {seg[0]}]

set_property IOSTANDARD LVCMOS33 [get_ports {seg[6]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[5]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[4]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {seg[0]}]

## Decimal point
set_property PACKAGE_PIN V7  [get_ports dp]
set_property IOSTANDARD  LVCMOS33 [get_ports dp]

## Anodes  AN3 AN2 AN1 AN0
set_property PACKAGE_PIN U2  [get_ports {an[3]}]
set_property PACKAGE_PIN U4  [get_ports {an[2]}]
set_property PACKAGE_PIN V4  [get_ports {an[1]}]
set_property PACKAGE_PIN W4  [get_ports {an[0]}]

set_property IOSTANDARD LVCMOS33 [get_ports {an[3]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[2]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[1]}]
set_property IOSTANDARD LVCMOS33 [get_ports {an[0]}]

## ── Timing false paths for slow divided clock ─────────────────
set_false_path -from [get_clocks sys_clk_pin] -to [get_pins -hierarchical *clk_1hz*]
