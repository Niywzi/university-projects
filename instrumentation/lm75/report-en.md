# LM75 digital thermometer

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 27–31 of the original Persian report.

## Interface selection

Of the two noncontact sensors, analog and digital, I would choose the digital sensor. The microcontroller is 50 m away and the environment contains electromagnetic noise. Noise can change an analog voltage or current over that distance and introduce errors in the microcontroller’s ADC reading. A digital sensor or measurement module converts the temperature locally before transmitting it. This improves the accuracy of the received reading and reduces the effect of noise.

I²C and SPI are mainly used over short distances and are unsuitable for this long, noisy link. Modbus over RS-485 is a better choice. Differential transmission offers greater noise immunity and is used over long distances in industrial environments.

## Wiring the LM75

In the LM75 circuit I no longer use an ADC because the sensor output is digital. The microcontroller reads the temperature directly over the two I²C lines, SCL for clock and SDA for data.

Enabling I2C1 in CubeMX assigns PB6 to I2C1_SCL and PB7 to I2C1_SDA. I configured the LCD pins as GPIO outputs.

I used the supplied Blue Pill project in Proteus. I connected the LM75 clock to PB6 and data to PB7. The I²C bus requires pull-ups, so I connected each line to the supply through a resistor.

## Reading the register

I included stdio.h so that sprintf could format numbers and text for the LCD. I then defined the LCD pins and LM75 parameters. Grounding the address pins gives 0x48. The HAL interface takes the address in an eight-bit field, so I shifted it left by one bit.

As before, lcd_enable generates the enable pulse, lcd_send_4bits places four bits on D4–D7, lcd_send_cmd sends commands and lcd_send_data sends data. lcd_init configures the LCD for four-bit, two-line operation.

LM75_ReadTemp calls HAL_I2C_Mem_Read to read two bytes from the temperature register at the specified device address into temp_data. If successful, I combine the two bytes into a 16-bit value and isolate the temperature bits. Since the resolution is 0.5 °C, I multiply the raw reading by 0.5.

## LCD output

LCD_Show_Temp formats the result. I multiply the temperature by 10 to display one fractional digit separately. The sensor name appears on the first line and the temperature on the second.

In main I initialize GPIO and I2C1, initialize the LCD and display an opening message. The main loop then calls LM75_ReadTemp to read the temperature and LCD_Show_Temp to display it. This repeats every 500 ms.

The result shows that the LM75 and microcontroller communicate correctly over I²C. The program successfully reads the temperature from the sensor and displays it on the LCD.
