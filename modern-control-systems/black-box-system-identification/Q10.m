%Q10
clc;
% Augmented system with integral state q = ∫(r - y)dt
% y = Cc*x + Dc*u

n = size(Ac,1);

A_bar = [Ac, zeros(n,1); -Cc, 0]

B_bar = [Bc; 0];
fprintf('B_aug =\n');
fprintf('%.4f\n', B_bar);

% R is the matric that is multiplyed at r
R_bar = [zeros(n,1); 1]

C_bar = [Cc, 0]

D_bar = Dc

% Controllability of Augmented system (A_bar, B_bar)

Co = ctrb(A_bar, B_bar);
rCo = rank(Co);
nbar = size(A_bar,1);

% State feedback with integral u = -Kx*x - Kq*q

n = size(Ac,1);

A_bar = [Ac, zeros(n,1); -Cc, 0];
B_bar = [Bc; 0];

% Desired close loop poles
p = [-3 -4 -5 -6 -7];

K_bar = place(A_bar, B_bar, p);

Kx = K_bar(1:n)
Kq = K_bar(n+1)



