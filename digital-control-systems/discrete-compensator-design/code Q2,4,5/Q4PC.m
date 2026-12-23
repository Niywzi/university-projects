clc;
clear;
close all;

s = tf('s');

Ts = 0.002;

z = tf('z', Ts);

Gp = 100/(s^2*(s+1000));

D = 5.3312e5 * (s + 0.1)/(s + 336.29);

Gz = c2d(Gp, Ts, 'zoh');

Dz_matched = c2d(D, Ts, 'matched');

Dz_w = 4.0837e5 * (z - 0.9998)/(z - 0.4038);

Tcl_cont = feedback(D*Gp, 1);

Tcl_matched = feedback(Dz_matched*Gz, 1);

Tcl_w = feedback(Dz_w*Gz, 1);

t_cont = 0:1e-5:0.08;
t_disc = 0:Ts:0.08;

[y_cont, t_cont] = step(Tcl_cont, t_cont);
[y_matched, t_disc] = step(Tcl_matched, t_disc);
[y_w, t_disc] = step(Tcl_w, t_disc);

yss_cont = dcgain(Tcl_cont);
yss_matched = dcgain(Tcl_matched);
yss_w = dcgain(Tcl_w);

info_cont = stepinfo(y_cont, t_cont, yss_cont, 'SettlingTimeThreshold', 0.02);
info_matched = stepinfo(y_matched, t_disc, yss_matched, 'SettlingTimeThreshold', 0.02);
info_w = stepinfo(y_w, t_disc, yss_w, 'SettlingTimeThreshold', 0.02);

Mp_cont = info_cont.Overshoot;
ts_cont = info_cont.SettlingTime;

Mp_matched = info_matched.Overshoot;
ts_matched = info_matched.SettlingTime;

Mp_w = info_w.Overshoot;
ts_w = info_w.SettlingTime;
tp_w = info_w.PeakTime;
yp_w = info_w.Peak;

upperBand = 1.02*yss_w;
lowerBand = 0.98*yss_w;

figure;
plot(t_cont*1000, y_cont, 'LineWidth', 2);
grid on;
hold on;

stairs(t_disc*1000, y_matched, 'LineWidth', 2);

stairs(t_disc*1000, y_w, 'LineWidth', 2);

yline(yss_w, 'k--');

yline(upperBand, 'r:');
yline(lowerBand, 'r:');

xline(ts_w*1000, 'm--', 'LineWidth', 1.5);

plot(tp_w*1000, yp_w, 'ro', 'MarkerSize', 8);

text(tp_w*1000 + 2, yp_w, sprintf('Mp_w = %.2f%%', Mp_w), 'FontSize', 11);

text(ts_w*1000 + 1, 0.15, sprintf('ts_w = %.2f ms', ts_w*1000), 'FontSize', 11);

xlabel('Time (ms)');
ylabel('Output y(t)');
title('Comparison of Continuous, Matched Pole-Zero and w-plane Designs');

legend('Continuous response', 'Matched pole-zero response', 'w-plane response');

xlim([0 80]);
ylim([0 1.25]);


fprintf('w-plane Digital Controller:\n');
Dz_w

fprintf('\nContinuous Step Response Results:\n');
fprintf('Overshoot = %.2f %%\n', Mp_cont);
fprintf('Settling Time = %.5f s = %.2f ms\n', ts_cont, ts_cont*1000);

fprintf('\nMatched Pole-Zero Step Response Results:\n');
fprintf('Overshoot = %.2f %%\n', Mp_matched);
fprintf('Settling Time = %.5f s = %.2f ms\n', ts_matched, ts_matched*1000);

fprintf('\nw-plane Step Response Results:\n');
fprintf('Overshoot = %.2f %%\n', Mp_w);
fprintf('Settling Time = %.5f s = %.2f ms\n', ts_w, ts_w*1000);