clc;
clear;
close all;
format long g

% Sampling time
T = 0.01;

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

% Simulation settings
simulation_time = 0.15;
time = 0:T:simulation_time;
number_of_samples = length(time);

xbar_0 = [0.005; 0; 0; 0];
xtilde_0 = zeros(number_of_states,1);

% State histories
xbar_P10 = zeros(number_of_states,number_of_samples);
xbar_P11 = zeros(number_of_states,number_of_samples);
xtilde_P11 = zeros(number_of_states,number_of_samples);

xbar_P10(:,1) = xbar_0;
xbar_P11(:,1) = xbar_0;
xtilde_P11(:,1) = xtilde_0;

% Control-input histories
ubar_P10 = zeros(1,number_of_samples);
ubar_P11 = zeros(1,number_of_samples);

% Linear simulations
for k = 1:number_of_samples-1

    % Part 10 full-state feedback
    ubar_P10(k) = -K*xbar_P10(:,k);
    xbar_P10(:,k+1) = G*xbar_P10(:,k)+H*ubar_P10(k);

    % Part 11 observer-based feedback
    ybar_P11 = C*xbar_P11(:,k);
    ytilde_P11 = C*xtilde_P11(:,k);

    ubar_P11(k) = -K*xtilde_P11(:,k);

    xbar_P11(:,k+1) = G*xbar_P11(:,k)+H*ubar_P11(k);

    xtilde_P11(:,k+1) = G*xtilde_P11(:,k)+H*ubar_P11(k)+L*(ybar_P11-ytilde_P11);
end

ubar_P10(end) = -K*xbar_P10(:,end);
ubar_P11(end) = -K*xtilde_P11(:,end);

% Estimation errors
e_P11 = xbar_P11-xtilde_P11;

% Numerical verification
disp('Part 11 closed-loop poles:')
disp(eig(G-L*C).')

disp('Observer gain L:')
disp(L)

disp('Part 11 observer poles:')
disp(eig(G-L*C).')

% Plot settings
state_titles = {'Angle','Angular Velocity','Armature Current','Motor Speed'};
state_labels = {'x_1','x_2','x_3','x_4'};
statebar_labels = {'x_1bar','x_2bar','x_3bar','x_4bar'};
error_labels = {'e_1','e_2','e_3','e_4'};

% Part 11 actual and estimated states
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    actual_plot = stairs(time,xbar_P11(i,:),'LineWidth',1.6);
    hold on
    estimated_plot = stairs(time,xtilde_P11(i,:),'--','LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(state_labels{i})
    title(state_titles{i})

    if i == 1
        legend([actual_plot estimated_plot],{'xbar P11','xtilde P11'},'Location','best')
    end
end

sgtitle('Actual and Estimated Linear States in Part 11')

%  Part 11 estimation errors
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    stairs(time,e_P11(i,:),'LineWidth',1.6)
    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(error_labels{i})
    title([state_titles{i} ' Estimation Error'])
end

sgtitle('Linear State-Estimation Errors in Part 11')

%  Part 10 and Part 11 actual states
figure('Color','w');

for i = 1:number_of_states
    subplot(2,2,i)

    part10_plot = stairs(time,xbar_P10(i,:),'LineWidth',1.6);
    hold on
    part11_plot = stairs(time,xbar_P11(i,:),'--','LineWidth',1.6);

    yline(0,'k:','LineWidth',0.8)
    grid on
    xlabel('Time (s)')
    ylabel(statebar_labels{i})
    title(state_titles{i})

    if i == 1
        legend([part10_plot part11_plot],{'xbar P10','xbar P11'},'Location','best')
    end
end

sgtitle('Comparison of Part 10 and Part 11 Linear States')

%Part 10 and Part 11 outputs
figure('Color','w');

full_state_plot = stairs(time,xbar_P10(1,:),'LineWidth',1.8);
hold on
observer_based_plot = stairs(time,xbar_P11(1,:),'--','LineWidth',1.8);

yline(0,'k:','LineWidth',0.9)
grid on
xlabel('Time (s)')
ylabel('ybar')
title('Comparison of Part 10 and Part 11 Outputs')
legend([full_state_plot observer_based_plot],{'Full-state feedback','Observer-based feedback'},'Location','best')

%Part 10 and Part 11 control inputs
figure('Color','w');

full_state_input_plot = stairs(time,ubar_P10,'LineWidth',1.8);
hold on
observer_based_input_plot = stairs(time,ubar_P11,'--','LineWidth',1.8);

yline(0,'k:','LineWidth',0.9)
grid on
xlabel('Time (s)')
ylabel('ubar (V)')
title('Comparison of Part 10 and Part 11 Control Inputs')
legend([full_state_input_plot observer_based_input_plot],{'Full-state feedback','Observer-based feedback'},'Location','best')