clc;
clear;
close all;

s = tf('s');
sys = 1/(s^2*(s^2 + 2));

%subplot(2,2,[1 3]); margin(sys); grid on;
%nyquist(sys);
nyqlog(sys);