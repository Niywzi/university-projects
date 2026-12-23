clc; 
close all;
num = [3 1.5 -1];
den = [1 0.2 0.05];
u = [1 zeros(1,3)];
y = filter (num, den, u)
stem(y)