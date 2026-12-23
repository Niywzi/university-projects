`timescale 1ns/1ps
module Hazard_Detection_Unit(input [3:0] src1,src2,EXE_Dest,MEM_Dest,
    input Two_src, EXE_WB_EN, MEM_WB_EN, output Hazard_Detected);
    assign Hazard_Detected=
        (EXE_WB_EN && ((src1==EXE_Dest) || (Two_src && src2==EXE_Dest))) ||
        (MEM_WB_EN && ((src1==MEM_Dest) || (Two_src && src2==MEM_Dest)));
endmodule
