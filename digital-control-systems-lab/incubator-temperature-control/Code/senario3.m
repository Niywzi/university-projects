clear;
clc;
close all force;

% Simulation parameters
Ts = 0.1;
tEnd = 350;
t = 0:Ts:tEnd;
N = length(t);
changeTime = 120;

% System parameters
K = 50;
tau = 100;

% PI controller parameters
Kp = 0.1;
Ki = 0.001;

% Input signals
Tset = 40 * ones(1, N);
Tambient = 25 * ones(1, N);
Tambient(t >= changeTime) = 15;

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
setpoint = Tset(1);
temperatureChange = setpoint - initialTemperature;

level10 = initialTemperature + 0.1 * temperatureChange;
level90 = initialTemperature + 0.9 * temperatureChange;

preChangeIndices = find(t < changeTime);

index10Local = find(T(preChangeIndices) >= level10, 1, 'first');
index90Local = find(T(preChangeIndices) >= level90, 1, 'first');

index10 = preChangeIndices(index10Local);
index90 = preChangeIndices(index90Local);

riseTime = t(index90) - t(index10);

settlingBand = 0.02 * abs(temperatureChange);

postChangeIndices = find(t >= changeTime);
postChangeError = abs(T(postChangeIndices) - setpoint);
lastOutsideBand = find(postChangeError > settlingBand, 1, 'last');

if isempty(lastOutsideBand)
    settlingTime = 0;
elseif lastOutsideBand < length(postChangeIndices)
    settlingTime = t(postChangeIndices(lastOutsideBand + 1)) - changeTime;
else
    settlingTime = NaN;
end

maximumTemperature = max(T(postChangeIndices));
overshoot = max(maximumTemperature - setpoint, 0);

steadyStateIndices = find(t >= tEnd - 10);
steadyStateError = mean(abs(e(steadyStateIndices)));

isStable = all(isfinite(T)) && ~isnan(settlingTime) && steadyStateError <= settlingBand;

% Display results
fprintf('\nScenario 3 Performance Results\n');
fprintf('Rise Time: %.2f s\n', riseTime);

if isnan(settlingTime)
    fprintf('Settling Time: Not reached\n');
else
    fprintf('Settling Time: %.2f s\n', settlingTime);
end

fprintf('Overshoot: %.3f C\n', overshoot);
fprintf('Steady-State Error: %.4f C\n', steadyStateError);

if isStable
    fprintf('System Stability: Stable\n');
else
    fprintf('System Stability: Unstable or not settled\n');
end

% Temperature plot
figure(1);
clf;
plot(t, T, 'LineWidth', 1.5);
hold on;
plot(t, Tset, '--', 'LineWidth', 1.2);
xline(changeTime, ':', 'Ambient Temperature Change');
grid on;
xlabel('Time (s)');
ylabel('Temperature (°C)');
title('Incubator Temperature');
legend('Temperature', 'Setpoint', 'Location', 'best');

% Control signal plot
figure(2);
clf;
plot(t, PWM, 'LineWidth', 1.5);
xline(changeTime, ':', 'Ambient Temperature Change');
grid on;
ylim([0 100]);
xlabel('Time (s)');
ylabel('Heater PWM (%)');
title('Control Signal');

% Error plot
figure(3);
clf;
plot(t, e, 'LineWidth', 1.5);
xline(changeTime, ':', 'Ambient Temperature Change');
grid on;
xlabel('Time (s)');
ylabel('Error (°C)');
title('Temperature Error');