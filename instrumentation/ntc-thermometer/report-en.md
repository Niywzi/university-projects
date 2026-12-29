# NTC thermometer

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 20–26 of the original Persian report.

## Thermistor parameters

I identified dataset 2 as a thermistor. The cftool fit is R(Tc) = 3.05 × 10⁴ exp(−0.05899Tc), where Tc is in degrees Celsius. The thermistor equation R = R₀ exp[β(1/T − 1/T₀)] requires kelvin. I chose a reference temperature of 25 °C, so T₀ = 25 + 273.15 = 298.15 K.

Evaluating the fit at 25 °C gives R₀ = 3.05 × 10⁴ exp(−0.05899 × 25) = 6978 Ω ≈ 6.98 kΩ. Comparing the logarithmic slope of the fit with the standard thermistor model near the reference temperature gives β ≈ 0.05899 × 298.15² = 5244 K.

The parameters are therefore R₀ ≈ 6.98 kΩ, β ≈ 5244 K and T₀ = 298.15 K. Resistance decreases as temperature rises. This negative temperature coefficient identifies an NTC thermistor, as the plot of dataset 2 also shows.

## Voltage divider

I used a variable resistor to simulate the thermistor in Proteus. Since the ADC measures voltage, I converted changes in resistance to changes in voltage with a divider.

A fixed 10 kΩ resistor connects to 5 V. The variable resistor representing the thermistor connects between the output node and ground. The midpoint connects to PA0. Thus Vout = Vs × Rth/(Rfixed + Rth), where Vs = 5 V and Rfixed = 10 kΩ. Reading Vout with the ADC gives Rth = Rfixed × Vout/(Vs − Vout).

## Reference temperature

To test the circuit I set the variable resistance according to the characteristic of dataset 2. At 25 °C, R(25) = 3.05 × 10⁴ exp(−0.05899 × 25) = 6978 Ω. The divider output is 5 × 6978/(10000 + 6978) = 2.05 V. At about 6.98 kΩ the voltmeter should therefore read close to 2.05 V.

## Beta equation

I reused the LCD initialization, command, data, cursor and string routines unchanged. I added only the thermistor calculations. I defined the LCD pins and the circuit parameters at the beginning, using ADC_VREF = 5 V, Rfixed = 10 kΩ, R₀ = 6978 Ω, β = 5244 K and T₀ = 298.15 K.

ADC_Read samples PA0 and returns the digital reading as before. Thermistor_Calculate first converts it to voltage, Vadc = ADC_value × Vref/4095. The divider equation gives Rth = Rfixed × Vadc/(Vs − Vadc).

I then use the beta equation, T = 1/[1/T₀ + ln(Rth/R₀)/β]. The result is in kelvin, so Tc = T − 273.15. LCD_Show_Thermistor prepares the values and displays the measured voltage and thermistor resistance on the first line.

The second line shows the corresponding temperature. As before, I separate the integer and fractional parts for clearer decimal output.

The main loop calls Thermistor_Calculate for voltage, resistance and temperature, followed by LCD_Show_Thermistor to display them. This repeats every 500 ms so changes in resistance update all three readings.

The divider therefore converts changes in thermistor resistance to a voltage the ADC can read. The microcontroller reads the voltage, calculates the resistance and uses the beta equation to display temperature.

## Test at 40 °C

The microcontroller operates correctly. As another example, at 40 °C, T = 40 + 273.15 = 313.15 K. The beta equation gives Rth = 6978 exp[5244(1/313.15 − 1/298.15)] = 3005 Ω ≈ 3.00 kΩ.

The divider output is 5 × 3005/(10000 + 3005) = 1.155 V. To test 40 °C in Proteus, set the variable resistor to about 3.00 kΩ (30%). The voltmeter should read about 1.15 V and the LCD should show a temperature close to 40 °C.
