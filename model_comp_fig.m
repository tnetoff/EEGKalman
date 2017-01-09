clear all; close all; clc;

load('Simulation_Data/Switching_Stim_Amp/Data.mat');

% Generate simulated neural signal using periodic stimulation
rng('default'); % Seed rng
[nSignal,sysInput,oscillator] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);

figure;

% Stim Artifact
sArt = stimArt(35699-5:35699+144);
subplot(3,2,1); plot(sArt);
set(gca,'ylim',[-90,71],'xlim',[0,146],'xtick',{},'ytick',{});

% Evoked Response
rIn = sysInput(35699+145:35699+145+200);
subplot(3,2,2); plot(rIn);
set(gca,'xlim',[0,201],'ylim',[0,0.35],'xtick',{},'ytick',{});

% Oscillator with nothing
oNo = oscillator(35699-5:35699+145+200);
subplot(3,2,[3,4]); plot(oNo);
set(gca,'xlim',[0,351],'xtick',{},'ytick',{});

% Oscillator with everything
oYes = nSignal(35699-5:35699+145+200);
subplot(3,2,[5,6]); plot(oYes);
set(gca,'xlim',[0,351],'ylim',[-90,71],'xtick',{},'ytick',{});