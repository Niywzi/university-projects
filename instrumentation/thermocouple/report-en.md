# Type K thermocouple

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 14–19 of the original Persian report.

## Type K identification

I identified dataset 3 as a thermocouple and fitted E(T) = 0.041T + 0.02007 using cftool. The general relationship is E = α(T − T₀). Here α is the slope of voltage against temperature. The coefficient of T gives α = 0.041 mV/°C = 41 µV/°C.

The intercept is very small, so it can be attributed to approximation error or measurement offset. We can treat the thermocouple characteristic as approximately linear. Comparing the slope with a thermocouple sensitivity table gives a close match to type K, whose sensitivity is about 41 µV/°C.

To simulate the output in Proteus I used a small DC voltage source set according to the fit. At 40 °C, E(40) = 0.041 × 40 + 0.02007 = 1.66007 mV. I therefore set the source representing the thermocouple to 1.66 mV.

## Signal conditioning

I designed a noninverting amplifier with a gain of 500 to bring the voltage into a suitable ADC range. I selected RG = 1 kΩ and RF = 499 kΩ, giving 1 + RF/RG = 500.

The amplified output is Vout = gain × E = 500 × 1.66 mV = 0.83 V. At 40 °C the amplifier should therefore produce approximately 0.83 V. The simulated output, however, was about 1.34 V.

This difference arises from the small thermocouple voltage and high circuit gain. With a millivolt-level input the internal op-amp offset has a large effect. The gain of 500 amplifies the error and raises the output above the theoretical 0.83 V.

I therefore simulated the conditioning circuit using a voltage-controlled voltage source (VCVS) with gain 500. This allows its behavior to be examined without offset error. With this amplifier the circuit works correctly and displays 40 °C.

## Program structure

I followed the same structure as before. I reused the functions for LCD initialization, commands, data, cursor positioning and text output unchanged, using them to print the thermocouple values.

At the beginning I specified Vref = 5 V, conditioning gain = 500, α = 0.041 mV/°C and offset = 0.02007 mV, using the previously fitted coefficients.

adc_value holds the digital ADC reading. The variables v_adc, v_tc, e_mv and temp hold the conditioned voltage, actual thermocouple voltage, thermocouple voltage in millivolts and calculated temperature. As before, ADC_Read samples the voltage at PA0 and returns the digital value for the calculations.

## Converting millivolts to temperature

Thermocouple_Calculate reads the ADC and converts its digital value to voltage, Vadc = ADC_value × Vref/4095. This is the amplified output, so I divide by the conditioning gain and convert to millivolts, Etc = (Vadc/gain) × 1000. The thermocouple characteristic then gives T = (Etc − 0.02007)/0.041.

LCD_Show_Thermocouple prepares these values for display. The first line shows the amplified output and the second shows the actual thermocouple voltage and calculated temperature. As before, I separate integer and fractional parts to display decimal numbers correctly.

In the main loop I call Thermocouple_Calculate to calculate voltage and temperature, then LCD_Show_Thermocouple to display them. This repeats every 500 ms so changing the DC source updates the displayed temperature.

The program thus reads the amplified voltage through the ADC, removes the effect of the conditioning gain, recovers the thermocouple voltage and displays the corresponding temperature.
