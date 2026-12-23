# After programming and opening the Hardware Target: set forwarding_hw 0 or 1.
if {![info exists forwarding_hw] || $forwarding_hw ni {0 1}} {error "Set forwarding_hw to 0 or 1 first"}
set vios [get_hw_vios -of_objects [current_hw_device]]
if {[llength $vios]!=1} {error "Expected exactly one VIO on the selected device"}
set probes [get_hw_probes -of_objects $vios]
if {[llength $probes]!=1} {error "Expected one VIO output probe"}
set_property OUTPUT_VALUE $forwarding_hw $probes
commit_hw_vio $vios
puts "Forwarding_EN=$forwarding_hw. Reset the CPU before the next comparison run."
