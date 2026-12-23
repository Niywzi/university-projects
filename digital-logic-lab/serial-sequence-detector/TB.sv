`timescale 1ns/1ns
module TBdetector();
	logic clk=0;
	logic rst;
	logic X;
	detector niaz(clk,rst,X,Y);
	always #5 clk=~clk;
	initial begin
	rst=1;
	#20 rst=0;
	#11 X=1;
	#11 X=1;
	#11 X=0;

	#11 X=1;
	#8 X=1;
	#11 X=0;
 
	#11 X=1;
	#11 X=1;
	#8 X=0;

	#11 X=1;
	#11 X=1;
	#8 X=0;

	#10 X=1;
	#7 X=0;
	#11 X=1;
	#7 X=0;
	#40 $stop;
	end
endmodule

