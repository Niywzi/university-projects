% A.2: Noise Analysis
% This part analyses AWGN in time domain, frequency domain and PSD

% 1. Time Domain Waveform
figure(31);
sgtitle('A.2 AWGN Time Domain');

% --- 1. Piano Noise ---
t_piano_n = (0:length(n_piano)-1) / Fs_noise;     % time axis for piano noise
subplot(5, 1, 1);
plot(t_piano_n, n_piano);                         % piano noise waveform in time
title('1. Piano Noise');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.05]);                                   % show only first 50 ms



% We will do the exact same thing for the rest of the files

% --- 2. Guitar Noise ---
t_guitar_n = (0:length(n_guitar)-1) / Fs_noise;
subplot(5, 1, 2);
plot(t_guitar_n, n_guitar);
title('2. Guitar Noise');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.05]);

% --- 3. Female Noise ---
t_female_n = (0:length(n_female)-1) / Fs_noise;
subplot(5, 1, 3);
plot(t_female_n, n_female);
title('3. Female Noise');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.05]);

% --- 4. Male Noise ---
t_male_n = (0:length(n_male)-1) / Fs_noise;
subplot(5, 1, 4);
plot(t_male_n, n_male);
title('4. Male Noise');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.05]);

% --- 5. Sinusoid Noise ---
t_msin_n = (0:length(n_msin)-1) / Fs_noise;
subplot(5, 1, 5);
plot(t_msin_n, n_msin);
title('5. Sinusoid Noise');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0 0.05]);


% 2. Magnitude Spectrum using FFT and fftshift
figure(32);
sgtitle('A.2 AWGN Magnitude Spectrum |N(f)|');

% --- 1. Piano Noise ---
N1 = length(n_piano);                              % number of piano noise samples
N_piano_fft = fftshift(fft(n_piano));              % FFT of piano noise (shifted to center 0 Hz)
f_piano_n = linspace(-Fs_noise/2, Fs_noise/2, N1); % frequency axis for piano noise
subplot(5, 1, 1);
plot(f_piano_n, abs(N_piano_fft));                 % magnitude spectrum |N(f)| for piano noise
title('1. Piano Noise Spectrum');
xlabel('Frequency (Hz)');
ylabel('|N(f)|');

% --- 2. Guitar Noise ---
N2 = length(n_guitar);
N_guitar_fft = fftshift(fft(n_guitar));
f_guitar_n = linspace(-Fs_noise/2, Fs_noise/2, N2);
subplot(5, 1, 2);
plot(f_guitar_n, abs(N_guitar_fft));
title('2. Guitar Noise Spectrum');
xlabel('Frequency (Hz)');
ylabel('|N(f)|');

% --- 3. Female Noise ---
N3 = length(n_female);
N_female_fft = fftshift(fft(n_female));
f_female_n = linspace(-Fs_noise/2, Fs_noise/2, N3);
subplot(5, 1, 3);
plot(f_female_n, abs(N_female_fft));
title('3. Female Noise Spectrum');
xlabel('Frequency (Hz)');
ylabel('|N(f)|');

% --- 4. Male Noise ---
N4 = length(n_male);
N_male_fft = fftshift(fft(n_male));
f_male_n = linspace(-Fs_noise/2, Fs_noise/2, N4);
subplot(5, 1, 4);
plot(f_male_n, abs(N_male_fft));
title('4. Male Noise Spectrum');
xlabel('Frequency (Hz)');
ylabel('|N(f)|');

% --- 5. Sinusoid Noise ---
N5 = length(n_msin);
N_msin_fft = fftshift(fft(n_msin));
f_msin_n = linspace(-Fs_noise/2, Fs_noise/2, N5);
subplot(5, 1, 5);
plot(f_msin_n, abs(N_msin_fft));
title('5. Sinusoid Noise Spectrum');
xlabel('Frequency (Hz)');
ylabel('|N(f)|');


% 3. Power Spectral Density (PSD)
% Here I used a simple periodogram style PSD:
% PSD(f) ~ |FFT(n)|^2 / N

figure(33);
sgtitle('A.2 AWGN Power Spectral Density (PSD)');

% --- 1. Piano Noise ---
PSD_piano = (abs(N_piano_fft).^2) / N1;            % PSD estimate from piano FFT: |FFT|^2 / N
subplot(5, 1, 1);
plot(f_piano_n, 10*log10(PSD_piano + 1e-12));      % PSD in dB (small value avoids log(0))
title('1. Piano Noise PSD');
xlabel('Frequency (Hz)');
ylabel('PSD (dB)');

% --- 2. Guitar Noise ---
PSD_guitar = (abs(N_guitar_fft).^2) / N2;
subplot(5, 1, 2);
plot(f_guitar_n, 10*log10(PSD_guitar + 1e-12));
title('2. Guitar Noise PSD');
xlabel('Frequency (Hz)');
ylabel('PSD (dB)');

% --- 3. Female Noise ---
PSD_female = (abs(N_female_fft).^2) / N3;
subplot(5, 1, 3);
plot(f_female_n, 10*log10(PSD_female + 1e-12));
title('3. Female Noise PSD');
xlabel('Frequency (Hz)');
ylabel('PSD (dB)');

% --- 4. Male Noise ---
PSD_male = (abs(N_male_fft).^2) / N4;
subplot(5, 1, 4);
plot(f_male_n, 10*log10(PSD_male + 1e-12));
title('4. Male Noise PSD');
xlabel('Frequency (Hz)');
ylabel('PSD (dB)');

% --- 5. Sinusoid Noise ---
PSD_msin = (abs(N_msin_fft).^2) / N5;
subplot(5, 1, 5);
plot(f_msin_n, 10*log10(PSD_msin + 1e-12));
title('5. Sinusoid Noise PSD');
xlabel('Frequency (Hz)');
ylabel('PSD (dB)');

disp('A.2 is done. Time domain, FFT spectrum, and PSD plots are generated.'); 