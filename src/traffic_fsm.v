// =============================================================================
// traffic_fsm.v
// Main FSM: 8-state machine with priority override
//
// States:
//   NS_GREEN    → North-South green,  East-West red
//   NS_YELLOW   → North-South yellow, East-West red
//   ALL_RED_1   → All red (clearance between NS→EW)
//   EW_GREEN    → East-West green,  North-South red
//   EW_YELLOW   → East-West yellow, North-South red
//   ALL_RED_2   → All red (clearance between EW→NS)
//   PED_CROSS   → Pedestrian crossing phase
//   EMERGENCY   → All red + emergency corridor green
//
// Priority (highest → lowest):
//   1. Emergency vehicle (immediate preemption)
//   2. Pedestrian request (served after current phase)
//   3. Dense traffic extension (up to +10 s)
//   4. Normal timed cycle
// =============================================================================

`timescale 1ns / 1ps

module traffic_fsm (
    input  wire        clk,
    input  wire        rst_n,
    input  wire        tick_1hz,

    input  wire [3:0]  emergency,       // per-direction emergency sensors
    input  wire [3:0]  ped_req,         // pedestrian request buttons
    input  wire [3:0]  traffic_dense,   // traffic density flags

    output reg  [2:0]  ns_light,        // {R,Y,G} for North-South
    output reg  [2:0]  ew_light,        // {R,Y,G} for East-West
    output reg  [3:0]  ped_walk,        // pedestrian walk signals
    output reg  [3:0]  countdown,       // seconds remaining (BCD, 0-15)
    output reg  [2:0]  state_out,
    output reg         emergency_active
);

    // -------------------------------------------------------------------------
    // Light encoding  {Red, Yellow, Green}
    // -------------------------------------------------------------------------
    localparam RED    = 3'b100;
    localparam YELLOW = 3'b010;
    localparam GREEN  = 3'b001;

    // -------------------------------------------------------------------------
    // State encoding
    // -------------------------------------------------------------------------
    localparam [2:0]
        S_NS_GREEN  = 3'd0,
        S_NS_YELLOW = 3'd1,
        S_ALL_RED1  = 3'd2,
        S_EW_GREEN  = 3'd3,
        S_EW_YELLOW = 3'd4,
        S_ALL_RED2  = 3'd5,
        S_PED_CROSS = 3'd6,
        S_EMERGENCY = 3'd7;

    // -------------------------------------------------------------------------
    // Phase durations (seconds) — configurable via parameters
    // -------------------------------------------------------------------------
    parameter GREEN_TIME  = 4'd12;  // Normal green phase
    parameter DENSE_EXT   = 4'd5;   // Extension when traffic is dense
    parameter YELLOW_TIME = 4'd3;   // Yellow clearance
    parameter ALLRED_TIME = 4'd2;   // All-red intergreen
    parameter PED_TIME    = 4'd8;   // Pedestrian crossing window
    parameter EMG_TIME    = 4'd6;   // Emergency corridor hold

    // -------------------------------------------------------------------------
    // Registers
    // -------------------------------------------------------------------------
    reg [2:0]  state, next_state;
    reg [3:0]  timer;               // Counts seconds in current phase
    reg        timer_expired;
    reg        ped_pending;         // Latched pedestrian request
    reg        dense_ext_used;      // Prevent double-extension per phase
    reg [3:0]  emg_dir_latch;      // Latched emergency direction

    // -------------------------------------------------------------------------
    // Pedestrian request latch
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            ped_pending <= 1'b0;
        else if (|ped_req)
            ped_pending <= 1'b1;
        else if (state == S_PED_CROSS && timer_expired)
            ped_pending <= 1'b0;
    end

    // -------------------------------------------------------------------------
    // Emergency latch — capture which direction triggered
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            emg_dir_latch <= 4'b0000;
        else if (|emergency)
            emg_dir_latch <= emergency;
        else if (state == S_EMERGENCY && timer_expired)
            emg_dir_latch <= 4'b0000;
    end

    // -------------------------------------------------------------------------
    // Timer: counts down each second
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            timer         <= GREEN_TIME;
            timer_expired <= 1'b0;
            dense_ext_used <= 1'b0;
        end else if (tick_1hz) begin
            timer_expired <= 1'b0;

            if (timer == 4'd0) begin
                timer_expired <= 1'b1;
            end else begin
                // Dense traffic extension (only once per green phase)
                if (timer == 4'd1 && !dense_ext_used &&
                    ((state == S_NS_GREEN && |traffic_dense[1:0]) ||
                     (state == S_EW_GREEN && |traffic_dense[3:2]))) begin
                    timer         <= DENSE_EXT;
                    dense_ext_used <= 1'b1;
                end else begin
                    timer <= timer - 4'd1;
                end
            end
        end
    end

    // Expose remaining time as countdown
    always @(*) countdown = timer;

    // -------------------------------------------------------------------------
    // State register
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n)
            state <= S_NS_GREEN;
        else
            state <= next_state;
    end

    // -------------------------------------------------------------------------
    // Next-state logic
    // -------------------------------------------------------------------------
    always @(*) begin
        next_state = state;

        case (state)
            // ------------------------------------------------------------------
            S_NS_GREEN: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired)                  next_state = S_NS_YELLOW;
            end

            // ------------------------------------------------------------------
            S_NS_YELLOW: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired)                  next_state = S_ALL_RED1;
            end

            // ------------------------------------------------------------------
            S_ALL_RED1: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired) begin
                    if (ped_pending)                     next_state = S_PED_CROSS;
                    else                                 next_state = S_EW_GREEN;
                end
            end

            // ------------------------------------------------------------------
            S_EW_GREEN: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired)                  next_state = S_EW_YELLOW;
            end

            // ------------------------------------------------------------------
            S_EW_YELLOW: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired)                  next_state = S_ALL_RED2;
            end

            // ------------------------------------------------------------------
            S_ALL_RED2: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired) begin
                    if (ped_pending)                     next_state = S_PED_CROSS;
                    else                                 next_state = S_NS_GREEN;
                end
            end

            // ------------------------------------------------------------------
            S_PED_CROSS: begin
                if (|emergency)                          next_state = S_EMERGENCY;
                else if (timer_expired)                  next_state = S_NS_GREEN;
            end

            // ------------------------------------------------------------------
            S_EMERGENCY: begin
                // Hold until emergency clears AND timer expires
                if (!|emg_dir_latch && timer_expired)   next_state = S_ALL_RED1;
            end

            default: next_state = S_NS_GREEN;
        endcase
    end

    // -------------------------------------------------------------------------
    // Load new timer value on state transition
    // -------------------------------------------------------------------------
    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            dense_ext_used <= 1'b0;
        end else if (state != next_state) begin
            dense_ext_used <= 1'b0;  // Reset extension flag on state change
            case (next_state)
                S_NS_GREEN  : timer <= GREEN_TIME;
                S_NS_YELLOW : timer <= YELLOW_TIME;
                S_ALL_RED1  : timer <= ALLRED_TIME;
                S_EW_GREEN  : timer <= GREEN_TIME;
                S_EW_YELLOW : timer <= YELLOW_TIME;
                S_ALL_RED2  : timer <= ALLRED_TIME;
                S_PED_CROSS : timer <= PED_TIME;
                S_EMERGENCY : timer <= EMG_TIME;
                default     : timer <= GREEN_TIME;
            endcase
        end
    end

    // -------------------------------------------------------------------------
    // Output logic (Moore outputs)
    // -------------------------------------------------------------------------
    always @(*) begin
        // Defaults
        ns_light         = RED;
        ew_light         = RED;
        ped_walk         = 4'b0000;
        emergency_active = 1'b0;
        state_out        = state;

        case (state)
            S_NS_GREEN: begin
                ns_light = GREEN;
                ew_light = RED;
            end

            S_NS_YELLOW: begin
                ns_light = YELLOW;
                ew_light = RED;
            end

            S_ALL_RED1,
            S_ALL_RED2: begin
                ns_light = RED;
                ew_light = RED;
            end

            S_EW_GREEN: begin
                ns_light = RED;
                ew_light = GREEN;
            end

            S_EW_YELLOW: begin
                ns_light = RED;
                ew_light = YELLOW;
            end

            S_PED_CROSS: begin
                // All vehicle lights red during pedestrian phase
                ns_light = RED;
                ew_light = RED;
                ped_walk = 4'b1111;   // All crossings walk
            end

            S_EMERGENCY: begin
                // Emergency corridor: direction with sensor gets green,
                // all others red. Perpendicular directions stay red.
                emergency_active = 1'b1;
                ns_light = RED;
                ew_light = RED;
                // Grant green to the emergency axis
                if (emg_dir_latch[0] || emg_dir_latch[1])  // North or South
                    ns_light = GREEN;
                if (emg_dir_latch[2] || emg_dir_latch[3])  // East or West
                    ew_light = GREEN;
                // If both axes active simultaneously, keep all red (safety)
                if ((emg_dir_latch[0] || emg_dir_latch[1]) &&
                    (emg_dir_latch[2] || emg_dir_latch[3])) begin
                    ns_light = RED;
                    ew_light = RED;
                end
            end

            default: begin
                ns_light = RED;
                ew_light = RED;
            end
        endcase
    end

endmodule
