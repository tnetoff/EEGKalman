clear all; close all; clc;

%% Non stationary stim amp
list = dir('Simulation_Data/Switching_Stim_Amp_2');
nSim = length(list)-2;

% Cross correlation vectors
XC_period_drift = zeros(nSim,6);
XC_poisson_drift = zeros(nSim,6);

XC_period_drift_noise = zeros(nSim,6);
XC_poisson_drift_noise = zeros(nSim,6);

% RMSE vectors
RMSE_period_drift = zeros(nSim,6);
RMSE_poisson_drift = zeros(nSim,6);

RMSE_period_drift_noise = zeros(nSim,6);
RMSE_poisson_drift_noise = zeros(nSim,6);

% Run time vector
RT_period_drift = zeros(nSim,6);
RT_poisson_drift = zeros(nSim,6);

% Number of stim vector
nStim_period_drift = zeros(nSim,1);
nStim_poisson_drift = zeros(nSim,1);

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
    
    % Store number of stim artifacts to remove
    nStim_period_drift(z-2) = length(stimTime);
    nStim_poisson_drift(z-2) = length(pStimTime);
    
    %% Blanking filter
    % Periodic Stim
    [nSignals_blank{1},RT_period_drift(z-2,1)] = ...
        blanking_filt(nSignals{1},stimTime,respDelay);
    
    % Poisson Stim
    [nSignals_blank{2},RT_poisson_drift(z-2,1)] = ...
        blanking_filt(nSignals{4},pStimTime,respDelay);
    
    %% Comb filter
    % Periodic Stim
    [nSignals_comb{1},RT_period_drift(z-2,2)] = comb_filt(nSignals{1},...
        stimTime,1/(respDelay*3));
    
    % Poisson Stim
    [nSignals_comb{2},RT_poisson_drift(z-2,2)] = comb_filt(nSignals{4},...
        pStimTime,1/(respDelay*3));
    
    %% Template
    % Get template for periodic stim
    ind = find(stimTime<400000);
    StimResp = zeros(length(ind),respDelay);
    for i=1:length(ind)
        StimResp(i,:)=nSignals{1}(stimTime(ind(i)):...
            stimTime(ind(i))+respDelay-1);
    end
    template{1} = mean(StimResp,1);
    
    % Get template for poisson stim
    ind = find(pStimTime<400000);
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
    
    %% FIR
    % order_FIR = 50; LR_FIR = 0.09;
    order_FIR = 50; LR_FIR = 0.5;
    LR_FIR = LR_FIR*normrnd(1,0.1);
    
    % Periodic Stim
    [~,nSignals_FIR{1},RT_period_drift(z-2,4)] = aFIR_filt(nSignals{1},...
        stimVec,order_FIR,LR_FIR);
    
    % Poisson Stim
    [~,nSignals_FIR{2},RT_poisson_drift(z-2,4)] = aFIR_filt(nSignals{4},...
        pStimVec,order_FIR,LR_FIR);
    
    %% IIR
    order_IIR = 25; LR_IIR = 0.0003;
    
    % Periodic stim
    [~,nSignals_IIR{1},RT_period_drift(z-2,5)] = aIIR_filt(nSignals{1},...
        stimVec,order_IIR,LR_IIR);
    
    % Poisson stim
    [~,nSignals_IIR{2},RT_poisson_drift(z-2,5)] = aIIR_filt(nSignals{4},...
        pStimVec,order_IIR,LR_IIR);
    
    %% Kalman
    %     noiseVal = [1e-10,1e-10,1e-2];  % Kalman true signal
    noiseVal = [1e-10,1e-5,1e-2];  % Kalman true signal
    tau = 8.6859;
    
    % PERIODIC INPUT
    [nSignals_Kalman{1,1},~,RT_period_drift(z-2,6)] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    % POISSON INPUT
    [nSignals_Kalman{1,2},~,RT_poisson_drift(z-2,6)] = Kalman_filt(nSignals{4},nSignals{5},...
        pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    noiseVal = [1e-10,1e-2,1e-10];  % Kalman clean signal
    % PERIODIC INPUT
    [nSignals_Kalman{2,1}] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    % POISSON INPUT
    [nSignals_Kalman{2,2}] = Kalman_filt(nSignals{4},nSignals{5},...
        pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    %% Calculate cross-correlation of the filtered signals
    % PERIODIC
    C = zeros(1,6);
    D = zeros(1,6);
    E = zeros(1,6);
    F = zeros(1,6);
    startInd = 300000;
    
    blankingR = corrcoef(nSignals_blank{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,1) = blankingR(1,2);
    E(1,1) = RMSE(nSignals_blank{1}(startInd:end),nSignals{2}(startInd:end));
    
    combR = corrcoef(nSignals_comb{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,2) = combR(1,2);
    E(1,2) = RMSE(nSignals_comb{1}(startInd:end),nSignals{2}(startInd:end));
    
    templateR = corrcoef(nSignals_template{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,3) = templateR(1,2);
    E(1,3) = RMSE(nSignals_template{1}(startInd:end),nSignals{2}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,4) = FIRR(1,2);
    E(1,4) = RMSE(nSignals_FIR{1}(startInd:end),nSignals{2}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,5) = IIRR(1,2);
    E(1,5) = RMSE(nSignals_IIR{1}(startInd:end),nSignals{2}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{2,1}(startInd:end),nSignals{2}(startInd:end));
    C(1,6) = KalmanR(1,2);
    E(1,6) = RMSE(nSignals_Kalman{2,1}(startInd:end),nSignals{2}(startInd:end));
    
    blankingR = corrcoef(nSignals_blank{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,1) = blankingR(1,2);
    F(1,1) = RMSE(nSignals_blank{1}(startInd:end),nSignals{3}(startInd:end));
    
    combR = corrcoef(nSignals_comb{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,2) = combR(1,2);
    F(1,2) = RMSE(nSignals_comb{1}(startInd:end),nSignals{3}(startInd:end));
    
    templateR = corrcoef(nSignals_template{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,3) = templateR(1,2);
    F(1,3) = RMSE(nSignals_template{1}(startInd:end),nSignals{3}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,4) = FIRR(1,2);
    F(1,4) = RMSE(nSignals_FIR{1}(startInd:end),nSignals{3}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,5) = IIRR(1,2);
    F(1,5) = RMSE(nSignals_IIR{1}(startInd:end),nSignals{3}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{1,1}(startInd:end),nSignals{3}(startInd:end));
    D(1,6) = KalmanR(1,2);
    F(1,6) = RMSE(nSignals_Kalman{1,1}(startInd:end),nSignals{3}(startInd:end));
    
    XC_period_drift_noise(z-2,:) = mean(C,1,'omitnan');
    XC_period_drift(z-2,:) = mean(D,1,'omitnan');
    RMSE_period_drift_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_period_drift(z-2,:) = mean(F,1,'omitnan');
    
    % Poisson
    C = zeros(1,6);
    D = zeros(1,6);
    E = zeros(1,6);
    F = zeros(1,6);
    
    blankingR = corrcoef(nSignals_blank{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,1) = blankingR(1,2);
    E(1,1) = RMSE(nSignals_blank{2}(startInd:end),nSignals{5}(startInd:end));
    
    combR = corrcoef(nSignals_comb{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,2) = combR(1,2);
    E(1,2) = RMSE(nSignals_comb{2}(startInd:end),nSignals{5}(startInd:end));
    
    templateR = corrcoef(nSignals_template{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,3) = templateR(1,2);
    E(1,3) = RMSE(nSignals_template{2}(startInd:end),nSignals{5}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,4) = FIRR(1,2);
    E(1,4) = RMSE(nSignals_FIR{2}(startInd:end),nSignals{5}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,5) = IIRR(1,2);
    E(1,5) = RMSE(nSignals_IIR{2}(startInd:end),nSignals{5}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{2,2}(startInd:end),nSignals{5}(startInd:end));
    C(1,6) = KalmanR(1,2);
    E(1,6) = RMSE(nSignals_Kalman{2,2}(startInd:end),nSignals{5}(startInd:end));
    
    blankingR = corrcoef(nSignals_blank{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,1) = blankingR(1,2);
    F(1,1) = RMSE(nSignals_blank{2}(startInd:end),nSignals{6}(startInd:end));
    
    combR = corrcoef(nSignals_comb{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,2) = combR(1,2);
    F(1,2) = RMSE(nSignals_comb{2}(startInd:end),nSignals{6}(startInd:end));
    
    templateR = corrcoef(nSignals_template{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,3) = templateR(1,2);
    F(1,3) = RMSE(nSignals_template{2}(startInd:end),nSignals{6}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,4) = FIRR(1,2);
    F(1,4) = RMSE(nSignals_FIR{2}(startInd:end),nSignals{6}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,5) = IIRR(1,2);
    F(1,5) = RMSE(nSignals_IIR{2}(startInd:end),nSignals{6}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{1,2}(startInd:end),nSignals{6}(startInd:end));
    D(1,6) = KalmanR(1,2);
    F(1,6) = RMSE(nSignals_Kalman{1,2}(startInd:end),nSignals{6}(startInd:end));
    
    XC_poisson_drift_noise(z-2,:) = mean(C,1,'omitnan');
    XC_poisson_drift(z-2,:) = mean(D,1,'omitnan');
    RMSE_poisson_drift_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_poisson_drift(z-2,:) = mean(F,1,'omitnan');
end

%% Stationary Stim Amp
list = dir('Simulation_Data/Constant_Stim_Amp_2');
nSim = length(list)-2;

% Cross correlation vectors
XC_period_const = zeros(nSim,6);
XC_poisson_const = zeros(nSim,6);

XC_period_const_noise = zeros(nSim,6);
XC_poisson_const_noise = zeros(nSim,6);

% RMSE vectors
RMSE_period_const = zeros(nSim,6);
RMSE_poisson_const = zeros(nSim,6);

RMSE_period_const_noise = zeros(nSim,6);
RMSE_poisson_const_noise = zeros(nSim,6);

% Run time vector
RT_period_const = zeros(nSim,6);
RT_poisson_const = zeros(nSim,6);

% Number of stimulation artifacts
nStim_period_const = zeros(nSim,1);
nStim_poisson_const = zeros(nSim,1);

for z = 3:nSim+2
    % Run all filters for all simulation data files
    % Load simulated poisson and periodic stim
    load(strcat('Simulation_Data/Constant_Stim_Amp_2/',list(z).name));
    respDelayInit = respDelay;
    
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
    
    % Store number of stimulation artifacts
    nStim_period_const(z-2) = length(stimTime);
    nStim_poisson_const(z-2) = length(pStimTime);
    
    %% Blanking filter
    % Periodic Stim
    [nSignals_blank{1},RT_period_const(z-2,1)] = ...
        blanking_filt(nSignals{1},stimTime,respDelay);
    
    % Poisson Stim
    [nSignals_blank{2},RT_poisson_const(z-2,1)] = ...
        blanking_filt(nSignals{4},pStimTime,respDelay);
    
    %% Comb filter
    % Periodic Stim
    [nSignals_comb{1},RT_period_const(z-2,2)] = comb_filt(nSignals{1},...
        stimTime,1/(respDelay*3));
    
    % Poisson Stim
    [nSignals_comb{2},RT_poisson_const(z-2,2)] = comb_filt(nSignals{4},...
        pStimTime,1/(respDelay*3));
    
    %% Template
    % Get template for periodic stim
    ind = find(stimTime<400000);
    StimResp = zeros(length(ind),respDelay);
    for i=1:length(ind)
        StimResp(i,:)=nSignals{1}(stimTime(ind(i)):...
            stimTime(ind(i))+respDelay-1);
    end
    template{1} = mean(StimResp,1);
    
    % Get template for poisson stim
    ind = find(pStimTime<400000);
    StimResp = zeros(length(ind),respDelay);
    for i=1:length(ind)
        StimResp(i,:)=nSignals{4}(pStimTime(ind(i)):...
            pStimTime(ind(i))+respDelay-1);
    end
    template{2} = mean(StimResp,1);
    
    % Periodic Stim
    [nSignals_template{1},RT_period_const(z-2,3)] = ...
        template_filt(nSignals{1},stimTime,respDelay,template{1});
    
    % Poisson Stim
    [nSignals_template{2},RT_poisson_const(z-2,3)] = ...
        template_filt(nSignals{4},pStimTime,respDelay,template{2});
    
    %% FIR
    order_FIR = 50; LR_FIR = 0.5;
    
    nSignals_FIR = cell(1,6);
    nSignals_FIR{1} = nSignals{4};
    nSignals_FIR{4} = nSignals{5};
    
    % Periodic Stim
    [~,nSignals_FIR{1},RT_period_const(z-2,4)] = aFIR_filt(nSignals{1},...
        stimVec,order_FIR,LR_FIR);
    
    % Poisson Stim
    [~,nSignals_FIR{2},RT_poisson_const(z-2,4)] = aFIR_filt(nSignals{4},...
        pStimVec,order_FIR,LR_FIR);
    
    %% IIR
    order_IIR = 20; LR_IIR = 0.0003;
    
    % Periodic stim
    [~,nSignals_IIR{1},RT_period_const(z-2,5)] = aIIR_filt(nSignals{1},...
        stimVec,order_IIR,LR_IIR);
    
    % Poisson stim
    [~,nSignals_IIR{2},RT_poisson_const(z-2,5)] = aIIR_filt(nSignals{4},...
        pStimVec,order_IIR,LR_IIR);
    
    %% Kalman
%     noiseVal = [1e-10,1e-10,1e-2];  % Kalman true signal
    noiseVal = [1e-10,1e-5,1e-2];  % Kalman true signal
%     tau = 0.0869;
    tau = 8.6859;
    
    % PERIODIC INPUT
    [nSignals_Kalman{1,1},~,RT_period_const(z-2,6)] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    % POISSON INPUT
    [nSignals_Kalman{1,2},~,RT_poisson_const(z-2,6)] = Kalman_filt(nSignals{4},nSignals{5},...
        pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    noiseVal = [1e-10,1e-2,1e-10];  % Kalman clean signal
    % PERIODIC INPUT
    [nSignals_Kalman{2,1}] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    % POISSON INPUT
    [nSignals_Kalman{2,2}] = Kalman_filt(nSignals{4},nSignals{5},...
        pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay,noiseVal,tau);
    
    %% Calculate cross-correlation of the filtered signals
    % PERIODIC
    C = zeros(1,6);
    D = zeros(1,6);
    E = zeros(1,6);
    F = zeros(1,6);
    startInd = 300000;
    
    blankingR = corrcoef(nSignals_blank{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,1) = blankingR(1,2);
    E(1,1) = RMSE(nSignals_blank{1}(startInd:end),nSignals{2}(startInd:end));
    
    combR = corrcoef(nSignals_comb{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,2) = combR(1,2);
    E(1,2) = RMSE(nSignals_comb{1}(startInd:end),nSignals{2}(startInd:end));
    
    templateR = corrcoef(nSignals_template{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,3) = templateR(1,2);
    E(1,3) = RMSE(nSignals_template{1}(startInd:end),nSignals{2}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,4) = FIRR(1,2);
    E(1,4) = RMSE(nSignals_FIR{1}(startInd:end),nSignals{2}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{1}(startInd:end),nSignals{2}(startInd:end));
    C(1,5) = IIRR(1,2);
    E(i,5) = RMSE(nSignals_IIR{1}(startInd:end),nSignals{2}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{2,1}(startInd:end),nSignals{2}(startInd:end));
    C(1,6) = KalmanR(1,2);
    E(1,6) = RMSE(nSignals_Kalman{2,1}(startInd:end),nSignals{2}(startInd:end));
    
    blankingR = corrcoef(nSignals_blank{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,1) = blankingR(1,2);
    F(1,1) = RMSE(nSignals_blank{1}(startInd:end),nSignals{3}(startInd:end));
    
    combR = corrcoef(nSignals_comb{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,2) = combR(1,2);
    F(1,2) = RMSE(nSignals_comb{1}(startInd:end),nSignals{3}(startInd:end));
    
    templateR = corrcoef(nSignals_template{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,3) = templateR(1,2);
    F(1,3) = RMSE(nSignals_template{1}(startInd:end),nSignals{3}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,4) = FIRR(1,2);
    F(1,4) = RMSE(nSignals_FIR{1}(startInd:end),nSignals{3}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{1}(startInd:end),nSignals{3}(startInd:end));
    D(1,5) = IIRR(1,2);
    F(1,5) = RMSE(nSignals_IIR{1}(startInd:end),nSignals{3}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{1,1}(startInd:end),nSignals{3}(startInd:end));
    D(1,6) = KalmanR(1,2);
    F(1,6) = RMSE(nSignals_Kalman{1,1}(startInd:end),nSignals{3}(startInd:end));
    
    XC_period_const_noise(z-2,:) = mean(C,1,'omitnan');
    XC_period_const(z-2,:) = mean(D,1,'omitnan');
    RMSE_period_const_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_period_const(z-2,:) = mean(F,1,'omitnan');
    
    % Poisson
    C = zeros(1,6);
    D = zeros(1,6);
    E = zeros(1,6);
    F = zeros(1,6);
    
    blankingR = corrcoef(nSignals_blank{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,1) = blankingR(1,2);
    E(1,1) = RMSE(nSignals_blank{2}(startInd:end),nSignals{5}(startInd:end));
    
    combR = corrcoef(nSignals_comb{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,2) = combR(1,2);
    E(1,2) = RMSE(nSignals_comb{2}(startInd:end),nSignals{5}(startInd:end));
    
    templateR = corrcoef(nSignals_template{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,3) = templateR(1,2);
    E(1,3) = RMSE(nSignals_template{2}(startInd:end),nSignals{5}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,4) = FIRR(1,2);
    E(1,4) = RMSE(nSignals_FIR{2}(startInd:end),nSignals{5}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{2}(startInd:end),nSignals{5}(startInd:end));
    C(1,5) = IIRR(1,2);
    E(1,5) = RMSE(nSignals_IIR{2}(startInd:end),nSignals{5}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{2,2}(startInd:end),nSignals{5}(startInd:end));
    C(1,6) = KalmanR(1,2);
    E(1,6) = RMSE(nSignals_Kalman{2,2}(startInd:end),nSignals{5}(startInd:end));
    
    blankingR = corrcoef(nSignals_blank{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,1) = blankingR(1,2);
    F(1,1) = RMSE(nSignals_blank{2}(startInd:end),nSignals{6}(startInd:end));
    
    combR = corrcoef(nSignals_comb{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,2) = combR(1,2);
    F(1,2) = RMSE(nSignals_comb{2}(startInd:end),nSignals{6}(startInd:end));
    
    templateR = corrcoef(nSignals_template{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,3) = templateR(1,2);
    F(1,3) = RMSE(nSignals_template{2}(startInd:end),nSignals{6}(startInd:end));
    
    FIRR = corrcoef(nSignals_FIR{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,4) = FIRR(1,2);
    F(1,4) = RMSE(nSignals_FIR{2}(startInd:end),nSignals{6}(startInd:end));
    
    IIRR = corrcoef(nSignals_IIR{2}(startInd:end),nSignals{6}(startInd:end));
    D(1,5) = IIRR(1,2);
    F(1,5) = RMSE(nSignals_IIR{2}(startInd:end),nSignals{6}(startInd:end));
    
    KalmanR = corrcoef(nSignals_Kalman{1,2}(startInd:end),nSignals{6}(startInd:end));
    D(1,6) = KalmanR(1,2);
    F(1,6) = RMSE(nSignals_Kalman{1,2}(startInd:end),nSignals{6}(startInd:end));
    
    XC_poisson_const_noise(z-2,:) = mean(C,1,'omitnan');
    XC_poisson_const(z-2,:) = mean(D,1,'omitnan');
    RMSE_poisson_const_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_poisson_const(z-2,:) = mean(F,1,'omitnan');
end

%% Plot cross correlation
figure; hold on;
plot(1:5,mean(XC_period_drift(:,[1,2,3,4,6]),1),'<b','linewidth',2,'markersize',8);
plot(1:5,mean(XC_period_const(:,[1,2,3,4,6]),1),'>c','linewidth',2,'markersize',8);
plot(1:5,mean(XC_poisson_drift(:,[1,2,3,4,6]),1),'^r','linewidth',2,'markersize',8);
plot(1:5,mean(XC_poisson_const(:,[1,2,3,4,6]),1),'vm','linewidth',2,'markersize',8);
hold off;
leg_hand = legend('Periodic Non-Stationary','Periodic Stationary',...
    'Poisson Non-Stationary','Poisson Stationary');
set(leg_hand,'box','off','fontsize',12,'location','northwest');
set(gca,'xtick',[1:5],'xticklabel',{'Blanking','Comb','Template','FIR','Kalman'},...
    'xlim',[0.5 5.5],'ylim',[0 0.6],'Fontsize',14);
xlabel('Algorithm','fontsize',18);
ylabel('Reconstruction Error (Pearson R)','fontsize',24);
grid on;


figure; hold on;
plot(1:5,mean(XC_period_drift_noise(:,[1,2,3,4,6]),1),'<b','linewidth',2,'markersize',8);
plot(1:5,mean(XC_period_const_noise(:,[1,2,3,4,6]),1),'>c','linewidth',2,'markersize',8);
plot(1:5,mean(XC_poisson_drift_noise(:,[1,2,3,4,6]),1),'^r','linewidth',2,'markersize',8);
plot(1:5,mean(XC_poisson_const_noise(:,[1,2,3,4,6]),1),'vm','linewidth',2,'markersize',8);
hold off;
leg_hand = legend('Periodic Non-Stationary','Periodic Stationary',...
    'Poisson Non-Stationary','Poisson Stationary');
set(leg_hand,'box','off','fontsize',12,'location','northwest');
set(gca,'xtick',[1:5],'xticklabel',{'Blanking','Comb','Template','FIR','Kalman'},...
    'xlim',[0.5 5.5],'ylim',[0 1],'fontsize',14);
xlabel('Algorithm','fontsize',18);
ylabel('Reconstruction Error (Pearson R)','fontsize',24);
title({'Pearson R with measurement noise',''});
grid on;

%% Plot RMSE
figure; hold on;
plot(1:5,mean(RMSE_period_drift(:,[1,2,3,4,6]),1),'^b','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_period_const(:,[1,2,3,4,6]),1),'vc','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_poisson_drift(:,[1,2,3,4,6]),1),'^r','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_poisson_const(:,[1,2,3,4,6]),1),'vm','linewidth',2,'markersize',8);
hold off;
set(gca,'xtick',[1:5],'xticklabel',{'Blanking','Comb','Template','FIR','Kalman'},...
    'xlim',[0.5 5.5],'Fontsize',14);
xlabel('Algorithm','fontsize',18);
ylabel('Reconstruction Error (RMSE)','fontsize',24);
grid on;

figure; hold on;
plot(1:5,mean(RMSE_period_drift_noise(:,[1,2,3,4,6]),1),'<b','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_period_const_noise(:,[1,2,3,4,6]),1),'>c','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_poisson_drift_noise(:,[1,2,3,4,6]),1),'^r','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_poisson_const_noise(:,[1,2,3,4,6]),1),'vm','linewidth',2,'markersize',8);
hold off;
set(gca,'xtick',[1:5],'xticklabel',{'Blanking','Comb','Template','FIR','Kalman'},...
    'xlim',[0.5 5.5],'fontsize',14);
xlabel('Algorithm','fontsize',18);
ylabel('Reconstruction Error (RMSE)','fontsize',24);
title({'RMSE with measurement noise',''});
grid on;

%% Plot run time
% Swap Template and Comb data
temp = RT_period_const(:,2);
RT_period_const(:,2) = RT_period_const(:,3);
RT_period_const(:,3) = temp;

temp = RT_period_drift(:,2);
RT_period_drift(:,2) = RT_period_drift(:,3);
RT_period_drift(:,3) = temp;

temp = RT_poisson_const(:,2);
RT_poisson_const(:,2) = RT_poisson_const(:,3);
RT_poisson_const(:,3) = temp;

temp = RT_poisson_drift(:,2);
RT_poisson_drift(:,2) = RT_poisson_drift(:,3);
RT_poisson_drift(:,3) = temp;

figure; hold on;
RT = [RT_period_const(:,[1,2,3,4,6]);RT_period_drift(:,[1,2,3,4,6]);...
    RT_poisson_const(:,[1,2,3,4,6]);RT_poisson_drift(:,[1,2,3,4,6])];
RT = RT./length(nSignals{1});
plot(1:5,mean(RT).*1000,'ok','Linewidth',2);
plot([0.5,5.5],[10E-3 10E-3],'--k','linewidth',2); hold off;
set(gca,'xlim',[0.5 5.5],'yscale','log','Fontsize',14);
xlabel('Algorithm','fontsize',18);
ylabel('Run Time Per Sample','fontsize',24);
set(gca,'XTick',1:5,'Xticklabel',{'Blanking','Template','Comb','aFAR','KaRA'});
set(gca,'YTick',[10e-7,10e-6,10e-5,10e-4,10e-3,10e-2,10e-1],...
    'YTickLabel',{'100ns','1\mus','10\mus','100\mus','1ms','10ms','100ms'});
grid minor

%% Format the images to my liking
figure_format;