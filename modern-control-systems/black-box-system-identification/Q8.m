% Q8

clc;

% Slow close loop poles in [-3 , -1]
p_des = [-1.0  -1.5  -2.0  -2.5];

% Controler  K for u = -Kx + r
K_slow = place(Ac,Bc,p_des);

% Show K 
K4 = round(K_slow,4);

fprintf('K =\n');
for i = 1:size(K4,1)
    for j = 1:size(K4,2)
        fprintf('%18.4f', K4(i,j));
    end
    fprintf('\n');
end

% Close loop poles
Acl_slow = Ac - Bc*K_slow;
p_cl = eig(Acl_slow);

fprintf('Close loop poles =\n');
for k = 1:length(p_cl)
    fprintf('%.4f %+.4fi\n', real(p_cl(k)), imag(p_cl(k)));
end

% Fast close loop poles in [-8 , -5]
p_des = [-5.0  -6.0  -7.0  -8.0];

% Controller K for u = -Kx + r
K_fast = place(Ac,Bc,p_des);

% Show K
K4 = round(K_fast,4);

fprintf('K =\n');
for i = 1:size(K4,1)
    for j = 1:size(K4,2)
        fprintf('%18.4f', K4(i,j));
    end
    fprintf('\n');
end

% Close loop poles
Acl_fast = Ac - Bc*K_fast;
p_cl = eig(Acl_fast);

fprintf('Close loop poles =\n');
for k = 1:length(p_cl)
    fprintf('%.4f %+.4fi\n', real(p_cl(k)), imag(p_cl(k)));
end

