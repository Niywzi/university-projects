# Shaft angle measurement

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 46–49 of the original Persian report.

## Simulating shaft rotation

I used a potentiometer to simulate the shaft angle. The wiper connects to PA0, configured as ADC1_IN0 to read the analog input. I used an LCD to show the angle. PB0, PB1, PB2 and PB10 connect to D4–D7. PB11 and PB12 control RS and E respectively. PA1 is a digital output for the LED.

## Converting the ADC reading

The program first reads the ADC on PA0. The 12-bit ADC returns values from 0 to 4095. I convert this value to an angle between 0° and 270° using angle = ADC_value × 270/4095. A reading of 0 therefore gives 0° and 4095 gives 270°.

The first LCD line shows the angle and the second shows the ADC reading. If the calculated angle exceeds 180°, PA1 goes high and the LED turns on. Otherwise the LED stays off.

## Theoretical and practical resolution

The angular span is 270° and there are 4095 intervals between the ADC endpoints. The angular resolution is 270/4095 = 0.0659°. A one-count change therefore represents approximately 0.066°.

This is the theoretical ADC resolution. In Proteus the potentiometer is adjusted as a percentage, so we cannot change the ADC value by a single count. The smallest adjustment is 1%. Over the 0–270° span this corresponds to 1% × 270° = 2.7°. In ADC counts, 1% × 4095 = 40.95 ≈ 41.

The smallest practical angle change in this simulation is therefore approximately 2.7°. The value 0.066° describes the theoretical ADC resolution, while the percentage adjustment limits what we can observe in Proteus. Each percentage point produces an observed change of between 2° and 3°.
