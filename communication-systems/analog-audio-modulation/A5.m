% A.5: Power Spectrum Analysis
% This part computes the Power Spectrum
% Prepare Plotting Figure
figure(10); 
sgtitle('A.5 Power Spectrum P(f) in dB');

% Define epsilon
epsilon = 1e-10; 
% epsilon is a small positive number to prevent log10(0).

% --- 1. Piano Signal ---
% Power Spectrum formulla -> P(f) = 20 * log10(|X(f)| + epsilon) computes the power spectrum in dB.
P_piano = 20 * log10(abs(X_piano_shifted) + epsilon);

% Plot the power spectrum in dB
figure(10); % Opens a new figure for the Power Spectrum plots P(f) in dB
subplot(5, 1, 1);
plot(f_piano, P_piano);
title('1. Piano Signal: Power Spectrum');
xlabel('Frequency (Hz)');
ylabel('Power (dB)');

% We will do the exact same thing for the rest of the files

% --- 2. Guitar Signal ---
P_guitar = 20 * log10(abs(X_guitar_shifted) + epsilon);
% Plot the power spectrum in dB
figure(10);
subplot(5, 1, 2);
plot(f_guitar, P_guitar);
title('2. Guitar Signal: Power Spectrum');
xlabel('Frequency (Hz)');
ylabel('Power (dB)');

% --- 3. Female Signal ---
P_female = 20 * log10(abs(X_female_shifted) + epsilon);
% Plot the power spectrum in dB
figure(10);
subplot(5, 1, 3);
plot(f_female, P_female);
title('3. Female Signal: Power Spectrum');
xlabel('Frequency (Hz)');
ylabel('Power (dB)');

% --- 4. Male Signal ---
P_male = 20 * log10(abs(X_male_shifted) + epsilon);
% Plot the power spectrum in dB
figure(10);
subplot(5, 1, 4);
plot(f_male, P_male);
title('4. Male Signal: Power Spectrum');
xlabel('Frequency (Hz)');
ylabel('Power (dB)');

% --- 5. Synthetic Sinusoidal Signal (msin) ---
% NOTE: Assuming Fs for msin is available as a variable 'Fs'
P_msin = 20 * log10(abs(X_msin_shifted) + epsilon);
% Plot the power spectrum in dB
figure(10);
subplot(5, 1, 5);
plot(f_msin, P_msin);
title('5. Synthetic Sinusoidal: Power Spectrum');
xlabel('Frequency (Hz)');
ylabel('Power (dB)');

disp('Power Spectrum P(f) in dB generated in Figure 10.');