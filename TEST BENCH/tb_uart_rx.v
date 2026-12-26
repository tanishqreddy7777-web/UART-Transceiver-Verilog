`timescale 1ns / 1ps

module tb_uart_rx;

    reg clk;
    reg reset;
    reg rx;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;
    wire framing_error;

    reg [7:0] test_data;

    integer i;
    integer valid_count;
    integer error_count;

    // UART bit duration in nanoseconds
    localparam BIT_PERIOD = 104170;

    // Instantiate UART receiver
    uart_rx dut (
        .clk(clk),
        .reset(reset),
        .rx(rx),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .framing_error(framing_error)
    );

    // Generate 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Monitor received data
    always @(posedge clk) begin
        if (!reset) begin
            if (rx_valid) begin
                valid_count = valid_count + 1;

                if (rx_data !== test_data)
                    error_count = error_count + 1;
            end

            if (framing_error)
                error_count = error_count + 1;
        end
    end

    initial begin

        reset = 1;
        rx = 1;

        test_data = 8'h41;

        valid_count = 0;
        error_count = 0;

        #100;

        reset = 0;

        #137;

        // Send start bit
        rx = 0;

        #BIT_PERIOD;

        // Send eight data bits (LSB first)
        for (i = 0; i < 8; i = i + 1) begin

            rx = test_data[i];

            #BIT_PERIOD;

        end

        // Send stop bit
        rx = 1;

        #BIT_PERIOD;

        #100000;

        // Verify reception
        if (valid_count == 1 && error_count == 0)
            $display("PASS: Character A received correctly");
        else
            $display("FAIL: UART reception incorrect");

        $finish;

    end

endmodule