dule TestBench();
	wire out;
	reg clk, rst, send, mode, loadEN;
	reg [4:0] message;
	reg [2:0] loadValue;

	topModule uut(clk, rst, send, mode, loadEN, message, loadValue, out);
	
	always  #5 clk = ~clk;
		
	initial begin 
	rst = 1; 
	send=1;
	clk = 0;
	#10 rst = 0;

	loadEN = 1;
	loadValue = 3'b000;
	mode = 1;
	#20;
	loadEN = 0;
	message = 5'b10101;
	#15;
	send = 0;



	#1000000;
	$stop;
	end

endmodule