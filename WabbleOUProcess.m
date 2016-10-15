close all;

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
stimRespDel = 70;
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

subplot 211; hold on;
% plot(c1); hold on; plot(hpf_periodic_stim,'-r'); hold off;
plot(signal); plot(WobbleInput);
subplot 212
pwelch(c1,4096,512,4096, 1000/dt)

%% plotting
figure(1);
StimOnsetTimes = find(stimOnsets)-stimRespDel;
k=stimRespDel;
StimResp = zeros(length(StimOnsetTimes),k);
for i=1:length(StimOnsetTimes)
    StimResp(i,:)=signal(StimOnsetTimes(i):StimOnsetTimes(i)+k-1);
end;
plot(StimResp');
    
hold on;
template = mean(StimResp,1);
plot(template,'linewidth',5); hold off;

template_filt_data = template_filt(signal,StimOnsetTimes,stimRespDel,template);
figure(2);
H(1) = subplot(2,1,1);
plot(signal,'-b'); hold on; plot(template_filt_data,'-r'); hold off;
H(2)= subplot(2,1,2);
plot(WobbleInput);
linkaxes(H,'x');

fake_input = zeros(size(signal));
fake_input(StimOnsetTimes)=1;
[iir_filt_data,err] = aIIR_filt(signal,fake_input,20,0.007);
figure(3); 
H(1) = subplot(2,1,1); plot(signal); hold on; plot(err); hold off;
H(2) = subplot(2,1,2); plot(stim,'-b'); hold on; plot(fake_input,'--r'); hold off;
linkaxes(H,'x');

[stim_est,FIR_filt_sig] = aFIR_filt(signal,fake_input,30,0.08);
figure(4);
H(1) = subplot(2,1,1); hold on;
plot(signal,'-b'); 
plot(FIR_filt_sig,'r'); hold off;
% plot(stim_est,'g'); hold off;
H(2) = subplot(2,1,2); plot(stim,'-b'); hold on; plot(fake_input,'--r'); hold off;
linkaxes(H,'x');