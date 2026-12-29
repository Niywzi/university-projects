# Elevator floor display

Use external interrupts to override a seven-segment floor sequence.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The report specifies testing interrupts on PA1 and PA2, which should lock the display at 1 and 9 respectively. The archived elevator image is also present in the motor-control submission. It is retained here under its original project association. The behavior of that binary has yet to be confirmed in Proteus.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [elevator-display.pdsprj](elevator-display.pdsprj)
- [elevator_display.ioc](elevator_display.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
