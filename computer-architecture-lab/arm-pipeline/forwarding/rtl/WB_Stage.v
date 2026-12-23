`timescale 1ns/1ps
module WB_Stage(input MEM_R_EN,input [31:0] ALU_Result,Memory_Data,output [31:0] Result);
    assign Result=MEM_R_EN ? Memory_Data : ALU_Result;
endmodule
