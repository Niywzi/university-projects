function Q6
    time_span = [0 2];
    initial_conditions = [0 0; -1 -1; 2 5; 5 -2; -15 20;];
    figure;
    for k = 1:size(initial_conditions, 1)
        initial_state = initial_conditions(k, :);
        [time_vec, state_matrix] = ode45(@dynamics_func, time_span, initial_state);
        subplot(2, 1, 1); hold on; grid on;
        plot(time_vec, state_matrix(:, 1));
        ylabel('x1(t)');xlabel('t [s]');
        subplot(2, 1, 2); hold on; grid on;
        plot(time_vec, state_matrix(:, 2));
        ylabel('x2(t)'); xlabel('t [s]');
    end
end
function dx = dynamics_func(~, x)
    x1 = x(1); x2 = x(2);
    dx = zeros(2, 1);
    dx(1) = -6*x1 + x2 + 5 - (x1 - 1)^3; 
    dx(2) = 2*x1 - 6*x2 + 4;
end