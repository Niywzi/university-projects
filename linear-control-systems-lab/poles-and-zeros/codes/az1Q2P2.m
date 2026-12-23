clc;
clear;
close all;

G8 = tf([3], [1 11 30]);
G9 = tf([-1 3], [1 11 30]);
G10 = tf([-30 3], [1 11 30]);

figure;
step(G8, G9, G10);
