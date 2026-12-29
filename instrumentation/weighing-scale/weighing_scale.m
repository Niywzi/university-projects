clc;
clear;
close all;

% mass values
m = [0 0.5 1 1.5 2]';

% bridge resistor values
R1 = 10000;
R3 = 10000;
R4 = 10000;
R2 = [10000 10020 10040 10060 10080]';

% circuit parameters
Vs = 5;
RG = 99;
G = 1 + 49400/RG;

% bridge output voltage
VA = Vs .* R4 ./ (R2 + R4);
VB = Vs .* R3 ./ (R1 + R3);
Vdiff = VB - VA;

% amplifier output voltage
Vout = G .* Vdiff;

% linear fitting
p = polyfit(m, Vout, 1);
Vfit = polyval(p, m);

% R square calculation
SSres = sum((Vout - Vfit).^2);
SStot = sum((Vout - mean(Vout)).^2);
R2_value = 1 - SSres/SStot;


fprintf('Characteristic equation:\n');
fprintf('Vout = %.4f m + %.4f\n', p(1), p(2));
fprintf('R-square = %.6f\n', R2_value);

% plot characteristic curve
figure;
plot(m, Vout, 'o', 'MarkerSize', 8, 'LineWidth', 1.5);
hold on;
plot(m, Vfit, '-', 'LineWidth', 1.5);
grid on;

xlabel('Mass (kg)');
ylabel('Output Voltage (V)');
legend('Data points', 'Linear fit', 'Location', 'northwest');