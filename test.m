close all; clear all; clc;
N = 500;
z = tf('z');
StimRespModel = 1/((1 -(0.001 +0.1i)*z^-1)*(1-(0.001-0.1i)*z^-1));
input = zeros(N,1);
StimInt = 10;
input(1:StimInt:N)=1;

StimResp = lsim(StimRespModel,input);
NoiseAmp = 0;
StimResp = StimResp + NoiseAmp*randn(N,1);
figure(1); plot(StimResp);

NumCoefs = 3;
b = zeros(NumCoefs,1);
a = zeros(NumCoefs,1);

y = zeros(N,1);
g = zeros(N,1);
err = zeros(N,1);
LearnRate = 0.1;
for i=NumCoefs+1:N
    for j=1:NumCoefs;
        g(i) = g(i) + input(i-j+1)*b(j);
    end;
    y(i) = g(i);
    for j=1:NumCoefs;
        y(i) = y(i) + g(i-j)*a(j);
    end;
    err(i) = y(i) - StimResp(i);
    for j=1:NumCoefs;
        a(j) = a(j) - 0.1*LearnRate*err(i)*g(i-j+1);
        b(j) = b(j) - LearnRate*err(i)*input(i-j+1);
    end;
    %plot(t(1:i), input(1:i), t(1:i),StimResp(1:i), t(1:i), y(1:i));
end;
t = 1:N;
figure(2);
subplot(2,1,1);
plot(t,StimResp,'-b',t,y,'-r');
hold all;
subplot(2,1,2);
plot(t,err);
hold all;
