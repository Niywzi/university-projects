# Pt100 thermometer

Measure resistance with a four-wire connection and investigate a temperature discrepancy between two models.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

At 1.173 V, 1 mA excitation and a gain of 10 imply 117.3 Ω. The data fit and Proteus Pt100 model give different temperatures.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [pt100.ioc](pt100.ioc)
- [firmware.hex](firmware.hex)
- [pt100.pdsprj](pt100.pdsprj)

[All instrumentation projects](../README.md)
