% Q4
clc;
close all;
% Load data
data = readtable('SensorDataQ2.csv');

X = data{:, 1};         % X in mm
V_inc = data{:, 2};     % increasing input voltage
V_dec = data{:, 3};     % decreasing input voltage

% Plot
figure;
plot(X, V_inc, 'r-o', 'LineWidth', 1, 'DisplayName', 'Increasing input');
hold on;
plot(X, V_dec, 'b-o', 'LineWidth', 1, 'DisplayName', 'Decreasing input');
xlabel('X(input) (mm)');
ylabel('V(output) (V)');
title('Sensor plot');
legend('Location', 'best');
grid on;

% Hysteresis calculation
e_h = V_dec - V_inc;
e_max = max(abs(e_h));
V_FS = max([V_inc; V_dec]) - min([V_inc; V_dec]);
Hysteresis_percent = (e_max / V_FS) * 100;

fprintf('Maximum Hysteresis Error = %.4f V (%.2f%% of Full Scale)\n', e_max, Hysteresis_percent);

% Plot hysteresis 
figure;
plot(X, e_h, 'k-*', 'LineWidth', 1.5);
xlabel('X (mm)');
ylabel('Hysteresis  (V)');
title('Hysteresis');
grid on;


% Drift 

% Temperature 
T1 = 25;
T2 = 45;

% Zero Drift
V0_T1 = 0;        
V0_T2 = 0.16;     
ZeroDrift = (V0_T2 - V0_T1) / (T2 - T1);

% Sensitivity Drift
S_T1 = 0.4;      
S_T2 = 0.36;      
SensitivityDrift = (S_T2 - S_T1) / (T2 - T1);

fprintf("Zero Drift per °C = %.4f V/°C\n", ZeroDrift);
fprintf("Sensitivity Drift per °C = %.4f V/mm/°C\n", SensitivityDrift);


