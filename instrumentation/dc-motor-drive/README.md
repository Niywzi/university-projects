# DC motor drive

Adjust PWM duty cycle and reverse an L293D motor drive using three buttons and an LCD.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

PA0 and PA1 adjust the duty cycle in 10 percentage point steps. Test direction reversal separately.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [dc-motor-drive.pdsprj](dc-motor-drive.pdsprj)
- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
