clc
clear
close all
s = tf('s');
sys = ((5/8)*s)/(s^2+(5/8)*s+05);
rlocus(sys);
h = findall(gca, 'Type', 'Line');
set(h, 'LineWidth', 1);