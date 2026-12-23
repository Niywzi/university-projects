clear;
clc;
close all force;
rng(1);

% Simulation parameters
Ts = 0.1;
tEnd = 300;
t = 0:Ts:tEnd;
N = length(t);

% System parameters
K = 50;
tau = 100;

% PI controller parameters
Kp = 0.1;
Ki = 0.001;

% Noise and filter parameters
noiseStd = 0.2;
alpha = 0.2;
measurementNoise = noiseStd * randn(1, N);

% Input signals
Tset = 40 * ones(1, N);
Tambient = 25 * ones(1, N);

% Simulation variables
TNoFilter = zeros(1, N);
TFilter = zeros(1, N);

measurementNoFilter = zeros(1, N);
measurementRawFilter = zeros(1, N);
measurementFiltered = zeros(1, N);

eNoFilter = zeros(1, N);
eFilter = zeros(1, N);

uNoFilter = zeros(1, N);
uFilter = zeros(1, N);

TNoFilter(1) = 40;
TFilter(1) = 40;

integralNoFilter = 300;
integralFilter = 300;

% Main simulation loop
for k = 1:N-1

    measurementNoFilter(k) = TNoFilter(k) + measurementNoise(k);
    measurementRawFilter(k) = TFilter(k) + measurementNoise(k);

    if k == 1
        measurementFiltered(k) = measurementRawFilter(k);
    else
        measurementFiltered(k) = alpha * measurementRawFilter(k) + (1 - alpha) * measurementFiltered(k-1);
    end

    eNoFilter(k) = Tset(k) - measurementNoFilter(k);

    candidateIntegralNoFilter = integralNoFilter + Ts * eNoFilter(k);
    uCandidateNoFilter = Kp * eNoFilter(k) + Ki * candidateIntegralNoFilter;

    if uCandidateNoFilter > 1
        uNoFilter(k) = 1;

        if eNoFilter(k) < 0
            integralNoFilter = candidateIntegralNoFilter;
        end

    elseif uCandidateNoFilter < 0
        uNoFilter(k) = 0;

        if eNoFilter(k) > 0
            integralNoFilter = candidateIntegralNoFilter;
        end

    else
        integralNoFilter = candidateIntegralNoFilter;
        uNoFilter(k) = uCandidateNoFilter;
    end

    TNoFilter(k+1) = TNoFilter(k) + Ts * (-(TNoFilter(k) - Tambient(k))/tau + (K/tau) * uNoFilter(k));

    eFilter(k) = Tset(k) - measurementFiltered(k);

    candidateIntegralFilter = integralFilter + Ts * eFilter(k);
    uCandidateFilter = Kp * eFilter(k) + Ki * candidateIntegralFilter;

    if uCandidateFilter > 1
        uFilter(k) = 1;

        if eFilter(k) < 0
            integralFilter = candidateIntegralFilter;
        end

    elseif uCandidateFilter < 0
        uFilter(k) = 0;

        if eFilter(k) > 0
            integralFilter = candidateIntegralFilter;
        end

    else
        integralFilter = candidateIntegralFilter;
        uFilter(k) = uCandidateFilter;
    end

    TFilter(k+1) = TFilter(k) + Ts * (-(TFilter(k) - Tambient(k))/tau + (K/tau) * uFilter(k));

end

measurementNoFilter(N) = TNoFilter(N) + measurementNoise(N);
measurementRawFilter(N) = TFilter(N) + measurementNoise(N);
measurementFiltered(N) = alpha * measurementRawFilter(N) + (1 - alpha) * measurementFiltered(N-1);

eNoFilter(N) = Tset(N) - measurementNoFilter(N);
eFilter(N) = Tset(N) - measurementFiltered(N);

uNoFilter(N) = uNoFilter(N-1);
uFilter(N) = uFilter(N-1);

PWMNoFilter = 100 * uNoFilter;
PWMFilter = 100 * uFilter;

% Performance calculations
steadyStateIndices = find(t >= 200);

noiseRMSBefore = sqrt(mean((measurementRawFilter(steadyStateIndices) - TFilter(steadyStateIndices)).^2));
noiseRMSAfter = sqrt(mean((measurementFiltered(steadyStateIndices) - TFilter(steadyStateIndices)).^2));

pwmStdNoFilter = std(PWMNoFilter(steadyStateIndices));
pwmStdFilter = std(PWMFilter(steadyStateIndices));

% Display results
fprintf('\nNoise Filtering Results\n');
fprintf('Measurement Noise RMS Before Filtering: %.4f C\n', noiseRMSBefore);
fprintf('Measurement Noise RMS After Filtering: %.4f C\n', noiseRMSAfter);
fprintf('PWM Standard Deviation Without Filter: %.4f\n', pwmStdNoFilter);
fprintf('PWM Standard Deviation With Filter: %.4f\n', pwmStdFilter);
% Measured temperature plot
figure(1);
clf;
plot(t, measurementRawFilter, 'LineWidth', 0.8);
hold on;
plot(t, measurementFiltered, 'LineWidth', 1.5);
plot(t, Tset, '--', 'LineWidth', 1.2);
grid on;
xlim([200 220]);
xlabel('Time (s)');
ylabel('Measured Temperature (°C)');
title('Measured Temperature Before and After Filtering');
legend('Before Filtering', 'After Low-Pass Filter', 'Setpoint', 'Location', 'best');

% Control signal plot
figure(2);
clf;
plot(t, PWMNoFilter, 'LineWidth', 0.8);
hold on;
plot(t, PWMFilter, 'LineWidth', 1.5);
grid on;
xlim([200 220]);
ylim([22 38]);
xlabel('Time (s)');
ylabel('Heater PWM (%)');
title('Control Signal with Measurement Noise');
legend('Without Filter', 'With Low-Pass Filter', 'Location', 'best');

% Error plot
figure(3);
clf;
plot(t, eNoFilter, 'LineWidth', 0.8);
hold on;
plot(t, eFilter, 'LineWidth', 1.5);
grid on;
xlim([200 220]);
ylim([-0.8 0.8]);
xlabel('Time (s)');
ylabel('Error (°C)');
title('Temperature Error with Measurement Noise');
legend('Without Filter', 'With Low-Pass Filter', 'Location', 'best');