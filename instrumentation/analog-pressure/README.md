# MPX4115 pressure measurement

Investigate the transfer function of a simulated pressure sensor and convert ADC readings to pressure.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The firmware uses 5 V for both the simulated ADC reference and sensor supply. Check the sensor model against the conversion in main.c.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [analog-pressure.pdsprj](analog-pressure.pdsprj)

[All instrumentation projects](../README.md)
