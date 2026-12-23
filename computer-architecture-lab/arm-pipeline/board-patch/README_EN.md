# Project Hazard for the win

The package applies to the previous project_4_Hazard project and is not an independent full project, keeping ARM files, caches, hazards and previous program.The previous simple Bench test does not require a change in the closed folder should be fixed in place because Vivado reads corrective files from the same route.

## Problems are identified.

1. NSTD-1: The electrical standard of clk and rst was not set.
2. UCIO-1: The pins of the clk and rst were not set.
3. Setup with Slack about-2.699ns: ID/EXE route to the stability of the low edge situation, in the 50 MHz total of just half a cycle, 10ns showed the delayed image of about 12.55ns and was related to the report after synthesis.
4. The simple version of Top without ILA is not visible, so XILINX_ILA and the corresponding IP should be active in hardware construction.

RTSTAT warnings about Debug and ZPS7 in lag were not the same two pin block errors, nor did the DRC or Timing’s real path in this package have been removed or reduced.

## Data extracted from the official laboratory file.

| signal signal signal. | Pink pin. | Standard standard standard. |
|---|---|---|
| clk | U18 | LVCMOS33 |
| Key1 Connects to the rst port in the shapeper | G14 | LVCMOS33 |

The Kodak 50 MHz and the 20ns entrance period also provided the official file of LEDs and key2, but because these ports are not at the current top, the modified XDC has been removed.

The official debouncer.vhd file is closed without change. the module is set after the entry to the number of DEBNC_CLOCKS, at the wrapper amount of 500000 total input, roughly 10ms, before the debouncer two-flys are set to sync the key.

XDC does not specify the high activation or low activation of the key. The Key_AC Creative_LOW parameter at the wrapper determines this: 1 for the low active key and 0 for the high active key. The default value is 1 and must be adapted to hardware. After Program, press the reset key more than 10ms and let go. If the active key is high, you should zero the key_active_low before applying.

## Ske and ALU

The total board entrance is still 50 MHz. A segmented and BUFG-based blocker, the actual CPU and ILA inside it will reach 25 MHz, so the CPU period of 40 nanoseconds and the nominal opportunity of the upper-edge path to the bottom 20 nanoseconds. Only the number of restrictions has not changed; the actual segmenting circuit is added. The segmenter doesn’t use a reset button so that the ILA won’t stop when it comes to reset.

The cpu_div2.xdc file defines the production total with the creation_mobile and partition_by 2.The entry must really come from the bottom line of clk.

ALU also uses the same interface and mapping of previous commands, from a common path to Add, ADC, SUB and SBC. The sequence of flags is still Z,C,N,V. This change and real frequency reduction should be evaluated in Timing after the route; the final passage of Timing without running Vivado is not guaranteed.

## Applying on the current project.

Extract the package in C:/CAlab/arm_hazard_board_fix. open the previous hardware project in Vivado.The project must build the antit_em_gen_0, dist_mem_ram and ila_hazard if it doesn’t, first create the previous project with the original syntax mode and then apply this package.

In Tcl Console:

```tcl
set key_active_low 1
source {C:/CALAB/arm_hazard_board_fix/scripts/apply_fix.tcl}
source {C:/CALAB/arm_hazard_board_fix/scripts/build_checked.tcl}
```

If the key is high, the first order. `set key_active_low 0` It is.

Apply_fix adds old ALU.v and ARM_FPGA_wrapper.v files from the project list outside and the correct version; old files are not deleted on the disk. Debouncer.vhd is added to Design Sources and Vivado uses it as combined-language with Verilog. Clock.xdc files, pin_assignment.xdc and previous formats are replaced with two XDCs. They are kept irrelevant; if you have a repeat case with another name, check it in the project.

Design Top is equal to ARM_FPGA_wrapper, and all three defines are active in ROM, RAM and ILA.

Build_checked, synthesis and route are re-installed, then the following files are built in the results of this package:

- Clocks.rpt: the 20ns and CPU equivalent to 40ns;
- drc.rpt: Checking pins and other DRCs;
- Static.rpt: Setup and holding report after the route.

If the DRC remains negative or setup/hold, the script stops by explaining. if the reviews are successful, ARM_FPGA_wrapper.bit and the corresponding ARM_FPGA_wrapper.ltx probes are built in the same folder.In Hardware Manager you should use the new bit and ltx together if Timing is still rejected, the new route is needed for the correct path.

## Local review and limitations.

The new ALU has been compared to 4,000 cross-border and randomized result vectors and the logical synthesis of Yosys Series 7 has been successful.

The review of the colke was conducted with the ARM and debouncer interface model, not equivalent to full CPU implementation or its simulation of the VHDL file itself. The VHDL file is the same official file. Vivado 2018.3 and VHDL simulators were not available in this environment; DRC and Final Timing should be confirmed by scripting on your system. Pins are taken from your lab file and are not guessing, but the high/low activation key still requires hardware information.
