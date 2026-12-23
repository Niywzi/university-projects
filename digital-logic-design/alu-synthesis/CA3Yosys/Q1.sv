`timescale 1ns/1ns
module AluQ1(input signed [15:0] inM, inN, input inC, input [2:0] opc, output logic signed [15:0] outF, output logic zer, neg);
	always @ (inM, inN, inC, opc) begin
	outF = 16'b0;
	zer = 1'b0;
	neg = 1'b0;
	case (opc)
		3'b000 : outF = inM + inN + inC;
		3'b001 : outF = inM + (inN >>> 1);
		3'b010 : if(inM > inN) outF = inM; else outF = inN;
		3'b011 : outF =(inM <<< 1)+ inM;
		3'b100 : outF = inM & inN;
		3'b101 : outF = inM | inN;
		3'b110 : outF = ~inM;
		default: outF = 16'b0;
	endcase
	zer = ~|outF;
	neg = (outF [15]) ? 1'b1: 1'b0;
	end
endmodule
