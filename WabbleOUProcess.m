figure(4)
N=10000;
period=10;
dt =.1;

%Generate Center period wabble
mu = period/dt;
TC = period*20/dt;
Theta=(1-exp(-1/TC));
STD = period*0/dt;
sigma=STD*sqrt(Theta*dt);
DampTC = mu*1;
a=exp(-1/DampTC);

noise=1*randn(N,1);
c1=zeros(N,1);
s1=zeros(N,1);
p1 = mu*ones(N,1);

ThisPeriod=mu;
r = randn;
for i=3:N
    RLast = r;
    r=randn;
    ThisPeriod=ThisPeriod+Theta*(mu-ThisPeriod)+sigma*randn(1);
    p1(i)=ThisPeriod;
    w1=2*pi/(ThisPeriod);
    c1(i)=r-(a*RLast-2*a*c1(i-1))*cos(w1)-a^2*c1(i-2);
    c1(i)=r-(a*RLast-2*a*c1(i-1))*cos(w1)-a^2*c1(i-2);
% c1(i)=r-(RLast-2*a*c1(i-1))*cos(w1)-a^2*c1(i-2);     
% c1(i)=(1.99*a*c1(i-1))*cos(w1)-a^2*c1(i-2)+r;     
end;

figure(4);
subplot 211
plot(c1)
subplot 212
pwelch(c1,4096,512,4096, 1000/dt)