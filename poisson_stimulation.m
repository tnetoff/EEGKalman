function varargout = poisson_stimulation(N,dt,pw,stimAmp,respDelay,...
    tRise,tFall,AvgInterval)
%% Periodic stimulation generation
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.1
% Date Completed: v1.0 10/27/2016
%                 v1.1 12/11/2016  
% DESCRIPTION:
%   Using the inverse Z-transform of a decaying cosine function, a input
%   and output is generated. 
% INPUTS:   N           [=] Length of signal to generate in terms of data 
%                           points.
%           dt          [=] Time step of the simulation in ms.
%           pw          [=] Pulse width of each phase of the stimulus.
%           stimAmp     [=] Stimulation amplitude.
%           respDelay   [=] Evoked response delay after the stimulation is
%                           turned on. Pass in [] if you want the process
%                           to determine the minimum response delay the
%                           periodic simulations should match.
%           tRise       [=] Rising time constant of the evoked response.
%           tFall       [=] Falling time constant of the evoked response.
%           AveInterval [=] Average intervale for the poisson process.
%
% OUTPUTS:  varargout{1}[=] Bi-phasic stimulation vector.
%           varargout{2}[=] Stimulation artifact.
%           varargout{3}[=] A vector of stimulation onset time.
%           varargout{4}[=] A vector of length N of 1's and 0's denoting if
%                           there was a stimulation at that simulated time.
%           varargout{5}[=] Evoked response waveform. Note, it is not
%                           scaled to the model output.
%           varargout{6}[=] Time delay, in number of sample, for the evoked
%                           response to show up.


% Determine sampling frequency of input signal
Fs = (1/dt)*1000;

% Create stimulation waveform
stim = zeros(N,1);  % Output vector
stimTime(1) = 1 + floor(-AvgInterval*(log(rand()))/dt);
while stimTime(end)+2*pw < length(stim) % Create bi-phasic stimulus
    stim(stimTime(end):stimTime(end)+pw) = 1;
    stim(stimTime(end)+pw:stimTime(end)+2*pw-1) = -1;
    stimTime(end+1) = stimTime(end) + 2*pw;
    stimTime(end) = stimTime(end) + floor(-AvgInterval*(log(rand()))/dt);
    if stimTime(end) > length(stim)
        stimTime(end) = [];
        break;
    end
end

% Bandpass filter the stim vector between 100 and 500 Hz to generate the
% stimulation artifact
% wc1 = 2*100/Fs; wc2 = 2*500/Fs;
wc1 = 2*1/Fs; wc2 = 2*500/Fs;
[b,a]=butter(2,[wc1,wc2],'bandpass');
stimArt = stimAmp.*filter(b,a,stim');

% Create response waveform
fprintf('Smallest ISI of Poisson train: %d\n',min(diff(stimTime)));
if isempty(respDelay)
    respDelay = min(diff(stimTime));
end
responseOnsets = zeros(N,1);
responseOnsets(stimTime+respDelay) = 1;

% Generate a difference of exponential alpha function
A = exp(-1/tRise);
B = exp(-1/tFall);

% Preallocate memory
responseInput = zeros(N,1);

% Fill in the vectors starting at index 3 as we look at the past two points
% in history
% for i = 3:N
%     % Calculate alpha function
%     responseInput(i) = (A-B)*responseOnsets(i)+...
%         (A+B)*responseInput(i-1)- A*B*responseInput(i-2);
% end
t = 0:100;
difExp = exp(-t/tFall)-exp(-t/tRise);
responseInput = conv(difExp,responseOnsets);


% Find stimulation times
stimTime = find(responseOnsets)-respDelay;

% Generate boolean stimulation vector the size of N
stimVec = zeros(1,N);
stimVec(stimTime) = 1;

% Set output
varargout{1} = stim;
varargout{2} = stimArt;
varargout{3} = stimTime;
varargout{4} = stimVec;
varargout{5} = responseInput;
varargout{6} = respDelay;
end