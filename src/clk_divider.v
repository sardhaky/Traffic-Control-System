// =============================================================================
// clk_divider.v
// Parameterised clock divider — produces a single-cycle pulse at TICK_FREQ_HZ
// =============================================================================

`timescale 1ns / 1ps

module clk_divider #(
    parameter CLK_FREQ_HZ  = 100_000_000,
    parameter TICK_FREQ_HZ = 1
)(
    input  wire clk,
    input  wire rst_n,
    output reg  tick
);

    localparam integer COUNTS = CLK_FREQ_HZ / TICK_FREQ_HZ - 1;

    reg [$clog2(COUNTS)-1:0] counter;

    always @(posedge clk or negedge rst_n) begin
        if (!rst_n) begin
            counter <= 0;
            tick    <= 1'b0;
        end else begin
            tick <= 1'b0;
            if (counter == COUNTS) begin
                counter <= 0;
                tick    <= 1'b1;
            end else begin
                counter <= counter + 1;
            end
        end
    end

endmodule
