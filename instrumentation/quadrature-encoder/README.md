# Quadrature encoder

Compare ×1, ×2 and ×4 edge counting for angular position and speed measurement.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The saved firmware implements ×4 counting with 244 pulses per revolution and 976 counts per revolution. It increments on both edges of both channels. The angle is cumulative modulo one revolution and does not distinguish direction.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [quadrature-encoder.pdsprj](quadrature-encoder.pdsprj)
- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
