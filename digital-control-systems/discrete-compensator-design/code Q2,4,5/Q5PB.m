clc;
clear;
close all;

Ts = 1;
z = tf('z', Ts);

G = 1 / ((z - 1) * (z - 0.8));

zeta = 0.5;
r = 0.6;

theta = (sqrt(1 - zeta^2) / zeta) * (-log(r));
zd = r * (cos(theta) + 1j*sin(theta));

a = 0.8;

angle_zd_1 = rad2deg(angle(zd - 1));
angle_zd_b = 180 - angle_zd_1;

b = real(zd) - imag(zd) / tand(angle_zd_b);

K = abs((zd - b) * (zd - 1) * (zd - 0.8) / (zd - a));

D = K * (z - a) / (z - b);

L0 = minreal(((z - a) / (z - b)) * G);
L  = minreal(D * G);

CL = feedback(L, 1);

disp('Desired pole zd = ');
disp(zd);

disp('Controller zero a = ');
disp(a);

disp('Controller pole b = ');
disp(b);

disp('Controller gain K = ');
disp(K);

disp('Controller D(z) = ');
D

disp('Closed-loop poles = ');
disp(pole(CL));

figure;
rlocus(L0);
grid on;
hold on;

plot(real(zd), imag(zd), 'rx', 'MarkerSize', 10, 'LineWidth', 2);
plot(real(conj(zd)), imag(conj(zd)), 'rx', 'MarkerSize', 10, 'LineWidth', 2);

th = linspace(0, 2*pi, 400);
plot(cos(th), sin(th), 'k--', 'LineWidth', 1);

axis equal;
axis([-1.2 1.2 -1.2 1.2]);

title('Root Locus with Lead Controller');
xlabel('Real Axis');
ylabel('Imaginary Axis');

figure;
step(CL);
grid on;
title('Step Response with Lead Controller');

figure;
pzmap(CL);
grid on;
title('Closed-loop Poles with Lead Controller');