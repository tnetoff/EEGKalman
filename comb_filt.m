function v_filt = comb_filt(Ts,raw_sig)
%% Applies a comb filter to a raw signal. This is done to remove
%   stimulation artifacts from applying a electrical current.
% INPUT:    Ts      [=] stimulation period
%           raw_sig [=] raw signal
% OUTPUT:   v_filt  [=] filtered signal

v_prev = raw_sig(1:Ts);
v_filt = v_prev;
for i = 1:(length(raw_sig)/Ts)-1
    % apply comb
    v_cur = raw_sig(Ts*i+1:Ts*(i+1));
    v_filt = [v_filt;v_cur-v_prev];
    
    % Update v_prev
    v_prev = v_cur;
end

end