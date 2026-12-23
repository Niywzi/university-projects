clear;
clc;
close all;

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

% Input signals
Tset = 40 * ones(1, N);
Tambient = 25 * ones(1, N);

% Simulation variables
T = zeros(1, N);
e = zeros(1, N);
u = zeros(1, N);

T(1) = 25;
integralError = 0;

% Main simulation loop
for k = 1:N-1

    e(k) = Tset(k) - T(k);

    integralError = integralError + Ts * e(k);

    uRaw = Kp * e(k) + Ki * integralError;

    u(k) = min(max(uRaw, 0), 1);

    T(k+1) = T(k) + Ts * (-(T(k) - Tambient(k))/tau + (K/tau) * u(k));

end

e(N) = Tset(N) - T(N);
u(N) = u(N-1);

PWM = 100 * u;

% Performance calculations
initialTemperature = T(1);
finalSetpoint = Tset(1);
temperatureChange = finalSetpoint - initialTemperature;

level10 = initialTemperature + 0.1 * temperatureChange;
level90 = initialTemperature + 0.9 * temperatureChange;

index10 = find(T >= level10, 1, 'first');
index90 = find(T >= level90, 1, 'first');

riseTime = t(index90) - t(index10);

settlingBand = 0.02 * abs(temperatureChange);
outsideBand = find(abs(T - Tset) > settlingBand);

if isempty(outsideBand)
    settlingTime = 0;
elseif outsideBand(end) < N
    settlingTime = t(outsideBand(end) + 1);
else
    settlingTime = NaN;
end

maximumTemperature = max(T);
overshoot = max(maximumTemperature - finalSetpoint, 0);
overshootPercentage = 100 * overshoot / abs(temperatureChange);

steadyStateMask = t >= tEnd - 10;
steadyStateError = abs(mean(e(steadyStateMask)));

isStable = all(isfinite(T)) && ~isnan(settlingTime) && steadyStateError <= settlingBand;

% Display results
fprintf('\nPerformance Results\n');
fprintf('Rise Time: %.2f s\n', riseTime);

if isnan(settlingTime)
    fprintf('Settling Time: Not reached\n');
else
    fprintf('Settling Time: %.2f s\n', settlingTime);
end

fprintf('Overshoot: %.3f C\n', overshoot);
fprintf('Overshoot Percentage: %.2f %%\n', overshootPercentage);
fprintf('Steady-State Error: %.4f C\n', steadyStateError);

if isStable
    fprintf('System Stability: Stable\n');
else
    fprintf('System Stability: Unstable or not settled\n');
end

% Temperature plot
figure;
plot(t, T, 'LineWidth', 1.5);
hold on;
plot(t, Tset, '--', 'LineWidth', 1.2);
grid on;
xlabel('Time (s)');
ylabel('Temperature (°C)');
title('Incubator Temperature');
legend('Temperature', 'Setpoint', 'Location', 'best');

% Control signal plot
figure;
plot(t, PWM, 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Heater PWM (%)');
title('Control Signal');

% Error plot
figure;
plot(t, e, 'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('Error (°C)');
title('Temperature Error');