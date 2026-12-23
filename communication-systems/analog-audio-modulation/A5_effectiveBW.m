% A.5: Effective Bandwidth Estimation (I did it for 90%)
% the frequency at which 90% of the total signal energy is contained.

% Define Target Percentage
target = 0.90; 

disp('Effective Bandwidth Results (90% Energy) (Hz) ');

% --- 1. Piano Signal ---
X_mag_piano = abs(fft(piano_sig));
N_piano = length(piano_sig);

% 1. Calculate Energy Spectrum (Squared Magnitude)
EnergySpectrum_piano = X_mag_piano(1:floor(N_piano/2)) .^ 2;
% We only consider the positive frequency components (0 to Fs/2) for energy calculation.

% 2. Calculate Total Energy
TotalEnergy_piano = sum(EnergySpectrum_piano);
% sum() ensures a single scalar value for the total energy.

% 3. Calculate Cumulative Energy Ratio (Vectorized)
CumulativeEnergyRatio_piano = cumsum(EnergySpectrum_piano) / TotalEnergy_piano;
% cumsum() calculates the running sum of energy.
% The division by TotalEnergy_piano is now safe (vector / scalar).

% 4. Find the Index where 90% is Crossed
Index_piano = find(CumulativeEnergyRatio_piano >= target, 1, 'first');
% find() efficiently locates the first frequency bin where the cumulative energy hits 90%.

% 5. Calculate the Corresponding Frequency
BW_piano = (Index_piano - 1) * (Fs_piano / N_piano);
% Formula: (Index - 1) * Frequency Resolution (Fs/N).

disp(['1. Piano Signal: 90% BW = ' num2str(BW_piano, 4) ' Hz']);


% We will do the exact same thing for the rest of the files using this robust method

% --- 2. Guitar Signal ---
X_mag_guitar = abs(fft(guitar_sig));
N_guitar = length(guitar_sig);
EnergySpectrum_guitar = X_mag_guitar(1:floor(N_guitar/2)) .^ 2;
TotalEnergy_guitar = sum(EnergySpectrum_guitar);
CumulativeEnergyRatio_guitar = cumsum(EnergySpectrum_guitar) / TotalEnergy_guitar;
Index_guitar = find(CumulativeEnergyRatio_guitar >= target, 1, 'first');
BW_guitar = (Index_guitar - 1) * (Fs_guitar / N_guitar);
disp(['2. Guitar Signal: 90% BW = ' num2str(BW_guitar, 4) ' Hz']);


% --- 3. Female Signal ---
X_mag_female = abs(fft(female_sig));
N_female = length(female_sig);
EnergySpectrum_female = X_mag_female(1:floor(N_female/2)) .^ 2;
TotalEnergy_female = sum(EnergySpectrum_female);
CumulativeEnergyRatio_female = cumsum(EnergySpectrum_female) / TotalEnergy_female;
Index_female = find(CumulativeEnergyRatio_female >= target, 1, 'first');
BW_female = (Index_female - 1) * (Fs_female / N_female);
disp(['3. Female Signal: 90% BW = ' num2str(BW_female, 4) ' Hz']);


% --- 4. Male Signal ---
X_mag_male = abs(fft(male_sig));
N_male = length(male_sig);
EnergySpectrum_male = X_mag_male(1:floor(N_male/2)) .^ 2;
TotalEnergy_male = sum(EnergySpectrum_male);
CumulativeEnergyRatio_male = cumsum(EnergySpectrum_male) / TotalEnergy_male;
Index_male = find(CumulativeEnergyRatio_male >= target, 1, 'first');
BW_male = (Index_male - 1) * (Fs_male / N_male);
disp(['4. Male Signal: 90% BW = ' num2str(BW_male, 4) ' Hz']);


% --- 5. Synthetic Sinusoidal Signal (msin) ---
X_mag_msin = abs(fft(msin));
N_msin = length(msin);
EnergySpectrum_msin = X_mag_msin(1:floor(N_msin/2)) .^ 2;
TotalEnergy_msin = sum(EnergySpectrum_msin);
CumulativeEnergyRatio_msin = cumsum(EnergySpectrum_msin) / TotalEnergy_msin;
Index_msin = find(CumulativeEnergyRatio_msin >= target, 1, 'first');
BW_msin = (Index_msin - 1) * (Fs / N_msin); 
% Note: Fs is used for the synthetic signal.
disp(['5. Synthetic Sinusoid: 90% BW = ' num2str(BW_msin, 4) ' Hz']);

disp('All 90% effective bandwidth calculations complete using vectorized method.');