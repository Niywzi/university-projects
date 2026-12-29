# Light sensor

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 27–34 of the original Persian report.

## Light-dependent resistor

An LDR module detects light intensity. Its main component is a light-dependent resistor whose resistance changes with the intensity of the incident light. In general, its resistance falls as the light increases and rises as the light decreases.

To make this change readable by a microcontroller, I placed the LDR in a voltage divider. The variable voltage at the midpoint is the analog sensor output, A0. I connected A0 to PA0, configured as an ADC input. The microcontroller reads the voltage as a number from 0 to 4095. For this 12-bit ADC, zero corresponds approximately to 0 V and 4095 to the 3.3 V reference.

The digital output, D0, is obtained by comparing the analog voltage with a reference or threshold. I used an LM393 comparator with the LDR voltage at one input and a potentiometer reference at the other. When the sensor voltage crosses the threshold, the comparator switches state and produces a logic zero or one.

A0 varies continuously and gradually with light intensity, whereas D0 has only two states. A0 is suitable for more precise light measurement. D0 is used for simple light or dark detection relative to a threshold. Adjusting the threshold moves the light level at which D0 switches between zero and one.

## Proteus circuit

I designed a circuit with an STM32F103R6, an LDR circuit, an LM393 comparator, a 74HC125 buffer, an LED and an LCD. I used four-bit LCD mode to reduce the pin count.

I connected the LDR between 3.3 V and A0 and a 10 kΩ resistor between A0 and ground. Light changes therefore vary the voltage at A0. I connected this point to PA0 for ADC sampling and to the positive input of the LM393 to produce the digital output.

I connected the two ends of the potentiometer to 3.3 V and ground and its wiper to the negative input of the LM393. Adjusting it changes the reference voltage and therefore the threshold for distinguishing light from darkness.

The LM393 has an open-collector output, so I added a 10 kΩ pull-up to 3.3 V to produce a logic high. I connected the comparator output to a 74HC125 buffer and grounded its enable input to keep it active. Its output connects to PA1, allowing the microcontroller to read the buffered D0 signal.

I connected the LED to PA2 with a 220 Ω series resistor to limit the current and protect the pin. The initial resistance was too high and the LED did not light. With a suitable value and the LED connected to PA2, I could observe the program output.

## Measurement and display

I included the required libraries and defined the LCD, digital LDR output and LED pins. PA0 is the analog input for A0, PA1 is the digital input for D0 after the comparator and buffer, and PA2 controls the LED.

On each pass through the main loop, I read the ADC several times and average the readings. This stabilizes the displayed value and reduces the effect of small fluctuations. The conversion is V = ADC × 3.3/4095.

To avoid problems displaying floating-point numbers I calculated voltage in millivolts and displayed its integer and fractional parts separately. The first LCD line shows the ADC reading. The second shows the voltage and light status.

The program first samples A0 and then reads D0 on PA1 and displays its state. For more stable LED behavior I used the ADC value to switch the LED. A reading above the software threshold indicates high light and turns the LED on. A reading below the threshold indicates low light and turns it off. The comparator and buffer output D0 is still read and displayed.

I set the software threshold to 2000 counts. For a 12-bit ADC this corresponds to approximately 1.61 V. Above this A0 voltage, the program displays HIGH and turns on the LED. The LDR module was successfully interfaced with the STM32 in Proteus.
