// =============================================================================
// seg7_display.v
// Multiplexed 4-digit 7-segment display — shows countdown in seconds
// Segments: {a,b,c,d,e,f,g} — active LOW cathodes on Basys3
// Anodes: active LOW on Basys3
// =============================================================================

`timescale 1ns / 1ps

module seg7_display (
    input  wire        clk,
    input  wire        rst_n,
    input  wire [7:0]  value,    // 8-bit binary value 0-99
    output reg  [6:0]  seg,      // cathode segments {a,b,c,d,e,f,g}
    output reg  [3:0]  an        // digit anodes (active-low)
);

    // -------------------------------------------------------------------------
    // Refresh clock: ~1 kHz multiplexing rate
    // -------------------------------------------------------------------------
    reg [16:0] refresh_counter;
    wire [1:0] digit_sel = refresh_counter[16:15];  // 2-bit selector

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) refresh_counter <= 0;
        else        refresh_counter <= refresh_counter + 1;
    end

    // -------------------------------------------------------------------------
    // BCD conversion (binary → two BCD digits)
    // -------------------------------------------------------------------------
    wire [3:0] tens  = (value >= 8'd90) ? 4'd9 :
                       (value >= 8'd80) ? 4'd8 :
                       (value >= 8'd70) ? 4'd7 :
                       (value >= 8'd60) ? 4'd6 :
                       (value >= 8'd50) ? 4'd5 :
                       (value >= 8'd40) ? 4'd4 :
                       (value >= 8'd30) ? 4'd3 :
                       (value >= 8'd20) ? 4'd2 :
                       (value >= 8'd10) ? 4'd1 : 4'd0;

    wire [3:0] ones  = value - (tens * 8'd10);

    // -------------------------------------------------------------------------
    // Digit mux
    // -------------------------------------------------------------------------
    reg [3:0] digit_bcd;

    always @(*) begin
        case (digit_sel)
            2'b00: begin an = 4'b1110; digit_bcd = ones;  end  // Rightmost digit
            2'b01: begin an = 4'b1101; digit_bcd = tens;  end  // Second digit
            2'b10: begin an = 4'b1011; digit_bcd = 4'd0;  end  // Unused (blank)
            2'b11: begin an = 4'b0111; digit_bcd = 4'd0;  end  // Unused (blank)
            default: begin an = 4'b1111; digit_bcd = 4'd0; end
        endcase
    end

    // -------------------------------------------------------------------------
    // BCD → 7-segment decoder
    // Segment order: {g, f, e, d, c, b, a}  (active low → invert at output)
    // -------------------------------------------------------------------------
    reg [6:0] seg_active_high;

    always @(*) begin
        case (digit_bcd)
            //                  gfedcba
            4'd0: seg_active_high = 7'b0111111;
            4'd1: seg_active_high = 7'b0000110;
            4'd2: seg_active_high = 7'b1011011;
            4'd3: seg_active_high = 7'b1001111;
            4'd4: seg_active_high = 7'b1100110;
            4'd5: seg_active_high = 7'b1101101;
            4'd6: seg_active_high = 7'b1111101;
            4'd7: seg_active_high = 7'b0000111;
            4'd8: seg_active_high = 7'b1111111;
            4'd9: seg_active_high = 7'b1101111;
            default: seg_active_high = 7'b0000000; // blank
        endcase
    end

    // Basys3 cathodes are active-low
    always @(*) seg = ~seg_active_high;

endmodule
