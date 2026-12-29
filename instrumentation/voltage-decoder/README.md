# Analog sensor display

Select temperature, humidity, pressure or gas conversion from the measured voltage range.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

Sweep PA0 from 0 to 3.3 V. The four sensor ranges start at 0, 1, 2 and 3 V.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [voltage-decoder.pdsprj](voltage-decoder.pdsprj)
- [voltage_decoder.ioc](voltage_decoder.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
