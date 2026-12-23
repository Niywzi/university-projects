% A.2: Generate a Synthetic Sinusoidal Signal

% This part generates a clean sinusoidal signal

% 1. Define Signal Parameters
f0 = 400;
% This variable 'f0' defines the frequency of the tone.

% 2. Define Sampling Parameters
Fs = 48000;
% Fs determines the number of samples per second.
Ts = 1/Fs;
% Ts is the time step between samples.

% 3. Define the Time Vector
T_start = 0; 
T_end = 1; 
t = T_start : Ts : T_end; 
% The time vector 't' creates a sequence of time points 
% from 0 to 1 second, with a step size equal to the sampling period Ts.

% 4. Generate the Sinusoidal Signal
msin = sin(2*pi*f0*t);
% sin creates a sine wave whit the argument of 2pif0t

% 5. Listen to the Synthetic Signal
disp('Playing the sine wave...');
soundsc(msin, Fs); % soundsc() uses the values of msin and the frequency of Fs to play the audio
pause(max(size(msin))/Fs + 0.5); % pause() waits for playback to finish plus 0.5 second

clear sound; % this line immediately stops the audio that was started by the soundsc() just in case
disp('Synthetic signal generated and played.');