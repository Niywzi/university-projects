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
TNoAW = zeros(1, N);
TAW = zeros(1, N);

eNoAW = zeros(1, N);
eAW = zeros(1, N);

uNoAW = zeros(1, N);
uAW = zeros(1, N);

TNoAW(1) = 25;
TAW(1) = 25;

integralNoAW = 0;
integralAW = 0;

% Main simulation loop
for k = 1:N-1

    eNoAW(k) = Tset(k) - TNoAW(k);

    integralNoAW = integralNoAW + Ts * eNoAW(k);

    uRawNoAW = Kp * eNoAW(k) + Ki * integralNoAW;

    uNoAW(k) = min(max(uRawNoAW, 0), 1);

    heatLossNoAW = -(TNoAW(k) - Tambient(k)) / tau;
    heaterEffectNoAW = (K / tau) * uNoAW(k);

    TNoAW(k+1) = TNoAW(k) + Ts * (heatLossNoAW + heaterEffectNoAW);

    eAW(k) = Tset(k) - TAW(k);

    candidateIntegral = integralAW + Ts * eAW(k);

    uCandidate = Kp * eAW(k) + Ki * candidateIntegral;

    if uCandidate > 1
        uAW(k) = 1;

        if eAW(k) < 0
            integralAW = candidateIntegral;
        end

    elseif uCandidate < 0
        uAW(k) = 0;

        if eAW(k) > 0
            integralAW = candidateIntegral;
        end

    else
        integralAW = candidateIntegral;
        uAW(k) = uCandidate;
    end

    heatLossAW = -(TAW(k) - Tambient(k)) / tau;
    heaterEffectAW = (K / tau) * uAW(k);

    TAW(k+1) = TAW(k) + Ts * (heatLossAW + heaterEffectAW);

end

eNoAW(N) = Tset(N) - TNoAW(N);
eAW(N) = Tset(N) - TAW(N);

uNoAW(N) = uNoAW(N-1);
uAW(N) = uAW(N-1);

PWMNoAW = 100 * uNoAW;
PWMAW = 100 * uAW;

% Performance calculations
finalSetpoint = 60;
setpointChange = 20;
settlingBand = 0.02 * setpointChange;

postChangeIndices = find(t >= changeTime);

maximumNoAW = max(TNoAW(postChangeIndices));
maximumAW = max(TAW(postChangeIndices));

overshootNoAW = max(maximumNoAW - finalSetpoint, 0);
overshootAW = max(maximumAW - finalSetpoint, 0);

overshootPercentageNoAW = 100 * overshootNoAW / setpointChange;
overshootPercentageAW = 100 * overshootAW / setpointChange;

errorNoAWPost = abs(TNoAW(postChangeIndices) - finalSetpoint);
errorAWPost = abs(TAW(postChangeIndices) - finalSetpoint);

lastOutsideNoAW = find(errorNoAWPost > settlingBand, 1, 'last');
lastOutsideAW = find(errorAWPost > settlingBand, 1, 'last');

if isempty(lastOutsideNoAW)
    settlingTimeNoAW = 0;
elseif lastOutsideNoAW < length(postChangeIndices)
    settlingTimeNoAW = t(postChangeIndices(lastOutsideNoAW + 1)) - changeTime;
else
    settlingTimeNoAW = NaN;
end

if isempty(lastOutsideAW)
    settlingTimeAW = 0;
elseif lastOutsideAW < length(postChangeIndices)
    settlingTimeAW = t(postChangeIndices(lastOutsideAW + 1)) - changeTime;
else
    settlingTimeAW = NaN;
end

steadyStateIndices = find(t >= tEnd - 10);

steadyStateErrorNoAW = mean(abs(eNoAW(steadyStateIndices)));
steadyStateErrorAW = mean(abs(eAW(steadyStateIndices)));

% Display results
fprintf('\nPI Without Anti-Windup\n');
fprintf('Maximum Temperature: %.3f C\n', maximumNoAW);
fprintf('Overshoot: %.3f C\n', overshootNoAW);
fprintf('Overshoot Percentage: %.2f\n', overshootPercentageNoAW);

if isnan(settlingTimeNoAW)
    fprintf('Settling Time: Not reached\n');
else
    fprintf('Settling Time: %.2f s\n', settlingTimeNoAW);
end

fprintf('Steady-State Error Estimate: %.4f C\n', steadyStateErrorNoAW);

fprintf('\nPI With Anti-Windup\n');
fprintf('Maximum Temperature: %.3f C\n', maximumAW);
fprintf('Overshoot: %.3f C\n', overshootAW);
fprintf('Overshoot Percentage: %.2f\n', overshootPercentageAW);

if isnan(settlingTimeAW)
    fprintf('Settling Time: Not reached\n');
else
    fprintf('Settling Time: %.2f s\n', settlingTimeAW);
end

fprintf('Steady-State Error Estimate: %.4f C\n', steadyStateErrorAW);

% Temperature plot
figure(1);
clf;
plot(t, TNoAW, 'LineWidth', 1.5);
hold on;
plot(t, TAW, 'LineWidth', 1.5);
plot(t, Tset, '--', 'LineWidth', 1.2);
xline(changeTime, ':', 'Setpoint Change');
grid on;
xlabel('Time (s)');
ylabel('Temperature (°C)');
title('Temperature Response');
legend('Without Anti-Windup', 'With Anti-Windup', 'Setpoint', 'Location', 'best');

% Control signal plot
figure(2);
clf;
plot(t, PWMNoAW, 'LineWidth', 1.5);
hold on;
plot(t, PWMAW, 'LineWidth', 1.5);
xline(changeTime, ':', 'Setpoint Change');
grid on;
ylim([0 100]);
xlabel('Time (s)');
ylabel('Heater PWM (%)');
title('Control Signal');
legend('Without Anti-Windup', 'With Anti-Windup', 'Location', 'best');

% Error plot
figure(3);
clf;
plot(t, eNoAW, 'LineWidth', 1.5);
hold on;
plot(t, eAW, 'LineWidth', 1.5);
xline(changeTime, ':', 'Setpoint Change');
grid on;
xlabel('Time (s)');
ylabel('Error (°C)');
title('Temperature Error');
legend('Without Anti-Windup', 'With Anti-Windup', 'Location', 'best');