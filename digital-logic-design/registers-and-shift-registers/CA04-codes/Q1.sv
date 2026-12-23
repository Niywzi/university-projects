`timescale 1ns/1ns
module reg4bQ1( input logic [3:0] D , input logic rst, cen, clk, output logic [3:0] Q);
	always@(posedge clk, posedge rst)begin
		if(rst==1'b1) Q<=4'b0000;
		else if(cen==1'b1) Q<=D;
	end
endmodule
