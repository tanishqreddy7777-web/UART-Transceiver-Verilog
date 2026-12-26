`timescale 1ns / 1ps

module baud_generator #(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire reset,
    input wire enable,
    output reg baud_tick
);

    localparam CLKS_PER_BIT =
        (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    localparam COUNTER_WIDTH =
        (CLKS_PER_BIT > 1) ? $clog2(CLKS_PER_BIT) : 1;

    reg [COUNTER_WIDTH-1:0] counter;

    always @(posedge clk) begin
        if (reset || !enable) begin
            counter   <= 0;
            baud_tick <= 0;
        end
        else if (counter == CLKS_PER_BIT - 1) begin
            counter   <= 0;
            baud_tick <= 1;
        end
        else begin
            counter   <= counter + 1;
            baud_tick <= 0;
        end
    end

endmodule