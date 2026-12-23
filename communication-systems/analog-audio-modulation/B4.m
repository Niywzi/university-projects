% B.4: Vestigial Sideband (VSB) Modulation
% Implements Xc_VSB(t) = DSB-SC(t) * h_VSB(t) (where * denotes convolution)

% 1. VSB Shaping Filter Definition

% define the message bandwidth - estimate based on Fs_mod/20
B_msg = 2000; % assume 2 kHz max message frequency

% define the excess bandwidth for the vestige (alpha)
alpha_vestige = 0.5; % 50% excess bandwidth, 1 kHz vestige

% define the half-width of the vestigial transition region (W)
W_vestige = alpha_vestige * B_msg; 

% filter specification frequencies (defined here but used inside function)
f_start = Fc - B_msg;
f_mid_low = Fc - W_vestige;
f_mid_high = Fc + W_vestige;
f_stop = Fc + B_msg;

% 2. Apply VSB with Shaping to all Signals and Plot Time-Domain
figure(17);
sgtitle('B.4 VSB Time Domain');


% --- 1. Piano Signal ---
Xc_VSB_piano = VSB_modulator_func(piano_norm, Fs_mod, Ac, Fc, B_msg, W_vestige);
N_sig_piano = length(piano_norm);
t_piano = (0:N_sig_piano - 1) / Fs_mod; % time vector for plotting
subplot(5, 1, 1);
plot(t_piano, Xc_VSB_piano);
title('1. Piano VSB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]); % zoom in
ylim([-Ac, Ac]);

% --- 2. Guitar Signal ---
Xc_VSB_guitar = VSB_modulator_func(guitar_norm, Fs_mod, Ac, Fc, B_msg, W_vestige);
N_sig_guitar = length(guitar_norm);
t_guitar = (0:N_sig_guitar - 1) / Fs_mod;
subplot(5, 1, 2);
plot(t_guitar, Xc_VSB_guitar);
title('2. Guitar VSB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 3. Female Signal ---
Xc_VSB_female = VSB_modulator_func(female_norm, Fs_mod, Ac, Fc, B_msg, W_vestige);
N_sig_female = length(female_norm);
t_female = (0:N_sig_female - 1) / Fs_mod;
subplot(5, 1, 3);
plot(t_female, Xc_VSB_female);
title('3. Female VSB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 4. Male Signal ---
Xc_VSB_male = VSB_modulator_func(male_norm, Fs_mod, Ac, Fc, B_msg, W_vestige);
N_sig_male = length(male_norm);
t_male = (0:N_sig_male - 1) / Fs_mod;
subplot(5, 1, 4);
plot(t_male, Xc_VSB_male);
title('4. Male VSB Signal');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% --- 5. Synthetic Sinusoidal Signal ---
Xc_VSB_msin = VSB_modulator_func(msin_norm, Fs_mod, Ac, Fc, B_msg, W_vestige);
N_sig_msin = length(msin_norm);
t_msin = (0:N_sig_msin - 1) / Fs_mod;
subplot(5, 1, 5);
plot(t_msin, Xc_VSB_msin);
title('5. Sinusoid VSB Signal (400 Hz)');
xlabel('Time (s)');
ylabel('Amplitude');
xlim([0, 50*Tc]);

% 3. Plot Frequency-Domain Spectrum via FFT 
figure(18);
sgtitle('B.4 VSB Frequency Domain (Power Spectrum in dB)');


% Define FFT parameters once
Nfft_plot_VSB = length(Xc_VSB_piano); 
f_fft_plot_VSB = linspace(-Fs_mod/2, Fs_mod/2, Nfft_plot_VSB);
BW_zoom = 3000; % wider zoom to show the asymmetric spectrum

% --- 1. Piano Signal ---
fft_plot_func(Xc_VSB_piano, 1, '1. Piano VSB Spectrum', f_fft_plot_VSB, Fc, BW_zoom);

% --- 2. Guitar Signal ---
fft_plot_func(Xc_VSB_guitar, 2, '2. Guitar VSB Spectrum', f_fft_plot_VSB, Fc, BW_zoom);

% --- 3. Female Signal ---
fft_plot_func(Xc_VSB_female, 3, '3. Female VSB Spectrum', f_fft_plot_VSB, Fc, BW_zoom);

% --- 4. Male Signal ---
fft_plot_func(Xc_VSB_male, 4, '4. Male VSB Spectrum', f_fft_plot_VSB, Fc, BW_zoom);

% --- 5. Synthetic Sinusoidal Signal (400 Hz) ---
fft_plot_func(Xc_VSB_msin, 5, '5. Sinusoid VSB Spectrum', f_fft_plot_VSB, Fc, BW_zoom);

disp('B.4 VSB Modulator implementation complete. Figures 17 and 18 should now be visible.');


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

function Xc_VSB = VSB_modulator_func(m_norm, Fs, Ac, Fc, B_msg, W_vestige)
    % function to compute the VSB signal (USB with vestige)
    
    % 1. generate the DSB-SC signal (the input to the VSB filter)
    Xc_DSB = DSB_modulator_func(m_norm, Fs, Ac, Fc);
    
    % get signal length for FFT
    N_sig = length(Xc_DSB);
    
    % get frequency vector (centered at 0)
    f_vec = linspace(-Fs/2, Fs/2, N_sig);
    f_vec_shifted = fftshift(f_vec);
    
    % 2. design the VSB shaping filter (in frequency domain)
    f_L = Fc - B_msg; % Lower edge of LSB
    f_U = Fc + B_msg; % Upper edge of USB
    f_trans_start = Fc - B_msg;
    f_trans_end = Fc + B_msg; % transition ends at full USB/LSB cutoff
    
    % initialize VSB filter transfer function (H_VSB)
    H_VSB = zeros(1, N_sig);
    
    % redefine H_VSB for simplicity (suppress LSB, pass USB + vestige)
    % This is the critical region where the response goes from 0 to 1
    idx_trans = (f_vec_shifted >= f_trans_start) & (f_vec_shifted <= f_trans_end);
    
    % use a simple ramp for the filter for a clearer vestige
    f_ramp = f_vec_shifted(idx_trans);
    H_VSB_ramp = (f_ramp - f_trans_start) / (f_trans_end - f_trans_start);
    H_VSB(idx_trans) = H_VSB_ramp;
    
    % set the regions outside the ramp
    H_VSB(f_vec_shifted > f_trans_end) = 1;
    H_VSB(f_vec_shifted < f_trans_start) = 0;
    
    % 3. filter the DSB signal in the frequency domain
    Xc_DSB_F = fft(Xc_DSB(:).');
    
    % multiply spectra (convolution in time domain)
    Xc_VSB_F = Xc_DSB_F .* H_VSB;
    
    % 4. return to time domain
    Xc_VSB = ifft(Xc_VSB_F);
    
    % take the real part (due to potential tiny imaginary errors in IFFT)
    Xc_VSB = real(Xc_VSB);
    
    % make output a row vector
    Xc_VSB = Xc_VSB(:).';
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