% FIR Low-Pass Filter Design
B_msg = 2000; % Message bandwidth (Hz), based on Part A 
Fs_mod_float = Fs_mod; % Use float version of Fs_mod
Fc_LPF = B_msg + 500; % Cutoff frequency (2500 Hz), slightly above B_msg
N_filter = 100; % Filter order (determines length = N_filter + 1)
delay_LPF = N_filter / 2; % Group delay in samples

% Generate the FIR LPF coefficients (h_LPF)
h_LPF = fir1(N_filter, Fc_LPF / (Fs_mod_float/2), 'low', hamming(N_filter + 1));

disp('C.2 FIR Low-Pass Filter designed.');