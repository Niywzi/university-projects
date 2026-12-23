`timescale 1ns/1ns

module DDSUnit(input clk, rst , output [7:0] sine);
    wire signbit , phasePos;
    wire [5:0] addr;
    wire [8:0] out;
    DDSController Controller(clk, rst, signbit, phasePos, addr);
    DDSDP  DP(.clk(clk) , .rst(rst) , .signbit(signbit) ,.phasePos(phasePos) , .addr(addr) , .sine(out));
    assign sine = out[7:0]; 
endmodule