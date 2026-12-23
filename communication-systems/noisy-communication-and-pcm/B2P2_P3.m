close all;
clc;

% B.2 (Part 2): Generate AWGN aligned with x[n] and scale it for SNR
% In this part we create noise vectors that have the same length as each modulated signal.

SNRdB_values = [-5 0 5 10 20];     % the SNR cases we want to test

% For each modulation: make noise for all SNR values, and also save sigma and signal power
[Nc_AM_piano,  sigma_AM_piano,  Ps_AM_piano]  = awgn_noise_func(Xc_AM_piano,  SNRdB_values);
[Nc_DSB_piano, sigma_DSB_piano, Ps_DSB_piano] = awgn_noise_func(Xc_DSB_piano, SNRdB_values);
[Nc_SSB_piano, sigma_SSB_piano, Ps_SSB_piano] = awgn_noise_func(Xc_SSB_piano, SNRdB_values);
[Nc_VSB_piano, sigma_VSB_piano, Ps_VSB_piano] = awgn_noise_func(Xc_VSB_piano, SNRdB_values);
[Nc_FM_piano,  sigma_FM_piano,  Ps_FM_piano]  = awgn_noise_func(Xc_FM_piano,  SNRdB_values);
[Nc_PM_piano,  sigma_PM_piano,  Ps_PM_piano]  = awgn_noise_func(Xc_PM_piano,  SNRdB_values);

disp('B.2 Part 2 is done.');    


% B.2 (Part 3): Add noise sample by sample to obtain the noisy modulated signal
% y[n] = x[n] + n[n]
% Here we add the generated noise to each clean modulated signal, for every SNR row.

Yc_AM_piano  = add_noise_func(Xc_AM_piano,  Nc_AM_piano);
Yc_DSB_piano = add_noise_func(Xc_DSB_piano, Nc_DSB_piano);
Yc_SSB_piano = add_noise_func(Xc_SSB_piano, Nc_SSB_piano);
Yc_VSB_piano = add_noise_func(Xc_VSB_piano, Nc_VSB_piano);
Yc_FM_piano  = add_noise_func(Xc_FM_piano,  Nc_FM_piano);
Yc_PM_piano  = add_noise_func(Xc_PM_piano,  Nc_PM_piano);

disp('B.2 Part 3 is done.');       

% FUNCTION DEFINITIONS


function Y_mat = add_noise_func(x_mod, N_mat)
    x_mod = x_mod(:).';            % force x_mod to be a row vector
    [L, N] = size(N_mat);          % L = number of SNR cases, N = samples per noise row

    % If noise is stored as (N x L) by mistake, transpose it to be (L x N)
    if N ~= length(x_mod) && L == length(x_mod)
        N_mat = N_mat.';
        [L, N] = size(N_mat);
    end

    Y_mat = zeros(L, N);           % output: one noisy signal per row (each row is one SNR)

    for k = 1:L
        Y_mat(k,:) = x_mod + N_mat(k,:);   % add noise row k to the clean signal
    end
end


function [N_mat, sigma_vec, Ps] = awgn_noise_func(x_mod, SNRdB_values)
    x_mod = x_mod(:).';            % make x_mod a row vector
    N = length(x_mod);             % number of samples in the signal

    Ps = (1/N) * sum(x_mod.^2);    % average signal power (used to set the noise power)

    L = length(SNRdB_values);      
    sigma_vec = zeros(1, L);       % store sigma for each SNR
    N_mat = zeros(L, N);           % noise matrix: each row is noise for one SNR

    for k = 1:L
        % sigma is chosen so that Ps / Pn = 10^(SNR/10)
        sigma = sqrt(Ps / (10^(SNRdB_values(k)/10)));
        N_mat(k,:) = sigma * randn(1, N);  % AWGN samples for this SNR
        sigma_vec(k) = sigma;              % save sigma value
    end
end