function plotSpectrogram_invivo(signals,window,noverlap,F,fs)
N = length(signals);
time = 0:1/5000:(length(signals{1})-1)/5000;
xmin = 0; xmax = 1;
ymin = -4.5e-4; ymax = 7.5e-4;
H =[];
figure;

%% Unfiltered
H(end+1) = subplot(N,2,1);
[s,f,t,p] = spectrogram(signals{1},window,noverlap,F,fs);
imagesc(t,f,10*log10(p),[-150 -90]);
% rectangle('Position',[0.1,200,0.001,150],'linewidth',1.5);
% text(0.075,200,'150 Hz','fontsize',8,'Rotation',90);
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[0 500],'yticklabel',{'0','500'},'yticklabelrotation',90,'fontsize',14);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[]);
yHand = ylabel('Unfiltered','fontsize',14);
yHand.Units = 'inches';
pos = yHand.Position;
% pos(1) = pos(1)+0.2;
pos(2) = pos(2)-0.4;
yHand.Position = pos;

H(end+1) = subplot(N,2,3);
plot(time,signals{1},'-k');
rectangle('Position',[0.1,3.5e-4,0.001,3.5e-4],'linewidth',1.5);
text(0.075,3e-4,'0.35mV','fontsize',8,'Rotation',90);

set(gca,'xlim',[xmin xmax],'xtick',[],'ylim',[ymin ymax],'ytick',[]);

%% Blanking
H(end+1) = subplot(N,2,5);
[s,f,t,p] = spectrogram(signals{2},window,noverlap,F,fs);
imagesc(t,f,10*log10(p),[-150 -90]);
% rectangle('Position',[0.1,200,0.001,150],'linewidth',1.5);
% text(0.075,200,'150 Hz','fontsize',8,'Rotation',90);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[0 500],'yticklabel',{'0','500'},'yticklabelrotation',45,'fontsize',14);
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[]);
yHand = ylabel('Blanking','fontsize',14);
yHand.Units = 'inches';
pos = yHand.Position;
% pos(1) = pos(1)+0.2;
pos(2) = pos(2)-0.4;
yHand.Position = pos;

H(end+1) = subplot(N,2,7);
plot(time,signals{2},'-k');
rectangle('Position',[0.1,3.5e-4,0.001,3.5e-4],'linewidth',1.5);
text(0.075,3e-4,'0.35mV','fontsize',8,'Rotation',90);
set(gca,'xlim',[xmin xmax],'xtick',[],'ylim',[ymin ymax],'ytick',[]);

%% Comb
H(end+1) = subplot(N,2,9);
[s,f,t,p] = spectrogram(signals{3},window,noverlap,F,fs);
imagesc(t,f,10*log10(p),[-150 -90]);
% rectangle('Position',[0.1,200,0.001,150],'linewidth',1.5);
% text(0.075,200,'150 Hz','fontsize',8,'Rotation',90);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[0 500],'yticklabel',{'0','500'},'yticklabelrotation',45,'fontsize',14);
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[]);
yHand = ylabel('Comb','fontsize',14);
yHand.Units = 'inches';
pos = yHand.Position;
% pos(1) = pos(1)+0.2;
pos(2) = pos(2)-0.4;
yHand.Position = pos;

H(end+1) = subplot(N,2,11);
plot(time,signals{3},'-k');
rectangle('Position',[0.1,3.5e-4,0.001,3.5e-4],'linewidth',1.5);
text(0.075,3e-4,'0.35mV','fontsize',8,'Rotation',90);
set(gca,'xlim',[xmin xmax],'xtick',[],'ylim',[ymin ymax],'ytick',[]);

%% Template
H(end+1) = subplot(N,2,2);
[s,f,t,p] = spectrogram(signals{4},window,noverlap,F,fs);
imagesc(t,f,10*log10(p),[-150 -90]);
% rectangle('Position',[0.1,200,0.001,150],'linewidth',1.5);
% text(0.075,200,'150 Hz','fontsize',8,'Rotation',90);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[0 500],'yticklabel',{'0','500'},'yticklabelrotation',45,'fontsize',14);
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[]);
yHand = ylabel('Template','fontsize',14);
yHand.Units = 'inches';
pos = yHand.Position;
% pos(1) = pos(1)+0.2;
pos(2) = pos(2)-0.4;
yHand.Position = pos;

H(end+1) = subplot(N,2,4);
plot(time,signals{4},'-k')
rectangle('Position',[0.1,3.5e-4,0.001,3.5e-4],'linewidth',1.5);
text(0.075,3e-4,'0.35mV','fontsize',8,'Rotation',90);
set(gca,'xlim',[xmin xmax],'xtick',[],'ylim',[ymin ymax],'ytick',[]);

%% FIR
H(end+1) = subplot(N,2,6);
[s,f,t,p] = spectrogram(signals{5},window,noverlap,F,fs);
imagesc(t,f,10*log10(p),[-150 -90]);
% rectangle('Position',[0.1,200,0.001,150],'linewidth',1.5);
% text(0.075,200,'150 Hz','fontsize',8,'Rotation',90);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[0 500],'yticklabel',{'0','500'},'yticklabelrotation',45,'fontsize',14);
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[]);
yHand = ylabel('FIR','fontsize',14);
yHand.Units = 'inches';
pos = yHand.Position;
% pos(1) = pos(1)+0.2;
pos(2) = pos(2)-0.4;
yHand.Position = pos;

H(end+1) = subplot(N,2,8);
plot(time,signals{5},'-k');
rectangle('Position',[0.1,3.5e-4,0.001,3.5e-4],'linewidth',1.5);
text(0.075,3e-4,'0.35mV','fontsize',8,'Rotation',90);
set(gca,'xlim',[xmin xmax],'xtick',[],'ylim',[ymin ymax],'ytick',[]);

%% Kalman
H(end+1) = subplot(N,2,10);
[s,f,t,p] = spectrogram(signals{6},window,noverlap,F,fs);
imagesc(t,f,10*log10(p),[-150 -90]);
% rectangle('Position',[0.1,200,0.001,150],'linewidth',1.5);
% text(0.075,200,'150 Hz','fontsize',8,'Rotation',90);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[0 500],'yticklabel',{'0','500'},'yticklabelrotation',45,'fontsize',14);
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[xmin xmax],'xtick',[],'ytick',[]);
yHand = ylabel('Kalman','fontsize',14);
yHand.Units = 'inches';
pos = yHand.Position;
% pos(1) = pos(1)+0.2;
pos(2) = pos(2)-0.4;
yHand.Position = pos;

H(end+1) = subplot(N,2,12);
plot(time,signals{6},'-k');
rectangle('Position',[0.1,3.5e-4,0.001,3.5e-4],'linewidth',1.5);
text(0.075,3e-4,'0.35mV','fontsize',8,'Rotation',90);
set(gca,'xlim',[xmin xmax],'xtick',[],'ylim',[ymin ymax],'ytick',[]);

%% Create colorbar
axes('Position', [0.40 0.092 0.60 0.8930],'Visible','off','clim',[-150,-90]);
c_hand = colorbar('Fontsize',14,'limits',[-150,-90],'ytick',[-150 -90],...
    'yticklabel',{'-150','-90'},'Box','off');
c_hand.Label.String = 'dB';
c_hand.Label.FontSize = 14;
c_hand.Label.Rotation = 270;

%% Add x label to last subplot
xHand = get(H(6),'XLabel');
xHand.String = 'Time, s';
xHand.FontSize = 14;
xHand.Units = 'normalized';
pos = xHand.Position;
pos(1) = pos(1)+0.02;
pos(2) = pos(2)+0.08;
xHand.Position = pos;
set(H(6),'xtick',[0 1],'xticklabel',{'0','1'},'fontsize',14);

%% Move subplots
pos = get(H(1),'Position');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.02;
pos(3) = pos(3)+0.02;
pos(4) = pos(4)+0.04;
set(H(1),'Position',pos);
for i = 2:length(H)/2
    pos(2) = pos(2)-0.15;
    set(H(i),'Position',pos);
end

pos = get(H(7),'Position');
pos(2) = pos(2)+0.02;
pos(3) = pos(3)+0.02;
pos(4) = pos(4)+0.04;
set(H(7),'Position',pos);
for i = 8:length(H)
    pos(2) = pos(2)-0.15;
    set(H(i),'Position',pos);
end
end