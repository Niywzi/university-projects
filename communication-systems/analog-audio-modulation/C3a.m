% C.3.a: FM Nonlinear Demodulator

% Demodulation parameters (from B.5)
kf = 1000;      % Frequency Sensitivity (Hz / Volt)
kp = 2 * pi;    % Phase Sensitivity (rad / Volt)
Fc_rad = 2 * pi * Fc; % Carrier frequency in rad/s

SIGNAL_NAMES = {'Piano', 'Guitar', 'Female', 'Male', 'Sinusoid'};
Yc_FM_LIST = {Yc_FM_piano, Yc_FM_guitar, Yc_FM_female, Yc_FM_male, Yc_FM_msin};
M_NORM_LIST = {piano_norm, guitar_norm, female_norm, male_norm, msin_norm};
FIGURE_START_NUM = 43;   % Starting figure number for FM demodulation


for i = 1:length(SIGNAL_NAMES)
    sig_name = SIGNAL_NAMES{i};
    Yc_FM = Yc_FM_LIST{i};
    m_norm = M_NORM_LIST{i};
    current_figure_num = FIGURE_START_NUM + (i - 1);

    % 1. Construct the analytic signal z(t) = y(t) + jH{y(t)}
    N_sig = length(Yc_FM);
    t = (0:N_sig - 1) / Fs_mod;
    z_FM = hilbert(Yc_FM);

    % 2. Extract and unwrap instantaneous phase
    phi_t_FM = unwrap(angle(z_FM));

    % 3. Differentiate instantaneous phase to obtain instantaneous frequency
    % Discrete-time differentiation: diff(phi(t)) * Fs_mod
    d_phi_t_FM = diff(phi_t_FM) * Fs_mod;

    % Compensate for length reduction due to differentiation
    d_phi_t_FM_aligned = [d_phi_t_FM, d_phi_t_FM(end)];
  
    % 4. Recover baseband message m(t)
    % m(t) = [d(phi)/dt − 2πFc] / (2πkf)
    carrier_frequency_component = Fc_rad;   % Fc_rad = 2πFc
    M_rec_FM_raw = (d_phi_t_FM_aligned - carrier_frequency_component) ...
                   / (2 * pi * kf);

    % 5. LPF to remove residual high-frequency components
    % Use the designed h_LPF
    M_rec_FM_filtered = filter(h_LPF, 1, M_rec_FM_raw);

    % Compensate for filter delay
    M_rec_FM_demod = M_rec_FM_filtered(delay_LPF + 1:end);

    % Align original message signal and time vector
    m_norm_aligned = m_norm(1:end - delay_LPF);
    t_aligned = t(1:end - delay_LPF);
    M_rec_FM_demod = M_rec_FM_filtered(delay_LPF + 1:end);
    
    % Save the demodulated result
    assignin('base', sprintf('M_rec_FM_%s', lower(sig_name)), M_rec_FM_demod);
    % 6. Compare Recovered vs Original (Time and Frequency Domain)
    figure(current_figure_num);
    sgtitle(sprintf('C.3.a FM Nonlinear Demodulation (%s)', sig_name));

    % Time Domain Comparison
    subplot(2, 1, 1);
    plot(t_aligned, m_norm_aligned, 'b');
    hold on;
    plot(t_aligned, M_rec_FM_demod, 'r--');
    title('FM Demodulation: Recovered m(t) vs Original m(t)');
    legend('Original', 'Recovered');
    xlabel('Time (s)');
    xlim([0, 0.05]);

    % Frequency Domain Comparison
    Nfft_FM_demod = length(m_norm_aligned);
    f_fft_FM_demod = linspace(-Fs_mod/2, Fs_mod/2, Nfft_FM_demod);
    subplot(2, 1, 2);

    % Original Spectrum
    M_orig_F = fftshift(fft(m_norm_aligned, Nfft_FM_demod));
    plot(f_fft_FM_demod, 20*log10(abs(M_orig_F) + 1e-10), 'b');
    hold on;

    % Recovered Spectrum
    M_rec_F = fftshift(fft(M_rec_FM_demod, Nfft_FM_demod));
    plot(f_fft_FM_demod, 20*log10(abs(M_rec_F) + 1e-10), 'r--');
    title('FM Demodulation: Recovered Spectrum vs Original Spectrum');
    legend('Original', 'Recovered');
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([-B_msg - 1000, B_msg + 1000]);

end

disp('C.3.a Complete: All 5 FM Nonlinear Demodulation Figures Generated');
