clc;
clear;
close all;

s = tf('s');
sys = 1/(s^2*(s^2 + 2));
Gcl = 1 /((s^2*(s^2 + 2)) + 1); 
%subplot(2,2,[1 3]); margin(sys); grid on;
subplot(1,2,1); step(Gcl);
subplot(1,2,2); nyqlog(sys);