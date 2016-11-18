function filt_sig = comb_filt(raw_sig,Ts)
%% Comb filter for electrical stimulation artifact removal
% Authors: Kenneth Louie[1] and Vivek Nagaraj[2]
% Affliation:   [1] University of Minnesota Department of Biomedical
%                   Engineering
%               [2] University of Minnesota Department of Neuroscience
% Version: 1.0
% Date Completed: v1.0 10/25/2016
% DESCRIPTION:
%   
% INPUTS:   raw_data    [=] Output signal (un processed data), row vector
%           Ts          [=] Period of stimulation
% OUTPUTS:  filt_sig    [=] The filtered signal after the Comb filter was
%                           applied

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

end