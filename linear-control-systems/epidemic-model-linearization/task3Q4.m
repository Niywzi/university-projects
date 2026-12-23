clc;
clear;
close all;

%part 1
tspan=[0 100];
x0=[0 0];
[t,x]=ode45(@SIRmodel,tspan,x0);
figure;
subplot(3,1,1);
plot(t, x(:,2));
xlabel('Time(s)');
ylabel('Infected(n)');
title('ode45');
grid on;

%part 2
a=0.05; b=0.8;
A = [-10*a/b -b; 10*a/b 0];
B = [10; 0];
C = [10*a/b 0];
D = 0;
tspan = 0 : 0.01 : 100;
sys = ss(A, B, C, D);
[y,x,t] = step(sys, tspan);
subplot(3,1,2);
plot(x,t);
xlabel('Time(s)');
ylabel('Infected(n)');
title('Step Function');
legend('x_1','x_2');
grid on;

%part 3
out = sim('simulinkInfected');
subplot(3,1,3);
plot(out.infected.time, out.infected.Data);
xlabel('Time (s)');
ylabel('Infected(n)');
title('Simulink');
grid on;

function dxdt = SIRmodel(t,x)
    a=0.05; b=0.8; u=10;
    dxdt = [(-10*a/b)*x(1) - b*x(2) + u ; (10*a/b)*x(1)];
end

