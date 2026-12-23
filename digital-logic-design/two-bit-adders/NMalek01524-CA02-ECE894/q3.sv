`timescale 1ns/1ns
module MUX(input a,b,s,output w);
	assign #(12) w= s ? b : a ;
endmodule
module MUX_ADD(input a0,b0,output w0,carry);	
	MUX xnor_mux(a0,~a0,b0,w0), and_mux(a0,b0,a0,carry);
endmodule
module MUX_OR_ADDER(input a1,a0,b1,b0,c0 ,output c2,s1,s0);
	wire w0, w1, carry0,carry1, carry2 ,carry3 ,c1;
	MUX_ADD least1(a0,b0,w0,carry0), least2(c0,w0,s0,carry1);
	MUX or1_mux(carry1,carry0,carry0,c1);
	MUX_ADD most1(a1,b1,w1,carry2), most2(c1,w1,s1,carry3);
	MUX or2_mux(carry3,carry2,carry2,c2);
endmodule
