clc;
clear;
close all;
%part 1
tspan=[0 100];
x0=[1 1];
[t,x]=ode45(@SIRmodel1,tspan,x0);
figure;
subplot(2,1,1);
plot(t, x(:,2));
xlabel('Time(s)');
ylabel('Infected(n)');
title('task 4 Nonlinear');
grid on;
%part 2
tspan=[0 100];
x0=[1 1];
[t,x]=ode45(@SIRmodel2,tspan,x0);
subplot(2,1,2);
plot(t, x(:, 2));
xlabel('Time(s)');
ylabel('Infected(n)');
title('task 3 linear');
grid on;
function dxdt = SIRmodel2(t,x)
    a=0.05; b=0.8; u=10;
    dxdt = [(-10*a/b)*x(1) - b*x(2) + u ; (10*a/b)*x(1)];
end
function dxdt = SIRmodel1(t,x)
    a=0.05; b=0.8; u=10;
    dxdt = [u - (a)*x(1)*x(2) ; (a)*x(1)*x(2) - (b)*x(2)];
end
