# Bridge pressure readout

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 32–34 of the original Persian report.

## Wheatstone bridge

In a balanced Wheatstone bridge with equal resistors, the differential voltage is [R/(R + R) − R/(R + R)]Vin = 0. The resistive pressure sensor changes resistance with pressure. This unbalances the bridge and produces a nonzero differential voltage. The AD620 has a high input resistance, so connecting it to the bridge has little effect on the measured voltage.

## Gain and output limits

First calculate RG = 49.9 kΩ/(100 − 1) ≈ 504 Ω. If pressure changes the resistance, the two divider voltages are 5 × 3/(3.3 + 3) = 2.38 V and 5 × 3/(3 + 3) = 2.5 V. The difference is 0.12 V. A gain of 100 would give 12 V.

The amplifier has a 5 V supply and cannot deliver 12 V. Its output cannot reach the positive rail, so we expect less than 5 V. I built the circuit shown in the figure.

## ADC code

As expected, the output was below 5 V. Vout = 3.83 V. If we connect the output to an 8-bit ADC with a range of 0–255, the corresponding code is (3.83/5) × 255 ≈ 195. Since 195 = 128 + 64 + 2 + 1, the binary code is 11000011.
