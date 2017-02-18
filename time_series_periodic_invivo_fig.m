figure; % All filtered signals

xmin = 5;
xmax = xmin + 0.02;
ymin = -2e-4;
ymax = 0.5e-3;

H(1) = subplot(5,1,1);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_blank{2},'-','color',[160,32,240]./255); hold off;
ylabel('Blanking','fontsize',14);
pos = get(gca,'pos');
pos(1) = pos(1)-0.05;
pos(2) = pos(2);
pos(3) = pos(3)*1.15;
pos(4) = pos(4)+0.06;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'pos',pos,'fontsize',14);

H(2) = subplot(5,1,2);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_comb{2},'-b'); hold off;
ylabel('Comb','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(3) = subplot(5,1,3);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_template{2},'-g'); hold off;
ylabel('Template','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(4) = subplot(5,1,4);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_FIR{2},'-c'); hold off;
ylabel('FIR','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(5) = subplot(5,1,5);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_Kalman{2},'-k'); hold off;
ylabel('Kalman','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

for i = 2:length(H)
    pos(2) = pos(2)-0.19;
    set(H(i),'pos',pos);
end