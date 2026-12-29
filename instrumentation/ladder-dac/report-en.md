# R–2R waveform generator

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 18–25 of the original Persian report.

## Four-bit ladder

For the R–2R ladder, Vout = αVref, where α takes the values 0, 1/16, 2/16, …, 15/16. With Vref = 4.8 V, the input 1011 represents 8 + 0 + 2 + 1 = 11 and gives 11 × 4.8/16 = 3.3 V. The input 1110 represents 8 + 4 + 2 + 0 = 14 and gives 14 × 4.8/16 = 4.2 V.

I divided the vertical axis into 16 intervals. As the figure shows, the codes progress one step at a time from 0000 to 1111. After 1111 we return to 0000 and repeat the sequence to obtain a periodic waveform.

## MATLAB waveform

Plotting this in MATLAB produces the stepped half-triangle shown. It does not exactly match the specified waveform because it has only 16 steps and constitutes one side of a triangle. Once we reach 1111 from 0000, we should return from 1111 to 0000 one step at a time. This corrects the second problem.

To address the first problem, we need more than 16 divisions so that the signal is smoother. I increased the number of levels to 256 and repeated the count in both directions. The signal now resembles the desired waveform. The smaller steps also bring the peak closer to 4.8 V.

To generate a full triangular wave, count up and then down, as in 0000 → 0001 → 0010 → … → 1111 → 1110 → … → 0001 → 0000. Repeating this sequence at 8-bit resolution, with 256 levels, gives the complete triangular waveform shown.

## Counter and direction logic

I built the circuit in the simulation software. I used an up/down counter to count from 0000 to 1111 and back to 0000. The outputs form a four-bit binary number that changes at each clock pulse. The R–2R network converts these bits into an analog voltage in the 0–4.8 V range.

The flip-flop on the left controls the counting direction. When the counter reaches 1111, it counts down to 0000 and then starts counting up again. At the end of the count the counter asserts its terminal count (TC) output. I connected TC to the flip-flop clock.

On a clock edge the flip-flop transfers D to the output, so I connected the inverted output to D. This makes the output alternate between 1 and 0. Connecting it to U/D sets the counter direction.

Running the circuit shows the counter placing different values on its outputs. As expected, the circuit produces a complete triangular waveform.
