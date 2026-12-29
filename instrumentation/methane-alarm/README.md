# Methane alarm

Simulate a digital gas threshold and check the alarm outputs in both logic states.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The program reads PA0 and drives PB0. The original MQ-4 Proteus sensor model firmware (`GasSensorTEP.HEX`) and companion library files have been recovered. In the MQ-4 component properties, set Program File to the included `GasSensorTEP.HEX`; set the STM32 Program File separately to `firmware.hex`.

The sensor package is from The Engineering Projects. See the [model files and setup](sensor-models/README.md). The simulator is an academic demonstration and does not validate real gas-alarm safety performance.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [methane-alarm.pdsprj](methane-alarm.pdsprj)
- [GasSensorTEP.HEX](GasSensorTEP.HEX)
- [Gas sensor model files](sensor-models/README.md)

[All instrumentation projects](../README.md)
