module AluQ2 (input signed [15:0] inM, inN,input inC, input [2:0]opc, output signed [15:0] outF, output zer, neg) ;
	wire [15:0] w0, wl, w2, ml, m2, ci;
	assign ml = (opc [1:0]== 2'b00)? inN:
		(opc [1:0]==2'b01)? inN >>>1:
		(opc [1:0]==2'b10)? 16'b0:
		(opc [1:0]==2'b11)? inM <<<1:16'b0;
	assign ci = (~opc[0] & ~opc [1] & inC ) ;
	assign w0 = inM + ml +ci;
	assign w1 = inM > inN? inM: inN;
	assign w2 = (opc [1]& ~opc [0])? w1: w0;
	assign m2 = (opc[1:0] == 2'b00) ? (inM & inN) :
		    (opc[1:0] == 2'b01) ? (inM | inN) :
		    (opc[1:0] == 2'b10) ? ~inM :
		    (opc[1:0] == 2'b11) ? 16'b0:16'b0;
	assign outF = (opc[2] == 1'b0) ? w2 : m2;	
	assign zer = ~|outF;
	assign neg = (outF [15]) ? 1'b1: 1'b0;
endmodule
