`timescale 1ns / 1ps

module tb_baud_generator;

    reg clk;
    reg reset;
    reg enable;

    wire baud_tick;

    // Instantiate the Design Under Test
    baud_generator dut (
        .clk(clk),
        .reset(reset),
        .enable(enable),
        .baud_tick(baud_tick)
    );

    // Generate 100 MHz clock
    initial clk = 0;

    always #5 clk = ~clk;

    // Generate test inputs
    initial begin

        reset = 1;
        enable = 0;

        #100;

        reset = 0;
        enable = 1;

        #500000;

        enable = 0;

        #100;

        $finish;

    end

endmodule