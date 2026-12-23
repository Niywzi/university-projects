`timescale 1ns/1ns
module shifterNonBQ3ATB();
	logic [3:0] si;
	logic shn,clk;
	wire [8:0][3:0] po;
	shifterNonBQ3A shifterNonBQ3ATest(.si(si), .shn(shn), .clk(clk), .po(po));
	always #5 clk = ~clk; 
        initial begin
	clk = 0;
        shn = 1;
        si = 4'b0010;
   	repeat(10)#7 si = $random;
	#5 shn = 0;
	repeat(3)#10 si = $random;
	#5 shn = 1;
	repeat(5)#7 si = $random;
	#10 si = 4'd1;
	#10 $stop;
    	end
endmodule

