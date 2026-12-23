clc;
clear;
close all;

s = tf('s');

% Plant
G = 1/(s*(s+2));

% Lead compensator
D = 4*(s+2)/(s+2.4);

% Open-loop system
L = D*G;

% Closed-loop system
T = feedback(L, 1);

% Step response
figure;
step(T);
grid on;
title('Closed-loop Step Response');

% Step response information
info = stepinfo(T);

rise_time = info.RiseTime;
overshoot = info.Overshoot;

fprintf('Rise Time = %.4f sec\n', rise_time);
fprintf('Overshoot = %.2f %%\n', overshoot);

% Mark important values on plot
[y,t] = step(T);

figure;
plot(t,y,'LineWidth',1.5);
grid on;
hold on;

y_final = dcgain(T);

% Rise time line
xline(rise_time,'--','Rise Time');

% Maximum overshoot point
[ymax,idx] = max(y);
t_peak = t(idx);

plot(t_peak,ymax,'o','MarkerSize',8,'LineWidth',1.5);
text(t_peak,ymax, sprintf('  Overshoot = %.2f%%', overshoot));

yline(y_final,'--','Final Value');

xlabel('Time (sec)');
ylabel('Output');
title('Closed-loop Step Response with Rise Time and Overshoot');



