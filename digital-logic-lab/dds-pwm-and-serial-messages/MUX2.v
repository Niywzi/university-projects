module Mux2 (input SM, F1_clk, F2_clk, output clkDDS);
    assign clkDDS = SM ? F2_clk : F1_clk;
endmodule