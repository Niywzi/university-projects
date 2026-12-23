clc;
clear;
close all;

s = tf('s');
J = 3.2284 * 10 ^(-5);
B = 3.05077 * 10 ^(-6);
K = 0.0274;
R = 4;
L = 2.75 * 10 ^(-6);

Position = K / ((L * s + R) * (J * s^2 + B * s + K^2 * s / (L * s + R)));
Current = (s^2 + B * s / J) / ((L * s + R) * (s^2 + B * s / J + K^2 * s / (J * (L * s + R))));
Speed = s * K / ((L * s + R) * (J* s^2 + B * s + K^2 * s / (L * s + R)));

figure
%subplot(3, 1, 1);
step(Current); 
xlabel('Time(sec)', 'Interpreter','Latex');
ylabel('Amplitude', 'Interpreter','Latex');
title('Armature Current', 'Interpreter','Latex');
% 
figure
%subplot(3, 1, 2);
step(Speed); 
xlabel('Time(sec)', 'Interpreter','Latex');
ylabel('Amplitude', 'Interpreter','Latex');
title('Motor Speed', 'Interpreter','Latex');

figure
%subplot(3, 1, 3);
step(Position);
xlabel('Time(sec)', 'Interpreter','Latex');
ylabel('Amplitude', 'Interpreter','Latex');
title('Motor Position', 'Interpreter','Latex');