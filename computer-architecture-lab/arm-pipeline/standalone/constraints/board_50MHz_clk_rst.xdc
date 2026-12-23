# Adapted from the user-supplied lab pin_assignment.xdc.
# For the existing ARM_FPGA_wrapper top with ports clk and rst.
# The physical key1 button (G14) is mapped to the existing rst input.
# Button polarity is not described by the original XDC.
# This file sets the external input clock to 50 MHz; it does not divide it.
set_property PACKAGE_PIN U18 [get_ports clk]
set_property IOSTANDARD LVCMOS33 [get_ports clk]
create_clock -period 20.000 -name sys_clk [get_ports clk]

set_property PACKAGE_PIN G14 [get_ports rst]
set_property IOSTANDARD LVCMOS33 [get_ports rst]
