# Flow meter

Convert a pulse train into flow rate and test the result at three input frequencies.

[English translation draft](report-en.md) · [Persian report](report-fa.pdf)

## Results and setup

The code implements Q = f/7.5. Input frequencies of 15, 30 and 60 Hz correspond to 2, 4 and 8 L/min. The circuit is documented in the report. No editable Proteus project was found.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
