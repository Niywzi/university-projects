% Q14
clc;

A = Ac;
n = size(A,1);

Q = eye(4);
%Q = ones(4) + 2*eye(4);
eig_Q= eig(Q);

% Solving linear equations
% building matrix P with what we know about it
P = sym('p', [n n], 'real');
% This is our equation
eq = A.'*P + P*A + Q;           

vec_P = P(:);
% Solving for P
sol = solve(eq(:) == 0, vec_P);

% Making P back into a matric
Psol = double(reshape(struct2array(sol), n, n));


eigP = eig(Psol);

disp('P (actual calculation):');
disp(Psol);
disp('eig(P)(actual calculation):');
disp(eigP);

% Confirming my results with lyap
% Solve Lyapunov equation:
%   A'*P + P*A = -Q
P_lyap = lyap(A', Q)


% Basic checks
eigA = eig(A);
eigP_lyap = eig(P_lyap);

disp('eig(A):');
disp(eigA);

disp('eig(P)(using lyap):');
disp(eigP_lyap);
