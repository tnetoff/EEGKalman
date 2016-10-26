clear;clc;

% Simulation parameters
N=100000; % number of time points
period=10;
dt =.1; % time step
Fs = (1/dt)*1000; % sampling freq
Ny = Fs/2; % nyquist

% Stimulation times
pw = 0.2 / dt; % In sample points
Freq = 3; % In Hz
ipi = (1/Freq * 1000) * 1/dt; % In sample points
amp = 200; % Amplitude A.U.
waveform = [ones(1,pw).*amp -ones(1,pw).*amp];
periodic_stim = zeros(N,1);
StartStim = 1000; % When to start stimulation, in miliseconds
EndStim = StartStim; % When to stop stimulation
[b,a] = butter(1,500/Ny,'high');
hpf_waveform = filter(b,a,waveform);
hpf_periodic_stim = zeros(N,1);

% creation of realistic stim wave form

% OLD VERSION
% ii = StartStim;
% stimPeriod = StartStim;
% while (ii < (N - EndStim))
%     if (ii > stimPeriod)
%         periodic_stim(ii:ii+(length(waveform)-1)) = waveform;
%         hpf_periodic_stim(ii:ii+(length(waveform)-1)) = hpf_waveform;
%         ii = ii + (length(waveform)-1);
%         stimPeriod = stimPeriod + ipi;
%     else
%         ii = ii + 1;
%     end
% end

stim = zeros(N,1);
stimOnsets = zeros(N,1);
stimRespDel = 150;
Int = 1000;
width =5;
stimOnsets(Int+stimRespDel:Int:end)=1;
for i=1:width;
    stim(Int+i-1:Int:end)=1;
    stim(Int+i-1+width:Int:end)=-1;
end;
[b,a]=butter(2,[0.02 0.05],'bandpass');
stimart = amp*filter(b,a,stim);

% Alpha function coefficient
A = exp(-1/20);
B = exp(-1/16);

%Generate Center period wabble
mu = period/dt;
TC = period*20/dt;
Theta=(1-exp(-1/TC));
STD = period*0/dt;
sigma=STD*sqrt(Theta*dt);
DampTC = mu*1;
a=exp(-1/DampTC);

% set output and input vectors
noise=1*randn(N,1);
c1=zeros(N,1);
s1=zeros(N,1);
amp = zeros(N,1);
signal = zeros(N,1);
AlphaInput = zeros(N,1);
WobbleInput = zeros(N,1);
p1 = mu*ones(N,1);
WobbleStimAmp=.8;

% actual simulation
ThisPeriod=mu;
r = randn;
for i=3:N
    AlphaInput(i) = (A-B)*stimOnsets(i)+(A+B)*AlphaInput(i-1)-A*B*AlphaInput(i-2);
    WobbleInput(i) = WobbleStimAmp*AlphaInput(i)*amp(i-1);
    ThisPeriod=ThisPeriod+Theta*(mu-ThisPeriod)+sigma*randn(1);
    RLast = r;
    r=randn+WobbleInput(i);
    p1(i)=ThisPeriod;
    w1=2*pi/(ThisPeriod);
    c1(i)=r-(a*RLast-2*a*c1(i-1))*cos(w1)-a^2*c1(i-2);     
    s1(i)=a*sin(w1)*RLast+2*a*s1(i-1)*cos(w1)-a^2*s1(i-2);
    amp(i)=sqrt(c1(i)^2+s1(i)^2);
    signal(i) = c1(i)+stimart(i);
end;
% c1 = c1+hpf_periodic_stim;
figure(1);clf;
subplot 311; hold on;
% plot(c1); hold on; plot(hpf_periodic_stim,'-r'); hold off;
plot(signal); 
subplot 312;
plot(stimart);
subplot 313
pwelch(c1,4096,512,4096, 1000/dt)

%% Create stimulus command vector
StimOnsetTimes = find(stimOnsets)-stimRespDel;
fake_input = zeros(size(signal));
fake_input(StimOnsetTimes)=1;

%% Acquire Stimulus Artifact
% StimOnsetTimes = find(stimOnsets)-stimRespDel;
k=stimRespDel;
StimResp = zeros(length(StimOnsetTimes),k);
mu_s = mean(signal);
mu_u = mean(stimart);
y = signal - mu_s;
for i=1:length(StimOnsetTimes)
    StimResp(i,:)=y(StimOnsetTimes(i):StimOnsetTimes(i)+k-1);
end;
template = mean(StimResp,1);
figure(101);clf;
plot(StimResp');
hold all;
plot(template,'linewidth',3); 
hold off;

SR = length(StimResp);
M = ceil(SR/2) - 1;
H = hankel(template(2:M+1),template(M+1:2*M+1));
H_hat = H(:,1:end-1);
Hs_hat = H(:,2:end);

[U_hat,S_hat,V_hat] = svd(H_hat);
s_vals_est = diag(S_hat);

data.U = U_hat;
data.S = S_hat;
data.V = V_hat;
data.Hs = Hs_hat;

% Plot Signular Values to determine best model order
figure(3);clf;
plot(1:M,s_vals_est,'o-')

%% Build Model of Stimulus Artifact
MdlOrders = 3:7;
SA_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,template,MdlOrders);

%% Acquire Stimulus Artifact
StimOnsetTimes = find(stimOnsets)-stimRespDel;
k = stimRespDel;
g = k*3.5;
StimResp = zeros(length(StimOnsetTimes),g-k);
mu_s = mean(signal);
mu_u = mean(stimart);
y = signal - mu_s;
for i=1:length(StimOnsetTimes)
    StimResp(i,:)=y(StimOnsetTimes(i)+k:StimOnsetTimes(i)+g-1);
end;
template = mean(StimResp,1);
figure(102);clf;
plot(StimResp');
hold all;
plot(template,'linewidth',3); 
hold off;

SR = length(StimResp);
M = ceil(SR/2) - 1;
H = hankel(template(2:M+1),template(M+1:2*M+1));
H_hat = H(:,1:end-1);
Hs_hat = H(:,2:end);

[U_hat,S_hat,V_hat] = svd(H_hat);
s_vals_est = diag(S_hat);

data.U = U_hat;
data.S = S_hat;
data.V = V_hat;
data.Hs = Hs_hat;

% Plot Signular Values to determine best model order
figure(3);clf;
plot(1:M,s_vals_est,'o-')

%% Build Model for Evoked Response
MdlOrders = 3:5;
ER_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,template,MdlOrders);

%% Run Kalman Filter
noise_vals.SA = 1e-1;
noise_vals.ER = 5;
noise_vals.raw_data = 1e-10;
[FiltData,Artifact] = KalmanStimRemove(signal,fake_input,SA_Models{5},ER_Models{5},noise_vals);


%% Run Filters

% template_filt_data = template_filt(signal,StimOnsetTimes,stimRespDel,template);
% figure;
% H(1) = subplot(2,1,1);
% plot(signal,'-b'); hold on; plot(template_filt_data,'-r'); hold off;
% H(2)= subplot(2,1,2);
% plot(WobbleInput);
% linkaxes(H,'x');


% [iir_filt_data,err] = aIIR_filt(signal,fake_input,20);
% figure; 
% H(1) = subplot(2,1,1); plot(signal); hold on; plot(err); hold off;
% H(2) = subplot(2,1,2); plot(stim,'-b'); hold on; plot(fake_input,'--r'); hold off;
% linkaxes(H,'x');

% [fir_filt_data,err] = aFIR_filt(signal,fake_input,30);
% figure; 
% H(1) = subplot(2,1,1); plot(signal); hold on; plot(err); hold off;
% H(2) = subplot(2,1,2); plot(stim,'-b'); hold on; plot(fake_input,'--r'); hold off;
% linkaxes(H,'x');