clc;
clear;
close all;
format long g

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
ell = 0.25;
I = m*ell^2/3;

% Equilibrium point
theta_e = pi/2;
angular_velocity_e = 0;
motor_speed_e = sqrt(mp*g/kf);
current_e = b*motor_speed_e/Kt;
input_e = Ra*current_e+Ke*motor_speed_e;
x_e = [theta_e; angular_velocity_e; current_e; motor_speed_e];

% Continuous linear model
A = [0 1 0 0;
     0 0 0 0.223121050553282;
     0 0 -37845.3038674033 -42.2651933701658;
     0 0 106993.006993007 -3.56643356643357];

B = [0;
     0;
     13812.1546961326;
     0];

C = [1 0 0 0];
D = 0;

% ZOH discretization
continuous_system = ss(A,B,C,D);
discrete_system = c2d(continuous_system,T,'zoh');
[G,H,C,D] = ssdata(discrete_system);

% Part 10 state-feedback gain
number_of_states = size(G,1);
M = [H G*H G^2*H G^3*H];

controller_poles = zeros(1,number_of_states);
controller_polynomial = poly(controller_poles);
phi_G = polyvalm(controller_polynomial,G);

last_row = [0 0 0 1];
K = (last_row/M)*phi_G;

% Part 11 observer gain
observer_poles = [0 0.2 0.4 0.6];
L = place(G',C',observer_poles)';

% Nonlinear continuous-time dynamics
nonlinear_dynamics = @(x,input) [x(2); (kf*ell*x(4)^2-mp*g*ell*sin(x(1)))/I; (-Ra*x(3)-Ke*x(4)+input)/La; (Kt*x(3)-b*x(4))/J];

% Simulation settings
simulation_time = 0.2;
time = 0:T:simulation_time;
number_of_samples = length(time);

xbar_0 = [0.005; 0; 0; 0];
xtilde_0 = zeros(number_of_states,1);

% Continuous nonlinear plotting time
continuous_points_per_interval = 40;
number_of_continuous_points = (number_of_samples-1)*continuous_points_per_interval+1;
time_continuous = linspace(0,simulation_time,number_of_continuous_points);

ode_options = odeset('RelTol',1e-8,'AbsTol',1e-10);

% Nonlinear states at sampling instants
x_nl_p10 = zeros(number_of_states,number_of_samples);
x_nl_p11 = zeros(number_of_states,number_of_samples);

xbar_nl_p10 = zeros(number_of_states,number_of_samples);
xbar_nl_p11 = zeros(number_of_states,number_of_samples);

xtilde_nl_p11 = zeros(number_of_states,number_of_samples);

x_nl_p10(:,1) = x_e+xbar_0;
x_nl_p11(:,1) = x_e+xbar_0;
xtilde_nl_p11(:,1) = xtilde_0;

% Continuous nonlinear state histories
x_nl_p10_continuous = zeros(number_of_states,number_of_continuous_points);
x_nl_p11_continuous = zeros(number_of_states,number_of_continuous_points);

x_nl_p10_continuous(:,1) = x_nl_p10(:,1);
x_nl_p11_continuous(:,1) = x_nl_p11(:,1);

% Digital control inputs
ubar_nl_p10 = zeros(1,number_of_samples);
ubar_nl_p11 = zeros(1,number_of_samples);

% Nonlinear simulations
for k = 1:number_of_samples-1

    continuous_indices = ((k-1)*continuous_points_per_interval+1):(k*continuous_points_per_interval+1);
    interval_time = time_continuous(continuous_indices);

    % Part 10 full-state feedback
    xbar_nl_p10(:,k) = x_nl_p10(:,k)-x_e;
    ubar_nl_p10(k) = -K*xbar_nl_p10(:,k);
    input_nl_p10 = input_e+ubar_nl_p10(k);

    [~,solution_p10] = ode15s(@(tau,x) nonlinear_dynamics(x,input_nl_p10),interval_time,x_nl_p10(:,k),ode_options);

    x_nl_p10_continuous(:,continuous_indices) = solution_p10';
    x_nl_p10(:,k+1) = solution_p10(end,:)';

    % Part 11 observer-based feedback
    xbar_nl_p11(:,k) = x_nl_p11(:,k)-x_e;

    ybar_nl_p11 = C*xbar_nl_p11(:,k);
    ytilde_nl_p11 = C*xtilde_nl_p11(:,k);

    ubar_nl_p11(k) = -K*xtilde_nl_p11(:,k);
    input_nl_p11 = input_e+ubar_nl_p11(k);

    [~,solution_p11] = ode15s(@(tau,x) nonlinear_dynamics(x,input_nl_p11),interval_time,x_nl_p11(:,k),ode_options);

    x_nl_p11_continuous(:,continuous_indices) = solution_p11';
    x_nl_p11(:,k+1) = solution_p11(end,:)';

    xtilde_nl_p11(:,k+1) = G*xtilde_nl_p11(:,k)+H*ubar_nl_p11(k)+L*(ybar_nl_p11-ytilde_nl_p11);
end

xbar_nl_p10(:,end) = x_nl_p10(:,end)-x_e;
xbar_nl_p11(:,end) = x_nl_p11(:,end)-x_e;

ubar_nl_p10(end) = -K*xbar_nl_p10(:,end);
ubar_nl_p11(end) = -K*xtilde_nl_p11(:,end);

% Continuous nonlinear state deviations
xbar_nl_p10_continuous = x_nl_p10_continuous-repmat(x_e,1,number_of_continuous_points);
xbar_nl_p11_continuous = x_nl_p11_continuous-repmat(x_e,1,number_of_continuous_points);

% Nonlinear estimation error at sampling instants
e_nl_p11 = xbar_nl_p11-xtilde_nl_p11;

% Linear discrete-time histories
xbar_lin_p10 = zeros(number_of_states,number_of_samples);
xbar_lin_p11 = zeros(number_of_states,number_of_samples);
xtilde_lin_p11 = zeros(number_of_states,number_of_samples);

xbar_lin_p10(:,1) = xbar_0;
xbar_lin_p11(:,1) = xbar_0;
xtilde_lin_p11(:,1) = xtilde_0;

ubar_lin_p10 = zeros(1,number_of_samples);
ubar_lin_p11 = zeros(1,number_of_samples);

% Linear discrete-time simulations
for k = 1:number_of_samples-1

    % Part 10
    ubar_lin_p10(k) = -K*xbar_lin_p10(:,k);
    xbar_lin_p10(:,k+1) = G*xbar_lin_p10(:,k)+H*ubar_lin_p10(k);

    % Part 11
    ybar_lin_p11 = C*xbar_lin_p11(:,k);
    ytilde_lin_p11 = C*xtilde_lin_p11(:,k);

    ubar_lin_p11(k) = -K*xtilde_lin_p11(:,k);

    xbar_lin_p11(:,k+1) = G*xbar_lin_p11(:,k)+H*ubar_lin_p11(k);

    xtilde_lin_p11(:,k+1) = G*xtilde_lin_p11(:,k)+H*ubar_lin_p11(k)+L*(ybar_lin_p11-ytilde_lin_p11);
end

ubar_lin_p10(end) = -K*xbar_lin_p10(:,end);
ubar_lin_p11(end) = -K*xtilde_lin_p11(:,end);

e_lin_p11 = xbar_lin_p11-xtilde_lin_p11;


disp('Observer gain L:')
disp(L)

disp('Part 11 observer poles:')
disp(eig(G-L*C).')

% Plot settings
state_titles = {'Angle','Angular Velocity','Armature Current','Motor Speed'};
statebar_labels = {'x_1bar','x_2bar','x_3bar','x_4bar'};
state_labels = {'x_1','x_2','x_3','x_4'};
error_labels = {'e_1','e_2','e_3','e_4'};

linear_color = [0 0.4470 0.7410];
nonlinear_color = [0.8500 0.3250 0.0980];

%nonlinear actual states and estimated states
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    actual_plot = plot(time_continuous,xbar_nl_p11_continuous(i,:),'LineWidth',1.6);
    hold on

    estimated_plot = stairs(time,xtilde_nl_p11(i,:),'--','LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(state_labels{i})
    title(state_titles{i})

    if i == 1
        legend([actual_plot estimated_plot],{'Nonlinear state','Estimated state'},'Location','best')
    end
end

sgtitle('Actual and Estimated Nonlinear State Deviations in Part 11')

% nonlinear estimation errors
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    stairs(time,e_nl_p11(i,:),'LineWidth',1.6)

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(error_labels{i})
    title([state_titles{i} ' Estimation Error'])
end

sgtitle('Nonlinear State-Estimation Errors')

%  nonlinear Part 10 and Part 11 states
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    part10_plot = plot(time_continuous,xbar_nl_p10_continuous(i,:),'LineWidth',1.6);
    hold on

    part11_plot = plot(time_continuous,xbar_nl_p11_continuous(i,:),'--','LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(statebar_labels{i})
    title(state_titles{i})

    if i == 1
        legend([part10_plot part11_plot],{'Part 10','Part 11'},'Location','best')
    end
end

sgtitle('Comparison of Continuous Nonlinear State Deviations')

% nonlinear outputs
figure('Color','w');

full_state_output_nl = plot(time_continuous,xbar_nl_p10_continuous(1,:),'LineWidth',1.8);
hold on

observer_based_output_nl = plot(time_continuous,xbar_nl_p11_continuous(1,:),'--','LineWidth',1.8);

yline(0,'k:','LineWidth',0.9)
grid on
xlabel('Time (s)')
ylabel('ybar')
title('Comparison of Nonlinear Outputs')
legend([full_state_output_nl observer_based_output_nl],{'Full-state feedback','Observer-based feedback'},'Location','best')

% nonlinear control inputs
figure('Color','w');

full_state_input_nl = stairs(time,ubar_nl_p10,'LineWidth',1.8);
hold on

observer_based_input_nl = stairs(time,ubar_nl_p11,'--','LineWidth',1.8);

yline(0,'k:','LineWidth',0.9)
grid on
xlabel('Time (s)')
ylabel('ubar (V)')
title('Digital Control Inputs Applied through Zero-Order Hold')
legend([full_state_input_nl observer_based_input_nl],{'Full-state feedback','Observer-based feedback'},'Location','best')

% Linear and nonlinear Part 11 estimation
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    actual_linear_plot = stairs(time,xbar_lin_p11(i,:),'Color',linear_color,'LineWidth',1.5);
    hold on

    estimated_linear_plot = stairs(time,xtilde_lin_p11(i,:),'--','Color',linear_color,'LineWidth',1.5);

    actual_nonlinear_plot = plot(time_continuous,xbar_nl_p11_continuous(i,:),'Color',nonlinear_color,'LineWidth',1.6);

    estimated_nonlinear_plot = stairs(time,xtilde_nl_p11(i,:),'--','Color',nonlinear_color,'LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(state_labels{i})
    title(state_titles{i})

    if i == 1
        legend([actual_linear_plot estimated_linear_plot actual_nonlinear_plot estimated_nonlinear_plot],{'Linear state','Linear estimate','nonlinear state','Nonlinear estimate'},'Location','best')
    end
end

sgtitle('Linear and Nonlinear State Estimation in Part 11')

% linear and nonlinear estimation errors
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    linear_error_plot = stairs(time,e_lin_p11(i,:),'Color',linear_color,'LineWidth',1.6);
    hold on

    nonlinear_error_plot = stairs(time,e_nl_p11(i,:),'--','Color',nonlinear_color,'LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(error_labels{i})
    title([state_titles{i} ' Estimation Error'])

    if i == 1
        legend([linear_error_plot nonlinear_error_plot],{'Linear','Nonlinear'},'Location','best')
    end
end

sgtitle('Estimation Errorx')

%  Linear  and nonlinear states
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    linear_part10_plot = stairs(time,xbar_lin_p10(i,:),'Color',linear_color,'LineWidth',1.5);
    hold on

    linear_part11_plot = stairs(time,xbar_lin_p11(i,:),'--','Color',linear_color,'LineWidth',1.5);

    nonlinear_part10_plot = plot(time_continuous,xbar_nl_p10_continuous(i,:),'Color',nonlinear_color,'LineWidth',1.6);

    nonlinear_part11_plot = plot(time_continuous,xbar_nl_p11_continuous(i,:),'--','Color',nonlinear_color,'LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(statebar_labels{i})
    title(state_titles{i})

    if i == 1
        legend([linear_part10_plot linear_part11_plot nonlinear_part10_plot nonlinear_part11_plot],{'Linear Part 10','Linear Part 11','Nonlinear Part 10','Nonlinear Part 11'},'Location','best')
    end
end

sgtitle('Comparison of Linear and Nonlinear States')

%Linear and nonlinear outputs
figure('Color','w');

linear_output_p10 = stairs(time,xbar_lin_p10(1,:),'Color',linear_color,'LineWidth',1.6);
hold on

linear_output_p11 = stairs(time,xbar_lin_p11(1,:),'--','Color',linear_color,'LineWidth',1.6);

nonlinear_output_p10 = plot(time_continuous,xbar_nl_p10_continuous(1,:),'Color',nonlinear_color,'LineWidth',1.8);

nonlinear_output_p11 = plot(time_continuous,xbar_nl_p11_continuous(1,:),'--','Color',nonlinear_color,'LineWidth',1.8);

yline(0,'k:','LineWidth',0.9)
grid on
xlabel('Time (s)')
ylabel('ybar')
title('Comparison of Linear and Nonlinear Outputs')
legend([linear_output_p10 linear_output_p11 nonlinear_output_p10 nonlinear_output_p11],{'Linear Part 10','Linear Part 11','Nonlinear Part 10','Nonlinear Part 11'},'Location','best')

% control inputs
figure('Color','w');

linear_input_p10 = stairs(time,ubar_lin_p10,'Color',linear_color,'LineWidth',1.8);
hold on

linear_input_p11 = stairs(time,ubar_lin_p11,'--','Color',linear_color,'LineWidth',1.8);

nonlinear_input_p10 = stairs(time,ubar_nl_p10,'Color',nonlinear_color,'LineWidth',1.8);

nonlinear_input_p11 = stairs(time,ubar_nl_p11,'--','Color',nonlinear_color,'LineWidth',1.8);

yline(0,'k:','LineWidth',0.9)
grid on
xlabel('Time (s)')
ylabel('ubar (V)')
title('Comparison of Digital Control Inputs')
legend([linear_input_p10 linear_input_p11 nonlinear_input_p10 nonlinear_input_p11],{'Linear Part 10','Linear Part 11','Nonlinear Part 10','Nonlinear Part 11'},'Location','best')