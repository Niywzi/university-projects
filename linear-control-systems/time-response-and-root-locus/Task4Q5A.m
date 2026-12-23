clc;
clear;
close all;

num = [0.5/0.8 0]; 
den = [1 0.5/0.8 0.5]; 
K_values = linspace(-10,10,1000); 
RM = [];
for K = K_values
    A = den + K * [zeros(1, length(den) - length(num)), num];
    RM = [RM, roots(A)];
end

figure;
hold on;

for i = 1:size(RM, 1) 
    plot(real(RM(i, :)), imag(RM(i, :)), 'b-');
end

xlabel('Real');
ylabel('Imaginary');
title('Roots');
grid on;
hold off;