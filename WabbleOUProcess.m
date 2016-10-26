close all;

% Simulation parameters
N = 100000;         % Number of time points
period = 10;        % Period of stimulation
dt =.1;             % Time step
Fs = (1/dt)*1000;   % sampling freq
Ny = Fs/2;          % nyquist

% Create stimulation waveform
stim = zeros(N,1);
stimOnsets = zeros(N,1);
stimRespDel = 70;   % Stimulation response delay
amp = 200;          % Amplitude of stimulation
Int = 1000;         % Interpulse interval
width = 5;          % Pulse width
stimOnsets(Int+stimRespDel:Int:end) = 1;
for i=1:width;
    stim(Int+i-1:Int:end)=1;
    stim(Int+i-1+width:Int:end)=-1;
end;
[b,a]=butter(2,[0.02 0.05],'bandpass');
stimart = amp*filter(b,a,stim);

% Alpha function coefficient
A = exp(-1/20);
B = exp(-1/16);

% Ornstein-Uhlenbeck process parameters
mu = period/dt;             % Center frequency
TC = period*20/dt;          % Time constant
Theta=(1-exp(-1/TC));       % Smootheness of the process
STD = period*0/dt;          % Standard deviation of the period
sigma=STD*sqrt(Theta*dt);   % Determine the size of noise component
DampTC = mu*1;              % Damped time constant

% Decay rate of cosine signal
a=exp(-1/DampTC);

% Generate noise input into the system
noise=1*randn(N,1);

% Output vectors
c1=zeros(N,1);
s1=zeros(N,1);
amp = zeros(N,1);
signal = zeros(N,1);
AlphaInput = zeros(N,1);
WobbleInput = zeros(N,1);
WobbleStimAmp = 0.8;

% actual simulation
ThisPeriod=mu;
r = randn;
for i=3:N
    % Difference of exponential
    AlphaInput(i) = (A-B)*stimOnsets(i)+(A+B)*AlphaInput(i-1)-...
        A*B*AlphaInput(i-2);
    
    % Convert the difference of exponential to the actual input into the
    % system
    WobbleInput(i) = WobbleStimAmp*AlphaInput(i)*amp(i-1);
    
    % Update Ornstein-Uhlenbeck process frequency
    ThisPeriod=ThisPeriod+Theta*(mu-ThisPeriod)+sigma*randn(1);
    
    % system
    RLast = r;
    r=randn+WobbleInput(i);
    w1=2*pi/(ThisPeriod);
    c1(i)=r-(a*RLast-2*a*c1(i-1))*cos(w1)-a^2*c1(i-2);     
    s1(i)=a*sin(w1)*RLast+2*a*s1(i-1)*cos(w1)-a^2*s1(i-2);
    amp(i)=sqrt(c1(i)^2+s1(i)^2);
    signal(i) = c1(i)+stimart(i);
end;

% subplot 211; hold on;
% % plot(c1); hold on; plot(hpf_periodic_stim,'-r'); hold off;
% plot(signal); plot(WobbleInput);
% subplot 212
% pwelch(c1,4096,512,4096, 1000/dt)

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
plot(stim_input,'--r'); hold off;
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

%% Kalman filter

% Create stimulus command vector
stim_input = zeros(size(signal));
stim_input(StimOnsetTimes)=1;

% Use previously acquired template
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

% Build Model of Stimulus Artifact
MdlOrders = 3:7;
SA_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,template,MdlOrders);

% Acquire Stimulus Artifact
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

% Build Model for Evoked Response
MdlOrders = 3:5;
ER_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,template,MdlOrders);

% Run Kalman Filter
noise_vals.SA = 1e-1;
noise_vals.ER = 10;
noise_vals.raw_data = 10;
[FiltData,Artifact] = KalmanStimRemove(signal,stim_input,SA_Models{5},ER_Models{5},noise_vals);