% A.3: Time-Domain Analysis
% This part analyzes the time-domain behavior of each signal.

% Prepare Plotting Figures
figure(2); % Opens a figure for the full waveform plots
sgtitle('Full Waveform');
figure(3); % Opens a second figure for the zoomed waveform plots
sgtitle('0.5 Second Zoom');

% --- 1. Piano Signal ---
% Define plotting parameters for piano_sig
N_piano = length(piano_sig);
% N_piano is the total number of samples in the piano signal.
Ts_piano = 1/Fs_piano;
% Ts_piano is the sampling period of the piano signal.
t_piano = 0 : Ts_piano : (N_piano-1)*Ts_piano;
% t_piano is the time vector for the piano signal.It starts at t=0.

% Plot the full time-domain waveform
figure(2);
subplot(5, 1, 1);
plot(t_piano, piano_sig);
title('1. Piano Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% Plot a 0.5-second zoom
figure(3);
subplot(5, 1, 1);
plot(t_piano, piano_sig);
xlim([0 0.5]); % xlim() zoomes the x-axis from 0 to 0.5 seconds
title('1. Piano Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% We will do the exact same thing for the rest of the files

% --- 2. Guitar Signal ---
% Define plotting parameters for guitar_sig
N_guitar = length(guitar_sig);
Ts_guitar = 1/Fs_guitar;
t_guitar = 0 : Ts_guitar : (N_guitar-1)*Ts_guitar;

% Plot the full time-domain waveform
figure(2);
subplot(5, 1, 2);
plot(t_guitar, guitar_sig);
title('2. Guitar Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% Plot a 0.5-second zoom
figure(3);
subplot(5, 1, 2);
plot(t_guitar, guitar_sig);
xlim([0 0.5]);
title('2. Guitar Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% --- 3. Female Signal ---
% Define plotting parameters for female_sig
N_female = length(female_sig);
Ts_female = 1/Fs_female;
t_female = 0 : Ts_female : (N_female-1)*Ts_female;


% Plot the full time-domain waveform
figure(2);
subplot(5, 1, 3);
plot(t_female, female_sig);
title('3. Female Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% Plot a 0.5-second zoom
figure(3);
subplot(5, 1, 3);
plot(t_female, female_sig);
xlim([0 0.5]);
title('3. Female Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% --- 4. Male Signal ---
% Define plotting parameters for male_sig
N_male = length(male_sig);
Ts_male = 1/Fs_male;
t_male = 0 : Ts_male : (N_male-1)*Ts_male;

% Plot the full time-domain waveform
figure(2);
subplot(5, 1, 4);
plot(t_male, male_sig);
title('4. Male Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% Plot a 0.5-second zoom
figure(3);
subplot(5, 1, 4);
plot(t_male, male_sig);
xlim([0 0.5]); 
title('4. Male Signal');
xlabel('Time (s)');
ylabel('Amplitude');

% --- 5. Synthetic Sinusoidal Signal (msin) ---
% Define plotting parameters for msin
N_msin = length(msin);
Ts_msin = 1/Fs;
t_msin = 0 : Ts_msin : (N_msin-1)*Ts_msin;

% Plot the full time-domain waveform
figure(2);
subplot(5, 1, 5);
plot(t_msin, msin);
title('5. Synthetic Sinusoidal');
xlabel('Time (s)');
ylabel('Amplitude');

% Plot a 0.5-second zoom
figure(3);
subplot(5, 1, 5);
plot(t_msin, msin);
xlim([0 0.5]);
title('5. Synthetic Sinusoidal');
xlabel('Time (s)');
ylabel('Amplitude');