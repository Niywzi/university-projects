module counter6bit(input clk , input rst , output reg [5:0] countData , output co);
    always @(posedge clk , posedge rst) begin
        if (rst) begin
            countData = 6'b0;
        end
        else begin
            countData = countData + 1;
       end
    end
    assign co = (countData == 63) ? 1'b1 : 1'b0;
endmodule