module fDivider(input clk, rst, HL, loadEn, input [2:0] loadValue, output co);
	reg [8 : 0] pLoad ;
	reg [8:0] sValue;
	assign pLoad= {HL, loadValue, 5'b00000};
	always @(posedge clk, posedge rst) begin
		if(rst)
			sValue = 9'd0;
		else if(loadEn || co)
			sValue <= pLoad;
		else sValue = sValue + 1;
	end
	assign co = &sValue;
endmodule