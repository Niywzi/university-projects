`timescale 1ns/1ns
module MUXtb();
	logic aa=0,bb=0,ss=0;
	wire ww;
	MUX mux1(ss,aa,bb,ww);
	initial begin
	#100 ss=0;aa=0;bb=1;
	#100 ss=1;aa=1;bb=0;
	#100 ss=0;aa=1;bb=0;
	#100 ss=1;aa=0;bb=1;
	#100 ss=0;aa=0;bb=1;
	#100 ss=0;aa=1;bb=1;
	#100 ss=1;aa=0;bb=0;
	#100; $stop;
	end
endmodule
