clc;
clear;
close all;

% System parameters
Ra = 2.74;
La = 7.24e-5;
Ke = 3.06e-3;
Kt = 3.06e-3;
J = 2.86e-8;
b = 1.02e-7;
m = 0.06;
mp = 0.0161;
g = 9.81;
kf = 1.97e-6;
Lbar = 0.25;

% Equilibrium point
theta_e = pi/2;
omega_e = sqrt(mp*g/kf);
current_e = b*omega_e/Kt;
voltage_e = Ra*current_e + Ke*omega_e;

% Linear plant
s = tf('s');
G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Analog controller
C = 10*(s + 1)/(s + 100);

% Linear closed-loop system
T = minreal(feedback(C*G,1));

% Simulation settings
reference_step = 0.01;
t = linspace(0,5,5001);

% Linear response
[y_linear,t] = step(reference_step*T,t);
y_linear = squeeze(y_linear);

% Initial nonlinear states
x0 = [theta_e; 0; current_e; omega_e; 0];

% Nonlinear model
nonlinear_model = @(time,x) [
    x(2);
    3/(m*Lbar^2)*(Lbar*kf*x(4)^2 - mp*g*Lbar*sin(x(1)));
    (-Ra*x(3) + voltage_e + 10*(reference_step- (x(1) - theta_e)) - 990*x(5) - Ke*x(4))/La;
    (Kt*x(3) - b*x(4))/J;
    -100*x(5) + reference_step - (x(1) - theta_e)
];

% Nonlinear response
options = odeset('RelTol',1e-8,'AbsTol',1e-10,'MaxStep',1e-3);

[t_nonlinear,x_nonlinear] = ode15s(nonlinear_model,t,x0,options);

y_nonlinear = x_nonlinear(:,1) - theta_e;

% Nonlinear response data
nonlinear_final = mean(y_nonlinear(end-100:end));

nonlinear_info = stepinfo(y_nonlinear,t_nonlinear,nonlinear_final,'SettlingTimeThreshold',0.02);

nonlinear_error = abs(reference_step - nonlinear_final);

% Plot nonlinear response
figure(1);

plot(t_nonlinear,y_nonlinear,'r','LineWidth',2);
hold on;
yline(reference_step,'--k','Reference','LineWidth',1.2);

grid on;
box on;
title('Step Response of the Nonlinear Controlled System');
xlabel('Time (s)');
ylabel('Output');
legend('Nonlinear System','Reference','Location','best');

% Show nonlinear results
fprintf('\nNonlinear system results:\n');
fprintf('Rise time = %.5f s\n',nonlinear_info.RiseTime);
fprintf('Settling time (2%%) = %.5f s\n',nonlinear_info.SettlingTime);
fprintf('Peak time = %.5f s\n',nonlinear_info.PeakTime);
fprintf('Peak value = %.6f\n',nonlinear_info.Peak);
fprintf('Maximum overshoot = %.4f %%\n',nonlinear_info.Overshoot);
fprintf('Final output value = %.6f\n',nonlinear_final);
fprintf('Steady-state error = %.8f\n',nonlinear_error);

% Comparison data
response_difference = y_nonlinear - y_linear;
maximum_difference = max(abs(response_difference));
rmse = sqrt(mean(response_difference.^2));

% Plot comparison
figure(2);

plot(t,y_linear,'b','LineWidth',2);
hold on;
plot(t_nonlinear,y_nonlinear,'r--','LineWidth',2);
yline(reference_step,'k:','Reference','LineWidth',1.2);

grid on;
box on;
title('Linear and Nonlinear Controlled Responses');
xlabel('Time (s)');
ylabel('Output');
legend('Linear System','Nonlinear System','Reference','Location','best');

% Show comparison results
fprintf('\nComparison results:\n');
fprintf('Maximum difference = %.8f\n',maximum_difference);
fprintf('RMSE = %.8f\n',rmse);