clc
clear
close all
s = tf ('s');
kp = 2;
ki = 1;
kd = 1;
sys = (kp+ki/s+kd*s);
bode(sys);