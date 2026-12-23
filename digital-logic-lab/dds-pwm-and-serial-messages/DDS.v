
`timescale 1ns/1ns
module DDSDP(input clk ,rst , signbit , phasePos ,input [5:0] addr , output [8:0] sine);
    wire [5:0] addrNot ;
    wire [8:0] sine_local;
    assign addrNot = phasePos ? (~addr + 6'd1) : addr;
    wire select;
    assign select =  phasePos & ~|addr; 
    reg [7:0] ROM [0:63] ;
    initial begin
        $readmemb("sine.mem" , ROM);
    end
    wire [7:0] uSine ;
    assign uSine = select ? 8'b11111111 : ROM [addrNot];
    assign sine = signbit ? (~uSine) + 1 : {1'b0 , uSine};
    //assign sine = sine_local[7:0] + 127;
endmodule