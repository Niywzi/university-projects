# Digital weighing scale

Niaz Malek-Barmi · University of Tehran · Instrumentation

[English report (PDF)](report-en.pdf) · [Persian report (PDF)](report-fa.pdf) · [Project overview](README.md)

> English report text. The companion English PDF includes the original figures and calculation images from pages 32–51 of the original Persian report.

## Load cell model

I assumed a linear output for the force sensor or load cell. At the maximum mass of 2 kg the specified output is only 10 mV. The raw output is therefore Vsensor = 0.010m/2 = 0.005m, where m is mass in kilograms and Vsensor is in volts.

I want the conditioned output to be 0 V with no load and 5 V at 2 kg. The instrumentation amplifier must therefore amplify 10 mV to 5 V. Its gain is 5/0.010 = 500. The conditioned output is Vout = 500 Vsensor = 2.5m, with m in kilograms.

## Ideal amplifier test

I temporarily modeled the instrumentation amplifier in Proteus using a voltage-controlled voltage source (VCVS). With no load the bridge is balanced and the two midpoint voltages are equal, so their difference is zero. Increasing the variable resistance to simulate 2 kg raises the output to about 4.98 V, very close to the theoretical 5 V.

The Wheatstone bridge therefore converts the small change in load cell resistance to a millivolt-level differential voltage. The gain of 500 brings this signal into the 0–5 V range.

## Bridge and AD620

I simulated the load cell output with a Wheatstone bridge containing four 10 kΩ resistors. R2 represents the variable load cell resistance. A change in mass produces a small change in this resistance and a small differential voltage at the bridge output.

I connected the bridge to the positive and negative inputs of an AD620 instrumentation amplifier, measured its output with a voltmeter and grounded REF. A gain of 500 is required to convert the 10 mV output at 2 kg to 5 V.

The AD620 gain is set by RG between pins 1 and 8. From G = 1 + 49.4 kΩ/RG, RG = 49.4 kΩ/(500 − 1) ≈ 99 Ω. I therefore connected a 99 Ω resistor between these pins.

I used a higher supply voltage so the AD620 could produce 0–5 V without saturation. This supply allows proper amplifier operation. The input difference and gain still determine the output. In simulation the balanced bridge gave approximately 0 V. Adjusting the resistor to produce about 10 mV across the bridge brought the output close to 5 V. The circuit operates correctly.

## MATLAB calibration

To examine the circuit behavior I varied the equivalent load cell resistance for different masses and calculated the conditioned output.

In MATLAB I defined the masses and corresponding resistances. Using the divider equations I calculated both bridge midpoint voltages and their difference, then calculated the AD620 output from the circuit gain. I fitted a straight line to mass and output voltage using polyfit and used polyval with the fitted coefficients.

I also calculated R² to determine how closely the data follow a straight line. The program shows an almost linear increase in output voltage with mass. The plot likewise shows the data points lying on the line. The output characteristic can therefore be approximated as Vout ≈ 2.5m, where m is in kilograms and Vout in volts.

## Sudden loading

I simulated placing a weight on the scale suddenly. In practice the sensor output does not reach its final value immediately. A transient with damped oscillations appears first. To model this I connected the instrumentation amplifier output to an oscillatory second-order filter.

A sudden load requires a sudden change in resistance. I made one bridge resistor variable over an 80 Ω range because the resistance change is small relative to the nominal bridge resistances and only a limited change in one branch is required. Abruptly varying this resistance unbalances the bridge and causes a sudden output change.

The AD620 model produced an error in Proteus, so I used a VCVS with gain 500 instead. The amplified signal feeds the second-order filter. Its transfer function is H(s) = A/[1 + 2ζs/ωₙ + s²/ωₙ²].

I used the settings shown, with static gain 1 and normal frequency 100. I set the damping value to 0.03 to obtain a lightly damped response with visible overshoot and oscillation.

Oscilloscope channel A shows the amplifier output and channel B shows the second-order filter output. Following a sudden input change, the filter output overshoots and oscillates. The amplitude decays with time as the output approaches a steady value. The circuit therefore simulates the damped oscillations of the load cell.

I increased the resistance as abruptly as possible. Since the adjustment was manual, the increase still occurred in steps. The upper figure on page 40 shows the response to this increase.

## Low-pass filter

I added a first-order low-pass filter after LP1 to reduce oscillations and deliver a smoother signal to the microcontroller. The diagram shows a series resistor at the LP1 output followed by a capacitor from the output node to ground. I selected 3.3 kΩ and 10 µF for a cutoff frequency of approximately 5 Hz.

Again, I increased the resistance as abruptly as possible, although manual adjustment produced steps. The lower figure on page 42 shows the response. Channel B shows the signal before the RC filter and channel C the signal after it. The filtered signal is smoother and the oscillations are smaller. The smaller apparent amplitude on channel C also reflects the oscilloscope scale I chose for clarity. The final waveform appears in the load test.

## Tare function

The microcontroller reads the voltage through the ADC and converts it to weight. The LCD shows Net, the measured mass after subtracting the zero reference, and Tare, the value saved when the zero button was pressed.

I connected the tare button to PA1. When activated, the program stores the present mass and subtracts it from subsequent measurements. Pressing Tare with an object on the scale makes that load the new zero. If the measured mass is below the tare value, the displayed mass remains zero.

Running the circuit displays the mass on the LCD. Pressing the button stores the current value as the reference and displays “Tare Saved”.

If the same load remains on the scale, Net becomes zero. To check the tare button I changed the load after completing the preceding steps. The new reading is Net = 3.64/2.5 − Tare = 1.46 − 1 = 0.46 kg.

## Sampling and scaling

I configured PA0 as the analog ADC input and PA1 as the tare button input. As in the previous sections, the LCD functions initialize the display, send commands and data, and display text.

ADC_Read starts conversion with HAL_ADC_Start and waits with HAL_ADC_PollForConversion. If successful, HAL_ADC_GetValue reads a digital value between 0 and 4095 representing the voltage at PA0. HAL_ADC_Stop stops the ADC and the function returns the reading.

The voltage is the digital reading multiplied by 5/4095. Since 0–5 V represents 0–2 kg, the mass is 2V/5 = V/2.5.

Tare_SwitchPressed checks PA1. If pressed, the program waits briefly and reads the button again to reduce the effect of noise or contact bounce. It stores the current mass in tare_value as the new zero.

Net mass equals measured mass minus tare. If negative, the program sets it to zero to prevent a negative LCD reading. LCD_ShowMass formats the values, displaying Net on the first line and Tare on the second.

The main loop reads the ADC on PA0 and calculates voltage and mass. If the tare button is pressed, the current mass is stored as the reference. The LCD then shows net mass and tare. The process repeats every 300 ms.

## One-kilogram step

To apply a sudden load I set the variable resistance to half its previous value. I examined three points with the oscilloscope, namely the conditioning circuit output, the oscillatory output and the low-pass filter output.

The conditioned output jumps when the load is applied. The low-pass output oscillates much less than the second-order filter output. This agrees with expectations because after a small oscillation the signal approaches its steady value. The LCD shows a final mass of 1.00 kg.

## Changing the cutoff frequency

Since the low-pass filter passes frequencies below its cutoff, lowering the cutoff would remove more oscillation. The drawback is a slower response to changes in weight and a longer time to reach the final value. The final design must balance output smoothness against response speed.

To examine this effect I changed R5 to 10 kΩ and kept C1 unchanged. The cutoff fell from about 5 Hz to 1.59 Hz. The oscilloscope shows greater attenuation of oscillations and a smoother output, but the response is slower and takes longer to approach its final value.

## Measuring the response time

To measure the time to reach at least 95% of the final value I examined the low-pass waveform. The amplitude spans five vertical divisions, so each division is 20% of the total change. Five percent is a quarter division. I therefore located the point where the output came within one quarter division of the final value. From the start of the change to this point I counted about 31 small horizontal divisions.

The time base is 100 ms/div, so each horizontal division represents 100 ms. The time to reach 95% is approximately 31 × 100 ms = 3100 ms = 3.1 s.

Yes, this time can be improved by raising the low-pass cutoff slightly so the output responds faster to load changes. A higher cutoff also passes more oscillation, making the LCD reading less stable.

Since cutoff frequency is inversely proportional to resistance, I reduced the resistance from 3.3 kΩ to 1 kΩ. With C = 10 µF, fc = 1/(2π × 1000 × 10 µF) ≈ 15.9 Hz. The cutoff therefore increased from about 5 Hz to 15.9 Hz.
