# Black-Box System Identification and State-Space Control

Modern Control Systems final project · February 13, 2026

I identified a fourth-order state-space model of a simulated black-box plant from a 10 ms pulse response. I chose the model order from the Hankel singular values, verified controllability and observability, and used a Lyapunov equation to check stability. I then designed pole-placement feedback, integral tracking, and full- and reduced-order state observers in MATLAB and Simulink.

## Results

- The identified model matched the black-box step response with a **0.37% relative error**.
- Faster pole placement shortened the response and increased peak control effort. Integral action eliminated steady-state error for a constant reference in simulation.
- In the final closed-loop comparison, the largest absolute output difference between the identified model and the black box was **0.0436**.

[English report](reports/report-en.pdf) · [Persian report](reports/report-fa.pdf)

[Identification script](Q1.m) · [Step-response validation](Q2.m) · [Closed-loop Simulink model](Q20simulink.slx)
