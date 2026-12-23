`timescale 1ns/1ps
module instruction_mem(input [10:0] addr, output [31:0] instruction);
`ifdef XILINX_ROM
    dist_mem_gen_0 rom(.a(addr), .spo(instruction));
`else
    reg [31:0] memory [0:2047];
    initial $readmemb("mem/instruction_mem.mem", memory);
    assign instruction = memory[addr];
`endif
endmodule
