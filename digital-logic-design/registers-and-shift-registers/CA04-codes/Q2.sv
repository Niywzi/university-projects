`timescale 1ns/1ns
module shifterRegQ2(input rst, shn, clk, input [3:0] si, output logic [3:0]so,output logic [8:0][3:0] po);
	assign po[8][3:0] = si;
	genvar i;
	generate
		for(i=0; i<8; i++) begin 
			reg4bQ1 Rx ( po[i+1][3:0] ,rst, shn, clk, po[i][3:0] );
		end
	assign so = po[0][3:0];
	endgenerate
	
endmodule
