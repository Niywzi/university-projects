% C.2.a: AM Coherent Demodulator

SIGNAL_NAMES = {'Piano', 'Guitar', 'Female', 'Male', 'Sinusoid'};
Yc_AM_LIST = {Yc_AM_piano, Yc_AM_guitar, Yc_AM_female, Yc_AM_male, Yc_AM_msin};
M_NORM_LIST = {piano_norm, guitar_norm, female_norm, male_norm, msin_norm};
FIGURE_START_NUM = 23;   % Starting figure number for AM demodulation

for i = 1:length(SIGNAL_NAMES)
    sig_name = SIGNAL_NAMES{i};
    Yc_AM = Yc_AM_LIST{i};
    m_norm = M_NORM_LIST{i};
    current_figure_num = FIGURE_START_NUM + (i - 1);

    % 1. Multiply by local carrier
    N_sig = length(Yc_AM);
    t = (0:N_sig - 1) / Fs_mod;
    local_carrier = cos(2*pi*Fc*t);
    R_AM = Yc_AM .* local_carrier;

    % 2. LPF to recover baseband signal
    % Use the designed h_LPF
    M_rec_AM_filtered = filter(h_LPF, 1, R_AM);

    % 3. Compensate for filter delay and DC offset/gain
    % Slice to remove delay artifact (delay_LPF samples)
    M_rec_AM_aligned = M_rec_AM_filtered(delay_LPF + 1:end);
    m_norm_aligned = m_norm(1:end - delay_LPF);
    M_rec_AM_demod = 2 * (M_rec_AM_aligned - (Ac/2)); % Where Ac=1, this is 2 * (M_rec_AM_aligned - 0.5)

    % Save the demodulated result to the base workspace for error
    assignin('base', sprintf('M_rec_AM_%s', lower(sig_name)), M_rec_AM_demod);
    % Remove DC bias and scale to recover m(t)
    % DC component is Ac/2 (Ac = 1 → DC = 0.5)
    M_rec_AM = 2 * (M_rec_AM_aligned - 0.5);

    % 4. Compare Recovered vs Original (Time and Frequency Domain)
    figure(current_figure_num);
    sgtitle(sprintf('C.2.a AM Demodulation (%s)', sig_name));
    t_aligned = t(1:end - delay_LPF);

    % Time Domain Comparison
    subplot(2, 1, 1);
    plot(t_aligned, m_norm_aligned, 'b');
    hold on;
    plot(t_aligned, M_rec_AM, 'r--');
    title('AM Demodulation: Recovered m(t) vs Original m(t)');
    legend('Original', 'Recovered (Scaled)');
    xlabel('Time (s)');
    xlim([0, 0.05]);

    % Frequency Domain Comparison
    Nfft_AM_demod = length(m_norm_aligned);
    f_fft_AM_demod = linspace(-Fs_mod/2, Fs_mod/2, Nfft_AM_demod);
    subplot(2, 1, 2);

    % Original Spectrum
    M_orig_F = fftshift(fft(m_norm_aligned, Nfft_AM_demod));
    plot(f_fft_AM_demod, 20*log10(abs(M_orig_F) + 1e-10), 'b');
    hold on;

    % Recovered Spectrum
    M_rec_F = fftshift(fft(M_rec_AM, Nfft_AM_demod));
    plot(f_fft_AM_demod, 20*log10(abs(M_rec_F) + 1e-10), 'r--');
    title('AM Demodulation: Recovered Spectrum vs Original Spectrum');
    legend('Original', 'Recovered');
    xlabel('Frequency (Hz)');
    ylabel('Power (dB)');
    xlim([-B_msg - 1000, B_msg + 1000]);

end

disp('C.2.a Complete: All 5 AM Demodulation Figures Generated');
