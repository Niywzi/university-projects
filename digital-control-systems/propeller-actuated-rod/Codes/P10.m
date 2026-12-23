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

% Continuous-time model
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

% Discrete-time model
T = 0.01;

continuous_system = ss(A,B,C,D);
discrete_system = c2d(continuous_system,T,'zoh');

[G,H,C,D] = ssdata(discrete_system);

% Controllability matrix
number_of_states = size(G,1);
M = [H G*H G^2*H G^3*H];

% Desired deadbeat poles
desired_poles = zeros(1,number_of_states);
desired_polynomial = poly(desired_poles);
phi_G = polyvalm(desired_polynomial,G);

% Ackermann formula
last_row = zeros(1,number_of_states);
last_row(end) = 1;

K = (last_row/M)*phi_G;

% Closed-loop system
G_bar = G-H*K;
closed_loop_poles = eig(G_bar);
closed_loop_polynomial = poly(G_bar);

% Deadbeat verification
G_bar_power4 = G_bar^number_of_states;
deadbeat_error = norm(G_bar_power4,2);

% Rounded results for display
closed_loop_poles_disp = closed_loop_poles;
closed_loop_poles_disp(abs(closed_loop_poles_disp) < 1e-3) = 0;

closed_loop_polynomial_disp = closed_loop_polynomial;
closed_loop_polynomial_disp(abs(closed_loop_polynomial_disp) < 1e-10) = 0;

G_bar_power4_disp = G_bar_power4;
G_bar_power4_disp(abs(G_bar_power4_disp) < 1e-9) = 0;

% Display results
disp('State-feedback gain K:')
disp(K)

disp('Closed-loop matrix G_bar = G-HK:')
disp(G_bar)

disp('Closed-loop poles:')
disp(closed_loop_poles)

disp('Closed-loop poles after rounding:')
disp(closed_loop_poles_disp)

disp('Closed-loop characteristic polynomial:')
disp(closed_loop_polynomial_disp)

disp('G_bar^4:')
disp(G_bar_power4)

disp('G_bar^4 after rounding:')
disp(G_bar_power4_disp)

fprintf('norm(G_bar^4,2) = %.8e\n',deadbeat_error);