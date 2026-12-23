clc;
clear;
close all;


A = [0, 1, 0; 
     25, 0, -10; 
     0, 0, -100];
B = [0; 0; 100];
C = [1, 0, 0];
D = 0;

x0 = [1; 0; 1];


t = 0:0.0001:0.05;

sys_ss = ss(A, B, C, D)
[y, T, X] = initial(sys_ss, x0, t);

figure(1);
subplot(3, 1, 1);
plot(T, X(:, 1), 'r');
hold on;
plot(T, ones(size(T)), 'k--');
title('x1 = y(t)');
xlabel('Time (s)');
grid on;

subplot(3, 1, 2);
plot(T, X(:, 2), 'b');
hold on;
plot(T, ones(size(T)), 'k--');
title('x2 = dy/dt');
xlabel('Time (s)');
grid on;

subplot(3, 1, 3);
plot(T, X(:, 3), 'g');
hold on;
plot(T, ones(size(T)), 'k--');
title('x3 = i(t)');
xlabel('Time (s)');
grid on;

sgtitle(' State Response with initial ');

figure(2);
plot(T, y, 'r');
hold on;
plot(T, ones(size(T)), 'k--');
title('Output Response with initial');
xlabel('Time (s)');
grid on;