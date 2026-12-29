# Stepper motor positioning

Compare manual stepping and timed positioning for a solar tracker with a return-to-zero function.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The program uses 1.8° per step with a maximum of 100 steps. Reset starts at the 180° limit.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [stepper-positioning.pdsprj](stepper-positioning.pdsprj)
- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
