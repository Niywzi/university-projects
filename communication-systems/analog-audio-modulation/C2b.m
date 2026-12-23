% C.2.b: DSB-SC coherent ddemodulator

SIGNAL_NAMES = {'Piano', 'Guitar', 'Female', 'Male', 'Sinusoid'};
Yc_DSB_LIST = {Yc_DSB_piano, Yc_DSB_guitar, Yc_DSB_female, Yc_DSB_male, Yc_DSB_msin};
M_NORM_LIST = {piano_norm, guitar_norm, female_norm, male_norm, msin_norm};
FIGURE_START_NUM = 28; % Starting figure number for DSB-SC

for i = 1:length(SIGNAL_NAMES)
    sig_name = SIGNAL_NAMES{i};
    Yc_DSB = Yc_DSB_LIST{i};
    m_norm = M_NORM_LIST{i};
    current_figure_num = FIGURE_START_NUM + (i - 1);


    % 1. Multiply by carrier
    N_sig = length(Yc_DSB);
    t = (0:N_sig - 1) / Fs_mod;
    local_carrier = cos(2*pi*Fc*t);
    R_DSB = Yc_DSB .* local_carrier;

    % 2. LPF to recover baseband signal
    % Use the designed h_LPF
    M_rec_DSB_filtered = filter(h_LPF, 1, R_DSB);

    % 3. Compensate for filter delay and gain
    % Slice to remove delay artifact (delay_LPF samples)
    M_rec_DSB_aligned = M_rec_DSB_filtered(delay_LPF + 1:end);
    m_norm_aligned = m_norm(1:end - delay_LPF);

    % Scale to recover m(t)
    % Gain is 1/2 from the multiplication (Ac^2/2 gain, Ac=1)
    M_rec_DSB = (2/Ac) * M_rec_DSB_aligned; % Scale by 2/Ac to compensate 1/2 gain
    M_rec_DSB_demod = (2/Ac) * M_rec_DSB_aligned;
    assignin('base', sprintf('M_rec_DSB_%s', lower(sig_name)), M_rec_DSB_demod);

    % 4. Compare Recovered vs Original (Time and Frequency Domain )
    figure(current_figure_num);
    sgtitle(sprintf('C.2.b DSB-SC Demodulation (%s)', sig_name));
    t_aligned = t(1:end - delay_LPF);

    % Time Domain Comparison
    subplot(2, 1, 1);
    plot(t_aligned, m_norm_aligned, 'b');
    hold on;
    plot(t_aligned, M_rec_DSB, 'r--');
    title('DSB-SC Demodulation: Recovered m(t) vs Original m(t)');
    legend('Original', 'Recovered (Scaled)');
    xlabel('Time (s)');
    xlim([0, 0.05]);

    % Frequency Domain Comparison
    Nfft_DSB_demod = length(m_norm_aligned);
    f_fft_DSB_demod = linspace(-Fs_mod/2, Fs_mod/2, Nfft_DSB_demod);
    subplot(2, 1, 2);
    % Original Spectrum (re-calculate on aligned signal length)
    M_orig_F = fftshift(fft(m_norm_aligned, Nfft_DSB_demod));
    plot(f_fft_DSB_demod, 20*log10(abs(M_orig_F) + 1e-10), 'b');
    hold on;
    % Recovered Spectrum
    M_rec_F = fftshift(fft(M_rec_DSB, Nfft_DSB_demod));
    plot(f_fft_DSB_demod, 20*log10(abs(M_rec_F) + 1e-10), 'r--');
    title('DSB-SC Demodulation: Recovered Spectrum vs Original Spectrum');
    legend('Original', 'Recovered');
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([-B_msg - 1000, B_msg + 1000]); 

end

disp('C.2.b Complete: All 5 DSB-SC Demodulation Figures Generated ');