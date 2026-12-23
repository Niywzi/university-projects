clc;
clear;
close all;

T = 0.01;

% Discrete plant
numG = [1.09082951e-3 3.32870988e-3 6.00385248e-4];
denG = [1 -2.29099184 1.58198367 -0.290991835];

Gd = tf(numG,denG,T);
Gd.Variable = 'z^-1';

% Deadbeat controller
numC = [651.10805318 -603.01971437 120.34042622];
denC = [1 1.48226266 0.24829088];

C_deadbeat = tf(numC,denC,T);
C_deadbeat.Variable = 'z^-1';

% Closed-loop system
L = C_deadbeat*Gd;
CL = minreal(feedback(L,1),1e-4);
CL.Variable = 'z^-1';

% Sensitivity and control transfer functions
S = minreal(feedback(1,L),1e-4);
U = minreal(C_deadbeat*S,1e-4);

S.Variable = 'z^-1';
U.Variable = 'z^-1';

disp('Discrete plant:');
Gd

disp('Deadbeat controller:');
C_deadbeat

disp('Closed-loop system:');
CL

% Poles and zeros
plant_poles = pole(Gd);
plant_zeros = zero(Gd);

controller_poles = pole(C_deadbeat);
controller_zeros = zero(C_deadbeat);

closed_loop_poles = pole(CL);
closed_loop_zeros = zero(CL);

disp('Plant poles:');
disp(plant_poles);

disp('Plant zeros:');
disp(plant_zeros);

disp('Controller poles:');
disp(controller_poles);

disp('Controller zeros:');
disp(controller_zeros);

disp('Closed-loop poles:');
disp(closed_loop_poles);

disp('Closed-loop zeros:');
disp(closed_loop_zeros);

% Simulation
simulation_time = 0.15;
time = (0:T:simulation_time)';
reference = ones(size(time));

output = lsim(CL,reference,time);
error_signal = lsim(S,reference,time);
control_signal = lsim(U,reference,time);

% Response characteristics
response_information = stepinfo(output,time,1,'SettlingTimeThreshold',0.02);

closed_loop_gain = dcgain(CL);
steady_state_error = abs(1-closed_loop_gain);

peak_output = max(output);

fprintf('\nTime-domain results\n');
fprintf('DC gain = %.8f\n',closed_loop_gain);
fprintf('Steady-state error = %.8e\n',steady_state_error);
fprintf('Peak time = %.6f s\n',response_information.PeakTime);
fprintf('Peak output = %.6f\n',peak_output);
fprintf('Overshoot = %.6f percent\n',response_information.Overshoot);

% Step response
figure;
stairs(time,output,'LineWidth',1.5);
hold on;
stairs(time,reference,'--','LineWidth',1.2);
xlabel('Time (s)');
ylabel('Output');
title('Linear Deadbeat Step Response');
legend('Output','Reference','Location','best');
grid on;

% Tracking error
figure;
stairs(time,error_signal,'LineWidth',1.5);
hold on;
yline(0,'--');
xlabel('Time (s)');
ylabel('Tracking Error');
title('Deadbeat Tracking Error');
grid on;

% Control signal
figure;
stairs(time,control_signal,'LineWidth',1.5);
hold on;
yline(0,'--');
xlabel('Time (s)');
ylabel('Control Input');
title('Deadbeat Control Signal');
grid on;