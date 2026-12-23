clc
clear
close all
s = tf ('s');
k = 2;
sys = (k*1.1)/(1+0.2*s);
bode(sys);
