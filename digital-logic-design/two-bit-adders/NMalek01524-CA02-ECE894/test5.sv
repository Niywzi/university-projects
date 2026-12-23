//COMPARE PART 1 AND 2
`timescale 1ns/1ns
module test5_1_2();
    logic a1, a0, b1, b0, c0;
    wire c2_nor, s1_nor, s0_nor;
    wire c2_assign, s1_assign, s0_assign;
    NOR_ADDER nor_adder (
        .a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0),
        .c2(c2_nor), .s1(s1_nor), .s0(s0_nor)
    );
    ASSIGN_ADDER_NOR assign_adder_nor (
        .a1(a1), .a0(a0), .b1(b1), .b0(b0), .c0(c0),
        .c2(c2_assign), .s1(s1_assign), .s0(s0_assign)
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
