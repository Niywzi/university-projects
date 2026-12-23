# Run once after programming and opening Hardware Target, before both captures.
set ilas [get_hw_ilas -of_objects [current_hw_device]]
if {[llength $ilas]!=1} {error "Expected exactly one ILA on the selected device"}
set reset_probe [get_hw_probes -of_objects $ilas -filter {NAME =~ "*rst"}]
if {[llength $reset_probe]!=1} {error "Select the CPU rst probe in Hardware Manager for a falling-edge trigger"}
set_property -dict [list CONTROL.WINDOW_COUNT 2 CONTROL.DATA_DEPTH 512 CONTROL.TRIGGER_POSITION 0] $ilas
set_property TRIGGER_COMPARE_VALUE {eq1'bF} $reset_probe
run_hw_ila $ilas
puts "Armed two windows. VIO=0 then reset/release; VIO=1 then reset/release."
puts "After the second capture: upload_hw_ila_data [lindex $ilas 0]"
