`timescale 1ns/1ps
module TB_ARM;
    reg clk;
    reg rst;
    ARM dut(.clk(clk),.rst(rst));
    always #20 clk=~clk;
    initial begin
        clk=0;
        rst=1;
        #200 rst=0;
        #40000 $finish;
    end
endmodule
