% Q7
clc;
% Phi(t) using eigen value and eigen vector decomposition
% Phi(t) = e^(Ac*t) = Q e^Jt Q^-1
syms t;
%t0 = 1;
[Q,D] = eig(Ac);
%Qinv= inv(Q);

Phi1 = Q*diag(exp(diag(D)*t))/Q;
disp('Phi(t)[QJ^kQ^-1] =');
disp(vpa(simplify(Phi1),4));
%disp(round(Phi1,4));

% Phi(t) using laplas transform
% Phi(t) = e^(Ac*t) = L^-1{[sI-A]^-1}
syms s t
A = sym(Ac);

R = inv(s*eye(size(A)) - A);

Phi2 = sym(zeros(size(A)));
for i = 1:size(A,1)
    for j = 1:size(A,2)
        Phi2(i,j) = ilaplace(R(i,j), s, t);
    end
end

disp('Phi(t)L^-1{[sI-A]^-1} =');
disp(vpa(simplify(Phi2),4));
%disp(round(Phi1,4));

% G(s) = C*(sI-A)^-1*B + D
syms s

A = sym(Ac);
B = sym(Bc);
C = sym(Cc);
D = sym(Dc);
% eye(size(A)) builds I matric for the sI part
G = simplify(C*inv(s*eye(size(A)) - A)*B + D);

disp('G(s) =');
disp(G);

% G(s) aproximatly
G2 = vpa(G,4);
disp('G(s) approx =');
disp(G2);
 
% Poles and zeros from N(s)/D(s)
[num, den] = numden(G);
num = expand(num);
den = expand(den);

num_coeff = sym2poly(num);
den_coeff = sym2poly(den);

z = roots(num_coeff);
p = roots(den_coeff);

fprintf('Poles =\n');
for k = 1:length(p)
    fprintf('%.4f %+.4fi\n', real(p(k)), imag(p(k)));
end

fprintf('Zeros =\n');
for k = 1:length(z)
    fprintf('%.4f %+.4fi\n', real(z(k)), imag(z(k)));
end

% Build transfer function with tf
clear tf ss
sysc = ss(Ac , Bc , Cc , Dc);
G_tf = tf(sysc);

% Poles and zeros using matlab commands
p_tf = pole(G_tf);
z_tf = zero(G_tf);
 
fprintf('\nPoles (using pole) =\n');
for k = 1:length(p_tf)
    fprintf('%.4f %+.4fi\n', real(p_tf(k)), imag(p_tf(k)));
end

fprintf('\nZeros (using zero) =\n');
for k = 1:length(z_tf)
    fprintf('%.4f %+.4fi\n', real(z_tf(k)), imag(z_tf(k)));
end


