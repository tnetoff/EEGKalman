function [varargout] = kalmann_filt(raw_data,stim,Model)
A = Model.A;
B = Model.B;
C = Model.C;


% Iterate Kalman Filter

for i = 1:length(Data)
    s(end).z=Data(i);
    s(end).u=STIM(i);
    if Stim(i)==1
        Stim_time=i;
    end
    
    sigmaT = sigmaTDecay*sigmaT;
    s(end).R = sigmaRDecay*s(end).R;
    if(i==Stim_time)
        sigmaT = 0;
        s(end).R =.01;
    end
    
   % Update Covariance Matrix
   Q = G * blkdiag(sigmaE^2, sigmaT^2*eye(rho)) *G' ;

   % Compute Kalman gain factor:
   K = P * C' * inv(C * P * C' + R);

   % Correction based on observation:
   x = x + K * (z - C * x);
   P = P - K * C * P;
   
   % Time Update:
   x = A * x + B * u;
   P = A * P * A' + Q;
   
   
   FiltData(i)=s.x(1);
   Artifact(i)=s.x(Nar+1);
end

end