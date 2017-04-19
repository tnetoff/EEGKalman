clear all; close all; clc;

load('Simulation_Data/Switching_Stim_Amp/Data.mat');

% Generate simulated neural signal using periodic stimulation
rng('default'); % Seed rng
[nSignal,sysInput,~,only_oscillator] = ...
    WobbleOscillator(N,T,dt,stimArt,responseInput,sysAmp);

% ind = 35699;
% ind = 35112;

stop = 0;
for i = 1:length(stimTime)
    figure(1); clf; 
    
    ind = stimTime(i);
    
    % Oscillator with everything
    oYes = nSignal(ind-5:ind+100+100);
    plot(0:205,oYes,'-k','linewidth',2); hold on;
    % set(gca,'xlim',[0,350],'ylim',[-90,72],'xtick',{},'ytick',{});
    set(gca,'xlim',[0,205]);
    
    % Stim Artifact
    sArt = stimArt(ind-5:ind+99);
    
    % Evoked Response
    % rIn = oscillator(ind+145:ind+145+200);
    rIn = sysInput(ind+100:ind+100+100);
    
    % Plot the stim and artifact superimposed on oscillator with everything
    plot(0:205,[sArt,rIn'],'color',[1,0,0,0.60],'linewidth',2);
    
    % Oscillator with nothing
    oNo = only_oscillator(ind-5:ind+100+100);
    plot(oNo,'color',[0,0,1,0.60],'linewidth',2);
    % set(gca,'xlim',[0,350],'xtick',{},'ytick',{});
    set(gca,'xlim',[0,210]);
        
    legend('Measured Signal','Stimulation Artifact','Underlying Oscillation');
    
    stop = input('Stop? ');
    if stop
        break;
    end
end