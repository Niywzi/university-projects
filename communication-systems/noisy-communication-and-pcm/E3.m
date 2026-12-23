close all;
clc;

x = piano_norm(:).';                 % input signal (piano), as row vector
L_list = [4 8 16 32 64 128 256];     % different quantization levels to test

SQNR_dB = zeros(size(L_list));       % store SQNR result for each L

for i = 1:length(L_list)
    L = L_list(i);                   % current number of levels

    xmin = min(x);                   % signal min
    xmax = max(x);                   % signal max
    Delta = (xmax - xmin) / L;       % step size for this L

    q_levels = xmin + (Delta/2) + (0:L-1)*Delta;  % reconstruction values (midpoints)

    idx = floor((x - xmin) / Delta) + 1;          % bin index for each sample (1..L)
    idx(idx < 1) = 1;                             % clip to range
    idx(idx > L) = L;

    xhat = q_levels(idx);             % quantized (reconstructed) signal

    eq = x - xhat;                    % quantization error

    Px = mean(x.^2);                  % signal power
    Pe = mean(eq.^2);                 % error power

    SQNR_dB(i) = 10*log10(Px / Pe);   % SQNR in dB for this L
end

figure('Name','E.3 SQNR vs L');
plot(L_list, SQNR_dB, '-o', 'LineWidth', 1);   % SQNR trend as L increases
grid on;
xlabel('Quantization levels (L)');
ylabel('SQNR (dB)');
title('E.3 SQNR vs Quantization Levels');

figure('Name','E.3 SQNR vs bits');
plot(log2(L_list), SQNR_dB, '-o', 'LineWidth', 1); % same plot but using bits = log2(L)
grid on;
xlabel('Bits (log_2 L)');
ylabel('SQNR (dB)');
title('E.3 SQNR vs Number of Bits');