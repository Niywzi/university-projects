`timescale 1ns/1ps
module Hazard_Detection_Unit(
    input [3:0] src1, src2, EXE_Dest, MEM_Dest,
    input Two_src, EXE_WB_EN, MEM_WB_EN, EXE_MEM_R_EN, Forwarding_EN,
    output Hazard_Detected
);
    wire exe_dependency, mem_dependency;
    assign exe_dependency=EXE_WB_EN &&
        ((src1==EXE_Dest) || (Two_src && src2==EXE_Dest));
    assign mem_dependency=MEM_WB_EN &&
        ((src1==MEM_Dest) || (Two_src && src2==MEM_Dest));
    // With forwarding, only an immediately preceding load requires a bubble.
    assign Hazard_Detected=Forwarding_EN ?
        (exe_dependency && EXE_MEM_R_EN) : (exe_dependency || mem_dependency);
endmodule
