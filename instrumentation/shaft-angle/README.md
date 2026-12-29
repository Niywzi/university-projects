# Shaft angle measurement

Convert a potentiometer reading to angular position and estimate angular resolution.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The revised source archive contains a dedicated shaft-angle application, matching CubeMX configuration and compiled firmware. The PA0 ADC reading is converted to an integer angle from 0 to 270 degrees. PA1 drives the LED when the calculated angle is strictly between 180 and 270 degrees (the LED is off at 270 degrees). The LCD displays both the angle and ADC count. This endpoint behavior is a small difference from the report's description.

Use the original potentiometer circuit `shaft-angle.pdsprj` and set its STM32 Program File to the included `firmware.hex`. The later saved circuit `shaft-angle-revised.pdsprj` is also included. It contains additional components and was saved with the dedicated firmware filename. If that model needs the ultrasonic library, use the [proximity-sensing files](../proximity-sensing/README.md).

To rebuild, generate the HAL project using `controller.ioc` and integrate `main.c` with the generated headers and interrupt support. The source and firmware were recovered from the same revised archive. A new compile and Proteus simulation have yet to be run.

## Files

- [shaft-angle.pdsprj](shaft-angle.pdsprj)
- [shaft-angle-revised.pdsprj](shaft-angle-revised.pdsprj)
- [main.c](main.c)
- [controller.ioc](controller.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
