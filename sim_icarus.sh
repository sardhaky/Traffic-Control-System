#!/usr/bin/env bash
# =============================================================================
# sim_icarus.sh
# Quick functional verification with Icarus Verilog + GTKWave
# Use this to verify logic before opening Vivado
# =============================================================================

set -e

SRC=src
SIM=sim
OUT=icarus_out

mkdir -p $OUT

echo ">>> Compiling RTL..."
iverilog -g2012 \
    -o $OUT/traffic_sim \
    $SRC/clk_divider.v \
    $SRC/traffic_fsm.v \
    $SRC/seg7_display.v \
    $SRC/traffic_light_top.v \
    $SIM/tb_traffic_light.v

echo ">>> Running simulation..."
vvp $OUT/traffic_sim | tee $OUT/sim_log.txt

echo ">>> Opening waveform..."
if command -v gtkwave &>/dev/null; then
    gtkwave traffic_light.vcd &
else
    echo "    GTKWave not found — VCD saved to traffic_light.vcd"
fi

echo ">>> Done. Results in $OUT/sim_log.txt"
