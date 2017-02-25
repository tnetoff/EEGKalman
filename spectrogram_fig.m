% parameters
window = 512; noverlap = 256; F = 0:1000; fs = (1/dt)*1000;

%% Periodic
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(stimArt));
[nSignal_clean,sysInput_clean,nSignal_true] = WobbleOscillator(N,T,dt,stimArt_clean,...
    responseInput,sysAmp);
signals = {time,stimVec,nSignal_true,nSignals_blank{3},...
    nSignals_comb{3},nSignals_template{3},nSignals_FIR{3},nSignals_Kalman{3}};
plotSpectrogram(signals,window,noverlap,F,fs);

%% Poisson
% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(pStimArt));
[nSignal_clean,sysInput_clean,nSignal_true] = WobbleOscillator(N,T,dt,stimArt_clean,...
    pResponseInput,sysAmp);
signals = {time,pStimVec,nSignal_true,nSignals_blank{6},...
    nSignals_comb{6},nSignals_template{6},nSignals_FIR{6},nSignals_Kalman{6}};
plotSpectrogram(signals,window,noverlap,F,fs);

%% Format figures
figure_format;