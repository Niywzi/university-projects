% C.4:RECONSTRUCTION ERROR (NMSE)


% 1. Setup
MOD_SCHEMES = {'AM', 'DSB', 'SSB', 'VSB', 'FM', 'PM'};
NMSE_RESULTS = zeros(2, length(MOD_SCHEMES)); % 2 rows for Piano, Guitar

% Determine the length of the aligned signals
L_ALIGNED = length(piano_norm) - delay_LPF;

% Function for NMSE calculation
calculate_nmse = @(m_orig, m_rec) sum((m_orig - m_rec).^2) / sum(m_orig.^2);

% 2. PIANO CALCULATION BLOCK 
sig_name_piano = 'piano';
orig_var_name_piano = [sig_name_piano, '_norm'];
m_orig_piano = evalin('base', orig_var_name_piano);
m_orig_piano_aligned = m_orig_piano(1:L_ALIGNED);
m_orig_piano_aligned = m_orig_piano_aligned(:);

for m = 1:length(MOD_SCHEMES)
    mod_scheme = MOD_SCHEMES{m};
    rec_var_name_piano = sprintf('M_rec_%s_%s', mod_scheme, sig_name_piano);
    
    % Get Received Signal (M_rec)
    M_rec_piano = evalin('base', rec_var_name_piano);
    M_rec_piano = M_rec_piano(:); 
    
    % Ensure M_rec length matches L_ALIGNED (trimming)
    M_rec_piano_aligned = M_rec_piano(1:L_ALIGNED);
    
    % Calculate and store NMSE in Row 1
    NMSE_RESULTS(1, m) = calculate_nmse(m_orig_piano_aligned, M_rec_piano_aligned);
end

% 3. GUITAR CALCULATION BLOCK
sig_name_guitar = 'guitar';
orig_var_name_guitar = [sig_name_guitar, '_norm'];
m_orig_guitar = evalin('base', orig_var_name_guitar);
m_orig_guitar_aligned = m_orig_guitar(1:L_ALIGNED);
m_orig_guitar_aligned = m_orig_guitar_aligned(:);

for m = 1:length(MOD_SCHEMES)
    mod_scheme = MOD_SCHEMES{m};
    rec_var_name_guitar = sprintf('M_rec_%s_%s', mod_scheme, sig_name_guitar);
    
    % Get Received Signal (M_rec)
    M_rec_guitar = evalin('base', rec_var_name_guitar);
    M_rec_guitar = M_rec_guitar(:); 
    
    % Ensure M_rec length matches L_ALIGNED (trimming)
    M_rec_guitar_aligned = M_rec_guitar(1:L_ALIGNED);
    
    % Calculate and store NMSE in Row 2
    NMSE_RESULTS(2, m) = calculate_nmse(m_orig_guitar_aligned, M_rec_guitar_aligned);
end

% 4. Display Results Table (in dB)
SIGNAL_NAMES_SHORT = {'Piano', 'Guitar'};
column_titles = [{'Signal'}, MOD_SCHEMES];
NMSE_dB = 10 * log10(NMSE_RESULTS);
NMSE_TABLE_dB = array2table([SIGNAL_NAMES_SHORT(:), num2cell(NMSE_dB)], 'VariableNames', column_titles);

disp('Reconstruction Error Results in dB for Piano and Guitar');
disp(NMSE_TABLE_dB);