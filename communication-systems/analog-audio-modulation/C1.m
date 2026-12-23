% C.1: Ideal Identity Channel 
% y(t) = xc(t)


% Define an Ideal Channel Function
function y = ideal_channel_func(xc)
    y = xc;
end

% 1. PIANO Signal
% The received signal Yc_MOD_piano is identical to the transmitted signal Xc_MOD_piano
Yc_AM_piano = ideal_channel_func(Xc_AM_piano);
Yc_DSB_piano = ideal_channel_func(Xc_DSB_piano);
Yc_SSB_piano = ideal_channel_func(Xc_SSB_piano);
Yc_VSB_piano = ideal_channel_func(Xc_VSB_piano);
Yc_FM_piano = ideal_channel_func(Xc_FM_piano);
Yc_PM_piano = ideal_channel_func(Xc_PM_piano);

% 2. GUITAR Signal
Yc_AM_guitar = ideal_channel_func(Xc_AM_guitar);
Yc_DSB_guitar = ideal_channel_func(Xc_DSB_guitar);
Yc_SSB_guitar = ideal_channel_func(Xc_SSB_guitar);
Yc_VSB_guitar = ideal_channel_func(Xc_VSB_guitar);
Yc_FM_guitar = ideal_channel_func(Xc_FM_guitar);
Yc_PM_guitar = ideal_channel_func(Xc_PM_guitar);

% 3. FEMALE Signal
Yc_AM_female = ideal_channel_func(Xc_AM_female);
Yc_DSB_female = ideal_channel_func(Xc_DSB_female);
Yc_SSB_female = ideal_channel_func(Xc_SSB_female);
Yc_VSB_female = ideal_channel_func(Xc_VSB_female);
Yc_FM_female = ideal_channel_func(Xc_FM_female);
Yc_PM_female = ideal_channel_func(Xc_PM_female);

% 4. MALE Signal
Yc_AM_male = ideal_channel_func(Xc_AM_male);
Yc_DSB_male = ideal_channel_func(Xc_DSB_male);
Yc_SSB_male = ideal_channel_func(Xc_SSB_male);
Yc_VSB_male = ideal_channel_func(Xc_VSB_male);
Yc_FM_male = ideal_channel_func(Xc_FM_male);
Yc_PM_male = ideal_channel_func(Xc_PM_male);

% 5. SINUSOID Signal
Yc_AM_msin = ideal_channel_func(Xc_AM_msin);
Yc_DSB_msin = ideal_channel_func(Xc_DSB_msin);
Yc_SSB_msin = ideal_channel_func(Xc_SSB_msin);
Yc_VSB_msin = ideal_channel_func(Xc_VSB_msin);
Yc_FM_msin = ideal_channel_func(Xc_FM_msin);
Yc_PM_msin = ideal_channel_func(Xc_PM_msin);

disp('C.1 Ideal Channel modeling complete.');