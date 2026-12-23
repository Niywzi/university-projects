`timescale 1ns/1ns

module onepulserController(input clkPB,clk,rst, output logic clkEn);
	parameter [1:0] A=0, B=1, C=2;
	logic [1:0] pstate, nstate;
	always @(pstate, clkPB) begin
		nstate = 2'b00;
		clkEn = 1'b0;
		case(pstate) 
			A: begin nstate = clkPB?B:A; end
			B: begin nstate = C; clkEn=1; end
			C: begin nstate = clkPB?C:A; end
		endcase
	end
	always @(posedge clk, posedge rst)begin
        	if (rst) pstate <= A;
        	else pstate <= nstate;
    	end

endmodule
