module uart_rx (
    input wire clk,
    input wire reset,
    input wire rx,
    output reg [7:0] data_out,
    output reg rx_done
);

    parameter CLK_FREQ = 100_000_000;
    parameter BAUD_RATE = 9600;

    localparam BAUD_TICK = CLK_FREQ / BAUD_RATE;

    localparam IDLE = 3'b000,
               START = 3'b001,
               DATA = 3'b010,
               STOP = 3'b011,
               DONE = 3'b100;

    reg [2:0] state = IDLE;
    reg [13:0] clk_cnt = 0;
    reg [3:0] bit_index = 0;
    reg [7:0] data_buf = 0;
    reg rx_sync = 1;

    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            clk_cnt <= 0;
            bit_index <= 0;
            data_buf <= 0;
            data_out <= 0;
            rx_done <= 0;
            rx_sync <= 1;
        end else begin
            rx_sync <= rx;  // Synchronize rx input
            rx_done <= 0;   

            case (state)
                IDLE: begin
                    if (!rx_sync) begin   // Detected start bit
                        clk_cnt <= 0;
                        state <= START;
                    end
                end

                START: begin
                    if (clk_cnt == (BAUD_TICK/2)) begin
                        if (!rx_sync) begin
                            clk_cnt <= 0;
                            bit_index <= 0;
                            state <= DATA;
                        end else begin
                            state <= IDLE;  // False start bit
                        end
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                DATA: begin
                    if (clk_cnt == BAUD_TICK) begin
                        clk_cnt <= 0;
                        data_buf[bit_index] <= rx_sync;
                        if (bit_index == 7)
                            state <= STOP;
                        else
                            bit_index <= bit_index + 1;
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                STOP: begin
                    if (clk_cnt == BAUD_TICK) begin
                        if (rx_sync) begin
                            data_out <= data_buf;
                            rx_done <= 1;
                        end
                        state <= IDLE;
                        clk_cnt <= 0;
                    end else begin
                        clk_cnt <= clk_cnt + 1;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule

