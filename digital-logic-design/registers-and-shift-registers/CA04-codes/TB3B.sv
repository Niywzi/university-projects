`timescale 1ns/1ns
module shifterBQ3BTB();
	logic [3:0] si;
	logic shn,clk;
	wire [8:0][3:0]po;
	shifterBQ3B shifterBQ3BTest(.si(si), .shn(shn), .clk(clk), .po(po));
	always  #5 clk = ~clk;
	initial begin
	clk = 0;
	shn = 1;
	si = 4'b0010;
	repeat(10)#5 si = $random;
	#10 shn = 0;
	repeat(5) #5 si = $random;
	#5 shn = 1;
	#15 si = 4'b1101;
	#30 $stop;
	end
endmodule


