# Countdown alarm

Use half-second timer interrupts to coordinate a 15-second countdown, LED, buzzer and LCD.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

TIM3 uses PSC = 29999 and ARR = 499 with a 30 MHz timer clock. Check two updates per second and reset with PA0 low.

Use the CubeMX configuration to inspect the pin assignments and timers. The report describes a simulation. Verify the supply, ADC limits and wiring before using physical hardware.

In Proteus, set the microcontroller Program File to the included firmware.hex. Replace any previous absolute paths. For external sensor models, select the corresponding model HEX files separately.

## Files

- [countdown-alarm.pdsprj](countdown-alarm.pdsprj)
- [countdown_alarm.ioc](countdown_alarm.ioc)
- [firmware.hex](firmware.hex)

[All instrumentation projects](../README.md)
