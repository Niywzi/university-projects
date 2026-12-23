clc;
clear;
close all;

T = 0.01;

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
I = m*Lbar^2/3;

% Equilibrium point
theta_e = pi/2;
omega_e = sqrt(mp*g/kf);
current_e = b*omega_e/Kt;
voltage_e = Ra*current_e + Ke*omega_e;

% Deadbeat controller
numC = [651.10805318 -603.01971437 120.34042622];
denC = [1 1.48226266 0.24829088];

C_deadbeat = tf(numC,denC,T);
C_deadbeat.Variable = 'z^-1';

% Simulation settings
simulation_time = 0.15;
time = (0:T:simulation_time)';
number_of_samples = length(time);

% Small step around the equilibrium point
step_amplitude = 0.001;
reference = step_amplitude*ones(number_of_samples,1);

% Nonlinear system initial conditions
state_nonlinear = zeros(4,number_of_samples);

state_nonlinear(:,1) = [theta_e;
                        0;
                        current_e;
                        omega_e];

output_nonlinear = zeros(number_of_samples,1);
voltage_nonlinear = zeros(number_of_samples,1);

error_history = zeros(number_of_samples+2,1);
control_history = zeros(number_of_samples+2,1);

ode_options = odeset('RelTol',1e-8,'AbsTol',1e-10);

% Nonlinear system simulation
for k = 1:number_of_samples-1

    history_index = k+2;

    output_nonlinear(k) = state_nonlinear(1,k)-theta_e;

    error_history(history_index) = reference(k)-output_nonlinear(k);

    control_history(history_index) = numC(1)*error_history(history_index)+numC(2)*error_history(history_index-1)+numC(3)*error_history(history_index-2)-denC(2)*control_history(history_index-1)-denC(3)*control_history(history_index-2);

    voltage_nonlinear(k) = voltage_e+control_history(history_index);

    time_interval = [time(k) time(k+1)];

    [~,state_interval] = ode15s(@(t,x) nonlinear_model(t,x,voltage_nonlinear(k),Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I),time_interval,state_nonlinear(:,k),ode_options);

    state_nonlinear(:,k+1) = state_interval(end,:)';

end

% Final nonlinear sample
k = number_of_samples;
history_index = k+2;

output_nonlinear(k) = state_nonlinear(1,k)-theta_e;

error_history(history_index) = reference(k)-output_nonlinear(k);

control_history(history_index) = numC(1)*error_history(history_index)+numC(2)*error_history(history_index-1)+numC(3)*error_history(history_index-2)-denC(2)*control_history(history_index-1)-denC(3)*control_history(history_index-2);

voltage_nonlinear(k) = voltage_e+control_history(history_index);

error_nonlinear = error_history(3:end);
control_deviation_nonlinear = control_history(3:end);

% Nonlinear response characteristics
steady_state_error_nonlinear = abs(reference(end)-output_nonlinear(end));
peak_output_nonlinear = max(output_nonlinear);
overshoot_nonlinear = max(0,(peak_output_nonlinear-step_amplitude)/step_amplitude*100);

fprintf('\nNonlinear system results\n');
fprintf('Equilibrium voltage = %.6f V\n',voltage_e);
fprintf('Steady-state error = %.8e rad\n',steady_state_error_nonlinear);
fprintf('Peak output = %.8f rad\n',peak_output_nonlinear);
fprintf('Overshoot = %.6f percent\n',overshoot_nonlinear);

% Nonlinear system response
figure;
stairs(time,output_nonlinear,'LineWidth',1.5);
hold on;
stairs(time,reference,'--','LineWidth',1.2);
xlabel('Time (s)');
ylabel('Output Angle (rad)');
title('Nonlinear Deadbeat Output Response');
legend('Nonlinear Output','Reference Input','Location','best');
grid on;

% Discrete linear plant
numG = [1.09082951e-3 3.32870988e-3 6.00385248e-4];
denG = [1 -2.29099184 1.58198367 -0.290991835];

Gd = tf(numG,denG,T);
Gd.Variable = 'z^-1';

% Linear closed-loop system
L = C_deadbeat*Gd;
CL = minreal(feedback(L,1),1e-4);
CL.Variable = 'z^-1';

% Linear sensitivity and control transfer functions
S = minreal(feedback(1,L),1e-4);
U = minreal(C_deadbeat*S,1e-4);

S.Variable = 'z^-1';
U.Variable = 'z^-1';

% Linear system simulation
output_linear = lsim(CL,reference,time);
error_linear = lsim(S,reference,time);
control_deviation_linear = lsim(U,reference,time);
voltage_linear = voltage_e+control_deviation_linear;

% Linear and nonlinear comparison
maximum_output_difference = max(abs(output_linear-output_nonlinear));
maximum_error_difference = max(abs(error_linear-error_nonlinear));
maximum_voltage_difference = max(abs(voltage_linear-voltage_nonlinear));

fprintf('\nLinear and nonlinear comparison\n');
fprintf('Maximum output difference = %.8e rad\n',maximum_output_difference);
fprintf('Maximum error difference = %.8e rad\n',maximum_error_difference);
fprintf('Maximum voltage difference = %.8f V\n',maximum_voltage_difference);

% Output comparison
figure;
stairs(time,reference,'--','LineWidth',1.2);
hold on;
stairs(time,output_linear,'LineWidth',1.5);
stairs(time,output_nonlinear,'LineWidth',1.5);
xlabel('Time (s)');
ylabel('Output Angle (rad)');
title('Linear and Nonlinear Output Responses');
legend('Reference Input','Linear Output','Nonlinear Output','Location','best');
grid on;

% Tracking error comparison
figure;
stairs(time,error_linear,'LineWidth',1.5);
hold on;
stairs(time,error_nonlinear,'LineWidth',1.5);
yline(0,'--');
xlabel('Time (s)');
ylabel('Tracking Error (rad)');
title('Linear and Nonlinear Tracking Errors');
legend('Linear Error','Nonlinear Error','Location','best');
grid on;

% Motor input voltage comparison
figure;
stairs(time,voltage_linear,'LineWidth',1.5);
hold on;
stairs(time,voltage_nonlinear,'LineWidth',1.5);
yline(voltage_e,'--');
xlabel('Time (s)');
ylabel('Motor Input Voltage (V)');
title('Linear and Nonlinear Motor Input Voltages');
legend('Linear Motor Voltage','Nonlinear Motor Voltage','Equilibrium Voltage','Location','best');
grid on;

function dx = nonlinear_model(~,x,u,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I)

dx = zeros(4,1);

dx(1) = x(2);

dx(2) = (Lbar*kf*x(4)^2-mp*g*Lbar*sin(x(1)))/I;

dx(3) = (-Ra*x(3)+u-Ke*x(4))/La;

dx(4) = (Kt*x(3)-b*x(4))/J;

end