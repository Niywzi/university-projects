# LM75 digital thermometer

Read the LM75 over I²C and display the temperature on an STM32 Blue Pill.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The LM75 uses address 0x48 with all address pins low. Check PB6 for SCL and PB7 for SDA.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [lm75.ioc](lm75.ioc)
- [firmware.hex](firmware.hex)
- [lm75.pdsprj](lm75.pdsprj)

[All instrumentation projects](../README.md)
