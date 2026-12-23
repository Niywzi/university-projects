# Shipping – Full ARM project by sending forward

The project is made from the latest version of Final_arm and runs independently. all IF/IDE/EXE/MEM/WB, RAM and ROM, Hazard, Official debouncer, Laboratory pins, 50-to-25 MHz division, ILA and VIO are not required to build, to create the final_arm folder.

## Building a new project.

Extract ZIP in the new folder for example C:/CAlab/forwarding, close the previous project in Vivado and run on Tcl Console:

```tcl
cd {C:/CALAB/forwarding}
set key_active_low 1
source scripts/create_project.tcl
```

Project file in `vivado/forwarding.xpr` It is built if you have already made the same file; the script does not rewrite it after construction, do not move the folder because the sources and IPs use the paths of this folder.

To build Bitstream:

```tcl
source scripts/build_bitstream.tcl
```

The synthesize script and route runs, the DRC and Set/hold report, and if defeated, it stops before requesting Bitstream. `results/forwarding.bit` و `results/forwarding.ltx` The two must be owned by a building and used together in Hardware Manager, no DRC or Timing’s real path to Warning/False Path.

## Simulation with the same simple Bench test.

The only test of the delivery. `tb/TB_ARM.v` It is only two variables of clk and rst. the FORWARDING_DEFAULT is a constant choice of simulation mode; the Bench test has no task, board, demand or read-file. 40ns, reset ends after 200ns free and simulated in 40ns.

To simulate without Forwarding:

```tcl
set forwarding_sim 0
source scripts/run_sim.tcl
```

To simulate with Forwarding:

```tcl
set forwarding_sim 1
source scripts/run_sim.tcl
```

The script closes the previous open simulation with Close_sim-force, reconfiguring the parameter and retesting; the unprocessed wave setup is abandoned. In RTL simulation, VIO is not replaced by parameters and the mode is determined by the help of this parameter. In hardware, control comes from VIO and doesn’t require re-assesment. It is no longer used by argv={sim}; Create_project, run_sim and build_bitstream files are separate from the last version.

Local performance with Icarus:

```bash
bash scripts/run_sim.sh 0
bash scripts/run_sim.sh 1
```

Design Top Brad is the same as ARM_FPGA_wrapper and Simulation Top equal TB_ARM. ARM itself has only clk and rst entries.

## Changes in the forwarding phase.

New file. `rtl/Forwarding_Unit.v` The address of the resources registered in ID/EXE compares to MEM and WB destinations. outputs are Sel_Src1 and Sel_Src2:

| Amount of quantity. | The source of choice. |
|---|---|
| 00 | Previous Post RegisterFile in ID/EXE |
| 01 | ALU in EXE/MEM or MEM_ALU_Result |
| 10 | WB_Result’ final output, including ALU or LDR data |

The two Blems are located three to one inside ARM.The fronted_Rn output connects the first entrance of ALU. the second forwarded_Rm output to Val2_Generator as well as the Val_Rm Register EXE/MEM input, so STR data is sent forward; choice is not only made on the ALU track.

If both MEM and WB have a source of writing, MEM is a priority because it’s a new result. If the MEM command is a LDR, the ALU output is the memory address and does not allow it to be forward as the data; this newer adaptation also prevents the old WB result from choosing the same destination. The Load-Use legal route ensures that the consumer gets ready data from WB when they run.

Comparisons are controlled by WB_EN. CMP and TST because they do not write in public stability, R0 is a normal stability and has not been removed from comparison, the second source is controlled with two_src; it does not depend on the source of second stability.

## Risk is amended.

Forwarding_EN is connected to both fronting and risk units:

- Forwarding_EN = 0: The same method of the previous session creates the implementation of ID resources with EXE or MEM stops.
- Forwarding_EN1: Computational dependencies are solved with bypassing only when the EXE command is a LDR with the required destination ID.

In Load-Use, PC and IF/ID are fixed, ID controls are zero, and a bubble goes to EXE. The next cycle loads to MEM and then the WB, and the consumer receives data from WB. There is no need to stop for the same attachment in complex applications, other independent dependencies can cause another stop.

Like the previous version, src1 is compared to the direct method of the document; it can create a conservative stop for the unused field of some orders.

## Pink, Re and Claire.

The same file is the official laboratory file: clk on U18 and key1 with the name of the rst port on G14, both LVCMOS33. the actual input of 50 MHz; CPU, ILA and VIO, with real division and BUFG, all work 25 MHz.

debouncer.vhd is the same official file without change. the key is then synced after two blockbusters and 500000 total input, about 10ms, and the active CPU reset; its liberalization is synchronized with the CPU’s colke, the whole VIO and ILA is not cut off when reset, and the value of VIO is not cleaned with the processor reset.

The XDC file does not specify the active level of the key. the default Key_AC Creative_LOW=1 for the low active key if the active is high, before creating_project command. `set key_active_low 0` In the built-in project, generic changed the hardware to Key_AC Creative_LOW 0 and build again.

## VIO and two modes without re-establishing.

script, kernel. `vio_forwarding` With zero input probes and a one-bit probe_out0 output, the initial output amount is zero.The output to Forwarding_EN is connected in both units and is seen in ILA.

After the new bit and ltx and Hardware Target connection, you can choose mode from the VIO window or set these commands in Tcl Console:

```tcl
set forwarding_hw 0
source {C:/CALAB/forwarding/scripts/set_forwarding_hw.tcl}
```

For active mode, take the variable amount and run the same script again. Once the output changes, reset the CPU and run the program again. For a reliable comparison, it’s better to change the state when you keep the reset key. A hot change in the middle of an attachment chain is not guaranteed without reconfiguring and repeating the program; the document test method is to re-act the program for each window.

## Two windows of ILA

Previous probes, R0 to R6 and these signals have been added: Forwarding_EN, Sel_Src1/2, Forwarded_Rn/Rm, Cycle_count_count, and Program_done are all 63 connected with the script/probe_map.txt.

Number of Windows is a capture setting in Hardware Manager. `CONTROL.WINDOW_COUNT` It determines the number of windows and `WINDOW_COUNT × DATA_DEPTH` The total depth of capture is the total depth of 1024, two windows and the depth of each 512 sample window. [راهنمای رسمی AMD](https://docs.amd.com/r/2024.1-English/ug835-vivado-tcl-commands/run_hw_ila?contentId=8ZBDhsQMKbhXQa4PjWMUow)

To compare the two performances of the same bitstream:

1. Put VIO on zero.
2. Run the following script only once; two windows are armed with the lower-edge of the internal rst process:

```tcl
source {C:/CALAB/forwarding/scripts/arm_two_windows.tcl}
```

3. Push the reset key more than 10ms and let go. the first window takes forward-to-forward implementation; the completion of 512 samples in the 25 MHz total will take about 20.48 microseconds.
4. To run the second, keep the reset key, place VIO on one and then release the key.The second window takes forwarding again, don’t run the run_hw_ila, because both windows should be owned by a capture operation.
5. After completing both captures, upload and display data:

```tcl
source {C:/CALAB/forwarding/scripts/read_two_windows.tcl}
```

In the chart, risk_Detected, PC, selectors and compare the amount of stabilitys. put the two window picture of the actual performance of the win in the report; the real image of ILA is not prepared for a device chosen with a VIO and an ILA, otherwise stopped by the clear message.

## Count and result of local review.

Cycle_count and Astrophysic_count are counted only to my first sense of jump, B#-1 at the end of the benchmark. Counters and program_done are cleaned with reset. The latest WB data may be recorded half a cycle after the bounce sensation; to see the final result, see the next examples of the window. These counters are not the CPU stop unit; the processor stays in the ring of the end.

In the implementation of the same program, with the CPU totaling 25 MHz:

| mode of state. | The first B#-1. | Stop data. | corresponding time. |
|---|---:|---:|---:|
| Without forwarding. | 291 | 109 | 11.64 microseconds |
| by Forwarding | 199 | 17 | 7.96 Microseconds |

These numbers are local RTL model measurements and are not photos or measurements of the range of about 31.6%.17 remaining stops in active mode were all related to the EXE loading dependency.

Both are the same as the final output:

| stability. | The amount of hash. |
|---|---|
| R0 | 00000400 |
| R1 | 80000000 |
| R2 | C0000000 |
| R3 | 00000029 |
| R4 | 00002000 |
| R5 | FFFFFF85 |
| R6 | 0000000A |

R1 to R4 are marked by the upshot; RAM[1024.1027] also has four values, not all R0 to R6 are set to be regular. ROM is the 47 Final_arm orders and completion of up to 2048 words; RAM doesn’t have the initial amount and reset; it writes the necessary data program before reading.

## Status of approval.

Temporary reviews were conducted outside the delivery: benchmarks in either case, priority MEM on WB, Forwarding STR data, Load-Use a Cycle, Not False Stopping of src2, Forwarding R0 stability and failing to send CMP. 5000 random combinations of forwarding/Hazard unit.

The control of VIO was also examined in two consecutive performances through the arrangementper, without recommuneration, with the VIO and debouncer behavior model and the same 291/199 cycle. The entire hardware interface consisted of 63, VIO, ROM/RAM, BUFG and VHDL with Icarus and the total structure of Top with Yosys; IPs were investigating the structure of blackbox. These models and tests of the survey are not delivered in the project folder.

True Vivado/XSim, VHDL’s own simulation, Timing after Place & Route, Bitstream and ILA’s real capture are not implemented in this environment. Forwarding Malta adds eyelids to the EXE path; Timing’s success should be re-confirmed by build_bitstream.tcl. The xpr file is made by Vivado and the standby bitstream is not approved in ZIP. Local review details have come in Results/verification_summary.txt and Comparative.json.
