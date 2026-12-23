`timescale 1ns/1ps
module ARM #(parameter FORWARDING_DEFAULT=1)(input clk,rst);
    wire [31:0] IF_PC,IF_Instruction,IF_PC_reg,IF_Instruction_reg;
    wire [31:0] id_PC;
    wire id_WB_EN;
    wire id_MEM_R_EN;
    wire id_MEM_W_EN;
    wire [3:0] id_EXE_CMD;
    wire id_B;
    wire id_S;
    wire [31:0] id_Val_Rn;
    wire [31:0] id_Val_Rm;
    wire [11:0] id_shift_operand;
    wire id_imm;
    wire [23:0] id_Signed_imm_24;
    wire [3:0] id_Dest;
    wire [3:0] id_src1;
    wire [3:0] id_src2;
    wire id_two_src;
    wire [31:0] exe_PC;
    wire exe_WB_EN;
    wire exe_MEM_R_EN;
    wire exe_MEM_W_EN;
    wire [3:0] exe_EXE_CMD;
    wire exe_B;
    wire exe_S;
    wire [31:0] exe_Val_Rn;
    wire [31:0] exe_Val_Rm;
    wire [11:0] exe_shift_operand;
    wire exe_imm;
    wire [23:0] exe_Signed_imm_24;
    wire [3:0] exe_Dest;
    wire [3:0] exe_src1;
    wire [3:0] exe_src2;
    wire exe_two_src;
    wire exe_C;
    wire [3:0] SR_status,EXE_status_bits;
    wire [31:0] EXE_ALU_Result,EXE_Val2,Branch_Address;
    wire [31:0] MEM_ALU_Result,MEM_Val_Rm,MEM_Data;
    wire [3:0] MEM_Dest,WB_Dest;
    wire MEM_WB_EN,MEM_MEM_R_EN,MEM_MEM_W_EN,WB_EN,WB_MEM_R_EN;
    wire [31:0] WB_ALU_Result,WB_Memory_Data,WB_Result;
    wire [31:0] R0,R1,R2,R3,R4,R5,R6;
    wire Hazard_Detected,freeze;
    wire Forwarding_EN;
    wire [1:0] Sel_Src1,Sel_Src2;
    reg [31:0] Forwarded_Rn,Forwarded_Rm;
    reg [31:0] cycle_count,stall_count;
    reg program_done;

`ifdef SYNTHESIS
`ifdef XILINX_VIO
    vio_forwarding mode_control(.clk(clk),.probe_out0(Forwarding_EN));
`else
    assign Forwarding_EN=FORWARDING_DEFAULT;
`endif
`else
    assign Forwarding_EN=FORWARDING_DEFAULT;
`endif

    Forwarding_Unit forwarding_unit(
        .Forwarding_EN(Forwarding_EN),.Two_src(exe_two_src),
        .src1(exe_src1),.src2(exe_src2),.MEM_Dest(MEM_Dest),.WB_Dest(WB_Dest),
        .MEM_WB_EN(MEM_WB_EN),.MEM_R_EN(MEM_MEM_R_EN),.WB_EN(WB_EN),
        .Sel_Src1(Sel_Src1),.Sel_Src2(Sel_Src2));

    always @* begin
        case(Sel_Src1)
            2'b01: Forwarded_Rn=MEM_ALU_Result;
            2'b10: Forwarded_Rn=WB_Result;
            default: Forwarded_Rn=exe_Val_Rn;
        endcase
        case(Sel_Src2)
            2'b01: Forwarded_Rm=MEM_ALU_Result;
            2'b10: Forwarded_Rm=WB_Result;
            default: Forwarded_Rm=exe_Val_Rm;
        endcase
    end

    // Count until the first taken self-branch (the benchmark's final B #-1).
    always @(posedge clk or posedge rst) begin
        if(rst) begin
            cycle_count<=0;
            stall_count<=0;
            program_done<=0;
        end else if(!program_done) begin
            cycle_count<=cycle_count+1;
            if(Hazard_Detected && !exe_B) stall_count<=stall_count+1;
            if(exe_B && Branch_Address==(exe_PC-32'd1)) program_done<=1;
        end
    end
    assign freeze=Hazard_Detected && !exe_B;
    IF_Stage fetch(.clk(clk),.rst(rst),.freeze(freeze),.Branch_taken(exe_B),
        .BranchAddr(Branch_Address),.PC(IF_PC),.Instruction(IF_Instruction));
    IF_Stage_Reg fetch_register(.clk(clk),.rst(rst),.freeze(freeze),.flush(exe_B),
        .PC_in(IF_PC+32'd1),.Instruction_in(IF_Instruction),.PC(IF_PC_reg),.Instruction(IF_Instruction_reg));
    ID_Stage decode(.clk(clk),.rst(rst),.Hazard(Hazard_Detected),.writeBackEN(WB_EN),
        .PC_in(IF_PC_reg),.instruction_in_ID(IF_Instruction_reg),
        .Result_WB(WB_Result),.WB_Dest(WB_Dest),.Status(SR_status),
        .PC(id_PC),
        .WB_EN(id_WB_EN),
        .MEM_R_EN(id_MEM_R_EN),
        .MEM_W_EN(id_MEM_W_EN),
        .EXE_CMD(id_EXE_CMD),
        .B(id_B),
        .S(id_S),
        .Val_Rn(id_Val_Rn),
        .Val_Rm(id_Val_Rm),
        .shift_operand(id_shift_operand),
        .imm(id_imm),
        .Signed_imm_24(id_Signed_imm_24),
        .Dest(id_Dest),
        .src1(id_src1),
        .src2(id_src2),
        .two_src(id_two_src),
        .R0(R0),.R1(R1),.R2(R2),.R3(R3),.R4(R4),.R5(R5),.R6(R6));
    ID_Stage_Reg decode_register(.clk(clk),.rst(rst),.flush(exe_B),
        .C_in(SR_status[2]),.C(exe_C),
        .PC_in(id_PC),.PC(exe_PC),
        .WB_EN_in(id_WB_EN),.WB_EN(exe_WB_EN),
        .MEM_R_EN_in(id_MEM_R_EN),.MEM_R_EN(exe_MEM_R_EN),
        .MEM_W_EN_in(id_MEM_W_EN),.MEM_W_EN(exe_MEM_W_EN),
        .EXE_CMD_in(id_EXE_CMD),.EXE_CMD(exe_EXE_CMD),
        .B_in(id_B),.B(exe_B),
        .S_in(id_S),.S(exe_S),
        .Val_Rn_in(id_Val_Rn),.Val_Rn(exe_Val_Rn),
        .Val_Rm_in(id_Val_Rm),.Val_Rm(exe_Val_Rm),
        .shift_operand_in(id_shift_operand),.shift_operand(exe_shift_operand),
        .imm_in(id_imm),.imm(exe_imm),
        .Signed_imm_24_in(id_Signed_imm_24),.Signed_imm_24(exe_Signed_imm_24),
        .Dest_in(id_Dest),.Dest(exe_Dest),
        .src1_in(id_src1),.src1(exe_src1),
        .src2_in(id_src2),.src2(exe_src2),
        .two_src_in(id_two_src),.two_src(exe_two_src));
    EXE_Stage execute(.PC_in(exe_PC),.Val_Rn(Forwarded_Rn),.Val_Rm(Forwarded_Rm),
        .shift_operand(exe_shift_operand),.Signed_imm_24(exe_Signed_imm_24),
        .EXE_CMD(exe_EXE_CMD),.imm(exe_imm),.C_in(exe_C),
        .MEM_R_EN(exe_MEM_R_EN),.MEM_W_EN(exe_MEM_W_EN),
        .ALU_Result(EXE_ALU_Result),.Branch_Address(Branch_Address),
        .Val2(EXE_Val2),.Status_bits(EXE_status_bits));
    Status_Register status_register(.clk(clk),.rst(rst),.S(exe_S),.Status_bits(EXE_status_bits),.SR(SR_status));
    EXE_Stage_Reg execute_register(.clk(clk),.rst(rst),
        .WB_EN_in(exe_WB_EN),.MEM_R_EN_in(exe_MEM_R_EN),.MEM_W_EN_in(exe_MEM_W_EN),
        .ALU_Result_in(EXE_ALU_Result),.Val_Rm_in(Forwarded_Rm),.Dest_in(exe_Dest),
        .WB_EN(MEM_WB_EN),.MEM_R_EN(MEM_MEM_R_EN),.MEM_W_EN(MEM_MEM_W_EN),
        .ALU_Result(MEM_ALU_Result),.Val_Rm(MEM_Val_Rm),.Dest(MEM_Dest));
    MEM_Stage memory_stage(.clk(clk),.rst(rst),.MEM_R_EN(MEM_MEM_R_EN),.MEM_W_EN(MEM_MEM_W_EN),
        .ALU_Result(MEM_ALU_Result),.Val_Rm(MEM_Val_Rm),.Memory_Data(MEM_Data));
    MEM_Stage_Reg memory_register(.clk(clk),.rst(rst),
        .WB_EN_in(MEM_WB_EN),.MEM_R_EN_in(MEM_MEM_R_EN),.ALU_Result_in(MEM_ALU_Result),
        .Memory_Data_in(MEM_Data),.Dest_in(MEM_Dest),.WB_EN(WB_EN),.MEM_R_EN(WB_MEM_R_EN),
        .ALU_Result(WB_ALU_Result),.Memory_Data(WB_Memory_Data),.Dest(WB_Dest));
    WB_Stage writeback(.MEM_R_EN(WB_MEM_R_EN),.ALU_Result(WB_ALU_Result),
        .Memory_Data(WB_Memory_Data),.Result(WB_Result));
    Hazard_Detection_Unit hazard_unit(.src1(id_src1),.src2(id_src2),.Two_src(id_two_src),
        .EXE_Dest(exe_Dest),.MEM_Dest(MEM_Dest),.EXE_WB_EN(exe_WB_EN),.MEM_WB_EN(MEM_WB_EN),
        .EXE_MEM_R_EN(exe_MEM_R_EN),.Forwarding_EN(Forwarding_EN),
        .Hazard_Detected(Hazard_Detected));
`ifdef XILINX_ILA
    ila_forwarding analyzer(.clk(clk),
        .probe0(rst),
        .probe1(IF_PC),
        .probe2(IF_Instruction_reg),
        .probe3(Hazard_Detected),
        .probe4(freeze),
        .probe5(id_PC),
        .probe6(id_WB_EN),
        .probe7(id_MEM_R_EN),
        .probe8(id_MEM_W_EN),
        .probe9(id_EXE_CMD),
        .probe10(id_B),
        .probe11(id_S),
        .probe12(id_Val_Rn),
        .probe13(id_Val_Rm),
        .probe14(id_shift_operand),
        .probe15(id_imm),
        .probe16(id_Signed_imm_24),
        .probe17(id_Dest),
        .probe18(id_src1),
        .probe19(id_src2),
        .probe20(id_two_src),
        .probe21(exe_PC),
        .probe22(exe_WB_EN),
        .probe23(exe_MEM_R_EN),
        .probe24(exe_MEM_W_EN),
        .probe25(exe_EXE_CMD),
        .probe26(exe_B),
        .probe27(exe_S),
        .probe28(exe_Val_Rn),
        .probe29(exe_Val_Rm),
        .probe30(exe_shift_operand),
        .probe31(exe_imm),
        .probe32(exe_Signed_imm_24),
        .probe33(exe_Dest),
        .probe34(exe_src1),
        .probe35(exe_src2),
        .probe36(exe_two_src),
        .probe37(EXE_ALU_Result),
        .probe38(EXE_Val2),
        .probe39(EXE_status_bits),
        .probe40(SR_status),
        .probe41(Branch_Address),
        .probe42(exe_C),
        .probe43(MEM_ALU_Result),
        .probe44(MEM_Data),
        .probe45(WB_EN),
        .probe46(WB_Dest),
        .probe47(WB_Result),
        .probe48(R0),
        .probe49(R1),
        .probe50(R2),
        .probe51(R3),
        .probe52(R4),
        .probe53(R5),
        .probe54(R6),
        .probe55(Forwarding_EN),
        .probe56(Sel_Src1),
        .probe57(Sel_Src2),
        .probe58(Forwarded_Rn),
        .probe59(Forwarded_Rm),
        .probe60(cycle_count),
        .probe61(stall_count),
        .probe62(program_done)
    );
`endif
endmodule
