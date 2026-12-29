# Notch filter

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 9–10 of the original Persian report.

## Transfer function

For the series LC branch, Vout/Vin = (1/Cs + Ls)/(R + 1/Cs + Ls) = (1 + LCs²)/(1 + RCs + LCs²).

To reject a frequency we set the numerator to zero, giving C = 1/(Lf²). For L = 100 mH and f = 50, C = 4 mF.

## Effect of the notch

The notch filter removes a specific frequency from the output. In practice it also attenuates neighboring frequencies. A notch filter is useful in systems with interference at a particular frequency when we want to remove that interference.

## Improving performance

One way to improve the response is to use high-quality inductors and capacitors. Extra series resistance in the inductor or poor construction can shift the notch away from the desired frequency. Adjustable components offer another solution. Their values can be fine-tuned after assembly to place the notch exactly at 50 Hz.
