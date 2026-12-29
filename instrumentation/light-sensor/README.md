# Light sensor

Compare the analog and digital outputs of an LDR module against a software threshold.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

Compare the digital signal with the averaged ADC result at a software threshold of 2000 counts.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. The saved circuit references Proteus’s generic LDR model. The extra Electronics Tree LDR model from the course archive is included as an optional dependency for experimentation. See the [model files and setup](sensor-models/README.md).

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [light-sensor.pdsprj](light-sensor.pdsprj)
- [Optional LDR model files](sensor-models/README.md)

[All instrumentation projects](../README.md)
