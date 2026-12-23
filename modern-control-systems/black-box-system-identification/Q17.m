% Q17

clc;

% Ac: 4x4 matric
% Polynominal = det(sI-A)

format short g
syms s

Acs = sym(Ac,'f');
det_poly = expand(det(s*eye(4) - Acs));

p = sym2poly(det_poly);
p = double(vpa(p, 12));

a1 = p(2); a2 = p(3); a3 = p(4); a4 = p(5);

disp('a1 a2 a3 a4 =')
disp([a1 a2 a3 a4])

fprintf('det(sI - Ac) = s^4 + %.6g s^3 + %.6g s^2 + %.6g s + %.6g\n', a1, a2, a3, a4);

% Finding Tc for transformation to Canonical form 

A = Ac; 
B = Bc; 

A_canon = [0 1 0 0;
      0 0 1 0;
      0 0 0 1;
     -a4 -a3 -a2 -a1];

B_canon = [0;0;0;1];

C_  = [B A*B A^2*B A^3*B];
C_canon = [B_canon A_canon*B_canon A_canon^2*B_canon A_canon^3*B_canon];

Tc = C_*inv(C_canon);

% Transforming to Canonical form

Abar = inv(Tc) * A * Tc;
Bbar = inv(Tc) * B;
Cbar = Cc * Tc

% Making sure that Abar is the same as to A_canon
norm(Abar - A_canon)

Tc   = round(Tc, 6);
Abar = round(Abar, 6);
Bbar = round(Bbar, 6);
Cbar = round(Cbar, 6);




% Confirming using canon Matlab
sys = ss(A, B, Cc, 0);

% companion makes it canonical controllable 
[sys_can, Tm] = canon(sys, 'companion');

A_can = sys_can.A

% Calculating norm  using Frobenius
errA = norm(Abar' - A_can, 'fro')








