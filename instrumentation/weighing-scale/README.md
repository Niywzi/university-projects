# Digital weighing scale

Calibrate a 2 kg bridge scale, implement tare and compare filter settings under sudden loading.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

Run the MATLAB calibration script for five loads from 0 to 2 kg. The nominal sensitivity is 2.5 V/kg. In Proteus, tare at 1.00 kg and apply 1.46 kg to check the 0.46 kg net reading.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [weighing_scale.ioc](weighing_scale.ioc)
- [firmware.hex](firmware.hex)
- [weighing-scale.pdsprj](weighing-scale.pdsprj)
- [weighing_scale.m](weighing_scale.m)

[All instrumentation projects](../README.md)
