% parameters
window = 64; noverlap = 32; F = 0:500; 
% window = 1024;  noverlap = 512; F = 0:0.5:500;
% window = 4096; noverlap = 2048; F = 0:500; 

%% Periodic
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
signals = {PeriodicStimData(:,2),nSignals_blank{2},nSignals_comb{2},...
    nSignals_template{2},nSignals_FIR{2},nSignals_Kalman{2}};
plotSpectrogram_invivo(signals,window,noverlap,F,fs1);
% signals = {p_time,p_stimVec,PeriodicStimData(:,2),nSignals_blank{2},nSignals_comb{2},...
%     nSignals_template{2},nSignals_FIR{2},nSignals_Kalman{2}};
% plotSpectrogram_invivo2(signals,window,noverlap,F,fs1);

%% Poisson (NOT USED)
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
% signals = {r_time,r_stimVec,RandomStimData(:,2),nSignals_blank{4},nSignals_comb{4},...
%     nSignals_template{4},nSignals_FIR{4},nSignals_Kalman{4}};
% plotSpectrogram_invivo2(signals,window,noverlap,F,fs1);