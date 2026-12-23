% B.2: Double Sideband Suppressed Carrier (DSB-SC)
% Xc_DSB(t) = Ac * m(t) * cos(2*pi*Fc*t)

% 1. Apply DSB-SC to all Signals and Plot Time-Domain

figure(13);
sgtitle('B.2 DSB-SC Time Domain');

% --- 1. Piano Signal ---
Xc_DSB_piano = DSB_modulator_func(piano_norm, Fs_mod, Ac, Fc);
N_sig_piano = length(piano_norm);
t_piano = (0:N_sig_piano - 1) / Fs_mod; % time vector for plotting
subplot(5, 1, 1);
plot(t_piano, Xc_DSB_piano);
title('1. Piano DSB-SC Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]); % zoom in to see the phase reversal
ylim([-Ac, Ac]); % max amplitude is Ac

% --- 2. Guitar Signal ---
Xc_DSB_guitar = DSB_modulator_func(guitar_norm, Fs_mod, Ac, Fc);
N_sig_guitar = length(guitar_norm);
t_guitar = (0:N_sig_guitar - 1) / Fs_mod;
subplot(5, 1, 2);
plot(t_guitar, Xc_DSB_guitar);
title('2. Guitar DSB-SC Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 3. Female Signal ---
Xc_DSB_female = DSB_modulator_func(female_norm, Fs_mod, Ac, Fc);
N_sig_female = length(female_norm);
t_female = (0:N_sig_female - 1) / Fs_mod;
subplot(5, 1, 3);
plot(t_female, Xc_DSB_female);
title('3. Female DSB-SC Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 4. Male Signal ---
Xc_DSB_male = DSB_modulator_func(male_norm, Fs_mod, Ac, Fc);
N_sig_male = length(male_norm);
t_male = (0:N_sig_male - 1) / Fs_mod;
subplot(5, 1, 4);
plot(t_male, Xc_DSB_male);
title('4. Male DSB-SC Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 5. Synthetic Sinusoidal Signal ---
Xc_DSB_msin = DSB_modulator_func(msin_norm, Fs_mod, Ac, Fc);
N_sig_msin = length(msin_norm);
t_msin = (0:N_sig_msin - 1) / Fs_mod;
subplot(5, 1, 5);
plot(t_msin, Xc_DSB_msin);
title('5. Sinusoid DSB-SC Signal (400 Hz)');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0, 50*Tc]);



% 2. Plot Frequency-Domain Spectrum via FFT 

figure(14);
sgtitle('B.2 DSB-SC Frequency Domain');

% Define FFT parameters once
Nfft_plot_DSB = length(Xc_DSB_piano); 
f_fft_plot_DSB = linspace(-Fs_mod/2, Fs_mod/2, Nfft_plot_DSB);
BW_zoom = 2000; % zoom bandwidth around the carrier (Fc)

% --- 1. Piano Signal ---
fft_plot_func(Xc_DSB_piano, 1, '1. Piano DSB-SC Spectrum', f_fft_plot_DSB, Fc, BW_zoom);

% --- 2. Guitar Signal ---
fft_plot_func(Xc_DSB_guitar, 2, '2. Guitar DSB-SC Spectrum', f_fft_plot_DSB, Fc, BW_zoom);

% --- 3. Female Signal ---
fft_plot_func(Xc_DSB_female, 3, '3. Female DSB-SC Spectrum', f_fft_plot_DSB, Fc, BW_zoom);

% --- 4. Male Signal ---
fft_plot_func(Xc_DSB_male, 4, '4. Male DSB-SC Spectrum', f_fft_plot_DSB, Fc, BW_zoom);

% --- 5. Synthetic Sinusoidal Signal (400 Hz) ---
fft_plot_func(Xc_DSB_msin, 5, '5. Sinusoid DSB-SC Spectrum', f_fft_plot_DSB, Fc, BW_zoom);

disp('B.2 DSB-SC Modulator implementation complete.');


% FUNCTION DEFINITIONS


function Xc_DSB = DSB_modulator_func(m_norm, Fs, Ac, Fc)
    % function to compute the DSB-SC signal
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
    % Xc_DSB(t) = m(t) * Ac * cos(2*pi*Fc*t)
    Xc_DSB = m_norm .* carrier;
    
    % make output a row vector
    Xc_DSB = Xc_DSB(:).';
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