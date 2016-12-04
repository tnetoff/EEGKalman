% parameters
window = 512; noverlap = 256; F = 0:500; 

%% Periodic
% Generate neural signal with the stim response but with the stimulation
% absent from the signal

signals = {p_time,p_stimVec,nSignals_comb{1},...
    nSignals_template{1},nSignals_IIR{1},nSignals_FIR{1},...
    nSignals_Kalman{1}};
plotSpectrogram_invivo(signals,window,noverlap,F,fs1);

%% Poisson
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
signals = {r_time,r_stimVec,nSignals_comb{2},...
    nSignals_template{2},nSignals_IIR{2},nSignals_FIR{2},...
    nSignals_Kalman{2}};
plotSpectrogram(signals,window,noverlap,F,fs1);