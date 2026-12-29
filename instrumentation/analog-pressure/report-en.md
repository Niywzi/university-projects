# MPX4115 pressure measurement

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 42–49 of the original Persian report.

## Pressure measurement circuit

I designed a circuit in Proteus using an MPX4115 pressure sensor, an STM32F103R6 and an LCD. I connected the sensor output to PA0, the supply pin to 5 V and the ground pin to GND. I used a 16 × 2 character LCD in four-bit mode, as in the previous circuits.

## STM32CubeIDE configuration

I configured PA0 as ADC1_IN0 because the MPX4115 output is analog. The STM32F103 has a 12-bit ADC, so the digital reading ranges from 0 to 4095. Zero represents the minimum input voltage and 4095 the maximum voltage readable by the ADC. In the Proteus simulation I assumed a 5 V ADC reference and used that value in the program.

I reused the LCD pins from the earlier circuits, configuring PB0, PB1, PB2, PB10, PB11 and PB12 as GPIO outputs. I named the pins with preprocessor definitions to improve code readability.

## From ADC reading to pressure

The MPX4115 produces an analog voltage, but the specified display quantity is pressure in kilopascals. I therefore read the ADC, converted the result to voltage and then calculated pressure from the sensor equation.

With a 12-bit reading from 0 to 4095 and a simulated 5 V reference, Vsensor = ADC_value × 5/4095. In the program I used floating-point arithmetic for this conversion. Since the sensor output connects directly to PA0, I took the voltage measured by the ADC as the sensor output voltage.

The MPX4115 has a linear output relationship. In general, Vout = Vs × (0.009P − offset), where Vout is the sensor output voltage, Vs is the supply voltage and P is pressure in kPa.

Dividing by Vs gives Vout/Vs = 0.009P − offset. Adding the offset gives Vout/Vs + offset = 0.009P. Therefore P = (Vout/Vs + offset)/0.009.

## Calibration in Proteus

To match the pressure calculation to the Proteus model I selected one operating point for calibration. Solving the output equation gives offset = 0.009P − Vout/Vs.

At the measured point, P = 67.3 kPa, Vout = 2.62 V and Vs = 5 V. The offset is 0.009 × 67.3 − 2.62/5 = 0.6057 − 0.524 = 0.0817.

I entered this value in the program. Although the result was close, there was still a small difference between the LCD reading and the sensor display. I adjusted the offset slightly. Testing showed that an offset of 0.0815 made the LCD reading agree exactly with the sensor in Proteus. With this adjustment the LCD tracked changes in the simulated pressure with suitable accuracy.

## Firmware and output

I initialized the LCD as in the previous projects and wrote ADC_Read. This function starts conversion with HAL_ADC_Start, waits for completion using HAL_ADC_PollForConversion, reads the result with HAL_ADC_GetValue and stops the ADC.

The program calculates sensor voltage and then pressure using the preceding equations. To display two decimal places I multiplied the pressure by 100 and stored it in an integer. I printed the integer and fractional parts separately, avoiding direct floating-point output.

In the main loop the LCD shows “Pressure” on the first line and the value in kPa on the second. I used HAL_Delay(1000) at the end of the loop to read and refresh the pressure once per second as required.

Changing the MPX4115 pressure in Proteus changed its output voltage. The pressure displayed on the LCD followed the sensor reading exactly. The circuit and program therefore operated correctly.
