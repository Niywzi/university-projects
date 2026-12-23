clc
clear
close all
s = tf ('s');
z=4;
p=2;
sys = (s+z)/(s+p);
bode(sys);