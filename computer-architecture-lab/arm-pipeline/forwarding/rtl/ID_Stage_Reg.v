`timescale 1ns/1ps
module ID_Stage_Reg(input clk, rst, flush,
    input [31:0] PC_in,
    input WB_EN_in,
    input MEM_R_EN_in,
    input MEM_W_EN_in,
    input [3:0] EXE_CMD_in,
    input B_in,
    input S_in,
    input [31:0] Val_Rn_in,
    input [31:0] Val_Rm_in,
    input [11:0] shift_operand_in,
    input imm_in,
    input [23:0] Signed_imm_24_in,
    input [3:0] Dest_in,
    input [3:0] src1_in,
    input [3:0] src2_in,
    input two_src_in,
    input C_in,
    output reg [31:0] PC,
    output reg WB_EN,
    output reg MEM_R_EN,
    output reg MEM_W_EN,
    output reg [3:0] EXE_CMD,
    output reg B,
    output reg S,
    output reg [31:0] Val_Rn,
    output reg [31:0] Val_Rm,
    output reg [11:0] shift_operand,
    output reg imm,
    output reg [23:0] Signed_imm_24,
    output reg [3:0] Dest,
    output reg [3:0] src1,
    output reg [3:0] src2,
    output reg two_src,
    output reg C
);
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            PC<=0;
            WB_EN<=0;
            MEM_R_EN<=0;
            MEM_W_EN<=0;
            EXE_CMD<=0;
            B<=0;
            S<=0;
            Val_Rn<=0;
            Val_Rm<=0;
            shift_operand<=0;
            imm<=0;
            Signed_imm_24<=0;
            Dest<=0;
            src1<=0;
            src2<=0;
            two_src<=0;
            C<=0;
        end else if(flush) begin
            PC<=0;
            WB_EN<=0;
            MEM_R_EN<=0;
            MEM_W_EN<=0;
            EXE_CMD<=0;
            B<=0;
            S<=0;
            Val_Rn<=0;
            Val_Rm<=0;
            shift_operand<=0;
            imm<=0;
            Signed_imm_24<=0;
            Dest<=0;
            src1<=0;
            src2<=0;
            two_src<=0;
            C<=0;
        end else begin
            PC<=PC_in;
            WB_EN<=WB_EN_in;
            MEM_R_EN<=MEM_R_EN_in;
            MEM_W_EN<=MEM_W_EN_in;
            EXE_CMD<=EXE_CMD_in;
            B<=B_in;
            S<=S_in;
            Val_Rn<=Val_Rn_in;
            Val_Rm<=Val_Rm_in;
            shift_operand<=shift_operand_in;
            imm<=imm_in;
            Signed_imm_24<=Signed_imm_24_in;
            Dest<=Dest_in;
            src1<=src1_in;
            src2<=src2_in;
            two_src<=two_src_in;
            C<=C_in;
        end
    end
endmodule
