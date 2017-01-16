% clear all; close all; clc;
 
% Load simulated poisson and periodic stim
% load('Simulation_Data/Switching_Stim_Amp/Data6.mat');
load('Simulation_Data/Switching_Stim_Amp_2/Data31.mat');

% Calculate time vector from the time step and number of sample points
time = (0:dt:dt*N-dt)./1000;

% Generate simulated neural signal without any stimulation
rng('default'); % Seed rng
stimArt_none = zeros(N,1);
responseInput_none = zeros(N,1);
[nSignal,sysInput] = WobbleOscillator(N,T,dt,stimArt_none,...
    responseInput_none,sysAmp);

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
[nSignal_clean_period,~,nSignal_true_period] = WobbleOscillator(N,T,dt,stimArt_clean,...
    responseInput,sysAmp);

% Generate neural signal with the stim response but with the stimulation
% absent from the signal (Poisson)
rng('default');
[nSignal_clean_poisson,~,nSignal_true_poisson] = WobbleOscillator(N,T,dt,stimArt_clean,...
    pResponseInput,sysAmp);

% Store all oscillations in a cell variable
nSignals = {nSignal,nSignal_period,nSignal_poisson,nSignal_clean_period,...
    nSignal_clean_poisson,nSignal_true_period,nSignal_true_poisson};
sysInputs = {sysInput,sysInput_period,sysInput_poisson};
print_fig_hands = [];

% Plot output and input trace examples
figure; hold on;
h(1) = subplot(2,2,1); plot(time,nSignal_period,'-k');
ylabel('Output, A.U.','fontsize',14);
title('Periodic Stimulation');
% set(gca,'ylim',[-110 100]);
h(2) = subplot(2,2,3); plot(time,sysInput_period,'-k');
xlabel('Time, s','fontsize',14);
ylabel('Input, A.U','fontsize',14);
h(3) = subplot(2,2,2); plot(time,nSignal_poisson,'-k');
title('Poisson Stimulation');
% set(gca,'ylim',[-110 100]);
h(4) = subplot(2,2,4); plot(time,sysInput_poisson,'-k');
xlabel('Time, s','fontsize',14);
hold off;
linkaxes(h,'x');
% set(gca','xlim',[16 17]);

% RMSE vector
RMSE_period = zeros(1,5);
RMSE_poisson = zeros(1,5);

% Run Time vectors
RT_period = zeros(1,6);
RT_poisson = zeros(1,6);

%% Blanking filter
nSignals_blank = cell(1,6);
nSignals_blank{1} = nSignals{6};                    % Clean periodic
nSignals_blank{2} = nSignals{2};                    % Periodic unfilt
[nSignals_blank{3},RT_period(1)] = ...              % Periodic filt
    blanking_filt(nSignals{2},stimTime,respDelay);
nSignals_blank{4} = nSignals{7};                    % Clean poisson
nSignals_blank{5} = nSignals{3};                    % Poisson unfilt
[nSignals_blank{6},RT_poisson(1)] = ...             % Poisson filt
    blanking_filt(nSignals{3},pStimTime,respDelay);

figure;
subplot(2,1,1);
plot(time,nSignals_blank{2},'-r'); hold on;
plot(time,nSignals_blank{3},'-b');
plot(time,nSignals{4},'-c');
plot(time,nSignals{6},'-m'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Blanking Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[16 17],'ylim',[-110,130]);

subplot(2,1,2);
plot(time,nSignals_blank{5},'-r'); hold on;
plot(time,nSignals_blank{6},'-b');
plot(time,nSignals{7},'-m'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[16 17],'ylim',[-110,130]);

% Calculate root mean square error
RMSE_period(1) = RMSE(nSignals_blank{1}(110000:end-5000),...
    nSignals_blank{3}(110000:end-5000));
RMSE_poisson(1) = RMSE(nSignals_blank{4}(110000:end-5000),...
    nSignals_blank{6}(110000:end-5000));

%% Comb filter
nSignals_comb = cell(1,6);
nSignals_comb{1} = nSignals{6};                     % Clean periodic
nSignals_comb{2} = nSignals{2};                     % Periodic unfilt
[nSignals_comb{3},RT_period(2)] = ...               % Periodic filt
    comb_filt(nSignals{2},stimTime,1/(respDelay*3));
nSignals_comb{4} = nSignals{7};                     % Clean poisson
nSignals_comb{5} = nSignals{3};                     % Poisson unfilt
[nSignals_comb{6},RT_poisson(2)] = ...              % Poisson filt
    comb_filt(nSignals{3},pStimTime,1/(respDelay*0.5));

figure;
subplot(2,1,1);
plot(time,nSignals_comb{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); 
plot(time,nSignals{4},'-c');
plot(time,nSignals{6},'-m'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Comb Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[16 17],'ylim',[-110,130]);

subplot(2,1,2);
plot(time,nSignals_comb{5},'-r'); hold on;
plot(time,nSignals_comb{6},'-b');
plot(time,nSignals{7},'-m'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[16 17],'ylim',[-110,130]);

% Calculate root mean square error
RMSE_period(2) = RMSE(nSignals_comb{1}(110000:end-5000),...
    nSignals_comb{3}(110000:end-5000));
RMSE_poisson(2) = RMSE(nSignals_comb{4}(110000:end-5000),...
    nSignals_comb{6}(110000:end-5000));

%% Template filter
template = cell(1,6);
nSignals_template{1} = nSignals{6}; % Clean periodic
nSignals_template{2} = nSignals{2}; % Periodic unfilt
nSignals_template{4} = nSignals{7}; % Clean poisson
nSignals_template{5} = nSignals{3}; % Poisson unfilt

% Get template for periodic stim
ind = find(stimTime<round(200000/3));
StimResp = zeros(length(ind),respDelay);
for i=1:length(ind)
    StimResp(i,:)=nSignals{2}(stimTime(ind(i)):...
        stimTime(ind(i))+respDelay-1);
end
template{1} = mean(StimResp,1);

% Get template for poisson stim
ind = find(pStimTime<round(200000/3));
StimResp = zeros(length(ind),respDelay);
for i=1:length(ind)
    StimResp(i,:)=nSignals{3}(pStimTime(ind(i)):...
        pStimTime(ind(i))+respDelay-1);
end
template{2} = mean(StimResp,1);

% Apply template filter
[nSignals_template{3},RT_period(3)] = ...
    template_filt(nSignals{2},stimTime,respDelay,template{1});
[nSignals_template{6},RT_poisson(3)] = ...
    template_filt(nSignals{3},pStimTime,respDelay,template{2});

figure;
h(1) = subplot(2,1,1);
plot(time,nSignals_template{2},'-r'); hold on;
plot(time,nSignals_template{3},'-b');
plot(time,nSignals{4},'-c');
plot(time,nSignals{6},'-m'); hold off;
title({'Template Filter';'Periodic Input'});
ylabel('Output, a.u.','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[16 17],'ylim',[-110,130]);

h(2)= subplot(2,1,2); 
plot(time,nSignals_template{5},'-r'); hold on;
plot(time,nSignals_template{6},'-b'); 
plot(time,nSignals{7},'-m'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'ylim',[-110 130]);
% linkaxes(h,'x');

% Calculate root mean square error
RMSE_period(3) = RMSE(nSignals_template{1}(110000:end-5000),...
    nSignals_template{3}(110000:end-5000));
RMSE_poisson(3) = RMSE(nSignals_template{4}(110000:end-5000),...
    nSignals_template{6}(110000:end-5000));

%% FIR filter
% order_FIR = 50; LR_FIR = 0.1;
order_FIR = 50; LR_FIR = 0.8;
nSignals_FIR = cell(1,6);
nSignals_FIR{1} = nSignals{6};  % Clean periodic
nSignals_FIR{4} = nSignals{7};  % Clean poisson

% Run filter periodic
[~,nSignals_FIR{3},RT_period(4)] = aFIR_filt(nSignals{2},stimVec,...
    order_FIR,LR_FIR);
nSignals_FIR{2} = nSignals{2};  % Periodic unfilt

% Run filter poisson
[~,nSignals_FIR{6},	RT_poisson(4)] = aFIR_filt(nSignals{3},pStimVec,...
    order_FIR,LR_FIR);
nSignals_FIR{5} = nSignals{3};  % Poisson unfilt

figure;
subplot(2,1,1);
plot(time,nSignals_FIR{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-b');
plot(time,nSignals{4},'-c');
plot(time,nSignals{6},'-m'); hold off;
% plot(stim_est,'-g'); hold off;
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
title({'Adaptive FIR filter';'Periodic Input'});
ylabel('Output, A.U.','fontsize',14);
% set(gca,'ylim',[-110 130]);

subplot(2,1,2);
plot(time,nSignals_FIR{5},'-r'); hold on;
plot(time,nSignals_FIR{6},'-b');
plot(time,nSignals{7},'-m'); hold off;
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'ylim',[-110 130]);

% Calculate root mean square error
RMSE_period(4) = RMSE(nSignals_FIR{1}(110000:end-5000),...
    nSignals_FIR{3}(110000:end-5000));
RMSE_poisson(4) = RMSE(nSignals_FIR{4}(110000:end-5000),...
    nSignals_FIR{6}(110000:end-5000));

%% IIR filter
order_IIR = 30; LR_IIR = 0.001;
% order_IIR = 30; LR_IIR = 0.001; % for "Data6.mat"
nSignals_IIR = cell(1,6);
nSignals_IIR{1} = nSignals{6};  % Clean periodic
nSignals_IIR{4} = nSignals{7};  % Clean poisson

% Periodic stim
[~,nSignals_IIR{3},RT_period(5)] = aIIR_filt(nSignals{2},stimVec,...
    order_IIR,LR_IIR);
nSignals_IIR{2} = nSignals{2};  % Periodic unfilt

% Poisson stim
[~,nSignals_IIR{6},RT_poisson(5)] = aIIR_filt(nSignals{3},pStimVec,...
    order_IIR,LR_IIR);
nSignals_IIR{5} = nSignals{3};  % Poisson unfilt

% Plot periodic results
figure;
subplot(2,1,1);
plot(time,nSignals_IIR{2},'-r'); hold on;
plot(time,nSignals_IIR{3},'-b');
plot(time,nSignals{4},'-c');
plot(time,nSignals{6},'-m'); hold off;
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
title({'Adaptive IIR filter';'Periodic Input'});
ylabel('Output, a.u.','fontsize',14);
% set(gca,'ylim',[-110 130]);

subplot(2,1,2);
plot(time,nSignals_IIR{5},'-r'); hold on;
plot(time,nSignals_IIR{6},'-b'); 
plot(time,nSignals{7},'-m'); hold off;
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
title('Poisson Input');
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
% set(gca,'ylim',[-110 130]);

% Calculate root mean square error
RMSE_period(5) = RMSE(nSignals_IIR{1}(120000:end-5000),...
    nSignals_IIR{3}(120000:end-5000));
RMSE_poisson(5) = RMSE(nSignals_IIR{4}(120000:end-5000),...
    nSignals_IIR{6}(120000:end-5000));

%% Kalman Filter
nSignals_Kalman = cell(1,6);
nSignals_Kalman{1} = nSignals{6};   % Clean periodic
nSignals_Kalman{4} = nSignals{7};   % Clean poisson

% PERIODIC INPUT
[nSignals_Kalman{3},kalman_stim_art,RT_period(6)] = ...
    Kalman_filt(nSignals{2},stimTime,...
    stimVec,stimArt,(1/dt)*1000,respDelay);
nSignals_Kalman{2} = nSignals{2};       % Periodic unfilt

% POISSON INPUT
[nSignals_Kalman{6},kalman_stim_art,RT_poisson(6)] = ...
    Kalman_filt(nSignals{3},...
    pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay);
nSignals_Kalman{5} = nSignals{3};       % Poisson unfilt

figure; 
subplot(2,1,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_Kalman{3},'-b');
plot(time,nSignals{4},'-c');
plot(time,nSignals{6},'-m'); hold off;
% plot(time,kalman_stim_art,'-g'); hold off
ylabel('Output, A.U.','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal',...
    'Stimulus Artifact Model');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'ylim',[-110 130]);
title({'Kalman filter';'Periodic Input'});

subplot(2,1,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_Kalman{6},'-b');
plot(time,nSignals{7},'-m'); hold off;
% plot(time,kalman_stim_art,'-g'); hold off
xlabel('Time, s','fontsize',14);
ylabel('Output, A.U.','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal',...
    'Stimulus Artifact Model');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'ylim',[-110 130]);

% Calculate root mean square error
RMSE_period(6) = RMSE(nSignals_Kalman{1}(120000:end-5000),...
    nSignals_Kalman{3}(120000:end-5000));
RMSE_poisson(6) = RMSE(nSignals_Kalman{4}(120000:end-5000),...
    nSignals_Kalman{6}(120000:end-5000));

% Since Kalman just doesn't follow the trace even outside of the stimulus
% artifact, run the Kalman filter on the clean data set and subtract that
% error from the RMSE of the Kalman filter run on the trace with
% stimulation artifact.
% PERIODIC INPUT
stimVec_clean = zeros(size(stimVec));
[Kalman_period_clean] = Kalman_filt(nSignals{6},...
    stimTime,stimVec_clean,stimArt,(1/dt)*1000,respDelay);

% POISSON INPUT
pStimVec_clean = zeros(size(pStimVec));
[Kalman_poisson_clean] = Kalman_filt(nSignals{7},...
    pStimTime,pStimVec_clean,stimArt,(1/dt)*1000,respDelay);

% Subtract RMSE error from previously calculated RMSE
RMSE_period(6) = RMSE_period(6) - RMSE(nSignals_Kalman{1}(120000:end-5000),...
    Kalman_period_clean(120000:end-5000));
RMSE_poisson(6) = RMSE_poisson(6) - RMSE(nSignals_Kalman{4}(120000:end-5000),...
    Kalman_poisson_clean(120000:end-5000));

%% Plot spectrograms
spectrogram_fig;

%% Plot PSD
PSD_fig;

%% Plot time series for each type of stimulation
% Periodic
% time_series_periodic_fig;

% Poisson
% time_series_poisson_fig;

%% Plot RMSE
figure;
plot(1:6,RMSE_period,'ok','Linewidth',2); hold on;
plot(1:6,RMSE_poisson,'xk','Linewidth',2); hold off
xlabel('Algorithm','fontsize',14); ylabel('RMSE','fontsize',14);
leg_hand = legend('Periodic','Poisson');
set(leg_hand,'box','off','fontsize',8);
set(gca,'XTick',1:6,'Xticklabel',{'Blanking','Comb','Template','FIR',...
    'IIR','Kalman'});
set(gca','xlim',[0.5 6.5]);
grid minor

%% Run Time
figure;
plot(1:6,RT_period.*1000,'ok','Linewidth',2); hold on;
plot(1:6,RT_poisson.*1000,'xr','Linewidth',2); hold off
xlabel('Algorithm','fontsize',14); ylabel('Computational Cost, msec',...
    'fontsize',14);
leg_hand = legend('Periodic','Poisson','location','northwest');
set(leg_hand,'box','off','fontsize',8);
set(gca,'XTick',1:6,'Xticklabel',{'Blanking','Comb','Template','FIR',...
    'IIR','Kalman'});
set(gca','xlim',[0.5 6.5],'yscale','log');
grid minor

%% Format the images to my liking
figure_format;

%% Save Figures