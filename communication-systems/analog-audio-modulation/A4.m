% A.4: Frequency-Domain Analysis
% This part computes and analyzes the frequency-domain representation of each signal.

% Prepare Plotting Figures
figure(4); % Opens a figure for the Magnitude Spectrum plots |X(f)|
sgtitle('Magnitude Spectrum |X(f)|');
figure(5); % Opens a second figure for the Phase Spectrum plots arg(X(f))
sgtitle('Phase Spectrum arg(X(f))');

% --- 1. Piano Signal ---
% Compute the Fourier transform
N_piano = length(piano_sig);
% N_piano is the total number of samples used for the DFT.
X_piano = fft(piano_sig);
% fft function transforms a signal from its representation in the time domain to its representation in the frequency domain
X_piano_shifted = fftshift(X_piano);
% fftshift() rearranges the output so the zero-frequency component is centered.
% Define the frequency vector
f_piano = linspace(-Fs_piano/2, Fs_piano/2, N_piano);
% linspace() creates the frequency axis for plotting, from -Fs/2 to Fs/2.

% Plot the magnitude spectrum |X(f)|
figure(4);
subplot(5, 1, 1);
plot(f_piano, abs(X_piano_shifted));
% abs() computes the magnitude of the complex spectrum X_piano_shifted.
title('1. Piano Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');

% Plot the phase spectrum arg(X(f))
figure(5);
subplot(5, 1, 1);
plot(f_piano, angle(X_piano_shifted));
% angle() computes the phase angle (argument) of the complex spectrum X_piano_shifted in radians.
title('1. Piano Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');

% We will do the exact same thing for the rest of the files

% --- 2. Guitar Signal ---
% Compute the Fourier transform
N_guitar = length(guitar_sig);
X_guitar = fft(guitar_sig);
X_guitar_shifted = fftshift(X_guitar);
% Define the frequency vector
f_guitar = linspace(-Fs_guitar/2, Fs_guitar/2, N_guitar);

% Plot the magnitude spectrum |X(f)|
figure(4);
subplot(5, 1, 2);
plot(f_guitar, abs(X_guitar_shifted));
title('2. Guitar Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');

% Plot the phase spectrum arg(X(f))
figure(5);
subplot(5, 1, 2);
plot(f_guitar, angle(X_guitar_shifted));
title('2. Guitar Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');

% --- 3. Female Signal ---
% Compute the Fourier transform
N_female = length(female_sig);
X_female = fft(female_sig);
X_female_shifted = fftshift(X_female);
% Define the frequency vector
f_female = linspace(-Fs_female/2, Fs_female/2, N_female);

% Plot the magnitude spectrum |X(f)|
figure(4);
subplot(5, 1, 3);
plot(f_female, abs(X_female_shifted));
title('3. Female Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');

% Plot the phase spectrum arg(X(f))
figure(5);
subplot(5, 1, 3);
plot(f_female, angle(X_female_shifted));
title('3. Female Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');

% --- 4. Male Signal ---
% Compute the Fourier transform
N_male = length(male_sig);
X_male = fft(male_sig);
X_male_shifted = fftshift(X_male);
% Define the frequency vector
f_male = linspace(-Fs_male/2, Fs_male/2, N_male);

% Plot the magnitude spectrum |X(f)|
figure(4);
subplot(5, 1, 4);
plot(f_male, abs(X_male_shifted));
title('4. Male Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');

% Plot the phase spectrum arg(X(f))
figure(5);
subplot(5, 1, 4);
plot(f_male, angle(X_male_shifted));
title('4. Male Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');

% --- 5. Synthetic Sinusoidal Signal (msin) ---
% Compute the Fourier transform
N_msin = length(msin);
X_msin = fft(msin);
X_msin_shifted = fftshift(X_msin);
% Define the frequency vector
f_msin = linspace(-Fs/2, Fs/2, N_msin); 
% The sampling rate Fs for msin was defined in A.2.

% Plot the magnitude spectrum |X(f)|
figure(4);
subplot(5, 1, 5);
plot(f_msin, abs(X_msin_shifted));
title('5. Synthetic Sinusoidal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');

% Plot the phase spectrum arg(X(f))
figure(5);
subplot(5, 1, 5);
plot(f_msin, angle(X_msin_shifted));
title('5. Synthetic Sinusoidal');
xlabel('Frequency (Hz)');
ylabel('Phase');