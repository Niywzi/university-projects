`timescale 1ns/1ns
module ADD(input a0,b0,output w,carry);
	wire na,nb,x;
	not #(5,7) I1(na,a0), I2(nb,b0);
	nor #(10,14) N1(x,a0,b0), N2(carry,na,nb), N3(w,x,carry);
endmodule
module NOR_ADDER(input a1,a0,b1,b0,c0 ,output c2,s1,s0);
	wire whocares1,whocares2, w0, w1, carry0,carry1, carry2 ,carry3 ,c1;
	ADD least1(a0,b0,w0,carry0), least2(c0,w0,s0,carry1), least3(carry0,carry1,c1,whocares1);
	ADD most1(a1,b1,w1,carry2), most2(c1,w1,s1,carry3), most3(carry2,carry3,c2,whocares2);
endmodule
