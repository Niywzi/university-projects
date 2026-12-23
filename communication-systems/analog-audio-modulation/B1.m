% B.1: Amplitude Modulation
% Xc_AM(t) = Ac * (1 + mu * m(t)) * cos(2*pi*Fc*t)

% 1. Apply AM to all Signals and Plot Time-Domain

% Parameters for Modulation
Fs_mod = 48000; % sampling rate from A.6
Ac = 1.0;       % Carrier Amplitude
Fc = 10000;     % Carrier Frequency 

% AM Parameters
mu = 0.8; % Modulation Index 
Tc = 1/Fc; % Carrier Period

figure(11);
sgtitle('B.1 Amplitude Modulation (AM) Time Domain');

% --- 1. Piano Signal ---
Xc_AM_piano = AM_modulator_func(piano_norm, Fs_mod, Ac, Fc, mu);
N_sig_piano = length(piano_norm);
t_piano = (0:N_sig_piano - 1) / Fs_mod; % Time vector for plotting
subplot(5, 1, 1);
plot(t_piano, Xc_AM_piano);
title('1. Piano AM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]); 
ylim([-Ac*(1+mu), Ac*(1+mu)]);

% --- 2. Guitar Signal ---
Xc_AM_guitar = AM_modulator_func(guitar_norm, Fs_mod, Ac, Fc, mu);
N_sig_guitar = length(guitar_norm);
t_guitar = (0:N_sig_guitar - 1) / Fs_mod;
subplot(5, 1, 2);
plot(t_guitar, Xc_AM_guitar);
title('2. Guitar AM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 3. Female Signal ---
Xc_AM_female = AM_modulator_func(female_norm, Fs_mod, Ac, Fc, mu);
N_sig_female = length(female_norm);
t_female = (0:N_sig_female - 1) / Fs_mod;
subplot(5, 1, 3);
plot(t_female, Xc_AM_female);
title('3. Female AM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 4. Male Signal ---
Xc_AM_male = AM_modulator_func(male_norm, Fs_mod, Ac, Fc, mu);
N_sig_male = length(male_norm);
t_male = (0:N_sig_male - 1) / Fs_mod;
subplot(5, 1, 4);
plot(t_male, Xc_AM_male);
title('4. Male AM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 5. Synthetic Sinusoidal Signal ---
Xc_AM_msin = AM_modulator_func(msin_norm, Fs_mod, Ac, Fc, mu);
N_sig_msin = length(msin_norm);
t_msin = (0:N_sig_msin - 1) / Fs_mod;
subplot(5, 1, 5);
plot(t_msin, Xc_AM_msin);
title('5. Sinusoid AM Signal (400 Hz)');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0, 50*Tc]);


% 2. Plot Frequency-Domain Spectrum via FFT
figure(12);
sgtitle('B.1 Amplitude Modulation (AM) Frequency Domain');

% Define FFT parameters once
Nfft_plot = length(Xc_AM_piano); 
f_fft_plot = linspace(-Fs_mod/2, Fs_mod/2, Nfft_plot);
BW_zoom = 2000; % Zoom bandwidth around the carrier (Fc)

% --- 1. Piano Signal ---
fft_plot_func(Xc_AM_piano, 1, '1. Piano AM Spectrum', f_fft_plot, Fs_mod, Fc, BW_zoom);

% --- 2. Guitar Signal ---
% NOTE: We must ensure all signals have the same length for a consistent Fs/Nfft,
% but for plotting purposes, we'll use the defined Nfft_plot.
fft_plot_func(Xc_AM_guitar, 2, '2. Guitar AM Spectrum', f_fft_plot, Fs_mod, Fc, BW_zoom);

% --- 3. Female Signal ---
fft_plot_func(Xc_AM_female, 3, '3. Female AM Spectrum', f_fft_plot, Fs_mod, Fc, BW_zoom);

% --- 4. Male Signal ---
fft_plot_func(Xc_AM_male, 4, '4. Male AM Spectrum', f_fft_plot, Fs_mod, Fc, BW_zoom);

% --- 5. Synthetic Sinusoidal Signal (400 Hz) ---
fft_plot_func(Xc_AM_msin, 5, '5. Sinusoid AM Spectrum', f_fft_plot, Fs_mod, Fc, BW_zoom);

disp('B.1 AM Modulator implementation fixed and executable. Figure 12 (Frequency Domain) should now be visible.');


% FUNCTION DEFINITIONS


function Xc_AM = AM_modulator_func(m_norm, Fs, Ac, Fc, mu)
    % Function to compute the AM signal
    N_sig = length(m_norm);
    
    % create time vector (t) row vector
    t = (0:N_sig - 1) / Fs;
    t = t(:).'; 
    
    % generate the carrier wave (carrier) row vector
    carrier = Ac * cos(2*pi*Fc*t); 
    carrier = carrier(:).'; 
    
    % make input signal m_norm a row vector as well
    m_norm = m_norm(:).';
    
    % modulate (multiplication element by element)
    Xc_AM = Ac * (1 + mu * m_norm) .* carrier;
    
    % make output  a row vector
    Xc_AM = Xc_AM(:).';
end

function fft_plot_func(s_mod, subplot_index, title_str, f_fft, Fs_mod, Fc, BW_zoom)
    % function to compute and plot the FFT spectrum.
    
    % make a subplot
    subplot(5, 1, subplot_index);
    
    % FFT and shift
    X_mod = fftshift(fft(s_mod, length(f_fft))); % Use length of f_fft for Nfft
    
    % plot power spectrum in dB ( i did this because amplitude was not quite noticable)
    plot(f_fft, 20*log10(abs(X_mod) + 1e-10));
    
    % set plot aesthetics
    title(title_str);
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([Fc - BW_zoom, Fc + BW_zoom]); 
    grid on;
end