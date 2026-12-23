set kit [file normalize [file join [file dirname [info script]] ..]]
if {[current_project -quiet] eq ""} {error "Open forwarding.xpr first"}
if {[get_property TOP [get_filesets sources_1]] ne "ARM_FPGA_wrapper"} {error "Hardware Top must be ARM_FPGA_wrapper"}
set reports [file join $kit results]
file mkdir $reports
catch {close_design}
reset_run synth_1
launch_runs synth_1 -jobs 4
wait_on_run synth_1
if {[get_property PROGRESS [get_runs synth_1]] ne "100%"} {error "Synthesis failed; inspect runme.log"}
launch_runs impl_1 -to_step route_design -jobs 4
wait_on_run impl_1
if {[get_property PROGRESS [get_runs impl_1]] ne "100%"} {error "Routing failed; inspect runme.log"}
open_run impl_1
report_clocks -file [file join $reports clocks.rpt]
report_drc -file [file join $reports drc.rpt]
report_timing_summary -delay_type min_max -max_paths 10 -file [file join $reports timing.rpt]
foreach name {clk rst} {
    set port [get_ports $name]
    if {[get_property PACKAGE_PIN $port] eq "" || [get_property IOSTANDARD $port] eq "DEFAULT"} {
        error "Missing actual pin or IOSTANDARD for $name"
    }
}
if {[llength [get_clocks -quiet cpu_clk_25MHz]] != 1} {error "Generated CPU clock constraint is missing"}
if {[get_property PERIOD [get_clocks cpu_clk_25MHz]] != 40.0} {error "Expected CPU period 40 ns"}
foreach type {max min} {
    set path [get_timing_paths -delay_type $type -max_paths 1]
    if {[llength $path] == 0} {error "No $type timing path was reported; inspect timing.rpt"}
    if {[get_property SLACK $path] < 0} {error "Timing still fails ($type). See results/timing.rpt; bitstream was not requested."}
}
set errors [get_drc_violations -quiet -filter {SEVERITY == Error}]
if {[llength $errors]} {error "DRC errors remain; see results/drc.rpt"}
write_debug_probes -force [file join $reports forwarding.ltx]
write_bitstream -force [file join $reports forwarding.bit]
puts "Bitstream and matching LTX written under $reports"
