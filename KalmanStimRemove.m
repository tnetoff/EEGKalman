function [FiltData,Artifact] = KalmanStimRemove(data,Stim,Art_model,ER_model,noise)
% Extract Model Parameters
Aart = Art_model.A; Aer = ER_model.A;
Bart = Art_model.B; Ber = ER_model.B;
Cart = Art_model.C; Cer = ER_model.C;
Dart = Art_model.D; Der = ER_model.D;
R = noise.raw_data;
qr_art = Art_model.r;
qr_er = ER_model.r;
N = length(Aer);

% Build concatonated model
A = blkdiag(Aer,Aart);
B = [Ber;Bart];
C = [Cer,Cart];
D = mean([Der;Dart]);
x = zeros(length(A),1);
P = zeros(length(A));
Vart = noise.SA * eye(length(Aart));
Ver = noise.ER * eye(length(Aer));
Q = blkdiag(Ver,Vart);
%qr = mean([qr_er,qr_art]);
qr = qr_er;
% Time Constants for Raw Data noise decay
tau = 1.2;
sigmaRDecay=exp(-1/tau);

% Pre-allocate memory for filtered data and artifact
FiltData = zeros(length(data),1);
Artifact = zeros(length(data),1);

%% Run Kalman Filter
for i = 1:length(data)

    % Artifically incrase Raw Data Noise at Stim
    R = sigmaRDecay .* R;
    if Stim(i)==1
        R = 0.01;        
    end
    
    % Model prediction
    y_hat = C * x + D * Stim(i) + qr;
    
    % Compute Kalman gain factor:
    K = P * C' * inv(C * P * C' + R);
    
    % Correction based on observation:
    x = x + K * (data(i) - y_hat);
    P = P - K * C * P;
    
    % Time step update
    x = A * x + B * Stim(i);
    P = A * P * A' + Q;
    
    
    % Extract LFP model prediction only
    FiltData(i) = C(1:N) * x(1:N) + D * Stim(i) + qr; 
    
    % Extract Artifact model prediction only
    Artifact(i) = C(N+1:end) * x(N+1:end) + D * Stim(i) + qr;    
end

figure(1001);clf;
hold all
plot(data)
plot(FiltData);
plot(Stim.*10)
plot(Artifact);
legend('Raw Data','Filtered signal','StimCommand','ArtModel');
hold off;
end