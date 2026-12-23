%Q5
clc;

% Controllability matrix C = [B AB A^2B A^3B]
C_con = [Bc , (Ac^1)*Bc , (Ac^2)*Bc , (Ac^3)*Bc];
C_con4 = round(C_con,4);
fprintf('C =\n');
for i = 1:size(C_con4,1)
    fprintf('%12.4f %12.4f %18.4f %18.4f\n', C_con4(i,1), C_con4(i,2), C_con4(i,3), C_con4(i,4));
end

% Observability matrix O = [C; CA; CA^2; CA^3] and print with 4 digits
O_obs = [Cc_new ; Cc_new*Ac ; Cc_new*(Ac^2) ; Cc_new*(Ac^3)];
O_obs4 = round(O_obs,4);

fprintf('O =\n');
for i = 1:size(O_obs4,1)
    for j = 1:size(O_obs4,2)
        fprintf('%18.4f', O_obs4(i,j));
    end
    fprintf('\n');
end

% Determinant of controllability and observability matrices
det_C = det(C_con);
det_O = det(O_obs);

fprintf('det(C) = %.6e\n', det_C);
fprintf('det(O) = %.6e\n', det_O);


% Results using ctrb, obsv and rank
n = size(Ac,1);
fprintf('n = %d\n', n);
C1 = ctrb(Ac,Bc);
O1 = obsv(Ac,Cc_new);

fprintf('rank(C) = %d\n', rank(C1));
fprintf('rank(O) = %d\n', rank(O1));






