# Optical tachometer

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 50–57 of the original Persian report.

## Simulating an optical counter

Since Proteus does not provide the optical counter directly, I used a pulse generator as specified to simulate the sensor output. Its output connects to PA2, configured as GPIO_EXTI2 to generate an external interrupt on each rising edge.

The specified disk slot count is N = 20 + (student number modulo 10) = 24. The sensor therefore produces 24 pulses per revolution. The microcontroller counts incoming pulses over a timer-defined interval, then calculates pulse frequency and motor speed.

Speed in rpm = 60f/N = 60f/24 = 2.5f. For a 100 Hz input this gives 2.5 × 100 = 250 rpm.

The first LCD line displays input frequency and the second shows motor speed in rpm. PA1 drives a warning LED. Above 500 rpm the LED flashes. At or below 500 rpm it remains off.

## Speed limits

I set the measurement interval to one second. The smallest detectable frequency change is therefore one pulse per second, or 1 Hz. The minimum nonzero speed is 60 × 1/24 = 2.5 rpm. Each additional pulse in a one-second interval changes the calculated speed by 2.5 rpm.

The timer itself does not directly limit the maximum speed because it only defines the measurement window. The principal limits are the external interrupt processing rate and the data type of the pulse counter. I used a 32-bit variable, which gives a very large theoretical counting capacity.

## Simulation results

As the pulse generator frequency increases, the LCD speed increases in proportion to the calculated relationship. At speeds above 500 rpm the warning LED flashes. The circuit and program therefore perform the required optical counter simulation and angular speed measurement.

## Program operation

I declared pulse_count volatile because the external interrupt changes it and the main program must read the latest value. The variables frequency and rpm hold the input frequency and motor speed. The update_lcd flag indicates when a new value should be displayed.

PA2 is an external interrupt input. Each rising edge from the pulse generator invokes the interrupt routine and increments pulse_count by one. This counts incoming pulses during the specified interval.

TIM3 establishes a fixed measurement interval. At the end of each interval the timer callback takes pulse_count as the input frequency because the interval is one second. It then calculates rpm = frequency × 60 / SLOT_NUMBER. I set SLOT_NUMBER to 24 for the 24 slots. The program resets pulse_count after the calculation to begin counting the next interval.

The alarm routine checks rpm. Above 500 rpm it toggles PA1 to flash the LED. At or below 500 rpm it clears PA1 and the LED remains off.

The main loop checks update_lcd. When it equals 1, the program prints frequency on the first line and rpm on the second. It clears update_lcd so the display refreshes only after a new calculation.

## Changes from the angle measurement circuit

In STM32CubeIDE the main program no longer uses PA0 as ADC1_IN0 for the potentiometer. PA2 is now GPIO_EXTI2 and each rising edge from the pulse generator generates an interrupt to count the pulses.

I added TIM3 to create a one-second measurement interval. At the end of each interval, the number of pulses gives the frequency. The disk slot count then determines rpm. PA1 remains an LED output, but its function changes. In the first circuit the LED stayed on above 180°. Here it flashes above 500 rpm as a high-speed warning.

In Proteus I removed the potentiometer and connected a pulse generator with an amplitude of 3.3 V to PA2. The LCD wiring stayed the same. Only the displayed quantities changed.

In the program I removed ADC sampling and used an external interrupt for pulse counting. HAL_GPIO_EXTI_Callback increments pulse_count on each pulse. The TIM3 interrupt uses the one-second count to calculate frequency and speed. The main change is therefore the replacement of the analog potentiometer input with digital pulses.
