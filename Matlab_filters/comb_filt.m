function [filt_sig,runTime] = comb_filt(varargin)
%% Comb filter for electrical stimulation artifact removal
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.0  Initial 
%          1.1  Added run time output
% Date Completed: v1.0 10/25/2016
%                 v1.1 12/02/2016
% DESCRIPTION:  Filters a signal that has stimulation artifacts. Taking the
% signal, a comb filter will be passed through the signal. Depending on how
% many inputs are put into the function a different type of comb filter
% will be done. Type 1 does not assume periodic stimulation times and works
% by subtracting the previous stimulation artifact from the current one.
% Type 2 does assume periodic stimulation times and works the same as type
% 1. From this assumption, if you have stimulation times that are not
% periodic, you will get really poor filtering.
%   
% INPUTS:   Various number of inputs depending on the comb filter type. In
% general, the first input is the raw data. The next input depends on if it
% is a type 1 or type 2 comb filter. Type 1 uses an alpha function to decay
% a stimulus artifact that is to be subtracted from the raw signal. Type 2
% assumes periodic stimulation and subtracts the stimulus artifact at fixed
% intervals.
%           raw_data    [=] Output signal (un processed data), row vector
%           Ts          [=] Period of stimulation
%                   OR
%           stimTime    [=] Vector the same length of raw_data with 1's at
%                           indices where a stimulation occured.
% OUTPUTS:  filt_sig    [=] The filtered signal after the Comb filter was
%                           applied
%           runTime     [=] Time it took to run the filter on the data

if nargin>2  % Comb filter type 1
    [filt_sig,runTime] = type1(varargin{1},varargin{2},varargin{3});
else         % Comb filter type 2
    [filt_sig,runTime] = type2(varargin{1},varargin{2});
end

end

% DESCRIPTION:
% Updated comb filter. This goes through the entire signal and subtracts
% the previous stim artifact from the next one. This implies that the first
% stim artifact will not be removed.
%
% INPUTS:   raw_sig     [=] The raw signal to be filtered
%           stimTime    [=] A vector of the sample index where stimulation
%                           was turned on
%           tau         [=] Time constant that decays the amount subtracted
%                           from the raw signal. Done to try to capture the
%                           evoked response. This value should be ~3x the
%                           number of sample points needed to capture the
%                           stim artifact.
function [filt_sig,runTime] = type1(raw_sig,stimTime,tau)
filt_sig = raw_sig;
alpha = 0;
count = 2;
A = tic;
for i = stimTime(count):length(raw_sig)
    if stimTime(count) == i
        prevStim = stimTime(count-1);
        currStim = stimTime(count);
        if count + 1 <= length(stimTime)
            count = count + 1;
        end
    end
    alpha = (1/(tau+1))^(i-currStim);
    filt_sig(i) = raw_sig(i)-alpha*raw_sig((i-currStim)+prevStim);
end
runTime = toc(A);
end

% LEGACY CODE. Comb filter that filters the incoming signal by the period
% of the stimulation
function filt_sig = type2(raw_sig,Ts)
A = tic;
v_prev = raw_sig(1:Ts);
filt_sig = v_prev;
for i = 1:round(length(raw_sig)/Ts)-1
    % apply comb
    range = Ts*i+1:Ts*(i+1);
    if range(end)>length(raw_sig)
        range = Ts*i:length(raw_sig);
        v_cur = raw_sig(range);
    else
        v_cur = raw_sig(range);
        filt_sig = [filt_sig;v_cur-v_prev];
    end
    
    % Update v_prev
    v_prev = v_cur;
end

if length(filt_sig)~=length(raw_sig)
    filt_sig = [filt_sig;raw_sig(length(filt_sig)+1:end)];
end
runTime = toc(A);
end