clc;
clear;
close all;

Ts = 1;

G = tf(1, [1 -1.8 0.8], Ts);

zeta = 0.5;

f = @(b) atan(b/0.9) / (-log(sqrt(0.81 + b^2)))- sqrt(1 - zeta^2)/zeta;

beta = fzero(f, 0.15);

K_des = beta^2 + 0.01;

z_des = 0.9 + 1j*beta;

figure;
rlocus(G);
grid on;
hold on;
plot(real(z_des), imag(z_des), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
plot(real(conj(z_des)), imag(conj(z_des)), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
title('Root Locus with Proportional Controller');
xlabel('Real Axis');
ylabel('Imaginary Axis');

CL = feedback(K_des*G, 1);

poles_CL = pole(CL);

disp('beta = ');
disp(beta);

disp('K = ');
disp(K_des);

disp('Desired closed-loop poles = ');
disp(poles_CL);

figure;
step(CL);
grid on;
title('Step Response for K = 0.0311');