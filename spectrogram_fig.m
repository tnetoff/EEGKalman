% parameters
window = 512; noverlap = 256; F = 0:10:1000; fs = (1/dt)*1000;

%% Periodic
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(stimArt));
signals = {time,nSignals{2},nSignals{6},nSignals_blank{3},...
    nSignals_comb{3},nSignals_template{3},nSignals_FIR{3},nSignals_Kalman{3}};
plotSpectrogram(signals,window,noverlap,F,fs);

%% Poisson
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(pStimArt));
signals = {time,nSignals{3},nSignals{7},nSignals_blank{6},...
    nSignals_comb{6},nSignals_template{6},nSignals_FIR{6},nSignals_Kalman{6}};
plotSpectrogram(signals,window,noverlap,F,fs);

%% Format figures
figure_format;