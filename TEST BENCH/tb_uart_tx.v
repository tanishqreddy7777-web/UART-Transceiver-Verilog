`timescale 1ns / 1ps

module tb_uart_tx;

    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] tx_data;

    wire tx;
    wire tx_busy;

    // Instantiate UART transmitter
    uart_tx dut (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy)
    );

    // Generate 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    initial begin

        reset    = 1;
        tx_start = 0;
        tx_data  = 8'h00;

        #100;

        reset = 0;

        // Transmit character A
        tx_data  = 8'h41;
        tx_start = 1;

        #10;

        tx_start = 0;

        // Wait for transmission to complete
        #1200000;

        $finish;

    end

endmodule