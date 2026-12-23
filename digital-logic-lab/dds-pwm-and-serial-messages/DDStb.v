`timescale 1ns/1ns

module DDSTest();
	reg clk = 0;
	reg clk_fast = 0;
	reg rst = 0;
	wire [7:0] sine;
	wire out;
	DDSUnit dds2pwm(clk, rst, sine);
	pwm PWM(clk_fast, rst, sine, out);
	always #500 clk = ~clk;
	always #5 clk_fast = ~clk_fast;
	initial begin
		rst = 1;
		#10 rst = 0;
		#10000 $stop;
	end
endmodule