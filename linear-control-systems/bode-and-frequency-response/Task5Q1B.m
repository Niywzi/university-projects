clc;
clear;
close all;

num = [5/8 0];
den = [1, 5/8, 0.5]; 

w = logspace(-2, 2, 1000);

Gjw_Matrix = zeros(size(w));

for i = 1:length(w)
    s = 1 * j * w(i); 
    Gjw_Matrix(i) = polyval(num, s) / polyval(den, s); 
end

magnitude = abs(Gjw_Matrix);         
phase = angle(Gjw_Matrix) * (180 / pi); 

figure;

subplot(2, 1, 1);
semilogx(w, 20 * log10(magnitude));
grid on;
xlabel('Frequency(log(w))');
ylabel('Magnitude(dB)');
title('Magnitude Diagram');

subplot(2, 1, 2);
semilogx(w, phase);
grid on;
xlabel('Frequency(log(w))');
ylabel('Phase');
title('Phase Diagram');