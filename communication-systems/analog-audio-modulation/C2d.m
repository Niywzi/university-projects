% C.2.d: VSB Coherent Demodulator

SIGNAL_NAMES = {'Piano', 'Guitar', 'Female', 'Male', 'Sinusoid'};
Yc_VSB_LIST = {Yc_VSB_piano, Yc_VSB_guitar, Yc_VSB_female, Yc_VSB_male, Yc_VSB_msin};
M_NORM_LIST = {piano_norm, guitar_norm, female_norm, male_norm, msin_norm};
FIGURE_START_NUM = 38;   % Starting figure number for VSB demodulation


for i = 1:length(SIGNAL_NAMES)
    sig_name = SIGNAL_NAMES{i};
    Yc_VSB = Yc_VSB_LIST{i};
    m_norm = M_NORM_LIST{i};
    current_figure_num = FIGURE_START_NUM + (i - 1);

    % 1. Multiply by local carrier
    N_sig = length(Yc_VSB);
    t = (0:N_sig - 1) / Fs_mod;
    local_carrier = cos(2*pi*Fc*t);
    R_VSB = Yc_VSB .* local_carrier;

    % 2. LPF to recover baseband signal
    % Use the designed h_LPF
    M_rec_VSB_filtered = filter(h_LPF, 1, R_VSB);

    % 3. Compensate for filter delay and gain
    % Slice to remove delay artifact (delay_LPF samples)
    M_rec_VSB_aligned = M_rec_VSB_filtered(delay_LPF + 1:end);
    m_norm_aligned = m_norm(1:end - delay_LPF);
    M_rec_VSB_demod = (2/Ac) * M_rec_VSB_aligned;
    
    % Save the demodulated result
    assignin('base', sprintf('M_rec_VSB_%s', lower(sig_name)), M_rec_VSB_demod);
    % Scale to recover m(t)
    % Gain is 1/2 from coherent multiplication (Ac = 1)
    M_rec_VSB = 2 * M_rec_VSB_aligned;

    % 4. Compare Recovered vs Original (Time and Frequency Domain)
    figure(current_figure_num);
    sgtitle(sprintf('C.2.d VSB Demodulation (%s)', sig_name));
    t_aligned = t(1:end - delay_LPF);

    % Time Domain Comparison
    subplot(2, 1, 1);
    plot(t_aligned, m_norm_aligned, 'b');
    hold on;
    plot(t_aligned, M_rec_VSB, 'r--');
    title('VSB Demodulation: Recovered m(t) vs Original m(t)');
    legend('Original', 'Recovered (Scaled)');
    xlabel('Time (s)');
    xlim([0, 0.05]);

    % Frequency Domain Comparison
    Nfft_VSB_demod = length(m_norm_aligned);
    f_fft_VSB_demod = linspace(-Fs_mod/2, Fs_mod/2, Nfft_VSB_demod);
    subplot(2, 1, 2);

    % Original Spectrum
    M_orig_F = fftshift(fft(m_norm_aligned, Nfft_VSB_demod));
    plot(f_fft_VSB_demod, 20*log10(abs(M_orig_F) + 1e-10), 'b');
    hold on;

    % Recovered Spectrum
    M_rec_F = fftshift(fft(M_rec_VSB, Nfft_VSB_demod));
    plot(f_fft_VSB_demod, 20*log10(abs(M_rec_F) + 1e-10), 'r--');
    title('VSB Demodulation: Recovered Spectrum vs Original Spectrum');
    legend('Original', 'Recovered');
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([-B_msg - 1000, B_msg + 1000]);

end

disp('C.2.d Complete: All 5 VSB Demodulation Figures Generated');
