# Type K thermocouple

Compare a high-gain amplifier with an ideal voltage source to isolate offset error.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

At 40 °C the model gives 1.66 mV. A gain of 500 predicts 0.83 V. The report compares that value with the simulated op-amp output of 1.34 V.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [thermocouple.ioc](thermocouple.ioc)
- [firmware.hex](firmware.hex)
- [thermocouple.pdsprj](thermocouple.pdsprj)

[All instrumentation projects](../README.md)
