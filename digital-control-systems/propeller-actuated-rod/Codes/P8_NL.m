clc;
clear;
close all;

% Simulation settings
T = 0.01;
simulation_time = 5;
reference_step = 0.05

% Noise settings
noise_std = 0.005
noise_seed = 12345;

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

% Continuous linear plant
s = tf('s');

G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Discrete plant
Gd = c2d(G,T,'zoh');
Gd = minreal(Gd,1e-6);

[numGd,denGd] = tfdata(Gd,'v');

% Analog controller
C = 10*(s + 1)/(s + 100);

% Equivalent digital controllers
C_matched = c2d(C,T,'matched');
C_bilinear = c2d(C,T,'tustin');

% Designed digital controller
r1 = exp(-1.198488*T);
r2 = exp(-6.884270*T);
z0 = exp(-T);

A_r1 = (r1-z0)*polyval(numGd,r1)/polyval(denGd,r1);
A_r2 = (r2-z0)*polyval(numGd,r2)/polyval(denGd,r2);

K_designed = real((r2-r1)/(A_r1-A_r2));
p0_designed = real(r1+K_designed*A_r1);

num_designed = K_designed*[1 -z0];
den_designed = [1 -p0_designed];

C_designed = tf(num_designed,den_designed,T);

% Linear open-loop systems
open_loop_bilinear = minreal(C_bilinear*Gd,1e-8);
open_loop_matched = minreal(C_matched*Gd,1e-8);
open_loop_designed = minreal(C_designed*Gd,1e-8);

% Linear closed-loop systems
closed_loop_bilinear = minreal(feedback(open_loop_bilinear,1),1e-8);
closed_loop_matched = minreal(feedback(open_loop_matched,1),1e-8);
closed_loop_designed = minreal(feedback(open_loop_designed,1),1e-8);

% Noise paths in the linear systems
one_discrete = tf(1,1,T);

noise_path_bilinear = minreal(feedback(one_discrete,open_loop_bilinear),1e-8);
noise_path_matched = minreal(feedback(one_discrete,open_loop_matched),1e-8);
noise_path_designed = minreal(feedback(one_discrete,open_loop_designed),1e-8);

% Time and reference
time = (0:T:simulation_time)';
reference = reference_step*ones(size(time));

% White noise
rng(noise_seed,'twister');

white_noise = noise_std*randn(size(time));
zero_noise = zeros(size(time));

% Linear noise-free outputs
output_linear_clean_bilinear = lsim(closed_loop_bilinear,reference,time);
output_linear_clean_matched = lsim(closed_loop_matched,reference,time);
output_linear_clean_designed = lsim(closed_loop_designed,reference,time);

% Linear noisy measured outputs
output_linear_noisy_bilinear = output_linear_clean_bilinear + lsim(noise_path_bilinear,white_noise,time);
output_linear_noisy_matched = output_linear_clean_matched + lsim(noise_path_matched,white_noise,time);
output_linear_noisy_designed = output_linear_clean_designed + lsim(noise_path_designed,white_noise,time);

% Nonlinear noise-free outputs
[time_sample_nonlinear,output_nonlinear_clean_bilinear,~,time_continuous_clean_bilinear,output_continuous_clean_bilinear] = simulate_nonlinear_system(C_bilinear,T,simulation_time,reference,zero_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I);

[~,output_nonlinear_clean_matched,~,time_continuous_clean_matched,output_continuous_clean_matched] = simulate_nonlinear_system(C_matched,T,simulation_time,reference,zero_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I);

[~,output_nonlinear_clean_designed,~,time_continuous_clean_designed,output_continuous_clean_designed] = simulate_nonlinear_system(C_designed,T,simulation_time,reference,zero_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I);

% Nonlinear noisy outputs
[~,output_nonlinear_true_bilinear,output_nonlinear_noisy_bilinear,time_continuous_noisy_bilinear,output_continuous_noisy_bilinear] = simulate_nonlinear_system(C_bilinear,T,simulation_time,reference,white_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I);

[~,output_nonlinear_true_matched,output_nonlinear_noisy_matched,time_continuous_noisy_matched,output_continuous_noisy_matched] = simulate_nonlinear_system(C_matched,T,simulation_time,reference,white_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I);

[~,output_nonlinear_true_designed,output_nonlinear_noisy_designed,time_continuous_noisy_designed,output_continuous_noisy_designed] = simulate_nonlinear_system(C_designed,T,simulation_time,reference,white_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I);

% Plot colors
blue_color = [0 0.4470 0.7410];
green_color = [0.4660 0.6740 0.1880];
orange_color = [0.8500 0.3250 0.0980];

% Common limits for nonlinear plots
nonlinear_values = [
    output_continuous_noisy_bilinear
    output_continuous_noisy_matched
    output_continuous_noisy_designed
    output_continuous_clean_bilinear
    output_continuous_clean_matched
    output_continuous_clean_designed
    output_nonlinear_noisy_bilinear
    output_nonlinear_noisy_matched
    output_nonlinear_noisy_designed
    reference_step
];

nonlinear_minimum = min(nonlinear_values);
nonlinear_maximum = max(nonlinear_values);
nonlinear_margin = max(0.05*(nonlinear_maximum-nonlinear_minimum),1e-4);

nonlinear_limits = [
    nonlinear_minimum-nonlinear_margin
    nonlinear_maximum+nonlinear_margin
];

% Figure 1: separate nonlinear responses
figure;

subplot(3,1,1)

plot(time_continuous_noisy_bilinear,output_continuous_noisy_bilinear,'Color',blue_color,'LineWidth',1.2);
hold on;
plot(time_continuous_clean_bilinear,output_continuous_clean_bilinear,'k--','LineWidth',1.2);
stairs(time_sample_nonlinear,output_nonlinear_noisy_bilinear,':','Color',blue_color,'LineWidth',1.0);
yline(reference_step,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim(nonlinear_limits);

title('Nonlinear System with Bilinear Digital Controller');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Noisy Plant Output','Noise-Free Plant Output','Noisy Sampled Output','Reference','Location','best');

subplot(3,1,2)

plot(time_continuous_noisy_matched,output_continuous_noisy_matched,'Color',green_color,'LineWidth',1.2);
hold on;
plot(time_continuous_clean_matched,output_continuous_clean_matched,'k--','LineWidth',1.2);
stairs(time_sample_nonlinear,output_nonlinear_noisy_matched,':','Color',green_color,'LineWidth',1.0);
yline(reference_step,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim(nonlinear_limits);

title('Nonlinear System with Matched Pole-Zero Digital Controller');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Noisy Plant Output','Noise-Free Plant Output','Noisy Sampled Output','Reference','Location','best');

subplot(3,1,3)

plot(time_continuous_noisy_designed,output_continuous_noisy_designed,'Color',orange_color,'LineWidth',1.2);
hold on;
plot(time_continuous_clean_designed,output_continuous_clean_designed,'k--','LineWidth',1.2);
stairs(time_sample_nonlinear,output_nonlinear_noisy_designed,':','Color',orange_color,'LineWidth',1.0);
yline(reference_step,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim(nonlinear_limits);

title('Nonlinear System with Designed Digital Controller');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Noisy Plant Output','Noise-Free Plant Output','Noisy Sampled Output','Reference','Location','best');

% Figure 2: nonlinear outputs on one plot
figure;

stairs(time_sample_nonlinear,output_nonlinear_noisy_bilinear,'Color',blue_color,'LineWidth',1.2);
hold on;
stairs(time_sample_nonlinear,output_nonlinear_noisy_matched,'Color',green_color,'LineStyle','--','LineWidth',1.2);
stairs(time_sample_nonlinear,output_nonlinear_noisy_designed,'Color',orange_color,'LineStyle',':','LineWidth',1.5);
yline(reference_step,'k-.','LineWidth',1.2);

grid on;
box on;
xlim([0 simulation_time]);
ylim(nonlinear_limits);

title('Comparison of Noisy Nonlinear Outputs');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Bilinear Digital','Matched Pole-Zero Digital','Designed Digital','Reference','Location','best');

% Common limits for linear and nonlinear comparison
comparison_values = [
    output_linear_noisy_bilinear
    output_linear_noisy_matched
    output_linear_noisy_designed
    output_nonlinear_noisy_bilinear
    output_nonlinear_noisy_matched
    output_nonlinear_noisy_designed
    reference_step
];

comparison_minimum = min(comparison_values);
comparison_maximum = max(comparison_values);
comparison_margin = max(0.05*(comparison_maximum-comparison_minimum),1e-4);

comparison_limits = [
    comparison_minimum-comparison_margin
    comparison_maximum+comparison_margin
];

% Figure 3: separate linear and nonlinear comparisons
figure;

subplot(3,1,1)

stairs(time,output_linear_noisy_bilinear,'Color',blue_color,'LineWidth',1.2);
hold on;
stairs(time_sample_nonlinear,output_nonlinear_noisy_bilinear,'Color',orange_color,'LineStyle','--','LineWidth',1.2);
yline(reference_step,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim(comparison_limits);

title('Bilinear Controller: Linear and Nonlinear Systems');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Linear Output','Nonlinear Output','Reference','Location','best');

subplot(3,1,2)

stairs(time,output_linear_noisy_matched,'Color',blue_color,'LineWidth',1.2);
hold on;
stairs(time_sample_nonlinear,output_nonlinear_noisy_matched,'Color',orange_color,'LineStyle','--','LineWidth',1.2);
yline(reference_step,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim(comparison_limits);

title('Matched Pole-Zero Controller: Linear and Nonlinear Systems');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Linear Output','Nonlinear Output','Reference','Location','best');

subplot(3,1,3)

stairs(time,output_linear_noisy_designed,'Color',blue_color,'LineWidth',1.2);
hold on;
stairs(time_sample_nonlinear,output_nonlinear_noisy_designed,'Color',orange_color,'LineStyle','--','LineWidth',1.2);
yline(reference_step,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim(comparison_limits);

title('Designed Digital Controller: Linear and Nonlinear Systems');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Linear Output','Nonlinear Output','Reference','Location','best');

% Figure 4: all linear and nonlinear outputs
figure;

stairs(time,output_linear_noisy_bilinear,'Color',blue_color,'LineWidth',1.2);
hold on;
stairs(time_sample_nonlinear,output_nonlinear_noisy_bilinear,'Color',blue_color,'LineStyle','--','LineWidth',1.2);

stairs(time,output_linear_noisy_matched,'Color',green_color,'LineWidth',1.2);
stairs(time_sample_nonlinear,output_nonlinear_noisy_matched,'Color',green_color,'LineStyle','--','LineWidth',1.2);

stairs(time,output_linear_noisy_designed,'Color',orange_color,'LineWidth',1.2);
stairs(time_sample_nonlinear,output_nonlinear_noisy_designed,'Color',orange_color,'LineStyle','--','LineWidth',1.2);

yline(reference_step,'k:','LineWidth',1.2);

grid on;
box on;
xlim([0 simulation_time]);
ylim(comparison_limits);

title('Comparison of Linear and Nonlinear Noisy Outputs');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Linear Bilinear','Nonlinear Bilinear','Linear Matched Pole-Zero','Nonlinear Matched Pole-Zero','Linear Designed Digital','Nonlinear Designed Digital','Reference','Location','eastoutside');

% Nonlinear simulation
function [time_sample,output_true_sample,output_measured_sample,time_continuous,output_continuous] = simulate_nonlinear_system(Cd,T,simulation_time,reference,measurement_noise,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,mp,g,kf,Lbar,I)

time_sample = (0:T:simulation_time)';
number_of_samples = length(time_sample);

states = zeros(number_of_samples,4);

states(1,:) = [
    theta_e
    0
    current_e
    omega_e
];

output_true_sample = zeros(number_of_samples,1);
output_measured_sample = zeros(number_of_samples,1);

error_history = zeros(number_of_samples,1);
control_history = zeros(number_of_samples,1);

[numerator,denominator] = tfdata(Cd,'v');

numerator = numerator/denominator(1);
denominator = denominator/denominator(1);

options = odeset('RelTol',1e-8,'AbsTol',1e-10,'MaxStep',T/10);

time_continuous = time_sample(1);
output_continuous = states(1,1)-theta_e;

for k = 1:number_of_samples-1

    output_true_sample(k) = states(k,1)-theta_e;

    output_measured_sample(k) = output_true_sample(k)+measurement_noise(k);

    error_history(k) = reference(k)-output_measured_sample(k);

    control_signal = 0;

    for numerator_index = 1:length(numerator)

        history_index = k-numerator_index+1;

        if history_index >= 1
            control_signal = control_signal+numerator(numerator_index)*error_history(history_index);
        end

    end

    for denominator_index = 2:length(denominator)

        history_index = k-denominator_index+1;

        if history_index >= 1
            control_signal = control_signal-denominator(denominator_index)*control_history(history_index);
        end

    end

    control_history(k) = control_signal;

    held_voltage = voltage_e+control_signal;

    nonlinear_model = @(current_time,x) [
        x(2)
        (Lbar*kf*x(4)^2-mp*g*Lbar*sin(x(1)))/I
        (-Ra*x(3)+held_voltage-Ke*x(4))/La
        (Kt*x(3)-b*x(4))/J
    ];

    [interval_time,interval_states] = ode15s(nonlinear_model,[time_sample(k) time_sample(k+1)],states(k,:)',options);

    states(k+1,:) = interval_states(end,:)';

    time_continuous = [
        time_continuous
        interval_time(2:end)
    ];

    output_continuous = [
        output_continuous
        interval_states(2:end,1)-theta_e
    ];

end

output_true_sample(end) = states(end,1)-theta_e;

output_measured_sample(end) = output_true_sample(end)+measurement_noise(end);

end