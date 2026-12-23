clc;
clear;
close all;
s = tf('s');
Ge = 0.33 / (0.2 * s + 1);

step(Ge);
grid on
stepinfo(Ge)