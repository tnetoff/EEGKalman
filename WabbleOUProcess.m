clear all; close all; clc;
 
% Load simulated poisson and periodic stim
load('Simulation_Data/Data.mat');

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

% Store all oscillations in a cell variable
nSignals = {nSignal,nSignal_period,nSignal_poisson};
sysInpus = {sysInput,sysInput_period,sysInput_poisson};

% % Plot PSD of simulated neural signals
% plotPSD(nSignals,(1/dt)*1000,512,256,[]);
% title('Power Spectral Density - Neural Signal');
% leg_hand = legend('No Input','Periodic Input','Poisson Input');
% set(leg_hand,'box','off');

%% Comb filter
comb_filt_sig = cell(1,length(nSignals)-1);
for i = 1:length(nSignals)-1
    comb_filt_sig{i} = comb_filt(nSignals{i},IPI);
end
figure;
h(1) = subplot(2,2,1);
plot(nSignals{2},'-r'); hold on;
plot(comb_filt_sig{1},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
leg_hand = legend('Raw Periodic Input Signal','Filtered Signal');
set(leg_hand,'box','off');
h(2) = subplot(2,2,3);
plot(sysInput_period);
ylabel('Input','fontsize',14);


g(1) = subplot(2,2,2);
plot(nSignals{3},'-r'); hold on;
plot(comb_filt_sig{2},'-b'); hold off;
title('Periodic Input');
leg_hand = legend('Raw Poisson Input Signal','Filtered Signal');
set(leg_hand,'box','off');
g(2) = subplot(2,2,4);
plot(sysInput_poisson);
title('Poisson Input');
linkaxes(h,'x');

% % Plot PSD of filtered neural signals
% nSignals_comb = {nSignals{1},comb_filt_sig{1},comb_filt_sig{2}};
% plotPSD(nSignals_comb,(1/dt)*1000,512,256,[]);
% title('Power Spectral Density - Comb Filter');
% leg_hand = legend('No Input','Periodic Input','Poisson Input');
% set(leg_hand,'box','off');
% clear comb_filt_sig;

%% Template filter
template = cell(1,2);
template_filt_sig = cell(1,2);

% Get template for periodic stim
StimResp = zeros(length(stimTime),respDelay);
for i=1:length(stimTime)
    StimResp(i,:)=nSignals{2}(stimTime(i):stimTime(i)+respDelay-1);
end
template{1} = mean(StimResp,1);

% Get template for poisson stim
StimResp = zeros(length(pStimTime),respDelay);
for i=1:length(pStimTime)
    StimResp(i,:)=nSignals{3}(pStimTime(i):pStimTime(i)+respDelay-1);
end
template{2} = mean(StimResp,1);

% Apply template filter
template_filt_sig{1} = template_filt(nSignals{2},stimTime,...
    respDelay,template{1});
template_filt_sig{2} = template_filt(nSignals{3},pStimTime,...
    respDelay,template{2});

figure;
H(1) = subplot(2,1,1);
plot(nSignals{2},'-b'); hold on;
plot(template_filt_sig{1},'-r'); hold off;
title('Template Filter');
leg_hand = legend('Raw Periodic Input Signal','Filtered Signal');
set(leg_hand,'box','off');
set(gca,'box','off','tickdir','out');

H(2)= subplot(2,1,2); 
plot(nSignals{3},'-b'); hold on;
plot(template_filt_sig{2},'-r'); hold off;
set(gca,'box','off','tickdir','out');
leg_hand = legend('Raw Poisson Input Signal','Filtered Signal');
set(leg_hand,'box','off');
linkaxes(H,'x');

% Plot PSD of filtered neural signals
% nSignals_template = {nSignals{1},...
%     template_filt_sig{1},template_filt_sig{2}};
% plotPSD(nSignals_template,(1/dt)*1000,512,256,[]);
% title('Power Spectral Density - Template Filter');
% leg_hand = legend('No Input','Periodic Input','Poisson Input');
% set(leg_hand,'box','off');
% clear template_filt_sig;

%% IIR filter
order_IIR = 30; LR_IIR = 0.001;
nSignals_IIR = cell(1,3);
nSignals_IIR{1} = nSignals{1};

% Periodic stim
[~,IIR_filt_sig] = aIIR_filt(nSignals{2},stimVec,order_IIR,LR_IIR);
nSignals_IIR{2} = IIR_filt_sig;

% Poisson stim
[~,IIR_filt_sig] = aIIR_filt(nSignals{3},pStimVec,order_IIR,LR_IIR);
nSignals_IIR{3} = IIR_filt_sig;

% Plot periodic results
figure;
plot(nSignals{2},'-r'); hold on;
plot(nSignals_IIR{2},'-b'); hold off; 
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off');
title('Adaptive IIR filter - Periodic Input');
set(gca,'box','off','tickdir','out');

figure;
plot(nSignals{3},'-r'); hold on;
plot(nSignals_IIR{3},'-b'); hold off; 
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off');
title('Adaptive IIR filter - Poisson Input');
set(gca,'box','off','tickdir','out');

% Plot PSD of filtered neural signals
% plotPSD(nSignals_IIR,(1/dt)*1000,512,256,[]);
% title('Power Spectral Density - Adaptive IIR Filter');
% leg_hand = legend('No Input','Periodic Input','Poisson Input');
% set(leg_hand,'box','off');

%% FIR filter
order_FIR = 30; LR_FIR = 0.09;
nSignals_FIR = cell(1,3);
nSignals_FIR{1} = nSignals{1};
[~,FIR_filt_sig] = aFIR_filt(nSignals{2},stimVec,order_FIR,LR_FIR);
nSignals_FIR{2} = FIR_filt_sig;
[~,FIR_filt_sig] = aFIR_filt(nSignals{3},pStimVec,order_FIR,LR_FIR);
nSignals_FIR{3} = FIR_filt_sig;

figure;
plot(nSignals{2},'-r'); hold on;
plot(nSignals_FIR{2},'-b'); hold off;
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off');
title('Adaptive FIR filter - Periodic Input');
set(gca,'box','off','tickdir','out');

figure;
plot(nSignals{3},'-r'); hold on;
plot(nSignals_FIR{3},'-b'); hold off;
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off');
set(gca,'box','off','tickdir','out');
title('Adaptive FIR filter - Poisson Input');

% Plot PSD of filtered neural signals
% plotPSD(nSignals_FIR,(1/dt)*1000,512,256,[]);
% title('Power Spectral Density - Adaptive FIR Filter');
% leg_hand = legend('No Input','Periodic Input','Poisson Input');
% set(leg_hand,'box','off');

%% Kalman Filter
% PERIODIC INPUT
% Acquire Stimulus Artifact for stimulus model
StimResp = zeros(length(stimTime),respDelay);
mu_s = mean(nSignals{2});
mu_u = mean(stimArt);
y = nSignals{2} - mu_s;
for i=1:length(stimTime)
    StimResp(i,:)=y(stimTime(i):stimTime(i)+respDelay-1);
end;
template = mean(StimResp,1);
figure(101);clf;
plot(StimResp');
hold all;
plot(template,'linewidth',3); 
hold off;

SR = size(StimResp,2);
M = ceil(SR/2) - 1;
H = hankel(template(2:M+1),template(M+1:2*M+1));
H_hat = H(:,1:end-1);
Hs_hat = H(:,2:end);

[U_hat,S_hat,V_hat] = svd(H_hat);
s_vals_est = diag(S_hat);

data.U = U_hat;
data.S = S_hat;
data.V = V_hat;
data.Hs = Hs_hat;

% Plot Signular Values to determine best model order
figure(3);clf;
plot(1:M,s_vals_est,'o-');

% Build Model of Stimulus Artifact
MdlOrders = 3:7;
Fs = (1/dt)*1000;
SA_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,template,MdlOrders);

% Acquire Stimulus Artifact for Evoked Response model
k = respDelay;
g = respDelay*3.5;
StimResp = zeros(length(stimTime),g-k);
mu_s = mean(nSignals{2});
mu_u = mean(stimArt);
y = nSignals{2} - mu_s;
for i=1:length(stimTime)-3
    StimResp(i,:)=y(stimTime(i)+k:stimTime(i)+g-1);
end;
template = mean(StimResp,1);
figure(102);clf;
plot(StimResp');
hold all;
plot(template,'linewidth',3); 
hold off;

SR = size(StimResp,2);
M = ceil(SR/2) - 1;
H = hankel(template(2:M+1),template(M+1:2*M+1));
H_hat = H(:,1:end-1);
Hs_hat = H(:,2:end);

[U_hat,S_hat,V_hat] = svd(H_hat);
s_vals_est = diag(S_hat);

data.U = U_hat;
data.S = S_hat;
data.V = V_hat;
data.Hs = Hs_hat;

% Plot Signular Values to determine best model order
figure(3);clf;
plot(1:M,s_vals_est,'o-')

% Build Model for Evoked Response
MdlOrders = 3:5;
ER_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,template,MdlOrders);

% Run Kalman Filter
noise_vals.SA = 1e-10;
noise_vals.ER = 5;
noise_vals.raw_data = 1;
[FiltData,Artifact] = KalmanStimRemove(nSignals{2},stim,SA_Models{5},...
    ER_Models{5},noise_vals);


%% Printing
figure_format;
% figure(1); print -dtiff comb_filt.tiff -r300;
% figure(2); print -dtiff template_periodic_waveform.tiff -r300;
% figure(3); print -dtiff template_periodic_filt.tiff -r300;
% figure(4); print -dtiff template_poisson_waveform.tiff -r300;
% figure(5); print -dtiff template_poisson_filt.tiff -r300;
% figure(6); print -dtiff aIIR_periodic_filt.tiff -r300;
% figure(7); print -dtiff aIIR_poisson_filt.tiff -r300;
% figure(8); print -dtiff aFIR_periodic_filt.tiff -r300;
% figure(9); print -dtiff aFIR_poisson_filt.tiff -r300;