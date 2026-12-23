# Final_arm – the independent and complete ARM laboratory project

This folder does not require a previous project or patch package. all the sources, command memory, official debouncer, board and its associated construction scripts are built with the native Vando project called Final_arm by script; xpr is not handmade.

## Building a new project.

Extract ZIP in a short distance-distance route, such as C:/CAlab, to have the C:/CAlab/final_arm folder.

```tcl
cd {C:/CALAB/final_arm}
set key_active_low 1
source scripts/create_project.tcl
```

The project file is made here:

```text
C:/CALAB/final_arm/vivado/final_arm.xpr
```

If this file has already been built, open the same; it does not rewrite the existing project script after construction, don’t move the project folder because IP and sources use the routes of this folder.

To build Bitstream, in the same project:

```tcl
source scripts/build_bitstream.tcl
```

It runs the synthesize script and route from scratch, and the DRC report, Kolak and Timing writes that if the DRC remains negative setup/hold, it stops building; does not hide the severity of errors or actual direction of Timing if successful, these two files are produced:

```text
results/final_arm.bit
results/final_arm.ltx
```

Use the new Bit and ltx file together in Hardware Manager, if you stop building, Results/timing.rpt and Results/drc.rpt indicate what remains. Timing’s failure may still be guaranteed without the implementation of Vivado.

## pins and real colke.

The official pin_assignment.xdc is taken:

| Port Top | connection. | Standard standard standard. |
|---|---|---|
| clk | U18, Krak 50 MHz | LVCMOS33 |
| rst | G14, Key 1 | LVCMOS33 |

LED1 ports, LED2 and key2 are not at the top of the project, so the additional file is not entered. for pins the amount of speculation is not used; the default piece of xc7z010clg400-1, the same piece shown in your project and image if you really have another piece, set the final variable before making the final part_ with the actual model.

The total of the entrance is still 50 MHz and its 20ns.packper with the Philippines Flap and BUFG, CPU and ILA are actually launched with 25 MHz, the production colke in cpu_div2.xdc is defined by the period 40ns, thus the nominal opportunity of the EXE to stabilize the lower edge status, from 10 to 20ns alone.

## Re and debouncer

The VHDL debouncer file is officially unchanged with the project. the key entry is synced with two Flip Flap, and then 500,000 entries, about 10ms, and the active CPU reset; releasing it with two flippers is synced to the entire CPU.

The XDC file does not specify the active level of the key. the default Key_AC Creative_LOW=1 for the low active key if your key is active, before creating_project, the order is ordered. `set key_active_low 0` You can also change and re-create this value in the built project:

```tcl
set_property generic {KEY_ACTIVE_LOW=0} [get_filesets sources_1]
source scripts/build_bitstream.tcl
```

After Program, press the key more than 10ms and let go.

## hardware structure.

The five-step path with risk and no forwarding:

```text
IF → IF/ID → ID → ID/EXE → EXE → EXE/MEM → MEM → MEM/WB → WB
             ↑                                           ↓
             └──────────── RegisterFile ←─────────────────┘
```

| module module module. | Task duty. |
|---|---|
| IF_Stage و IF_Stage_Reg | A word drive, PC+1, stop and flush. |
| RegisterFile | R0 to R14 with the initial amount of stability number, two combined readings, writing down the trendy edge. |
| Control_Unit | The only location of the opcode interpretation and the production of 9-bit control |
| Condition_Check | Examining bets based on Z,C,N,V |
| ID_Stage و ID_Stage_Reg | Mining fields, Rd’s raw selection for STR, Bubble Control and Carrying Order |
| Val2_Generator | Memory offset, the immediate number rotates and the shift of balance. |
| ALU | Add/ADC/SUB/SBC, Logical Operations and Flags |
| Status_Register | Z, C,N,V is stored on the lower edge of the trend only with S=1 |
| EXE_Stage | Computations and extension offsets with PC bounce markup |
| EXE_Stage_Reg | Register of EXE/MEM |
| Data_Memory و MEM_Stage | 1 RAM 2048×32 without the initial amount. |
| MEM_Stage_Reg | Register of MEM/WB |
| WB_Stage | Selecting memory data or ALU result |
| Hazard_Detection_Unit | ID sources compare with EXE/MEM destinations |
| ARM_FPGA_wrapper | Physical entrances, re-editation and division of the whole. |

In Danger, only PC and IF/ID are fixed; ID control is zero, and ID/EXE keeps a bubble.The older steps continue to stop the wrong path and erase the IF/ID and ID/EXE.

LSL/LSR/ASR/ROR/RX shifts are supported to implement the final testing program. shift is not implemented based on the amount of Rs stability. the C/V flag is zero in reasonable operations under the EXE command.

ROM and real RAM are made in Vivado with Distributed Memory Generator. RAM Type single_port_ram, 32-bit data, depth of 2048, non-verber input/output and no_coe_file_loaded, its behavioral version does not have a basic amount of customization or reset; read before writing can give the XLU of A_ults10.

## Simple simulation.

Built in the project:

```tcl
source scripts/run_sim.tcl
```

The only test is TB_ARM.v; it only has clk, rst and the time of the end, and the ARM samples the module.In this test, the entire CPU is directly matched with the 40ns period; wrapper hardware and button in Bench test is not easy to sample.

Design Top for ARM_FPGA_wrapper and Simulation Top equal TB_ARM. never synthesize the Bench test top. the construction script activates defined ROM, RAM and ILA for hardware, so the unprocessed circuit in optimization is not deleted.

Local implementation with Icarus from the root of the folder:

```bash
bash scripts/run_sim.sh
```

In Vivado, real IPs and debouncer VHDL are used; Icarus performs simple tests, uses behavioral memory and does not sample the shapeper.

## Program and result.

The program is taken from the output_ultimate.coe in your Downloads folder, 47 orders and ROM has been completed to 2048 words with zero.mem and .coe are exactly the same.

| stability. | The final result of the hash. |
|---|---|
| R0 | 00000400 |
| R1 | 80000000 |
| R2 | C0000000 |
| R3 | 00000029 |
| R4 | 00002000 |
| R5 | FFFFFF85 |
| R6 | 0000000A |

R1 to R4 are marked as an upliftor, with four values stored in RAM[1024.1027]. All R0-R6 stability is not set to be regular.

ILA, with 55 probes, controls and data ID/EXE, output ALU, flags, freeze, WB and R0 to R6, shows an accurate map in script/probe_map.txt file.

## Check the situation.

The independent version was implemented with Icarus until the end.In the interim review, R0 to R11 and RAM arranged by reference; keeping PC and IF/ID, bubble, jump destination, flush and rewriting the lower edge of the trend.

ALU amended has previously been reviewed with 4,000 results/perches and Yosys synthesis, the total structure of Top and 55 probes with blackbox interfaces.The real division of the colke, reset both key levels and the implementation of the program through wrapper were also tested with the debouncer behavioral model; it is not temporary in delivery; this is not the equivalent of the actual VHDL or IP.

Vivado 2018.3 wasn’t available in this environment. xpr project itself, real IPs, DRC after the route, Timing and Bitstream should be built and confirmed on your system with scripts. local reports in Results/verification_summary.txt.
