% A.6: Preprocessing, Resampling, and Normalization
% This part applies resampling

% Define Target Sampling Rate
Fs_target = 48000;


% The resample function ensures anti-aliasing filtering is performed internally 
% before downsampling to prevent spectral folding.

% --- 1. Piano Signal ---
disp('Resampling Piano Signal...');
[P, Q] = rat(Fs_target / Fs_piano);
% rat() finds the rational approximation P/Q for the resampling ratio (Fs_target/Fs_original).
piano_resampled = resample(piano_sig, P, Q);
% resample() applies anti-aliasing filter and resamples to Fs_target.
Fs_piano_new = Fs_target; % New sampling rate is the target Fs.

% --- 2. Guitar Signal ---
disp('Resampling Guitar Signal...');
[P, Q] = rat(Fs_target / Fs_guitar);
guitar_resampled = resample(guitar_sig, P, Q);
Fs_guitar_new = Fs_target;

% --- 3. Female Signal ---
disp('Resampling Female Signal...');
[P, Q] = rat(Fs_target / Fs_female);
female_resampled = resample(female_sig, P, Q);
Fs_female_new = Fs_target;

% --- 4. Male Signal ---
disp('Resampling Male Signal...');
[P, Q] = rat(Fs_target / Fs_male);
male_resampled = resample(male_sig, P, Q);
Fs_male_new = Fs_target;

% --- 5. Synthetic Sinusoidal Signal (msin) ---
% Fs is assumed to be the original Fs for the sinusoid (e.g., 44100 Hz from A.2).
if Fs ~= Fs_target
    disp('Resampling Synthetic Sinusoid...');
    [P, Q] = rat(Fs_target / Fs);
    msin_resampled = resample(msin, P, Q);
    Fs_msin_new = Fs_target;
else
    disp('Synthetic Sinusoid Fs already matches target. No resampling needed.');
    msin_resampled = msin;
    Fs_msin_new = Fs;
    disp('All signals are now resampled.');
end


% 2. Peak Normalization

% Normalization ensures the max amplitude is 1.
% Formula: m_norm = m / max(|m|).

disp('Normalizing all resampled signals to [-1, 1]...');

piano_norm = piano_resampled / max(abs(piano_resampled));
% Dividing by max(abs()) normalizes the signal.

guitar_norm = guitar_resampled / max(abs(guitar_resampled));

female_norm = female_resampled / max(abs(female_resampled));

male_norm = male_resampled / max(abs(male_resampled));

msin_norm = msin_resampled / max(abs(msin_resampled));

disp('All signals are now normalized.');