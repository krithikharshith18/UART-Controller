module uart_top (
    input wire clk,
    input wire reset,
    input wire we,
    input wire [7:0] tx_data,
    output wire tx,
    output wire tx_busy,
    output wire [7:0] rx_data,
    output wire rx_done
);

    wire internal_tx;

    uart_tx tx_inst (
        .clk(clk),
        .reset(reset),
        .we(we),
        .data(tx_data),
        .tx(internal_tx),
        .busy(tx_busy)
    );

    uart_rx rx_inst (
        .clk(clk),
        .reset(reset),
        .rx(internal_tx),  // LOOPBACK connection!
        .data_out(rx_data),
        .rx_done(rx_done)
    );

    assign tx = internal_tx; // external visibility if needed

endmodule

