`timescale 1ns/1ps
module Condition_Check(input [3:0] Condition, Status, output reg Condition_flag);
    wire Z=Status[3], C=Status[2], N=Status[1], V=Status[0];
    always @* begin
        case(Condition)
            4'h0: Condition_flag=Z;
            4'h1: Condition_flag=~Z;
            4'h2: Condition_flag=C;
            4'h3: Condition_flag=~C;
            4'h4: Condition_flag=N;
            4'h5: Condition_flag=~N;
            4'h6: Condition_flag=V;
            4'h7: Condition_flag=~V;
            4'h8: Condition_flag=C & ~Z;
            4'h9: Condition_flag=~C | Z;
            4'ha: Condition_flag=(N==V);
            4'hb: Condition_flag=(N!=V);
            4'hc: Condition_flag=~Z & (N==V);
            4'hd: Condition_flag=Z | (N!=V);
            4'he: Condition_flag=1'b1;
            default: Condition_flag=1'b0;
        endcase
    end
endmodule
