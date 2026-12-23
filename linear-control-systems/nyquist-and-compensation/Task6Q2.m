clc; clear; close all;
s = tf('s');
sys = 1/(s^2 + 1);
subplot(1,2,1); bode(sys); grid on;
subplot(1,2,2); nyqlog(sys);