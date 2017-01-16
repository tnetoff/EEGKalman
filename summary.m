clear all; close all; clc;
load('Simulation_Data/Switching_Stim_Amp_2/Data2.mat');
% load('Simulation_Data/Constant_Stim_Amp/Data.mat');
rng('default'); % Seed rng
[nSignal_period,sysInput_period] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);

traces = zeros(length(stimTime),400);
for i = 1:length(stimTime)
    traces(i,:) = nSignal_period(stimTime(i)-20:stimTime(i)-20+400-1);
end
plot(traces');

% stimArt_trace = zeros(length(stimTime),50);
% for i = 1:length(stimTime)
%     stimArt_trace(i,:) = nSignal_period(stimTime(i)-10:stimTime(i)+40-1);
% end
% plot(stimArt_trace'); hold on;
% plot(mean(stimArt_trace),'linewidth',2); hold off;