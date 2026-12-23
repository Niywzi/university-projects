clc;
clear;
close all

syms t
A = sym([ 0 1 0;
          25 0 -10;
          0 0 -100 ]);
C = [1, 0, 0];
phi = expm(A * t);
phi

x0 = [1; 0; 1];
xt = phi * x0;
y = C * xt;
T =linspace(0, 0.05,1000);
xt1 = double(subs(xt(1), t, T));
xt2 = double(subs(xt(2), t, T));
xt3 = double(subs(xt(3), t, T));
y_num   = double(subs(y, t, T));

figure; 
subplot(3, 1, 1);
plot(T, xt1,'r'); 
grid on; 
ylabel('x_1(t)');
title('State Response with expm');

subplot(3, 1, 2); 
plot(T, xt2,'b'); 
grid on; 
ylabel('x_2(t)');

subplot(3, 1, 3); 
plot(T, xt3,'g'); 
grid on; 
ylabel('x_3(t)'); 
xlabel('Time (s)');

figure; 
plot(T, y_num,'r');     
grid on; 
title('Output Response with expm');
ylabel('y(t)'); 
xlabel('Time (s)');






