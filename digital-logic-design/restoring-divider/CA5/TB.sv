`timescale 1ns/1ns

module RestoringDivider_Testbench22;
    logic clk = 1'b0;
    logic reset;
    logic start;
    logic [7:0] dividend;
    logic [7:0] divisor;
    wire [7:0] quotient;
    wire [7:0] remainder;
    wire ready;

    // Instantiate the top module
    RestoringDivider_Top uut (
        .clk(clk),
        .reset(reset),
        .start(start),
        .dividend(dividend),
        .divisor(divisor),
        .quotient(quotient),
        .remainder(remainder),
        .ready(ready)
    );

    always #5 clk <= ~clk;
    initial begin
        start = 0;
        dividend = 8'd0;
        divisor = 8'd0;

        #10 reset = 0;

        #10;
        dividend = 8'd100;
        divisor = 8'd3;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        #10;
        dividend = 8'd25;
        divisor = 8'd40;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        #10;
        dividend = 8'd333;
        divisor = 8'd333;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        #10;
        dividend = 8'd0;
        divisor = 8'd7;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        #10;
        dividend = 8'd64;
        divisor = 8'd8;
        start = 1;
        #10 start = 0;
        wait (ready);
        #10;

        #10;
        dividend = 8'd25;
        divisor = 8'd5;
	reset = 1;
        #20 start = 1;
        #10 start = 0;
        wait (ready);
        #40;

        #10;
        dividend = 8'd2;
        divisor = 8'd1;
	reset=0;
        #20 start = 1;
        #10 start = 0;
        wait (ready);
        #40;
	dividend = 8'd78;
        divisor = 8'd7;
	reset=1;
        start = 1;
        #10 start = 0;
	

        #200 $stop;
    end
endmodule

