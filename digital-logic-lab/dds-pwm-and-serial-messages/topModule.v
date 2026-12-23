module topModule(input clk, rst, send, mode, loadEn, input [4:0]message, input [2:0] loadValue, output out);
	
	wire SM, F1_clk, F2_clk,  pwmsel ,clkDDS;
	wire [7:0] sine, ampout;
	messageProcess MessageProcesser(F1_clk, rst, send, message, SM);
	fDivider F1 (clk, rst, 1'b0 , loadEn, loadValue,F1_clk);
	fDivider F2 (clk, rst, 1'b1 , loadEn, loadValue,F2_clk);
	assign clkDDS = SM ? F2_clk : F1_clk;
	DDSUnit dds(clkDDS, rst ,sine);
	assign pwmsel = mode || SM;
	assign ampout = pwmsel ? sine : 8'd128;
	pwm pwm1(clk ,rst, ampout , out);

endmodule