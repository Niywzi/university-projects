close all;
clc;

L = 16;   % number of quantization levels

% Use piano_norm as input if it exists (otherwise use x if it already exists)
if exist('piano_norm','var')
    x = piano_norm(:).';      % input signal (row vector)
elseif exist('x','var')
    x = x(:).';               % keep x as row vector
else
    error('Missing signal: piano_norm (or x).');
end

xmin = min(x);                % minimum of the signal
xmax = max(x);                % maximum of the signal

Delta = (xmax - xmin)/L;      % step size between quantization levels

% Reconstruction values (mid-rise style): center of each quantization bin
codebook = xmin + Delta/2 : Delta : xmax - Delta/2;

% Find the bin index for each sample
idx = floor((x - xmin)/Delta) + 1;
idx(idx < 1) = 1;             % clip indices below range
idx(idx > L) = L;             % clip indices above range

xq = codebook(idx);           % quantized signal (replace each sample by its bin value)

disp(['E.1 Uniform Quantization: L = ' num2str(L)]);
disp(['Step size (Delta) = ' num2str(Delta)]);
disp('Reconstruction values (codebook):');
disp(codebook);

n = 1:length(x);              % sample index axis

figure('Name','E.1 Uniform Quantization');
plot(n, x, 'k'); hold on;      % original signal
plot(n, xq, 'r');              % quantized signal
grid on;
title(['E.1 Uniform Quantization, L = ' num2str(L)]);
xlabel('n');
ylabel('Amplitude');
legend('original','quantized','Location','northeast');

Nzoom = min(2000, length(x));  % only zoom a small part so steps are clear

figure('Name','E.1 Uniform Quantization (Zoomed)');
plot(1:Nzoom, x(1:Nzoom), 'k'); hold on;                    % original (zoomed)
stairs(1:Nzoom, xq(1:Nzoom), 'r','LineWidth',1);            % quantized as stairs
grid on;
title(['E.1 Uniform Quantization (Zoomed), L = ' num2str(L)]);
xlabel('n');
ylabel('Amplitude');
legend('original','quantized','Location','northeast');