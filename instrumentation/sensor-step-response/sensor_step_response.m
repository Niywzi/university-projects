% Q5
clc;
close all;
clear;
% Load data
Data = readtable('Data.csv'); 
y1 = Data{:,1}; % output_1
y3 = Data{:,3}; % output_3
% Time vector
t = 0:0.1:5;

% output_2 i assumed a = 1.5
y2 = 1.5 * ones(size(t));  

% Plot
figure;
plot(t, y1, 'r-', 'LineWidth', 1.5); hold on;
plot(t, y2, 'b-', 'LineWidth', 1.5); hold on;
plot(t, y3, 'g-', 'LineWidth', 1.5);
xlabel('Time (s)');
ylabel('Output Value');
title('Step Responses');
legend('Output 1','Output 2','Output 3','Location','best');
grid on;


% Sensor 1

% Sensitivity
% We use the average of the 10 last points for an accurate final value
K1= mean(y1(end-10:end));
Sensitivity1 = K1;

% Time constant
target = 0.63 * K1;
[~,idx] = min(abs(y1 - target));
tau1 = t(idx);

fprintf('Sensor 1\n');
fprintf('Sensitivity = %.4f\n', Sensitivity1);
fprintf('Time Constant = %.4f s\n', tau1);
fprintf('Gain K = %.4f\n', K1);

% Sensor 2 

K2 = 1.5;
Sensitivity2 = K2;
fprintf('\nSensor 2\n');
fprintf('Sensitivity = %.4f\n', Sensitivity2);
fprintf('Gain K = %.4f\n', K2);


% Sensor 3 
% Using the average of the 10 last points for an accurate final value
K3 = mean(y3(end-10:end));

% Time constant

target = 0.63 * K3;

% Finding the first point to reach 0.63 final value
idx = find(y3 >= target, 1);
tau3 = t(idx);

% Sensitivity 
Sensitivity3 = K3;

% Overshoot Mp
y_peak = max(y3);
Mp = (y_peak - K3) / K3;

% Damping ratio
zeta = -log(Mp) / sqrt(pi^2 + (log(Mp))^2);

% Time of peak
idxp = find(y3 == y_peak,1);
Tp = t(idxp);

% Natural frequency wn (rad/sec)
wn = pi / (Tp * sqrt(1 - zeta^2));


fprintf('\nSensor 3\n');
fprintf('Sensitivity = %.4f\n', Sensitivity3);
fprintf('Time Constant = %.4f s\n', tau3);
fprintf('Gain K = %.4f\n', K3);
fprintf('Damping Ratio zeta = %.4f\n', zeta);
fprintf('Natural Frequency wn = %.4f rad/s\n', wn);




