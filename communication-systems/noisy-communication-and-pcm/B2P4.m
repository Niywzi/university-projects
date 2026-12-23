close all;
clc;

% B.2 (Part 4): Plot the noisy signal in time and frequency domains
% Here we plot the noisy piano results for all SNR values (both spectrum and time).

Fs_mod = 48000;         
Fc_mod = 10000;         

Tc = 1/Fc_mod;           % carrier period
time_win = 50*Tc;        

SNRdB_values = [-5 0 5 10 20];   % same SNR list as before

BW_zoom = [2000 2000 2000 2000 5000 5000];    % spectrum zoom per modulation
mods = {'AM','DSB-SC','SSB-USB','VSB','FM','PM'};  % modulation names

% Put all noisy piano signals in one list (each one is a matrix: rows = SNR cases)
Y_piano = {Yc_AM_piano, Yc_DSB_piano, Yc_SSB_piano, Yc_VSB_piano, Yc_FM_piano, Yc_PM_piano};

base_fig_spec = 500;     % base figure numbers for spectrum
base_fig_time = 600;     % base figure numbers for time

for i = 1:length(mods)
    figure(base_fig_spec + i);
    sgtitle(['B.2 Part 4: Piano Noisy Spectrum  ' mods{i}]);
    % For this mod type: plot spectrum for all SNR values (one subplot per SNR)
    plot_spec_all_snr_func(Y_piano{i}, Fs_mod, Fc_mod, BW_zoom(i), SNRdB_values);

    figure(base_fig_time + i);
    sgtitle(['B.2 Part 4: Piano Noisy Time Domain  ' mods{i}]);
    % For this mod type: plot time waveform for all SNR values (one subplot per SNR)
    plot_time_all_snr_func(Y_piano{i}, Fs_mod, time_win, SNRdB_values);
end

disp('B.2 Part 4 is done.');   % done message


function plot_spec_all_snr_func(Y_mat, Fs_mod, Fc_mod, BW_zoom, SNRdB_values)
    numSNR = length(SNRdB_values);     % number of SNR cases

    Nfft = 8192;                       % FFT size for smoother spectrum

    Nall = size(Y_mat,2);              % total samples in each noisy signal row
    Nseg = round(0.05 * Fs_mod);       % take a short segment (~50 ms) for FFT
    if Nseg > Nall
        Nseg = Nall;
    end
    if Nseg < 2048 && Nall >= 2048
        Nseg = 2048;
    end

    f = linspace(-Fs_mod/2, Fs_mod/2, Nfft);   % frequency axis for FFT
    idx_bw = (f >= (Fc_mod - BW_zoom)) & (f <= (Fc_mod + BW_zoom)); % only the band around Fc

    mags = cell(1, numSNR);            % store spectrum curves for each SNR
    floor_band = zeros(1, numSNR);     % typical level in the zoom band (median)
    peak_band = zeros(1, numSNR);      % peak level in the zoom band

    w = hann(Nseg).';                  % window to reduce leakage (same idea as before)
    wnorm = sum(w);                    % simple normalization

    for k = 1:numSNR
        y = Y_mat(k,:);                % noisy signal for SNR k
        y = y(:).';
        yseg = y(1:Nseg);              % take first segment
        yseg = yseg .* w;              % apply window

        Y = fftshift(fft(yseg, Nfft)); % FFT and center it
        mag = 20*log10(abs(Y)/wnorm + 1e-12);  % magnitude in dB

        mags{k} = mag;

        mb = mag(idx_bw);              % only values around Fc
        floor_band(k) = median(mb);    % typical level in band
        peak_band(k) = max(mb);        % peak in band
    end

    % Set same y-limits for all subplots so they are easy to compare
    y_top = max(peak_band) + 5;
    y_bot = min(floor_band) - 15;

    for k = 1:numSNR
        subplot(numSNR, 1, k);
        plot(f, mags{k});              % plot spectrum for this SNR
        title(['SNR = ' num2str(SNRdB_values(k)) ' dB']);
        xlabel('Frequency (Hz)');
        ylabel('dB');
        xlim([Fc_mod-BW_zoom Fc_mod+BW_zoom]); % zoom around Fc (same idea as before)
        ylim([y_bot y_top]);           % fixed y-range for fair comparison
        grid on;
    end
end

function plot_time_all_snr_func(Y_mat, Fs_mod, time_win, SNRdB_values)
    numSNR = length(SNRdB_values);     % number of SNR cases

    Nall = size(Y_mat,2);
    Nseg = round(time_win * Fs_mod);   % time samples to plot (same idea as before)
    if Nseg > Nall
        Nseg = Nall;
    end
    if Nseg < 256
        Nseg = min(Nall, 256);
    end

    t = (0:Nseg-1)/Fs_mod;             % time axis

    % Find one common amplitude limit so all time plots are comparable
    A = 0;
    for k = 1:numSNR
        y = Y_mat(k,:);
        y = y(:).';
        yseg = y(1:Nseg);
        A = max(A, max(abs(yseg)));
    end
    if A == 0
        A = 1;
    end

    for k = 1:numSNR
        y = Y_mat(k,:);                % noisy signal for this SNR
        y = y(:).';
        yseg = y(1:Nseg);

        subplot(numSNR, 1, k);
        plot(t, yseg);                 % plot time waveform
        title(['SNR = ' num2str(SNRdB_values(k)) ' dB']);
        xlabel('Time (s)');
        ylabel('Amp');
        xlim([0 time_win]);            % same time window for all
        ylim([-A A]);                  % same amplitude range for all
        grid on;
    end
end 