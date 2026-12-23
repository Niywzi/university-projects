module Mux1 (input SM, mode, input [7:0] sine, output [7:0] out);
    wire pwmsel;
    assign pwmsel = mode || SM;
    assign out = pwmsel ? sine : 8'd128;
endmodule