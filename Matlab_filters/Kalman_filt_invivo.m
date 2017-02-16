function [FiltData,Artifact] = Kalman_filt_invivo(raw_sig,stimTime,...
    stimVec,stimArt,Fs,respDelay)

%%%%%%%%%%%% Create Stimulus artifact model %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Get template of stimulus artifact with response
StimResp = zeros(length(stimTime),respDelay);
mu_s = mean(raw_sig);
mu_u = mean(stimArt);
y = raw_sig - mu_s;

for i=1:length(stimTime)-3
    StimResp(i,:)=y(stimTime(i):stimTime(i)+respDelay-1);
end;
stimTemplate = mean(StimResp,1);

% I don't understand what is going on from here
SR = size(StimResp,2);
M = ceil(SR/2) - 1;
H = hankel(stimTemplate(2:M+1),stimTemplate(M+1:2*M+1));
H_hat = H(:,1:end-1);
Hs_hat = H(:,2:end);

[U_hat,S_hat,V_hat] = svd(H_hat);
s_vals_est = diag(S_hat);

data.U = U_hat;
data.S = S_hat;
data.V = V_hat;
data.Hs = Hs_hat;

% Plot Signular Values to determine best model order
% figure;
% plot(1:M,s_vals_est,'o-');

% Build Model of Stimulus Artifact
MdlOrders = 3:5;
SA_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,stimTemplate,MdlOrders);

%%%%%%%%%%%% Create Evoked Response model %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Acquire Stimulus Artifact for Evoked Response model
k = respDelay;
g = respDelay+40;
StimResp = zeros(length(stimTime),g-k);
mu_s = mean(raw_sig);
mu_u = mean(stimArt);
y = raw_sig - mu_s;
for i=1:length(stimTime)-3
    StimResp(i,:)=y(stimTime(i)+k:stimTime(i)+g-1);
end;
erTemplate = mean(StimResp,1);

SR = size(StimResp,2);
M = ceil(SR/2) - 1;
H = hankel(erTemplate(2:M+1),erTemplate(M+1:2*M+1));
H_hat = H(:,1:end-1);
Hs_hat = H(:,2:end);

[U_hat,S_hat,V_hat] = svd(H_hat);
s_vals_est = diag(S_hat);

data.U = U_hat;
data.S = S_hat;
data.V = V_hat;
data.Hs = Hs_hat;

% Plot Signular Values to determine best model order
% figure;
% plot(1:M,s_vals_est,'o-')

% Build Model for Evoked Response
MdlOrders = 2:6;
ER_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,erTemplate,MdlOrders);

%%%%%%%%%%%% Run Kalman Filter %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Kalman filter parameters
noise_vals.SA = 1e-10;
noise_vals.ER = 10;
noise_vals.raw_data = 1e-10;

% FOR SIMULATION
% [FiltData,Artifact] = KalmanStimRemove(raw_sig,stimVec,SA_Models{4},...
%     ER_Models{3},noise_vals);
% FOR IN VIVO
[FiltData,Artifact] = KalmanStimRemove(raw_sig,stimVec,SA_Models{4},...
    ER_Models{3},noise_vals);

end