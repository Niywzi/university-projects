clc;
clear;
close all;
Wn=4;
zetaValues=[0, 0.1, 0.2, 0.3, 0.5,sqrt(2)/2]
s = tf('s');
for zeta = zetaValues
    wlog = logspace(0,10,1000);
    sys = (s^2+2*zeta*Wn*s+Wn^2)/(s^2+2*Wn*s+Wn^2);
    [mag, phase, w] = bode(sys, wlog);
    mag = squeeze (mag);
    phase_deg = squeeze (phase) * (180 / pi); 
    figure(4);
    semilogx(w, mag);
    hold on;
    grid on;
    xlabel('Frequency (rad/s)'); ylabel('Magnitude');
    h = findall(gca, 'Type', 'Line');
    set(h, 'LineWidth', 1.5);
    ax = gca; ax.GridLineStyle = '-'; ax.GridColor = [0 0 0]; 
    ax.GridAlpha = 0.5;  ax.LineWidth = 0.8; set(gca, 'LineWidth', 2); 
    sgtitle(' Magnitude in Bode Diagram');
    hold on;
    h = findall(gca,'type','Line');
    set(h,'linewidth',1.5);
    ylim([0, 1]);
end