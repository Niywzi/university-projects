`timescale 1ns/1ns
module reg4bQ1TB();
	logic [3:0] D=4'b0000;
	logic rst=0;
	logic cen=0;
	logic clk=0;
	wire [3:0] Q;
	reg4bQ1 reg4bQ1Test(D, rst, cen, clk, Q);
		always #10 clk <= ~clk;
	initial begin
		D=4'b0;
		rst=1'b0; cen=1'b0;
		
		#20; D=4'b0001; rst=0; cen=0; 
		#20; D=4'b0010; rst=0; cen=1; 
		#20; D=4'b0011; rst=1; cen=1; 
		#18; D=4'b0101; rst=0; cen=0; 
		#18; D=4'b0110; rst=0; cen=1; 
		#18; D=4'b0111; rst=1; cen=1; 
		#30;
		$stop;
	end
endmodule