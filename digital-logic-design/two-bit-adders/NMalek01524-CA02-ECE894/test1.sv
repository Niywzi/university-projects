`timescale 1ns/1ns

module test1();
    logic a1, a0, b1, b0, c0;
    wire c2, s1, s0;

    NOR_ADDER dut (
        .a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0),
        .c2(c2), .s1(s1), .s0(s0)
    );
    initial begin

        for (int i = 0; i < 32; i++) begin
            for (int j = 0; j < 32; j++) begin

                {a1, a0, b1, b0, c0} = i;
		#300;
		{a1, a0, b1, b0, c0} = j;
		#300;

            end
        end
        $finish;
    end
    
endmodule

