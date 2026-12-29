# Setup and reproduction status

The individual projects contain the supplied application source, configuration, firmware and simulation files where available. Firmware and measurements have been recovered from the original course archives, preserving the existing project reports.

## Reproducing the simulations

- Open the Proteus project from its own directory. Select the local `firmware.hex` in the STM32 Program File property instead of the original absolute Windows path. For models with a separate microcontroller, use the relevant sensor model HEX file.
- Install any additional sensor library listed by the project in your Proteus user library directory. See the local model-specific instructions.
- For C projects, open the supplied CubeMX configuration, generate the required STM32F1 HAL project and integrate the supplied application source. The generated IDE project, HAL SDK and startup files are not included.
- For MATLAB projects, set the current directory to the project folder before running the script. Curve Fitting Toolbox or Simulink may be required where used by the original work.

## Verified recovered files

| Project | Recovered assets and checks |
| --- | --- |
| [Hysteresis and drift](hysteresis-and-drift/) | Original CSV, 25 measurement rows; recomputed 1.8 V maximum error and 21.43% of full scale |
| [Temperature sensor identification](temperature-sensor-identification/) | All three original Excel workbooks, compared with the earlier extracted measurement data |
| [Shaft angle](shaft-angle/) | Dedicated source, CubeMX configuration, firmware and alternate revised circuit |
| [Optical tachometer](optical-tachometer/) | Original pulse-counting source retained; later archive contained the proximity program |
| [Flow meter](flow-meter/) | Recovered editable Proteus simulation |
| [Methane alarm](methane-alarm/) | Recovered sensor firmware and companion library |
| [Proximity sensing](proximity-sensing/) | Recovered infrared and ultrasonic model libraries |
| [Light sensor](light-sensor/) | Optional LDR library and model from the archive |

## Outstanding files and verification

- [Analog motor control](analog-motor-control/) needs the distinct motor firmware (`HW3 Q2 STM.hex`) and original application C source. The archive has the same binary as the elevator directory.
- The original editable application source is unavailable for [elevator display](elevator-display/), [countdown alarm](countdown-alarm/), [analog sensor display](voltage-decoder/), [Pt100](pt100/), [thermocouple](thermocouple/), [NTC thermometer](ntc-thermometer/), [LM75](lm75/), and [weighing scale](weighing-scale/). Their original compiled firmware and configuration files are included.
- All available input datasets were recovered. Numerical checks were made against the supplied data. Firmware checksums and Proteus archive integrity were checked. Full MATLAB, STM32 compilation and Proteus execution remain to be verified on a machine with the required software.
- Each project includes an English PDF report with the original figures, simulation screenshots and handwritten calculations, its English Markdown text, and the separated original Persian PDF.

Third-party sensor model files retain their original names and vendor information. No redistribution license was included in the recovered model packages. Consult the respective providers for the licensing terms before further redistribution.
