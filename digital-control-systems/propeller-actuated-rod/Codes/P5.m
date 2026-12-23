clc;
clear;
close all;

% Continuous-time plant
s = tf('s');
G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Sampling time
T = 0.01;

% ZOH discretization of the plant
Gd = c2d(G,T,'zoh');
Gd.Variable = 'z';

% Discrete transfer-function coefficients
[numd,dend] = tfdata(Gd,'v');

% Desired pole locations
r1 = exp(-1.198488*T);
r2 = exp(-6.884270*T);

% Controller zero
z0 = exp(-T);

% Definition of A(r)
A = @(r) ((r-z0)*polyval(numd,r))/polyval(dend,r);

% Calculate A(r1) and A(r2)
A_r1 = A(r1);
A_r2 = A(r2);

% Calculate controller gain
K = real((r2-r1)/(A_r1-A_r2));

% Calculate controller pole
p0 = real(r1+K*A_r1);

% Display controller calculations
fprintf('\nController design calculations:\n');
fprintf('r1 = %.6f\n',r1);
fprintf('r2 = %.6f\n',r2);
fprintf('A(r1) = %.6f\n',A_r1);
fprintf('A(r2) = %.6f\n',A_r2);
fprintf('z0 = %.6f\n',z0);
fprintf('K = %.6f\n',K);
fprintf('p0 = %.6f\n',p0);

% Analog controller
C = 10*(s+1)/(s+100);

% Continuous closed-loop system
CLc = minreal(feedback(C*G,1));

% Discrete controller using calculated results
z = tf('z',T);
C0 = (z-z0)/(z-p0);
Cd = minreal(K*C0);

% Discrete closed-loop system
CLd = minreal(feedback(Cd*Gd,1));

% Show transfer functions
disp('Designed discrete controller:');
Cd

disp('Discrete closed loop system:');
CLd


% Continuous response characteristics
continuous_info = stepinfo(CLc,'SettlingTimeThreshold',0.02);
continuous_final_value = dcgain(CLc);
continuous_error = abs(1-continuous_final_value);

% Discrete response characteristics
discrete_info = stepinfo(CLd,'SettlingTimeThreshold',0.02);
discrete_final_value = dcgain(CLd);
discrete_error = abs(1-discrete_final_value);

% Show continuous response characteristics
fprintf('\nContinuous system characteristics:\n');
fprintf('Rise time = %.5f s\n',continuous_info.RiseTime);
fprintf('Settling time = %.5f s\n',continuous_info.SettlingTime);
fprintf('Peak time = %.5f s\n',continuous_info.PeakTime);
fprintf('Peak value = %.5f\n',continuous_info.Peak);
fprintf('Overshoot = %.4f %%\n',continuous_info.Overshoot);
fprintf('Final value = %.8f\n',continuous_final_value);
fprintf('Steady-state error = %.8f\n',continuous_error);

% Show discrete response characteristics
fprintf('\nDiscrete system characteristics:\n');
fprintf('Rise time = %.5f s\n',discrete_info.RiseTime);
fprintf('Settling time = %.5f s\n',discrete_info.SettlingTime);
fprintf('Peak time = %.5f s\n',discrete_info.PeakTime);
fprintf('Peak value = %.5f\n',discrete_info.Peak);
fprintf('Overshoot = %.4f %%\n',discrete_info.Overshoot);
fprintf('Final value = %.8f\n',discrete_final_value);
fprintf('Steady-state error = %.8f\n',discrete_error);


% Step-response comparison
simulation_time = 5;

[yc,tc] = step(CLc,simulation_time);
[yd,td] = step(CLd,simulation_time);

figure;
plot(tc,yc,'b','LineWidth',2);
hold on;
stairs(td,yd,'r--','LineWidth',1.5);
yline(1,'k:','LineWidth',1.2);

grid on;
box on;
title('Continuous and Discrete Step Responses');
xlabel('Time (s)');
ylabel('Output');
legend('Continuous System','Discrete System','Reference','Location','best');