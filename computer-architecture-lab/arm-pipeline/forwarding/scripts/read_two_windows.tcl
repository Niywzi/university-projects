# After both reset-release captures have completed.
set ilas [get_hw_ilas -of_objects [current_hw_device]]
if {[llength $ilas]!=1} {error "Expected exactly one ILA on the selected device"}
set captured [upload_hw_ila_data $ilas]
display_hw_ila_data $captured
