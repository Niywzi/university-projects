`timescale 1ns/1ns
module topModule(input clk,rst,clkPB,serIn, output done,serOutValid,p0, p1, p2, p3, output logic [6:0] SSDout);
	wire clkEn;
	onepulserController onePulser(clkPB,clk,rst,clkEn);
	datapath DP(clk,rst,clkEn,cnt1,cnt2,serIn,shEn,shEnD,cntD,ldCutD,p0, p1, p2, p3,co1,co2,coD,SSDout);
	mainController controller(clk, rst, clkEn, serIn, co1, co2, coD,cnt1, cnt2, cntD, ldCutD, shEn, shEnD, serOutValid, done);
endmodule