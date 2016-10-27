function varargout = periodic_stimulation(N,dt,IPI,pw,stimAmp,respDelay,...
    tRise,tFall)

% Determine sampling frequency of input signal
Fs = (1/dt)*1000;

% Create stimulation waveform
stim = zeros(N,1);                  % Output vector
for i=1:pw;                         % Create bi-phasic stimulus
    stim(Int+i-1:IPI:end)=1;
    stim(Int+i-1+pw:IPI:end)=-1;
end

% Bandpass filter the stim vector between 100 and 500 Hz to generate the
% stimulation artifact
wc1 = 2*100/Fs; wc2 = 2*500/Fs;
[b,a]=butter(2,[wc1,wc2],'bandpass');
stimArt = stimAmp*filter(b,a,stim);

% Create response waveform
ResponseOnsets = zeros(N,1);
ResponseOnsets(Int+respDelay:IPI:end) = 1;

% Generate a difference of exponential alpha function
A = exp(-1/tRise);
B = exp(-1/tFall);

% Preallocate memory
responseInput = zeros(N,1);

% Fill in the vectors starting at index 3 as we look at the past two points
% in history
for i = 3:N
    % Calculate alpha function
    responseInput(i) = (A-B)*ResponseOnsets(i)+(A+B)*AlphaInput(i-1)-...
        A*B*AlphaInput(i-2);
end

% Set output
varargout{1} = stim;
varargout{2} = stimArt;
varargout{3} = responseInput;
end