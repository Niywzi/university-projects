`timescale 1ns/1ns
module MUX4nor(input s1,s0,a,b,c,d, output w);
	wire v1;
	wire v0;
	wire n1,n2,n3,n4;
	nor #(10,7) inv1(v1,s1,s1),inv0(v0,s0,s0);
	nor #(15,21) N1(n1,s1,s0,a),N2(n2,s1,v0,b),N3(n3,v1,s0,c),N4(n4,v1,v0,d);
	nor #(20,28) Nw(w,n4,n1,n2,n3);
endmodule
