# Instrumentation

Niaz Malek-Barmi · University of Tehran

These 34 projects cover sensor calibration, analog electronics, embedded control and motion measurement. Each project includes a standalone English PDF report with the original figures and calculations, the corresponding Persian PDF, and the English text in Markdown. Project notes identify remaining dependencies and differences between the design and the available firmware. See [setup and reproduction status](SETUP.md) for the recovered source files, model libraries and outstanding firmware checks.

## Selected projects

| Project | What to look for | Report |
| --- | --- | --- |
| [Digital weighing scale](weighing-scale/) | How bridge amplification, tare and filter cutoff affect a 2 kg scale | [English](weighing-scale/report-en.pdf) |
| [Stepper motor positioning](stepper-positioning/) | Manual and timed positioning over 100 steps with a return to zero | [English](stepper-positioning/report-en.pdf) |
| [Quadrature encoder](quadrature-encoder/) | How the firmware counts 976 edges per revolution and why direction matters | [English](quadrature-encoder/report-en.pdf) |

## Motor drives and motion sensing

- [DC motor drive](dc-motor-drive/) — Adjust PWM duty cycle and reverse an L293D motor drive using three buttons and an LCD.
- [Stepper motor positioning](stepper-positioning/) — Compare manual stepping and timed positioning for a solar tracker with a return-to-zero function.
- [Ultrasonic and infrared sensing](proximity-sensing/) — Measure echo duration and display distance alongside an infrared proximity indication.
- [Shaft angle measurement](shaft-angle/) — Convert a potentiometer reading to angular position and estimate angular resolution.
- [Optical tachometer](optical-tachometer/) — Count pulses from a slotted disk and signal when the speed exceeds 500 rpm.
- [Quadrature encoder](quadrature-encoder/) — Compare ×1, ×2 and ×4 edge counting for angular position and speed measurement.

## Sensor interfaces and process control

- [Digital weighing scale](weighing-scale/) — Calibrate a 2 kg bridge scale, implement tare and compare filter settings under sudden loading.
- [Temperature and humidity control](climate-control/) — Read a DHT11, edit setpoints and test the fan and humidity control outputs.
- [Tank level control](tank-control/) — Convert a simulated level signal to a percentage and control a motor and status indicators.
- [Flow meter](flow-meter/) — Convert a pulse train into flow rate and test the result at three input frequencies.
- [MPX4115 pressure measurement](analog-pressure/) — Investigate the transfer function of a simulated pressure sensor and convert ADC readings to pressure.
- [BMP180 barometer](barometer/) — Read calibration data over I²C and calculate temperature, pressure and altitude.
- [Methane alarm](methane-alarm/) — Simulate a digital gas threshold and check the alarm outputs in both logic states.
- [Light sensor](light-sensor/) — Compare the analog and digital outputs of an LDR module against a software threshold.

## Temperature measurement

- [Temperature sensor identification](temperature-sensor-identification/) — Distinguish a Pt100, an NTC thermistor and a thermocouple by fitting three characteristic curves.
- [Pt100 thermometer](pt100/) — Measure resistance with a four-wire connection and investigate a temperature discrepancy between two models.
- [Type K thermocouple](thermocouple/) — Compare a high-gain amplifier with an ideal voltage source to isolate offset error.
- [NTC thermometer](ntc-thermometer/) — Estimate the thermistor beta parameter and convert the divider voltage to temperature.
- [LM75 digital thermometer](lm75/) — Read the LM75 over I²C and display the temperature on an STM32 Blue Pill.
- [Temperature indicator](temperature-indicator/) — Drive two LEDs from an NTC divider and compare three switching thresholds with a potentiometer.

## Signal conditioning and conversion

- [RC band-pass filter](band-pass-filter/) — Compare a cascaded RC circuit with its transfer function model using Bode plots.
- [Notch filter](notch-filter/) — Derive the transfer function of an LC notch and examine how component tolerances affect tuning.
- [R–2R waveform generator](ladder-dac/) — Generate a triangular waveform with a four-bit ladder and compare it with an eight-bit MATLAB model.
- [Instrumentation amplifier](instrumentation-amplifier/) — Derive the differential gain and test common-mode noise rejection in a three-op-amp circuit.
- [Bridge pressure readout](pressure-bridge/) — Trace a resistance change through a Wheatstone bridge, an AD620 and an eight-bit ADC.

## Calibration and sensor dynamics

- [Tank level transmitter](tank-level-transmitter/) — Convert a 4–20 mA signal to liquid level and trace the effect of a 0.2 m measurement bias.
- [Polynomial calibration](polynomial-calibration/) — Compare batch and recursive least squares and select the polynomial degree using test error.
- [Pressure sensor comparison](pressure-sensor-comparison/) — Compare accuracy, precision, repeatability and sensitivity across three pressure ranges.
- [Hysteresis and drift](hysteresis-and-drift/) — Measure the dead zone, hysteresis loop and temperature drift of a displacement sensor.
- [Sensor step response](sensor-step-response/) — Identify sensor dynamics from three step responses and estimate damping and natural frequency.

## STM32 peripherals

- [Elevator floor display](elevator-display/) — Use external interrupts to override a seven-segment floor sequence.
- [Analog motor control](analog-motor-control/) — Map a potentiometer to TIM3 PWM and reverse an L298 motor drive with a button.
- [Countdown alarm](countdown-alarm/) — Use half-second timer interrupts to coordinate a 15-second countdown, LED, buzzer and LCD.
- [Analog sensor display](voltage-decoder/) — Select temperature, humidity, pressure or gas conversion from the measured voltage range.
