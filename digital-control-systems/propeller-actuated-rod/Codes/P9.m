clc;
clear;
close all;

% System parameters
Ra = 2.74;
La = 7.24e-5;
Ke = 3.06e-3;
Kt = 3.06e-3;
J = 2.86e-8;
b = 1.02e-7;
m = 0.06;
mp = 0.0161;
g = 9.81;
kf = 1.97e-6;
Lbar = 0.25;
I = m*Lbar^2/3;

% Equilibrium point
theta_e = pi/2;
omega_e = sqrt(mp*g/kf);

% Continuous-time state-space matrices
a21 = -mp*g*Lbar*cos(theta_e)/I;
a24 = 2*Lbar*kf*omega_e/I;

if abs(a21) < 1e-12
    a21 = 0;
end

A = [0 1 0 0;
     a21 0 0 a24;
     0 0 -Ra/La -Ke/La;
     0 0 Kt/J -b/J];

B = [0;
     0;
     1/La;
     0];

C = [1 0 0 0];

D = 0;

% Continuous-time system
continuous_system = ss(A,B,C,D);

% Sample time
T = 0.01;
sampling_frequency = 1/T;

% ZOH discretization
discrete_system = c2d(continuous_system,T,'zoh');

% Discrete-time state-space matrices
[G,H,C,D] = ssdata(discrete_system);

% Controllability matrix
Mc = [H G*H G^2*H G^3*H];

% Observability matrix
Mo = [C;
      C*G;
      C*G^2;
      C*G^3];

% Display results
format short g

fprintf('Sample time T = %.4f s\n',T);
fprintf('Sampling frequency = %.2f Hz\n\n',sampling_frequency);

disp('Continuous-time matrix A:')
disp(A)

disp('Continuous-time matrix B:')
disp(B)

disp('Discrete-time matrix G:')
disp(G)

disp('Discrete-time matrix H:')
disp(H)

disp('Output matrix C:')
disp(C)

disp('Direct transmission matrix D:')
disp(D)

disp('Controllability matrix Mc =')
disp(Mc)

fprintf('rank(Mc) = %d\n\n',rank(Mc));

disp('Observability matrix Mo =')
disp(Mo)

fprintf('rank(Mo) = %d\n\n',rank(Mo));
