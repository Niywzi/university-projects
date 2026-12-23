`timescale 1ns/1ns
module datapath(input clk,rst,clkEn,cnt1,cnt2,serIn,shEn,shEnD,cntD,ldCutD,output p0, p1, p2, p3,co1,co2,coD ,output logic [6:0] SSDout);
wire [1:0] portNum ;
wire [3:0] numData ;
wire [3:0] downCounterValue ;
shiftReg #(1) portNumShr(clk,rst,clkEn,serIn,shEn,portNum);
deMUX demux(serIn,portNum,p0, p1, p2, p3);
counterPortNum portCnt(clk,rst,clkEn,cnt1,co1);
counterDataNum dataNumCnt(clk,rst,clkEn,cnt2,co2);
shiftReg #(3) dataNumShr (clk,rst,clkEn,serIn,shEnD,numData);
down_counter dataTransCnt(clk,rst,clkEn,cntD,ldCutD,numData,downCounterValue,coD);
SSD ssd(downCounterValue,SSDout);
endmodule