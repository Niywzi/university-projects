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

% Sampling time
T = 0.01;

% ZOH discretization
Gd = c2d(G,T,'zoh');
Gd.Variable = 'z';

% Discrete plant coefficients
[numd,dend] = tfdata(Gd,'v');

% Desired poles
r1 = exp(-1.198488*T);
r2 = exp(-6.884270*T);

% Controller zero
z0 = exp(-T);

% Controller design equation
A = @(r) ((r-z0)*polyval(numd,r))/polyval(dend,r);

% Controller parameters
A_r1 = A(r1);
A_r2 = A(r2);
K = real((r2-r1)/(A_r1-A_r2));
p0 = real(r1 + K*A_r1);

% Digital controller
z = tf('z',T);
C0 = (z-z0)/(z-p0);
Cd = minreal(K*C0);

% Linear closed-loop system
CLd = minreal(feedback(Cd*Gd,1));

% Controller calculations
fprintf('\nController design calculations:\n');
fprintf('r1 = %.6f\n',r1);
fprintf('r2 = %.6f\n',r2);
fprintf('A(r1) = %.6f\n',A_r1);
fprintf('A(r2) = %.6f\n',A_r2);
fprintf('z0 = %.6f\n',z0);
fprintf('K = %.6f\n',K);
fprintf('p0 = %.6f\n',p0);

% Equilibrium values
fprintf('\nEquilibrium point:\n');
fprintf('theta_e = %.6f rad\n',theta_e);
fprintf('omega_e = %.6f rad/s\n',omega_e);
fprintf('current_e = %.6f A\n',current_e);
fprintf('voltage_e = %.6f V\n',voltage_e);

% Show transfer functions
disp('Designed digital controller:');
Cd

disp('Discrete linear closed-loop system:');
CLd

% Simulation settings
reference_step = 0.01;
simulation_time = 5;
time = (0:T:simulation_time)';

% Linear response
[y_linear,time_linear] = step(reference_step*CLd,time);
y_linear = squeeze(y_linear);
y_linear = y_linear(:);

% Nonlinear response
[time_nonlinear,y_nonlinear] = simulate_nonlinear_digital(Cd,T,simulation_time,reference_step,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,m,mp,g,kf,Lbar);

% Plot responses
figure;

stairs(time_linear,y_linear,'b','LineWidth',2);
hold on;
stairs(time_nonlinear,y_nonlinear,'r--','LineWidth',2);
yline(reference_step,'k:','Reference','LineWidth',1.2);

grid on;
box on;

title('Designed Digital Controller: Linear and Nonlinear Responses');
xlabel('Time (s)');
ylabel('Angle Deviation (rad)');
legend('Linear System','Nonlinear System','Reference','Location','best');

% Final samples
final_count = max(5,round(0.1*length(time)));

% Final values
linear_final = mean(y_linear(end-final_count+1:end));
nonlinear_final = mean(y_nonlinear(end-final_count+1:end));

% Response characteristics
linear_info = stepinfo(y_linear,time,linear_final,'SettlingTimeThreshold',0.02);
nonlinear_info = stepinfo(y_nonlinear,time,nonlinear_final,'SettlingTimeThreshold',0.02);

% Steady-state errors
linear_error = abs(reference_step-linear_final);
nonlinear_error = abs(reference_step-nonlinear_final);

% Linear results
fprintf('\nLinear system results:\n');
fprintf('Rise time = %.5f s\n',linear_info.RiseTime);
fprintf('Settling time = %.5f s\n',linear_info.SettlingTime);
fprintf('Peak time = %.5f s\n',linear_info.PeakTime);
fprintf('Peak value = %.8f rad\n',linear_info.Peak);
fprintf('Overshoot = %.5f percent\n',linear_info.Overshoot);
fprintf('Final value = %.8f rad\n',linear_final);
fprintf('Steady-state error = %.8f rad\n',linear_error);

% Nonlinear results
fprintf('\nNonlinear system results:\n');
fprintf('Rise time = %.5f s\n',nonlinear_info.RiseTime);
fprintf('Settling time = %.5f s\n',nonlinear_info.SettlingTime);
fprintf('Peak time = %.5f s\n',nonlinear_info.PeakTime);
fprintf('Peak value = %.8f rad\n',nonlinear_info.Peak);
fprintf('Overshoot = %.5f percent\n',nonlinear_info.Overshoot);
fprintf('Final value = %.8f rad\n',nonlinear_final);
fprintf('Steady-state error = %.8f rad\n',nonlinear_error);

% Nonlinear simulation
function [time,y] = simulate_nonlinear_digital(Cd,T,simulation_time,reference_step,theta_e,current_e,omega_e,voltage_e,Ra,La,Ke,Kt,J,b,m,mp,g,kf,Lbar)

    % Time samples
    time = (0:T:simulation_time)';

    % State history
    states = zeros(length(time),4);

    % Initial conditions
    states(1,:) = [theta_e 0 current_e omega_e];

    % Controller coefficients
    [numerator,denominator] = tfdata(Cd,'v');

    % Normalize coefficients
    numerator = numerator/denominator(1);
    denominator = denominator/denominator(1);

    % Initial controller values
    previous_error = 0;
    previous_control = 0;

    % Solver settings
    options = odeset('RelTol',1e-8,'AbsTol',1e-10,'MaxStep',T/10);

    for k = 1:length(time)-1

        % Output deviation
        output = states(k,1)-theta_e;

        % Tracking error
        error = reference_step-output;

        % Controller equation
        control = numerator(1)*error + numerator(2)*previous_error - denominator(2)*previous_control;

        % Held motor voltage
        held_voltage = voltage_e+control;

        % Nonlinear model
        nonlinear_model = @(current_time,x) [x(2); 3/(m*Lbar^2)*(Lbar*kf*x(4)^2-mp*g*Lbar*sin(x(1))); (-Ra*x(3)+held_voltage-Ke*x(4))/La; (Kt*x(3)-b*x(4))/J];

        % One sampling interval
        [~,interval_states] = ode15s(nonlinear_model,[time(k) time(k+1)],states(k,:)',options);

        % Save next state
        states(k+1,:) = interval_states(end,:);

        % Save controller values
        previous_error = error;
        previous_control = control;

    end

    % Output deviation
    y = states(:,1)-theta_e;

end