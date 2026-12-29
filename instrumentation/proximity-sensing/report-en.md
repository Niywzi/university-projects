# Ultrasonic and infrared sensing

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 28–45 of the original Persian report.

## Ultrasonic distance measurement

The objective is to calculate distance using an ultrasonic sensor. The microcontroller sends a short pulse to Trigger. The sensor transmits a sound wave and holds Echo active for an interval corresponding to the return of the wave. The microcontroller timer measures that interval, which is then converted to distance.

I used the Ultrasonic V2 sensor in Proteus. This model also has a SimPin input. To vary distance in the simulation I connected the potentiometer output to SimPin. Adjusting the potentiometer changes the simulated distance.

I configured PA5 as a digital output to send the start pulse to Trigger and PA6 as a digital input to read Echo and measure the return time. PB0, PB1, PB2 and PB10 are digital outputs for D4–D7 on the LCD. PB11 controls RS and PB12 controls E.

## Timing and conversion

HAL_Delay works in milliseconds and lacks the resolution needed for short ultrasonic pulses. I therefore used TIM2. The microcontroller clock is 8 MHz and the prescaler is 7. The resulting timer frequency is 1 MHz, so each count represents 1 µs.

The Echo pulse width represents the round-trip travel time. The measured time therefore corresponds to twice the actual distance. Distance equals travel time multiplied by the speed of sound, divided by two.

The speed of sound in air is approximately 343 m/s = 34,300 cm/s = 0.0343 cm/µs. The distance in centimeters is therefore Echo_time × 0.0343/2 = Echo_time × 0.01715.

The reciprocal of 0.01715 is approximately 58.3, so we can use distance in centimeters ≈ Echo_time/58. This is why the program uses 58. Since each TIM2 count represents 1 µs, the timer reading can be substituted directly. To simplify calculation and reduce code size, I avoided floating-point arithmetic by calculating ten times the distance.

## Program variables and timing

I included the required libraries and defined the ultrasonic sensor and LCD pins. PA5 is Trigger and PA6 is Echo. The variable echo_time_us holds the duration of the Echo pulse in microseconds. The variable distance_x10 stores ten times the distance so the LCD can show one decimal place without floating-point arithmetic. The lcd_buffer array holds the formatted output.

The delay_us function uses TIM2 to generate a microsecond delay. It first clears the timer counter and waits until the count reaches the requested value.

## LCD routines

The enable pulse lets the LCD latch a command or data placed on its pins. The program briefly asserts E and then clears it. LCD_Send_Nibble places four bits on D4–D7. Each eight-bit value is sent in two stages because the LCD operates in four-bit mode. After placing the bits on the pins, LCD_Enable_Pulse makes the display read them.

To send a command, the routine clears RS and sends the upper nibble followed by the lower nibble. LCD_Send_Data sets RS so that the display interprets the incoming data as text. It sends the character in two four-bit parts.

LCD_Init waits briefly for the display to become ready, switches it to four-bit mode, selects two lines, turns the display on and clears it. LCD_Set_Cursor selects the writing position. A row value of 0 selects the first line and a value of 1 selects the second.

LCD_Print_Line moves the cursor to the beginning of the selected line and prints the text. If the string contains fewer than 16 characters, the function pads the rest of the line with spaces so that no characters from the previous message remain.

## Echo acquisition and simulation

The main measurement function is Ultrasonic_Read_Time. It first clears Trigger to put the sensor in a stable state. It then applies a 10 µs trigger pulse to start measurement. The program waits for Echo to go high, clears the timer and measures how long Echo remains high. This is the round-trip time. If Echo does not become active in time or remains active too long, the function returns zero.

In main, after GPIO and TIM2 initialization, I start timer 2 and initialize the LCD. The main loop calls Ultrasonic_Read_Time and stores the result in echo_time_us. Zero indicates an invalid signal or a distance outside the sensor range. In this case the LCD displays “Out of Range”. For a valid echo the program calculates distance_x10 = echo_time_us × 10 / 58.

Changing the potentiometer changes the voltage on SimPin and hence the simulated distance. The microcontroller sends the trigger pulse, reads the echo duration, calculates the distance and displays it. Beyond the range supported by the Proteus model, no valid Echo pulse is produced and “Out of Range” appears.

The longest interval measurable without overflow is about 65,000 µs, corresponding to approximately 1,100 cm. I therefore set the timeout below 65,535 to avoid timer overflow.

## Infrared proximity sensing

An infrared proximity sensor detects nearby objects. It consists of an infrared transmitter and receiver. The transmitter sends light forward. This light is invisible to the human eye but can be detected by the infrared receiver.

With no object in front of the sensor, no light is reflected back to the receiver and no object is detected. If an object is present, part of the light reflects from its surface toward the receiver. The internal circuit detects this and changes the output. The output is digital, indicating only presence or absence by a logic 1 or 0.

I added the supplied library to Proteus by placing its files in the Library folder of the installation. This made the sensor available in the component list. I then assigned the sensor HEX file in its component settings so that the simulation model would operate correctly.

## Connections and test

I connected sensor VCC to VDD, GND to ground and OUT to PA7 so the STM32 could read the output. I connected a pushbutton between VDD and TestPin and a 10 kΩ pull-down resistor between TestPin and ground.

When the button is released, the pull-down holds TestPin low and the sensor detects no object. Pressing the button connects TestPin to VDD and makes it high. I configured PA7 as a digital input. The program displays a message according to whether the sensor detects an object.

HAL_GPIO_ReadPin reads the output state. When active, the detection message appears on the second LCD line. Otherwise the program prints “No Object”. Changing the logic level on TestPin in the simulation changes the sensor state. With no object, the output stays unchanged and the LCD shows “No Object”. When an object is detected, the output changes and the LCD shows “Object Detected”.

If the object distance is changed at the same time using the potentiometer, the new distance is also displayed.
