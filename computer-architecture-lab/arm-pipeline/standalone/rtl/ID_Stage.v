`timescale 1ns/1ps
module ID_Stage(
    input clk, rst, Hazard, writeBackEN,
    input [31:0] PC_in, instruction_in_ID, Result_WB,
    input [3:0] WB_Dest, Status,
    output [31:0] PC,
    output WB_EN,
    output MEM_R_EN,
    output MEM_W_EN,
    output [3:0] EXE_CMD,
    output B,
    output S,
    output [31:0] Val_Rn,
    output [31:0] Val_Rm,
    output [11:0] shift_operand,
    output imm,
    output [23:0] Signed_imm_24,
    output [3:0] Dest,
    output [3:0] src1,
    output [3:0] src2,
    output two_src,
    output [31:0] R0, R1, R2, R3, R4, R5, R6
);
    wire [8:0] raw_control;
    wire condition_pass;
    assign PC=PC_in;
    assign imm=instruction_in_ID[25];
    assign src1=instruction_in_ID[19:16];
    assign Dest=instruction_in_ID[15:12];
    assign shift_operand=instruction_in_ID[11:0];
    assign Signed_imm_24=instruction_in_ID[23:0];
    assign src2=raw_control[6] ? Dest : instruction_in_ID[3:0];
    assign two_src=(~imm) | raw_control[6];
    assign {WB_EN,MEM_R_EN,MEM_W_EN,EXE_CMD,B,S}=
        (condition_pass && !Hazard) ? raw_control : 9'd0;
    Control_Unit control_unit(.OPcode(instruction_in_ID[24:21]),
        .mode(instruction_in_ID[27:26]),.S(instruction_in_ID[20]),.control(raw_control));
    Condition_Check condition_check(.Condition(instruction_in_ID[31:28]),
        .Status(Status),.Condition_flag(condition_pass));
    RegisterFile register_file(.clk(clk),.rst(rst),.writeBackEN(writeBackEN),
        .src1(src1),.src2(src2),.WB_Dest(WB_Dest),.WB_Result(Result_WB),
        .Val_Rn(Val_Rn),.Val_Rm(Val_Rm),
        .R0(R0),.R1(R1),.R2(R2),.R3(R3),.R4(R4),.R5(R5),.R6(R6));
endmodule
