clc;
clear;
close all;

tspan=[0 100];
x0=[1 1];
[t,x]=ode45(@SIRmodel,tspan,x0);

plot(t, x(:, 2));
xlabel('Time(s)');
ylabel('Infected(n)');
title('Response to Step Input');
grid on;

function dxdt = SIRmodel(t,x)
    a=0.05; b=0.8; u=10;
    dxdt = [u - (a)*x(1)*x(2) ; (a)*x(1)*x(2) - (b)*x(2)];
end