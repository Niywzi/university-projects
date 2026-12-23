clc;
clear;
close all;
Wn=4;
    s = tf('s');
for zeta = 0: 0.1: 1
    wlog = logspace(-2,2,1000);
    sys = Wn^2/(s^2+2*zeta*Wn*s+Wn^2);
    figure(1);
    bode(sys, wlog);
    hold on;
    h = findall(gca,'type','Line');
    set(h,'linewidth',1.5);
end