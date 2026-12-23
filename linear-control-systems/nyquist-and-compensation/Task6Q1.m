clc;
clear;
close all;

s = tf('s');
sys = (5/8*s)/(s^2 + 5/8*s + 0.5);

subplot(1,2,1); margin(sys); grid on;
subplot(1,2,2); nyquist(sys);