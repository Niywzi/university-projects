# Hysteresis and drift

Measure the dead zone, hysteresis loop and temperature drift of a displacement sensor.

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [English text](report-en.md)

## Results and setup

The original `SensorDataQ2.csv` contains 25 measurement rows. Recalculation from the supplied data gives a peak hysteresis error of 1.800 V, or 21.43% of full scale, matching the report. Open MATLAB in this project folder and run `hysteresis_and_drift.m`.

## Files

- [hysteresis_and_drift.m](hysteresis_and_drift.m)
- [SensorDataQ2.csv](SensorDataQ2.csv)

[All instrumentation projects](../README.md)
