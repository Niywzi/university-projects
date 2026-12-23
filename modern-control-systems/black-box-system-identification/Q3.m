%Q3
clc;
% Displaying system matrices
disp('Ac ='); disp(Ac_rnd);
%disp('Bc ='); disp(Bc_rnd);
fprintf('Bc =\n');
fprintf('%.4f\n', Bc_rnd);
Cc_new = Cc*0.01;
disp('Cc ='); disp(Cc_new);
disp('Dc ='); disp(Dc_rnd);
