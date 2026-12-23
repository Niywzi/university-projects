`timescale 1ns/1ns

module RestoringDivider_Top(
    input logic clk,
    input logic reset,
    input logic start,
    input logic [7:0] dividend,
    input logic [7:0] divisor,
    output logic [7:0] quotient,
    output logic [7:0] remainder,
    output logic ready
);
    logic shift, done;

    dividerDatapath datapath_inst (
        .clk(clk),
        .reset(reset),
        .start(start),
        .shift(shift),
	.done(done),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .remainder(remainder),
        .ready(ready)
    );

    RestoringDivider_Controller controller_inst (
        .clk(clk),
        .reset(reset),
        .start(start),
        .shift(shift),

        .done(done)
    );
always @(posedge clk or negedge reset) begin
        if (reset)begin
            ready <= 1;
        end else
            ready <= 0;
    end
endmodule

