# Stepper motor positioning

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 11–27 of the original Persian report.

## Choosing the motor

The objective of the solar tracker is to control the panel angle from east at 0° to west at 180°. A stepper motor is more suitable than an ordinary DC motor because the number of pulses determines shaft position. With a step angle of 1.8°, each pulse changes the angle by exactly 1.8°. Counting the pulses gives the current motor position.

Applying voltage or PWM alone to a conventional DC motor causes rotation but does not give the precise shaft position. Angle control requires feedback such as an encoder. With a stepper motor we can use open-loop position control provided the load is not excessive and no steps are missed.

The stepper motor also provides holding torque. When it stops at a particular angle it can maintain that position. This is important because the solar panel must remain at a fixed angle to maintain its orientation relative to the sun. Positioning accuracy, open-loop control and the ability to hold an angle therefore make the stepper motor a suitable choice.

## Manual positioning

I implemented Manual mode first. I configured four digital outputs on the microcontroller and connected them to the inputs of a ULN2003A driver. The driver outputs connect to the four winding terminals. I used the ULN2003A because the microcontroller pins cannot supply enough current to drive the windings directly. The controller produces logic levels and the driver switches the winding current.

In STM32CubeIDE I configured PA0–PA3 as GPIO outputs to apply the full-step excitation sequence. PA4 and PA5 are digital inputs for the clockwise and counterclockwise pushbuttons. I enabled pull-downs to prevent undefined input levels when the buttons are released. Pressing a button produces a logic high.

I defined a table of excitation states in the program. Each full-step state energizes two phases. Advancing through the table changes the magnetic field and moves the rotor one step. I set the step angle to 1.8° in Proteus. Each clockwise button press increments the counter by one and increases the displayed angle by 1.8°. The counterclockwise button reverses this process and reduces the angle by 1.8°. I limited the position to 0–180°.

At the start of the simulation the LCD reads 0°. Successive clockwise button presses give 0°, 1.8°, 3.6°, 5.4° and so on. Pressing the counterclockwise button decreases the angle in the same increments.

## Automatic operation

I added Auto mode and used an SPDT switch to select Manual or Auto. The center terminal connects to PA6 and the other two terminals connect to VCC and ground. When PA6 is low the system is in Manual mode and moves only in response to the buttons. When PA6 goes high the system enters Auto mode.

I used TIM3 to time the automatic motion. With an 8 MHz system clock I set the prescaler to 7999 and the period register to 1999. The overflow frequency is 8,000,000 / [(7999 + 1)(1999 + 1)] = 0.5 Hz. The period is 1/0.5 = 2 s.

Each time the timer flag is set in Auto mode, the motor moves one clockwise step of 1.8° if it has not yet reached 180°. Automatic motion continues from the current angle. For example, if the motor has reached 36° manually, changing to Auto continues from 36° without returning to zero.

I used step_count to calculate the angle. At 1.8° per step, 180/1.8 = 100 steps are required. I set MAX_STEP_COUNT to 100. When step_count reaches 100, the angle is 180° and automatic motion stops.

The simulation figures show that switching to Auto starts increasing the angle without any manual button presses. The angle increases by 1.8° every two seconds. Switching back to Manual during motion stops the automatic increase and holds the current position. Only the manual buttons can now change the angle. Switching back to Auto resumes from the position at which the system stopped and increases the angle until it reaches 180°.

Leaving the system in Auto long enough brings it to 180°, where it stops. The 100 steps take 100 × 2 = 200 s. Starting at zero, the panel therefore reaches 180° after approximately 200 seconds. The figure shows that the program then stops sending pulses and the system remains at 180°.

## Return to zero

I added a Reset button on PA7, configured with a pull-down like the other buttons. The specification requires Reset to work only when the panel has reached its westernmost position, 180°. The program therefore enters Reset only when the button is pressed and step_count equals MAX_STEP_COUNT.

During Reset the motor moves back at a constant speed and step_count decreases by one per step. The LCD shows 180°, 178.2°, 176.4° and so on until it reaches 0°. At zero, Reset is deactivated and normal operation resumes. Pressing Reset before 180° has no effect because the enabling condition is false. The motor stops when it reaches zero.

## Full-step and half-step operation

In full-step mode the motor moves through its nominal step angle. I set this to 1.8° in Proteus, so each pulse changes the position by 1.8°. Usually one or two phases are energized at a time and the motor moves from one stable position to the next. My code uses a full-step sequence and calculates the angle in increments of 1.8°.

Half-stepping adds an intermediate position between consecutive full-step positions. Each step becomes 0.9°. This improves angular resolution and smooths motion but doubles the number of steps needed to travel from 0° to 180°, from 100 to 200. The code must also change because half-stepping uses an eight-state excitation sequence in place of four states.

An exact 2° increment is impossible with this 1.8° motor in its present full-step mode. The smallest physical step is 1.8°. Obtaining exactly 2° would require a motor with a different step angle or a microstepping driver and more precise control.

The same problem arises for automatic 10° increments. Since 10/1.8 ≈ 5.55, no integer number of full steps gives exactly 10°. Five steps give 9° and six give 10.8°. With this motor in full-step mode, both 2° and 10° increments can therefore only be approximated.
