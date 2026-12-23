% Q20
%% Please run Q20simulink.slx before running this code
clc;
% Plotting output of blackbox and identified system in one figure
t1 = out.blackbox.time;  y1 = out.blackbox.signals.values;
t2 = out.identified.time; y2 = out.identified.signals.values;

plot(t1,y1); hold on; plot(t2,y2); grid on;
legend('blackbox','identified')
figure;
plot(t1,y1-y2);
legend('blackbox - identified')
disp("Max |y.blackbox - y.identified| = ");
max_error = max(abs(y1-y2));
disp(max_error);

% Calculating accuracy
accuracy = 100*(1 - norm(max_error)/norm(y1 - mean(y1)));
disp("Identification accuracy = ")
disp(accuracy)