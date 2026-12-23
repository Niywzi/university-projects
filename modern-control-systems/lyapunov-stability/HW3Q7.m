function Q7
    time_range = [0 40];
    initial_conditions = [1/6 0; 1/10 1/4; 1/4 1/10];
    run_state_sim(time_range, initial_conditions);
end

function run_state_sim(time_range, initial_conditions)
    ode_func = @(t, x) system_dynamics(t, x);
    figure;
    for k = 1:size(initial_conditions, 1)
        initial_state = initial_conditions(k,:);
        [time_vec, state_mat] = ode45(ode_func, time_range, initial_state);
        subplot(3, 1, k);
        plot(time_vec, state_mat(:, [1 2]));
        grid on;
        xlabel('Time'); 
        ylabel('State Variables');
        legend('x1','x2', 'Location', 'best');
        title(['Initial Condition: (' num2str(initial_state(1)) ', ' num2str(initial_state(2)) ')^T']);
         if (k == 2)
             ylim([-20 20])
         end
    end
end

function dx = system_dynamics(t_input, x)
    x1 = x(1); 
    x2 = x(2);
    dx = zeros(2, 1);
    dx(1) = -2*x1 + x2 + 8* (x1^2 + x2^2) *sin(2*t_input);
    dx(2) = -2*x2 - x1 + 8* (x1^2 + x2^2) *cos(2*t_input);
end