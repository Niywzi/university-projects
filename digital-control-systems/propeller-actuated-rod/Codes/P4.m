clc;
clear;
close all;

% Continuous plant
s = tf('s');
G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Sample times
sample_times = [0.01 0.05 0.1];

GM_values = zeros(size(sample_times));
GM_dB_values = zeros(size(sample_times));
PM_values = zeros(size(sample_times));
BW_values = zeros(size(sample_times));

for i = 1:length(sample_times)

    T = sample_times(i);

    % ZOH discretization
    Gd = c2d(G,T,'zoh');
    Gd.Variable = 'z';

    fprintf('\nResults for T = %.2f s\n',T);

    disp('Discrete transfer function:');
    Gd

    % Frequency domain results
    [GM,PM,Wcg,Wcp] = margin(Gd);

    GM_dB = 20*log10(GM);

    dc_gain = dcgain(Gd);
    Gcl = feedback(Gd,1);
    BW = bandwidth(Gcl);

    GM_values(i) = GM;
    GM_dB_values(i) = GM_dB;
    PM_values(i) = PM;
    BW_values(i) = BW;

    % Stable gain interval
    [numd,dend] = tfdata(Gd,'v');

    if length(numd) < length(dend)
        numd = [zeros(1,length(dend)-length(numd)) numd];
    end

    gain_values = logspace(-10,10,20000);
    stable_gain_mask = false(size(gain_values));

    for j = 1:length(gain_values)

        characteristic_polynomial = dend + gain_values(j)*numd;
        closed_loop_poles = roots(characteristic_polynomial);
        stable_gain_mask(j) = all(abs(closed_loop_poles) < 1-1e-9);

    end
    fprintf('Gain margin: %.8g\n',GM);
    fprintf('Gain margin in dB: %.8g dB\n',GM_dB);
    fprintf('Phase margin: %.8g deg\n',PM);
    fprintf('Bandwidth: %.8g rad/s\n',BW);

    % Root locus
    figure;
    rlocus(Gd);
    hold on;

    sgtitle(['Root Locus of the Discrete Plant for T = ' num2str(T) ' s']);

    axis equal;
    xlim([-3.5 1.5]);
    ylim([-2.5 2.5]);
    xlabel('Real Axis');
    ylabel('Imaginary Axis');

    % Bode diagram
    figure;
    margin(Gd);
    sgtitle(['Bode Diagram of the Discrete Plant for T = ' num2str(T) ' s']);

end

