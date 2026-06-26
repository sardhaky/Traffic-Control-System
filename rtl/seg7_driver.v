// ============================================================
// seg7_driver.v
// Multiplexed 4-digit 7-segment display driver for Basys3
//
// Displays:
//   Digit 3 (left)  : current state number  (0–7)
//   Digit 2         : timer countdown value  (tens)
//   Digit 1         : timer countdown value  (units)
//   Digit 0 (right) : status flags  E/P/d/- 
//                     E = emergency, P = pedestrian walk
//                     d = dense active, - = normal
// ============================================================
`timescale 1ns / 1ps

module seg7_driver (
    input  wire       clk_500hz,
    input  wire       rst,
    input  wire [3:0] state,
    input  wire [4:0] timer,
    input  wire       emergency,
    input  wire       ped_walk,
    input  wire       dense_active,
    // Basys3 7-seg outputs
    output reg  [6:0] seg,      // active-low segments {g,f,e,d,c,b,a}
    output reg  [3:0] an        // active-low anode select
);

    reg [1:0] digit_sel;

    // rotate through 4 digits
    always @(posedge clk_500hz or posedge rst) begin
        if (rst) digit_sel <= 2'd0;
        else     digit_sel <= digit_sel + 2'd1;
    end

    // 7-segment patterns (active-low, segments: gfedcba)
    function [6:0] hex_to_seg;
        input [3:0] h;
        case (h)
            4'd0: hex_to_seg = 7'b100_0000;  // 0
            4'd1: hex_to_seg = 7'b111_1001;  // 1
            4'd2: hex_to_seg = 7'b010_0100;  // 2
            4'd3: hex_to_seg = 7'b011_0000;  // 3
            4'd4: hex_to_seg = 7'b001_1001;  // 4
            4'd5: hex_to_seg = 7'b001_0010;  // 5
            4'd6: hex_to_seg = 7'b000_0010;  // 6
            4'd7: hex_to_seg = 7'b111_1000;  // 7
            4'd8: hex_to_seg = 7'b000_0000;  // 8
            4'd9: hex_to_seg = 7'b001_0000;  // 9
            default: hex_to_seg = 7'b111_1111; // blank
        endcase
    endfunction

    // Status character patterns
    localparam [6:0]
        SEG_E    = 7'b000_0110,  // E  (emergency)
        SEG_P    = 7'b000_1100,  // P  (pedestrian walk)
        SEG_D    = 7'b010_0001,  // d  (dense)
        SEG_DASH = 7'b011_1111,  // -  (normal)
        SEG_BLK  = 7'b111_1111; // blank

    wire [3:0] timer_tens  = timer / 10;
    wire [3:0] timer_units = timer % 10;

    always @(*) begin
        case (digit_sel)
            2'd3: begin   // leftmost — state index
                an  = 4'b0111;
                seg = hex_to_seg(state);
            end
            2'd2: begin   // timer tens
                an  = 4'b1011;
                seg = (timer_tens == 0) ? SEG_BLK : hex_to_seg(timer_tens);
            end
            2'd1: begin   // timer units
                an  = 4'b1101;
                seg = hex_to_seg(timer_units);
            end
            2'd0: begin   // rightmost — status flag
                an = 4'b1110;
                if      (emergency)    seg = SEG_E;
                else if (ped_walk)     seg = SEG_P;
                else if (dense_active) seg = SEG_D;
                else                   seg = SEG_DASH;
            end
            default: begin
                an  = 4'b1111;
                seg = SEG_BLK;
            end
        endcase
    end

endmodule
