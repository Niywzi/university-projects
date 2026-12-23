% Q2
%% You should change the block of pulse with step in Q2simulink.slx and run it and then run this code
clc;
close all;
% Step response of identified continuous system 
[y_id, t_id] = step(sysc);

figure;
plot(t_id, y_id, 'LineWidth', 1.5);
grid on;

title('Step Response of Identified Continuous System');
xlabel('Time (s)');
ylabel('Output y(t)');
legend('y-id');

clc;

% Sampling time Ts=0.01
Ts = 0.01;

% Black-box step response saved from Simulink
t_bb = out.tout(:);
y_bb = out.y(:);

% Multiply Cd by 0.01
Cd_new = 0.01*Cd;
% Build continuous time identified system from (Ad,Bd,Cd)
sysd = ss(Ad , Bd , Cd_new , 0, Ts);
sysc = d2c(sysd , 'zoh ');

% Step response of identified continuous time system
[y_id, t_id] = step(sysc);
y_id = squeeze(y_id);
y_id = y_id(:);
t_id = t_id(:);

% Interpolate identified response on black-box time grid
t_end = min(t_bb(end), t_id(end));
idx = (t_bb <= t_end);

t_common = t_bb(idx);
y_bb_common = y_bb(idx);

y_id_common = interp1(t_id, y_id, t_common, 'linear');

% Plot both responses in one figure (title, labels, legend)
figure;
plot(t_common, y_bb_common, 'LineWidth', 1.5);
hold on;
plot(t_common, y_id_common, 'LineWidth', 1.5);
grid on;

title('Step Response Comparison (Identified vs Black Box)');
xlabel('Time (s)');
ylabel('Output y(t)');
legend('Black box', 'y-id');

% Plotting and calculating error

er_BB_ID = y_bb_common - y_id_common;

figure;
plot(t_common, er_BB_ID, 'LineWidth', 1.5);
grid on;
title('Difference: Black box - Identified');
xlabel('Time (s)');
ylabel('e(t)');

err_ratio = norm(er_BB_ID,"fro") / norm(y_bb_common,"fro");

fprintf('Relative error : %.6g\n', err_ratio);



