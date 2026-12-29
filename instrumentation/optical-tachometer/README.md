# Optical tachometer

Count pulses from a slotted disk and signal when the speed exceeds 500 rpm.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The code counts pulses on PA2 over one second. A 24-slot disk gives 500 rpm at 200 Hz. The warning activates above 500 rpm. The original source archive contains the optical pulse-counting firmware. A later archive labeled the ultrasonic proximity program as the tachometer; the original matching firmware is retained here.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [optical-tachometer.pdsprj](optical-tachometer.pdsprj)
- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
