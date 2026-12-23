% C.2.c: SSB Coherent Demodulator

SIGNAL_NAMES = {'Piano', 'Guitar', 'Female', 'Male', 'Sinusoid'};
Yc_SSB_LIST = {Yc_SSB_piano, Yc_SSB_guitar, Yc_SSB_female, Yc_SSB_male, Yc_SSB_msin};
M_NORM_LIST = {piano_norm, guitar_norm, female_norm, male_norm, msin_norm};
FIGURE_START_NUM = 33;   % Starting figure number for SSB demodulation

for i = 1:length(SIGNAL_NAMES)
    sig_name = SIGNAL_NAMES{i};
    Yc_SSB = Yc_SSB_LIST{i};
    m_norm = M_NORM_LIST{i};
    current_figure_num = FIGURE_START_NUM + (i - 1);

    % 1. Multiply by local carrier
    N_sig = length(Yc_SSB);
    t = (0:N_sig - 1) / Fs_mod;
    local_carrier = cos(2*pi*Fc*t);
    R_SSB = Yc_SSB .* local_carrier;

    % 2. LPF to recover baseband signal
    % Use the designed h_LPF
    M_rec_SSB_filtered = filter(h_LPF, 1, R_SSB);

    % 3. Compensate for filter delay and gain
    % Slice to remove delay artifact (delay_LPF samples)
    M_rec_SSB_aligned = M_rec_SSB_filtered(delay_LPF + 1:end);
    m_norm_aligned = m_norm(1:end - delay_LPF);

    % Scale to recover m(t)
    % Gain is 1/2 from coherent multiplication (Ac = 1)
    M_rec_SSB = 2 * M_rec_SSB_aligned;
    M_rec_SSB_demod = (2/Ac) * M_rec_SSB_aligned;
    
    % Save the demodulated result
    assignin('base', sprintf('M_rec_SSB_%s', lower(sig_name)), M_rec_SSB_demod);
    % 4. Compare Recovered vs Original (Time and Frequency Domain)
    figure(current_figure_num);
    sgtitle(sprintf('C.2.c SSB Demodulation (%s)', sig_name));
    t_aligned = t(1:end - delay_LPF);

    % Time Domain Comparison
    subplot(2, 1, 1);
    plot(t_aligned, m_norm_aligned, 'b');
    hold on;
    plot(t_aligned, M_rec_SSB, 'r--');
    title('SSB Demodulation: Recovered m(t) vs Original m(t)');
    legend('Original', 'Recovered (Scaled)');
    xlabel('Time (s)');
    xlim([0, 0.05]);

    % Frequency Domain Comparison
    Nfft_SSB_demod = length(m_norm_aligned);
    f_fft_SSB_demod = linspace(-Fs_mod/2, Fs_mod/2, Nfft_SSB_demod);
    subplot(2, 1, 2);

    % Original Spectrum
    M_orig_F = fftshift(fft(m_norm_aligned, Nfft_SSB_demod));
    plot(f_fft_SSB_demod, 20*log10(abs(M_orig_F) + 1e-10), 'b');
    hold on;

    % Recovered Spectrum
    M_rec_F = fftshift(fft(M_rec_SSB, Nfft_SSB_demod));
    plot(f_fft_SSB_demod, 20*log10(abs(M_rec_F) + 1e-10), 'r--');
    title('SSB Demodulation: Recovered Spectrum vs Original Spectrum');
    legend('Original', 'Recovered');
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([-B_msg - 1000, B_msg + 1000]);

end

disp('C.2.c Complete: All 5 SSB Demodulation Figures Generated');
