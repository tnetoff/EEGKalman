function [Mdl,b,a] = ModelArtifact(data,stimtimes,pole,zero);
%% This function builds a model for stimulus artifacts

% Transfer Function model
% Initialize
artf=[]; 
u=[];tmp = [];
z1 = zero(1);
z2 = zero(2);
p1 = pole(1);
p2 = pole(2);
c = size(data);

if c(2) > 1;
    data = data';
end;
start = 0; % Number of points before stimtimes
stop = 150; % Number of points after stimtimes
input = [zeros(1,5);1;zeros(start+stop-5,1)];
for i =1:length(stimtimes)
    tmp(i,:)=data(stimtimes(i)-start:stimtimes(i)+stop);
    artf=[artf;data(stimtimes(i)-start:stimtimes(i)+stop)];
    u=[u;input];  
end
Mdl=iddata(artf,u,1);
StimArt = sum(tmp)/length(stimtimes); % Average stim artifact

%% Plot transfer function estimate of the stimulus artifact
for np=p1:p2;
    for nz=z1:z2;
        sysd = tfest(Mdl,np,nz,0,'Ts',1);
        b=sysd.num;
        a=sysd.den;
        figure;
        yy=filter(b(1:end),a,input);
        plot(yy,'LineWidth',3,'Color','r') % Plot Model
        hold on
        plot(tmp') % Plot Stim Artifact Data
        title(num2str([nz,np])) % Display number of zeros and poles
        legend('Model')
    end
end

end