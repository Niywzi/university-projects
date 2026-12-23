`timescale 1ns/1ns
module NOR(input aa,bb, output w);
	wire x;
	supply1 Vdd;
	supply0 Gnd;
	pmos #(5,6,7) Tp1(x,Vdd,aa), Tp2(w,x,bb);
	nmos #(3,4,5) Tn1(w,Gnd,aa), Tn2(w,Gnd,bb);
endmodule
