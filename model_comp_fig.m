clear all; close all; clc;

load('Simulation_Data/Switching_Stim_Amp_2/Data.mat');

% Generate simulated neural signal using periodic stimulation
rng('default'); % Seed rng
[nSignal,sysInput,oscillator,oscillator_clean] = ...
    WobbleOscillator(N,T,dt,stimArt,responseInput,sysAmp);

% ind = 35699;
% ind = 35112;

stop = 0;
for i = 1:length(stimTime)
figure(1); clf;

ind = stimTime(i);

% Oscillator with everything
oYes = nSignal(ind-5:ind+145+200);
subplot(2,1,1); plot(0:350,oYes,'-k'); hold on;
% set(gca,'xlim',[0,350],'ylim',[-90,72],'xtick',{},'ytick',{});
set(gca,'xlim',[0,350]);

% Stim Artifact
sArt = stimArt(ind-5:ind+144);

% Evoked Response
rIn = oscillator(ind+145:ind+145+200);

% Plot the stim and artifact superimposed on oscillator with everything
plot(0:350,[sArt,rIn'],'color',[0,0,0,0.60]); hold off;

% Oscillator with nothing
oNo = oscillator_clean(ind-5:ind+145+200);
subplot(2,1,2); plot(oNo,'-k');
% set(gca,'xlim',[0,350],'xtick',{},'ytick',{});
set(gca,'xlim',[0,350]);

stop = input('Stop?');
if stop
    break;
end
end