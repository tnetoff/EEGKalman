% clear all; close all; clc;

% addpath C:\Users\nagar030.AD\Documents\GitHub\EEGKalman\Matlab_filters

% Run all filters for all simulation data files
% Load simulated poisson and periodic stim
load('Experimental_Data/RandomStimData.mat');
% myStruct = load('Experimental_Data/poisson_stim_data_02252015.mat');
% RandomStimData(:,1) = myStruct.poisson_stim_data_02252015(:,2); 
% RandomStimData(:,2) = myStruct.poisson_stim_data_02252015(:,1);
% clear myStruct;

% load('Experimental_Data/PeriodicStimData.mat');
myStruct = load('Experimental_Data/RawData.mat');
PeriodicStimData(:,1) = myStruct.Data(301*5000:350*5000,2);
PeriodicStimData(:,2) = myStruct.Data(301*5000:350*5000,1);
clear myStruct;

% load('Experimental_Data/SeizureStimData.mat');

fs1 = 5000;
% fs2 = 1000;
p_time = linspace(0,length(PeriodicStimData)/fs1,length(PeriodicStimData));
r_time = linspace(0,length(RandomStimData)/fs1,length(RandomStimData));
% s_time = linspace(0,length(SeizureStimData)/fs2,length(SeizureStimData));

[~,p_stimTime] = findpeaks(PeriodicStimData(:,1),'MinPeakHeight',0.1);
p_stimVec = zeros(length(p_time),1);
p_stimVec(p_stimTime) = 1;

[~,r_stimTime] = findpeaks(RandomStimData(:,1),'MinPeakHeight',0.1);
r_stimVec = zeros(length(r_time),1);
r_stimVec(r_stimTime) = 1;

% [~,s_stimTime] = findpeaks(SeizureStimData(:,1),'MinPeakHeight',0.1);
% s_stimVec = zeros(length(s_time),1);
% s_stimVec(s_stimTime) = 1;

print_fig_hands = [];


%% Blanking filter
nSignals_blank = cell(1,4);
nSignals_blank{1} = PeriodicStimData(:,2);
nSignals_blank{2} = blanking_filt(PeriodicStimData(:,2),p_stimTime,10);
nSignals_blank{3} = RandomStimData(:,2);
nSignals_blank{4} = blanking_filt(RandomStimData(:,2),r_stimTime,10);
figure;
ax(1) = subplot(4,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_blank{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Blanking Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[0 45],'ylim',[-1e-3,1e-3]);

ax(2) = subplot(4,1,2);
plot(p_time,PeriodicStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
% set(gca,'xlim',[0 45],'ylim',[-0.5,0.5]);
linkaxes(ax,'x');

aX(1) = subplot(4,1,3);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_blank{4},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[0 15],'ylim',[-1e-3,1e-3]);

aX(2) = subplot(4,1,4);
plot(r_time,RandomStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
set(gca,'xlim',[0 15],'ylim',[-0.5,0.55]);
linkaxes(aX,'x');

%% Comb filter
tau_comb = 10;

nSignals_comb = cell(1,4);
nSignals_comb{1} = PeriodicStimData(:,2);
nSignals_comb{2} = comb_filt(PeriodicStimData(:,2),p_stimTime,1/(tau_comb));
nSignals_comb{3} = RandomStimData(:,2);
nSignals_comb{4} = comb_filt(RandomStimData(:,2),r_stimTime,1/(tau_comb));
% nSignals_comb{3} = comb_filt(SeizureStimData(:,2),s_stimTime,1/tau_comb);

figure;
ax(1) = subplot(4,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_comb{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Comb Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[0 45],'ylim',[-1e-3,1e-3]);

ax(2) = subplot(4,1,2);
plot(p_time,PeriodicStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
% set(gca,'xlim',[0 45],'ylim',[-0.5,0.5]);
linkaxes(ax,'x');

aX(1) = subplot(4,1,3);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_comb{4},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[0 15],'ylim',[-1e-3,1e-3]);

aX(2) = subplot(4,1,4);
plot(r_time,RandomStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
set(gca,'xlim',[0 15],'ylim',[-0.5,0.55]);
linkaxes(aX,'x');

% Ax(1) = subplot(6,1,5);
% plot(s_time,SeizureStimData(:,2),'-r'); hold on;
% plot(s_time,nSignals_comb{3},'-b'); hold off;
% ylabel('Output, a.u.','fontsize',14);
% xlabel('Time, s','fontsize',14);
% title('Poisson Input');
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[480 490],'ylim',[-1e-3,1e-3]);
% 
% Ax(2) = subplot(6,1,6);
% plot(s_time,SeizureStimData(:,1),'-k'); hold on;
% ylabel('Input','fontsize',14);
% set(gca,'xlim',[480 490],'ylim',[-0.5,0.55]);
% linkaxes(Ax,'x');

%% Template Filter
ArtifactDelay1 = 11;
ArtifactDelay2 = 20;

% Get template for periodic stim
StimResp = zeros(length(p_stimTime),ArtifactDelay2);
for i=1:length(p_stimTime)
    StimResp(i,:)=PeriodicStimData(p_stimTime(i):p_stimTime(i)+ArtifactDelay2-1,2);
end
template{1} = mean(StimResp,1);

% Get template for random stim
StimResp = zeros(length(r_stimTime),ArtifactDelay2);
for i=1:length(r_stimTime)
    StimResp(i,:)=RandomStimData(r_stimTime(i):r_stimTime(i)+ArtifactDelay2-1,2);
end
template{2} = mean(StimResp,1);

% Get template for seizure stim
% StimResp = zeros(length(s_stimTime),ArtifactDelay2);
% for i=1:length(s_stimTime)
%     StimResp(i,:)=SeizureStimData(s_stimTime(i):s_stimTime(i)+ArtifactDelay2-1,2);
% end
% template{3} = mean(StimResp,1);


% Apply template filter
nSignals_template = cell(1,4);
nSignals_template{1} = PeriodicStimData(:,2);
nSignals_template{2} = template_filt(PeriodicStimData(:,2),p_stimTime,...
    ArtifactDelay2,template{1});
nSignals_template{3} = RandomStimData(:,2);
nSignals_template{4} = template_filt(RandomStimData(:,2),r_stimTime,...
    ArtifactDelay2,template{2});
% nSignals_template{3} = template_filt(SeizureStimData(:,2),s_stimTime,...
%     ArtifactDelay2,template{3});

figure;
ax(1) = subplot(4,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_template{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Template Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[0 45],'ylim',[-1e-3,1e-3]);

ax(2) = subplot(4,1,2);
plot(p_time,PeriodicStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
% set(gca,'xlim',[0 45],'ylim',[-0.5,0.5]);
linkaxes(ax,'x');

aX(1) = subplot(4,1,3);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_template{4},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[0 15],'ylim',[-1e-3,1e-3]);

aX(2) = subplot(4,1,4);
plot(r_time,RandomStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
set(gca,'xlim',[0 15],'ylim',[-0.5,0.55]);
linkaxes(aX,'x');

% Ax(1) = subplot(6,1,5);
% plot(s_time,SeizureStimData(:,2),'-r'); hold on;
% plot(s_time,nSignals_template{3},'-b'); hold off;
% ylabel('Output, a.u.','fontsize',14);
% xlabel('Time, s','fontsize',14);
% title('Poisson Input');
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[480 490],'ylim',[-1e-3,1e-3]);
% 
% Ax(2) = subplot(6,1,6);
% plot(s_time,SeizureStimData(:,1),'-k'); hold on;
% ylabel('Input','fontsize',14);
% set(gca,'xlim',[480 490],'ylim',[-0.5,0.55]);
% linkaxes(Ax,'x');

%% FIR filter
order_FIR = 20; LR_FIR = 0.05;
nSignals_FIR = cell(1,4);

nSignals_FIR{1} = PeriodicStimData(:,2);
[stim_est,FIR_filt_sig] = aFIR_filt(PeriodicStimData(:,2),p_stimVec,order_FIR,LR_FIR);
nSignals_FIR{2} = FIR_filt_sig;

nSignals_FIR{3} = RandomStimData(:,2);
[~,FIR_filt_sig] = aFIR_filt(RandomStimData(:,2),r_stimVec,order_FIR,LR_FIR);
nSignals_FIR{4} = FIR_filt_sig;

% [~,FIR_filt_sig] = aFIR_filt(SeizureStimData(:,2),s_stimVec,order_FIR,LR_FIR);
% nSignals_FIR{3} = FIR_filt_sig;

figure;
ax(1) = subplot(4,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_FIR{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'FIR Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[0 45],'ylim',[-1e-3,1e-3]);

ax(2) = subplot(4,1,2);
plot(p_time,PeriodicStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
% set(gca,'xlim',[0 45],'ylim',[-0.5,0.5]);
linkaxes(ax,'x');

aX(1) = subplot(4,1,3);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_FIR{4},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[0 15],'ylim',[-1e-3,1e-3]);

aX(2) = subplot(4,1,4);
plot(r_time,RandomStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
set(gca,'xlim',[0 15],'ylim',[-0.5,0.55]);
linkaxes(aX,'x');

% Ax(1) = subplot(6,1,5);
% plot(s_time,SeizureStimData(:,2),'-r'); hold on;
% plot(s_time,nSignals_FIR{3},'-b'); hold off;
% ylabel('Output, a.u.','fontsize',14);
% xlabel('Time, s','fontsize',14);
% title('Poisson Input');
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[480 490],'ylim',[-1e-3,1e-3]);
% 
% Ax(2) = subplot(6,1,6);
% plot(s_time,SeizureStimData(:,1),'-k'); hold on;
% ylabel('Input','fontsize',14);
% set(gca,'xlim',[480 490],'ylim',[-0.5,0.55]);
% linkaxes(Ax,'x');

%% IIR filter
order_IIR = 5; LR_IIR = 0.5;
nSignals_IIR = cell(1,4);

nSignals_IIR{1} = PeriodicStimData(:,2);
[stim_est,IIR_filt_sig] = aIIR_filt(PeriodicStimData(:,2),p_stimVec,order_FIR,LR_FIR);
nSignals_IIR{2} = IIR_filt_sig;

nSignals_IIR{3} = RandomStimData(:,2);
[~,IIR_filt_sig] = aIIR_filt(RandomStimData(:,2),r_stimVec,order_FIR,LR_FIR);
nSignals_IIR{4} = IIR_filt_sig;

% [~,IIR_filt_sig] = aIIR_filt(SeizureStimData(:,2),s_stimVec,order_FIR,LR_FIR);
% nSignals_IIR{3} = IIR_filt_sig;

figure;
ax(1) = subplot(4,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_IIR{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'IIR Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[0 45],'ylim',[-1e-3,1e-3]);

ax(2) = subplot(4,1,2);
plot(p_time,PeriodicStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
% set(gca,'xlim',[0 45],'ylim',[-0.5,0.5]);
linkaxes(ax,'x');

aX(1) = subplot(4,1,3);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_IIR{4},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[0 15],'ylim',[-1e-3,1e-3]);

aX(2) = subplot(4,1,4);
plot(r_time,RandomStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
set(gca,'xlim',[0 15],'ylim',[-0.5,0.55]);
linkaxes(aX,'x');

% Ax(1) = subplot(6,1,5);
% plot(s_time,SeizureStimData(:,2),'-r'); hold on;
% plot(s_time,nSignals_IIR{3},'-b'); hold off;
% ylabel('Output, a.u.','fontsize',14);
% xlabel('Time, s','fontsize',14);
% title('Poisson Input');
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[480 490],'ylim',[-1e-3,1e-3]);
% 
% Ax(2) = subplot(6,1,6);
% plot(s_time,SeizureStimData(:,1),'-k'); hold on;
% ylabel('Input','fontsize',14);
% set(gca,'xlim',[480 490],'ylim',[-0.5,0.55]);
% linkaxes(Ax,'x');

%% Average Evoked Response vs Impulse Response

% StimResp = zeros(length(p_stimTime),500);
% for i=1:length(p_stimTime) - 3;
%     StimResp(i,:)=PeriodicStimData(p_stimTime(i):p_stimTime(i)+500-1,2);
% end
% figure;plot(mean(StimResp,1));
% 
% y = PeriodicStimData(:,2) - mean(PeriodicStimData(:,2)); % Demean the output
% u = PeriodicStimData(:,1) - mean(PeriodicStimData(:,1)); % Demean the imput
% 
% vu = var(u);
% points = 500;
% AvgResp = zeros(points,1);
% d_AvgResp = zeros(points,1);
% for t = 1:points
%     AvgResp(t) = mean(y(t:end).*u(1:end-t+1))/vu;
% end
% t_AvgResp = linspace(0,numel(AvgResp)/fs1,numel(AvgResp));
% figure(4);
% plot(t_AvgResp,AvgResp);

%% Kalman Filter
nSignals_Kalman = cell(1,4);

% PERIODIC INPUT
nSignals_Kalman{1} = PeriodicStimData(:,2);
[kalman_filt_sig,kalman_stim_art] = Kalman_filt_invivo(PeriodicStimData(:,2),p_stimTime,...
    p_stimVec,PeriodicStimData(:,1),fs1,ArtifactDelay1);
nSignals_Kalman{2} = kalman_filt_sig;

% POISSON INPUT
nSignals_Kalman{3} = RandomStimData;
[kalman_filt_sig,~] = Kalman_filt_invivo(RandomStimData(:,2),...
    r_stimTime,r_stimVec,RandomStimData(:,1),fs1,ArtifactDelay1);
nSignals_Kalman{4} = kalman_filt_sig;

% SEIZURE DATA INPUT
% [kalman_filt_sig,~] = Kalman_filt(SeizureStimData(:,2),...
%     s_stimTime,s_stimVec,SeizureStimData(:,1),fs2,ArtifactDelay2);
% nSignals_Kalman{3} = kalman_filt_sig;

figure;
ax(1) = subplot(4,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_Kalman{2},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
title({'Kalman Filter';'Periodic Input'});
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[0 45],'ylim',[-1e-3,1e-3]);

ax(2) = subplot(4,1,2);
plot(p_time,PeriodicStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
% set(gca,'xlim',[0 45],'ylim',[-0.5,0.5]);
linkaxes(ax,'x');

aX(1) = subplot(4,1,3);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_Kalman{4},'-b'); hold off;
ylabel('Output, a.u.','fontsize',14);
xlabel('Time, s','fontsize',14);
title('Poisson Input');
leg_hand = legend('Raw Signal','Filtered Signal');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[0 15],'ylim',[-1e-3,1e-3]);

aX(2) = subplot(4,1,4);
plot(r_time,RandomStimData(:,1),'-k'); hold on;
ylabel('Input','fontsize',14);
set(gca,'xlim',[0 15],'ylim',[-0.5,0.55]);
linkaxes(aX,'x');

% Ax(1) = subplot(6,1,5);
% plot(s_time,SeizureStimData(:,2),'-r'); hold on;
% plot(s_time,nSignals_Kalman{3},'-b'); hold off;
% ylabel('Output, a.u.','fontsize',14);
% xlabel('Time, s','fontsize',14);
% title('Poisson Input');
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off','fontsize',8);
% set(gca,'xlim',[480 490],'ylim',[-1e-3,1e-3]);
% 
% Ax(2) = subplot(6,1,6);
% plot(s_time,SeizureStimData(:,1),'-k'); hold on;
% ylabel('Input','fontsize',14);
% set(gca,'xlim',[480 490],'ylim',[-0.5,0.55]);
% linkaxes(Ax,'x');