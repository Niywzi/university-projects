# Actual hardware divider in ARM_FPGA_wrapper; external input stays at 50 MHz.
create_generated_clock -name cpu_clk_25MHz -source [get_ports clk] -divide_by 2 [get_pins clk_div_reg/Q]
