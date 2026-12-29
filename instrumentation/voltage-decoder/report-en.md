# Analog sensor display

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 29–37 of the original Persian report.

## Analog input

The analog-to-digital converter (ADC) converts analog voltages to digital values. In STM32CubeMX I opened Analog in the left menu and selected ADC1. Enabling IN0 configures PA0 as an analog input. I also enabled Continuous Conversion Mode for repeated sampling.

I selected 12-bit resolution because the STM32F103 has a native 12-bit ADC. The voltage range is divided into 4,096 levels, numbered 0–4095. PA0 connects to the potentiometer and receives the analog input.

## LCD and clock

PB11 and PB12 are GPIO outputs for the LCD’s RS and E pins. PB0, PB1, PB2 and PB10 are outputs connected to D4–D7 to display text. As before, I used HSE to set the system clock to 30 MHz. The corresponding Proteus clock settings are shown in the figure.

## Converting the reading

I declared adc_val, voltage and sensor_output volatile because continuous sampling can change them at any time. They hold the 12-bit digital reading, calculated voltage and final sensor output, respectively.

Within the main while loop, HAL_ADC_Start and HAL_ADC_PollForConversion are used to sample PA0 continuously and read the value. The voltage is then calculated. I used the specified table to identify the sensor from this voltage and evaluate its corresponding formula.

The listing in the original report shows the implementation. The result is displayed on the LCD.

## Input ranges

I assembled the circuit in Proteus as shown. As the input increases from 0 to 3.3 V, the display follows the specified table.

From 0 to 0.99 V the display shows the temperature sensor reading.

From 1 to 1.99 V it shows the humidity sensor reading.

From 2 to 2.99 V it shows the pressure sensor reading.

From 3 to 3.3 V it shows the gas sensor reading.
