clc;
clear;
close all;

s = tf('s');
G = 1/ (s^2 + 0*s + 1);

subplot(2,1,1);
step(G);
subplot(2,1,2);
rlocus(G);