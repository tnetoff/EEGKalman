function [FiltData,Artifact,runTime] = Kalman_filt(raw_sig,clean_sig,stimTime,...
    stimVec,stimArt,Fs,respDelay,noiseVal,tau)

%%%%%%%%%%%% Create Stimulus artifact model %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Get template of stimulus artifact with response
mu_s = mean(raw_sig);
mu_u = mean(stimArt);
y = raw_sig - mu_s;

% Get template for stim
ind = find(stimTime<400000);
for i=1:length(ind)
    StimResp(i,:)=y(stimTime(i):stimTime(i)+respDelay-1);
end;
stimTemplate = mean(StimResp,1);
if isempty(find(stimVec>0))
    stimTemplate = zeros(size(stimTemplate));
end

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
MdlOrders = 3:7;
SA_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,stimTemplate,MdlOrders);

%%%%%%%%%%%% Create Evoked Response model %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Acquire Stimulus Artifact for Evoked Response model
g = respDelay+175*2;
StimResp = zeros(length(stimTime),g);
mu_s = mean(clean_sig);
mu_u = mean(stimArt);
y = clean_sig - mu_s;
for i=1:length(stimTime)-3
    StimResp(i,:)=y(stimTime(i):stimTime(i)+g-1);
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
MdlOrders = 3:7;
ER_Models = ModelResponse(SR,Fs,data,mu_s,mu_u,erTemplate,MdlOrders);

%%%%%%%%%%%% Run Kalman Filter %%%%%%%%%%%%%%%%%%%%%%%%%%%%

% Kalman filter parameters
noise_vals.SA = noiseVal(1);
noise_vals.ER = noiseVal(2);
noise_vals.raw_data = noiseVal(3);

% Determine "best" model order for stimulus artifact
SA_Model_Ave = 99999999;
SA_Model_Order = 0;
for z = 3:length(SA_Models)
    eigVals = abs(eig(SA_Models{z}.A));
    if isempty(find(eigVals>=1))
        if mean(eigVals)<SA_Model_Ave
            SA_Model_Ave = mean(eigVals);
            SA_Model_Order = z;
        end
    end
end
if SA_Model_Order == 0
    SA_Model_Order = 5;
end

% Determine "best" model order for evoked response
ER_Model_Ave = 99999999;
ER_Model_Order = 0;
for z = 3:length(ER_Models)
    eigVals = abs(eig(ER_Models{z}.A));
    if isempty(find(eigVals>=1))
        if mean(eigVals)<ER_Model_Ave
            ER_Model_Ave = mean(eigVals);
            ER_Model_Order = z;
        end
    end
end
if ER_Model_Order == 0
    ER_Model_Order = 4;
end

[FiltData,Artifact,runTime] = KalmanStimRemove(raw_sig,stimVec,...
    SA_Models{SA_Model_Order},ER_Models{ER_Model_Order},noise_vals,tau);

end