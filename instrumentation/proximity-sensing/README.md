# Ultrasonic and infrared sensing

Measure echo duration and display distance alongside an infrared proximity indication.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The firmware combines both sensors on one LCD. PA5 triggers the pulse, PA6 reads the echo and PA7 reads infrared presence. A 580 µs echo corresponds to 10 cm.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

The C file is the application source. Generate the matching HAL project from the CubeMX configuration and review generated headers and interrupt handlers before building in STM32CubeIDE.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For each external sensor model, set Program File to the included `InfraredSensorsTEP.HEX` or `UltraSonicSensor.HEX` as appropriate. The companion library packages have been recovered. See the [model files and setup](sensor-models/README.md).

## Files

- [proximity-sensing.pdsprj](proximity-sensing.pdsprj)
- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)
- [InfraredSensorsTEP.HEX](InfraredSensorsTEP.HEX)
- [UltraSonicSensor.HEX](UltraSonicSensor.HEX)
- [proximity-sensing.dsn](proximity-sensing.dsn)
- [Third-party sensor model files](sensor-models/README.md)

[All instrumentation projects](../README.md)
