clc;
clear;
close all;

% Simulation settings
T = 0.1;
simulation_time = 5;
zoom_time = 1;
reference_step = 0.01;

% White noise settings
noise_std = 0.001;
noise_seed = 12345;

% Continuous plant
s = tf('s');

G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% ZOH discretization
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

% Open-loop systems
open_loop_bilinear = minreal(C_bilinear*Gd,1e-8);
open_loop_matched = minreal(C_matched*Gd,1e-8);
open_loop_designed = minreal(C_designed*Gd,1e-8);

% Closed-loop systems
closed_loop_bilinear = minreal(feedback(open_loop_bilinear,1),1e-8);
closed_loop_matched = minreal(feedback(open_loop_matched,1),1e-8);
closed_loop_designed = minreal(feedback(open_loop_designed,1),1e-8);

% Output-noise transfer functions
one_discrete = tf(1,1,T);

output_noise_path_bilinear = minreal(feedback(one_discrete,open_loop_bilinear),1e-8);
output_noise_path_matched = minreal(feedback(one_discrete,open_loop_matched),1e-8);
output_noise_path_designed = minreal(feedback(one_discrete,open_loop_designed),1e-8);

% Time and reference input
time = (0:T:simulation_time)';
reference = reference_step*ones(size(time));

% Generate white noise
rng(noise_seed,'twister');
white_noise = noise_std*randn(size(time));

% Noise-free outputs
output_clean_bilinear = lsim(closed_loop_bilinear,reference,time);
output_clean_matched = lsim(closed_loop_matched,reference,time);
output_clean_designed = lsim(closed_loop_designed,reference,time);

% Residual output noise
output_noise_bilinear = lsim(output_noise_path_bilinear,white_noise,time);
output_noise_matched = lsim(output_noise_path_matched,white_noise,time);
output_noise_designed = lsim(output_noise_path_designed,white_noise,time);

% Noisy outputs
output_noisy_bilinear = output_clean_bilinear + output_noise_bilinear;
output_noisy_matched = output_clean_matched + output_noise_matched;
output_noisy_designed = output_clean_designed + output_noise_designed;

% RMS calculations
input_noise_rms = sqrt(mean(white_noise.^2));

bilinear_noise_rms = sqrt(mean(output_noise_bilinear.^2));
matched_noise_rms = sqrt(mean(output_noise_matched.^2));
designed_noise_rms = sqrt(mean(output_noise_designed.^2));

bilinear_rms_ratio = bilinear_noise_rms/input_noise_rms;
matched_rms_ratio = matched_noise_rms/input_noise_rms;
designed_rms_ratio = designed_noise_rms/input_noise_rms;

bilinear_noise_gain_db = 20*log10(bilinear_rms_ratio);
matched_noise_gain_db = 20*log10(matched_rms_ratio);
designed_noise_gain_db = 20*log10(designed_rms_ratio);


% Comparison table
System = [
    "Bilinear Digital"
    "Matched Pole-Zero Digital"
    "Designed Digital"
];

Input_Noise_RMS = repmat(input_noise_rms,3,1);

Output_Noise_RMS = [
    bilinear_noise_rms
    matched_noise_rms
    designed_noise_rms
];

RMS_Ratio = [
    bilinear_rms_ratio
    matched_rms_ratio
    designed_rms_ratio
];

Noise_Gain_dB = [
    bilinear_noise_gain_db
    matched_noise_gain_db
    designed_noise_gain_db
];

noise_comparison_table = table(System,Input_Noise_RMS,Output_Noise_RMS,RMS_Ratio,Noise_Gain_dB);

disp('White output-noise comparison:');
disp(noise_comparison_table);

% Plot colors
blue_color = [0 0.4470 0.7410];
green_color = [0.4660 0.6740 0.1880];
orange_color = [0.8500 0.3250 0.0980];

% Separate responses of three systems
figure;

subplot(3,1,1)

stairs(time,output_noisy_bilinear,'Color',blue_color,'LineWidth',1.1);
hold on;
stairs(time,output_clean_bilinear,'k--','LineWidth',1.2);
stairs(time,reference,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim([-0.004 0.016]);

title('Bilinear Digital Controller');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Noisy Output','Noise-Free Output','Reference','Location','best');

subplot(3,1,2)

stairs(time,output_noisy_matched,'Color',green_color,'LineWidth',1.1);
hold on;
stairs(time,output_clean_matched,'k--','LineWidth',1.2);
stairs(time,reference,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim([-0.004 0.016]);

title('Matched Pole-Zero Digital Controller');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Noisy Output','Noise-Free Output','Reference','Location','best');

subplot(3,1,3)

stairs(time,output_noisy_designed,'Color',orange_color,'LineWidth',1.1);
hold on;
stairs(time,output_clean_designed,'k--','LineWidth',1.2);
stairs(time,reference,'k:','LineWidth',1.1);

grid on;
box on;
xlim([0 simulation_time]);
ylim([-0.004 0.016]);

title('Designed Digital Controller');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Noisy Output','Noise-Free Output','Reference','Location','best');

% Zoomed comparison of noisy outputs
figure;

stairs(time,output_noisy_bilinear,'Color',blue_color,'LineWidth',1.2);
hold on;
stairs(time,output_noisy_matched,'--','Color',green_color,'LineWidth',1.2);
stairs(time,output_noisy_designed,':','Color',orange_color,'LineWidth',1.5);
stairs(time,reference,'k-.','LineWidth',1.2);

grid on;
box on;
xlim([0 zoom_time]);
ylim([-0.004 0.016]);

title('Comparison of Noisy Digital Outputs');
xlabel('Time (s)');
ylabel('Output (rad)');

legend('Bilinear Digital','Matched Pole-Zero Digital','Designed Digital','Reference','Location','best');