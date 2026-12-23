`timescale 1ns/1ps
module Control_Unit(input [3:0] OPcode, input [1:0] mode, input S,
                    output reg [8:0] control);
    // {WB_EN, MEM_R_EN, MEM_W_EN, EXE_CMD[3:0], B, S}
    always @* begin
        control=9'd0;
        case(mode)
            2'b00: begin
                case(OPcode)
                    4'b1101: control={1'b1, 2'b00, 4'b0001, 1'b0, S}; // MOV
                    4'b1111: control={1'b1, 2'b00, 4'b1001, 1'b0, S}; // MVN
                    4'b0100: control={1'b1, 2'b00, 4'b0010, 1'b0, S}; // ADD
                    4'b0101: control={1'b1, 2'b00, 4'b0011, 1'b0, S}; // ADC
                    4'b0010: control={1'b1, 2'b00, 4'b0100, 1'b0, S}; // SUB
                    4'b0110: control={1'b1, 2'b00, 4'b0101, 1'b0, S}; // SBC
                    4'b0000: control={1'b1, 2'b00, 4'b0110, 1'b0, S}; // AND
                    4'b1100: control={1'b1, 2'b00, 4'b0111, 1'b0, S}; // ORR
                    4'b0001: control={1'b1, 2'b00, 4'b1000, 1'b0, S}; // EOR
                    4'b1010: control={1'b0, 2'b00, 4'b0100, 1'b0, S}; // CMP
                    4'b1000: control={1'b0, 2'b00, 4'b0110, 1'b0, S}; // TST
                    default: control=9'd0;
                endcase
            end
            2'b01: control = S ? 9'b110001000 : 9'b001001000;
            2'b10: control = 9'b000000010;
            default: control=9'd0;
        endcase
    end
endmodule
