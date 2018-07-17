function varargout = WobbleOscillator(N,T,dt,stimArt,respInput,sysAmp)
%% Oscillating model with center frequency wobble using 
%   Ornstein-Uhlenbeck process
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.3
% Date Completed:   v1.0 10/27/2016
%                   v1.1 11/02/2016
%                   v1.2 01/09/2016
%                   v1.3 01/13/2016
% DESCRIPTION:
%   Using the inverse Z-transform of a decaying cosine function, a input
%   and output is generated. 
% INPUTS:   N           [=] Length of signal to generate in terms of data 
%                           points in ms
%           T           [=] Period of oscillation in Hz
%           dt          [=] Time step of the simulation in ms
%           stimArt     [=] Stimulation artifact vector that is added to
%                           the output signal when stimulation occurs
%           respInput   [=] Evoked response waveform that occurs a certain
%                           delay after the stimulation
%           sysAmp      [=] Amplitude of the system. A multiplier for the
%                           evoked response portion of the signal
%
% OUTPUTS:  varargout{1}[=] Signal of length N (Both process and
%                           measurement noise)
%           varargout{2}[=] Stimulation vector.
%           varargout{3}[=] Oscillator without measurement noise.
%
% RECENT CHANGES:   - Reduced the process noise into the oscillator by an
%                     order of magnitude.

% Simulation Parameters
Fs = (1/dt)*1000;   % Sampling frequency

% Ornstein-Uhlenbeck process parameters
mu = (1/T)*1000/dt;         % Center period converted to ms interval
fTau = T*10*1000/dt;         % Time constant (in terms of sample points)
Theta=(1-exp(-1/(fTau*1)));     % Smootheness of the process
STD = (1/T)*2/dt;          % Standard deviation of the period interval
sigma=STD*sqrt(Theta/dt);   % Determine the size of noise component
% DampTC = mu*0.2;              % Damped time constant
DampTC = mu*0.30;              % Damped time constant

% Decay rate of cosine signal
a=exp(-0.85/DampTC);

% Variables
decay_cos = zeros(Fs*(N/1000),1);
decay_sin = zeros(Fs*(N/1000),1);
decay_cos_clean = zeros(Fs*(N/1000),1);
% amp = zeros(N,1);
amp = 2.*ones(Fs*(N/1000),1);
signal_clean = zeros(N,1);
sysInput = zeros(N,1);

% actual simulation
f_cur=mu;
input = randn;
for i=3:Fs*(N/1000)
    % Scale the evoked response by the system amplitude and a seperate
    % amplitude scale determined 
    sysInput(i) = sysAmp*respInput(i)*amp(i-1);
    
    % Update Ornstein-Uhlenbeck process frequency
    f_cur=f_cur+Theta*(mu-f_cur)+sigma*1*randn(1);
    
    % Add white noise to the response input
    prevInput = input;
    input = randn*5e-3+sysInput(i);
    w=2*pi/(f_cur);
    
    % Calculate the decaying cosine and decaying sine output given the
    % stimulatus input with white noise added
%     decay_cos(i)=input-(a*prevInput-2*a*decay_cos(i-1))*cos(w)-...
%         a^2*decay_cos(i-2);     
%     decay_sin(i)=a*sin(w)*prevInput+2*a*decay_sin(i-1)*cos(w)-...
%         a^2*decay_sin(i-2);
%     decay_cos_clean(i)=0-(a*0-2*a*decay_cos(i-1))*cos(w)-...
%         a^2*decay_cos(i-2);     

    decay_cos(i)=input-a*prevInput+2*a*decay_cos(i-1)*cos(w)-...
        a^2*decay_cos(i-2)+rand*(2e-8-1e-8)+1e-8;
    decay_cos_clean(i)=0-a*0+2*a*decay_cos(i-1)*cos(w)-...
        a^2*decay_cos(i-2)+rand*(2e-8-1e-8)+1e-8;
    
%     % Update the amplitude (Don't really understand why this is done)
%     amp(i)=sqrt(decay_cos(i)^2+decay_sin(i)^2);
    
    % Add the stimulation artifact to the output of the decaying cosine
    % function
    signal_clean(i) = decay_cos(i)+stimArt(i);
end

% Add 1/f (pink)measurement noise to the entire signal
pNoise = dsp.ColoredNoise('Color','pink','SamplesPerFrame',Fs*(N/1000));
signal = signal_clean+pNoise.step;

% Set output
varargout{1} = signal;
varargout{2} = sysInput;
varargout{3} = signal_clean;    % No measurement noise
varargout{4} = decay_cos;       % Only oscillator
end