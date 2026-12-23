clc;
clear;
close all;

% Sampling time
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
voltage_e = Ra*current_e+Ke*omega_e;
equilibrium_state = [theta_e; 0; current_e; omega_e];

% Continuous linearized model
a21 = -mp*g*Lbar*cos(theta_e)/I;
a24 = 2*Lbar*kf*omega_e/I;

if abs(a21) < 1e-12
    a21 = 0;
end

A = [0 1 0 0;
     a21 0 0 a24;
     0 0 -Ra/La -Ke/La;
     0 0 Kt/J -b/J];

B = [0;
     0;
     1/La;
     0];

C = [1 0 0 0];
D = 0;

% ZOH discretization
continuous_system = ss(A,B,C,D);
discrete_system = c2d(continuous_system,T,'zoh');
[G,H,~,~] = ssdata(discrete_system);

number_of_states = size(G,1);
M = [H G*H G^2*H G^3*H];

desired_poles = zeros(1,number_of_states);
desired_polynomial = poly(desired_poles);
phi_G = polyvalm(desired_polynomial,G);

last_row = zeros(1,number_of_states);
last_row(end) = 1;

K = (last_row/M)*phi_G;
deadbeat_time = number_of_states*T;

% Simulation settings
simulation_time = 0.15;
time = 0:T:simulation_time;
number_of_samples = length(time);
initial_deviation = [0.001; 0; 0; 0];
initial_deviation

% Linear model states
state_linear_deviation = zeros(4,number_of_samples);
state_linear_deviation(:,1) = initial_deviation;

% Nonlinear model states
state_nonlinear = zeros(4,number_of_samples);
state_nonlinear(:,1) = equilibrium_state+initial_deviation;

% Continuous nonlinear trajectory
time_nonlinear_plot = time(1);
state_nonlinear_plot = state_nonlinear(:,1);

% Nonlinear solver settings
ode_options = odeset('RelTol',1e-8,'AbsTol',1e-10);

% Linear and nonlinear simulations
for k = 1:number_of_samples-1

    % Linear deadbeat control
    control_linear_deviation = -K*state_linear_deviation(:,k);
    state_linear_deviation(:,k+1) = G*state_linear_deviation(:,k)+H*control_linear_deviation;

    % Nonlinear deadbeat control
    nonlinear_state_deviation = state_nonlinear(:,k)-equilibrium_state;
    control_nonlinear_actual = voltage_e-K*nonlinear_state_deviation;

    % Zero-order-held nonlinear simulation
    time_interval = [time(k) time(k+1)];

    [time_interval_solution,state_interval_solution] = ode15s(@(t,x) nonlinear_model(t,x,control_nonlinear_actual,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I),time_interval,state_nonlinear(:,k),ode_options);

    state_nonlinear(:,k+1) = state_interval_solution(end,:)';

    time_nonlinear_plot = [time_nonlinear_plot; time_interval_solution(2:end)];
    state_nonlinear_plot = [state_nonlinear_plot state_interval_solution(2:end,:)'];

end

% Nonlinear state deviations
state_nonlinear_deviation_plot = state_nonlinear_plot-repmat(equilibrium_state,1,size(state_nonlinear_plot,2));

% Plot all four state deviations in one figure
figure;

subplot(2,2,1)
linear_plot = stairs(time,state_linear_deviation(1,:),'LineWidth',1.6);
hold on
nonlinear_plot = plot(time_nonlinear_plot,state_nonlinear_deviation_plot(1,:),'--','LineWidth',1.6);
xline(deadbeat_time,'k:','4T','LineWidth',1.1)
yline(0,'k:','LineWidth',0.8)
grid on
xlabel('Time (s)')
ylabel('x_1bar')
title('Angle')
legend([linear_plot nonlinear_plot],{'Linear','Nonlinear'},'Location','best')

subplot(2,2,2)
stairs(time,state_linear_deviation(2,:),'LineWidth',1.6)
hold on
plot(time_nonlinear_plot,state_nonlinear_deviation_plot(2,:),'--','LineWidth',1.6)
xline(deadbeat_time,'k:','4T','LineWidth',1.1)
yline(0,'k:','LineWidth',0.8)
grid on
xlabel('Time (s)')
ylabel('x_2bar')
title('Angular Velocity')

subplot(2,2,3)
stairs(time,state_linear_deviation(3,:),'LineWidth',1.6)
hold on
plot(time_nonlinear_plot,state_nonlinear_deviation_plot(3,:),'--','LineWidth',1.6)
xline(deadbeat_time,'k:','4T','LineWidth',1.1)
yline(0,'k:','LineWidth',0.8)
grid on
xlabel('Time (s)')
ylabel('x_3bar')
title('Armature Current')

subplot(2,2,4)
stairs(time,state_linear_deviation(4,:),'LineWidth',1.6)
hold on
plot(time_nonlinear_plot,state_nonlinear_deviation_plot(4,:),'--','LineWidth',1.6)
xline(deadbeat_time,'k:','4T','LineWidth',1.1)
yline(0,'k:','LineWidth',0.8)
grid on
xlabel('Time (s)')
ylabel('x_4bar')
title('Motor Speed')

sgtitle('Deadbeat State Feedback: Linear and Nonlinear Models')


% Comparison at sampling instants
state_nonlinear_deviation_samples = state_nonlinear-repmat(equilibrium_state,1,number_of_samples);

state_difference = state_nonlinear_deviation_samples-state_linear_deviation;

maximum_absolute_difference = max(abs(state_difference),[],2);
rms_difference = sqrt(mean(state_difference.^2,2));

deadbeat_index = round(deadbeat_time/T)+1;

state_name = {'x1_bar'; 'x2_bar'; 'x3_bar'; 'x4_bar'};

comparison_results = table(state_name,state_linear_deviation(:,deadbeat_index),state_nonlinear_deviation_samples(:,deadbeat_index),maximum_absolute_difference,rms_difference,'VariableNames',{'State','Linear_at_4T','Nonlinear_at_4T','Maximum_Absolute_Difference','RMS_Difference'});

disp('Linear and nonlinear model comparison:')
disp(comparison_results)

% Nonlinear system model
function state_derivative = nonlinear_model(~,state,voltage,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I)

state_derivative = zeros(4,1);
state_derivative(1) = state(2);
state_derivative(2) = (Lbar*kf*state(4)^2-mp*g*Lbar*sin(state(1)))/I;
state_derivative(3) = (-Ra*state(3)+voltage-Ke*state(4))/La;
state_derivative(4) = (Kt*state(3)-b*state(4))/J;

end