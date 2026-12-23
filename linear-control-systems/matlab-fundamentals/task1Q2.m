clc
clear
close all
x = input('please enter a range for x :');
y = sin(x);
plot(x,y);
legend('sin(x)');
xlabel('x range');
ylabel('sin(x)');
grid on;