close all;
clc;

% B.2 (Part 5): Clean vs Noisy 
% Here we plot 3 spectra on one figure: clean, SNR = -5, and SNR = 20.

Fs_mod = 48000;                 % sampling rate
Fc_mod = 10000;                 % carrier frequency

SNRdB_values = [-5 0 5 10 20];   % available SNR rows in Yc_* matrices

snr_low  = -5;                  % we compare the worst case
snr_high = 20;                  % and a good case

% Same function call for each modulation (only the input signals change)
compare_mag_func(Xc_AM_piano,  Yc_AM_piano,  Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, 'AM');
compare_mag_func(Xc_DSB_piano, Yc_DSB_piano, Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, 'DSB-SC');
compare_mag_func(Xc_SSB_piano, Yc_SSB_piano, Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, 'SSB-USB');
compare_mag_func(Xc_VSB_piano, Yc_VSB_piano, Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, 'VSB');
compare_mag_func(Xc_FM_piano,  Yc_FM_piano,  Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, 'FM');
compare_mag_func(Xc_PM_piano,  Yc_PM_piano,  Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, 'PM');

disp('B.2 Part 5 is done.');


function compare_mag_func(x_clean, Y_noisy_mat, Fs_mod, Fc_mod, SNRdB_values, snr_low, snr_high, mod_name)

    Nfft = 8192;                          % FFT size

    c_clean = [0 0.6 0];                  % colors for the 3 curves
    c_low   = [0.85 0.33 0.1];
    c_high  = [0 0.45 0.74];

    % Use wider zoom for FM/PM because they spread more around Fc
    if strcmp(mod_name,'FM') || strcmp(mod_name,'PM')
        BW_zoom = 5000;
    else
        BW_zoom = 2000;
    end

    x_clean = x_clean(:).';               % row vector
    Nall = length(x_clean);

    % Take a short segment for FFT (same idea as your previous spectrum plots)
    Nseg = round(0.05 * Fs_mod);
    if Nseg > Nall
        Nseg = Nall;
    end
    if Nseg < 2048 && Nall >= 2048
        Nseg = 2048;
    end

    w = hann(Nseg).';                     % window
    wnorm = sum(w);                       % simple normalization

    f = linspace(-Fs_mod/2, Fs_mod/2, Nfft);   % frequency axis

    % Find which row in Y_noisy_mat is -5 dB and 20 dB
    k_low  = find(SNRdB_values == snr_low,  1);
    k_high = find(SNRdB_values == snr_high, 1);

    y_low  = Y_noisy_mat(k_low ,:);       % noisy signal at -5 dB
    y_high = Y_noisy_mat(k_high,:);       % noisy signal at 20 dB

    % Window the first segment before FFT
    xseg  = x_clean(1:Nseg) .* w;
    ysegL = y_low(1:Nseg)  .* w;
    ysegH = y_high(1:Nseg) .* w;

    % FFT for clean and noisy cases
    Xc = fftshift(fft(xseg,  Nfft));
    YL = fftshift(fft(ysegL, Nfft));
    YH = fftshift(fft(ysegH, Nfft));

    % Convert to magnitude in dB
    magC = 20*log10(abs(Xc)/wnorm + 1e-12);
    magL = 20*log10(abs(YL)/wnorm + 1e-12);
    magH = 20*log10(abs(YH)/wnorm + 1e-12);

    figure;
    title(['B.2 Part 5: Clean vs Noisy   ' mod_name]);
    hold on;
    plot(f, magC, 'Color', c_clean, 'LineWidth', 1.4);
    plot(f, magL, 'Color', c_low,   'LineWidth', 1.1);
    plot(f, magH, 'Color', c_high,  'LineWidth', 1.1);
    hold off;

    xlim([Fc_mod-BW_zoom Fc_mod+BW_zoom]);   % zoom around Fc
    grid on;
    xlabel('Frequency (Hz)');
    ylabel('dB');
    legend('Clean','SNR -5 dB','SNR 20 dB','Location','best');
end