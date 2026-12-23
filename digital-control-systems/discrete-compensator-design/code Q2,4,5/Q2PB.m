clc;
clear;
close all;

% Given data
Ts = 0.8;
tfinal = 10;

% Define transfer function variables
s = tf('s');
z = tf('z', Ts);

% Continuous plant
Gs = 1/(s*(s+2));

% Continuous compensator
Ds = 4*(s+2)/(s+2.4);

% Closed-loop continuous system
Tc = feedback(Ds*Gs, 1);

% Discrete plant using ZOH
Gz = c2d(Gs, Ts, 'zoh');

% Discrete compensator for Ts = 0.8
a = 0.1089;
Kd = 3.9255;
pc = -0.4;

Dz = Kd*(z-a)/(z-pc);

% Closed-loop discrete system
Tz = feedback(Dz*Gz, 1);

% Step response comparison
figure;
step(Tc, tfinal);
hold on;
step(Tz, tfinal);
grid on;
legend('Continuous design', 'Discrete design Ts = 0.8', 'Location', 'best');
title('Step Response Comparison');
xlabel('Time (sec)');
ylabel('Output');

% Discrete step response with sample points
t = 0:Ts:tfinal;
[y_z, t_z] = step(Tz, t);

figure;
stairs(t_z, y_z, 'LineWidth', 1.5);
hold on;
plot(t_z, y_z, 'o', 'LineWidth', 1.2);
grid on;
title('Discrete Step Response with Sample Points');
xlabel('Time (sec)');
ylabel('Output');
yline(dcgain(Tz), '--', 'Final Value');

% Poles
poles_continuous = pole(Tc);
poles_discrete = pole(Tz);

% Step information
info_c = stepinfo(Tc);
info_z = stepinfo(Tz);

% Display only required results
fprintf('\nContinuous closed-loop poles:\n');
disp(poles_continuous);

fprintf('Discrete closed-loop poles:\n');
disp(poles_discrete);

fprintf('\nContinuous design:\n');
fprintf('Rise Time = %.4f sec\n', info_c.RiseTime);
fprintf('Overshoot = %.2f %%\n', info_c.Overshoot);
fprintf('Settling Time = %.4f sec\n', info_c.SettlingTime);

fprintf('\nDiscrete design Ts = 0.8:\n');
fprintf('Rise Time = %.4f sec\n', info_z.RiseTime);
fprintf('Overshoot = %.2f %%\n', info_z.Overshoot);
fprintf('Settling Time = %.4f sec\n', info_z.SettlingTime);