% Removing stimulus artifacts from local field potentials using the Kalman
% filter
% Author: Vivek Nagaraj, GPN, University of Minnesota
% 11/13/2014

% %% Load .h5 data file
% clear;
% addpath \Dropbox\DavidE\RTXI
% fname = '11112014_DHC_1mA.h5';
% trialNum = 1;
% [data] = getTrial(fname,trialNum); % Data is in structure
% 
% %% Allocate Raw Data and Stim trace to vectors
% dt = data.data_dt;
% fs = 1/dt;
% LFP = data.data(:,1);
% STIM = data.data(:,3);
% 
% figure; 
% ax(1) = subplot(2,1,1);
% plot(LFP);
% x = ginput(2); % Region to be used to construct AR model (clean data)
% ax(2) = subplot(2,1,2);
% plot(STIM);
% linkaxes(ax,'x');
% 
% %% Cut Data
% start = floor(x(1)); last = floor(x(2));
% [EEG,~] = DataCut(LFP,start,last,dt);

%%
% Build AR model of EEG signal
EEG = signal(1:StimOnsetTimes(1));
AReeg=aryule(EEG,20);   

% Build model of Stimulus Artifact
% [~,SpkTimes] = findpeaks(STIM,'minpeakheight',1);
pole = [5 6]; zero = [4 5];
[Mdl,b,a] = ModelArtifact(signal,StimOnsetTimes,pole,zero);
% Select best model and re-run to get a's and b's. *There is an opporutnity
% to use an optimization algorithm which picks the best stim artifact model
% given a wide range of pole and zero combinations*. 

%% Kalman Filter to Remove Stimulus Artifacts
% Adapted from Zisheng Zhang, ECE, University of Minnesota
Nar=length(AReeg)-1;
rho=length(a)-1;

% Set matricies for EEG model
AE=[-AReeg(2:end);
     eye(Nar-1),zeros(Nar-1,1)];
GE=[1,zeros(1,Nar-1)]';
CE=[1,zeros(1,Nar-1)]; 

% Stim Artifact model using transfer function 
AT=[-a(2:end);
   eye(rho-1),zeros(rho-1,1)];
BT=[1 zeros(1,rho-1)]';
CT=[b(2:end),zeros(1,length(a)-length(b))];

% Concatonate Matrices
A= blkdiag(AE,AT);
B=[zeros(Nar,1);BT];
G=blkdiag(GE,eye(rho));
C=[CE,CT];

clear s;
s.A = A;
s.B =B;
s.C = C;
s.P = blkdiag(eye(Nar),1e-6*eye(rho)); % Prediction Matrix

s.u=0;
x = zeros(Nar+rho,1);
s.x = x;
Stim_time=inf;
s.R=0;

sigmaE=1e-4; % EEG Model variance
sigmaT=0; % Stim Artifact Model variance
tau1 = 0.5; tau2 = 1.2;
sigmaTDecay=exp(-1/tau1);
sigmaRDecay=exp(-1/tau2);
FiltData = zeros(length(signal),1);
Artifact = zeros(length(signal),1);

%% Run Filter
for i = 1:length(signal)
    s(end).z=signal(i);
    s(end).u=fake_input(i);
    if fake_input(i)==1
        Stim_time=i;
    end
    
    sigmaT = sigmaTDecay*sigmaT;
    s(end).R = sigmaRDecay*s(end).R;
    if(i==Stim_time)
        sigmaT = 0;
        s(end).R =.01;
    end
    
    % Update Covariance Matrix
    s(end).Q=G*blkdiag(sigmaE^2, sigmaT^2*eye(rho))*G' ;
    s(end)=kalmanf(s(end));
    FiltData(i)=s.x(1);
    Artifact(i)=s.x(Nar+1);
end

%% Plotting Results
figure;
hold all
plot(signal)
plot(FiltData);
plot(fake_input*10,'g')
legend('Raw Data','Filtered signal','Stim');
hold off;
% figure; 
% plot(FiltData);
