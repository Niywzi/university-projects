# Instrumentation amplifier

Niaz Malek-Barmi · University of Tehran · Instrumentation

[Persian report and figures](report-fa.pdf) · [Project overview](README.md)

> English translation draft. The Persian extract covers pages 26–31 of the original report. See the extract for figures, handwritten equations and simulation screenshots.

## Input range and gain

The input is ±500 µV, or ±0.0005 V. An output range of 0–5 V corresponds to 2.5 ± 2.5 V. The required gain is 2.5/0.0005 = 5000 and the offset is 2.5 V. Thus Vout = 2.5 + 5000 Vin.

The diagram shows the two gain stages, resistor choices and input band-pass networks. For the 100 Hz low-pass stage, R = 10 kΩ and C = 1 µF. For the 10 Hz high-pass stage, R = 10 kΩ and C = 10 µF.

## Differential gain

Applying the node equations at the first two op-amps gives V₁′ = (1 + Rb/Ra)V₁ − (Rb/Ra)V₂ and V₂′ = (1 + Rc/Ra)V₂ − (Rc/Ra)V₁.

The second stage uses the divider at the noninverting input and the feedback network at the inverting input. V+ = R4 V₂′/(R2 + R4). Equating the input node voltages and applying the current balance gives Vout = (1 + R3/R1)R4 V₂′/(R2 + R4) − (R3/R1)V₁′. Substitution gives the general expression derived on page 27.

For equal resistors R1 through R4 and Rb = Rc, the output reduces to (1 + 2Rc/Ra)(V₂ − V₁). A gain of 3 requires 2Rc/Ra = 2. I chose 10 kΩ for all these resistors.

## Simulation and output amplitude

I built the specified circuit and applied sinusoidal inputs to the op-amps. The supplies must be VCC and VEE. Since the input and therefore the output are sinusoidal, a negative supply is necessary for the negative part of the output waveform.

The oscilloscope shows the inputs and output. As expected, the output is sinusoidal and its amplitude is three times the difference between the inputs. The voltmeter reads 110 mV RMS. Multiplying by √2 gives the expected peak amplitude.

## Common-mode rejection

To add noise, I first replaced the previous generator with a VSIN block. I added noise with the settings shown on page 30 to both input waveforms.

On the oscilloscope both inputs contain noise, but this noise does not appear at the output. The output magnitude remains unchanged. The third op-amp is a differential amplifier that multiplies the difference between the two inputs by a gain. When the same noise appears on both inputs, subtraction cancels it. The output is therefore free of this input noise.
