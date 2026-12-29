# Temperature sensor identification

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 2–4 of the original Persian report.

## Characteristic curves

I imported all three datasets into MATLAB and plotted each characteristic curve using cftool. I identified the sensor from its output units and the shape of the curve.

## First dataset

The first dataset gives resistance, so I plotted resistance against temperature and fitted a second-degree polynomial. Resistance increases almost linearly with temperature.

R(T) = −5.908 × 10⁻⁵ T² + 0.3917T + 99.89.

The resistive output is approximately 100 Ω at 0 °C. This identifies dataset 1 as a resistance temperature detector (RTD).

## Second dataset

Dataset 2 also gives resistance, but the plot shows an exponential decrease as temperature increases. I used an exponential fit.

R(T) = 3.05 × 10⁴ exp(−0.05899T).

The sensor is a thermistor. Since its resistance decreases with rising temperature, it is a negative temperature coefficient (NTC) thermistor.

## Third dataset

Dataset 3 gives voltage in millivolts. The characteristic curve shows that the output voltage increases almost linearly with temperature. I fitted a first-degree polynomial.

V(T) = 0.041T + 0.02007.

The slope gives the sensitivity, α = 0.041 mV/°C = 41 µV/°C. A millivolt-level output that varies almost linearly with temperature identifies dataset 3 as a thermocouple.
