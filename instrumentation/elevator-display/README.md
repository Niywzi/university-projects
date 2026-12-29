# Elevator floor display

Use external interrupts to override a seven-segment floor sequence.

[English translation draft](report-en.md) · [Persian report](report-fa.pdf)

## Results and setup

Start with PA0 and test interrupts on PA1 and PA2. They should lock the display at 1 and 9 respectively.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [elevator-display.pdsprj](elevator-display.pdsprj)
- [elevator_display.ioc](elevator_display.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
