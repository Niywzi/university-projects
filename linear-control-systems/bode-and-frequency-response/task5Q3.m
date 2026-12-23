clc;
clear;
close all;
Wn=4;
    s = tf('s');
for zeta = 1
    wlog = logspace(-2,2,1000);
    sys = (s^2+2*zeta*Wn*s+Wn^2)/(s^2+5*s+6);
    [mag, phase, w] = bode(sys, wlog);
    figure(2);
    bode(sys, wlog);
    hold on;
    h = findall(gca,'type','Line');
    set(h,'linewidth',1.5);
end