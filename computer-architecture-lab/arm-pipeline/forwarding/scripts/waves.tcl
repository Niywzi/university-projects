add_wave /TB_ARM/clk /TB_ARM/rst
add_wave /TB_ARM/dut/IF_PC /TB_ARM/dut/IF_Instruction_reg
add_wave /TB_ARM/dut/Hazard_Detected /TB_ARM/dut/freeze
add_wave /TB_ARM/dut/id_* /TB_ARM/dut/exe_*
add_wave /TB_ARM/dut/EXE_* /TB_ARM/dut/MEM_* /TB_ARM/dut/WB_*
add_wave /TB_ARM/dut/SR_status /TB_ARM/dut/Branch_Address
add_wave /TB_ARM/dut/R0 /TB_ARM/dut/R1 /TB_ARM/dut/R2
add_wave /TB_ARM/dut/R3 /TB_ARM/dut/R4 /TB_ARM/dut/R5 /TB_ARM/dut/R6
add_wave /TB_ARM/dut/Forwarding_EN /TB_ARM/dut/Sel_Src1 /TB_ARM/dut/Sel_Src2
add_wave /TB_ARM/dut/Forwarded_Rn /TB_ARM/dut/Forwarded_Rm
add_wave /TB_ARM/dut/cycle_count /TB_ARM/dut/stall_count /TB_ARM/dut/program_done
