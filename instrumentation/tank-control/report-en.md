# Tank level control

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 50–59 of the original Persian report.

## Level simulation and motor drive

I used a potentiometer in Proteus to simulate the water level in the tank. I connected its output to the microcontroller ADC to read the analog level signal.

I used an L293D driver for the DC motor because the microcontroller pins cannot supply the required current and should only generate control signals. The LCD continuously displays the percentage of the tank filled and the current motor state.

I used two LEDs to indicate alarm and normal conditions. The red LED connects to PA1 and the green LED to PA4. Below 25% the tank level is critical. The motor and red LED turn on and the green LED stays off. At or above 25% the level is sufficient. The motor turns off, the green LED turns on and the red LED turns off.

## STM32CubeIDE configuration

I configured PA0 as ADC1_IN0 to read the potentiometer. I assigned PA6 to TIM3_CH1 to generate PWM for the driver Enable pin. PA2 and PA3 are digital outputs for IN1 and IN2. PA1 and PA4 drive the red and green LEDs. The LCD pins are also digital outputs.

I used timer 3 for PWM with a prescaler of 7 and a period register of 999. With an 8 MHz system clock, fPWM = 8,000,000 / [(7 + 1)(999 + 1)] = 1000 Hz, or 1 kHz.

The timer compare value determines motor speed. With the period set to 999, a compare value of 0 gives zero duty cycle and stops the motor. A compare value of 999 represents the 100% setting and runs the motor at full speed.

## Program operation

I included stdio.h and string.h so that I could prepare the LCD messages using snprintf. I defined the LCD, LED and motor pins with preprocessor definitions for convenient use throughout the code.

The three main variables are adc_value for the raw ADC reading, level_percent for the percentage of the tank filled, and motor_on for the on or off state of the motor.

I wrote ADC_Read to sample the potentiometer. It starts conversion, waits for completion and retrieves the reading. The program uses level_percent = adc_value × 100/4095. The 12-bit ADC ranges from 0 to 4095, corresponding to 0% and 100% tank level respectively.

Motor_Apply takes the required motor state as its input. A value of 1 means the level is below 25% and the motor must run. The program sets the timer compare value to 999, IN1 high and IN2 low. An input of 0 means the level is sufficient. The program clears the compare value, IN1 and IN2 to stop the motor.

LED_Apply controls the indicators. A running motor indicates low water, so the red LED turns on and the green LED turns off. A stopped motor indicates a satisfactory level, so the green LED turns on and the red LED turns off.

LCD_Update shows the tank level percentage on the first line and the motor state as ON or OFF on the second.

The main loop reads the ADC, converts the reading to a percentage and evaluates the control condition. Below 25% it sets motor_on to 1. At or above 25% it sets motor_on to 0. It then calls Motor_Apply, LED_Apply and LCD_Update to refresh the motor, indicators and display. The loop runs continuously, so changes to the potentiometer are immediately reflected on the LCD and at the motor.

## Simulation results

With the potentiometer set low and the displayed level below 25%, the motor starts and the LCD shows “Motor: ON”. The red LED is on.

Increasing the potentiometer until the indicated level reaches or exceeds 25% stops the motor. The LCD shows “Motor: OFF”. The green LED lights and the red LED turns off, indicating a satisfactory water level.

The system therefore read the tank level through the ADC, converted it to a percentage and controlled the DC motor and LEDs correctly using the 25% threshold.
