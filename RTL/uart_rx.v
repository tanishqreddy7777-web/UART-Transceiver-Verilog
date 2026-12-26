`timescale 1ns / 1ps

module uart_rx #(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire reset,
    input wire rx,

    output reg [7:0] rx_data,
    output reg rx_valid,
    output wire rx_busy,
    output reg framing_error
);

    // Timing parameters
    localparam CLKS_PER_BIT =
        (CLK_FREQ + BAUD_RATE/2) / BAUD_RATE;

    localparam HALF_CLKS = CLKS_PER_BIT / 2;

    localparam COUNTER_WIDTH =
        (CLKS_PER_BIT > 1) ? $clog2(CLKS_PER_BIT) : 1;

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    // Internal registers
    reg [1:0] state;
    reg [COUNTER_WIDTH-1:0] counter;
    reg [2:0] bit_index;
    reg [7:0] data_reg;

    // Two-stage synchronizer
    (* ASYNC_REG = "TRUE" *) reg rx_meta;
    (* ASYNC_REG = "TRUE" *) reg rx_sync;

    assign rx_busy = (state != IDLE);

    // Synchronize asynchronous RX input
    always @(posedge clk) begin
        if (reset) begin
            rx_meta <= 1'b1;
            rx_sync <= 1'b1;
        end
        else begin
            rx_meta <= rx;
            rx_sync <= rx_meta;
        end
    end

    // UART receiver FSM
    always @(posedge clk) begin

        if (reset) begin
            state         <= IDLE;
            counter       <= 0;
            bit_index     <= 0;
            data_reg      <= 0;
            rx_data       <= 0;
            rx_valid      <= 0;
            framing_error <= 0;
        end

        else begin

            rx_valid      <= 0;
            framing_error <= 0;

            case (state)

                IDLE: begin
                    counter   <= 0;
                    bit_index <= 0;

                    if (rx_sync == 1'b0) begin
                        state <= START;
                    end
                end

                START: begin

                    if (counter == HALF_CLKS - 1) begin
                        counter <= 0;

                        if (rx_sync == 1'b0) begin
                            state <= DATA;
                        end
                        else begin
                            state <= IDLE;
                        end
                    end

                    else begin
                        counter <= counter + 1;
                    end
                end

                DATA: begin

                    if (counter == CLKS_PER_BIT - 1) begin

                        counter <= 0;

                        data_reg[bit_index] <= rx_sync;

                        if (bit_index == 7) begin
                            state <= STOP;
                        end
                        else begin
                            bit_index <= bit_index + 1;
                        end

                    end

                    else begin
                        counter <= counter + 1;
                    end
                end

                STOP: begin

                    if (counter == CLKS_PER_BIT - 1) begin

                        counter <= 0;

                        if (rx_sync == 1'b1) begin
                            rx_data  <= data_reg;
                            rx_valid <= 1'b1;
                        end

                        else begin
                            framing_error <= 1'b1;
                        end

                        state <= IDLE;

                    end

                    else begin
                        counter <= counter + 1;
                    end
                end

                default: begin
                    state   <= IDLE;
                    counter <= 0;
                end

            endcase

        end

    end

endmodule