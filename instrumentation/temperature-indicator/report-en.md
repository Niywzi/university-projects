# Temperature indicator

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 11–17 of the original Persian report.

## Thermistor circuit

I assembled the specified circuit in the simulation software using an NTC thermistor. At 0 °C the voltage is low. As the temperature rises, the resistance decreases and the voltage increases.

When the temperature reaches 17 °C, the voltage exceeds 1.25 V and the red light turns on as expected. Only the red light remains on as the voltage rises toward 2.5 V.

When the temperature reaches 41 °C, the voltage exceeds 2.5 V. As expected, the red light turns off and the blue light turns on. Only the blue light remains on until the voltage reaches 3.75 V.

When the temperature reaches 71 °C, the voltage exceeds 3.75 V and both the red and blue lights turn on as expected. Both remain on as the temperature and hence the voltage increase further.

## Potentiometer test

For comparison and verification I also tested the original circuit exactly as specified, using a potentiometer. Below 25% of the input range neither light turns on. Between 25% and 50% the red light turns on.

When the input is between 50% and 75% of the range, the blue light turns on. Above 75% both lights turn on. The original circuit therefore behaves exactly like the circuit built with the NTC thermistor.
