clc;
clear;
close all;

s = tf('s');

Gp = 100/(s^2*(s+1000));

D = 5.3312e5 * (s + 0.1)/(s + 336.29);

Tcl = feedback(D*Gp, 1);

t = 0:1e-5:0.08;
[y, t] = step(Tcl, t);

yss = dcgain(Tcl);

info = stepinfo(y, t, yss, 'SettlingTimeThreshold', 0.02);

Mp = info.Overshoot;
ts = info.SettlingTime;
tp = info.PeakTime;
yp = info.Peak;

upperBand = 1.02*yss;
lowerBand = 0.98*yss;

figure;
plot(t*1000, y, 'LineWidth', 2);
grid on;
hold on;

yline(yss, 'k--');

yline(upperBand, 'r:');
yline(lowerBand, 'r:');

xline(ts*1000, 'm--', sprintf('Settling Time = %.2f ms', ts*1000), 'LineWidth', 1.5);

plot(tp*1000, yp, 'ro', 'MarkerSize', 8);

text(tp*1000, yp, sprintf('  Overshoot = %.2f%%', Mp), 'FontSize', 11, 'VerticalAlignment', 'bottom');

xlabel('Time (ms)');
ylabel('Output y(t)');
title('Step Response with Continuous Controller');


fprintf('Controller:\n');
D

fprintf('\nStep Response Results:\n');
fprintf('Overshoot = %.2f %%\n', Mp);
fprintf('Settling Time = %.5f s = %.2f ms\n', ts, ts*1000);
