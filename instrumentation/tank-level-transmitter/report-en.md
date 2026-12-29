# Tank level transmitter

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 2–4 of the original Persian report.

## Level measurement

To control the liquid level in a tank, we first need to know the current water level. We can then balance the inlet and outlet flow rates to bring the level to 2 m. We use a sensor to measure the liquid level, i.e. the height of the liquid in the tank, to the required accuracy.

After the sensor measures the level, the reading must be converted into a form the controller can use to make the necessary adjustments. The transmitter converts the level to an electrical signal suitable for transmission (4–20 mA). It can send this signal to the controller, which may be in a remote control room.

## Live zero and span

The transmitter output ranges from 4 to 20 mA. A current of 0 mA therefore indicates a fault, such as a broken wire. We can distinguish a fault from a tank level of 0 m because the output at zero level should be 4 mA.

The measurement range is 0–5 m and the output span is 20 − 4 = 16 mA. Each meter corresponds to 16/5 = 3.2 mA/m. At 3 m, the increase relative to zero level is 3 × 3.2 = 9.6 mA. Adding the 4 mA offset gives 13.6 mA.

## Indicated level and bias

At 10 mA, the fraction of span is (10 − 4)/(20 − 4) = 6/16 = 0.375. The water level is 5 × 0.375 = 1.875 m.

With the error specified, the sensor reads 2.2 m. The output is 2.2 × 3.2 + 4 = 11.04 mA. The expected current at 2 m is 2 × 3.2 + 4 = 10.4 mA.

Since the sensor reads 2.2 m, the output current exceeds the reference. The controller assumes the tank level is above the setpoint and lowers it by 0.2 m to reach the new indicated setpoint. It assumes the tank is at 2 m, although the actual level is 1.8 m.
