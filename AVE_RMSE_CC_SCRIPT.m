clear all; close all; clc;

%% Non stationary stim amp
list = dir('Simulation_Data/Switching_Stim_Amp_2');
nSim = length(list)-2;

% RMSE vector
RMSE_period_drift = zeros(nSim,6);
RMSE_poisson_drift = zeros(nSim,6);

RMSE_period_drift_noise = zeros(nSim,6);
RMSE_poisson_drift_noise = zeros(nSim,6);

% Run time vector
RT_period_drift = zeros(nSim,6);
RT_poisson_drift = zeros(nSim,6);

for z = 3:nSim+2
% Run all filters for all simulation data files
% Load simulated poisson and periodic stim
load(strcat('Simulation_Data/Switching_Stim_Amp_2/',list(z).name));

% Calculate time vector from the time step and number of sample points
time = (0:dt:dt*N-dt)./1000;

% Generate simulated neural signal using periodic stimulation
rng('default'); % Seed rng
[nSignal_period,sysInput_period] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);
    
% Generate simulated neural signal using Poisson stimulation
rng('default'); % Seed rng
[nSignal_poisson,sysInput_poisson] = WobbleOscillator(N,T,dt,pStimArt,...
    pResponseInput,sysAmp);

% Generate neural signal with the stim response but with the stimulation
% absent from the signal and no measurement noise(Periodic)
rng('default'); 
stimArt_clean = zeros(size(stimArt));
[nSignal_period_clean,~,nSignal_period_true] = WobbleOscillator(N,T,dt,...
    stimArt_clean,responseInput,sysAmp);

% Generate neural signal with the stim response but with the stimulation
% absent from the signal and no measurement noise(Poisson)
rng('default');
[nSignal_poisson_clean,~,nSignal_poisson_true] = WobbleOscillator(N,T,dt,...
    stimArt_clean,pResponseInput,sysAmp);

% Store all oscillations in a cell variable
nSignals = {nSignal_period,nSignal_period_clean,nSignal_period_true,...
    nSignal_poisson,nSignal_poisson_clean,nSignal_poisson_true};

%% Blanking filter
% Periodic Stim
[nSignals_blank{1},RT_period_drift(z-2,1)] = ...
    blanking_filt(nSignals{1},stimTime,respDelay);

% Poisson Stim
[nSignals_blank{2},RT_poisson_drift(z-2,1)] = ...
    blanking_filt(nSignals{4},pStimTime,respDelay);

% Calculate root mean square error with measurement noise
RMSE_period_drift_noise(z-2,1) = RMSE(nSignals_blank{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_drift_noise(z-2,1) = RMSE(nSignals_blank{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_drift(z-2,1) = RMSE(nSignals_blank{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_drift(z-2,1) = RMSE(nSignals_blank{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% Comb filter
% Periodic Stim
[nSignals_comb{1},RT_period_drift(z-2,2)] = comb_filt(nSignals{1},...
    stimTime,1/(respDelay*3));

% Poisson Stim
[nSignals_comb{2},RT_poisson_drift(z-2,2)] = comb_filt(nSignals{4},...
    pStimTime,1/(respDelay*3));

% Calculate RMSE with measurement noise
RMSE_period_drift_noise(z-2,2) = RMSE(nSignals_comb{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_drift_noise(z-2,2) = RMSE(nSignals_comb{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate RMSE without measurement noise
RMSE_period_drift(z-2,2) = RMSE(nSignals_comb{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_drift(z-2,2) = RMSE(nSignals_comb{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% Template
% Get template for periodic stim
ind = find(stimTime<round(200000/3));
StimResp = zeros(length(ind),respDelay);
for i=1:length(ind)
    StimResp(i,:)=nSignals{1}(stimTime(ind(i)):...
        stimTime(ind(i))+respDelay-1);
end
template{1} = mean(StimResp,1);

% Get template for poisson stim
ind = find(pStimTime<round(200000/3));
StimResp = zeros(length(ind),respDelay);
for i=1:length(ind)
    StimResp(i,:)=nSignals{4}(pStimTime(ind(i)):...
        pStimTime(ind(i))+respDelay-1);
end
template{2} = mean(StimResp,1);

% Periodic Stim
[nSignals_template{1},RT_period_drift(z-2,3)] = ...
    template_filt(nSignals{1},stimTime,respDelay,template{1});

% Poisson Stim
[nSignals_template{2},RT_poisson_drift(z-2,3)] = ...
    template_filt(nSignals{4},pStimTime,respDelay,template{2});

% Calculate root mean square error with measurement noise
RMSE_period_drift_noise(z-2,3) = RMSE(nSignals_template{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_drift_noise(z-2,3) = RMSE(nSignals_template{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_drift(z-2,3) = RMSE(nSignals_template{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_drift(z-2,3) = RMSE(nSignals_template{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% FIR
% order_FIR = 50; LR_FIR = 0.09;
order_FIR = respDelay; LR_FIR = 0.1;
% Periodic Stim
[~,nSignals_FIR{1},RT_period_drift(z-2,4)] = aFIR_filt(nSignals{1},...
    stimVec,order_FIR,LR_FIR);

% Poisson Stim
[~,nSignals_FIR{2},RT_poisson_drift(z-2,4)] = aFIR_filt(nSignals{4},...
    pStimVec,order_FIR,LR_FIR);

% Calculate root mean square error with measurement noise
RMSE_period_drift_noise(z-2,4) = RMSE(nSignals_FIR{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_drift_noise(z-2,4) = RMSE(nSignals_FIR{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_drift(z-2,4) = RMSE(nSignals_FIR{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_drift(z-2,4) = RMSE(nSignals_FIR{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% IIR
order_IIR = respDelay/2; LR_IIR = 0.001;

% Periodic stim
[~,nSignals_IIR{1},RT_period_drift(z-2,5)] = aIIR_filt(nSignals{1},...
    stimVec,order_IIR,LR_IIR);

% Poisson stim
[~,nSignals_IIR{2},RT_poisson_drift(z-2,5)] = aIIR_filt(nSignals{4},...
    pStimVec,order_IIR,LR_IIR);

% Calculate root mean square error with measurement noise
RMSE_period_drift_noise(z-2,5) = RMSE(nSignals_IIR{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_drift_noise(z-2,5) = RMSE(nSignals_IIR{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_drift(z-2,5) = RMSE(nSignals_IIR{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_drift(z-2,5) = RMSE(nSignals_IIR{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% Kalman
% PERIODIC INPUT
[nSignals_Kalman{1},~,RT_period_drift(z-2,6)] = Kalman_filt(nSignals{1},...
    stimTime,stimVec,stimArt,(1/dt)*1000,respDelay);

% POISSON INPUT
[nSignals_Kalman{2},~,RT_poisson_drift(z-2,6)] = Kalman_filt(nSignals{4},...
    pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay);

% Calculate root mean square error with measurement noise
RMSE_period_drift_noise(z-2,6) = RMSE(nSignals_Kalman{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_drift_noise(z-2,6) = RMSE(nSignals_Kalman{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_drift(z-2,6) = RMSE(nSignals_Kalman{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_drift(z-2,6) = RMSE(nSignals_Kalman{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

% Since Kalman just doesn't follow the trace even outside of the stimulus
% artifact, run the Kalman filter on the clean data set and subtract that
% error from the RMSE of the Kalman filter run on the trace with
% stimulation artifact.
% PERIODIC INPUT
stimVec_clean = zeros(size(stimVec));
[Kalman_period_clean_noise] = Kalman_filt(nSignals{2},...
    stimTime,stimVec_clean,stimArt,(1/dt)*1000,respDelay);
[Kalman_period_clean] = Kalman_filt(nSignals{3},...
    stimTime,stimVec_clean,stimArt,(1/dt)*1000,respDelay);

% POISSON INPUT
pStimVec_clean = zeros(size(pStimVec));
[Kalman_poisson_clean_noise] = Kalman_filt(nSignals{5},...
    pStimTime,pStimVec_clean,stimArt,(1/dt)*1000,respDelay);
[Kalman_poisson_clean] = Kalman_filt(nSignals{6},...
    pStimTime,pStimVec_clean,stimArt,(1/dt)*1000,respDelay);

% Subtract RMSE error from previously calculated RMSE without measurement
% noise
RMSE_period_drift(z-2,6) = RMSE_period_drift(z-2,6) - RMSE(nSignals{3}(110000:end-1500),...
    Kalman_period_clean(110000:end-1500));
RMSE_poisson_drift(z-2,6) = RMSE_poisson_drift(z-2,6) - RMSE(nSignals{6}(110000:end-1500),...
    Kalman_poisson_clean(110000:end-1500));

% Subtract RMSE error from previously calculated RMSE with measurement
% noise
RMSE_period_drift_noise(z-2,6) = RMSE_period_drift_noise(z-2,6) - RMSE(nSignals{2}(110000:end-1500),...
    Kalman_period_clean_noise(110000:end-1500));
RMSE_poisson_drift_noise(z-2,6) = RMSE_poisson_drift_noise(z-2,6) - RMSE(nSignals{5}(110000:end-1500),...
    Kalman_poisson_clean_noise(110000:end-1500));
end

%% Stationary Stim Amp
list = dir('Simulation_Data/Constant_Stim_Amp');
% list = dir('Simulation_Data/High_Freq');
nSim = length(list)-2;

% RMSE vector
RMSE_period_const = zeros(nSim,6);
RMSE_poisson_const = zeros(nSim,6);

RMSE_period_const_noise = zeros(nSim,6);
RMSE_poisson_const_noise = zeros(nSim,6);

% Run time vector
RT_period_const = zeros(nSim,6);
RT_poisson_const = zeros(nSim,6);

for z = 3:nSim+2
% Run all filters for all simulation data files
% Load simulated poisson and periodic stim
load(strcat('Simulation_Data/Constant_Stim_Amp/',list(z).name));

% Generate simulated neural signal using periodic stimulation
rng('default'); % Seed rng
[nSignal_period,sysInput_period] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);
    
% Generate simulated neural signal using Poisson stimulation
rng('default'); % Seed rng
[nSignal_poisson,sysInput_poisson] = WobbleOscillator(N,T,dt,pStimArt,...
    pResponseInput,sysAmp);

% Generate neural signal with the stim response but with the stimulation
% absent from the signal (Periodic)
rng('default'); 
stimArt_clean = zeros(size(stimArt));
[nSignal_period_clean,~,nSignal_period_true] = WobbleOscillator(N,T,dt,stimArt_clean,...
    responseInput,sysAmp);

% Generate neural signal with the stim response but with the stimulation
% absent from the signal (Poisson)
rng('default');
[nSignal_poisson_clean,~,nSignal_poisson_true] = WobbleOscillator(N,T,dt,...
    stimArt_clean,pResponseInput,sysAmp);

% Store all oscillations in a cell variable
nSignals = {nSignal_period,nSignal_period_clean,nSignal_period_true,...
    nSignal_poisson,nSignal_poisson_clean,nSignal_poisson_true};

%% Blanking filter
% Periodic Stim
[nSignals_blank{1},RT_period_drift(z-2,1)] = ...
    blanking_filt(nSignals{1},stimTime,respDelay);

% Poisson Stim
[nSignals_blank{2},RT_poisson_drift(z-2,1)] = ...
    blanking_filt(nSignals{4},pStimTime,respDelay);

% Calculate root mean square error with measurement noise
RMSE_period_const_noise(z-2,1) = RMSE(nSignals_blank{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_const_noise(z-2,1) = RMSE(nSignals_blank{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_const(z-2,1) = RMSE(nSignals_blank{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_const(z-2,1) = RMSE(nSignals_blank{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% Comb filter
% Periodic Stim
[nSignals_comb{1},RT_period_drift(z-2,2)] = comb_filt(nSignals{1},...
    stimTime,1/(respDelay*3));

% Poisson Stim
[nSignals_comb{2},RT_poisson_drift(z-2,2)] = comb_filt(nSignals{4},...
    pStimTime,1/(respDelay*3));

% Calculate RMSE with measurement noise
RMSE_period_const_noise(z-2,2) = RMSE(nSignals_comb{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_const_noise(z-2,2) = RMSE(nSignals_comb{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate RMSE without measurement noise
RMSE_period_const(z-2,2) = RMSE(nSignals_comb{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_const(z-2,2) = RMSE(nSignals_comb{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% Template
% Get template for periodic stim
ind = find(stimTime<round(200000/3));
StimResp = zeros(length(ind),respDelay);
for i=1:length(ind)
    StimResp(i,:)=nSignals{1}(stimTime(ind(i)):...
        stimTime(ind(i))+respDelay-1);
end
template{1} = mean(StimResp,1);

% Get template for poisson stim
ind = find(pStimTime<round(200000/3));
StimResp = zeros(length(ind),respDelay);
for i=1:length(ind)
    StimResp(i,:)=nSignals{4}(pStimTime(ind(i)):...
        pStimTime(ind(i))+respDelay-1);
end
template{2} = mean(StimResp,1);

% Periodic Stim
[nSignals_template{1},RT_period_drift(z-2,3)] = ...
    template_filt(nSignals{1},stimTime,respDelay,template{1});

% Poisson Stim
[nSignals_template{2},RT_poisson_drift(z-2,3)] = ...
    template_filt(nSignals{4},pStimTime,respDelay,template{2});

% Calculate root mean square error with measurement noise
RMSE_period_const_noise(z-2,3) = RMSE(nSignals_template{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_const_noise(z-2,3) = RMSE(nSignals_template{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_const(z-2,3) = RMSE(nSignals_template{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_const(z-2,3) = RMSE(nSignals_template{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% FIR
order_FIR = 100; LR_FIR = 0.8;
nSignals_FIR = cell(1,6);
nSignals_FIR{1} = nSignals{4};
nSignals_FIR{4} = nSignals{5};

% Periodic Stim
[~,nSignals_FIR{1},RT_period_drift(z-2,4)] = aFIR_filt(nSignals{1},...
    stimVec,order_FIR,LR_FIR);

% Poisson Stim
[~,nSignals_FIR{2},RT_poisson_drift(z-2,4)] = aFIR_filt(nSignals{4},...
    pStimVec,order_FIR,LR_FIR);

% Calculate root mean square error with measurement noise
RMSE_period_const_noise(z-2,4) = RMSE(nSignals_FIR{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_const_noise(z-2,4) = RMSE(nSignals_FIR{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_const(z-2,4) = RMSE(nSignals_FIR{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_const(z-2,4) = RMSE(nSignals_FIR{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% IIR
order_IIR = 30; LR_IIR = 0.001;

% Periodic stim
[~,nSignals_IIR{1},RT_period_drift(z-2,5)] = aIIR_filt(nSignals{1},...
    stimVec,order_IIR,LR_IIR);

% Poisson stim
[~,nSignals_IIR{2},RT_poisson_drift(z-2,5)] = aIIR_filt(nSignals{4},...
    pStimVec,order_IIR,LR_IIR);

% Calculate root mean square error with measurement noise
RMSE_period_const_noise(z-2,5) = RMSE(nSignals_IIR{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_const_noise(z-2,5) = RMSE(nSignals_IIR{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_const(z-2,5) = RMSE(nSignals_IIR{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_const(z-2,5) = RMSE(nSignals_IIR{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

%% Kalman
% PERIODIC INPUT
[nSignals_Kalman{1},~,RT_period_drift(z-2,6)] = Kalman_filt(nSignals{1},...
    stimTime,stimVec,stimArt,(1/dt)*1000,respDelay);

% POISSON INPUT
[nSignals_Kalman{2},~,RT_poisson_drift(z-2,6)] = Kalman_filt(nSignals{4},...
    pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay);

% Calculate root mean square error with measurement noise
RMSE_period_const_noise(z-2,6) = RMSE(nSignals_Kalman{1}(110000:end-1500),...
    nSignals{2}(110000:end-1500));
RMSE_poisson_const_noise(z-2,6) = RMSE(nSignals_Kalman{2}(110000:end-1500),...
    nSignals{5}(110000:end-1500));

% Calculate root mean square error without measurement noise
RMSE_period_const(z-2,6) = RMSE(nSignals_Kalman{1}(110000:end-1500),...
    nSignals{3}(110000:end-1500));
RMSE_poisson_const(z-2,6) = RMSE(nSignals_Kalman{2}(110000:end-1500),...
    nSignals{6}(110000:end-1500));

% Since Kalman just doesn't follow the trace even outside of the stimulus
% artifact, run the Kalman filter on the clean data set and subtract that
% error from the RMSE of the Kalman filter run on the trace with
% stimulation artifact.
% PERIODIC INPUT
stimVec_clean = zeros(size(stimVec));
[Kalman_period_clean_noise] = Kalman_filt(nSignals{2},...
    stimTime,stimVec_clean,stimArt,(1/dt)*1000,respDelay);
[Kalman_period_clean] = Kalman_filt(nSignals{3},...
    stimTime,stimVec_clean,stimArt,(1/dt)*1000,respDelay);

% POISSON INPUT
pStimVec_clean = zeros(size(pStimVec));
[Kalman_poisson_clean_noise] = Kalman_filt(nSignals{5},...
    pStimTime,pStimVec_clean,stimArt,(1/dt)*1000,respDelay);
[Kalman_poisson_clean] = Kalman_filt(nSignals{6},...
    pStimTime,pStimVec_clean,stimArt,(1/dt)*1000,respDelay);

% Subtract RMSE error from previously calculated RMSE without measurement
% noise
RMSE_period_const(z-2,6) = RMSE_period_const(z-2,6) - RMSE(nSignals{3}(110000:end-1500),...
    Kalman_period_clean(110000:end-1500));
RMSE_poisson_const(z-2,6) = RMSE_poisson_const(z-2,6) - RMSE(nSignals{6}(110000:end-1500),...
    Kalman_poisson_clean(110000:end-1500));

% Subtract RMSE error from previously calculated RMSE with measurement
% noise
RMSE_period_const_noise(z-2,6) = RMSE_period_const_noise(z-2,6) - RMSE(nSignals{2}(110000:end-1500),...
    Kalman_period_clean_noise(110000:end-1500));
RMSE_poisson_const_noise(z-2,6) = RMSE_poisson_const_noise(z-2,6) - RMSE(nSignals{5}(110000:end-1500),...
    Kalman_poisson_clean_noise(110000:end-1500));
end

% Plot RMSE
figure; hold on;
plot(1:6,mean(RMSE_period_drift,1),'--ok','Linewidth',2,'markersize',8); 
plot(1:6,mean(RMSE_period_const,1),'-ok','linewidth',2,'markersize',8);
plot(1:6,mean(RMSE_poisson_drift,1),'--xr','Linewidth',2,'markersize',8);
plot(1:6,mean(RMSE_poisson_const,1),'-xr','linewidth',2,'markersize',8);
hold off;
leg_hand = legend('Periodic Non-Stationary','Periodic Stationary',...
    'Poisson Non-Stationary','Poisson Stationary');
set(leg_hand,'box','off','fontsize',8);
xlabel('Algorithm','fontsize',14); ylabel('RMSE','fontsize',14); title('RMSE without measurement noise');
set(gca,'xtick',[1:6],'xticklabel',...
    {'Blanking','Comb','Template','FIR','IIR','Kalman'},'MinorGridAlpha',0.60);
grid minor;


figure; hold on;
plot(1:6,mean(RMSE_period_drift_noise,1),'--ok','Linewidth',2,'markersize',8); 
plot(1:6,mean(RMSE_period_const_noise,1),'-ok','linewidth',2,'markersize',8);
plot(1:6,mean(RMSE_poisson_drift_noise,1),'--xr','Linewidth',2,'markersize',8);
plot(1:6,mean(RMSE_poisson_const_noise,1),'-xr','linewidth',2,'markersize',8);
hold off;
leg_hand = legend('Periodic Non-Stationary','Periodic Stationary',...
    'Poisson Non-Stationary','Poisson Stationary');
set(leg_hand,'box','off','fontsize',8);
xlabel('Algorithm','fontsize',14); ylabel('RMSE','fontsize',14); title('RMSE with measurement noise');
set(gca,'xtick',[1:6],'xticklabel',...
    {'Blanking','Comb','Template','FIR','IIR','Kalman'},'MinorGridAlpha',0.60);
grid minor;

% errorbar(1:6,mean(RMSE_period_const,1),std(RMSE_period_const,0,1),'-ok','markersize',6);
% errorbar(1:6,mean(RMSE_period_drift,1),std(RMSE_period_drift,0,1),'--ok','markersize',6);
% errorbar(1:6,mean(RMSE_poisson_const,1),std(RMSE_poisson_const,0,1),'-xr','markersize',6);
% errorbar(1:6,mean(RMSE_poisson_drift,1),std(RMSE_poisson_drift,0,1),'--xr','markersize',6);
% hold off;
% legend('Periodic Constant Stim Amp','Periodic Changing Stim Amp',...
%     'Poisson Constant Stim Amp','Poisson Changing Stim Amp');
% legend('boxoff');

% filter_titles = {'Comb','Template','IIR','FIR','Kalman'};
% boxplot(RMSE_period,filter_titles,'positions',1:5,'width',0.18); hold on;
% boxplot(RMSE_poisson,filter_titles,'positions',1.3:5.3,'width',0.18); hold off;
% leg_hand = legend('Periodic','Poisson');
% set(leg_hand,'box','off','fontsize',8);
% set(gca','ylim',[0,8.5]);

%% Plot run time
figure;
RT = [RT_period_const;RT_period_drift;RT_poisson_const;...
    RT_poisson_drift];
plot(1:6,mean(RT).*1000,'ok','Linewidth',2);
xlabel('Algorithm','fontsize',14); ylabel('Computational Cost, msec',...
    'fontsize',14);
% leg_hand = legend('Periodic','Poisson','location','northwest');
% set(leg_hand,'box','off','fontsize',8);
set(gca,'XTick',1:6,'Xticklabel',{'Blanking','Comb','Template','FIR','IIR','Kalman'});
set(gca','xlim',[0.5 6.5],'yscale','log');
grid minor

%% Format the images to my liking
figure_format;

%% Run multiple analysis anova
fprintf('ANOVA RMSE Periodic Constant\n');
fprintf('-------------------------------\n\n');
[p,tbl,stat] = anova1(RMSE_period_const);
multcompare(stat)

fprintf('ANOVA RMSE Poisson Constant\n');
fprintf('-------------------------------\n\n');
[p,tbl,stat] = anova1(RMSE_poisson_const);
multcompare(stat)

fprintf('ANOVA RMSE Periodic Drift\n');
fprintf('-------------------------------\n\n');
[p,tbl,stat] = anova1(RMSE_period_drift);
multcompare(stat)

fprintf('ANOVA RMSE Poisson Drift\n');
fprintf('-------------------------------\n\n');
[p,tbl,stat] = anova1(RMSE_poisson_drift);
multcompare(stat)