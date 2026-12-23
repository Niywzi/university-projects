set forwarding_root [file normalize [file join [file dirname [info script]] ..]]
if {[current_project -quiet] eq ""} {error "Open forwarding.xpr first"}
set simdir [file join [get_property DIRECTORY [current_project]] forwarding.sim sim_1 behav xsim]
file mkdir [file join $simdir mem]
file copy -force [file join $forwarding_root mem instruction_mem.mem] [file join $simdir mem instruction_mem.mem]
if {![info exists forwarding_sim]} {set forwarding_sim 1}
if {$forwarding_sim ni {0 1}} {error "forwarding_sim must be 0 or 1"}
catch {close_sim -force}
set_property generic FORWARDING_DEFAULT=$forwarding_sim [get_filesets sim_1]
set_property top TB_ARM [get_filesets sim_1]
launch_simulation
source [file join $forwarding_root scripts waves.tcl]
run all
