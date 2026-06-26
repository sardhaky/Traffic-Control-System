// ============================================================
// traffic_light_top.v
// Top-level wrapper for Basys3 / Artix-7
//
// Pin map (see traffic_light.xdc):
//   CLK100MHZ  → W5
//   sw[0]      → emergency
//   sw[1]      → ped_req
//   sw[2]      → dense_ns
//   sw[3]      → dense_ew
//   btnC       → rst
//
//   LED outputs (active-high):
//   led[5:4]   → NS red / yellow / green split across
//   led[7]     → NS_RED,  led[6] → NS_YELLOW, led[5] → NS_GREEN
//   led[4]     → EW_RED,  led[3] → EW_YELLOW, led[2] → EW_GREEN
//   led[1]     → ped_walk
//   led[0]     → emergency indicator
// ============================================================
`timescale 1ns / 1ps

module traffic_light_top (
    input  wire        CLK100MHZ,
    input  wire        btnC,         // reset
    input  wire [3:0]  sw,           // [0]=emerg [1]=ped [2]=dense_ns [3]=dense_ew
    output wire [7:0]  led,
    output wire [6:0]  seg,
    output wire        dp,
    output wire [3:0]  an
);

    // ----------------------------------------------------------
    // Internal wires
    // ----------------------------------------------------------
    wire clk_1hz, clk_500hz;
    wire [1:0] red, yellow, green;
    wire ped_walk;
    wire [3:0] state_out;

    // push-button debounce (simple sync for sim; add proper debouncer for HW)
    wire rst       = btnC;
    wire emergency = sw[0];
    wire ped_req   = sw[1];
    wire dense_ns  = sw[2];
    wire dense_ew  = sw[3];

    // dense_active for display: true if NS or EW dense switch asserted
    wire dense_active = dense_ns | dense_ew;

    // ----------------------------------------------------------
    // Clock divider
    // ----------------------------------------------------------
    clk_divider u_clk (
        .clk_100mhz (CLK100MHZ),
        .rst        (rst),
        .clk_1hz    (clk_1hz),
        .clk_500hz  (clk_500hz)
    );

    // ----------------------------------------------------------
    // FSM
    // ----------------------------------------------------------
    // Expose timer for display — tap internal register via a small
    // passthrough module trick: we add a timer_out port to the FSM.
    wire [4:0] timer_out;

    traffic_light_fsm u_fsm (
        .clk_1hz   (clk_1hz),
        .rst       (rst),
        .emergency (emergency),
        .ped_req   (ped_req),
        .dense_ns  (dense_ns),
        .dense_ew  (dense_ew),
        .red       (red),
        .yellow    (yellow),
        .green     (green),
        .ped_walk  (ped_walk),
        .state_out (state_out),
        .timer_out (timer_out)
    );

    // ----------------------------------------------------------
    // LED mapping
    //   [7] NS_RED   [6] NS_YELLOW  [5] NS_GREEN
    //   [4] EW_RED   [3] EW_YELLOW  [2] EW_GREEN
    //   [1] PED_WALK [0] EMERGENCY
    // ----------------------------------------------------------
    assign led[7] = red[1];
    assign led[6] = yellow[1];
    assign led[5] = green[1];
    assign led[4] = red[0];
    assign led[3] = yellow[0];
    assign led[2] = green[0];
    assign led[1] = ped_walk;
    assign led[0] = emergency;

    // ----------------------------------------------------------
    // 7-segment display
    // ----------------------------------------------------------
    assign dp = 1'b1;   // decimal point off

    seg7_driver u_seg (
        .clk_500hz   (clk_500hz),
        .rst         (rst),
        .state       (state_out),
        .timer       (timer_out),
        .emergency   (emergency),
        .ped_walk    (ped_walk),
        .dense_active(dense_active),
        .seg         (seg),
        .an          (an)
    );

endmodule
