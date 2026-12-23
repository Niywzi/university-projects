`timescale 1ns/1ps
module EXE_Stage(input [31:0] PC_in, Val_Rn, Val_Rm,
    input [11:0] shift_operand, input [23:0] Signed_imm_24,
    input [3:0] EXE_CMD, input imm, C_in, MEM_R_EN, MEM_W_EN,
    output [31:0] ALU_Result, Branch_Address, Val2, output [3:0] Status_bits);
    assign Branch_Address=PC_in+{{8{Signed_imm_24[23]}},Signed_imm_24};
    Val2_Generator val2_generator(.Val_Rm(Val_Rm),.shift_operand(shift_operand),
        .imm(imm),.is_memory(MEM_R_EN | MEM_W_EN),.C_in(C_in),.Val2(Val2));
    ALU alu(.Val1(Val_Rn),.Val2(Val2),.EXE_CMD(EXE_CMD),.C_in(C_in),
        .Result(ALU_Result),.Status_bits(Status_bits));
endmodule
