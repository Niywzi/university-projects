# Quadrature encoder

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 58–72 of the original Persian report.

## Encoder model and ×1 measurement

I used the MOTOR-ENCODER component in Proteus and set pulses per revolution according to the specified relationship. PPR = 220 + (student number modulo 100) = 244. Every 244 pulses on output A correspond to one complete shaft revolution.

For ×1 measurement I used only channel A. In STM32CubeIDE I configured PA0 as GPIO_EXTI0 with a rising-edge trigger so each pulse on A produces one interrupt. Each interrupt increments encoder_count by one. The number of pulses received in one second gives the speed.

Speed in rpm = ΔN × 60/PPR. Shaft angle = (count modulo PPR) × 360°/PPR.

With PPR = 244, the angular resolution is 360°/244 = 1.475°. Each A pulse therefore corresponds to approximately 1.475° of shaft rotation. The simulation shows the microcontroller counting encoder pulses correctly and calculating shaft speed and angle in ×1 mode.

## Implementation

The LCD initialization and text display functions are the same as before. I defined PPR as 244, corresponding to 244 pulses per complete shaft revolution, and SAMPLE_TIME_MS as 1000 to calculate speed at one-second intervals.

I declared encoder_count volatile because the interrupt modifies it. It stores the number of pulses from output A. In main, last_time stores the time of the last speed calculation and last_count stores the previous count. Every second the while loop reads encoder_count and subtracts the previous reading. The difference is the pulse count for that second.

I used the preceding relationships for speed and angle. The variables rpm_x10 and angle_x100 allow speed to be displayed to one decimal place and angle to two decimal places. The variable count_in_one_rev keeps the angle within one revolution.

HAL_GPIO_EXTI_Callback runs on each rising edge on PA0 and increments encoder_count. Only rising edges of A are counted in ×1 mode. As the motor rotates, PA0 receives the A pulses and the LCD shows motor speed and shaft angle. The results show the code operating correctly.

## ×2 measurement

The Proteus wiring remains unchanged. Only channel A is connected to PA0. Channel B is unused. In STM32CubeIDE I changed the GPIO_EXTI0 trigger to Rising/Falling so both edges of A are counted.

I defined CPR, the number of counts per revolution. In ×1 mode CPR equals PPR. In ×2 mode counting both edges doubles the number of counts per revolution, giving CPR = 2 × 244 = 488. I therefore used CPR in place of PPR in both calculations.

The interrupt routine keeps the same structure. Each rising or falling edge of A now increments encoder_count. A full revolution produces twice as many counts. The speed and angle equations are unchanged except for the use of CPR. Consequently, the calculated speed still represents actual motor speed and does not double.

The main difference is angular resolution. In ×1 mode it was 1.475°. In ×2 mode it improves to 360°/488 = 0.738°.

The LCD readings in simulation are similar to those for ×1. The rpm changes very little because the count and CPR have both doubled. The angle should increase in smaller increments because both edges are counted. The LCD refreshes once per second and the Proteus simulation has a limited display rate, so these small increments are difficult to see. Using CPR = 2 × PPR nevertheless improves the angular resolution.

## ×4 measurement

I changed the measurement from ×2 to ×4. In Proteus I kept A on PA0 and connected B to PA1. In STM32CubeIDE, PA0 retained its Rising/Falling trigger. I configured PA1 as GPIO_EXTI1 with the same trigger and enabled EXTI0 and EXTI1. The program now counts rising and falling edges on both channels.

Four edges are counted per encoder cycle, so CPR = 4 × PPR = 4 × 244 = 976. In ×2 mode HAL_GPIO_EXTI_Callback checked only PA0. It now checks both PA0 and PA1. Each rising or falling edge on either channel increments encoder_count by one.

I retained the ×2 calculation structure and used the new CPR. The speed still represents the actual motor speed. Doubling the count again improves angular resolution to 360°/976 = 0.369°. Each count represents approximately 0.369° of shaft rotation.

The simulated rpm remains similar because the divisor increases in proportion to the count. The angle is calculated in smaller increments than in ×1 or ×2 mode. The one-second LCD refresh interval and Proteus display limitations prevent these increments from being clearly visible.

## Speed resolution and measurement limits

The angular resolutions obtained above are 1.475° for ×1, 0.738° for ×2 and 0.369° for ×4. The program counts encoder edges over one second. Speed resolution is therefore the rpm corresponding to a single count during that interval.

Δrpm = 60/(CPR × Ts). Since Ts = 1 s, Δrpm = 60/CPR.

| Mode | Counts per revolution | Speed resolution | Minimum nonzero speed |
| --- | ---: | ---: | ---: |
| ×1 | 244 | 0.246 rpm | 0.246 rpm |
| ×2 | 488 | 0.123 rpm | 0.123 rpm |
| ×4 | 976 | 0.061 rpm | 0.061 rpm |

Increasing the count from ×1 to ×4 improves speed resolution because there are more counts per revolution. The minimum measurable speed occurs when the microcontroller receives just one count during the one-second interval. It therefore equals the speed resolution, 60/CPR. The ×4 setting can detect lower speeds than either of the other settings.

For maximum speed the main limit considered in the code is the capacity of encoder_count. It is a uint32_t variable and can store up to 2³² − 1 counts. If the count over a one-second interval does not exceed this value, the theoretical speed based on counter capacity is (2³² − 1) × 60/(CPR × Ts).

The theoretical maxima are 1,056,139,498.77 rpm for ×1, 528,069,749.38 rpm for ×2 and 264,034,874.69 rpm for ×4.

These are theoretical limits based only on counter capacity. In practice, the microcontroller interrupt response and the limitations of Proteus determine the maximum measurable speed. The simulated motor runs far below these limits, so the counter does not overflow and speed and angle are measured correctly.

The calculations show that ×4 gives the best resolution. It lowers the minimum detectable speed and improves angular resolution compared with ×1 and ×2. With the chosen settings, ×4 therefore gives the finest speed and angle measurements.
