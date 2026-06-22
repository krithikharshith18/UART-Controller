module uart_tx (
    input wire clk,
    input wire reset,
    input wire we,
    input wire [7:0] data,
    output reg tx,
    output reg busy
);

    parameter CLK_FREQ = 100_000_000;
    parameter BAUD_RATE = 9600;

    localparam BAUD_TICK = CLK_FREQ / BAUD_RATE;
    
    // States
    localparam [1:0] IDLE  = 2'b00,
                     START = 2'b01,
                     DATA  = 2'b10,
                     STOP  = 2'b11;

    reg [1:0] state = IDLE;
    reg [13:0] baud_cnt = 0;      
    reg baud_tick = 0;
    
    reg [7:0] data_reg = 8'b0;    // Latch data to send
    reg [3:0] bit_index = 0;      // 4 bits to count 0-7

    // Baud rate generator
    always @(posedge clk) begin
        if (reset) begin
            baud_cnt <= 0;
            baud_tick <= 0;
        end else begin
            if (baud_cnt == BAUD_TICK - 1) begin
                baud_cnt <= 0;
                baud_tick <= 1;
            end else begin
                baud_cnt <= baud_cnt + 1;
                baud_tick <= 0;
            end
        end
    end

    // Main FSM
    always @(posedge clk) begin
        if (reset) begin
            state <= IDLE;
            tx <= 1'b1;
            busy <= 0;
            data_reg <= 8'b0;
            bit_index <= 0;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1'b1;  // Idle line is HIGH
                    busy <= 0;
                    bit_index <= 0;
                    if (we) begin
                        data_reg <= data;
                        busy <= 1;
                        state <= START;
                    end
                end

                START: begin
                    if (baud_tick) begin
                        tx <= 1'b0;   // Start bit = 0
                        state <= DATA;
                        bit_index <= 0;
                    end
                end

                DATA: begin
                    if (baud_tick) begin
                        tx <= data_reg[bit_index];
                        if (bit_index == 7) begin
                            state <= STOP;
                        end else begin
                            bit_index <= bit_index + 1;
                        end
                    end
                end

                STOP: begin
                    if (baud_tick) begin
                        tx <= 1'b1;   // Stop bit = 1
                        state <= IDLE;
                        busy <= 0;
                    end
                end

                default: state <= IDLE;
            endcase
        end
    end

endmodule
