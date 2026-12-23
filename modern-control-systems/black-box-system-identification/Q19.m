% Q19
clc
format short g

A_sym = sym(Ac,'f');
% Making Jordan block and Tj which is the transform
[Tj, J] = jordan(A_sym);

Tj = round(Tj,4)
J = round(J,4)

% Transforming to J format
norm(inv(Tj)*A_sym*Tj - J)
Aj=inv(Tj)*A_sym*Tj;
Bj = inv(Tj) * sym(Bc,'f');
Cj = sym(Cc,'f') * Tj;
clc
Aj = round(Aj,2)
Bj = round(Bj,5)
Cj = round(Cj,5)


syms z1 z2 z3 z4 u
z = [z1; z2; z3; z4];

zdot = Aj*z + Bj*u;

disp(['z1dot = ' char(zdot(1))])
disp(['z2dot = ' char(zdot(2))])
disp(['z3dot = ' char(zdot(3))])
disp(['z4dot = ' char(zdot(4))])


n = size(Ac,1);
eig_Ac = eig(Ac);

for i = 1:length(eig_Ac)
    l = eig_Ac(i);
    fprintf('eigen value=%.6g  C:%d  O:%d\n', l, ...
        rank([Ac-l*eye(n) Bc]), rank([Ac-l*eye(n); Cc]))
end

