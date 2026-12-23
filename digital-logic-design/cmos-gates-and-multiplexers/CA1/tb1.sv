`timescale 1ns/1ns
module NORtb();
	logic aa=0,bb=0;
	wire w;
	NOR niaz(aa,bb,w);
	initial begin
	#100 aa=0;bb=1;
	#100 aa=1;bb=1;
	#100 aa=0;bb=0;
	#100 aa=1;bb=0;
	#100 aa=0;bb=0;
	#100; $stop;
	end
endmodule
