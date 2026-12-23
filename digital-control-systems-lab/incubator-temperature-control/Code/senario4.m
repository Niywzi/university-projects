clear;
clc;
close all force;

% Simulation parameters
Ts = 0.1;
tEnd = 500;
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
Tset(t >= changeTime) = 60;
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
initialSetpoint = 40;
finalSetpoint = 60;
setpointChange = finalSetpoint - initialSetpoint;

level10 = initialSetpoint + 0.1 * setpointChange;
level90 = initialSetpoint + 0.9 * setpointChange;

postChangeIndices = find(t >= changeTime);

index10Local = find(T(postChangeIndices) >= level10, 1, 'first');
index90Local = find(T(postChangeIndices) >= level90, 1, 'first');

if isempty(index10Local) || isempty(index90Local)
    riseTime = NaN;
else
    index10 = postChangeIndices(index10Local);
    index90 = postChangeIndices(index90Local);
    riseTime = t(index90) - t(index10);
end

settlingBand = 0.02 * abs(setpointChange);
postChangeError = abs(T(postChangeIndices) - finalSetpoint);
lastOutsideBand = find(postChangeError > settlingBand, 1, 'last');

if isempty(lastOutsideBand)
    settlingTime = 0;
elseif lastOutsideBand < length(postChangeIndices)
    settlingTime = t(postChangeIndices(lastOutsideBand + 1)) - changeTime;
else
    settlingTime = NaN;
end

maximumTemperature = max(T(postChangeIndices));
overshoot = max(maximumTemperature - finalSetpoint, 0);
overshootPercentage = 100 * overshoot / abs(setpointChange);

steadyStateIndices = find(t >= tEnd - 10);
steadyStateError = mean(abs(e(steadyStateIndices)));

initialErrorIndices = find(t >= changeTime & t < changeTime + 10);
initialErrorMean = mean(abs(e(initialErrorIndices)));

isStable = all(isfinite(T)) && steadyStateError < initialErrorMean;

% Display results
fprintf('\nScenario 4 Performance Results\n');

if isnan(riseTime)
    fprintf('Rise Time: Not reached\n');
else
    fprintf('Rise Time: %.2f s\n', riseTime);
end

if isnan(settlingTime)
    fprintf('Settling Time: Not reached within simulation time\n');
else
    fprintf('Settling Time: %.2f s\n', settlingTime);
end

fprintf('Maximum Temperature: %.3f C\n', maximumTemperature);
fprintf('Overshoot: %.3f C\n', overshoot);
fprintf('Overshoot Percentage: %.2f\n', overshootPercentage);
fprintf('Steady-State Error Estimate: %.4f C\n', steadyStateError);

if isStable
    fprintf('System Stability: Stable\n');
else
    fprintf('System Stability: Response requires further evaluation\n');
end

% Temperature plot
figure(1);
clf;
plot(t, T, 'LineWidth', 1.5);
hold on;
plot(t, Tset, '--', 'LineWidth', 1.2);
xline(changeTime, ':', 'Setpoint Change');
grid on;
xlabel('Time (s)');
ylabel('Temperature (°C)');
title('Incubator Temperature');
legend('Temperature', 'Setpoint', 'Location', 'best');

% Control signal plot
figure(2);
clf;
plot(t, PWM, 'LineWidth', 1.5);
xline(changeTime, ':', 'Setpoint Change');
grid on;
ylim([0 100]);
xlabel('Time (s)');
ylabel('Heater PWM (%)');
title('Control Signal');

% Error plot
figure(3);
clf;
plot(t, e, 'LineWidth', 1.5);
xline(changeTime, ':', 'Setpoint Change');
grid on;
xlabel('Time (s)');
ylabel('Error (°C)');
title('Temperature Error');