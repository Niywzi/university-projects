% Q2
clc;
close all;
clear;
% Part A
% Load data
Data = readtable('data_A.csv'); 
x =  Data{:,1};
y =  Data{:,2};

degrees = [1 3 9];
x_ls = linspace(min(x), max(x), 200)';
figure; hold on;
plot(x, y, 'o', 'MarkerFaceColor','y');

for d = degrees
    Phi = zeros(length(x), d+1);
    for i=1:d+1
        Phi(:, i) = x.^(i-1);
    end
    
    % LS
    teta = (Phi' * Phi)^-1 * Phi' * y;
    
    Phi_plot = zeros(length(x_ls), d+1);
    for i=1:d+1
        Phi_plot(:, i) = x_ls.^(i-1);
    end
    y_ls = Phi_plot * teta;
    
    plot(x_ls, y_ls, 'LineWidth', 1.5);
end
teta_LS = teta;
y_LS_d9 = y_ls;
legend('Original data','Degree = 1', 'Degree = 3','Degree = 9','Location','best');
title('LS algorithm for Degrees 1, 3, 9');
xlabel('x'); ylabel('y');
grid on;


% Part B

degree = 9;
n = degree + 1;

teta_RLS = zeros(n,1); 
P = 1e5 * eye(n);

for m = 1:length(x)

    phi = zeros(n,1);
    for i = 1:n
        phi(i) = x(m)^(i-1);
    end 
    
    % RLS equations
    P = (P^-1 + phi * phi')^-1;
    K = P * phi;
    E = y(m) - (phi' * teta_RLS);
    teta_RLS = teta_RLS + K * E;

end


disp('Teta RLS (degree = 9):')
disp(teta_RLS);

% Part C
disp('Teta LS (degree = 9):')
disp(teta_LS);
disp('teta_LS - teta_RLS:')
disp(teta_LS - teta_RLS);

figure; hold on;
plot(x, y, 'o', 'MarkerFaceColor','y');
plot(x_ls, y_LS_d9, 'LineWidth', 1.5,'Color',"b");
y_RLS = Phi_plot * teta_RLS;
plot(x_ls, y_RLS, 'LineWidth', 1.5);
legend('Original data','LS', 'RLS');
title('Comparison of LS and RLS algorithm for Degree 9');
xlabel('x'); ylabel('y');
grid on;

% Part H
clear;
clc;

train_data = readtable('data_B_train.csv');
test_data = readtable('data_B_test.csv');

x_train = train_data{:,1};
y_train = train_data{:,2};
x_test = test_data{:,1};
y_test = test_data{:,2};

% Degrees to test
max_degree = 10;
sse_test = zeros(max_degree, 1);

for degree = 1:max_degree
    % polyfit returns coefficient of polynomial with degree n
    p = polyfit(x_train, y_train, degree);
    
    % Use it on test data
    y_pred = polyval(p, x_test);
    
    % Calculate SSE of test data
    sse_test(degree) = sum((y_test - y_pred).^2);
    fprintf('Degree: %d, SSE: %.6f\n', degree, sse_test(degree));
end

% the least SSE is the best degree
[min_sse, best_degree] = min(sse_test);


fprintf('The best degree is: %d\n', best_degree);
fprintf('Minimum SSE: %.6f\n', min_sse);

% Plot results
figure;
plot(1:max_degree, sse_test, '-o', 'LineWidth', 2);
xlabel('Degree');
ylabel('SSE');
title('SSE of different Degrees');
