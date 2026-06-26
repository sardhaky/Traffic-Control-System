// =============================================================================
// traffic_light_top.v
// FPGA Traffic Light Controller with Emergency Priority Override
// Target: Xilinx Artix-7 / Spartan-7 (Basys3 / Nexys A7)
// Clock: 100 MHz on-board oscillator
// Author: Generated for Vivado 2020.x+
// =============================================================================

`timescale 1ns / 1ps

module traffic_light_top (
    input  wire        clk,          // 100 MHz system clock
    input  wire        rst_n,        // Active-low reset (BTNC on Basys3)

    // Emergency vehicle sensors (active-high, one per road)
    input  wire [3:0]  emergency,    // [3]=West [2]=East [1]=South [0]=North

    // Pedestrian request buttons (one per crossing)
    input  wire [3:0]  ped_req,      // [3]=West [2]=East [1]=South [0]=North

    // Traffic density sensors (active-high = heavy traffic)
    input  wire [3:0]  traffic_dense,

    // RGB LED outputs — 3 bits per direction: {R,Y,G}
    // North
    output wire [2:0]  north_light,  // {Red, Yellow, Green}
    // South
    output wire [2:0]  south_light,
    // East
    output wire [2:0]  east_light,
    // West
    output wire [2:0]  west_light,

    // Pedestrian walk signals (active-high)
    output wire [3:0]  ped_walk,     // [3]=West [2]=East [1]=South [0]=North

    // 7-segment countdown display (seconds remaining in current phase)
    output wire [6:0]  seg,          // Cathode segments a-g
    output wire [3:0]  an,           // Digit anodes (active-low)

    // Debug / status LEDs
    output wire        emergency_active,  // Lit when priority override is active
    output wire [2:0]  state_dbg         // Current FSM state on 3 LEDs
);

    // -------------------------------------------------------------------------
    // Clock divider: 100 MHz → 1 Hz tick
    // -------------------------------------------------------------------------
    wire tick_1hz;

    clk_divider #(
        .CLK_FREQ_HZ (100_000_000),
        .TICK_FREQ_HZ(1)
    ) u_clk_div (
        .clk   (clk),
        .rst_n (rst_n),
        .tick  (tick_1hz)
    );

    // -------------------------------------------------------------------------
    // Traffic Light FSM
    // -------------------------------------------------------------------------
    wire [2:0]  ns_light, ew_light;
    wire [3:0]  ped_walk_raw;
    wire [3:0]  countdown;
    wire [2:0]  fsm_state;
    wire        emg_active;

    traffic_fsm u_fsm (
        .clk             (clk),
        .rst_n           (rst_n),
        .tick_1hz        (tick_1hz),
        .emergency       (emergency),
        .ped_req         (ped_req),
        .traffic_dense   (traffic_dense),
        .ns_light        (ns_light),      // North-South shared signal
        .ew_light        (ew_light),      // East-West shared signal
        .ped_walk        (ped_walk_raw),
        .countdown       (countdown),
        .state_out       (fsm_state),
        .emergency_active(emg_active)
    );

    // North and South share the same phase
    assign north_light = ns_light;
    assign south_light = ns_light;
    // East and West share the opposite phase
    assign east_light  = ew_light;
    assign west_light  = ew_light;

    assign ped_walk        = ped_walk_raw;
    assign emergency_active = emg_active;
    assign state_dbg       = fsm_state;

    // -------------------------------------------------------------------------
    // 7-Segment Display: show countdown seconds (0-99)
    // -------------------------------------------------------------------------
    seg7_display u_seg7 (
        .clk      (clk),
        .rst_n    (rst_n),
        .value    ({4'b0000, countdown}),  // extend to 8-bit BCD
        .seg      (seg),
        .an       (an)
    );

endmodule
