# Tank level control

Convert a simulated level signal to a percentage and control a motor and status indicators.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The firmware switches the motor on below 25% indicated level. Test both sides of that threshold.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [tank-control.pdsprj](tank-control.pdsprj)

[All instrumentation projects](../README.md)
