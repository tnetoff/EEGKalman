clear all; close all; clc;
 
% Load simulated poisson and periodic stim
load('Simulation_Data/Data.mat');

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

% Store all oscillations in a cell variable
nSignals = {nSignal,nSignal_period,nSignal_poisson};
sysInputs = {sysInput,sysInput_period,sysInput_poisson};

% Plot output and input trace examples
figure; hold on;
h(1) = subplot(2,2,1); plot(time,nSignal_period,'-k');
ylabel('Output, A.U.','fontsize',14);
title('Periodic Stimulation');
set(gca,'ylim',[-110 130]);
h(2) = subplot(2,2,3); plot(time,sysInput_period,'-k');
xlabel('Time, s','fontsize',14);
ylabel('Input, A.U','fontsize',14);
h(3) = subplot(2,2,2); plot(time,nSignal_poisson,'-k');
title('Poisson Stimulation');
set(gca,'ylim',[-110 130]);
h(4) = subplot(2,2,4); plot(time,sysInput_poisson,'-k');
xlabel('Time, s','fontsize',14);
hold off;
linkaxes(h,'x');
set(gca','xlim',[16 17]);

% Plot PSD of simulated neural signals
plotPSD(nSignals,(1/dt)*1000,512,256,[]);
title('Power Spectral Density - Neural Signal');
leg_hand = legend('No Input','Periodic Input','Poisson Input');
set(leg_hand,'box','off');

% RMSE vector
RMSE_period = zeros(1,5);
RMSE_poisson = zeros(1,5);

%% Comb filter
comb_filt_sig = cell(1,length(nSignals)-1);
for i = 1:length(nSignals)-1
    comb_filt_sig{i} = comb_filt(nSignals{i},IPI);
end
figure;
subplot(2,1,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,comb_filt_sig{1},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Comb Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16 17],'ylim',[-110,130]);

subplot(2,1,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,comb_filt_sig{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16 17],'ylim',[-110,130]);

% Plot PSD of filtered neural signals
nSignals_comb = {nSignals{1},nSignals{2},comb_filt_sig{1},...
    nSignals{3},comb_filt_sig{2}};
plotPSD(nSignals_comb,(1/dt)*1000,512,256,[]);
title('Power Spectral Density - Comb Filter');
leg_hand = legend('No Input','Periodic Input',...
    'Filtered Periodic Input','Poisson Input','Filtered Poisson Input');
set(leg_hand,'box','off','fontsize',8);

% Calculate root mean square error
RMSE_period(1) = RMSE(nSignals_comb{1}(120000:end),...
    nSignals_comb{3}(120000:end));
RMSE_poisson(1) = RMSE(nSignals_comb{1}(120000:end),...
    nSignals_comb{5}(120000:end));

% Clear up memory
clear comb_filt_sig;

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
template_filt_sig{1} = template_filt(nSignals{1},stimTime,...
    respDelay,template{1});
template_filt_sig{2} = template_filt(nSignals{1},pStimTime,...
    respDelay,template{2});

figure;
h(1) = subplot(2,1,1);
plot(time,nSignals{2},'-b'); hold on;
plot(time,template_filt_sig{1},'-r'); hold off;
title({'Template Filter';'Periodic Input'});
ylabel('Output, a.u.','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16 17],'ylim',[-110,130]);

h(2)= subplot(2,1,2); 
plot(time,nSignals{3},'-b'); hold on;
plot(time,template_filt_sig{2},'-r'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'ylim',[-110 130]);
linkaxes(h,'x');

% Plot PSD of filtered neural signals
nSignals_template = {nSignals{1},nSignals{2},template_filt_sig{1},...
    nSignals{3},template_filt_sig{2}};
plotPSD(nSignals_template,(1/dt)*1000,512,256,[]);
title('Power Spectral Density - Template Filter');
leg_hand = legend('No Input','Periodic Input',...
    'Filtered Periodic Input','Poisson Input','Filtered Poisson Input');
set(leg_hand,'box','off','fontsize',8);

% Calculate root mean square error
RMSE_period(2) = RMSE(nSignals_template{1}(120000:end),...
    nSignals_template{3}(120000:end));
RMSE_poisson(2) = RMSE(nSignals_template{1}(120000:end),...
    nSignals_template{5}(120000:end));

clear template_filt_sig;

%% IIR filter
order_IIR = 30; LR_IIR = 0.001;
nSignals_IIR = cell(1,3);
nSignals_IIR{1} = nSignals{1};

% Periodic stim
[~,IIR_filt_sig] = aIIR_filt(nSignals{2},stimVec,order_IIR,LR_IIR);
nSignals_IIR{2} = nSignals{2};
nSignals_IIR{3} = IIR_filt_sig;

% Poisson stim
[~,IIR_filt_sig] = aIIR_filt(nSignals{3},pStimVec,order_IIR,LR_IIR);
nSignals_IIR{4} = nSignals{3};
nSignals_IIR{5} = IIR_filt_sig;

% Plot periodic results
figure;
subplot(2,1,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_IIR{3},'-b'); hold off; 
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
title({'Adaptive IIR filter';'Periodic Input'});
ylabel('Output, a.u.','fontsize',14);
set(gca,'ylim',[-110 130]);

subplot(2,1,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_IIR{5},'-b'); hold off; 
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
title('Poisson Input');
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
set(gca,'ylim',[-110 130]);

% Plot PSD of filtered neural signals
plotPSD(nSignals_IIR,(1/dt)*1000,512,256,[]);
title('Power Spectral Density - Adaptive IIR Filter');
leg_hand = legend('No Input','Periodic Input',...
    'Filtered Periodic Input','Poisson Input','Filtered Poisson Input');
set(leg_hand,'box','off','fontsize',8);

% Calculate root mean square error
RMSE_period(3) = RMSE(nSignals_IIR{1}(120000:end),...
    nSignals_IIR{3}(120000:end));
RMSE_poisson(3) = RMSE(nSignals_IIR{1}(120000:end),...
    nSignals_IIR{5}(120000:end));

%% FIR filter
order_FIR = 50; LR_FIR = 0.09;
nSignals_FIR = cell(1,3);
nSignals_FIR{1} = nSignals{1};
[stim_est,FIR_filt_sig] = aFIR_filt(nSignals{2},stimVec,order_FIR,LR_FIR);
nSignals_FIR{2} = nSignals{2};
nSignals_FIR{3} = FIR_filt_sig;
[~,FIR_filt_sig] = aFIR_filt(nSignals{3},pStimVec,order_FIR,LR_FIR);
nSignals_FIR{4} = nSignals{3};
nSignals_FIR{5} = FIR_filt_sig;

figure;
subplot(2,1,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-b'); hold off;
% plot(stim_est,'-g'); hold off;
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
title({'Adaptive FIR filter';'Periodic Input'});
ylabel('Output, A.U.','fontsize',14);
set(gca,'ylim',[-110 130]);

subplot(2,1,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_FIR{5},'-b'); hold off;
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'ylim',[-110 130]);


% Plot PSD of filtered neural signals
plotPSD(nSignals_FIR,(1/dt)*1000,512,256,[]);
title('Power Spectral Density - Adaptive FIR Filter');
leg_hand = legend('No Input','Periodic Input',...
    'Filtered Periodic Input','Poisson Input','Filtered Poisson Input');
set(leg_hand,'box','off','fontsize',8);

% Calculate root mean square error
RMSE_period(4) = RMSE(nSignals_FIR{1}(120000:end),...
    nSignals_FIR{3}(120000:end));
RMSE_poisson(4) = RMSE(nSignals_FIR{1}(120000:end),...
    nSignals_FIR{5}(120000:end));

%% Kalman Filter
nSignals_Kalman = cell(1,3);
nSignals_Kalman{1} = nSignals{1};

% PERIODIC INPUT
[kalman_filt_sig,kalman_stim_art] = Kalman_filt(nSignals{2},stimTime,...
    stimVec,stimArt,(1/dt)*1000,respDelay+20);
nSignals_Kalman{2} = nSignals{2};
nSignals_Kalman{3} = kalman_filt_sig;

figure; 
subplot(2,1,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,kalman_filt_sig,'-b');
plot(time,kalman_stim_art,'-g'); hold off
ylabel('Output, A.U.','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal',...
    'Stimulus Artifact Model');
set(leg_hand,'box','off','fontsize',8);
set(gca,'ylim',[-110 130]);
title({'Kalman filter';'Periodic Input'});

% POISSON INPUT
[kalman_filt_sig,kalman_stim_art] = Kalman_filt(nSignals{3},...
    pStimTime,pStimVec,stimArt,(1/dt)*1000,respDelay);
nSignals_Kalman{4} = nSignals{3};
nSignals_Kalman{5} = kalman_filt_sig;

subplot(2,1,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,kalman_filt_sig,'-b');
plot(time,kalman_stim_art,'-g'); hold off
xlabel('Time, s','fontsize',14);
ylabel('Output, A.U.','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal',...
    'Stimulus Artifact Model');
set(leg_hand,'box','off','fontsize',8);
set(gca,'ylim',[-110 130]);

% Plot PSD of filtered neural signals
plotPSD(nSignals_Kalman,(1/dt)*1000,512,256,[]);
title('Power Spectral Density - Kalman Filter');
leg_hand = legend('No Input','Periodic Input',...
    'Filtered Periodic Input','Poisson Input','Filtered Poisson Input');
set(leg_hand,'box','off','fontsize',8);

% Calculate root mean square error
RMSE_period(5) = RMSE(nSignals_Kalman{1}(120000:end),...
    nSignals_Kalman{3}(120000:end));
RMSE_poisson(5) = RMSE(nSignals_Kalman{1}(120000:end),...
    nSignals_Kalman{5}(120000:end));

%% Plot spectrograms
% parameters
window = 512; noverlap = 256; F = 0:500; fs = (1/dt)*1000;

% Comb filter
signals = {nSignals_comb{1},nSignals_comb{3},nSignals_comb{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - Comb filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% Template filter
signals = {nSignals_template{1},nSignals_template{3},nSignals_template{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - Template filter';'No input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% IIR filter
signals = {nSignals_IIR{1},nSignals_IIR{3},nSignals_IIR{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - IIR filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% FIR filter
signals = {nSignals_FIR{1},nSignals_FIR{3},nSignals_FIR{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - FIR filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% Kalman filter
signals = {nSignals_Kalman{1},nSignals_Kalman{3},nSignals_Kalman{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - Kalman filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

%% Plot time series for each filter
% Comb Periodic
figure;
subplot(2,1,1);
plot(time,nSignals_comb{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); hold off;
title({'Time Series - Comb Filter';'Periodic Input'});
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16 17]);
subplot(2,1,2);
plot(time,nSignals_comb{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); hold off;
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16.21 16.23],'xtick',[16.21 16.22 16.23],...
    'xticklabel',{'16.21','16.22','16.23'});

% Comb Poisson
figure;
subplot(2,1,1);
plot(time,nSignals_comb{4},'-r'); hold on;
plot(time,nSignals_comb{5},'-b'); hold off;
title({'Time Series - Comb Filter';'Periodic Input'});
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16 17]);
subplot(2,1,2);
plot(time,nSignals_comb{4},'-r'); hold on;
plot(time,nSignals_comb{5},'-b'); hold off;
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16.87 16.89],'xtick',[16.87 16.88 16.89],...
    'xticklabel',{'16.87','16.88','16.89'});

%% Plot RMSE
figure;
plot(1:5,RMSE_period,'ok','Linewidth',2); hold on;
plot(1:5,RMSE_poisson,'xk','Linewidth',2); hold off
xlabel('Algorithm','fontsize',14); ylabel('RMSE','fontsize',14);
leg_hand = legend('Periodic','Poisson');
set(leg_hand,'box','off','fontsize',8);
set(gca,'XTick',1:5,'Xticklabel',{'Comb','Template','IIR','FIR','Kalman'});
grid minor

%% Format the images to my liking
figure_format;

%% Save figures
% figure(1); print -dtiff Model_IO.tiff -r300
% figure(2); print -dtiff PSD_IO.tiff -r300
% figure(3); print -dtiff Comb_filt.tiff -r300
% figure(4); print -dtiff PSD_comb.tiff -r300
% figure(5); print -dtiff Template_filt.tiff -r300
% figure(6); print -dtiff PSD_template.tiff -r300
% figure(7); print -dtiff IIR_filt.tiff -r300
% figure(8); print -dtiff PSD_IIR.tiff -r300
% figure(9); print -dtiff FIR_filt.tiff -r300
% figure(10); print -dtiff PSD_FIR.tiff -r300
% figure(11); print -dtiff Kalman_filt.tiff -r300
% figure(12); print -dtiff PSD_Kalman.tiff -r300
% figure(13); print -dtiff Spect_comb.tiff -r300
% figure(14); print -dtiff Spect_template.tiff -r300
% figure(15); print -dtiff Spect_IIR.tiff -r300
% figure(16); print -dtiff Spect_FIR.tiff -r300
% figure(17); print -dtiff Spect_Kalman.tiff -r300
% figure(18); print -dtiff Time_Series_Periodic -r300
% figure(19); print -dtiff Time_Series_Poisson -r300
% figure(20); print -dtiff RMSE_filters.tiff -r300