clc;
clear;
close all;
s = tf('s');
G1=2/(s^2+16);
t=0:0.01:10;
u=3*(sin(5*t));
lsim(G1,u,t);
