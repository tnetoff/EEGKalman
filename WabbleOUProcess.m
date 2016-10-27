close all; clc;

% Stimulation parameters
N = 100000;         % Number of sample points
T = 10;             % Period of stimulation, in sample points
dt =.1;             % Time step, in ms
pw = 5;             % Pulse width, in sample points
IPI = 1000;         % Interpulse interval, in sample points
stimAmp = 200;      % Amplitude of stimulation

% Response parameters
respDelay = 70;     % Delay in evoked response after a stimulus has occured
tRise = 20;         % Rising time constant for evoked response
tFall = 16;         % Falling time constant for evoked response

% Neural signal parameters
sysAmp = 0.8;

% Generate period stimultion
[stim,stimArt,stimTime,responseInput] = periodic_stimulation(N,dt,IPI,pw,stimAmp...
    ,respDelay,tRise,tFall);

% Generate simulated neural signal using "wobble" oscillator
[nSignal,sysInput] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);

%% Template filter
StimOnsetTimes = find(stimOnsets)-stimRespDel;
k=stimRespDel;
StimResp = zeros(length(StimOnsetTimes),k);
for i=1:length(StimOnsetTimes)
    StimResp(i,:)=signal(StimOnsetTimes(i):StimOnsetTimes(i)+k-1);
end;
template = mean(StimResp,1);

% Plot template
figure(1); plot(StimResp'); hold on; 
plot(template,'linewidth',5); hold off;
title('Stim Response');

% Apply template filter
template_filt_data = template_filt(signal,StimOnsetTimes,...
    stimRespDel,template);
figure(2);
H(1) = subplot(2,1,1); hold on;
plot(signal,'-b');
plot(template_filt_data,'-r'); hold off;
title('Template Filter');

H(2)= subplot(2,1,2); plot(stim,'-b'); hold on;
% plot(stim_input,'--r'); hold off;
title('Stim Input');
linkaxes(H,'x');

%% IIR filter
order_IIR = 20; LR_IIR = 0.007;
[stim_est,IIR_filt_sig] = aIIR_filt(signal,stim_input,...
    order_IIR,LR_IIR);

% Plot results
figure(3); 
H(1) = subplot(2,1,1);
plot(signal,'-b'); hold on;
plot(IIR_filt_sig,'-r'); hold off; 
% plot(stim_est,'g'); hold off;
title('Adaptive IIR filter');

H(2) = subplot(2,1,2); plot(stim,'-b'); hold on; 
plot(stim_input,'--r'); hold off;
title('Stim Input');
linkaxes(H,'x');

%% FIR filter
order_FIR = 30; LR_FIR = 0.08;
[stim_est,FIR_filt_sig] = aFIR_filt(signal,stim_input,order_FIR,LR_FIR);
figure(4);
H(1) = subplot(2,1,1); hold on;
plot(signal,'-b'); 
plot(FIR_filt_sig,'r'); hold off;
% plot(stim_est,'g'); hold off;
title('Adaptive FIR filter');

H(2) = subplot(2,1,2); plot(stim,'-b'); hold on; 
plot(stim_input,'--r'); hold off;
title('Stim Input');
linkaxes(H,'x');