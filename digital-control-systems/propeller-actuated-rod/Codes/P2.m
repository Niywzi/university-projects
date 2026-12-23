clc;
clear;
close all;

% Laplace variable
s = tf('s');

% Plant
G = 3.29729e8 / (s^2 * (s^2 + 37848.8704*s + 4.657053e6));

% Analog controller
C = 10*(s + 1)/(s + 100);

% Closed-loop system
T = minreal(feedback(C*G,1));

% Show transfer function
disp('Closed loop transfer function:');
T

% Calculate closed-loop poles
closed_loop_poles = pole(T);
disp('Closed-loop poles:');
fprintf('%.6f\n',closed_loop_poles);


% Plot step response
figure;
[y,t] = step(T,5);

plot(t,y,'b','LineWidth',2);
hold on;
yline(1,'--r','LineWidth',1.2);

grid on;
box on;
title('Step Response of the Controlled System');
xlabel('Time (s)');
ylabel('Output');
legend('Controlled System','Reference','Location','best');

% Calculate response data
info = stepinfo(T,'SettlingTimeThreshold',0.02);

rise_time = info.RiseTime;
settling_time = info.SettlingTime;
peak_time = info.PeakTime;
peak_value = info.Peak;
overshoot = info.Overshoot;

% Calculate steady-state data
final_value = dcgain(T);
steady_state_error = abs(1-final_value);

% Show results
fprintf('\nTransient response characteristics:\n');
fprintf('Rise time = %.5f s\n',rise_time);
fprintf('Settling time (2%%) = %.5f s\n',settling_time);
fprintf('Peak time = %.5f s\n',peak_time);
fprintf('Peak value = %.5f\n',peak_value);
fprintf('Maximum overshoot = %.4f %%\n',overshoot);

fprintf('\nSteady state characteristics:\n');
fprintf('Final output value = %.6f\n',final_value);
fprintf('Steady-state error = %.6f\n',steady_state_error);