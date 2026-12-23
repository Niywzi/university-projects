% B.6:  PM Modulation 
kp = 2 * pi;    % Phase Sensitivity 
delta_phi_max = kp * 1; % Maximum phase deviation (using max m_norm = 1)
beta_PM = delta_phi_max; % Modulation Index for Sinusoid (2*pi)


% 1. Apply PM to all Signals and Plot Time-Domain 
figure(21);
sgtitle('B.6 Phase Modulation (PM) Time Domain');

% --- 1. Piano PM Signal ---
Xc_PM_piano = PM_modulator_func(piano_norm, Fs_mod, Ac, Fc, kp);
N_sig_piano = length(piano_norm);
t_piano = (0:N_sig_piano - 1) / Fs_mod; % time vector for plotting
subplot(5, 1, 1);
plot(t_piano, Xc_PM_piano);
title('1. Piano PM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]); 
ylim([-Ac, Ac]);

% --- 2. Guitar PM Signal ---
Xc_PM_guitar = PM_modulator_func(guitar_norm, Fs_mod, Ac, Fc, kp);
N_sig_guitar = length(guitar_norm);
t_guitar = (0:N_sig_guitar - 1) / Fs_mod;
subplot(5, 1, 2);
plot(t_guitar, Xc_PM_guitar);
title('2. Guitar PM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 3. Female PM Signal ---
Xc_PM_female = PM_modulator_func(female_norm, Fs_mod, Ac, Fc, kp);
N_sig_female = length(female_norm);
t_female = (0:N_sig_female - 1) / Fs_mod;
subplot(5, 1, 3);
plot(t_female, Xc_PM_female);
title('3. Female PM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 4. Male PM Signal ---
Xc_PM_male = PM_modulator_func(male_norm, Fs_mod, Ac, Fc, kp);
N_sig_male = length(male_norm);
t_male = (0:N_sig_male - 1) / Fs_mod;
subplot(5, 1, 4);
plot(t_male, Xc_PM_male);
title('4. Male PM Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 5. Synthetic Sinusoidal PM Signal ---
Xc_PM_msin = PM_modulator_func(msin_norm, Fs_mod, Ac, Fc, kp);
N_sig_msin = length(msin_norm);
t_msin = (0:N_sig_msin - 1) / Fs_mod;
subplot(5, 1, 5);
plot(t_msin, Xc_PM_msin);
title(sprintf('5. Sinusoid PM Signal (beta=%.1f*pi)', beta_PM/pi));
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0, 50*Tc]);


% 2. Plot Frequency-Domain Spectrum via FFT 
figure(22);
sgtitle('B.6 Phase Modulation (PM) Frequency Domain (Power Spectrum in dB)');

% Define FFT parameters once
Nfft_plot_PM = length(Xc_PM_piano); 
f_fft_plot_PM = linspace(-Fs_mod/2, Fs_mod/2, Nfft_plot_PM);
BW_zoom_PM = 15000; % wider zoom

% --- 1. Piano PM Signal ---
fft_plot_func(Xc_PM_piano, 1, '1. Piano PM Spectrum', f_fft_plot_PM, Fc, BW_zoom_PM);

% --- 2. Guitar PM Signal ---
fft_plot_func(Xc_PM_guitar, 2, '2. Guitar PM Spectrum', f_fft_plot_PM, Fc, BW_zoom_PM);

% --- 3. Female PM Signal ---
fft_plot_func(Xc_PM_female, 3, '3. Female PM Spectrum', f_fft_plot_PM, Fc, BW_zoom_PM);

% --- 4. Male PM Signal ---
fft_plot_func(Xc_PM_male, 4, '4. Male PM Spectrum', f_fft_plot_PM, Fc, BW_zoom_PM);

% --- 5. Synthetic Sinusoidal PM Signal ---
fft_plot_func(Xc_PM_msin, 5, '5. Sinusoid PM Spectrum (beta 2*pi)', f_fft_plot_PM, Fc, BW_zoom_PM);

disp('B.6 PM Modulator implementation complete.');


% FUNCTION DEFINITIONS

function Xc_PM = PM_modulator_func(m_norm, Fs, Ac, Fc, kp)
    % function to compute the PM signal
    N_sig = length(m_norm);
    
    % make m_norm a column vector
    m_norm = m_norm(:);
    
    % create time vector (t)
    t = (0:N_sig - 1) / Fs;
    t = t(:); % column vector
    
    % calculate the modulating phase component
    phi_m = kp * m_norm;
    
    % calculate the carrier phase
    phi_c = 2 * pi * Fc * t;
    
    % calculate the total phase
    phi_t_total = phi_c + phi_m;
    
    % calculate the PM modulated signal
    Xc_PM = Ac * cos(phi_t_total);
    
    % make output a row vector
    Xc_PM = Xc_PM(:).';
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