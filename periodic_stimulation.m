function varargout = periodic_stimulation(N,dt,pw,stimFreq,stimAmp,respDelay,...
    tRise,tFall)
%% Periodic stimulation generation
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.2
% Date Completed: v1.0 10/27/2016
%                 v1.1 12/11/2016
%                 v1.2 07/13/2018
% DESCRIPTION:
%   Using the inverse Z-transform of a decaying cosine function, a input
%   and output is generated. 
% INPUTS:   N           [=] Length of signal to generate in ms
%           dt          [=] Time step of the simulation in ms
%           pw          [=] Pulse width of each phase the stimulus in ms
%           stimFreq    [=] Interpulse interval in Hz
%           stimAmp     [=] Stimulation amplitude in mV
%           respDelay   [=] Evoked response delay after the stimulation is
%                           turned on in ms
%           tRise       [=] Rising time constant of the evoked response in
%                           ms
%           tFall       [=] Falling time constant of the evoked response in
%                           ms
%
% OUTPUTS:  varargout{1}[=] Bi-phasic stimulation vector
%           varargout{2}[=] Stimulation artifact
%           varargout{3}[=] A vector of stimulation onset time.
%           varargout{4}[=] A vector of length N of 1's and 0's denoting if
%                           there was a stimulation at that simulated time
%           varargout{5}[=] Evoked response waveform. Note, it is not
%                           scaled to the model output


% Determine sampling frequency of input signal
Fs = (1/dt)*1000;

% Convert stimulation frequency to indexes
IPI = round((1000/stimFreq)/dt);

% Create stimulation waveform
stim = zeros(Fs*(N/1000),1);        % Output vector
for i=1:pw/dt                       % Create bi-phasic stimulus
    stim(IPI+i-1:IPI:end)=1;
    stim(IPI+i-1+(pw/dt):IPI:end)=-1;
end

% Bandpass filter the stim vector between 100 and 500 Hz to generate the
% stimulation artifact
[b,a]=butter(2,[1, 500]./Fs,'bandpass');
stimArt = stimAmp.*filter(b,a,stim');

% Create response waveform
responseOnsets = zeros(Fs*(N/1000),1);
responseOnsets(IPI+respDelay/dt:IPI:end) = 1;

% Generate a difference of exponential alpha function
A = exp(-1/tRise);
B = exp(-1/tFall);

% Create stimulation artifact shape
t = 0:50/dt;
difExp = 3.*(exp(-t/(tFall/dt))-exp(-t/(tRise/dt)));
responseInput = conv(difExp,responseOnsets);

% Find stimulation times
stimTime = find(responseOnsets)-respDelay/dt;

% Generate boolean stimulation vector the size of N
stimVec = zeros(Fs*(N/1000),1);
stimVec(stimTime) = 1;

% Set output
varargout{1} = stim';
varargout{2} = stimArt';
varargout{3} = stimTime;
varargout{4} = stimVec;
varargout{5} = responseInput(1:Fs*(N/1000),1);
end