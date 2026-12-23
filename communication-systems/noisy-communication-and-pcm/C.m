close all;
clc;

SNRdB_values = [-5 0 5 10 20];   % SNR rows order inside Yc_* matrices

need_vars = {'Fs_mod','Fc','Ac','mu','kf','h_LPF','delay_LPF','B_msg','piano_norm', ...
    'Yc_AM_piano','Yc_DSB_piano','Yc_SSB_piano','Yc_VSB_piano','Yc_FM_piano','Yc_PM_piano', ...
    'Xc_AM_piano','Xc_DSB_piano','Xc_SSB_piano','Xc_VSB_piano','Xc_FM_piano','Xc_PM_piano'};
for i = 1:numel(need_vars)
    if ~exist(need_vars{i}, 'var')
        error(['Missing variable: ' need_vars{i}]);
    end
end

% If kp exists use it for PM, otherwise use kf 
if exist('kp','var')
    kp_use = kp;
else
    kp_use = kf;
end

schemes = {'AM','DSB-SC','SSB-USB','VSB','FM','PM'};   % modulation types
Ycells  = {Yc_AM_piano, Yc_DSB_piano, Yc_SSB_piano, Yc_VSB_piano, Yc_FM_piano, Yc_PM_piano}; % noisy signals
Xcells  = {Xc_AM_piano, Xc_DSB_piano, Xc_SSB_piano, Xc_VSB_piano, Xc_FM_piano, Xc_PM_piano}; % clean signals

twin = 5e-3;   % show only first 5 ms in time plots

for s = 1:numel(schemes)
    name = schemes{s};

    Ymat = Ycells{s};
    if isvector(Ymat), Ymat = Ymat(:).'; end   % make sure it is 2D

    xclean = Xcells{s};
    xclean = xclean(:).';                      % clean signal as row

    L = size(Ymat,1);                          % number of SNR cases (rows)

    mrec_noisy_all = cell(1,L);                % store demod(noisy) for all SNR rows
    mref_all = cell(1,L);                      % store reference for all SNR rows

    % Demod the clean modulated signal once (for comparison)
    mrec_clean = demod_one(xclean, name, Fs_mod, Fc, Ac, mu, kf, kp_use, h_LPF, delay_LPF);

    for k = 1:L
        y = Ymat(k,:);                         % noisy modulated signal for this SNR row
        mrec_noisy = demod_one(y, name, Fs_mod, Fc, Ac, mu, kf, kp_use, h_LPF, delay_LPF);

        % Align lengths so plots compare fairly
        minLen = min([length(piano_norm), length(mrec_clean), length(mrec_noisy)]);
        mref = piano_norm(1:minLen);

        mrec_noisy_all{k} = mrec_noisy(1:minLen);
        mref_all{k} = mref(:).';
    end
    mrec_clean = mrec_clean(1:min([length(mrec_clean), length(piano_norm), length(mrec_noisy_all{1})]));

    % Time plots: original vs demod(clean) vs demod(noisy)
    fig1 = figure('Name', ['Part C Time ' name]);
    axT = gobjects(L,1);
    for k = 1:L
        mrec_noisy = mrec_noisy_all{k};
        mref = mref_all{k};

        minLen = min([length(mref), length(mrec_clean), length(mrec_noisy)]);
        mref = mref(1:minLen);
        mcln = mrec_clean(1:minLen);
        mnoi = mrec_noisy(1:minLen);

        t_rec = (0:minLen-1)/Fs_mod;
        nshow = min(minLen, max(1, round(twin*Fs_mod)));

        axT(k) = subplot(L,1,k);
        h1 = plot(t_rec(1:nshow), mref(1:nshow), 'k', 'LineWidth', 1); hold on;
        h2 = plot(t_rec(1:nshow), mcln(1:nshow), 'g', 'LineWidth', 1);
        h3 = plot(t_rec(1:nshow), mnoi(1:nshow), 'b', 'LineWidth', 1); hold off;
        grid on;
        title(['SNR = ' num2str(SNRdB_values(k)) ' dB']);
        xlabel('Time (s)');
        ylabel('Amp');
    end
    legend(axT(1), [h1 h2 h3], {'m[n] (original)','demod (clean)','demod (noisy)'}, 'Location','northeast');
    sgtitle(['Part C: Demodulated Time Domain (piano)  ' name]);

    % Spectrum plots: same 3 signals but in frequency domain
    fig2 = figure('Name', ['Part C Spectrum ' name]);
    axF = gobjects(L,1);
    for k = 1:L
        mrec_noisy = mrec_noisy_all{k};
        mref = mref_all{k};

        minLen = min([length(mref), length(mrec_clean), length(mrec_noisy)]);
        mref = mref(1:minLen);
        mcln = mrec_clean(1:minLen);
        mnoi = mrec_noisy(1:minLen);

        % Remove DC before FFT (same idea as earlier spectrum parts)
        mref = mref - mean(mref);
        mcln = mcln - mean(mcln);
        mnoi = mnoi - mean(mnoi);

        Nfft = 2^nextpow2(minLen);
        f = (-Nfft/2:Nfft/2-1) * (Fs_mod/Nfft);

        Mref = fftshift(fft(mref, Nfft));
        Mcln = fftshift(fft(mcln, Nfft));
        Mnoi = fftshift(fft(mnoi, Nfft));

        Mref_dB = 20*log10(abs(Mref) + 1e-10);
        Mcln_dB = 20*log10(abs(Mcln) + 1e-10);
        Mnoi_dB = 20*log10(abs(Mnoi) + 1e-10);

        axF(k) = subplot(L,1,k);
        g1 = plot(f, Mref_dB, 'k', 'LineWidth', 1); hold on;
        g2 = plot(f, Mcln_dB, 'g', 'LineWidth', 1);
        g3 = plot(f, Mnoi_dB, 'b', 'LineWidth', 1); hold off;
        grid on;
        xlim([-2*B_msg 2*B_msg]);
        title(['SNR = ' num2str(SNRdB_values(k)) ' dB']);
        xlabel('Frequency (Hz)');
        ylabel('dB');
    end
    legend(axF(1), [g1 g2 g3], {'m[n] spectrum','demod spectrum (clean)','demod spectrum (noisy)'}, 'Location','northeast');
    sgtitle(['Part C: Demodulated Spectrum (piano)  ' name]);

end

disp('Part C done.');

function mrec = demod_one(sig, name, Fs_mod, Fc, Ac, mu, kf, kp_use, h_LPF, delay_LPF)
    sig = sig(:).';                 % force row
    N = length(sig);
    t = (0:N-1)/Fs_mod;             % time axis

    % Same demod ideas as before: mix/LPF for linear, phase/freq for angle
    switch name
        case 'AM'
            z = sig .* cos(2*pi*Fc*t);
            z = filter(h_LPF, 1, z);
            z = z(delay_LPF+1:end);
            mrec = (2/(Ac*mu)) * (z - (Ac/2));

        case 'DSB-SC'
            z = sig .* cos(2*pi*Fc*t);
            z = filter(h_LPF, 1, z);
            z = z(delay_LPF+1:end);
            mrec = (2/Ac) * z;

        case 'SSB-USB'
            z = sig .* cos(2*pi*Fc*t);
            z = filter(h_LPF, 1, z);
            z = z(delay_LPF+1:end);
            mrec = (2/Ac) * z;

        case 'VSB'
            z = sig .* cos(2*pi*Fc*t);
            z = filter(h_LPF, 1, z);
            z = z(delay_LPF+1:end);
            mrec = (2/Ac) * z;

        case 'FM'
            Ts = 1/Fs_mod;
            ya = hilbert(sig);
            phi = unwrap(angle(ya));
            dphi = [diff(phi), phi(end)-phi(end-1)];
            inst_f = dphi/(2*pi*Ts);
            mraw = (inst_f - Fc)/kf;
            mraw = filter(h_LPF, 1, mraw);
            mrec = mraw(delay_LPF+1:end);

        case 'PM'
            ya = hilbert(sig);
            phi = unwrap(angle(ya));
            phic = 2*pi*Fc*t;
            mraw = (phi - phic)/kp_use;
            w = min(200, length(mraw));
            mraw = mraw - mean(mraw(1:w));
            mraw = filter(h_LPF, 1, mraw);
            mrec = mraw(delay_LPF+1:end);
    end

    mrec = mrec(:).';
end