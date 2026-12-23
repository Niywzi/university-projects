% Q4
clc

% Eigenvalues of Ac 
eig_Ac = eig(Ac);
fprintf('Eigenvalues of Ac =\n');
for k = 1:length(eig_Ac)
    fprintf('%.4f %+.4fi\n', real(eig_Ac(k)), imag(eig_Ac(k)));
end

% Plot poles of the identified system 
eig_Ac = eig(Ac);

figure;
plot(real(eig_Ac), imag(eig_Ac), 'x', 'LineWidth', 10);
grid on;

title('Poles of Identified System (Ac)');
xlabel('Real Axis');
ylabel('Imag Axis');
legend('Poles');
