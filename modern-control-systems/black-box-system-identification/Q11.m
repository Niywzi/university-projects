% Q11
clc;
% Full-order observer
% Choose observer poles (4 poles) choosing them 4 times faster than controller with slow poles 
% slow poles were [-1 -1.5 -2 -2.5] 
p_obs = [ -4 -6 -8 -10];  

% Observability of (A, C) is the equivalent of Controllability (A^T, C^T)
L = place(Ac', Cc', p_obs)'

% (Optional) Observer state-space matrices for simulation
A_obs = Ac - L*Cc;
B_obs = [B, L];            % inputs: [u ; y]
C_obs = eye(n);
D_obs = zeros(n, size(B_obs,2));



% Close loop system with feedback u = -K*xhat

A_LC =  Ac - L*Cc