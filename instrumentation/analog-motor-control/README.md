# Analog motor control

Map a potentiometer to TIM3 PWM and reverse an L298 motor drive with a button.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

All three saved versions of the original archive contain the same HEX image in both the elevator and motor-control directories. The analog motor circuit references a distinct file named `HW3 Q2 STM.hex`. That image and the application's C source were not found in the course directory or archives. The duplicate image is excluded from this folder until a matching firmware can be recovered or rebuilt.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

## Files

- [analog-motor-control.pdsprj](analog-motor-control.pdsprj)
- [analog_motor_control.ioc](analog_motor_control.ioc)

[All instrumentation projects](../README.md)
