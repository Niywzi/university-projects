`timescale 1ns/1ps
module IF_Stage(
    input clk, rst, freeze, Branch_taken,
    input [31:0] BranchAddr,
    output [31:0] PC, Instruction
);
    reg [31:0] pc_register;
    assign PC = pc_register;
    always @(posedge clk or posedge rst) begin
        if (rst) pc_register <= 0;
        else if (Branch_taken) pc_register <= BranchAddr;
        else if (!freeze) pc_register <= pc_register + 32'd1;
    end
    instruction_mem memory(.addr(pc_register[10:0]), .instruction(Instruction));
endmodule
