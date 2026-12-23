% A.1: AWGN Generation Aligned with Signals
% n[n] ~ N(0, sigma^2)
clc;
% Please run CA1 codes to A.6 first.

% 1. Noise Parameters
Fs_noise = 48000; 
% We use Fs_noise = 48 kHz because all signals were resampled to Fs_target=48 kHz in CA1 (A.6)

sigma_noise = 1;
% For Part A analysis we set sigma=1 to see the basic noise behavior

% --- 1. Piano Signal ---
m_piano = piano_norm(:);
% I used (: ) to make sure the signal is a single vector (this makes the length definition consistent)
N_piano = length(m_piano);
n_piano = sigma_noise * randn(N_piano, 1);
% randn() generates a random Gaussian noise sequence with mean 0 and variance 1
% multiplying by sigma scales the variance to sigma^2

Ps_piano = (1/N_piano) * sum(m_piano.^2);
% Ps is the average power of the baseband signal m[n]

disp(['Piano noise generated. N = ' num2str(N_piano) ' samples']);

% We will do the exact same thing for the rest of the signals

% --- 2. Guitar Signal ---
m_guitar = guitar_norm(:);
N_guitar = length(m_guitar);
n_guitar = sigma_noise * randn(N_guitar, 1);
Ps_guitar = (1/N_guitar) * sum(m_guitar.^2);

disp(['Guitar noise generated. N = ' num2str(N_guitar) ' samples']);

% --- 3. Female Signal ---
m_female = female_norm(:);
N_female = length(m_female);
n_female = sigma_noise * randn(N_female, 1);
Ps_female = (1/N_female) * sum(m_female.^2);

disp(['Female noise generated. N = ' num2str(N_female) ' samples']);

% --- 4. Male Signal ---
m_male = male_norm(:);
N_male = length(m_male);
n_male = sigma_noise * randn(N_male, 1);
Ps_male = (1/N_male) * sum(m_male.^2);

disp(['Male noise generated. N = ' num2str(N_male) ' samples']);

% --- 5. Synthetic Sinusoidal Signal ---
m_msin = msin_norm(:);
N_msin = length(m_msin);
n_msin = sigma_noise * randn(N_msin, 1);
Ps_msin = (1/N_msin) * sum(m_msin.^2);

disp(['Sinusoid noise generated. N = ' num2str(N_msin) ' samples']);

disp('A.1 is done.');
