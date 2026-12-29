# RC band-pass filter

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 2–8 of the original Persian report.

## High-pass stage

For the high-pass filter, C = 10 µF. The divider gives Vout/Vin = R/(1/Cs + R) = RCs/(RCs + 1). The break point is 1/RC. Setting 1/RC = 20 gives R = 1/(20C) = 5 kΩ.

## Low-pass stage

For the low-pass filter, Vout/Vin = (1/Cs)/(1/Cs + R) = 1/(RCs + 1). The break point is 1/RC. Setting 1/RC = 200 with C = 470 nF gives R = 10,638.3 Ω, approximately 10.6 kΩ.

## Cascaded stages

Cascading the high-pass and low-pass stages produces a band-pass filter. In effect, we allow frequencies between 20 and 200 Hz to pass. That was the design objective.

The center frequency is the geometric mean, √(20 × 200) ≈ 63.246 Hz. The bandwidth is 200 − 20 = 180 Hz. The quality factor is Q = 63.246/180 ≈ 0.351.

## Circuit model

I drew the circuit in Simulink using the resistor and capacitor values calculated in the preceding sections. The figure on page 5 shows the output for a pulse input.

To analyze the frequency response I plotted the Bode diagram. The graph shows the filter passing frequencies between 21.4 and 186 Hz. I attributed this discrepancy to the Simulink circuit. For a more precise analysis I plotted the Bode diagram using the calculated transfer functions.

## Transfer function model

I used Transfer Fcn blocks for the high-pass and low-pass stages. To plot the frequency response I used Control System Designer. The Bode diagram shows that the resulting band-pass filter passes frequencies from 20 to 200 Hz. To locate the −3 dB points accurately, I applied frequency markers.

The markers show cutoff frequencies of 20 and 200 Hz at approximately −3 dB. The lower the frequency below 20 Hz, the greater the attenuation. Frequencies close to 20 Hz, such as 18 and 19 Hz, are attenuated less.

Similarly, above 200 Hz the attenuation increases with frequency. Signals at several kilohertz are almost completely rejected, whereas a signal at 210 Hz is attenuated only slightly. Frequencies between 20 and 200 Hz are described as passing without attenuation.
