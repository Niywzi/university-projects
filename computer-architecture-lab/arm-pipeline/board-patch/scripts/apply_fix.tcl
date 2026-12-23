# Open the existing project_4_Hazard hardware project first.
# Optional: set key_active_low 0 before sourcing for an active-high button.
set kit [file normalize [file join [file dirname [info script]] ..]]
if {[current_project -quiet] eq ""} {error "Open the existing Hazard project first"}
if {![info exists key_active_low]} {set key_active_low 1}
if {$key_active_low ni {0 1}} {error "key_active_low must be 0 or 1"}
foreach ip_name {dist_mem_gen_0 dist_mem_ram ila_hazard} {
    if {[llength [get_ips -quiet $ip_name]] != 1} {
        error "Missing $ip_name. Create the hardware project with the original scripts/vivado.tcl synth mode first."
    }
}
# Verify the expected project before changing its source list.
foreach name {ARM.v ARM_FPGA_wrapper.v ALU.v} {
    set found 0
    foreach f [get_files -of_objects [get_filesets sources_1]] {
        if {[string equal -nocase [file tail $f] $name]} {set found 1}
    }
    if {!$found} {error "Expected $name was not found in sources_1"}
}
catch {close_design}
foreach f [get_files -of_objects [get_filesets sources_1]] {
    if {[string tolower [file tail $f]] in {arm_fpga_wrapper.v alu.v debouncer.vhd}} {
        remove_files $f
    }
}
add_files -norecurse [file join $kit rtl ARM_FPGA_wrapper.v]
add_files -norecurse [file join $kit rtl ALU.v]
add_files -norecurse [file join $kit rtl debouncer.vhd]
# Replace only the previous clock/template/lab pin files; keep unrelated constraints.
foreach f [get_files -of_objects [get_filesets constrs_1]] {
    if {[string tolower [file tail $f]] in {clock.xdc board_template.xdc pin_assignment.xdc board_50mhz_clk_rst.xdc cpu_div2.xdc}} {
        remove_files $f
    }
}
add_files -fileset constrs_1 -norecurse [file join $kit constraints board_50MHz_clk_rst.xdc]
add_files -fileset constrs_1 -norecurse [file join $kit constraints cpu_div2.xdc]
set_property top ARM_FPGA_wrapper [get_filesets sources_1]
set_property generic KEY_ACTIVE_LOW=$key_active_low [get_filesets sources_1]
set defs [get_property verilog_define [get_filesets sources_1]]
set_property verilog_define [lsort -unique [concat $defs {XILINX_ROM XILINX_RAM XILINX_ILA}]] [get_filesets sources_1]
update_compile_order -fileset sources_1
puts "Applied board fixes. Input=50 MHz, CPU/ILA=25 MHz. Button active-low=$key_active_low."
puts "Next: source [file join $kit scripts build_checked.tcl]"
