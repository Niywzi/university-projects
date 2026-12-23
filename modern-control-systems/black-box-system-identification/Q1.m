% Q1
%% You should blackboxsystem.slx first and then run this code
clc;
% Get output y and t from Simulink result out.y
y = out.y(:);
t = out.tout(:);

% Sampling time Ts=0.01
Ts = 0.01;

% h = sampled impulse response ( Markov parameters )
h = y;
N = length(h);

% Choose Hankel size L (L >= 2*n)&(2L-1<=501)
L = 200;

% Build Hankel matrix H
H = zeros(L, L);
for i = 1:L
    for j = 1:L
        H(i,j) = h(i + j - 1);
    end
end

% SVD of Hankel matrix
[U,S,V] = svd(H);

% Singular values
sing = diag(S);

% System order from singular values
n = 4;

% Reduced matrices
Un = U(:,1:n);
Sn = S(1:n,1:n);
Vn = V(:,1:n);

% Observability and controllability matrices
O = Un*sqrt(Sn);
C = sqrt(Sn)*Vn';

% Extract Cd and Bd
    % C is the first row of Observability matric
Cd = O(1,:);
    % B is the first column of controllability matric
Bd = C(:,1);

% Build shifted Hankel matrix Hs
Hp = zeros(L, L);
for i = 1:L
    for j = 1:L
        Hp(i,j) = h(i + j);
    end
end

% Compute Ad
Ad = inv(sqrt(Sn))*Un'*Hp*Vn*inv(sqrt(Sn));

% Dd is zero
Dd = 0;

% Show results
disp('Ad ='); disp(Ad);
disp('Bd ='); disp(Bd);
disp('Cd ='); disp(Cd);
disp('Dd ='); disp(Dd);

% continuous-time 
sysd = ss(Ad , Bd , Cd , 0, Ts);
sysc = d2c(sysd , 'zoh');
[Ac , Bc , Cc , Dc] = ssdata (sysc);


% Report matrices with 4 digits
Ac_rnd = round(Ac,4);
Bc_rnd = round(Bc,4);
Cc_rnd = round(Cc,4);
Dc_rnd = round(Dc,4);

disp('Ac ='); disp(Ac_rnd);
%disp('Bc ='); disp(Bc_rnd);
fprintf('Bc =\n');
fprintf('%.4f\n', Bc_rnd);
disp('Cc ='); disp(Cc_rnd);
disp('Dc ='); disp(Dc_rnd);







