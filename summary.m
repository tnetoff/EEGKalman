clear all; close all; clc;
% load('Simulation_Data/Switching_Stim_Amp_2/Data.mat');
% load('Simulation_Data/Switching_Stim_Amp/Data.mat');
% load('Simulation_Data/Constant_Stim_Amp/Data.mat');
load('Simulation_Data/Switching_Stim_Amp_3/Data.mat');
rng('default'); % Seed rng
[nSignal_period,sysInput_period] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);

traces = zeros(length(stimTime)-1,400);
for i = 1:length(stimTime)-1
    traces(i,:) = nSignal_period(stimTime(i)-20:stimTime(i)-20+400-1);
end
figure;
plot(traces'); hold on;
plot(mean(traces,1),'-b','linewidth',2);
plot(respDelay.*ones(1,2),linspace(min(min(traces,[],1)),max(max(traces,[],1)),2),'--k'); hold off;
set(gca,'ylim',[min(min(traces,[],1)),max(max(traces,[],1))]);
figure_format;

% stimArt_trace = zeros(length(stimTime),50);
% for i = 1:length(stimTime)
%     stimArt_trace(i,:) = nSignal_period(stimTime(i)-10:stimTime(i)+40-1);
% end
% plot(stimArt_trace'); hold on;
% plot(mean(stimArt_trace),'linewidth',2); hold off;