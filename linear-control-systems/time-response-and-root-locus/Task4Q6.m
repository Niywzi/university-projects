clc;
clear;
close all;
s = tf('s');
sys = (s-1)/(s^3+5*s^2+15*s+18);
rlocus(sys);
sgrid()
h = findall(gca, 'Type', 'Line');
set(h, 'LineWidth' , 1)