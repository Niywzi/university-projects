% C.3.b: PM Nonlinear Demodulator

% Demodulation parameters (from B.5)
kf = 1000;      % Frequency Sensitivity (Hz / Volt)
kp = 2 * pi;    % Phase Sensitivity (rad / Volt)
Fc_rad = 2 * pi * Fc; % Carrier frequency in rad/s


SIGNAL_NAMES = {'Piano', 'Guitar', 'Female', 'Male', 'Sinusoid'};
Yc_PM_LIST = {Yc_PM_piano, Yc_PM_guitar, Yc_PM_female, Yc_PM_male, Yc_PM_msin};
M_NORM_LIST = {piano_norm, guitar_norm, female_norm, male_norm, msin_norm};
FIGURE_START_NUM = 48;   % Starting figure number for PM demodulation

disp('--- Starting PM Nonlinear Demodulation for All 5 Signals ---');

for i = 1:length(SIGNAL_NAMES)
    sig_name = SIGNAL_NAMES{i};
    Yc_PM = Yc_PM_LIST{i};
    m_norm = M_NORM_LIST{i};
    current_figure_num = FIGURE_START_NUM + (i - 1);

    % 1. Construct the analytic signal z(t) = y(t) + jH{y(t)}
    N_sig = length(Yc_PM);
    t = (0:N_sig - 1) / Fs_mod;
    z_PM = hilbert(Yc_PM);

    % 2. Extract and unwrap instantaneous phase
    phi_t_PM = unwrap(angle(z_PM));

    % 3. Recover baseband message m(t)
    % m(t) = [phi(t) − 2πFc t] / kp
    carrier_phase_component = Fc_rad * t;   % Fc_rad = 2πFc
    M_rec_PM_raw = (phi_t_PM - carrier_phase_component) / kp;

    % 4. LPF to remove residual high-frequency components
    % Use the designed h_LPF
    M_rec_PM_filtered = filter(h_LPF, 1, M_rec_PM_raw);

    % Compensate for filter delay
    M_rec_PM_demod = M_rec_PM_filtered(delay_LPF + 1:end);

    % Align original message signal and time vector
    m_norm_aligned = m_norm(1:end - delay_LPF);
    t_aligned = t(1:end - delay_LPF);
    M_rec_PM_demod = M_rec_PM_filtered(delay_LPF + 1:end);
    
    % Save the demodulated result
    assignin('base', sprintf('M_rec_PM_%s', lower(sig_name)), M_rec_PM_demod);
    % 5. Compare Recovered vs Original (Time and Frequency Domain)
    figure(current_figure_num);
    sgtitle(sprintf('C.3.b PM Nonlinear Demodulation (%s)', sig_name));

    % Time Domain Comparison
    subplot(2, 1, 1);
    plot(t_aligned, m_norm_aligned, 'b');
    hold on;
    plot(t_aligned, M_rec_PM_demod, 'r--');
    title('PM Demodulation: Recovered m(t) vs Original m(t)');
    legend('Original', 'Recovered');
    xlabel('Time (s)');
    xlim([0, 0.05]);

    % Frequency Domain Comparison
    Nfft_PM_demod = length(m_norm_aligned);
    f_fft_PM_demod = linspace(-Fs_mod/2, Fs_mod/2, Nfft_PM_demod);
    subplot(2, 1, 2);

    % Original Spectrum
    M_orig_F = fftshift(fft(m_norm_aligned, Nfft_PM_demod));
    plot(f_fft_PM_demod, 20*log10(abs(M_orig_F) + 1e-10), 'b');
    hold on;

    % Recovered Spectrum
    M_rec_F = fftshift(fft(M_rec_PM_demod, Nfft_PM_demod));
    plot(f_fft_PM_demod, 20*log10(abs(M_rec_F) + 1e-10), 'r--');
    title('PM Demodulation: Recovered Spectrum vs Original Spectrum');
    legend('Original', 'Recovered');
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([-B_msg - 1000, B_msg + 1000]);

end

disp('C.3.b Complete: All 5 PM Nonlinear Demodulation Figures Generated');
