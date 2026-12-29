# Temperature and humidity control

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 8–26 of the original Persian report.

## DHT11 temperature and humidity sensor

The DHT11 measures ambient temperature and humidity. Its main advantage over many analog sensors is that it transmits its readings digitally.

The device contains two sensing elements and an internal processing circuit. The electrical properties of the humidity-sensitive element change with ambient humidity. An internal temperature sensor such as an NTC thermistor measures temperature. Both quantities are converted to electrical signals and processed inside the DHT11. The sensor uses internal calibration coefficients and sends the microcontroller ready-to-use temperature and humidity values.

The DHT11 communicates over a single digital data line. The same pin transmits and receives data. The microcontroller begins a read request by holding the line low for a specified time. It then releases the line and the sensor sends an initial response to indicate that it is ready.

The DHT11 then sends a 40-bit packet. The order is the integer part of humidity, fractional part of humidity, integer part of temperature, fractional part of temperature and finally a checksum byte. The fractional parts are usually zero because the DHT11 has lower resolution than sensors such as the DHT22.

The sensor encodes zeros and ones by pulse duration. For each bit it briefly pulls the data line low and then drives it high. A short high pulse represents zero and a longer high pulse represents one. The microcontroller must therefore measure the pulse widths.

After receiving 40 bits, the program checks the checksum by adding the first four bytes and comparing the result with the fifth. If they agree, the readings can be displayed on the LCD or used to control the outputs. A mismatch indicates a communication error and the reading should be discarded.

In this project the DHT11 sends the current temperature and humidity to the STM32. The microcontroller compares them with their respective setpoints and controls the heater, humidifier and fan. The DHT11 is therefore the main source of information for the control decisions.

## Proteus circuit

I used an STM32F103R6, a DHT11, a character LCD, three pushbuttons, two LEDs and a DC motor. I connected the DHT11 supply and ground pins to power and ground, and DATA to PA5.

I connected the LCD in four-bit mode. Only D4–D7 carry data, reducing the number of microcontroller pins required. RS and E connect to output pins.

The first pushbutton increases the selected setpoint, the second decreases it and the third changes the menu. A red LED represents the heater and a blue LED represents the humidifier. The DC motor simulates a ventilation fan. Its control signal comes from a microcontroller PWM output, so adjusting the duty cycle changes the simulated fan speed.

## STM32CubeIDE configuration

I assigned PA5 to the DHT11. It operates as an output while sending the start signal and then switches to input mode to receive the sensor response and data. A single wire serves both functions.

I configured PA0, PA1 and PA4 as digital inputs for Up, Down and Menu. Internal pull-downs hold each pin low when released. A press produces a logic high that the program can detect.

PA2 drives the red heater LED and PA3 drives the blue humidifier LED. The program directly sets the corresponding output high when its activation condition is met and clears it otherwise.

I used TIM3 in PWM mode for DC fan speed control. I set the period register to 999 so the duty cycle could be controlled from 0 to 100%. TIM2 provides the microsecond delays required by the DHT11 protocol.

## Program structure and display

I included the required libraries and used preprocessor definitions for the LCD, buttons, DHT11 and output pins to simplify their use throughout the program.

The variables temperature and humidity hold the sensor readings. The variables temp_setpoint and hum_setpoint hold the targets. The variable mode determines the current menu.

In mode 0 the main screen displays current temperature, current humidity and both setpoints simultaneously. In mode 1 the Up and Down buttons adjust the temperature setpoint. In mode 2 they increase or decrease the humidity setpoint.

The LCD functions send commands and data to the four-bit display. After initialization they place text on the first and second lines. To keep characters from a previous message from remaining on screen, the line printing function first fills the entire line with spaces and then writes the new text.

## Reading the DHT11

The microcontroller configures DATA as an output and holds it low for the required time to start a reading. It then releases DATA, switches it to input mode and waits for the response. On receiving the initial response, the program reads the 40 data bits.

Each bit begins with a low pulse followed by a high pulse. The program measures each high pulse and uses a threshold to distinguish a short pulse, representing zero, from a longer pulse, representing one.

The program assembles the 40 bits into five bytes. It calculates the checksum by adding the first four bytes and comparing the result with the fifth. If they match, the program accepts the data and stores humidity and temperature in their respective variables. It rejects a failed checksum to prevent incorrect readings from controlling the outputs.

## Menu and control logic

Each press of Menu increments mode. If it exceeds 2 the program returns to 0. In temperature adjustment mode, Up increases temp_setpoint and Down decreases it. The program restricts the target to a defined range to prevent unrealistic values. In humidity mode the same buttons adjust hum_setpoint. On the main screen they do not change either setpoint. The display simply shows current and target values.

After acquiring both measurements, the program calls Control_Update. If the measured temperature is below its setpoint, the heater turns on and the red LED lights. At or above the target the heater switches off.

The program compares measured humidity with its setpoint in the same way. Below the target the humidifier turns on and the blue LED lights. At or above the target the humidifier switches off.

The DC fan runs when ambient temperature exceeds the target. The program calculates the difference between the current temperature and its setpoint and increases the PWM duty cycle according to this difference. A larger difference gives a higher duty cycle and a faster motor. At or below the temperature setpoint the duty cycle is zero and the fan remains off.

## Simulation results

In Proteus the DHT11 sent temperature and humidity to the microcontroller and the LCD displayed both readings. The current temperature was below the 30 °C target, so the heater and red LED turned on. Humidity was above the 50% target, so the humidifier and blue LED stayed off. The fan remained off because the ambient temperature did not exceed the target.

Pressing Menu opened the temperature setting screen. The LCD displayed the temperature adjustment message and the Up and Down buttons changed the target.

To test the fan I set the sensor temperature above the target. The heater turned off and the motor PWM output became active. The DC motor started rotating and the simulation displayed its speed. The fan therefore provided ventilation when the temperature exceeded the target. Increasing the temperature difference increased the motor speed in steps.

Pressing Menu again opened the humidity adjustment screen and allowed the humidity target to be changed. One further press returned to the main screen. When the humidity target was raised above the current humidity, the blue LED turned on. All parts of the circuit and program operated correctly.
