module eightBitpwmCounter(input clk,rst, output reg [7:0] count);
    always@(posedge clk,posedge rst)begin
  	if(rst)
    		count <= 8'b0;
 	else 
   		 count <= count + 8'b00000001;
    end
endmodule

module pwm(input clk ,rst, input [7:0] ampout , output out);
  wire [7:0] count;
  eightBitpwmCounter cnt(clk , rst , count);
  assign out = ampout > count ? 1'b1 : 1'b0;
endmodule