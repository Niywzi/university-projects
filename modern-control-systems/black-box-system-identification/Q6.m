% Q6
clc;
% Confirm minimality using minreal
sysc = ss(Ac , Bc , Cc , Dc);

n = size(Ac,1);

sysc_min = minreal(sysc);

[Ac_min , Bc_min , Cc_min , Dc_min] = ssdata(sysc_min);
n_minreal = size(Ac_min,1);

fprintf('n system = %d\n', n);
fprintf('n minreal = %d\n', n_minreal);

