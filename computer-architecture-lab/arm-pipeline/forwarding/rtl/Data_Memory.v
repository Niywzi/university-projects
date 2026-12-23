`timescale 1ns/1ps
module Data_Memory(input clk, MEM_W_EN, input [31:0] Address, Write_Data,
                   output [31:0] Read_Data);
`ifdef XILINX_RAM
    dist_mem_ram ram(.clk(clk),.a(Address[10:0]),.d(Write_Data),.we(MEM_W_EN),.spo(Read_Data));
`else
    reg [31:0] memory [0:2047];
    always @(posedge clk) if(MEM_W_EN) memory[Address[10:0]]<=Write_Data;
    assign Read_Data=memory[Address[10:0]];
`endif
endmodule
