# Elevator floor display

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 2–10 of the original Persian report.

## Display and buttons

I configured PB0–PB6 as GPIO outputs to send digital signals to the display. PA0–PA2 are assigned to the pushbuttons. PA0 is a GPIO input that reads the start button. The other two inputs generate interrupts to stop the normal count.

The remainder when my student number is divided by 9 is 4, so I configured the system clock for 30 MHz using the high-speed external oscillator (HSE). The figure also shows the microcontroller clock settings in Proteus.

## Flags and segment codes

I declared the flags volatile because their values may change at any time and the latest values must always be read from memory. The started flag controls elevator motion. The locked flag records an external interrupt and locks the output.

A lookup table specifies which pins must be high for each digit, according to the wiring order. For example, 0x3F turns on all the outer segments and leaves the middle segment off to display 0. The function takes the digit, retrieves its hexadecimal code and tests each bit with a bitwise AND. It sets the corresponding pin for a 1 and resets it for a 0.

## Interrupt response

A single HAL_Delay call would block the main program for half a second. If an interrupt occurred during that interval, the count would not stop until the delay ended. The function divides the delay into 10 ms intervals and checks locked after each one. It exits immediately if the lock is set so the system can respond promptly.

A rising edge on PA1 or PA2 indicates a button press. The hardware interrupts the main program and calls this function. PA1 sets locked, stops the elevator by setting started = 0 and displays 1. PA2 does the same but locks the display at 9.

## Main loop

The while loop in main first reads PA0. If active, the elevator starts moving. If no interrupt has occurred and the elevator has started, a for loop counts from 0 to 9. At the start of each iteration it checks locked again so that an interrupt during the display interval causes the loop to exit. Otherwise the new floor is displayed and the delay function waits 500 ms. After 9, the loop ends and the next while iteration starts the count again at zero.

Before entering the while loop the program displays 0 on the seven-segment display. It then enters the loop.

## Simulation

Pressing the first button takes the system out of its initial state. The digits 0 through 9 appear in order at fixed time intervals. When the count ends, the display starts at 0 again and repeats continuously.

Pressing the first interrupt button stops the preceding sequence and displays 1. Pressing the second interrupt button stops the sequence and displays 9.
