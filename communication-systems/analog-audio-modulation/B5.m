% B.5:  FM Modulation 
kf = 1000;      % Frequency Sensitivity 
Fm_msin = 400;  % Message frequency of sinusoid
delta_f_max = kf * 1; % Maximum frequency deviation (using max m_norm = 1)
beta_FM = delta_f_max / Fm_msin; % Modulation Index for Sinusoid (2.5)

% 1. Apply FM to all Signals and Plot Time-Domain

figure(19);
sgtitle('B.5 Frequency Modulation (FM) Time Domain');

% --- 1. Piano FM Signal ---
Xc_FM_piano = FM_modulator_func(piano_norm, Fs_mod, Ac, Fc, kf);
N_sig_piano = length(piano_norm);
t_piano = (0:N_sig_piano - 1) / Fs_mod; % time vector for plotting
subplot(5, 1, 1);
plot(t_piano, Xc_FM_piano);
title('1. Piano FM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]); % zoom in
ylim([-Ac, Ac]);

% --- 2. Guitar FM Signal ---
Xc_FM_guitar = FM_modulator_func(guitar_norm, Fs_mod, Ac, Fc, kf);
N_sig_guitar = length(guitar_norm);
t_guitar = (0:N_sig_guitar - 1) / Fs_mod;
subplot(5, 1, 2);
plot(t_guitar, Xc_FM_guitar);
title('2. Guitar FM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 3. Female FM Signal ---
Xc_FM_female = FM_modulator_func(female_norm, Fs_mod, Ac, Fc, kf);
N_sig_female = length(female_norm);
t_female = (0:N_sig_female - 1) / Fs_mod;
subplot(5, 1, 3);
plot(t_female, Xc_FM_female);
title('3. Female FM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 4. Male FM Signal ---
Xc_FM_male = FM_modulator_func(male_norm, Fs_mod, Ac, Fc, kf);
N_sig_male = length(male_norm);
t_male = (0:N_sig_male - 1) / Fs_mod;
subplot(5, 1, 4);
plot(t_male, Xc_FM_male);
title('4. Male FM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 5. Synthetic Sinusoidal FM Signal ---
Xc_FM_msin = FM_modulator_func(msin_norm, Fs_mod, Ac, Fc, kf);
N_sig_msin = length(msin_norm);
t_msin = (0:N_sig_msin - 1) / Fs_mod;
subplot(5, 1, 5);
plot(t_msin, Xc_FM_msin);
title(sprintf('5. Sinusoid FM Signal (beta=%.1f)', beta_FM));
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0, 50*Tc]);


% 2. Plot Frequency-Domain Spectrum via FFT (Figure 20)

figure(20);
sgtitle('B.5 Frequency Modulation (FM) Frequency Domain (Power Spectrum in dB)');

% Define FFT parameters once
Nfft_plot_FM = length(Xc_FM_piano); 
f_fft_plot_FM = linspace(-Fs_mod/2, Fs_mod/2, Nfft_plot_FM);
BW_zoom_FM = 15000; % wider zoom for wideband FM

% --- 1. Piano FM Signal ---
fft_plot_func(Xc_FM_piano, 1, '1. Piano FM Spectrum', f_fft_plot_FM, Fc, BW_zoom_FM);

% --- 2. Guitar FM Signal ---
fft_plot_func(Xc_FM_guitar, 2, '2. Guitar FM Spectrum', f_fft_plot_FM, Fc, BW_zoom_FM);

% --- 3. Female FM Signal ---
fft_plot_func(Xc_FM_female, 3, '3. Female FM Spectrum', f_fft_plot_FM, Fc, BW_zoom_FM);

% --- 4. Male FM Signal ---
fft_plot_func(Xc_FM_male, 4, '4. Male FM Spectrum', f_fft_plot_FM, Fc, BW_zoom_FM);

% --- 5. Synthetic Sinusoidal FM Signal ---
fft_plot_func(Xc_FM_msin, 5, '5. Sinusoid FM Spectrum (beta 2.5)', f_fft_plot_FM, Fc, BW_zoom_FM);

disp('B.5 FM Modulator implementation complete.');


% FUNCTION DEFINITIONS


function Xc_FM = FM_modulator_func(m_norm, Fs, Ac, Fc, kf)
    % function to compute the FM signal
    N_sig = length(m_norm);
    
    % make m_norm a column vector
    m_norm = m_norm(:);
    
    % create time vector (t)
    t = (0:N_sig - 1) / Fs;
    t = t(:); % column vector
    
    % calculate the integral of m(t) using cumulative sum
    integral_m_t = cumsum(m_norm) / Fs;
    
    % calculate the instantaneous phase due to modulation
    phi_m = 2 * pi * kf * integral_m_t;
    
    % calculate the carrier phase
    phi_c = 2 * pi * Fc * t;
    
    % calculate the total phase
    phi_t_total = phi_c + phi_m;
    
    % calculate the FM modulated signal
    Xc_FM = Ac * cos(phi_t_total);
    
    % make output a row vector
    Xc_FM = Xc_FM(:).';
end
function fft_plot_func(s_mod, subplot_index, title_str, f_fft, Fc, BW_zoom)
    % function to compute and plot the FFT spectrum (Power in dB).
    
    % make a subplot
    subplot(5, 1, subplot_index);
    
    % FFT and shift
    X_mod = fftshift(fft(s_mod, length(f_fft))); 
    
    % plot power spectrum in dB
    plot(f_fft, 20*log10(abs(X_mod) + 1e-10));
    
    % set plot aesthetics
    title(title_str);
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)'); % using Power (dB) for visibility
    xlim([Fc - BW_zoom, Fc + BW_zoom]); 
    grid on;
end