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

% Equilibrium point
theta_e = pi/2;
omega_e = sqrt(mp*g/kf);
current_e = b*omega_e/Kt;
voltage_e = Ra*current_e + Ke*omega_e;

% Laplace variable
s = tf('s');

% Linear plant
G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Analog controller
C = 10*(s + 1)/(s + 100);

% Sample times
sample_times = [0.01 0.05 0.1];

% Reference and simulation settings
reference_step = 0.01;
simulation_time = 5;

for i = 1:length(sample_times)

    T = sample_times(i);

    % Discretize the linear plant using ZOH
    Gd = c2d(G,T,'zoh');

    % Digital controllers
    Cd_matched = c2d(C,T,'matched');
    Cd_tustin = c2d(C,T,'tustin');

    % Linear digital closed-loop systems
    CL_matched = minreal(feedback(Cd_matched*Gd,1));
    CL_tustin = minreal(feedback(Cd_tustin*Gd,1));

    % Simulation time samples
    time = (0:T:simulation_time)';

    % Linear response with matched pole-zero controller
    [y_linear_matched,time_linear_matched] = step(reference_step*CL_matched,time);
    y_linear_matched = squeeze(y_linear_matched);

    % Linear response with bilinear controller
    [y_linear_tustin,time_linear_tustin] = step(reference_step*CL_tustin,time);
    y_linear_tustin = squeeze(y_linear_tustin);

    % Nonlinear response with matched pole-zero controller
    [time_nonlinear_matched,y_nonlinear_matched] = simulate_nonlinear_digital(Cd_matched,T,simulation_time,reference_step,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,m,mp,g,kf,Lbar);

    % Nonlinear response with bilinear controller
    [time_nonlinear_tustin,y_nonlinear_tustin] = simulate_nonlinear_digital(Cd_tustin,T,simulation_time,reference_step,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,m,mp,g,kf,Lbar);

    % Plot linear and nonlinear responses
    figure(i);

    stairs(time_linear_matched,y_linear_matched,'b','LineWidth',2);
    hold on;
    stairs(time_nonlinear_matched,y_nonlinear_matched,'b--','LineWidth',2);
    stairs(time_linear_tustin,y_linear_tustin,'r','LineWidth',2);
    stairs(time_nonlinear_tustin,y_nonlinear_tustin,'r--','LineWidth',2);
    yline(reference_step,'k:','Reference','LineWidth',1.2);

    grid on;
    box on;
    title(sprintf('Linear and Nonlinear Digital Responses for T = %.2f s',T));
    xlabel('Time (s)');
    ylabel('Output');
    legend('Linear Matched','Nonlinear Matched','Linear Bilinear','Nonlinear Bilinear','Reference','Location','best');

    % Number of samples used to calculate final values
    final_count = max(5,round(0.1*length(time)));

    % Final output values
    linear_matched_final = mean(y_linear_matched(end-final_count+1:end));
    nonlinear_matched_final = mean(y_nonlinear_matched(end-final_count+1:end));
    linear_tustin_final = mean(y_linear_tustin(end-final_count+1:end));
    nonlinear_tustin_final = mean(y_nonlinear_tustin(end-final_count+1:end));

    % Time-response characteristics
    linear_matched_info = stepinfo(y_linear_matched,time,linear_matched_final,'SettlingTimeThreshold',0.02);
    nonlinear_matched_info = stepinfo(y_nonlinear_matched,time,nonlinear_matched_final,'SettlingTimeThreshold',0.02);
    linear_tustin_info = stepinfo(y_linear_tustin,time,linear_tustin_final,'SettlingTimeThreshold',0.02);
    nonlinear_tustin_info = stepinfo(y_nonlinear_tustin,time,nonlinear_tustin_final,'SettlingTimeThreshold',0.02);

    % Steady-state errors
    linear_matched_error = abs(reference_step - linear_matched_final);
    nonlinear_matched_error = abs(reference_step - nonlinear_matched_final);
    linear_tustin_error = abs(reference_step - linear_tustin_final);
    nonlinear_tustin_error = abs(reference_step - nonlinear_tustin_final);

    % Differences between linear and nonlinear responses
    matched_difference = y_nonlinear_matched - y_linear_matched;
    tustin_difference = y_nonlinear_tustin - y_linear_tustin;

    % Maximum differences
    matched_maximum_difference = max(abs(matched_difference));
    tustin_maximum_difference = max(abs(tustin_difference));

    % Root mean square errors
    matched_rmse = sqrt(mean(matched_difference.^2));
    tustin_rmse = sqrt(mean(tustin_difference.^2));

    % Create results table
    System = ["Linear Matched"; "Nonlinear Matched"; "Linear Bilinear"; "Nonlinear Bilinear"];
    RiseTime = [linear_matched_info.RiseTime; nonlinear_matched_info.RiseTime; linear_tustin_info.RiseTime; nonlinear_tustin_info.RiseTime];
    SettlingTime = [linear_matched_info.SettlingTime; nonlinear_matched_info.SettlingTime; linear_tustin_info.SettlingTime; nonlinear_tustin_info.SettlingTime];
    PeakTime = [linear_matched_info.PeakTime; nonlinear_matched_info.PeakTime; linear_tustin_info.PeakTime; nonlinear_tustin_info.PeakTime];
    Overshoot = [linear_matched_info.Overshoot; nonlinear_matched_info.Overshoot; linear_tustin_info.Overshoot; nonlinear_tustin_info.Overshoot];
    FinalValue = [linear_matched_final; nonlinear_matched_final; linear_tustin_final; nonlinear_tustin_final];
    SteadyStateError = [linear_matched_error; nonlinear_matched_error; linear_tustin_error; nonlinear_tustin_error];

    results_table = table(System,RiseTime,SettlingTime,PeakTime,Overshoot,FinalValue,SteadyStateError);

    % Show results
    fprintf('\nResults for T = %.2f s\n',T);
    disp(results_table);

    fprintf('Matched method maximum difference = %.8f\n',matched_maximum_difference);
    fprintf('Matched method RMSE = %.8f\n',matched_rmse);
    fprintf('Bilinear method maximum difference = %.8f\n',tustin_maximum_difference);
    fprintf('Bilinear method RMSE = %.8f\n',tustin_rmse);

end

% Nonlinear digital simulation function
function [time,y] = simulate_nonlinear_digital(Cd,T,simulation_time,reference_step,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,m,mp,g,kf,Lbar)

    % Simulation time samples
    time = (0:T:simulation_time)';

    % Nonlinear state history
    states = zeros(length(time),4);

    % Initial conditions at the equilibrium point
    states(1,:) = [theta_e 0 current_e omega_e];

    % Digital controller coefficients
    [numerator,denominator] = tfdata(Cd,'v');

    % Normalize controller coefficients
    numerator = numerator/denominator(1);
    denominator = denominator/denominator(1);

    % Initial controller values
    previous_error = 0;
    previous_control = 0;

    % Nonlinear solver settings
    options = odeset('RelTol',1e-8,'AbsTol',1e-10,'MaxStep',1e-3);

    for k = 1:length(time)-1

        % Output relative to the equilibrium point
        output = states(k,1) - theta_e;

        % Tracking error
        error = reference_step - output;

        % Digital controller difference equation
        control = numerator(1)*error + numerator(2)*previous_error - denominator(2)*previous_control;

        % Input voltage held constant during one sampling interval
        held_voltage = voltage_e + control;

        % Nonlinear system equations
        nonlinear_model = @(current_time,x) [x(2); 3/(m*Lbar^2)*(Lbar*kf*x(4)^2 - mp*g*Lbar*sin(x(1))); (-Ra*x(3) + held_voltage - Ke*x(4))/La; (Kt*x(3) - b*x(4))/J];

        % Simulate one sampling interval
        [interval_time,interval_states] = ode15s(nonlinear_model,[time(k) time(k+1)],states(k,:)',options);

        % Save states at the next sampling instant
        states(k+1,:) = interval_states(end,:);

        % Save controller values for the next sampling instant
        previous_error = error;
        previous_control = control;

    end

    % Output relative to the equilibrium point
    y = states(:,1) - theta_e;

end