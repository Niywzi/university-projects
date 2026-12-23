% A.4: Frequency-Domain Analysis
% This part is just the zoomed version of the previous part for better analisys
figure(6);
sgtitle('Magnitude Spectrum |X(f)| (Zoomed: -250 to 250 Hz)');
figure(7);
sgtitle('Phase Spectrum arg(X(f)) (Zoomed: -250 to 250 Hz)');

% --- 1. Piano Signal ---
figure(6);
subplot(5, 1, 1);
plot(f_piano, abs(X_piano_shifted));
title('1. Piano Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');
xlim([-2500 2500]);

figure(7);
subplot(5, 1, 1);
plot(f_piano, angle(X_piano_shifted));
title('1. Piano Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');
xlim([-2500 2500]);

% --- 2. Guitar Signal ---
figure(6);
subplot(5, 1, 2);
plot(f_guitar, abs(X_guitar_shifted));
title('2. Guitar Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');
xlim([-2500 2500]);

figure(7);
subplot(5, 1, 2);
plot(f_guitar, angle(X_guitar_shifted));
title('2. Guitar Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');
xlim([-250 250]);

% --- 3. Female Signal ---
figure(6);
subplot(5, 1, 3);
plot(f_female, abs(X_female_shifted));
title('3. Female Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');
xlim([-2500 2500]);

figure(7);
subplot(5, 1, 3);
plot(f_female, angle(X_female_shifted));
title('3. Female Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');
xlim([-2500 2500]);

% --- 4. Male Signal ---
figure(6);
subplot(5, 1, 4);
plot(f_male, abs(X_male_shifted));
title('4. Male Signal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');
xlim([-2500 2500]);

figure(7);
subplot(5, 1, 4);
plot(f_male, angle(X_male_shifted));
title('4. Male Signal');
xlabel('Frequency (Hz)');
ylabel('Phase');
xlim([-2500 2500]);

% --- 5. Synthetic Sinusoidal Signal (msin) ---
figure(6);
subplot(5, 1, 5);
plot(f_msin, abs(X_msin_shifted));
title('5. Synthetic Sinusoidal');
xlabel('Frequency (Hz)');
ylabel('|X(f)|');
xlim([-2500 2500]);

figure(7);
subplot(5, 1, 5);
plot(f_msin, angle(X_msin_shifted));
title('5. Synthetic Sinusoidal');
xlabel('Frequency (Hz)');
ylabel('Phase');
xlim([-2500 2500]);