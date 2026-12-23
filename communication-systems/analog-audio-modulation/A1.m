% A.1: Load Waveform Signals

% 1. Piano
disp('Loading piano.wav...');
[piano_sig, Fs_piano] = audioread('piano.wav');% the function audioread() reads the wav file 
% piano_sig includes all the values of the audio
% Fs_piano is the frequency of the audio file which audioread() gives us
disp(['Piano signal loaded. Sampling Rate (Fs): ' num2str(Fs_piano) ' Hz']);

% Listen to the Piano signal using soundsc 
disp('Playing Piano signal...');
soundsc(piano_sig, Fs_piano);% soundsc() uses the values and the freequency to play the audio
pause(max(size(piano_sig))/Fs_piano + 0.5); % pause() waits for playback to finish plus 0.5 second

% We will do the exact same thing for the rest of the files

% 2. Guitar
disp('Loading guitar.wav...');
[guitar_sig, Fs_guitar] = audioread('guitar.wav');
disp(['Guitar signal loaded. Sampling Rate (Fs): ' num2str(Fs_guitar) ' Hz']);

% Listen to the Guitar signal
disp('Playing Guitar signal...');
soundsc(guitar_sig, Fs_guitar);
pause(max(size(guitar_sig))/Fs_guitar + 0.5); 

% 3. Female
disp('Loading female.wav...');
[female_sig, Fs_female] = audioread('female.wav'); 
disp(['Female signal loaded. Sampling Rate (Fs): ' num2str(Fs_female) ' Hz']);

% Listen to the Female signal
disp('Playing Female Voice signal...');
soundsc(female_sig, Fs_female);
pause(max(size(female_sig))/Fs_female + 0.5);

% 4. Male 
disp('Loading male.wav...');
[male_sig, Fs_male] = audioread('male.wav');
disp(['Male signal loaded. Sampling Rate (Fs): ' num2str(Fs_male) ' Hz']);

% Listen to the Male signal
disp('Playing Male signal...');
soundsc(male_sig, Fs_male);
pause(max(size(male_sig))/Fs_male + 0.5);

clear sound; % this line immediately stops the audio that was started by the soundsc() just in case
disp('All signals loaded and played.');