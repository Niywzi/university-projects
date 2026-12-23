`timescale 1ns/1ns

module AluQ1YosysTB() ;
	logic signed [15:0] inM;
	logic signed [15:0] inN;
	logic inC;
	logic [2:0] opc;
	wire zer;
	wire neg;
	wire signed [15:0] outF;
	AluQ1Yosys AluQ1YosysTest(inM, inN, inC, opc, outF, zer, neg) ;
	initial begin
		inM = 16'b0;
		inN = 16'b0;
		inC = 1'b0;
		opc = 3'b0;
		#50;
		repeat (6) #150 {inM, inN, inC, opc} = $random;
	end
endmodule
