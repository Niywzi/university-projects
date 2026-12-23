clc; 
close all;
num = [1 2];
den = [1 -2 1];
u = [1 zeros(1,14)];
y = filter (num, den, u)
stem(y);