# Methane alarm

Simulate a digital gas threshold and check the alarm outputs in both logic states.

[English translation draft](report-en.md) · [Persian report](report-fa.pdf)

## Results and setup

The program reads PA0 and drives PB0. The Proteus gas model also references GasSensorTEP.HEX, which is missing. Use the logic input to test the alarm response.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [methane-alarm.pdsprj](methane-alarm.pdsprj)

[All instrumentation projects](../README.md)
