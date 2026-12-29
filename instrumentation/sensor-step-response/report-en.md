# Sensor step response

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 21–30 of the original Persian report.

## Step responses

The figure on page 21 shows the MATLAB plots. The second output is a horizontal line at an arbitrary value, which I set to 1.5.

## Identifying the sensors

The first response rises exponentially from zero to a final value of 0.75. This indicates a first-order system. Temperature sensors have thermal inertia. After a temperature change, their output takes time to settle. The first curve therefore corresponds to the temperature sensor.

The second output stays at a without any change or oscillation. This indicates a zero-order system. The photodiode or photocell operates in DC mode, so its output changes immediately with the input and has no transient response.

The third output oscillates and overshoots, indicating a second-order system. It corresponds to the pressure sensor, which uses an elastic diaphragm. Following a pressure change, its output oscillates and gradually approaches its final value.

## Curve fitting

An exponential curve gives the best fit to the first output. Two terms allow an offset for the final value. The exponent of the first term is zero (b = 0), so this term reduces to a constant.

The best curve for the third output is a straight line at the constant value a. If we represent this curve by an exponential function, the exponent is zero. A single constant is therefore sufficient to represent it.

The first graph on page 25 shows the third output with a rational function fit. Selecting a smoothing spline instead gives the second graph.

## Model parameters

The first output represents a first-order system with sensitivity 0.75, time constant 0.8 s and gain 0.75. Here gain is the ratio of the final output to the input, irrespective of system order. A first-order system has no damping ratio or natural frequency in this description.

The second output is a zero-order system. Assuming a = 1.5, the sensitivity and gain are both 1.5. No time constant is defined because the output reaches its final value immediately. It has no damping ratio or natural frequency.

The third output represents a second-order system. Its sensitivity is 2. If we define the time constant regardless of order as the first time the response reaches 63% of its final value, it is 0.2 s. The gain, the coefficient of ωₙ² in the numerator of the transfer function, is 2. The damping ratio is 0.2 and the natural frequency is 10.71 rad/s.

## Sensitivity

Sensitivity expresses the change in output relative to the change in input. We expect it to be constant, which requires linearity. Sensitivity affects measurement resolution. With higher sensitivity a small input change produces a larger output change, making smaller changes easier to detect.

Sensitivity drifts over time and should be corrected by periodic calibration. Sensitivity drift must be reported for sensors with resistive outputs because temperature has a strong effect on resistance.

## Time constant

The time constant indicates how long the output takes to reach 63.2% of its final value. It tells us how long the sensor takes to respond to sudden changes. A short time constant allows measurement of rapid changes but increases sensitivity to noise. It also indicates the delay introduced in the control loop.

How we adjust it depends on the sensor. It is an inherent property, so we must improve the physical design. For example, reducing the mass in a mass–spring system reduces the time constant and increases response speed.

A low-pass filter can suppress high-frequency noise in sensors with short time constants, although it also slows the response.

## Gain

Gain is the ratio of the final output to the input. It tells us how many times the input appears at the output once the transient has died out. In the second-order transfer function it is the numerator coefficient K, equal here to the sensitivity. For first- and zero-order systems I also use K, again equal to the sensitivity.

A fixed gain can increase or decrease this ratio. Periodic calibration can keep it constant over time.

## Damping ratio

The damping ratio indicates how much a second-order system oscillates during the transient. Increasing it reduces the oscillations. Above 0.7, the output is described here as no longer oscillatory. Conversely, reducing damping increases overshoot.

Damping also affects the speed of the transient because settling time, Ts, varies inversely with the damping ratio. Thus a larger damping ratio gives a shorter settling time and a faster response. Damping is an inherent property of the sensor and must be adjusted through its physical design. Removing the damper from a mass–spring system greatly reduces the damping ratio and increases oscillation.

## Natural frequency

The natural frequency is the frequency of free oscillation without damping or input. It also affects transient response because settling time varies inversely with natural frequency. A higher natural frequency means a shorter settling time and faster response. It also gives a wider bandwidth, so the sensor operates correctly over a wider frequency range.

The most important consideration is avoiding resonance. We need to know the natural frequency because an input frequency close to it can greatly increase the response amplitude and damage the system. Natural frequency depends on physical properties and must be controlled through physical design. In a mass–spring system we can adjust the spring stiffness or mass.
