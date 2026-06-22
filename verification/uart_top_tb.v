`timescale 1ns / 1ps

module uart_top_tb;

    reg clk;
    reg reset;
    reg we;
    reg [7:0] tx_data;
    wire tx;
    wire tx_busy;
    wire [7:0] rx_data;
    wire rx_done;

    uart_top uut (
        .clk(clk),
        .reset(reset),
        .we(we),
        .tx_data(tx_data),
        .tx(tx),
        .tx_busy(tx_busy),
        .rx_data(rx_data),
        .rx_done(rx_done)
    );

    initial begin
        clk = 0;
        forever #5 clk = ~clk; // 100 MHz clock
    end

    initial begin
        $dumpfile("uart_top_tb.vcd");
        $dumpvars(0, uart_top_tb);

        reset = 1;
        we = 0;
        tx_data = 8'h00;

        #100;
        reset = 0;
        #100;

        send_byte(8'hA5); // 10100101
        #1500000;
        send_byte(8'h3C); // 00111100
        #1500000;

        $finish;
    end

    task send_byte(input [7:0] byte);
    begin
        @(posedge clk);
        while (tx_busy) @(posedge clk);
        tx_data <= byte;
        we <= 1;
        @(posedge clk);
        we <= 0;
    end
    endtask

endmodule

