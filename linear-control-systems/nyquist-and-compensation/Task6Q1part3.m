clc;
clear;
close all;

s = tf('s');
sys = (5/8*s)/(s^2 + 5/8*s + 0.5);

subplot(2,2,[1 3]); margin(sys); grid on;
subplot(2,2,2); nyquist(sys);
subplot(2,2,4); rlocus(sys);
