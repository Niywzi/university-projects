# Pt100 thermometer

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 5–13 of the original Persian report.

## RTD coefficients

I identified dataset 1 as an RTD. Its characteristic is R(T) = Rref(1 + α₁T + α₂T²). The cftool fit is R(T) = −5.908 × 10⁻⁵ T² + 0.3917T + 99.89.

Comparing coefficients gives Rref = 99.89 Ω from the constant term. Dividing the coefficient of T by Rref gives α₁ = 0.3917/99.89 = 0.00392 °C⁻¹. Dividing the coefficient of T² by Rref gives α₂ = −5.908 × 10⁻⁵/99.89 = −5.91 × 10⁻⁷ °C⁻².

The resistance at 0 °C is approximately 100 Ω, indicating a Pt100. The value of α₁ is also close to the temperature coefficient of platinum, so I take platinum to be the sensing material.

## Four-wire measurement

I placed a PT100-RTD in Proteus. It has four terminals. E+ and E− carry the excitation current, while S+ and S− measure the voltage across the RTD. VRTD = I × RRTD = 0.001 × RRTD.

Since the output is in millivolts, I amplified it before the ADC using a noninverting amplifier. Its gain is 1 + RF/RG. I chose RG = 10 kΩ and RF = 90 kΩ for a gain of 1 + 90/10 = 10. Thus Vout = 10 VRTD = 10 × 0.001 × RRTD = 0.01 RRTD.

I connected the amplifier output to PA0 on the STM32 in Proteus and configured it as ADC1_IN0 in STM32CubeIDE so the microcontroller could read the amplified RTD voltage. The figure on page 7 shows the circuit in Proteus.

## LCD interface

To display the calculated values, I connected RS, E and D4–D7 on the LCD to the microcontroller GPIO pins. I defined the LCD pins and circuit parameters in the STM32 program. The variable adc_value stores the ADC reading. Additional variables store the measured voltage, actual RTD voltage, RTD resistance and corresponding temperature.

I wrote several LCD functions. lcd_enable generates the enable pulse. lcd_send_4bits places four bits on D4–D7. In four-bit mode each command or data byte is sent in two stages. lcd_send_cmd clears RS so the LCD interprets the byte as a command. lcd_send_data sets RS so it displays a character.

lcd_init waits briefly for the LCD to become ready, sets four-bit, two-line mode, turns on the display and clears it. lcd_put_cur sets the cursor position. lcd_send_string sends the characters of a string one by one to display the text.

## Voltage and resistance

In ADC_Read, I start the ADC with HAL_ADC_Start, wait for conversion with HAL_ADC_PollForConversion, read the digital value using HAL_ADC_GetValue and finally stop the ADC.

I convert the reading to voltage using Vadc = ADC_value × Vref/4095. The reference in this circuit is 5 V, so I set Vref to 5. The ADC is connected to the op-amp output, so Vadc is the amplified output of the conditioning circuit. I divide by the gain to obtain VRTD = Vadc/10. With a 1 mA current, RRTD = VRTD/0.001.

RTD_Calculate reads the ADC and calculates the ADC voltage, actual RTD voltage and resistance in sequence. It then uses the RTD characteristic to find the corresponding temperature.

## Temperature calculation

Rearranging RRTD = Rref(1 + α₁T + α₂T²) gives α₂T² + α₁T + (1 − RRTD/Rref) = 0. In RTD_Calculate I first store the discriminant α₁² − 4α₂(1 − RRTD/Rref) in delta. If positive, T = (−α₁ + √delta)/(2α₂). This converts the measured voltage to resistance and then temperature. LCD_Show_RTD prepares the calculated values for display.

In main I initialize HAL, the system clock, GPIO and ADC. I calibrate the ADC, initialize the LCD and display the initial message. The main loop calls RTD_Calculate to obtain voltage, resistance and temperature, then LCD_Show_RTD to display them. A short delay sets a suitable refresh rate.

## Voltage check and model discrepancy

In the Proteus simulation the voltmeter reads approximately 1.17 V at the op-amp output. The LCD shows approximately the same voltage, indicating that the microcontroller reads the circuit output correctly through the ADC.

To check the resistance, RRTD = Vout/(gain × I). Substituting the displayed voltage gives 1.173/(10 × 0.001) = 117.3 Ω.

The program also displays approximately 117 Ω. The microcontroller uses the characteristic obtained from the dataset to calculate the corresponding temperature. This gives an LCD reading of about 44.8 °C.

The displayed temperature differs from the sensor setting because the Proteus PT100-RTD uses its own internal model, whereas the STM32 uses coefficients obtained from the dataset. At 40 °C the two models give different resistances. The calculated temperature therefore differs slightly from the RTD setting. Additional examples at different temperatures appear in the original figures.
