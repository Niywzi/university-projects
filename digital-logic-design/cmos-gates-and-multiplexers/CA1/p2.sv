`timescale 1ns/1ns
module MUX(input ss,aa,bb, output ww);
	wire x;
	supply1 Vdd;
	supply0 Gnd;
	pmos #(5,6,7) Tp1(x,Vdd,ss);
	nmos #(3,4,5) Tn1(x,Gnd,ss), Tn2(ww,aa,x), Tn3(ww,bb,ss);
endmodule
