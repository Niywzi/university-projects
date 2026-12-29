# BMP180 barometer

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 60–67 of the original Persian report.

## Sensor and terminal connections

I connected the BMP180 to an STM32F103R6 over I²C. SCL connects to PB6 and SDA to PB7. Because both lines operate in open-drain mode, I fitted a 4.7 kΩ pull-up resistor on each line. I connected VDDIO to the supply and used a common ground for the microcontroller and sensor.

I used the Proteus Virtual Terminal to display the program output. The serial connection uses USART1. PA9, the microcontroller TX pin, connects to RXD on the terminal. PA10, the RX pin, connects to TXD. I set the baud rate to 9600 for the text output.

## Software I²C

I also used the I²C Debugger to check the connection. It showed that the BMP180 responded at the appropriate address on the bus.

I first wrote software I²C routines to control SCL and SDA. The routines generate a START condition and transmit the sensor address and the selected register address. To read data, they transmit the read address and receive the sensor output bytes. The microcontroller therefore reads the BMP180 without using its hardware I²C peripheral.

## Initialization and calibration

At startup the program reads register 0xD0, which holds the BMP180 chip ID. The expected value is 0x55. The output showed “BMP180 Chip ID = 0x55” followed by “BMP180 initialized successfully”. This indicates that the program recognized the sensor and was ready to read temperature and pressure.

After identification I read the internal calibration coefficients. The BMP180 does not directly provide final temperature and pressure values. Its raw readings must be processed using these coefficients.

## Taking measurements

To measure temperature I wrote the temperature measurement command to the control register. After a short delay I read the raw temperature from the output register. I then sent the pressure measurement command and received three bytes from the output register. BMP180_ReadData used the calibration coefficients to calculate the actual temperature and pressure.

I divided the pressure in pascals by 100 for display in hPa. Temperature is displayed with one decimal place. I separated its integer and fractional parts to print the value in the form XX.X C.

## Estimated altitude

I used a simple barometric approximation to convert pressure changes to approximate altitude. I set the sea-level reference pressure to 101325 Pa and calculated the difference between this reference and the measured pressure. The approximation assumes that pressure changes almost linearly with height near sea level.

Estimated altitude in meters = (101325 − pressure_pa)/12.

Here pressure_pa is the measured pressure in pascals. A reading below sea-level pressure gives a positive height and a higher pressure gives a negative height. A negative result is expected in the simulation because pressure above the reference corresponds to a position below the reference level.

In the main loop I first read temperature and pressure, convert pressure to hPa and calculate approximate altitude. I then format the output string with snprintf and transmit it over UART to the Virtual Terminal.

## Simulation tests

To test sea level I set the sensor pressure close to 1013 hPa. The estimated height was close to zero meters, as expected.

I then increased the pressure in Proteus. At approximately 1015–1018 hPa the displayed altitude became negative because the measured pressure exceeded the sea-level reference.

To simulate low and high altitudes, the sensor pressure must be reduced. Atmospheric pressure decreases as altitude increases. Below the reference pressure the calculated altitude becomes positive, and the lower the pressure, the higher the calculated altitude. Manually adjusting pressure in Proteus therefore allows the three requested cases of sea level, low altitude and high altitude to be examined.

As specified, when the measured temperature exceeds 40 °C, the program prints “WARNING!” on the Virtual Terminal.
