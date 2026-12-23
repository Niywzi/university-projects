`timescale 1ns/1ns

module TBonepulser();

	logic clk = 0;
	logic rst = 0;
	logic clkPB = 0;
	wire clkEn;
	onepulserController niazarman(clkPB,clk,rst,clkEn);
	always #5 clk = ~clk;
	initial begin
		rst = 1;
		#10 rst = 0;
		#15 clkPB = 1;
		#30 clkPB = 0;
		#20 clkPB = 1;
		#100 $stop;
	end
endmodule
		
