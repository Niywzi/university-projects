`timescale 1ns/1ps
module Status_Register(input clk,rst,S,input [3:0] Status_bits,output reg [3:0] SR);
    always @(negedge clk or posedge rst) begin
        if(rst) SR<=0;
        else if(S) SR<=Status_bits;
    end
endmodule
