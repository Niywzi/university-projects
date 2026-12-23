clc
clear
close all
s = tf ('s');
kp = 2;
kd = 1;
sys = (kp+kd*s);
bode(sys);