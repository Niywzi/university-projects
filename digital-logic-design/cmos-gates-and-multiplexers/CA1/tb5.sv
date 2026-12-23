`timescale 1ns/1ns
module comparison();
	logic a=0,b=0,c=0,d=0,s1=0,s0=0;
	wire ww;
	wire w;
	MUX4mux mux4mux1(s1,s0,a,b,c,d,ww);
	MUX4nor mux4nor1(s1,s0,a,b,c,d,w);
	initial begin
	#100 a=1;
	#100 s1=1; b=1;
	#100 s1=0;s0=1;c=1;
	#100 s1=1;d=1;
	#100 s0=0;s1=0;a=0;b=0;c=0;d=0;
	#100 a=1;d=0;
	#100 s1=1;s0=1;
	#100 s1=0;s0=0;
	#100 s0=1;s1=1;

	#100 s0=0;s1=0;a=0;b=1;c=0;d=1;
	#100 s0=1;s1=1;a=1;b=0;c=1;d=0;
	#100 s0=0;s1=0;a=1;b=0;c=1;d=0;
	#100 s0=1;s1=1;a=0;b=1;c=0;d=1;
	#100 $stop;
	end
endmodule
