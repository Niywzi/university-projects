clc;
clear;
close all;
A = [0, 1, 0; 
     25, 0, -10; 
     0, 0, -100];
B = [0; 0; 100];
C = [1, 0, 0];
D = 0;

x0 = [1; 0; 1]; 
t = 0:0.0001:0.05;

M = 1; R = 1; L = 0.01; K = 1; g = 10;

sys_ss = ss(A, B, C, D);
[y_l, T, x_l] = initial(sys_ss, x0, t);

u_fun = @(t) 0;

f_nl = @(t,x)[x(2);
    g - (K/M)*(x(3)^2 / x(1));
    (-R*x(3) + u_fun(t))/L
];

[T_NL, x_nl_temp] = ode45(f_nl, [t(1) t(end)], x0);
x_nl = x_nl_temp.';          
y_nl = x_nl(1,:);

figure(1);
plot(T, y_l,'r'); 
hold on;
plot(T_NL, y_nl, '--');
grid on; 
xlabel('Time (s)'); 
ylabel('y(t)');
legend('Linear','Nonlinear', 'Location','best');
title('Comparison of Linear vs Nonlinear Output');

figure(2);
hold on; 
grid on;

plot(T, x_l(:, 1), 'r');
plot(T, x_l(:, 2), 'b');
plot(T, x_l(:, 3), 'g');

plot(T_NL, x_nl(1,:), 'r--');
plot(T_NL, x_nl(2,:), 'b--');
plot(T_NL, x_nl(3,:), 'g--');

xlabel('Time (s)');
title('Linear vs. Nonlinear – All States');
legend({'x_1 linear','x_2 linear','x_3 linear', 'x_1 nonlinear','x_2 nonlinear','x_3 nonlinear'},'Location','best');