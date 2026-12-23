% Q15
clc;
% Define Lyapunov function V(x) = x' P x
% Define vector
x = sym('x', [n 1], 'real'); 
 % Lyapunov function 
V = simplify(x.'*P_lyap*x);       

disp('V(x) = ');
pretty(V);
disp(vpa(V,4));


% Plot V(x(t)) = x(t)' P x(t)

Q = eye(n);
P = lyap(A', Q);

% Any initial condition
x0 = [-3; 2; 1; -1];

% Simulation time
tspan = [0 10];

% State equation
dyn = @(t,x) A*x;

% Simulate
[t, X] = ode45(dyn, tspan, x0);

% Compute V(t) = x(t)' P x(t)
V = zeros(length(t),1);
for k = 1:length(t)
    xk = X(k,:).';
    V(k) = xk.'*P*xk;
end

% Plot V(t)
figure;
plot(t, V, 'LineWidth', 1.5);
grid on;
xlabel('t (s)');
ylabel('V(x(t)) = x^T P x');
legend('V(x(t))','Location','best');
title('Lyapunov Function');

% Check if its monotonically non increasing (should be <= 0)
dV = diff(V);
disp(['max(diff(V)) = ', num2str(max(dV))]);
