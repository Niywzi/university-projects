clc;
clear;
close all;

% Laplace variable
s = tf('s');

% Plant
G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Analog controller
C = 10*(s + 1)/(s + 100);

% Continuous closed-loop system
CL_continuous = minreal(feedback(C*G,1));

% Selected sample time
T = 0.01;

% Sampling rate
sampling_rate = 1/T;

% ZOH plant
Gd = c2d(G,T,'zoh');

% Digital controllers
Cd_matched = c2d(C,T,'matched');
Cd_tustin = c2d(C,T,'tustin');

% Digital closed-loop systems
CL_matched = minreal(feedback(Cd_matched*Gd,1));
CL_tustin = minreal(feedback(Cd_tustin*Gd,1));

% Simulation time
simulation_time = 5;
time = linspace(0,simulation_time,5001);

% Calculate responses
[y_continuous,t_continuous] = step(CL_continuous,time);
[y_matched,t_matched] = step(CL_matched,simulation_time);
[y_tustin,t_tustin] = step(CL_tustin,simulation_time);

% Plot responses
figure;

plot(t_continuous,squeeze(y_continuous),'k','LineWidth',2);
hold on;

stairs(t_matched,squeeze(y_matched),'b','LineWidth',1.8);
stairs(t_tustin,squeeze(y_tustin),'r--','LineWidth',1.8);

yline(1,'--k','Reference','LineWidth',1.2);

grid on;
box on;
title('Continuous and Digital Step Responses for T = 0.01 s');
xlabel('Time (s)');
ylabel('Output');
legend('Continuous System','Matched Pole-Zero Method','Bilinear Method','Reference','Location','best');

% Calculate time-response characteristics
continuous_info = stepinfo(CL_continuous,'SettlingTimeThreshold',0.02);
matched_info = stepinfo(CL_matched,'SettlingTimeThreshold',0.02);
tustin_info = stepinfo(CL_tustin,'SettlingTimeThreshold',0.02);

% Calculate final values
continuous_final = dcgain(CL_continuous);
matched_final = dcgain(CL_matched);
tustin_final = dcgain(CL_tustin);

% Calculate steady-state errors
continuous_error = abs(1 - continuous_final);
matched_error = abs(1 - matched_final);
tustin_error = abs(1 - tustin_final);

% Show selected sampling rate
fprintf('\nSelected sample time = %.3f s\n',T);
fprintf('Sampling rate = %.1f Hz\n',sampling_rate);

% Create comparison table
System = ["Continuous"; "Matched"; "Bilinear"];
RiseTime = [continuous_info.RiseTime; matched_info.RiseTime; tustin_info.RiseTime];
SettlingTime = [continuous_info.SettlingTime; matched_info.SettlingTime; tustin_info.SettlingTime];
PeakTime = [continuous_info.PeakTime; matched_info.PeakTime; tustin_info.PeakTime];
Overshoot = [continuous_info.Overshoot; matched_info.Overshoot; tustin_info.Overshoot];
FinalValue = [continuous_final; matched_final; tustin_final];
SteadyStateError = [continuous_error; matched_error; tustin_error];

comparison_table = table(System,RiseTime,SettlingTime,PeakTime,Overshoot,FinalValue,SteadyStateError);

disp(comparison_table);