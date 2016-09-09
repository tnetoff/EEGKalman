% Wobble Oscillator Model
function y = WobbleOscillator(T)

fs = 1000;
dt = 1/fs;
sigma = 1;
theta = 1;
N = fs * T;
sigma = sqrt(sigma * 2*theta); % Stationary (long-term) variance

y = zeros(N,1);
w = zeros(N,1);

for i = 1:N
    y(i+1) = (cos(w*i) * x(i))/(sin(w*i)*y(i) + gamma*cos(i*t)*y(i-1) + gamma^2);
    w(i+1) = theta(mu - w(i))*dt + sigma*randn();
end