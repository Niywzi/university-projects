# DC motor drive

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 2–10 of the original Persian report.

## Driving a DC motor

A DC motor cannot be connected directly to the STM32 pins. These pins can supply only a small current and are suitable for control signals. A DC motor draws a large current at startup. The inductance of the windings can also produce a voltage transient when the current is switched. Both the high current and the induced voltage can damage the microcontroller pins.

I therefore used an L293D motor driver between the microcontroller and motor. The microcontroller supplies the control signals to the driver inputs. The driver supplies the current needed to turn the motor. IN1 and IN2 determine the direction of rotation. Applying pulse-width modulation (PWM) to Enable controls the speed.

## Proteus circuit

I designed the circuit using an STM32F103R6, an L293D, a DC motor, three pushbuttons and an LCD. The buttons increase the duty cycle, decrease it and reverse the direction of rotation.

I used four-bit LCD mode to reduce the number of pins. I grounded RW because data travel only from the microcontroller to the display. The microcontroller, driver and motor supply share a common ground.

I connected the PWM output on PA6 to Enable, PA2 and PA3 to IN1 and IN2, and the two motor terminals to OUT1 and OUT2.

## Pin configuration and PWM

In STM32CubeIDE I configured the required pins as inputs, outputs and a PWM channel. PA6 operates as TIM3_CH1 and controls speed through the L293D Enable pin. PA0, PA1 and PA4 are GPIO inputs that read the buttons. PA2 and PA3 are GPIO outputs for direction control. PB0, PB1, PB2, PB10, PB11 and PB12 are GPIO outputs for the LCD.

I used TIM3 to generate PWM. With an 8 MHz system clock I set the prescaler to 7 and ARR to 999.

fPWM = fTIM / [(PSC + 1)(ARR + 1)] = 8,000,000 / [(7 + 1)(999 + 1)] = 1,000 Hz.

The PWM frequency is therefore 1 kHz. Changing the timer compare value from 0 to 999 controls the duty cycle. For a setting of 0%, the compare value is zero and the motor stops. At the 100% setting, the compare value is 999 and the motor runs at maximum speed.

## Initial state

The program first enables PWM on channel 1 of timer 3. I set the initial duty cycle to zero, so the motor is stationary when the simulation starts. The initial direction is Forward. Even with this direction selected, the motor does not rotate because the duty cycle is zero. When duty is zero, the code also clears both IN1 and IN2 to stop the motor completely.

## Increasing and decreasing the duty cycle

I programmed two pushbuttons to change the duty cycle. Each press on PA0 increases it by ten percentage points. Each press on PA1 decreases it by ten percentage points. The program limits the setting to the range 0–100%.

After each change I convert the new duty cycle to a timer compare value using pwm_value = duty × 999 / 100. Writing this value to the compare register changes the PWM pulse width. A higher duty cycle increases the motor speed and a lower one reduces it.

I added switch debouncing so each press registers only once. The following simulation figures in the original report show the tests with increasing and decreasing duty cycles.

## Reversing the motor and updating the LCD

Each press of the button on PA4 toggles direction. A value of 0 means Forward and 1 means Reverse. Changing the states of the two driver inputs reverses the current through the motor and hence its direction of rotation. The LCD updates to show the current direction.

At zero duty cycle the direction button changes only the LCD text. The motor remains stationary because the speed is still zero. To observe reversal, first increase the duty cycle and then press the direction button.
