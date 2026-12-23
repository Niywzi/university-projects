clc;
clear;
close all;

T = 0.1;         
s = tf('s');

% ZOH transfer function
Gzoh = (1 - exp(-s*T))/s;

% Bode plot
figure;
bode(Gzoh)
grid on
title('Bode Plot of ZOH')

wmin = 1;
wmax = 2*pi/T;

figure;
bode(Gzoh, {wmin, wmax})
grid on
title('Bode Plot of ZOH')