function s = kalmanf(s)
% Author: Zisheng Zhang, ECE University of Minnesota
% 04/12/2014
% set defaults for absent fields:
if ~isfield(s,'x'); s.x=nan*z; end
if ~isfield(s,'P'); s.P=nan; end
if ~isfield(s,'z'); error('Observation vector missing'); end
if ~isfield(s,'u'); s.u=0; end
if ~isfield(s,'A'); s.A=eye(length(x)); end
if ~isfield(s,'B'); s.B=0; end
if ~isfield(s,'Q'); s.Q=zeros(length(x)); end
if ~isfield(s,'R'); error('Observation covariance missing'); end
if ~isfield(s,'C'); s.C=eye(length(x)); end

if isnan(s.x)
    error('isnan')
   % initialize state estimate from first observation
   if diff(size(s.C))
      error('Observation matrix must be square and invertible for state autointialization.');
   end
   s.x = inv(s.C)*s.z;
   s.P = inv(s.C)*s.R*inv(s.C'); 
else
   
   % This is the code which implements the discrete Kalman filter:
   
   % Prediction for state vector and covariance:
   s.x = s.A*s.x + s.B*s.u;
   s.P = s.A * s.P * s.A' + s.Q;

   % Compute Kalman gain factor:
   K = s.P*s.C'*inv(s.C*s.P*s.C'+s.R);

   % Correction based on observation:
   s.x = s.x + K*(s.z-s.C*s.x);
   s.P = s.P - K*s.C*s.P;
   
   % Note that the desired result, which is an improved estimate
   % of the sytem state vector x and its covariance P, was obtained
   % in only five lines of code, once the system was defined. (That's
   % how simple the discrete Kalman filter is to use.) Later,
   % we'll discuss how to deal with nonlinear systems.

end

return