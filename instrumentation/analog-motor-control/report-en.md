# Analog motor control

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 11–19 of the original Persian report.

## PWM timing

To avoid blocking the code with HAL_Delay, I used a timer. I selected TIM3 and set its clock source to Internal. The auto-reload register (ARR) sets the upper count limit. For example, ARR = 999 gives 1,000 steps for speed control. The prescaler (PSC) divides the timer input frequency.

The relationship is fPWM = fTIM/[(PSC + 1)(ARR + 1)]. For a 1 kHz signal with a 30 MHz clock, the divisors are 30 and 1,000.

The remainder when my student number is divided by 9 is 4. I therefore used HSE to set the system clock to 30 MHz. The figure also shows the microcontroller clock configuration in Proteus.

## Motor driver connections

I configured PA1 as a GPIO input to detect a pushbutton press. PA6 is TIM3_CH1 and sends the PWM waveform from timer 3 directly to ENA on the motor driver to set the speed. PA2 and PA3 are GPIO outputs connected to IN1 and IN2 of the L298 driver to change direction.

## Duty cycle

I declared three variables volatile because they can change at any time. adc_val stores the analog reading, pulse_val holds the duty-cycle setting and direction specifies the direction of rotation. The timer avoids a blocking HAL_Delay. The function enables channel 1 PWM to send the pulse width to the driver.

In the main while loop the ADC first reads the potentiometer voltage. The 12-bit converter returns a number from 0 to 2¹² − 1 = 4095. Multiplying it by 999 and dividing by 4095 scales it to the timer range of 0–999. Writing this value to the compare register controls motor speed from 0 to 100%.

## Direction control

The program reads PA1 and toggles direction if the button is pressed. An empty loop then waits for release. When direction is 0, PA2 (IN1) is high and PA3 (IN2) is low for clockwise rotation. When direction is 1, the pin states reverse and the motor turns the other way.

## Proteus simulation

I assembled the circuit in Proteus according to the specification and the code described in the preceding section. The figures show that increasing the potentiometer voltage as a percentage of its range increases the motor speed.

Pressing the pushbutton reverses the direction of rotation. Reducing the potentiometer voltage reduces the speed.
