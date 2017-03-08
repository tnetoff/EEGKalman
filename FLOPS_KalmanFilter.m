%% FLOPS for Kalman Filter
clear;
total_flops = 0;

% Prediction step
% y = Cx + Du
N = 5;      % Evoked Potential Model order 
M = 4;      % Stimulation Artifact Model order
L = N*M;

PS_flops = 2*L - 1 + 1 + 1;
total_flops = total_flops + PS_flops;

% Kalman Gain Calculation
% K = P * C * inv(C * P * C' + R)
% P is (L x L), C = L x 1, R is 1 x 1

KG_flops = (L*L) * (2*L - 1) + 1 + 1 + (2*L - 1)*L + (2*L - 1) + (L*L);
total_flops = total_flops + KG_flops;

% State update step calculation
% x = x + K * (y - LFP_noisy) 

SU_flops = 2*L + 1;
total_flops = total_flops + SU_flops;

% Covariance update step calculation
% P = (I - K * C) * P'

CU_flops = L + (L*L) + (L*L)*(2*L-1);
total_flops = total_flops + CU_flops;

% Time update step
% P = APA + V
% x = Ax + Bu

PU_flops = (L*L)*(2*L-1) + (L*L)*(2*L-1) + L*L;
TU_flops = 2*L - 1 + 2*L;

total_flops = total_flops + PU_flops + TU_flops;

fprintf(['\nFLOPS for ' num2str(N) 'th order EP model and ' num2str(M) ...
    'th order SA model = ' num2str(total_flops) '\n']);