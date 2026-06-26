// ============================================================
// traffic_light_fsm.v
//
// Moore FSM — 8 states, two intersections (NS / EW)
//
// Priority hierarchy (highest → lowest):
//   1. EMERGENCY  – all red, hold until clear
//   2. PEDESTRIAN – dedicated ped crossing phase
//   3. DENSE      – extend green for congested direction
//   4. NORMAL     – standard timed cycle
//
// Inputs
//   clk_1hz      : 1 Hz tick (each tick = 1 second)
//   rst          : synchronous reset
//   emergency    : 1 = emergency vehicle detected
//   ped_req      : 1 = pedestrian button pressed
//   dense_ns     : 1 = NS direction congested
//   dense_ew     : 1 = EW direction congested
//
// Outputs  (2-bit per colour per road: {NS, EW})
//   red[1:0], yellow[1:0], green[1:0]
//   ped_walk     : pedestrian walk signal
//   state_out    : current state (for 7-seg display)
// ============================================================
`timescale 1ns / 1ps

module traffic_light_fsm (
    input  wire       clk_1hz,
    input  wire       rst,
    // priority inputs
    input  wire       emergency,
    input  wire       ped_req,
    input  wire       dense_ns,
    input  wire       dense_ew,
    // light outputs  [1]=NS  [0]=EW
    output reg  [1:0] red,
    output reg  [1:0] yellow,
    output reg  [1:0] green,
    output reg        ped_walk,
    output reg  [3:0] state_out,
    output wire [4:0] timer_out    // expose timer for display
);

    assign timer_out = timer;

    // ----------------------------------------------------------
    // State encoding
    // ----------------------------------------------------------
    localparam [3:0]
        S_EMERGENCY  = 4'd0,   // all red, emergency hold
        S_NS_GREEN   = 4'd1,   // NS green  / EW red
        S_NS_YELLOW  = 4'd2,   // NS yellow / EW red
        S_NS_DENSE   = 4'd3,   // NS extra-green (dense traffic)
        S_EW_GREEN   = 4'd4,   // EW green  / NS red
        S_EW_YELLOW  = 4'd5,   // EW yellow / NS red
        S_EW_DENSE   = 4'd6,   // EW extra-green (dense traffic)
        S_PEDESTRIAN = 4'd7;   // all red, ped walk

    // ----------------------------------------------------------
    // Timer durations (seconds)
    // ----------------------------------------------------------
    localparam [4:0]
        T_GREEN  = 5'd10,   // normal green duration
        T_YELLOW = 5'd3,    // yellow duration
        T_DENSE  = 5'd5,    // extra green for dense traffic
        T_PED    = 5'd8;    // pedestrian crossing time

    // ----------------------------------------------------------
    // Registers
    // ----------------------------------------------------------
    reg [3:0] state, next_state;
    reg [4:0] timer;
    reg       ped_pending;    // latch ped request until served

    // ----------------------------------------------------------
    // Pedestrian request latch
    // ----------------------------------------------------------
    always @(posedge clk_1hz or posedge rst) begin
        if (rst)
            ped_pending <= 1'b0;
        else if (state == S_PEDESTRIAN)
            ped_pending <= 1'b0;          // cleared once served
        else if (ped_req)
            ped_pending <= 1'b1;
    end

    // ----------------------------------------------------------
    // State register + timer
    // ----------------------------------------------------------
    always @(posedge clk_1hz or posedge rst) begin
        if (rst) begin
            state <= S_NS_GREEN;
            timer <= T_GREEN;
        end else begin
            // emergency can pre-empt at any time
            if (emergency && state != S_EMERGENCY) begin
                state <= S_EMERGENCY;
                timer <= 5'd0;
            end else if (timer == 5'd0) begin
                state <= next_state;
                // load timer for the incoming state
                case (next_state)
                    S_NS_GREEN:   timer <= T_GREEN;
                    S_NS_YELLOW:  timer <= T_YELLOW;
                    S_NS_DENSE:   timer <= T_DENSE;
                    S_EW_GREEN:   timer <= T_GREEN;
                    S_EW_YELLOW:  timer <= T_YELLOW;
                    S_EW_DENSE:   timer <= T_DENSE;
                    S_PEDESTRIAN: timer <= T_PED;
                    S_EMERGENCY:  timer <= 5'd0;    // hold until clear
                    default:      timer <= T_GREEN;
                endcase
            end else begin
                timer <= timer - 5'd1;
            end
        end
    end

    // ----------------------------------------------------------
    // Next-state logic
    // ----------------------------------------------------------
    always @(*) begin
        next_state = state;   // default: stay
        case (state)

            S_EMERGENCY: begin
                // leave only when emergency is cleared
                if (!emergency)
                    next_state = S_NS_GREEN;
            end

            S_NS_GREEN: begin
                if (timer == 5'd0) begin
                    if (dense_ns)
                        next_state = S_NS_DENSE;
                    else
                        next_state = S_NS_YELLOW;
                end
            end

            S_NS_DENSE: begin
                if (timer == 5'd0)
                    next_state = S_NS_YELLOW;
            end

            S_NS_YELLOW: begin
                if (timer == 5'd0) begin
                    if (ped_pending)
                        next_state = S_PEDESTRIAN;
                    else
                        next_state = S_EW_GREEN;
                end
            end

            S_EW_GREEN: begin
                if (timer == 5'd0) begin
                    if (dense_ew)
                        next_state = S_EW_DENSE;
                    else
                        next_state = S_EW_YELLOW;
                end
            end

            S_EW_DENSE: begin
                if (timer == 5'd0)
                    next_state = S_EW_YELLOW;
            end

            S_EW_YELLOW: begin
                if (timer == 5'd0) begin
                    if (ped_pending)
                        next_state = S_PEDESTRIAN;
                    else
                        next_state = S_NS_GREEN;
                end
            end

            S_PEDESTRIAN: begin
                if (timer == 5'd0)
                    next_state = S_NS_GREEN;
            end

            default: next_state = S_NS_GREEN;
        endcase
    end

    // ----------------------------------------------------------
    // Output logic (Moore — outputs depend only on state)
    // [1] = NS   [0] = EW
    // ----------------------------------------------------------
    always @(*) begin
        // defaults
        red      = 2'b11;
        yellow   = 2'b00;
        green    = 2'b00;
        ped_walk = 1'b0;
        state_out = state;

        case (state)
            S_EMERGENCY: begin
                red    = 2'b11;   // all red
                yellow = 2'b00;
                green  = 2'b00;
            end

            S_NS_GREEN: begin
                green[1] = 1'b1;  // NS green
                red[1]   = 1'b0;
                red[0]   = 1'b1;  // EW red
            end

            S_NS_DENSE: begin     // same as NS_GREEN visually
                green[1] = 1'b1;
                red[1]   = 1'b0;
                red[0]   = 1'b1;
            end

            S_NS_YELLOW: begin
                yellow[1] = 1'b1; // NS yellow
                red[1]    = 1'b0;
                red[0]    = 1'b1; // EW red
            end

            S_EW_GREEN: begin
                green[0] = 1'b1;  // EW green
                red[0]   = 1'b0;
                red[1]   = 1'b1;  // NS red
            end

            S_EW_DENSE: begin
                green[0] = 1'b1;
                red[0]   = 1'b0;
                red[1]   = 1'b1;
            end

            S_EW_YELLOW: begin
                yellow[0] = 1'b1; // EW yellow
                red[0]    = 1'b0;
                red[1]    = 1'b1; // NS red
            end

            S_PEDESTRIAN: begin
                red      = 2'b11; // all red
                ped_walk = 1'b1;  // walk signal
            end

            default: red = 2'b11;
        endcase
    end

endmodule
