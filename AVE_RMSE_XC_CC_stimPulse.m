clear all; close all; clc;

%% Non stationary stim amp
list = dir('Simulation_Data/Switching_Stim_Amp');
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

for z = 3:nSim+2
    % Run all filters for all simulation data files
    % Load simulated poisson and periodic stim
    load(strcat('Simulation_Data/Switching_Stim_Amp/',list(z).name));
    respDelayInit = respDelay;
       
    % Calculate time vector from the time step and number of sample points
    time = (0:dt:dt*N-dt)./1000;
    
    validInd = find(stimTime>300000);
    A = stimTime(validInd);
    pValidInd = find(pStimTime>300000);
    B = pStimTime(pValidInd);
    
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
    respDelay = abs(round(respDelayInit*normrnd(1,0.5)));
    [nSignals_blank{1},RT_period_drift(z-2,1)] = ...
        blanking_filt(nSignals{1},stimTime,respDelay);
    
    % Poisson Stim
    respDelay = abs(round(respDelayInit*normrnd(1,0.5)));
    [nSignals_blank{2},RT_poisson_drift(z-2,1)] = ...
        blanking_filt(nSignals{4},pStimTime,respDelay);
    
    %% Comb filter
    % Periodic Stim
    tau = 1/(respDelayInit*normrnd(3,1));
    [nSignals_comb{1},RT_period_drift(z-2,2)] = comb_filt(nSignals{1},...
        stimTime,tau);
    
    % Poisson Stim
    tau = 1/(respDelayInit*normrnd(3,1));
    [nSignals_comb{2},RT_poisson_drift(z-2,2)] = comb_filt(nSignals{4},...
        pStimTime,tau);
    
    %% Template
    % Get template for periodic stim
    ind = find(stimTime<400000);
    respDelay = round(respDelayInit*normrnd(1,0.5));
    StimResp = zeros(length(ind),respDelay);
    for i=1:length(ind)
        StimResp(i,:)=nSignals{1}(stimTime(ind(i)):...
            stimTime(ind(i))+respDelay-1);
    end
    template{1} = mean(StimResp,1);
    
    % Get template for poisson stim
    ind = find(pStimTime<400000);
    respDelay = round(respDelayInit*normrnd(1,0.5));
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
    order_FIR = round(order_FIR*normrnd(1,0.5));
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
    noiseVal = [1e-10,1e-5,1e-2];  % Kalman true signal
    %     tau = 0.0869;
    tau = 8.6859;
    tau = tau*normrnd(1,0.5);
    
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
    C = zeros(length(A),6);
    D = zeros(length(A),6);
    E = zeros(length(A),6);
    F = zeros(length(A),6);
    for i = 1:length(A)
        if A(i) > 1
            startInd = A(i);
        else
            startInd = 1;
        end
        if A(i)+respDelay<N
            endInd = A(i)+respDelay;
        else
            endInd = N;
        end
        blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,1) = blankingR(1,2);
        E(i,1) = RMSE(nSignals_blank{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,2) = combR(1,2);
        E(i,2) = RMSE(nSignals_comb{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,3) = templateR(1,2);
        E(i,3) = RMSE(nSignals_template{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,4) = FIRR(1,2);
        E(i,4) = RMSE(nSignals_FIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,5) = IIRR(1,2);
        E(i,5) = RMSE(nSignals_IIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{2,1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,6) = KalmanR(1,2);
        E(i,6) = RMSE(nSignals_Kalman{2,1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,1) = blankingR(1,2);
        F(i,1) = RMSE(nSignals_blank{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,2) = combR(1,2);
        F(i,2) = RMSE(nSignals_comb{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,3) = templateR(1,2);
        F(i,3) = RMSE(nSignals_template{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,4) = FIRR(1,2);
        F(i,4) = RMSE(nSignals_FIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,5) = IIRR(1,2);
        F(i,5) = RMSE(nSignals_IIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{1,1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,6) = KalmanR(1,2);
        F(i,6) = RMSE(nSignals_Kalman{1,1}(startInd:endInd),nSignals{3}(startInd:endInd));
    end
    XC_period_drift_noise(z-2,:) = mean(C,1,'omitnan');
    XC_period_drift(z-2,:) = mean(D,1,'omitnan');
    RMSE_period_drift_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_period_drift(z-2,:) = mean(F,1,'omitnan');
    
    % Poisson
    C = zeros(length(B),6);
    D = zeros(length(B),6);
    E = zeros(length(B),6);
    F = zeros(length(B),6);
    for i = 1:length(B)
        if B(i) > 1
            startInd = B(i);
        else
            startInd = 1;
        end
        if B(i)+respDelay<N
            endInd = B(i)+respDelay;
        else
            endInd = N;
        end
        blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,1) = blankingR(1,2);
        E(i,1) = RMSE(nSignals_blank{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,2) = combR(1,2);
        E(i,2) = RMSE(nSignals_comb{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,3) = templateR(1,2);
        E(i,3) = RMSE(nSignals_template{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,4) = FIRR(1,2);
        E(i,4) = RMSE(nSignals_FIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,5) = IIRR(1,2);
        E(i,5) = RMSE(nSignals_IIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{2,2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,6) = KalmanR(1,2);
        E(i,6) = RMSE(nSignals_Kalman{2,2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,1) = blankingR(1,2);
        F(i,1) = RMSE(nSignals_blank{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,2) = combR(1,2);
        F(i,2) = RMSE(nSignals_comb{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,3) = templateR(1,2);
        F(i,3) = RMSE(nSignals_template{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,4) = FIRR(1,2);
        F(i,4) = RMSE(nSignals_FIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,5) = IIRR(1,2);
        F(i,5) = RMSE(nSignals_IIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{1,2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,6) = KalmanR(1,2);
        F(i,6) = RMSE(nSignals_Kalman{1,2}(startInd:endInd),nSignals{6}(startInd:endInd));
    end
    XC_poisson_drift_noise(z-2,:) = mean(C,1,'omitnan');
    XC_poisson_drift(z-2,:) = mean(D,1,'omitnan');
    RMSE_poisson_drift_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_poisson_drift(z-2,:) = mean(F,1,'omitnan');
end

%% Stationary Stim Amp
list = dir('Simulation_Data/Constant_Stim_Amp');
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

for z = 3:nSim+2
    % Run all filters for all simulation data files
    % Load simulated poisson and periodic stim
    load(strcat('Simulation_Data/Constant_Stim_Amp/',list(z).name));
    
    % Used to calculate the zero-lag cross correlation of the filtered signal
    % and the signal with and without measurement noise
    validInd = find(stimTime>300000);
    A = stimTime(validInd);
    pValidInd = find(pStimTime>300000);
    B = pStimTime(pValidInd);
    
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
    noiseVal = [1e-10,1e-10,1e-2];  % Kalman true signal
    % PERIODIC INPUT
    [nSignals_Kalman{1,1},~,RT_period_const(z-2,6)] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal);
    
    % POISSON INPUT
    [nSignals_Kalman{1,2},~,RT_poisson_const(z-2,6)] = Kalman_filt(nSignals{4},nSignals{5},...
        pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay,noiseVal);
    
    noiseVal = [1e-10,1e-2,1e-10];  % Kalman clean signal
    % PERIODIC INPUT
    [nSignals_Kalman{2,1}] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal);
    
    % POISSON INPUT
    [nSignals_Kalman{2,2}] = Kalman_filt(nSignals{4},nSignals{5},...
        pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay,noiseVal);
    
%% Calculate cross-correlation of the filtered signals
    % PERIODIC
    C = zeros(length(A),6);
    D = zeros(length(A),6);
    E = zeros(length(A),6);
    F = zeros(length(A),6);
    for i = 1:length(A)
        if A(i) > 1
            startInd = A(i);
        else
            startInd = 1;
        end
        if A(i)+respDelay<N
            endInd = A(i)+respDelay;
        else
            endInd = N;
        end
        blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,1) = blankingR(1,2);
        E(i,1) = RMSE(nSignals_blank{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,2) = combR(1,2);
        E(i,2) = RMSE(nSignals_comb{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,3) = templateR(1,2);
        E(i,3) = RMSE(nSignals_template{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,4) = FIRR(1,2);
        E(i,4) = RMSE(nSignals_FIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,5) = IIRR(1,2);
        E(i,5) = RMSE(nSignals_IIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{2,1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,6) = KalmanR(1,2);
        E(i,6) = RMSE(nSignals_Kalman{2,1}(startInd:endInd),nSignals{2}(startInd:endInd));
        
        blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,1) = blankingR(1,2);
        F(i,1) = RMSE(nSignals_blank{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,2) = combR(1,2);
        F(i,2) = RMSE(nSignals_comb{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,3) = templateR(1,2);
        F(i,3) = RMSE(nSignals_template{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,4) = FIRR(1,2);
        F(i,4) = RMSE(nSignals_FIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,5) = IIRR(1,2);
        F(i,5) = RMSE(nSignals_IIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{1,1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,6) = KalmanR(1,2);
        F(i,6) = RMSE(nSignals_Kalman{1,1}(startInd:endInd),nSignals{3}(startInd:endInd));
    end
    XC_period_const_noise(z-2,:) = mean(C,1,'omitnan');
    XC_period_const(z-2,:) = mean(D,1,'omitnan');
    RMSE_period_const_noise(z-2,:) = mean(E,1,'omitnan');
    RMSE_period_const(z-2,:) = mean(F,1,'omitnan');
    
    % Poisson
    C = zeros(length(B),6);
    D = zeros(length(B),6);
    E = zeros(length(B),6);
    F = zeros(length(B),6);
    for i = 1:length(B)
        if B(i) > 1
            startInd = B(i);
        else
            startInd = 1;
        end
        if B(i)+respDelay<N
            endInd = B(i)+respDelay;
        else
            endInd = N;
        end
        blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,1) = blankingR(1,2);
        E(i,1) = RMSE(nSignals_blank{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,2) = combR(1,2);
        E(i,2) = RMSE(nSignals_comb{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,3) = templateR(1,2);
        E(i,3) = RMSE(nSignals_template{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,4) = FIRR(1,2);
        E(i,4) = RMSE(nSignals_FIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,5) = IIRR(1,2);
        E(i,5) = RMSE(nSignals_IIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{2,2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,6) = KalmanR(1,2);
        E(i,6) = RMSE(nSignals_Kalman{2,2}(startInd:endInd),nSignals{5}(startInd:endInd));
        
        blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,1) = blankingR(1,2);
        F(i,1) = RMSE(nSignals_blank{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,2) = combR(1,2);
        F(i,2) = RMSE(nSignals_comb{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,3) = templateR(1,2);
        F(i,3) = RMSE(nSignals_template{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,4) = FIRR(1,2);
        F(i,4) = RMSE(nSignals_FIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,5) = IIRR(1,2);
        F(i,5) = RMSE(nSignals_IIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        
        KalmanR = corrcoef(nSignals_Kalman{1,2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,6) = KalmanR(1,2);
        F(i,6) = RMSE(nSignals_Kalman{1,2}(startInd:endInd),nSignals{6}(startInd:endInd));
    end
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
plot(1:5,mean(RMSE_period_drift(:,[1,2,3,4,6]),1),'<b','linewidth',2,'markersize',8);
plot(1:5,mean(RMSE_period_const(:,[1,2,3,4,6]),1),'>c','linewidth',2,'markersize',8);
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
figure;
RT = [RT_period_const(:,[1,2,3,4,6]);RT_period_drift(:,[1,2,3,4,6]);...
    RT_poisson_const(:,[1,2,3,4,6]);RT_poisson_drift(:,[1,2,3,4,6])];
plot(1:5,mean(RT).*1000,'ok','Linewidth',2);
set(gca,'xlim',[0.5 5.5],'yscale','log','Fontsize',14);
xlabel('Algorithm','fontsize',18); 
ylabel('Computational Cost, msec','fontsize',24);
set(gca,'XTick',1:5,'Xticklabel',{'Blanking','Comb','Template','FIR','Kalman'});
set(gca,'YTick',[1:1:9,10:10:90,100:100:900,1000:1000:9000,10000:10000:100000],...
    'YTickLabel',{1,'','','','','','','','','10','','','','','','','','','100',...
    '','','','','','','','','1000','','','','','','','','','10000','','','','',...
    '','','','','100000'});
grid minor

% RT = [RT_period_const;RT_period_drift;RT_poisson_const;...
%     RT_poisson_drift];
% plot(1:6,mean(RT).*1000,'ok','Linewidth',2);
% xlabel('Algorithm','fontsize',14); ylabel('Computational Cost, msec',...
%     'fontsize',14);
% set(gca,'XTick',1:6,'Xticklabel',{'Blanking','Comb','Template','FIR','IIR','Kalman'});
% set(gca','xlim',[0.5 6.5],'yscale','log');
% grid minor

%% Format the images to my liking
figure_format;