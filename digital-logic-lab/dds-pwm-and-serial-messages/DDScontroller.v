module DDSController(input clk , input rst , output reg signbit , output reg phasePos , output  [5:0] addr);
    parameter rob1 = 2'd0 , rob2 = 2'd1 , rob3 = 2'd2 , rob4 = 2'd3;
    reg [1:0] PS = 0 , NS = 0 ;
    wire [5:0] countData;
    wire co;
    counter6bit counter(.clk(clk) , .rst(rst) ,.countData(countData) , .co(co));
    always @(posedge clk , posedge rst) begin
        if (rst) begin
            PS = rob1;
        end
        else begin
          PS = NS;
        end
    end
    always @(countData , PS , co , posedge clk) begin
        case (PS)
            rob1: begin
		 NS = co ? rob2 : rob1;
		{signbit , phasePos } =  2'b00;
		end
            rob2: begin
		 NS = co ? rob3 : rob2; 
        	{signbit , phasePos} = 2'b01;
		end
	    rob3: begin
		 NS = co ? rob4 : rob3; 
            	{signbit , phasePos} = 2'b10;
		end
		rob4: begin
		 NS = co ? rob1 : rob4; 
            	{signbit , phasePos} = 2'b11;
		end
		default: NS = rob1;
        endcase
    end
    assign addr = countData;
endmodule