clear all; clc;

save_data = 0;

while save_data == 0
rng('shuffle');

% Stimulation parameters
N = 800000;                     % Number of sample points
T = 10;                         % Period of stimulation, in sample points
dt =.1;                         % Time step, in ms
pw = 5;                         % Pulse width, in sample points

% Constant Stim amp
stimAmp = normrnd(200,10).*ones(1,N);       % Amplitude of stimulation

% Drifting Stim Amp
% stimAmp = zeros(1,N);
% stimAmp(1:round(N/2)) = 175.*ones(1,round(N/2));
% stimAmp(round(N/2)+1:3*round(N/4)) = 175*1.20.*ones(1,round(N/4));
% stimAmp(3*round(N/4)+1:end) = 175*1.20*1.20.*ones(1,N-3*round(N/4));
% stimAmp(1:round(N/2)) = ceil(normrnd(175,50,1,round(N/2)));
% stimAmp(round(N/2)+1:3*round(N/4)) = ceil(normrnd(175*1.20,50,1,round(N/4)));
% stimAmp(3*round(N/4)+1:end) = ceil(normrnd(175*1.20*1.20,50,1,N-3*round(N/4)));
mu_ISI_int = 100;  % Average Inter-stimulus interval for a Poisson process
                    % in ms

% Response parameters
respDelay = 100;    % Delay for evoked response. Should be at least as long
                    % as the smallest ISI of the poisson train.
respDelay = ceil(normrnd(respDelay,10));    % Add some variance
tRise = 15;         % Rising time constant for evoked response
tRise = ceil(normrnd(tRise,1));             % Add some variance
tFall = 18;         % Falling time constant for evoked response
tFall = ceil(normrnd(tFall,1));             % Add some variance

% Neural signal parameters
sysAmp = 0.8;

% Generate Poisson stimulation train
[pStim,pStimArt,pStimTime,pStimVec,pResponseInput] = ...
    poisson_stimulation(N,dt,pw,stimAmp,respDelay,tRise,tFall,mu_ISI_int);

max_int = round(max(diff(pStimTime))*dt);
min_int = round(min(diff(pStimTime))*dt);

figure(1); clf;
hist(diff(pStimTime)*dt,linspace(min_int,max_int,max_int-min_int));

% Generate period stimultion
IPI = round(N/length(pStimTime));
[stim,stimArt,stimTime,stimVec,responseInput] = ...
    periodic_stimulation(N,dt,IPI,pw,stimAmp,respDelay,tRise,tFall);

clear max_int min_int mu_ISI_int

save_data = input('Save Data? No[0]/Yes[1]');
end