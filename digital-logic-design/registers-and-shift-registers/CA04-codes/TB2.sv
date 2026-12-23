`timescale 1ns/1ns
module shifterRegQ2TB();
	logic rst =1;
	logic clk =0;
	logic shn =1;
	logic[3:0] si=4'bx;
	wire[3:0] so;
	wire[7:0][3:0] po;

	shifterRegQ2 shifterRegQ2Test(rst, shn, clk, si, so, po);
	always #10 clk<=~clk;
	initial begin
		rst=0;
		shn=1;
		repeat(20) 
			#24 {si} <= $random;
		#20; si=4'b0001; rst=0; shn=0; 
		#20; si=4'b0010; rst=0; shn=1; 
		#20; si=4'b0011; rst=1; shn=1; 
		#18; si=4'b0101; rst=0; shn=0; 
		#18; si=4'b0110; rst=0; shn=1; 
		#18; si=4'b0111; rst=1; shn=1; 
		#100;
		$stop;
	end
endmodule
