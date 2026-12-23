close all;
clc;

% E.2: Quantization Error (PCM, no noise)
% Here we compute the quantization error: e_q[n] = x[n] - xq[n].

x = piano_norm(:).';        % input message (piano), as a row vector
Llevels = 16;               % number of quantization levels

% Quantize x using the same uniform quantizer idea from E.1
[xq, q_index, Delta, q_levels] = uniform_quantizer_func(x, Llevels);

eq = x - xq;                % quantization error signal

disp('E.2 done: quantization error computed.');

figure;
plot(eq);                   % error in time (sample index)
grid on;
title(['E.2 Quantization Error e_q[n],  L = ' num2str(Llevels)]);
xlabel('n');
ylabel('e_q[n]');

figure;
histogram(eq, 60);          % error distribution
grid on;
title('E.2 Error Histogram');
xlabel('e_q');
ylabel('count');

m_eq = mean(eq);            % mean of the quantization error
v_eq = var(eq);             % variance of the quantization error

disp(['mean(e_q) = ' num2str(m_eq)]);
disp(['var(e_q)  = ' num2str(v_eq)]);
disp(['Delta     = ' num2str(Delta)]);



function [xq, q_index, Delta, q_levels] = uniform_quantizer_func(x, Llevels)

    x = x(:).';                                 % force row vector
    xmin = min(x);                              % min of input range
    xmax = max(x);                              % max of input range

    Delta = (xmax - xmin) / Llevels;            % step size

    q_levels = xmin + (Delta/2) + (0:Llevels-1)*Delta;  % reconstruction values

    q_index = floor((x - xmin)/Delta);          % bin index for each sample (0 to L-1)

    q_index(q_index < 0) = 0;                   % clip to valid range
    q_index(q_index > Llevels-1) = Llevels-1;

    xq = q_levels(q_index + 1);                 % map indices to reconstruction values

end