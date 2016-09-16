clear all; close all; clc;
N = 10000;
period = 10;
dt = 0.1;
Fs = 1/dt * 1000;
Ny = Fs/2;
T = N * (dt); % Time in miliseconds

% Stimulation
pw = 0.2 / dt; % In sample points
Freq = 10; % In Hz
ipi = (1/Freq * 1/1000) * 1/dt; % In sample points
amp = 1; % Amplitude A.U.
waveform = [ones(1,pw).*amp -ones(1,pw).*amp];
periodic_stim = zeros(N,1);
StartStim = 100; % When to start stimulation, in miliseconds
EndStim = StartStim; % When to stop stimulation
[b,a] = butter(1,500/Ny,'high');
hpf_waveform = filter(b,a,waveform);
hpf_periodic_stim = zeros(N,1);

ii = StartStim / dt;
stimPeriod = StartStim + (StartStim/dt);
while (ii < (N - EndStim * (1/dt)))
    if (ii > stimPeriod)
        periodic_stim(ii:ii+(length(waveform)-1)) = waveform;
        hpf_periodic_stim(ii:ii+(length(waveform)-1)) = hpf_waveform;
        ii = ii + (length(waveform)-1);
        stimPeriod = stimPeriod + (StartStim/dt);
    else
        ii = ii + 1;
    end
end

% Generate Center period wabble
mu = period/dt;
TC = period*20/dt;
Theta=(1-exp(-1/TC));
STD = period*0.0001/dt;
sigma=STD*sqrt(Theta*dt);
DampTC = mu*1;
a=exp(-1/DampTC);
b=exp(-2/DampTC);

noise = 1*randn(N,1);
y = zeros(N,1);
y_n = zeros(N,1);
y_p = zeros(N,1);
s1 = zeros(N,1);
p1 = mu*ones(N,1);
gamma = 0.00001;
ThisPeriod=mu;

for i=3:N
    ThisPeriod = ThisPeriod+Theta*(mu-ThisPeriod)+sigma*randn(1);
    p1(i) = ThisPeriod;
    w1 = 2*pi/(ThisPeriod);
    y_n(i) = (noise(i-2) - y_n(i-2) + cos(w1)*a*(2*y_n(i-1) - noise(i-1))) * 1/b;   
    y_p(i) = (hpf_periodic_stim(i-2) - y_p(i-2) + cos(w1)*a*(2*y_p(i-1) - hpf_periodic_stim(i-1))) * 1/b;   
end;

figure(1);clf;
subplot 211
plot(y_n)
subplot 212
pwelch(y_n,4096,512,4096, 1000/dt)

figure(2);clf;
subplot 211
plot(y_p)
subplot 212
pwelch(y_p,4096,512,4096, 1000/dt)