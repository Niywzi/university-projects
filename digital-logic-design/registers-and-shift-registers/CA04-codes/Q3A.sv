`timescale 1ns/1ns
module shifterNonBQ3A(input [3:0]si, input shn,clk, output logic [8:0][3:0] po);
	integer i;
	always @(posedge clk) begin
		if(shn) begin
			po[0][3:0] <= si; 
			for(i = 0; i<8; i++) begin 
			po[i+1][3:0] <= po[i][3:0];
			end
		end
	end
endmodule

