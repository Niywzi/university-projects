% Q18
clc;
% We have a1 to a4 from Q17
A_canonO = [0 0 0 -a4;
         1 0 0 -a3;
         0 1 0 -a2;
         0 0 1 -a1];

C_canonO = [1 0 0 0];

O_  = obsv(Ac, Cc);
O_canon = obsv(A_canonO, C_canonO);

To = inv(O_) * O_canon

% doing the transformation
Abar_o = inv(To) * Ac * To;
Bbar_o = inv(To) * Bc;
Cbar_o = Cc * To;
% rounding to see actual zeros
Abar_o = round(Abar_o, 6);
Bbar_o = round(Bbar_o, 6);
Cbar_o = round(Cbar_o, 6);

% calculating norm
norm(Abar_o - A_canonO)

% We want to prove Ac' = Ao
% Ac = Abar & Ao = Abar_o
norm(Abar_o-Abar')


