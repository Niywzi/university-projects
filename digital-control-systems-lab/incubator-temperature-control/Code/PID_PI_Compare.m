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

% Controller parameters
KpPI = 0.1;
KiPI = 0.001;

KpPID = 0.1;
KiPID = 0.001;
KdPID = 1;

% Input signals
Tset = 40 * ones(1, N);
Tset(t >= changeTime) = 60;
Tambient = 25 * ones(1, N);

% Simulation variables
TPI = zeros(1, N);
TPID = zeros(1, N);

ePI = zeros(1, N);
ePID = zeros(1, N);

uPI = zeros(1, N);
uPID = zeros(1, N);

TPI(1) = 25;
TPID(1) = 25;

integralPI = 0;
integralPID = 0;
previousErrorPID = Tset(1) - TPID(1);

% Main simulation loop
for k = 1:N-1

    ePI(k) = Tset(k) - TPI(k);

    candidateIntegralPI = integralPI + Ts * ePI(k);
    uCandidatePI = KpPI * ePI(k) + KiPI * candidateIntegralPI;

    if uCandidatePI > 1
        uPI(k) = 1;

        if ePI(k) < 0
            integralPI = candidateIntegralPI;
        end

    elseif uCandidatePI < 0
        uPI(k) = 0;

        if ePI(k) > 0
            integralPI = candidateIntegralPI;
        end

    else
        integralPI = candidateIntegralPI;
        uPI(k) = uCandidatePI;
    end

    TPI(k+1) = TPI(k) + Ts * (-(TPI(k) - Tambient(k))/tau + (K/tau) * uPI(k));

    ePID(k) = Tset(k) - TPID(k);

    derivativeError = (ePID(k) - previousErrorPID) / Ts;
    candidateIntegralPID = integralPID + Ts * ePID(k);
    uCandidatePID = KpPID * ePID(k) + KiPID * candidateIntegralPID + KdPID * derivativeError;

    if uCandidatePID > 1
        uPID(k) = 1;

        if ePID(k) < 0
            integralPID = candidateIntegralPID;
        end

    elseif uCandidatePID < 0
        uPID(k) = 0;

        if ePID(k) > 0
            integralPID = candidateIntegralPID;
        end

    else
        integralPID = candidateIntegralPID;
        uPID(k) = uCandidatePID;
    end

    TPID(k+1) = TPID(k) + Ts * (-(TPID(k) - Tambient(k))/tau + (K/tau) * uPID(k));

    previousErrorPID = ePID(k);

end

ePI(N) = Tset(N) - TPI(N);
ePID(N) = Tset(N) - TPID(N);

uPI(N) = uPI(N-1);
uPID(N) = uPID(N-1);

PWMPI = 100 * uPI;
PWMPID = 100 * uPID;

% Performance calculations
finalSetpoint = 60;
setpointChange = 20;
settlingBand = 0.02 * setpointChange;

level10 = 40 + 0.1 * setpointChange;
level90 = 40 + 0.9 * setpointChange;

postChangeIndices = find(t >= changeTime);

index10PI = find(TPI(postChangeIndices) >= level10, 1, 'first');
index90PI = find(TPI(postChangeIndices) >= level90, 1, 'first');

index10PID = find(TPID(postChangeIndices) >= level10, 1, 'first');
index90PID = find(TPID(postChangeIndices) >= level90, 1, 'first');

riseTimePI = t(postChangeIndices(index90PI)) - t(postChangeIndices(index10PI));
riseTimePID = t(postChangeIndices(index90PID)) - t(postChangeIndices(index10PID));

maximumPI = max(TPI(postChangeIndices));
maximumPID = max(TPID(postChangeIndices));

overshootPI = max(maximumPI - finalSetpoint, 0);
overshootPID = max(maximumPID - finalSetpoint, 0);

overshootPercentagePI = 100 * overshootPI / setpointChange;
overshootPercentagePID = 100 * overshootPID / setpointChange;

postChangeErrorPI = abs(TPI(postChangeIndices) - finalSetpoint);
postChangeErrorPID = abs(TPID(postChangeIndices) - finalSetpoint);

lastOutsidePI = find(postChangeErrorPI > settlingBand, 1, 'last');
lastOutsidePID = find(postChangeErrorPID > settlingBand, 1, 'last');

if isempty(lastOutsidePI)
    settlingTimePI = 0;
elseif lastOutsidePI < length(postChangeIndices)
    settlingTimePI = t(postChangeIndices(lastOutsidePI + 1)) - changeTime;
else
    settlingTimePI = NaN;
end

if isempty(lastOutsidePID)
    settlingTimePID = 0;
elseif lastOutsidePID < length(postChangeIndices)
    settlingTimePID = t(postChangeIndices(lastOutsidePID + 1)) - changeTime;
else
    settlingTimePID = NaN;
end

steadyStateIndices = find(t >= tEnd - 10);

steadyStateErrorPI = mean(abs(ePI(steadyStateIndices)));
steadyStateErrorPID = mean(abs(ePID(steadyStateIndices)));

% Display results
fprintf('\nPI Controller Results\n');
fprintf('Rise Time: %.2f s\n', riseTimePI);
fprintf('Settling Time: %.2f s\n', settlingTimePI);
fprintf('Maximum Temperature: %.3f C\n', maximumPI);
fprintf('Overshoot: %.3f C\n', overshootPI);
fprintf('Overshoot Percentage: %.2f\n', overshootPercentagePI);
fprintf('Steady-State Error Estimate: %.4f C\n', steadyStateErrorPI);

fprintf('\nPID Controller Results\n');
fprintf('Rise Time: %.2f s\n', riseTimePID);
fprintf('Settling Time: %.2f s\n', settlingTimePID);
fprintf('Maximum Temperature: %.3f C\n', maximumPID);
fprintf('Overshoot: %.3f C\n', overshootPID);
fprintf('Overshoot Percentage: %.2f\n', overshootPercentagePID);
fprintf('Steady-State Error Estimate: %.4f C\n', steadyStateErrorPID);

% Temperature plot
figure(1);
clf;
plot(t, TPI, 'LineWidth', 1.5);
hold on;
plot(t, TPID, '--', 'LineWidth', 1.5);
plot(t, Tset, ':', 'LineWidth', 1.2);
xline(changeTime, ':', 'Setpoint Change');
grid on;
xlabel('Time (s)');
ylabel('Temperature (°C)');
title('PI and PID Temperature Response');
legend('PI', 'PID', 'Setpoint', 'Location', 'best');

% Control signal plot
figure(2);
clf;
plot(t, PWMPI, 'LineWidth', 1.5);
hold on;
plot(t, PWMPID, '--', 'LineWidth', 1.5);
xline(changeTime, ':', 'Setpoint Change');
grid on;
ylim([0 100]);
xlabel('Time (s)');
ylabel('Heater PWM (%)');
title('PI and PID Control Signal');
legend('PI', 'PID', 'Location', 'best');

% Error plot
figure(3);
clf;
plot(t, ePI, 'LineWidth', 1.5);
hold on;
plot(t, ePID, '--', 'LineWidth', 1.5);
xline(changeTime, ':', 'Setpoint Change');
grid on;
xlabel('Time (s)');
ylabel('Error (°C)');
title('PI and PID Temperature Error');
legend('PI', 'PID', 'Location', 'best');