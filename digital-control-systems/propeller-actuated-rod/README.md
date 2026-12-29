# Digital Control of a Propeller-Actuated Rod

Digital Control Systems final project · July 31, 2026

I modeled a pivoted rod driven by a DC motor and propeller using Maxon DCX 12 S motor specifications and APC 6×4E static thrust data. I linearized the model about the horizontal equilibrium, designed digital controllers, and compared their behavior on the linear and nonlinear models in MATLAB.

## Results

- **Sampling and lead control.** Of the 10, 50, and 100 ms periods tested, 10 ms most closely reproduced the analog step response. The direct discrete-time lead design settled in about 2.09 s with 9.7% overshoot on the linear model.
- **Deadbeat tracking.** The linear response settled in three samples (30 ms) with about 129% overshoot. The nonlinear response took about 100 ms to approach the reference.
- **State estimation.** A full-order observer reconstructed all four states from the rod angle and commanded motor voltage. Estimation errors decayed in both simulations.
- **Measurement noise.** The bilinear, matched pole-zero, and direct designs had similar output noise. Each slightly amplified the test noise.

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

[Sampling comparison](Codes/P3.m) · [Deadbeat tracking](Codes/P7.m) · [Observer-based feedback](Codes/P11.m)

[Motor datasheet](reports/reference.pdf) · [Propeller data](DataSheet/PER3_6x4E.dat.txt)
