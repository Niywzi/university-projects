`timescale 1ns/1ps
module MEM_Stage(input clk,rst,MEM_R_EN,MEM_W_EN,
    input [31:0] ALU_Result, Val_Rm, output [31:0] Memory_Data);
    wire [31:0] data;
    Data_Memory data_memory(.clk(clk),.MEM_W_EN(MEM_W_EN && !rst),
        .Address(ALU_Result),.Write_Data(Val_Rm),.Read_Data(data));
    assign Memory_Data=MEM_R_EN ? data : 32'd0;
endmodule
