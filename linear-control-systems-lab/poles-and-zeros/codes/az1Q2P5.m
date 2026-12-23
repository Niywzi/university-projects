clc;
clear;
close all;

G18 = tf([4], [1 4 16]);

figure;
step(G18, 'm', 10);
grid on;

figure;
impulse(G18, 'c', 10);
grid on;