`timescale 1ns/1ps
module ALU (
    input [31:0] Val1, Val2,
    input [3:0] EXE_CMD,
    input C_in,
    output reg [31:0] Result,
    output [3:0] Status_bits
);
    wire subtract_op, arithmetic_op, carry_input;
    wire [31:0] operand_b;
    wire [32:0] sum;
    wire C, V, N, Z;

    assign subtract_op = (EXE_CMD == 4'b0100) || (EXE_CMD == 4'b0101);
    assign arithmetic_op = (EXE_CMD >= 4'b0010) && (EXE_CMD <= 4'b0101);
    assign operand_b = Val2 ^ {32{subtract_op}};
    assign carry_input = ((EXE_CMD == 4'b0011) || (EXE_CMD == 4'b0101)) ?
                         C_in : subtract_op;
    // One shared arithmetic path for ADD, ADC, SUB and SBC.
    assign sum = {1'b0, Val1} + {1'b0, operand_b} + carry_input;
    assign C = arithmetic_op ? sum[32] : 1'b0;
    assign V = arithmetic_op &&
               ((Val1[31] ^ sum[31]) && !(Val1[31] ^ operand_b[31]));
    assign N = Result[31];
    assign Z = (Result == 32'd0);
    assign Status_bits = {Z, C, N, V};

    always @* begin
        case (EXE_CMD)
            4'b0001: Result = Val2;
            4'b1001: Result = ~Val2;
            4'b0010, 4'b0011, 4'b0100, 4'b0101: Result = sum[31:0];
            4'b0110: Result = Val1 & Val2;
            4'b0111: Result = Val1 | Val2;
            4'b1000: Result = Val1 ^ Val2;
            default: Result = 32'd0;
        endcase
    end
endmodule
