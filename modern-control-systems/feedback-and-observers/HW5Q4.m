close all;
clc;
A = [0 1 0 0;
    -0.3780 0 7.0147 0.0343;
     0 0 0 1;
    18.9001 0 -0.3797 -1.7133];

B = [0; -0.0699; 0; 3.4965];
C = [1 0 0 0;
     0 0 1 0];
D = zeros(2,1);
%Q1
eig_A = eig(A);

%Q2
rank_C = rank(ctrb(A,B));
rank_O = rank(obsv(A,C));

%Q3
Phi = @(t) expm(Amin*t);

%Q4
sys = ss(A,B,C,D);

G = tf(sys);

[num,den] = tfdata(G,'v');
for i = 1:size(num,1)
    num{i}(abs(num{i})<1e-4) = 0;
    den{i}(abs(den{i})<1e-4) = 0;
end
G = tf(num,den);

p = pole(sys);
z = tzero(sys);

%Q5
% In simulink

%Q6

p_slow = [-1 -1.5 -2 -2.5];
p_fast = [-4 -5 -6 -7];

K_slow = place(A,B,p_slow)
K_fast = place(A,B,p_fast)

%Q7
% In simulink

%Q8
n = size(A,1);
c_size = size(C,1);
A_bar = [A, zeros(n,2); -C, zeros(c_size,2)];

B_bar = [B; 0; 0];

% R is the matric that is multiplyed at r
R_bar = [zeros(n,1); 1];

C_bar = [C, zeros(c_size,1)];

D_bar = D;


% Controllability of Augmented system (A_bar, B_bar)

Co = ctrb(A_bar, B_bar);
rCo = rank(Co);
nbar = size(A_bar,1);


n = size(A,1);
c_size = size(C,1);

C1 = C(1,:);

A_bar = [A zeros(n,1); -C1 0];
B_bar = [B; 0];

R_bar = [zeros(n,1); 1];

C_bar = [C zeros(c_size,1)];
D_bar = D;

Co = ctrb(A_bar,B_bar);
rCo = rank(Co);
nbar = size(A_bar,1);

% Q9

% Full-order observer
p_obs = [ -4 -6 -8 -10];  

% Observability of (A, C) is the equivalent of Controllability (A^T, C^T)
L = place(A', C', p_obs)'

% Close loop system with feedback u = -K*xhat

A_LC =  A - L*C


% Q10 


% Method:
%   z = T x
%   z_dot = F z + T B u + L y
%   x_hat = [C; T]^{-1} * [y; z]

n = size(A,1);
l = size(C,1);
% Reduced order observer dimension is m = n-l = 2
m = n - l;                    

% 1) Choose an stable F (m x m) 
% Choose m poles manually (poles should not be same as A)
pF =[-7 -8];
F = diag(pF);

% 2) Choose L (m x l) such that (F,L) is controllable
L_obs= [1 0; 0 1;];
ctrb_of_FL = ctrb(F,L_obs);
if rank(ctrb_of_FL) == m
    disp("L is chosen  such that (F,L) is controllable.")
end
% 3) Solve for T from:  T*A - F*T = L*C
%  sylvester(A,B,C) solves A*X + X*B = C
T = sylvester(-F, A, L_obs*C)

% 4) Build P = [C; T] and check if its invertible

P = [C; T];
if rank(P) < n
    disp("This L doesnt work.")
end
P_inv= inv(P);
