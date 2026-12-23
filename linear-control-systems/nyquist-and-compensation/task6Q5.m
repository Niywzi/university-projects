clc;
clear;
close all;

s = tf('s');
sys = ((5/8)*s)/(s^2 + 5/8*s + 0.5);
SScontrol = (79.2)/s;
%sys = ((5/8)*79.2)/(s^2 + 5/8*s + 0.5+(5/8)*79.2);
Gcontroll = (79.2*(1+0.278*s))/(s*(1+0.0197*s));
%rlocus(sys);
%step(sys);
margin(sys);
