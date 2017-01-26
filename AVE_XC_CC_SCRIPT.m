clear all; close all; clc;

%% Non stationary stim amp
list = dir('Simulation_Data/Switching_Stim_Amp_3');
nSim = length(list)-2;

% Cross correlation vectors
XC_period_drift = zeros(nSim,6);
XC_poisson_drift = zeros(nSim,6);

XC_period_drift_noise = zeros(nSim,6);
XC_poisson_drift_noise = zeros(nSim,6);

% Run time vector
RT_period_drift = zeros(nSim,6);
RT_poisson_drift = zeros(nSim,6);

for z = 3:nSim+2
    % Run all filters for all simulation data files
    % Load simulated poisson and periodic stim
    load(strcat('Simulation_Data/Switching_Stim_Amp_3/',list(z).name));
       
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
    
    %% FIR
    % order_FIR = 50; LR_FIR = 0.09;
    order_FIR = 50; LR_FIR = 0.5;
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
    noiseVal = [1e-10,1e-10,1e-2];  % Kalman true signal
    % PERIODIC INPUT
    [nSignals_Kalman{1,1},~,RT_period_drift(z-2,6)] = Kalman_filt(nSignals{1},nSignals{2},...
        stimTime,stimVec,stimArt,(1/dt)*1000,respDelay,noiseVal);
    
    % POISSON INPUT
    [nSignals_Kalman{1,2},~,RT_poisson_drift(z-2,6)] = Kalman_filt(nSignals{4},nSignals{5},...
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
        combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,2) = combR(1,2);
        templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,3) = templateR(1,2);
        FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,4) = FIRR(1,2);
        IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,5) = IIRR(1,2);
        KalmanR = corrcoef(nSignals_Kalman{2,1}(startInd:endInd),nSignals{2}(startInd:endInd));
        C(i,6) = KalmanR(1,2);
        
        blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,1) = blankingR(1,2);
        combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,2) = combR(1,2);
        templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,3) = templateR(1,2);
        FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,4) = FIRR(1,2);
        IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,5) = IIRR(1,2);
        KalmanR = corrcoef(nSignals_Kalman{1,1}(startInd:endInd),nSignals{3}(startInd:endInd));
        D(i,6) = KalmanR(1,2);
    end
    XC_period_drift_noise(z-2,:) = mean(C,1);
    XC_period_drift(z-2,:) = mean(D,1);
    
    % Poisson
    C = zeros(length(B),6);
    D = zeros(length(B),6);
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
        combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,2) = combR(1,2);
        templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,3) = templateR(1,2);
        FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,4) = FIRR(1,2);
        IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,5) = IIRR(1,2);
        KalmanR = corrcoef(nSignals_Kalman{2,2}(startInd:endInd),nSignals{5}(startInd:endInd));
        C(i,6) = KalmanR(1,2);
        
        blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,1) = blankingR(1,2);
        combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,2) = combR(1,2);
        templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,3) = templateR(1,2);
        FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,4) = FIRR(1,2);
        IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,5) = IIRR(1,2);
        KalmanR = corrcoef(nSignals_Kalman{1,2}(startInd:endInd),nSignals{6}(startInd:endInd));
        D(i,6) = KalmanR(1,2);
    end
    XC_poisson_drift_noise(z-2,:) = mean(C,1);
    XC_poisson_drift(z-2,:) = mean(D,1);
end

%% Stationary Stim Amp
list = dir('Simulation_Data/Constant_Stim_Amp');
nSim = length(list)-2;

% Cross correlation vectors
XC_period_const = zeros(nSim,6);
XC_poisson_const = zeros(nSim,6);

XC_period_const_noise = zeros(nSim,6);
XC_poisson_const_noise = zeros(nSim,6);

% Run time vector
RT_period_const = zeros(nSim,6);
RT_poisson_const = zeros(nSim,6);

% for z = 3:nSim+2
%     % Run all filters for all simulation data files
%     % Load simulated poisson and periodic stim
%     load(strcat('Simulation_Data/Constant_Stim_Amp/',list(z).name));
%     
%     % Used to calculate the zero-lag cross correlation of the filtered signal
%     % and the signal with and without measurement noise
%     validInd = find(stimTime>300000);
%     A = stimTime(validInd);
%     pValidInd = find(pStimTime>300000);
%     B = pStimTime(pValidInd);
%     
%     % Generate simulated neural signal using periodic stimulation
%     rng('default'); % Seed rng
%     [nSignal_period,sysInput_period] = WobbleOscillator(N,T,dt,stimArt,...
%         responseInput,sysAmp);
%     
%     % Generate simulated neural signal using Poisson stimulation
%     rng('default'); % Seed rng
%     [nSignal_poisson,sysInput_poisson] = WobbleOscillator(N,T,dt,pStimArt,...
%         pResponseInput,sysAmp);
%     
%     % Generate neural signal with the stim response but with the stimulation
%     % absent from the signal (Periodic)
%     rng('default');
%     stimArt_clean = zeros(size(stimArt));
%     [nSignal_period_clean,~,nSignal_period_true] = WobbleOscillator(N,T,dt,stimArt_clean,...
%         responseInput,sysAmp);
%     
%     % Generate neural signal with the stim response but with the stimulation
%     % absent from the signal (Poisson)
%     rng('default');
%     [nSignal_poisson_clean,~,nSignal_poisson_true] = WobbleOscillator(N,T,dt,...
%         stimArt_clean,pResponseInput,sysAmp);
%     
%     % Store all oscillations in a cell variable
%     nSignals = {nSignal_period,nSignal_period_clean,nSignal_period_true,...
%         nSignal_poisson,nSignal_poisson_clean,nSignal_poisson_true};
%     
%     %% Blanking filter
%     % Periodic Stim
%     [nSignals_blank{1},RT_period_drift(z-2,1)] = ...
%         blanking_filt(nSignals{1},stimTime,respDelay);
%     
%     % Poisson Stim
%     [nSignals_blank{2},RT_poisson_drift(z-2,1)] = ...
%         blanking_filt(nSignals{4},pStimTime,respDelay);
%     
%     %% Comb filter
%     % Periodic Stim
%     [nSignals_comb{1},RT_period_drift(z-2,2)] = comb_filt(nSignals{1},...
%         stimTime,1/(respDelay*3));
%     
%     % Poisson Stim
%     [nSignals_comb{2},RT_poisson_drift(z-2,2)] = comb_filt(nSignals{4},...
%         pStimTime,1/(respDelay*3));
%     
%     %% Template
%     % Get template for periodic stim
%     ind = find(stimTime<round(200000/3));
%     StimResp = zeros(length(ind),respDelay);
%     for i=1:length(ind)
%         StimResp(i,:)=nSignals{1}(stimTime(ind(i)):...
%             stimTime(ind(i))+respDelay-1);
%     end
%     template{1} = mean(StimResp,1);
%     
%     % Get template for poisson stim
%     ind = find(pStimTime<round(200000/3));
%     StimResp = zeros(length(ind),respDelay);
%     for i=1:length(ind)
%         StimResp(i,:)=nSignals{4}(pStimTime(ind(i)):...
%             pStimTime(ind(i))+respDelay-1);
%     end
%     template{2} = mean(StimResp,1);
%     
%     % Periodic Stim
%     [nSignals_template{1},RT_period_drift(z-2,3)] = ...
%         template_filt(nSignals{1},stimTime,respDelay,template{1});
%     
%     % Poisson Stim
%     [nSignals_template{2},RT_poisson_drift(z-2,3)] = ...
%         template_filt(nSignals{4},pStimTime,respDelay,template{2});
%     
%     %% FIR
%     order_FIR = 50; LR_FIR = 0.5;
%     nSignals_FIR = cell(1,6);
%     nSignals_FIR{1} = nSignals{4};
%     nSignals_FIR{4} = nSignals{5};
%     
%     % Periodic Stim
%     [~,nSignals_FIR{1},RT_period_drift(z-2,4)] = aFIR_filt(nSignals{1},...
%         stimVec,order_FIR,LR_FIR);
%     
%     % Poisson Stim
%     [~,nSignals_FIR{2},RT_poisson_drift(z-2,4)] = aFIR_filt(nSignals{4},...
%         pStimVec,order_FIR,LR_FIR);
%     
%     %% IIR
%     order_IIR = 20; LR_IIR = 0.0003;
%     
%     % Periodic stim
%     [~,nSignals_IIR{1},RT_period_drift(z-2,5)] = aIIR_filt(nSignals{1},...
%         stimVec,order_IIR,LR_IIR);
%     
%     % Poisson stim
%     [~,nSignals_IIR{2},RT_poisson_drift(z-2,5)] = aIIR_filt(nSignals{4},...
%         pStimVec,order_IIR,LR_IIR);
%     
%     %% Kalman
%     % PERIODIC INPUT
%     [nSignals_Kalman{1},~,RT_period_drift(z-2,6)] = Kalman_filt(nSignals{1},...
%         stimTime,stimVec,stimArt,(1/dt)*1000,respDelay);
%     
%     % POISSON INPUT
%     [nSignals_Kalman{2},~,RT_poisson_drift(z-2,6)] = Kalman_filt(nSignals{4},...
%         pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay);
%     
%     %% Calculate cross-correlation of the filtered signals
%     % PERIODIC
%     C = zeros(length(A),6);
%     D = zeros(length(A),6);
%     for i = 1:length(A)
%         if A(i) > 1
%             startInd = A(i);
%         else
%             startInd = 1;
%         end
%         if A(i)+respDelay<N
%             endInd = A(i)+respDelay;
%         else
%             endInd = N;
%         end
%         blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{2}(startInd:endInd));
%         C(i,1) = blankingR(1,2)^2;
%         combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{2}(startInd:endInd));
%         C(i,2) = combR(1,2)^2;
%         templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{2}(startInd:endInd));
%         C(i,3) = templateR(1,2)^2;
%         FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
%         C(i,4) = FIRR(1,2)^2;
%         IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{2}(startInd:endInd));
%         C(i,5) = IIRR(1,2)^2;
%         KalmanR = corrcoef(nSignals_Kalman{1}(startInd:endInd),nSignals{2}(startInd:endInd));
%         C(i,6) = KalmanR(1,2)^2;
%         
%         blankingR = corrcoef(nSignals_blank{1}(startInd:endInd),nSignals{3}(startInd:endInd));
%         D(i,1) = blankingR(1,2)^2;
%         combR = corrcoef(nSignals_comb{1}(startInd:endInd),nSignals{3}(startInd:endInd));
%         D(i,2) = combR(1,2)^2;
%         templateR = corrcoef(nSignals_template{1}(startInd:endInd),nSignals{3}(startInd:endInd));
%         D(i,3) = templateR(1,2)^2;
%         FIRR = corrcoef(nSignals_FIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
%         D(i,4) = FIRR(1,2)^2;
%         IIRR = corrcoef(nSignals_IIR{1}(startInd:endInd),nSignals{3}(startInd:endInd));
%         D(i,5) = IIRR(1,2)^2;
%         KalmanR = corrcoef(nSignals_Kalman{1}(startInd:endInd),nSignals{3}(startInd:endInd));
%         D(i,6) = KalmanR(1,2)^2;
%     end
%     XC_period_const_noise(z-2,:) = mean(C,1);
%     XC_period_const(z-2,:) = mean(D,1);
%     
%     % Poisson
%     C = zeros(length(B),6);
%     D = zeros(length(B),6);
%     for i = 1:length(B)
%         if B(i) > 1
%             startInd = B(i);
%         else
%             startInd = 1;
%         end
%         if B(i)+respDelay<N
%             endInd = B(i)+respDelay;
%         else
%             endInd = N;
%         end
%         blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{5}(startInd:endInd));
%         C(i,1) = blankingR(1,2)^2;
%         combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{5}(startInd:endInd));
%         C(i,2) = combR(1,2)^2;
%         templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{5}(startInd:endInd));
%         C(i,3) = templateR(1,2)^2;
%         FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
%         C(i,4) = FIRR(1,2)^2;
%         IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{5}(startInd:endInd));
%         C(i,5) = IIRR(1,2)^2;
%         KalmanR = corrcoef(nSignals_Kalman{2}(startInd:endInd),nSignals{5}(startInd:endInd));
%         C(i,6) = KalmanR(1,2)^2;
%         
%         blankingR = corrcoef(nSignals_blank{2}(startInd:endInd),nSignals{6}(startInd:endInd));
%         D(i,1) = blankingR(1,2)^2;
%         combR = corrcoef(nSignals_comb{2}(startInd:endInd),nSignals{6}(startInd:endInd));
%         D(i,2) = combR(1,2)^2;
%         templateR = corrcoef(nSignals_template{2}(startInd:endInd),nSignals{6}(startInd:endInd));
%         D(i,3) = templateR(1,2)^2;
%         FIRR = corrcoef(nSignals_FIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
%         D(i,4) = FIRR(1,2)^2;
%         IIRR = corrcoef(nSignals_IIR{2}(startInd:endInd),nSignals{6}(startInd:endInd));
%         D(i,5) = IIRR(1,2)^2;
%         KalmanR = corrcoef(nSignals_Kalman{2}(startInd:endInd),nSignals{6}(startInd:endInd));
%         D(i,6) = KalmanR(1,2)^2;
%     end
%     XC_poisson_const_noise(z-2,:) = mean(C,1);
%     XC_poisson_const(z-2,:) = mean(D,1);
% 
% %     % PERIODIC
% %     blankingR = corrcoef(nSignals_blank{1}(300000:end),nSignals{2}(300000:end));
% %     C(1) = blankingR(1,2)^2;
% %     combR = corrcoef(nSignals_comb{1}(300000:end),nSignals{2}(300000:end));
% %     C(2) = combR(1,2)^2;
% %     templateR = corrcoef(nSignals_template{1}(300000:end),nSignals{2}(300000:end));
% %     C(3) = templateR(1,2)^2;
% %     FIRR = corrcoef(nSignals_FIR{1}(300000:end),nSignals{2}(300000:end));
% %     C(4) = FIRR(1,2)^2;
% %     IIRR = corrcoef(nSignals_IIR{1}(300000:end),nSignals{2}(300000:end));
% %     C(5) = IIRR(1,2)^2;
% %     KalmanR = corrcoef(nSignals_Kalman{1}(300000:end),nSignals{2}(300000:end));
% %     C(6) = KalmanR(1,2)^2;
% %     
% %     blankingR = corrcoef(nSignals_blank{1}(300000:end),nSignals{3}(300000:end));
% %     D(1) = blankingR(1,2)^2;
% %     combR = corrcoef(nSignals_comb{1}(300000:end),nSignals{3}(300000:end));
% %     D(2) = combR(1,2)^2;
% %     templateR = corrcoef(nSignals_template{1}(300000:end),nSignals{3}(300000:end));
% %     D(3) = templateR(1,2)^2;
% %     FIRR = corrcoef(nSignals_FIR{1}(300000:end),nSignals{3}(300000:end));
% %     D(4) = FIRR(1,2)^2;
% %     IIRR = corrcoef(nSignals_IIR{1}(300000:end),nSignals{3}(300000:end));
% %     D(5) = IIRR(1,2)^2;
% %     KalmanR = corrcoef(nSignals_Kalman{1}(300000:end),nSignals{3}(300000:end));
% %     D(6) = KalmanR(1,2)^2;
% %     XC_period_const_noise(z-2,:) = mean(C,1);
% %     XC_period_const(z-2,:) = mean(D,1);
% %     
% %     % Poisson
% %     blankingR = corrcoef(nSignals_blank{2}(300000:end),nSignals{5}(300000:end));
% %     C(1) = blankingR(1,2)^2;
% %     combR = corrcoef(nSignals_comb{2}(300000:end),nSignals{5}(300000:end));
% %     C(2) = combR(1,2)^2;
% %     templateR = corrcoef(nSignals_template{2}(300000:end),nSignals{5}(300000:end));
% %     C(3) = templateR(1,2)^2;
% %     FIRR = corrcoef(nSignals_FIR{2}(300000:end),nSignals{5}(300000:end));
% %     C(4) = FIRR(1,2)^2;
% %     IIRR = corrcoef(nSignals_IIR{2}(300000:end),nSignals{5}(300000:end));
% %     C(5) = IIRR(1,2)^2;
% %     KalmanR = corrcoef(nSignals_Kalman{2}(300000:end),nSignals{5}(300000:end));
% %     C(6) = KalmanR(1,2)^2;
% %     
% %     blankingR = corrcoef(nSignals_blank{2}(300000:end),nSignals{6}(300000:end));
% %     D(1) = blankingR(1,2)^2;
% %     combR = corrcoef(nSignals_comb{2}(300000:end),nSignals{6}(300000:end));
% %     D(2) = combR(1,2)^2;
% %     templateR = corrcoef(nSignals_template{2}(300000:end),nSignals{6}(300000:end));
% %     D(3) = templateR(1,2)^2;
% %     FIRR = corrcoef(nSignals_FIR{2}(300000:end),nSignals{6}(300000:end));
% %     D(4) = FIRR(1,2)^2;
% %     IIRR = corrcoef(nSignals_IIR{2}(300000:end),nSignals{6}(300000:end));
% %     D(5) = IIRR(1,2)^2;
% %     KalmanR = corrcoef(nSignals_Kalman{2}(300000:end),nSignals{6}(300000:end));
% %     D(6) = KalmanR(1,2)^2;
% %     
% %     XC_poisson_const_noise(z-2,:) = mean(C,1);
% %     XC_poisson_const(z-2,:) = mean(D,1);
% end

%% Plot cross correlation
figure; hold on;
plot(1:6,mean(XC_period_drift,1),'<b','linewidth',2,'markersize',8);
plot(1:6,mean(XC_period_const,1),'>c','linewidth',2,'markersize',8);
plot(1:6,mean(XC_poisson_drift,1),'^r','linewidth',2,'markersize',8);
plot(1:6,mean(XC_poisson_const,1),'vm','linewidth',2,'markersize',8);
hold off;
leg_hand = legend('Periodic Non-Stationary','Periodic Stationary',...
    'Poisson Non-Stationary','Poisson Stationary');
set(leg_hand,'box','off','fontsize',8);
xlabel('Algorithm','fontsize',14); ylabel('Pearson R','fontsize',14); title('Pearson R without measurement noise');
set(gca,'xtick',[1:6],'xticklabel',{'Blanking','Comb','Template','FIR','IIR','Kalman'},...
    'xlim',[0.5 6.5],'MinorGridAlpha',0.60);
grid minor;


figure; hold on;
plot(1:6,mean(XC_period_drift_noise,1),'<b','linewidth',2,'markersize',8);
plot(1:6,mean(XC_period_const_noise,1),'>c','linewidth',2,'markersize',8);
plot(1:6,mean(XC_poisson_drift_noise,1),'^r','linewidth',2,'markersize',8);
plot(1:6,mean(XC_poisson_const_noise,1),'vm','linewidth',2,'markersize',8);
hold off;
leg_hand = legend('Periodic Non-Stationary','Periodic Stationary',...
    'Poisson Non-Stationary','Poisson Stationary');
set(leg_hand,'box','off','fontsize',8);
xlabel('Algorithm','fontsize',14); ylabel('Pearson R','fontsize',14); title('Pearson R with measurement noise');
set(gca,'xtick',[1:6],'xticklabel',{'Blanking','Comb','Template','FIR','IIR','Kalman'},...
    'xlim',[0.5 6.5],'MinorGridAlpha',0.60);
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