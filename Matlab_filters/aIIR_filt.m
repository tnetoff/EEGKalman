function [stim_est,filt_sig,runTime] = aIIR_filt(raw_data,stimTime,order,LR)
%% Adaptive IIR filter for electrical stimulation artifact removal
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.0  Initial
%          1.1  Added run time output
% Date Completed: v1.0 10/25/2016
%                 v1.1 12/19/2016
% DESCRIPTION:
%  Uses the least mean squares (LMS) algorithm to tune FIR filter
%  coefficients. This is done to minimize the error between the desired and
%  actual signal.
% INPUTS:   raw_data    [=] Output signal (un processed data), row vector
%                           or column vector
%           stimTime    [=] Same length as raw_data. This is a vector of
%                           0's and 1's, indicating a stimulation was
%                           delivered
%           order       [=] Order of the FIR filter
%           LR          [=] The learning rate for the IIR filter
%                           coefficients
% OUTPUTS:  stim_est    [=] Estimated stimulus model. This is what is
%                           subtracted from the raw data.
%           filt_sig    [=] The filtered signal after the FIR filter was
%                           applied
%           runTime     [=] Time it took to run the filter on the data

% Miscellaneous variables
N = length(raw_data);   % Length of the raw data
b = zeros(order,1);     % IIR filter coefficients
a = zeros(order,1);     % IIR filter coefficients

% Output vectors
stim_est_first = zeros(N,1);
stim_est = zeros(N,1);
filt_sig = zeros(N,1);

% Run filter
A = tic;
for i=order+1:N
    % B Coefficient 
    for j=1:order;
        stim_est_first(i) = stim_est_first(i) + stimTime(i-j+1)*b(j);
    end
    
    % A Coefficient
    stim_est(i) = stim_est_first(i);
    for j=1:order;
        stim_est(i) = stim_est(i) + stim_est_first(i-j)*a(j);
    end
    
    % Filtered signal
    filt_sig(i) = raw_data(i) - stim_est(i);
     
    % Update coefficients
    for j=1:order;
        a(j) = a(j) + LR*filt_sig(i)*stim_est_first(i-j+1);
        b(j) = b(j) + LR*filt_sig(i)*stimTime(i-j+1);
    end
end
runTime = toc(A);
end