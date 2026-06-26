// ============================================================
// clk_divider.v
// Divides 100 MHz Basys3 clock down to 1 Hz for state timing
// and 500 Hz for display refresh.
// ============================================================
`timescale 1ns / 1ps

module clk_divider (
    input  wire clk_100mhz,
    input  wire rst,
    output reg  clk_1hz,
    output reg  clk_500hz
);

    // 1 Hz  : 100,000,000 / 2 = 50,000,000 counts
    // 500 Hz: 100,000,000 / (2*500) = 100,000 counts
    localparam CNT_1HZ   = 32'd49_999_999;
    localparam CNT_500HZ = 32'd99_999;

    reg [31:0] cnt_1hz   = 0;
    reg [31:0] cnt_500hz = 0;

    always @(posedge clk_100mhz or posedge rst) begin
        if (rst) begin
            cnt_1hz  <= 0;
            clk_1hz  <= 0;
        end else if (cnt_1hz == CNT_1HZ) begin
            cnt_1hz <= 0;
            clk_1hz <= ~clk_1hz;
        end else begin
            cnt_1hz <= cnt_1hz + 1;
        end
    end

    always @(posedge clk_100mhz or posedge rst) begin
        if (rst) begin
            cnt_500hz  <= 0;
            clk_500hz  <= 0;
        end else if (cnt_500hz == CNT_500HZ) begin
            cnt_500hz <= 0;
            clk_500hz <= ~clk_500hz;
        end else begin
            cnt_500hz <= cnt_500hz + 1;
        end
    end

endmodule
