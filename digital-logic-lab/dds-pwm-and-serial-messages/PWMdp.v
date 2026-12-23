`timescale 1ns/1ns

module PWMDP(input clk, rst , output out);
	wire [7:0] sine;
	DDSUnit dds2pwm(clk, rst, sine);
	pwm PWM(clk, rst, sine, out);
endmodule