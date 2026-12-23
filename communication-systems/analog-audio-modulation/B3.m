% B.3: Single Sideband (SSB) Modulation - Upper Sideband (USB)
% Implements Xc_USB(t) = Re{ [m(t) + j*m_hat(t)] * Ac * exp(j*2*pi*Fc*t) }

% 1. Apply SSB-USB to all Signals and Plot Time-Domain
figure(15);
sgtitle('B.3 SSB-USB Time Domain');
% 

% --- 1. Piano Signal ---
Xc_SSB_piano = SSB_modulator_func(piano_norm, Fs_mod, Ac, Fc);
N_sig_piano = length(piano_norm);
t_piano = (0:N_sig_piano - 1) / Fs_mod; % time vector for plotting
subplot(5, 1, 1);
plot(t_piano, Xc_SSB_piano);
title('1. Piano SSB-USB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]); % zoom in
ylim([-Ac, Ac]);

% --- 2. Guitar Signal ---
Xc_SSB_guitar = SSB_modulator_func(guitar_norm, Fs_mod, Ac, Fc);
N_sig_guitar = length(guitar_norm);
t_guitar = (0:N_sig_guitar - 1) / Fs_mod;
subplot(5, 1, 2);
plot(t_guitar, Xc_SSB_guitar);
title('2. Guitar SSB-USB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 3. Female Signal ---
Xc_SSB_female = SSB_modulator_func(female_norm, Fs_mod, Ac, Fc);
N_sig_female = length(female_norm);
t_female = (0:N_sig_female - 1) / Fs_mod;
subplot(5, 1, 3);
plot(t_female, Xc_SSB_female);
title('3. Female SSB-USB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 4. Male Signal ---
Xc_SSB_male = SSB_modulator_func(male_norm, Fs_mod, Ac, Fc);
N_sig_male = length(male_norm);
t_male = (0:N_sig_male - 1) / Fs_mod;
subplot(5, 1, 4);
plot(t_male, Xc_SSB_male);
title('4. Male SSB-USB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 5. Synthetic Sinusoidal Signal ---
Xc_SSB_msin = SSB_modulator_func(msin_norm, Fs_mod, Ac, Fc);
N_sig_msin = length(msin_norm);
t_msin = (0:N_sig_msin - 1) / Fs_mod;
subplot(5, 1, 5);
plot(t_msin, Xc_SSB_msin);
title('5. Sinusoid SSB-USB Signal (400 Hz)');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% 2. Plot Frequency-Domain Spectrum via FFT 
figure(16);
sgtitle('B.3 SSB-USB Frequency Domain (Power Spectrum in dB)');
% 

% Define FFT parameters once
Nfft_plot_SSB = length(Xc_SSB_piano); 
f_fft_plot_SSB = linspace(-Fs_mod/2, Fs_mod/2, Nfft_plot_SSB);
BW_zoom = 2000; % zoom bandwidth around the carrier (Fc)

% --- 1. Piano Signal ---
fft_plot_func(Xc_SSB_piano, 1, '1. Piano SSB-USB Spectrum', f_fft_plot_SSB, Fc, BW_zoom);

% --- 2. Guitar Signal ---
fft_plot_func(Xc_SSB_guitar, 2, '2. Guitar SSB-USB Spectrum', f_fft_plot_SSB, Fc, BW_zoom);

% --- 3. Female Signal ---
fft_plot_func(Xc_SSB_female, 3, '3. Female SSB-USB Spectrum', f_fft_plot_SSB, Fc, BW_zoom);

% --- 4. Male Signal ---
fft_plot_func(Xc_SSB_male, 4, '4. Male SSB-USB Spectrum', f_fft_plot_SSB, Fc, BW_zoom);

% --- 5. Synthetic Sinusoidal Signal (400 Hz) ---
fft_plot_func(Xc_SSB_msin, 5, '5. Sinusoid SSB-USB Spectrum', f_fft_plot_SSB, Fc, BW_zoom);

disp('B.3 SSB-USB Modulator implementation complete. Frequency domain plots should now be visible.');

% =================================================================
% FUNCTION DEFINITIONS
% =================================================================

function Xc_SSB = SSB_modulator_func(m_norm, Fs, Ac, Fc)
    % function to compute the SSB-USB signal using the analytic signal method
    N_sig = length(m_norm);
    
    % make m_norm a column vector for consistency in FFT ops
    m_column = m_norm(:);
    
    % compute the spectrum of the message signal
    M_f = fft(m_column);
    
    % define indices for the positive frequency components
    % indices are 1-based, N is length
    if mod(N_sig, 2) == 0
        % even length: 1 to N/2 is positive (incl Nyquist)
        pos_freq_indices = 2 : N_sig/2;
    else
        % odd length: 1 to (N+1)/2 is positive
        pos_freq_indices = 2 : (N_sig + 1) / 2;
    end
    
    % create an Analytic Signal filter vector H
    H = zeros(N_sig, 1);
    H(1) = 1; % DC component is multiplied by 1
    
    % positive frequency components (excluding DC and Nyquist if N is even) are multiplied by 2
    H(pos_freq_indices) = 2;
    
    % negative frequency components are zero (this implements the Hilbert Transform filter)
    % for USB (Upper Sideband), we keep the positive frequency components
    
    % compute the analytic signal's spectrum Ma_f = M_f * H
    Ma_f = M_f .* H;
    
    % compute the analytic signal in the time domain
    ma_t = ifft(Ma_f); % ma_t = m(t) + j*m_hat(t)
    
    % create time vector for carrier
    t = (0:N_sig - 1) / Fs;
    t = t(:); % column vector
    
    % generate the complex carrier Ac * exp(j*2*pi*Fc*t)
    complex_carrier = Ac * exp(1i * 2 * pi * Fc * t);
    
    % modulate (multiplication element by element)
    % Xc_USB(t) = Re{ ma_t * complex_carrier }
    Xc_SSB_complex = ma_t .* complex_carrier;
    
    % extract the real part for the final SSB signal
    Xc_SSB = real(Xc_SSB_complex);
    
    % make output a row vector
    Xc_SSB = Xc_SSB(:).';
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