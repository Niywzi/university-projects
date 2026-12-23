close all;
clc;

% B.2 (Part 1): only piano
% Here we only plot the clean (no noise) piano results for all modulators.

Fs_mod = 48000;          % common sampling rate (48 kHz)
Fc_mod = 10000;          % carrier frequency (10 kHz)

Tc = 1/Fc_mod;           % carrier period
time_win = 50*Tc;        % show only a short time window (50 carrier cycles)

% Zoom bandwidths are used for spectrum plots around Fc for each mod type

BW_zoom = [2000 2000 2000 2000 15000 15000];

base_fig = 360;        

figure(base_fig + 1);
sgtitle('B.2 Step 1: Piano Clean (AM + DSB-SC)');

% Plot AM and DSB-SC (spectrum and time) for the piano
plot_pair_func(Xc_AM_piano,  Fs_mod, Fc_mod, BW_zoom(1), time_win, 1, 'AM');
plot_pair_func(Xc_DSB_piano, Fs_mod, Fc_mod, BW_zoom(2), time_win, 2, 'DSB-SC');


figure(base_fig + 2);
sgtitle('B.2 Step 1: Piano Clean (SSB-USB + VSB)');

% Plot SSB-USB and VSB
plot_pair_func(Xc_SSB_piano, Fs_mod, Fc_mod, BW_zoom(3), time_win, 1, 'SSB-USB');
plot_pair_func(Xc_VSB_piano, Fs_mod, Fc_mod, BW_zoom(4), time_win, 2, 'VSB');


figure(base_fig + 3);
sgtitle('B.2 Step 1: Piano Clean (FM + PM)');

% Plot FM and PM 
plot_pair_func(Xc_FM_piano, Fs_mod, Fc_mod, BW_zoom(5), time_win, 1, 'FM');
plot_pair_func(Xc_PM_piano, Fs_mod, Fc_mod, BW_zoom(6), time_win, 2, 'PM');



function plot_pair_func(x, Fs_mod, Fc_mod, BW_zoom, time_win, idx, mod_name)
    % This function makes 2 plots for one signal:
    % 1) magnitude spectrum (zoomed around Fc)
    % 2) time domain waveform

    x = x(:).';               % force row vector 
    N = length(x);            % number of samples

    t = (0:N-1)/Fs_mod;       % time axis in seconds

    X = fftshift(fft(x, N));  % FFT and shift so 0 Hz is centered
    f = linspace(-Fs_mod/2, Fs_mod/2, N);  % frequency axis (Hz)

    subplot(4,1,2*idx-1);
    % magnitude in dB (small value added to avoid log(0))
    plot(f, 20*log10(abs(X) + 1e-10));
    title([mod_name ' Magnitude Spectrum']);
    xlabel('Frequency (Hz)');
    ylabel('dB');
    xlim([Fc_mod-BW_zoom Fc_mod+BW_zoom]); % zoom around carrier Fc
    grid on;

    subplot(4,1,2*idx);
    % time plot (only show the first time_win seconds)
    plot(t, x);
    title([mod_name ' Time Domain']);
    xlabel('Time (s)');
    ylabel('Amp');
    xlim([0 time_win]);
    grid on;
end