% Q12 
clc;

% Method:
%   z = T x
%   z_dot = F z + T B u + L y
%   x_hat = [C; T]^{-1} * [y; z]

n = size(Ac,1);
l = size(Cc,1);
% Reduced order observer dimension is m = n-l = 3
m = n - l;                    

% 1) Choose an stable F (m x m) 
% Choose m poles manually (poles should not be same as Ac)
pF =[-11 -12 -13];
F = diag(pF);

% 2) Choose L (m x l) such that (F,L) is controllable
L_obs= [1; 1; 1;];
ctrb_of_FL = ctrb(F,L_obs);
if rank(ctrb_of_FL) == m
    disp("L is chosen  such that (F,L) is controllable.")
end
% 3) Solve for T from:  T*A - F*T = L*C
%  sylvester(A,B,C) solves A*X + X*B = C
T = sylvester(-F, Ac, L_obs*Cc)

% 4) Build P = [C; T] and check if its invertible

P = [Cc; T];
if rank(P) < n
    disp("This L doesnt work.")
end
P_inv= inv(P);



