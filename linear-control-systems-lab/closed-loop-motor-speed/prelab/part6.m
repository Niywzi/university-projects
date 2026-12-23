clc
clear
close all
s = tf ('s');
z=2;
p=4;
sys = (s+z)/(s+p);
bode(sys);