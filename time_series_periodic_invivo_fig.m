figure; % All filtered signals

xmin = 5;
xmax = xmin + 0.02;
ymin = -2e-4;
ymax = 5e-4;

H(1) = subplot(5,1,1);
plot(p_time,PeriodicStimData(:,2),'-k','linewidth',1.5); hold on;
plot([p_time(25017),p_time(25017)],[ymin ymax],'--r','linewidth',1.5);
plot([p_time(25068),p_time(25068)],[ymin ymax],'--r','linewidth',1.5);
plot(p_time,nSignals_blank{2},'-','color',[160,32,240]./256,'linewidth',2); hold off;
% plot(p_time,nSignals_blank{2},':','color',[0,0,0,0.50],'linewidth',1.5); hold off;
rectangle('Position',[xmin+0.001,2.5e-4,0.0015,1e-8],'Linewidth',1.5);
rectangle('Position',[xmin+0.001,2.5e-4,0.00001,2e-4],'Linewidth',1.5);
text(xmin+0.0005,3e-4,'5mV','fontsize',8,'Rotation',90);
text(xmin+0.0012,2e-4,'3ms','fontsize',8);
ylabel('Blanking','fontsize',14);
pos = get(gca,'pos');
pos(1) = pos(1)-0.05;
pos(2) = pos(2);
pos(3) = pos(3)*1.15;
pos(4) = pos(4)+0.06;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'pos',pos,'fontsize',14);

H(2) = subplot(5,1,2);
plot(p_time,PeriodicStimData(:,2),'-k','linewidth',1.5); hold on;
plot([p_time(25017),p_time(25017)],[ymin ymax],'--r','linewidth',1.5);
plot([p_time(25068),p_time(25068)],[ymin ymax],'--r','linewidth',1.5);
plot(p_time,nSignals_template{2},'-g','linewidth',2); hold off;
% plot(p_time,nSignals_template{2},':','color',[0,0,0,0.50],'linewidth',1.5); hold off;
ylabel('Template','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(3) = subplot(5,1,3);
plot(p_time,PeriodicStimData(:,2),'-k','linewidth',1.5); hold on;
plot([p_time(25017),p_time(25017)],[ymin ymax],'--r','linewidth',1.5);
plot([p_time(25068),p_time(25068)],[ymin ymax],'--r','linewidth',1.5);
plot(p_time,nSignals_comb{2},'-b','linewidth',2); hold off;
% plot(p_time,nSignals_comb{2},':','color',[0,0,0,0.50],'linewidth',1.5); hold off;
ylabel('Comb','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(4) = subplot(5,1,4);
plot(p_time,PeriodicStimData(:,2),'-k','linewidth',1.5); hold on;
plot([p_time(25017),p_time(25017)],[ymin ymax],'--r','linewidth',1.5);
plot([p_time(25068),p_time(25068)],[ymin ymax],'--r','linewidth',1.5);
plot(p_time,nSignals_FIR{2},'-c','linewidth',2); hold off;
% plot(p_time,nSignals_FIR{2},':','color',[0,0,0,0.50],'linewidth',1.5); hold off;
ylabel('aFAR','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(5) = subplot(5,1,5);
plot(p_time,PeriodicStimData(:,2),'-k','linewidth',1.5); hold on;
plot([p_time(25017),p_time(25017)],[ymin ymax],'--r','linewidth',1.5);
plot([p_time(25068),p_time(25068)],[ymin ymax],'--r','linewidth',1.5);
plot(p_time,nSignals_Kalman{2},'-m','linewidth',2); hold off;
% plot(p_time,nSignals_Kalman{2},':','color',[0,0,0,0.50],'linewidth',1.5); hold off;
ylabel('KaRA','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

for i = 2:length(H)
    pos(2) = pos(2)-0.19;
    set(H(i),'pos',pos);
end