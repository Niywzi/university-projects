clc;
clear;
close all;

% Laplace variable
s = tf('s');

% Plant
G = 3.29729e8 / (s^2 * (s^2 + 37848.8704*s + 4.657053e6));

% Analog controller
C = 10*(s + 1)/(s + 100);

% Sample times
sample_times = [0.01 0.05 0.1];

% Simulation time
simulation_time = 5;

for i = 1:length(sample_times)

    T = sample_times(i);

    % ZOH plant
    Gd = c2d(G,T,'zoh');

    % Digital controllers
    Cd_matched = c2d(C,T,'matched');
    Cd_tustin = c2d(C,T,'tustin');

    % Digital closed-loop systems
    CL_matched = minreal(feedback(Cd_matched*Gd,1));
    CL_tustin = minreal(feedback(Cd_tustin*Gd,1));

    % Show digital controllers
    fprintf('\nT = %.2f s\n',T);

    disp('Matched pole-zero controller:');
    Cd_matched

    disp('Bilinear controller:');
    Cd_tustin

    % Calculate responses
    [y_matched,t_matched] = step(CL_matched,simulation_time);
    [y_tustin,t_tustin] = step(CL_tustin,simulation_time);

    % Plot both methods
    figure;

    stairs(t_matched,squeeze(y_matched),'b','LineWidth',2);
    hold on;

    stairs(t_tustin,squeeze(y_tustin),'r--','LineWidth',2);

    yline(1,'--k','Reference','LineWidth',1.2);

    grid on;
    box on;
    title(sprintf('Digital Step Responses for T = %.2f s',T));
    xlabel('Time (s)');
    ylabel('Output');
    legend('Matched Pole-Zero Method','Bilinear Method','Reference','Location','best');

end