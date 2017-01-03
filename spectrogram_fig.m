% parameters
window = 512; noverlap = 256; F = 0:500; fs = (1/dt)*1000;

%% Periodic
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(stimArt));
[nSignal_clean,sysInput_clean] = WobbleOscillator(N,T,dt,stimArt_clean,...
    responseInput,sysAmp);
signals = {time,stimVec,nSignal_clean,nSignals_blank{3},...
    nSignals_comb{3},nSignals_template{3},nSignals_FIR{3},...
    nSignals_IIR{3},nSignals_Kalman{3}};
plotSpectrogram(signals,window,noverlap,F,fs);

%% Poisson
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(pStimArt));
[nSignal_clean,sysInput_clean] = WobbleOscillator(N,T,dt,stimArt_clean,...
    pResponseInput,sysAmp);
signals = {time,pStimVec,nSignal_clean,nSignals_blank{5},...
    nSignals_comb{5},nSignals_template{5},nSignals_FIR{5},...
    nSignals_IIR{5},nSignals_Kalman{5}};
plotSpectrogram(signals,window,noverlap,F,fs);