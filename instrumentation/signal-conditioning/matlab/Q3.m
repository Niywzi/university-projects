%Q3 plotting analog signal
clc;
clear;
close all;

Vref = 4.8;
% simulating the digital numbers 
D_one_cycle = [255:-1:0, 1:255];

% repeating the cycle to get the wave
D = repmat(D_one_cycle, 1, 8);

Vout = (D/256) * Vref;

n = 0:length(D)-1;
% plotting
figure;
stairs(n, Vout, 'LineWidth', 2);
hold on;
plot(n, Vout);

grid on;
xlabel('Step number');
ylabel('Vout');
title('Output of 8 bit R-2R DAC');

ylim([0 4.8]);
xlim([0 4000]);
yticks(0:0.3:4.8);

