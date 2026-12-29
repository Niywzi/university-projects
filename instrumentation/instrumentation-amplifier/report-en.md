# Instrumentation amplifier

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 26–31 of the original Persian report.

## Input range and gain

The input is ±500 µV, or ±0.0005 V. An output range of 0–5 V corresponds to 2.5 ± 2.5 V. The required gain is 2.5/0.0005 = 5000 and the offset is 2.5 V. Thus Vout = 2.5 + 5000 Vin.

Using the instrumentation amplifier relationship, Vout = (R3/R2)(1 + 2R1/RG)(Vin2 − Vin1) + Vref, with Vref = 2.5 V, I selected R3/R2 = 50 and approximated the first-stage gain as 100. Taking 2R1/RG = 100 gives R1/RG = 50. I chose R1 = 5 kΩ and RG = 100 Ω. I also selected R3 = 5 kΩ and R2 = 100 Ω. The offset stage uses 1 kΩ resistors.

A band-pass filter is placed before the input. The handwritten circuit combines a low-pass RC stage and a high-pass RC stage. In the original calculation, the low-pass break frequency is 100 and 1/(RC) = 100, giving R = 10 kΩ and C = 1 µF. For the high-pass break frequency of 10, the original calculation similarly gives R = 10 kΩ and C = 10 µF. The complete circuit is shown in the figure.

## Differential gain

Applying the node equations at the first two op-amps gives V₁′ = (1 + Rb/Ra)V₁ − (Rb/Ra)V₂ and V₂′ = (1 + Rc/Ra)V₂ − (Rc/Ra)V₁.

The second stage uses the divider at the noninverting input and the feedback network at the inverting input. V+ = R4 V₂′/(R2 + R4). Equating the input node voltages and applying the current balance gives Vout = (1 + R3/R1)R4 V₂′/(R2 + R4) − (R3/R1)V₁′. Substituting the first-stage equations gives Vout = (1 + R3/R1)R4[(1 + Rc/Ra)V₂ − (Rc/Ra)V₁]/(R2 + R4) − (R3/R1)[(1 + Rb/Ra)V₁ − (Rb/Ra)V₂].

For equal resistors R1 through R4 and Rb = Rc, the output reduces to (1 + 2Rc/Ra)(V₂ − V₁). A gain of 3 requires 2Rc/Ra = 2. I chose 10 kΩ for all these resistors.

## Simulation and output amplitude

I built the specified circuit and applied sinusoidal inputs to the op-amps. The supplies must be VCC and VEE. Since the input and therefore the output are sinusoidal, a negative supply is necessary for the negative part of the output waveform.

The oscilloscope shows the inputs and output. As expected, the output is sinusoidal and its amplitude is three times the difference between the inputs. The voltmeter reads 110 mV RMS. Multiplying by √2 gives 0.11 × √2 = 0.155 V ≈ 150 mV, equal to the expected amplitude.

## Common-mode rejection

To add noise, I first replaced the previous generator with a VSIN block. I added noise with the settings shown on page 30 to both input waveforms.

On the oscilloscope both inputs contain noise, but this noise does not appear at the output. The output magnitude remains unchanged. The third op-amp is a differential amplifier that multiplies the difference between the two inputs by a gain. When the same noise appears on both inputs, subtraction cancels it. The output is therefore free of this input noise.

> Technical note: The original design approximates 1 + 2R1/RG as 100; with the selected resistors it is 101 and the total gain is 5050. The RC relation 1/(RC) is in rad/s; for cutoff in Hz, use 1/(2πRC). These notes distinguish the original design calculation from the exact formulas.
