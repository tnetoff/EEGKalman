clear all; close all; clc;

% RMSE vector
RMSE_period = zeros(1,5);
RMSE_poisson = zeros(1,5);

% Run all filters for all simulation data files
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

% Generate neural signal with the stim response but with the stimulation
% absent from the signal
rng('default'); 
stimArt_clean = zeros(size(stimArt));
[nSignal_clean,sysInput_clean] = WobbleOscillator(N,T,dt,stimArt_clean,...
    responseInput,sysAmp);

% Store all oscillations in a cell variable
nSignals = {nSignal,nSignal_period,nSignal_poisson,nSignal_clean};
sysInputs = {sysInput,sysInput_period,sysInput_poisson};
print_fig_hands = [];