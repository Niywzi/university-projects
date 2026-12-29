# Flow meter

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 35–41 of the original Persian report.

## Measuring flow from pulse frequency

The objective is to measure flow rate using an STM32 microcontroller. Some flow sensors produce a pulse train or square wave. As fluid passes through the sensor, an internal element such as a turbine or small impeller rotates. The sensor produces a pulse for a rotation or for the passage of a specified volume of fluid.

A higher flow rate produces more pulses per unit time and raises the output frequency. In this type of sensor, the output frequency determines flow rate. Counting pulses over a known interval gives the frequency in pulses per second. The sensor calibration then gives the flow rate.

The calibration is f = 7.5Q, where f is the output frequency in hertz and Q is the flow rate in liters per minute. Rearranging gives Q = f/7.5. As the frequency rises, Q increases. For example, 15 Hz corresponds to 2 L/min and 60 Hz to 8 L/min.

## Proteus circuit

I used the CLOCK component to simulate the sensor because it produces a square wave of adjustable frequency. I connected CLOCK to PA0 to count the incoming pulses.

The circuit uses an STM32F103R6 and an LCD in four-bit mode to reduce the pin count. I grounded RW because data are only sent from the microcontroller to the display and no LCD read operation is required. I configured PA0 as an external interrupt input. Each rising edge of the CLOCK waveform generates an interrupt and increments the pulse counter.

## Firmware

I set PA0 to GPIO_EXTI0 in STM32CubeIDE and enabled a pull-down to prevent a floating input. The pin is normally low and the incoming CLOCK pulse produces the rising edge.

The program initializes the LCD and enters its main while loop. Every second it reads the accumulated pulse count. Since an interrupt modifies the counter, I declared it volatile so the microcontroller reads the latest value from memory. HAL_GPIO_EXTI_Callback increments pulse_count for each rising edge on PA0. The number of pulses counted in one second gives the input frequency.

Once a second the program copies pulse_count into a separate variable and clears it to begin the next interval. Interrupts are briefly disabled during this operation so the callback cannot modify the count while it is being read and cleared.

I used integer arithmetic to display a decimal value. The variable frequency_x10 holds ten times the frequency. For example, 20.0 Hz is stored as 200. The program then calculates the flow rate from f = 7.5Q, or Q = f/7.5.

## Simulation tests

To check the circuit I varied CLOCK in Proteus. The required tests were 15, 30 and 60 Hz. Changing the frequency changes the number of pulses reaching PA0 each second and therefore the frequency and calculated flow rate displayed on the LCD.

At 15 Hz, Q = 15/7.5 = 2 L/min.

At 30 Hz, Q = 30/7.5 = 4 L/min. Doubling the frequency doubled the flow rate and the LCD displayed 4 L/min.

At 60 Hz, Q = 60/7.5 = 8 L/min.
