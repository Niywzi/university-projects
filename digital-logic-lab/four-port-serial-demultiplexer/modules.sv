`timescale 1ns/1ns
module counterDataNum(input clk,rst,clkEn,cnt, output logic co);
	logic [1:0] counterValue;
	always @(posedge clk, posedge rst) begin
		if(clkEn) begin
        		if(rst) counterValue <= 2'b00;
			else if (cnt) {co,counterValue} <= counterValue + 1;
		end
	end
endmodule
module counterPortNum(input clk,rst,clkEn,cnt, output logic co);
	logic  counterValue;
	always @(posedge clk, posedge rst) begin
		if(clkEn) begin
        		if(rst) counterValue <= 1'b0;
			else if (cnt) {co,counterValue} <= counterValue + 1;
		end
	end
endmodule

module shiftReg #(parameter s = 1)(input clk,rst,clkEn,serIn,shEn, output logic [s:0] outShift);
	always @(posedge clk, posedge rst) begin
		if(clkEn) begin
			if(rst) outShift <= 0;
			else if (shEn) outShift <= {outShift, serIn};
		end
	end
endmodule

module down_counter(input clk,rst,clkEn,cnt,ldEn, input [3:0] loadData,output logic [3:0] counterValue,output logic co);
	assign co = &{~counterValue, cnt};
	always @(posedge clk, posedge rst) begin
		if(clkEn) begin
        		if(rst) counterValue <= 4'b1111;
			else if(ldEn) counterValue <= loadData;
			else if(cnt) counterValue <= counterValue - 1;
		end
	end
endmodule

module SSD(input [3:0] dataIn , output reg [6:0] SSDout);

    always @(dataIn) begin
        case (dataIn)
            4'h0 : SSDout = 7'h40;
            4'h1 : SSDout = 7'h79;
            4'h2 : SSDout = 7'h24;
            4'h3 : SSDout = 7'h30;
            4'h4 : SSDout = 7'h19; 
            4'h5 : SSDout = 7'h12;
            4'h6 : SSDout = 7'h02;
            4'h7 : SSDout = 7'h78;
            4'h8 : SSDout = 7'h00;
            4'h9 : SSDout = 7'h10;
            4'ha : SSDout = 7'h08;
            4'hb : SSDout = 7'h03;
            4'hc : SSDout = 7'h46;
            4'hd : SSDout = 7'h21;
            4'he : SSDout = 7'h06;
            4'hf : SSDout = 7'h0e;
            default: ;

        endcase
    end
endmodule

module deMUX(input serIn, [1:0] portNum, output p0, p1, p2, p3);
    assign p0 = (portNum == 2'b00) ? serIn : 0;
    assign p1 = (portNum == 2'b01) ? serIn : 0;
    assign p2 = (portNum == 2'b10) ? serIn : 0;
    assign p3 = (portNum == 2'b11) ? serIn : 0;
endmodule