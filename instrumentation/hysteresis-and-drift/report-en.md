# Hysteresis and drift

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 17–20 of the original Persian report.

## Increasing and decreasing inputs

I first plotted the data in the file. The graph shows that the sensor exhibits hysteresis.

## Dead zone

The dead zone is described here as the region where the maximum hysteresis output is zero. When the input is increased or decreased from zero, the output initially remains unchanged. This band is called the dead zone. The graph and the tabulated data give a dead zone of 1.5 mm for this sensor.

## Hysteresis error

I calculated and plotted the hysteresis error at each input and found the maximum error as a percentage of full scale. The maximum is 1.8000 V, or 21.43% of full scale. Its magnitude relative to full scale confirms that the sensor exhibits hysteresis.

## Temperature drift

Zero drift is the change in intercept. To calculate it, compare the voltages at zero displacement at the two temperatures. The difference is 0.16 V.

Sensitivity drift is the change in slope. Comparing the two slopes gives 0.36 − 0.40 = −0.04 V/mm.

To calculate drift per degree Celsius, assume the drift is linear between the two temperatures. Divide each change by the temperature difference, 45 − 25 = 20 °C. This gives 0.008 V/°C and −0.002 V/(mm·°C), respectively.
