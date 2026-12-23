set final_root [file normalize [file join [file dirname [info script]] ..]]
if {[current_project -quiet] eq ""} {error "Open final_arm.xpr first"}
set simdir [file join [get_property DIRECTORY [current_project]] final_arm.sim sim_1 behav xsim]
file mkdir [file join $simdir mem]
file copy -force [file join $final_root mem instruction_mem.mem] [file join $simdir mem instruction_mem.mem]
set_property top TB_ARM [get_filesets sim_1]
launch_simulation
source [file join $final_root scripts waves.tcl]
run all
