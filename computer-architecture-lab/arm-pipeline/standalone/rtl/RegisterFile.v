`timescale 1ns/1ps
module RegisterFile(
    input clk, rst, writeBackEN,
    input [3:0] src1, src2, WB_Dest,
    input [31:0] WB_Result,
    output [31:0] Val_Rn, Val_Rm,
    output [31:0] R0, R1, R2, R3, R4, R5, R6
);
    reg [31:0] registers [0:14];
    integer i;
    assign Val_Rn = (src1<15) ? registers[src1] : 32'd0;
    assign Val_Rm = (src2<15) ? registers[src2] : 32'd0;
    assign R0=registers[0];
    assign R1=registers[1];
    assign R2=registers[2];
    assign R3=registers[3];
    assign R4=registers[4];
    assign R5=registers[5];
    assign R6=registers[6];
    always @(negedge clk or posedge rst) begin
        if (rst) begin
            for(i=0;i<15;i=i+1) registers[i]<=i;
        end else if(writeBackEN && WB_Dest<15)
            registers[WB_Dest]<=WB_Result;
    end
endmodule
