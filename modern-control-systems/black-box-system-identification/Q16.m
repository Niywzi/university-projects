% Q16
clc;
% Acl = A - BK for K with fast loops
Acl_fast = Ac - Bc*K_fast;
Q = eye(size(Acl_fast,1));

Pcl = lyap(Acl_fast', Q);

eigAcl = eig(Acl_fast);
eigPcl = eig(Pcl);

disp('Acl ='); disp(Acl_fast);
disp('eig(Acl) ='); disp(eigAcl);
disp('Pcl ='); disp(Pcl);
disp('eig(Pcl) ='); disp(eigPcl);


% Comparing closed and open loop
A = Ac;
B = Bc;
n = size(A,1);

Acl = A - B*K_fast;

Q = eye(n);

P   = lyap(A',   Q);

Pcl = lyap(Acl', Q);

tspan = [0 10];
x0 = ones(n,1);

[t1, x1] = ode45(@(t,x) A*x,   tspan, x0);
[t2, x2] = ode45(@(t,x) Acl*x, tspan, x0);

V_open = sum((x1*P).*x1, 2);
V_cl   = sum((x2*Pcl).*x2, 2);

figure;
plot(t1, V_open, 'LineWidth', 1.5); hold on;
plot(t2, V_cl,   'LineWidth', 1.5);
grid on;
xlabel('Time (s)');
ylabel('V(x(t))');
legend('Open loop: V(x)=x^T P x', 'Closed loop: V_{cl}(x)=x^T P_{cl} x', 'Location','best');

dVcl = diff(V_cl)./diff(t2);
fprintf('max(dVcl) = %.3e\n', max(dVcl));
