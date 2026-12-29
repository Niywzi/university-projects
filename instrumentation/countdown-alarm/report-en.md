# Countdown alarm

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 20–28 of the original Persian report.

## Alarm and LCD connections

I configured PA0 as a GPIO input to read the LogicState value, 0 or 1. PA1 and PA2 are GPIO outputs. PA1 drives the blinking LED and PA2 drives the buzzer. PB11 and PB12 control the LCD’s RS and E pins. The outputs PB0, PB1, PB2 and PB10 connect to D4–D7 to display the time.

The remainder when my student number is divided by 9 is 4. I set the system clock to 30 MHz using HSE. The corresponding Proteus settings are shown in the figure.

## Half-second interrupts

I used TIM3 with an internal clock to avoid blocking the program with HAL_Delay. Substituting the values shown into the timer equation with a 30 MHz clock produces a 2 Hz signal, giving one interrupt every 500 ms.

I declared countdown, half_sec and update_display volatile because they can change at any time. They hold the remaining time, count half-second intervals and indicate when to refresh the display, respectively.

The while loop in main reads the LogicState input on PA0. A logic low resets the system, reloads countdown with 15 and turns off PA1 and PA2.

## Timer callback

Whenever update_display becomes 1, either after a reset or during a timer interrupt, the program formats the message and remaining time with sprintf and displays them on the LCD.

The interrupt function outside the loop first reads PA0. If LogicState is active, counting starts. To activate the buzzer and LED once a second, PA1 and PA2 are cleared during the first half-second. When half_sec reaches 2, one second has elapsed. The program decrements countdown and turns on the LED and buzzer. At zero, PA1 and PA2 remain high, keeping both outputs on continuously.

## Simulation

I assembled the circuit in Proteus as shown. The program waits for LogicState to become 1. Setting LogicState to 1 starts the countdown. The buzzer beeps and the LED flashes once per second. Setting LogicState to 0 resets the count.

Setting LogicState to 1 again restarts the count, flashing and beeping. At zero the light stays on and the buzzer sounds continuously. The circuit remains in this state until LogicState is returned to 0. The display then resets as shown.
