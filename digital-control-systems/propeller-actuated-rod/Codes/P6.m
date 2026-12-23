clc;
clear;
close all;

% Continuous plant
s = tf('s');
G = 3.29729e8/(s^2*(s^2 + 37848.8704*s + 4.657053e6));

% Sampling time
T = 0.01;

% ZOH discretization
Gd = c2d(G,T,'zoh');
Gd.Variable = 'z';

% Discrete plant coefficients
[numd,dend] = tfdata(Gd,'v');

% Desired discrete poles
r1 = exp(-1.198488*T);
r2 = exp(-6.884270*T);

% Controller zero
z0 = exp(-T);

% Definition of A(r)
A = @(r) ((r-z0)*polyval(numd,r))/polyval(dend,r);

% Calculate A(r1) and A(r2)
A_r1 = A(r1);
A_r2 = A(r2);

% Controller gain
K = real((r2-r1)/(A_r1-A_r2));

% Controller pole
p0 = real(r1+K*A_r1);

% Discrete controller
z = tf('z',T);
Cd = minreal(K*(z-z0)/(z-p0));
Cd.Variable = 'z';

% Open-loop systems
L_uncontrolled = Gd;
L_controlled = minreal(Cd*Gd);

% Closed-loop systems
CL_uncontrolled = minreal(feedback(L_uncontrolled,1));
CL_controlled = minreal(feedback(L_controlled,1));

% Frequency-domain characteristics
[GM_uncontrolled,PM_uncontrolled,Wcg_uncontrolled,Wcp_uncontrolled] = margin(L_uncontrolled);
[GM_controlled,PM_controlled,Wcg_controlled,Wcp_controlled] = margin(L_controlled);

% Gain margins in decibels
GMdB_uncontrolled = 20*log10(GM_uncontrolled);
GMdB_controlled = 20*log10(GM_controlled);

% bandwidth
BW_uncontrolled = bandwidth(CL_uncontrolled);
BW_controlled = bandwidth(CL_controlled);
% Uncontrolled closed-loop poles
poles_uncontrolled = pole(CL_uncontrolled);

fprintf('\nUncontrolled closed-loop poles:\n');

for i = 1:length(poles_uncontrolled)
    fprintf('p%d = %.6f %+.6fi\n',i,real(poles_uncontrolled(i)),imag(poles_uncontrolled(i)));
end

% Controlled closed-loop poles
poles_controlled = pole(CL_controlled);

fprintf('\nControlled closed-loop poles:\n');

for i = 1:length(poles_controlled)
    fprintf('p%d = %.6f %+.6fi\n',i,real(poles_controlled(i)),imag(poles_controlled(i)));
end

% Uncontrolled characteristics
fprintf('\nUncontrolled system characteristics:\n');
fprintf('Gain margin = %.6f\n',GM_uncontrolled);
fprintf('Gain margin = %.6f dB\n',GMdB_uncontrolled);
fprintf('Phase margin = %.6f deg\n',PM_uncontrolled);
fprintf('Closed-loop bandwidth = %.6f rad/s\n',BW_uncontrolled);

% Controlled characteristics
fprintf('\nControlled system characteristics:\n');
fprintf('Gain margin = %.6f\n',GM_controlled);
fprintf('Gain margin = %.6f dB\n',GMdB_controlled);
fprintf('Phase margin = %.6f deg\n',PM_controlled);
fprintf('Closed-loop bandwidth = %.6f rad/s\n',BW_controlled);

% Unit circle
theta = linspace(0,2*pi,500);
unit_circle_real = cos(theta);
unit_circle_imag = sin(theta);
% Uncontrolled root locus
figure;
rlocus(L_uncontrolled);
box on;
sgtitle('Root Locus of the Uncontrolled System');
xlabel('Real Axis');
ylabel('Imaginary Axis');

% Controlled root locus
figure;
rlocus(L_controlled);
box on;
sgtitle('Root Locus of the Controlled System');
xlabel('Real Axis');
ylabel('Imaginary Axis');
% Root-locus data
gain_vector = [0 logspace(-5,5,2000)];

root_uncontrolled = rlocus(L_uncontrolled,gain_vector);
root_controlled = rlocus(L_controlled,gain_vector);

% Root-locus comparison
figure;
hold on;

for i = 1:size(root_uncontrolled,1)
    plot(real(root_uncontrolled(i,:)),imag(root_uncontrolled(i,:)),'b','LineWidth',1.5);
end

for i = 1:size(root_controlled,1)
    plot(real(root_controlled(i,:)),imag(root_controlled(i,:)),'r','LineWidth',1.5);
end

plot(unit_circle_real,unit_circle_imag,'k--','LineWidth',1.2);
plot([r1 r2],[0 0],'kx','MarkerSize',11,'LineWidth',2);

h1 = plot(NaN,NaN,'b','LineWidth',1.5);
h2 = plot(NaN,NaN,'r','LineWidth',1.5);
h3 = plot(NaN,NaN,'k--','LineWidth',1.2);
h4 = plot(NaN,NaN,'kx','MarkerSize',11,'LineWidth',2);

axis equal;
xlim([-1.2 1.2]);
ylim([-1.2 1.2]);
box on;
sgtitle('Comparison of Root Loci');
xlabel('Real Axis');
ylabel('Imaginary Axis');
legend([h1 h2 h3 h4],'Uncontrolled System','Controlled System','Unit Circle','Desired Poles','Location','best');

% Uncontrolled Bode diagram
figure;
margin(L_uncontrolled);
grid on;
sgtitle('Bode Diagram of the Uncontrolled System');

% Controlled Bode diagram
figure;
margin(L_controlled);
grid on;
sgtitle('Bode Diagram of the Controlled System');

% Bode comparison
figure;
bode(L_uncontrolled,L_controlled);
grid on;
sgtitle('Comparison of Bode Diagrams');
legend('Uncontrolled System','Controlled System','Location','best');