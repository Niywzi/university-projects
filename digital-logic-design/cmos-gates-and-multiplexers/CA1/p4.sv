`timescale 1ns/1ns
module MUX4mux(input s1,s0,a,b,c,d, output ww);
	wire w1,w2;
	MUX M1(s0,a,b,w1),M2(s0,c,d,w2),M3(s1,w1,w2,ww);
endmodule
