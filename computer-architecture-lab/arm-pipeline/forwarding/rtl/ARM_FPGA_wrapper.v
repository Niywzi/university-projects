`timescale 1ns/1ps
module ARM_FPGA_wrapper #(
    parameter KEY_ACTIVE_LOW = 1,
    parameter DEBNC_CLOCKS = 500000
)(
    input clk,
    input rst
);
    // clk: external 50 MHz; rst: physical key1 pin G14.
    (* ASYNC_REG = "TRUE" *) reg key_meta = KEY_ACTIVE_LOW;
    (* ASYNC_REG = "TRUE" *) reg key_sync = KEY_ACTIVE_LOW;
    wire [0:0] clean_key;
    wire cpu_reset;
    wire button_reset;
    (* ASYNC_REG = "TRUE" *) reg [1:0] reset_sync = 2'b11;
    wire cpu_clk;
    (* KEEP = "TRUE" *) reg clk_div = 1'b0;

    always @(posedge clk) begin
        key_meta <= rst;
        key_sync <= key_meta;
        clk_div <= ~clk_div;
    end

    debouncer #(.DEBNC_CLOCKS(DEBNC_CLOCKS), .PORT_WIDTH(1)) reset_filter (
        .SIGNAL_I(key_sync), .CLK_I(clk), .SIGNAL_O(clean_key)
    );
    assign button_reset = KEY_ACTIVE_LOW ? ~clean_key[0] : clean_key[0];
    // Assert reset asynchronously, release it on the CPU clock.
    always @(posedge cpu_clk or posedge button_reset) begin
        if (button_reset) reset_sync <= 2'b11;
        else reset_sync <= {reset_sync[0], 1'b0};
    end
    assign cpu_reset = reset_sync[1];

`ifdef SYNTHESIS
    BUFG cpu_clock_buffer (.I(clk_div), .O(cpu_clk));
`else
    assign cpu_clk = clk_div;
`endif
    ARM cpu (.clk(cpu_clk), .rst(cpu_reset));
endmodule
