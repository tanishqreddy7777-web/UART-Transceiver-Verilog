`timescale 1ns / 1ps

module tb_uart_top;

    reg clk;
    reg reset;
    reg tx_start;
    reg [7:0] tx_data;

    wire serial_line;
    wire tx_busy;

    wire [7:0] rx_data;
    wire rx_valid;
    wire rx_busy;
    wire framing_error;

    reg [7:0] expected [0:4];

    integer received_count;
    integer error_count;
    integer i;

    // Instantiate complete UART
    uart_top dut (
        .clk(clk),
        .reset(reset),
        .tx_start(tx_start),
        .tx_data(tx_data),

        .tx(serial_line),
        .rx(serial_line),

        .tx_busy(tx_busy),
        .rx_data(rx_data),
        .rx_valid(rx_valid),
        .rx_busy(rx_busy),
        .framing_error(framing_error)
    );

    // Generate 100 MHz clock
    initial clk = 0;
    always #5 clk = ~clk;

    // Task to transmit one byte
    task send_byte;
        input [7:0] data;

        begin

            wait (tx_busy == 0);

            @(negedge clk);

            tx_data  = data;
            tx_start = 1;

            @(negedge clk);

            tx_start = 0;

            wait (tx_busy == 0);

        end

    endtask

    // Monitor received bytes
    always @(posedge clk) begin

        if (!reset) begin

            if (rx_valid) begin

                if (received_count < 5) begin

                    if (rx_data === expected[received_count])
                        $display("PASS: Received %02h", rx_data);

                    else begin
                        $display("FAIL: Data mismatch");
                        error_count = error_count + 1;
                    end

                end

                else begin
                    error_count = error_count + 1;
                end

                received_count = received_count + 1;

            end

            if (framing_error) begin
                $display("FAIL: Framing error");
                error_count = error_count + 1;
            end

        end

    end

    // Main test sequence
    initial begin

        reset    = 1;
        tx_start = 0;
        tx_data  = 0;

        received_count = 0;
        error_count    = 0;

        expected[0] = 8'h41;
        expected[1] = 8'h42;
        expected[2] = 8'h55;
        expected[3] = 8'h00;
        expected[4] = 8'hFF;

        #100;

        reset = 0;

        // Transmit all five bytes
        for (i = 0; i < 5; i = i + 1) begin
            send_byte(expected[i]);
        end

        #100000;

        if (received_count == 5 && error_count == 0)
            $display("PASS: ALL UART LOOPBACK TESTS PASSED");

        else
            $display("FAIL: UART LOOPBACK TEST FAILED");

        $finish;

    end

    // Simulation timeout
    initial begin
        #10000000;
        $display("FAIL: Simulation timeout");
        $finish;
    end

endmodule