# Source this file in Vivado Tcl Console. Default part matches the lab project.
set forwarding_root [file normalize [file join [file dirname [info script]] ..]]
if {[current_project -quiet] ne ""} {error "Close the current project before creating forwarding"}
if {![info exists forwarding_part]} {set forwarding_part xc7z010clg400-1}
if {![info exists key_active_low]} {set key_active_low 1}
if {$key_active_low ni {0 1}} {error "key_active_low must be 0 or 1"}
set project_dir [file join $forwarding_root vivado]
if {[file exists [file join $project_dir forwarding.xpr]]} {
    error "forwarding already exists. Open vivado/forwarding.xpr, or extract into a fresh folder."
}
create_project forwarding $project_dir -part $forwarding_part
set_property target_language Verilog [current_project]
add_files -norecurse [glob [file join $forwarding_root rtl *.v]]
add_files -norecurse [file join $forwarding_root rtl debouncer.vhd]
add_files -fileset sim_1 -norecurse [file join $forwarding_root tb TB_ARM.v]
add_files -fileset constrs_1 -norecurse [glob [file join $forwarding_root constraints *.xdc]]
set_property top ARM_FPGA_wrapper [get_filesets sources_1]
set_property generic KEY_ACTIVE_LOW=$key_active_low [get_filesets sources_1]
set_property top TB_ARM [get_filesets sim_1]
set_property xsim.simulate.runtime 0ns [get_filesets sim_1]
create_ip -name dist_mem_gen -vendor xilinx.com -library ip -version 8.0 -module_name dist_mem_gen_0
set_property -dict [list CONFIG.depth {2048} CONFIG.data_width {32} CONFIG.memory_type {rom} CONFIG.input_options {non_registered} CONFIG.output_options {non_registered} CONFIG.coefficient_file [file join $forwarding_root mem instruction_mem.coe] CONFIG.default_data {0}] [get_ips dist_mem_gen_0]
create_ip -name dist_mem_gen -vendor xilinx.com -library ip -version 8.0 -module_name dist_mem_ram
set_property -dict [list CONFIG.depth {2048} CONFIG.data_width {32} CONFIG.memory_type {single_port_ram} CONFIG.input_options {non_registered} CONFIG.output_options {non_registered} CONFIG.coefficient_file {no_coe_file_loaded}] [get_ips dist_mem_ram]
create_ip -name ila -vendor xilinx.com -library ip -module_name ila_forwarding
source [file join $forwarding_root scripts probe_widths.tcl]
set config [list CONFIG.C_NUM_OF_PROBES [llength $widths] CONFIG.C_DATA_DEPTH {1024}]
set i 0
foreach w $widths {lappend config CONFIG.C_PROBE${i}_WIDTH $w; incr i}
set_property -dict $config [get_ips ila_forwarding]
create_ip -name vio -vendor xilinx.com -library ip -module_name vio_forwarding
set_property -dict [list CONFIG.C_NUM_PROBE_IN {0} CONFIG.C_NUM_PROBE_OUT {1} CONFIG.C_PROBE_OUT0_WIDTH {1} CONFIG.C_PROBE_OUT0_INIT_VAL {0x0}] [get_ips vio_forwarding]
generate_target all [get_ips]
set_property verilog_define {XILINX_ROM XILINX_RAM XILINX_ILA XILINX_VIO} [get_filesets sources_1]
set_property verilog_define {XILINX_ROM XILINX_RAM} [get_filesets sim_1]
update_compile_order -fileset sources_1
update_compile_order -fileset sim_1
puts "Created [file join $project_dir forwarding.xpr]"
puts "Hardware: clk 50MHz U18, key1/rst G14, LVCMOS33; CPU and ILA 25MHz."
puts "Simulation: source [file join $forwarding_root scripts run_sim.tcl]"
puts "Hardware build: source [file join $forwarding_root scripts build_bitstream.tcl]"
puts "Hardware: VIO output probe_out0 controls Forwarding_EN (initially 0)."
