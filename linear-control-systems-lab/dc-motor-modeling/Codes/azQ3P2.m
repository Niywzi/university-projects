clc;
clear;
close all;

sym x;
tspan = 0 : 0.01 : 5;
x0 = [0; 0; 0];

[t, x] = ode45(@odefun, tspan, x0);

plot(t, x(:,1), 'linewidth', 2)
xlabel('Time(sec)', 'Interpreter','Latex');
title('Armature Current', 'Interpreter','Latex');
grid on

figure
plot(t, x(:,2), 'linewidth', 2)
xlabel('Time(sec)', 'Interpreter','Latex');
title('Motor Speed', 'Interpreter','Latex');
grid on

figure
plot(t, x(:,3), 'linewidth', 2)
xlabel('Time(sec)', 'Interpreter','Latex');
title('Motor Position', 'Interpreter','Latex');
grid on

function dxdt = odefun(~, x)
    J = 3.2284 * (10 ^ -5);
    B = 3.5077 * (10 ^ -6);
    K = 0.0274;
    R_a = 4;
    L_a = 2.75 * (10 ^ -6);
    V_a = 1;

    dxdt = zeros(3, 1);
    dxdt(1) = (1 / L_a) * (-R_a * x(1) + V_a - K * x(2));
    dxdt(2) = (1 / J) * (K * x(1) - B * x(2));
    dxdt(3) = x(2);
end