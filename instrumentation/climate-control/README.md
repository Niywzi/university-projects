# Temperature and humidity control

Read a DHT11, edit setpoints and test the fan and humidity control outputs.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The humidifier turns on below its setpoint. Fan duty increases by five percentage points per degree above the target until the limit.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

The main program reads the DHT11 directly on PA5. The optional driver offers a separate implementation for STM32F1 and requires a timer. It is not linked into the supplied firmware.

## Files

- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [climate-control.pdsprj](climate-control.pdsprj)
- [mk_dht11.c](optional-driver/mk_dht11.c)
- [mk_dht11.h](optional-driver/mk_dht11.h)

[All instrumentation projects](../README.md)
