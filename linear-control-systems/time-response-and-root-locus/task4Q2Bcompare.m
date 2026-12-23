clc;
clear;
close all;

%part 1
out = sim('task4Q1simulink');
figure;
subplot(2,1,1);
plot(out.task3.time, out.task3.Data);
xlabel('Time (s)');
ylabel('Infected(n)');
title('Simulink');
grid on;

%part 2
tspan=[0 100];
x0=[1 1];
[t,x]=ode45(@SIRmodel,tspan,x0);
subplot(2,1,2);
plot(t, x(:, 2));
xlabel('Time(s)');
ylabel('Infected(n)');
title('ode45');
grid on;

function dxdt = SIRmodel(t,x)
    a=0.05; b=0.8; u=10;
    dxdt = [u - (a)*x(1)*x(2) ; (a)*x(1)*x(2) - (b)*x(2)];
end