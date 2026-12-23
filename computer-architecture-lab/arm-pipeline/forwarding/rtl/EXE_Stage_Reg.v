`timescale 1ns/1ps
module EXE_Stage_Reg(input clk,rst,
    input WB_EN_in,
    input MEM_R_EN_in,
    input MEM_W_EN_in,
    input [31:0] ALU_Result_in,
    input [31:0] Val_Rm_in,
    input [3:0] Dest_in,
    output reg WB_EN,
    output reg MEM_R_EN,
    output reg MEM_W_EN,
    output reg [31:0] ALU_Result,
    output reg [31:0] Val_Rm,
    output reg [3:0] Dest);
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            WB_EN<=0;
            MEM_R_EN<=0;
            MEM_W_EN<=0;
            ALU_Result<=0;
            Val_Rm<=0;
            Dest<=0;
        end else begin
            WB_EN<=WB_EN_in;
            MEM_R_EN<=MEM_R_EN_in;
            MEM_W_EN<=MEM_W_EN_in;
            ALU_Result<=ALU_Result_in;
            Val_Rm<=Val_Rm_in;
            Dest<=Dest_in;
        end
    end
endmodule
