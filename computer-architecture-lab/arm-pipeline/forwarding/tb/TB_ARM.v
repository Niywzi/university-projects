`timescale 1ns/1ps
module TB_ARM #(parameter FORWARDING_DEFAULT=1);
    reg clk;
    reg rst;
    ARM #(.FORWARDING_DEFAULT(FORWARDING_DEFAULT)) dut(.clk(clk),.rst(rst));
    always #20 clk=~clk;
    initial begin
        clk=0;
        rst=1;
        #200 rst=0;
        #40000 $finish;
    end
endmodule
