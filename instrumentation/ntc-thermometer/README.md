# NTC thermometer

Estimate the thermistor beta parameter and convert the divider voltage to temperature.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

For the 25 °C test, set the thermistor equivalent to 6.98 kΩ. The predicted divider voltage is about 2.05 V.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [ntc_thermometer.ioc](ntc_thermometer.ioc)
- [firmware.hex](firmware.hex)
- [ntc-thermometer.pdsprj](ntc-thermometer.pdsprj)

[All instrumentation projects](../README.md)
