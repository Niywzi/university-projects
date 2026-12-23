clc;
clear;
close all;

s = tf('s');

Ts = 0.002;

Gp = 100/(s^2*(s+1000));

D = 5.3312e5 * (s + 0.1)/(s + 336.29);

Gz = c2d(Gp, Ts, 'zoh');

Dz = c2d(D, Ts, 'matched');

Tcl_cont = feedback(D*Gp, 1);

Tcl_disc = feedback(Dz*Gz, 1);

t_cont = 0:1e-5:0.08;
t_disc = 0:Ts:0.08;

[y_cont, t_cont] = step(Tcl_cont, t_cont);
[y_disc, t_disc] = step(Tcl_disc, t_disc);

yss_disc = dcgain(Tcl_disc);

info_disc = stepinfo(y_disc, t_disc, yss_disc, 'SettlingTimeThreshold', 0.02);

Mp_disc = info_disc.Overshoot;
ts_disc = info_disc.SettlingTime;
tp_disc = info_disc.PeakTime;
yp_disc = info_disc.Peak;

upperBand = 1.02*yss_disc;
lowerBand = 0.98*yss_disc;

figure;
plot(t_cont*1000, y_cont, 'LineWidth', 2);
grid on;
hold on;

stairs(t_disc*1000, y_disc, 'LineWidth', 2);

yline(yss_disc, 'k--');
yline(upperBand, 'r:');
yline(lowerBand, 'r:');

xline(ts_disc*1000, 'm--', 'LineWidth', 1.5);

plot(tp_disc*1000, yp_disc, 'ro', 'MarkerSize', 8, 'LineWidth', 1.5);

plot([tp_disc tp_disc]*1000, [yss_disc yp_disc], 'r--', 'LineWidth', 1.2);

text(tp_disc*1000 + 2, yp_disc, sprintf('Mp = %.2f%%', Mp_disc));

text(ts_disc*1000 + 1, 0.15, sprintf('ts = %.2f ms', ts_disc*1000), 'FontSize', 11, 'Color', 'm');

xlabel('Time (ms)');
ylabel('Output y(t)');
title('Continuous Response vs Digital Controller');

xlim([0 80]);
ylim([0 1.25]);

fprintf('Discrete Controller with Matched Pole-Zero:\n');
Dz

fprintf('Discrete Plant with ZOH:\n');
Gz

fprintf('\nDiscrete Step Response Results:\n');
fprintf('Overshoot = %.2f %%\n', Mp_disc);
fprintf('Settling Time = %.5f s = %.2f ms\n', ts_disc, ts_disc*1000);