`timescale 1ns / 1ps

module uart_tx #(
    parameter CLK_FREQ  = 100_000_000,
    parameter BAUD_RATE = 9600
)(
    input wire clk,
    input wire reset,
    input wire tx_start,
    input wire [7:0] tx_data,
    output reg tx,
    output wire tx_busy
);

    // FSM states
    localparam IDLE  = 2'b00;
    localparam START = 2'b01;
    localparam DATA  = 2'b10;
    localparam STOP  = 2'b11;

    reg [1:0] state;
    reg [7:0] data_reg;
    reg [2:0] bit_index;

    wire baud_tick;
    wire timer_enable;

    assign tx_busy = (state != IDLE);

    assign timer_enable = (state == IDLE) ? tx_start :
                          !(state == STOP && baud_tick);

    // Instantiate existing baud generator
    baud_generator #(
        .CLK_FREQ(CLK_FREQ),
        .BAUD_RATE(BAUD_RATE)
    ) baud_inst (
        .clk(clk),
        .reset(reset),
        .enable(timer_enable),
        .baud_tick(baud_tick)
    );

    // UART transmitter FSM
    always @(posedge clk) begin

        if (reset) begin
            state     <= IDLE;
            tx        <= 1'b1;
            data_reg  <= 0;
            bit_index <= 0;
        end

        else begin

            case (state)

                IDLE: begin
                    tx <= 1'b1;

                    if (tx_start) begin
                        data_reg  <= tx_data;
                        bit_index <= 0;
                        tx        <= 1'b0;
                        state     <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx    <= data_reg[0];
                        state <= DATA;
                    end
                end

                DATA: begin
                    if (baud_tick) begin

                        if (bit_index == 7) begin
                            tx    <= 1'b1;
                            state <= STOP;
                        end

                        else begin
                            bit_index <= bit_index + 1;
                            tx <= data_reg[bit_index + 1];
                        end

                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx    <= 1'b1;
                        state <= IDLE;
                    end
                end

                default: begin
                    state <= IDLE;
                    tx    <= 1'b1;
                end

            endcase

        end

    end

endmodule