clc;
clear;
close all;

s = tf('s');
sys = (0.5 / 0.8 * s) / (s ^ 2 + 0.5 / 0.8 * s + 0.5);
bode(sys);
grid on;