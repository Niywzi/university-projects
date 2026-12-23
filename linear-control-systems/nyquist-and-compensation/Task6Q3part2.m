clc;
clear;
close all;

s = tf('s');
%sys = 1/(s^2*(s^2 + 2));
Gcl = 1 /((s^2*(s^2 + 2)) + 1); 
step(Gcl);