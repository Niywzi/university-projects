close all;
clc;

% B.2 (Part 5): Phase comparison 
% We only compare SNR = -5 and SNR = 20 with the clean reference.

SNRdB_values = [-5 0 5 10 20];      
idx_m5  = find(SNRdB_values == -5);   % row index for -5 dB
idx_20  = find(SNRdB_values == 20);   % row index for 20 dB

BW_lin = 2000;        % zoom BW for AM/DSB/SSB/VSB
BW_ang = 15000;       % zoom BW for FM/PM
mag_drop = 70;        % only keep phase where clean magnitude is strong enough

% Same call style as before, just different BW and USB flag for SSB
phase_compare_plot2(Xc_AM_piano , Yc_AM_piano , Fs_mod, Fc, BW_lin, 'AM'     , idx_m5, idx_20, 0, mag_drop);
phase_compare_plot2(Xc_DSB_piano, Yc_DSB_piano, Fs_mod, Fc, BW_lin, 'DSB-SC' , idx_m5, idx_20, 0, mag_drop);
phase_compare_plot2(Xc_SSB_piano, Yc_SSB_piano, Fs_mod, Fc, BW_lin, 'SSB-USB', idx_m5, idx_20, 1, mag_drop);
phase_compare_plot2(Xc_VSB_piano, Yc_VSB_piano, Fs_mod, Fc, BW_lin, 'VSB'    , idx_m5, idx_20, 0, mag_drop);
phase_compare_plot2(Xc_FM_piano , Yc_FM_piano , Fs_mod, Fc, BW_ang, 'FM'     , idx_m5, idx_20, 0, mag_drop);
phase_compare_plot2(Xc_PM_piano , Yc_PM_piano , Fs_mod, Fc, BW_ang, 'PM'     , idx_m5, idx_20, 0, mag_drop);

disp('B.2 Part 5 phase plots are done.');


function phase_compare_plot2(x_clean, Y_mat, Fs, Fc, BW, mod_name, idx_m5, idx_20, is_usb, mag_drop)

    x_clean = x_clean(:).';
    y_m5  = Y_mat(idx_m5 , :);  y_m5  = y_m5(:).';
    y_20  = Y_mat(idx_20 , :);  y_20  = y_20(:).';

    N = length(x_clean);
    f = (-N/2 : N/2-1) * (Fs/N);

    Xc  = fftshift(fft(x_clean));
    Ym5 = fftshift(fft(y_m5));
    Y20 = fftshift(fft(y_20));

    mag_db = 20*log10(abs(Xc) + 1e-12);
    pk = max(mag_db);
    mask_mag = mag_db > (pk - mag_drop);     % ignore weak bins

    if is_usb == 1
        mask_f = (f >= Fc) & (f <= (Fc + BW));   % only upper side for SSB-USB
    else
        mask_f = (f >= (Fc - BW)) & (f <= (Fc + BW));
    end
    mask = mask_mag & mask_f;

    phi_clean = zeros(1, N);                 % clean is 0 reference
    phi_m5 = angle(Ym5 .* conj(Xc));         % phase diff vs clean (-5 dB)
    phi_20 = angle(Y20 .* conj(Xc));         % phase diff vs clean (20 dB)

    phi_m5(~mask) = NaN;                     % hide outside band/weak parts
    phi_20(~mask) = NaN;

    phi_m5 = movmean(phi_m5, 11, 'omitnan'); % small smoothing
    phi_20 = movmean(phi_20, 11, 'omitnan');

    figure;
    plot(f, phi_clean, 'g', 'LineWidth', 1); hold on;
    plot(f, phi_m5, 'Color', [1 0.5 0], 'LineWidth', 1);
    plot(f, phi_20, 'b', 'LineWidth', 1);
    grid on;

    title(['B.2 Part 5: Phase (Clean vs Noisy)  ', mod_name]);
    xlabel('Frequency (Hz)');
    ylabel('Phase difference (rad)');

    if is_usb == 1
        xlim([Fc, Fc + BW]);
    else
        xlim([Fc - BW, Fc + BW]);
    end

    ylim([-pi pi]);
    legend('Clean (0)', 'SNR -5 dB', 'SNR 20 dB', 'Location', 'best');
end