function varargout = WobbleOscillator(N,T,dt,stimArt,alphaFunction,sysAmp)
%% Oscillating model with center frequency wobble using 
%   Ornstein-Uhlenbeck process
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.0
% Date Completed: v1.0 10/26/2016
% DESCRIPTION:
%   Using the inverse Z-transform of a decaying cosine function, a input
%   and output is generated. 
% INPUTS:   N[=] Length of signal to generate in terms of data points
%           T[=] Period of stimulation in terms of data points
%           dt[=] Time step of the simulation in ms
%
% OUTPUTS:  varargout{1}[=] Signal of length N
%           varargout{2}[=] Stimulation vector. Vector of 0's and 1's the
%                           same length as the output signal(N).
%           varargout{3}[=] Stimulation waveform presented to the decaying
%                           cosine function

% Simulation Parameters
Fs = (1/dt)*1000;   % Sampling frequency

% Ornstein-Uhlenbeck process parameters
mu = T/dt;                  % Center frequency
TC = T*20/dt;               % Time constant
Theta=(1-exp(-1/TC));       % Smootheness of the process
STD = T*0/dt;               % Standard deviation of the period
sigma=STD*sqrt(Theta*dt);   % Determine the size of noise component
DampTC = mu*1;              % Damped time constant

% Decay rate of cosine signal
a=exp(-1/DampTC);
....................................................................................................

% Generate noise input into the system
noise=1*randn(N,1);

% Output vectors
c1=zeros(N,1);
s1=zeros(N,1);
amp = zeros(N,1);
signal = zeros(N,1);
sysInput = zeros(N,1);

% actual simulation
ThisPeriod=mu;
r = randn;
for i=3:N
    % Convert the difference of exponential to the actual input into the
    % system
    sysInput(i) = sysAmp*alphaFunction(i)*amp(i-1);
    
    % Update Ornstein-Uhlenbeck process frequency
    ThisPeriod=ThisPeriod+Theta*(mu-ThisPeriod)+sigma*randn(1);
    
    % system
    RLast = r;
    r=randn+sysInput(i);
    w1=2*pi/(ThisPeriod);
    c1(i)=r-(a*RLast-2*a*c1(i-1))*cos(w1)-a^2*c1(i-2);     
    s1(i)=a*sin(w1)*RLast+2*a*s1(i-1)*cos(w1)-a^2*s1(i-2);
    amp(i)=sqrt(c1(i)^2+s1(i)^2);
    signal(i) = c1(i)+stimArt(i);
end

varargout{1} = signal;
varargout{2} = stimTime;
varargout{3} = stimWave;
end