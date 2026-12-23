`timescale 1ns/1ps
module Forwarding_Unit(
    input Forwarding_EN, Two_src,
    input [3:0] src1, src2, MEM_Dest, WB_Dest,
    input MEM_WB_EN, MEM_R_EN, WB_EN,
    output reg [1:0] Sel_Src1, Sel_Src2
);
    // 00: RegisterFile, 01: MEM ALU result, 10: WB final result.
    always @* begin
        Sel_Src1=2'b00;
        Sel_Src2=2'b00;
        if(Forwarding_EN) begin
            if(MEM_WB_EN && src1==MEM_Dest) begin
                // A load's ALU result is its address, not the loaded value.
                if(!MEM_R_EN) Sel_Src1=2'b01;
            end else if(WB_EN && src1==WB_Dest)
                Sel_Src1=2'b10;

            if(Two_src) begin
                if(MEM_WB_EN && src2==MEM_Dest) begin
                    if(!MEM_R_EN) Sel_Src2=2'b01;
                end else if(WB_EN && src2==WB_Dest)
                    Sel_Src2=2'b10;
            end
        end
    end
endmodule
