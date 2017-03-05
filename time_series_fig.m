figure; % All filtered signals

%% Periodic
xmin = 35.727;
xmax = xmin+0.025;
ymin = -15; 
ymax = 15;

H(1) = subplot(5,2,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_blank{3},'color',[160,32,240]./255); 
plot(time,nSignals{6},'color',[255,215,0]./256,'linewidth',1.5,'linewidth',1.5); hold off;
ylabel('Blanking','fontsize',14);
pos = get(gca,'pos');
pos(1) = pos(1)-0.08;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.06;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'pos',pos,'fontsize',14);

H(2) = subplot(5,2,3);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b');
plot(time,nSignals{6},'color',[255,215,0]./256,'linewidth',1.5,'linewidth',1.5); hold off;
ylabel('Comb','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(3) = subplot(5,2,5);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_template{3},'-g'); 
plot(time,nSignals{6},'color',[255,215,0]./256,'linewidth',1.5,'linewidth',1.5); hold off;
ylabel('Template','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(4) = subplot(5,2,7);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-c'); hold off;
ylabel('FIR','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

H(5) = subplot(5,2,9);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_Kalman{3},'-k');
plot(time,nSignals{6},'color',[255,215,0]./256,'linewidth',1.5,'linewidth',1.5); hold off;
ylabel('Kalman','fontsize',14);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'fontsize',14);

pos = get(H(1),'pos');
for i = 2:length(H)
    pos(2) = pos(2)-0.195;
    set(H(i),'pos',pos);
end

%% Poisson
xmin = 49.077;
xmax = xmin+0.025;
ymin = -15;
ymax = 15;

H(1) = subplot(5,2,2);
p1 = plot(time,nSignals{3},'-r'); hold on;
p2 = plot(time,nSignals_blank{6},'color',[160,32,240]./255);
plot(time,nSignals{7},'color',[255,215,0]./256,'linewidth',1.5); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.06;
% set(gca,'xlim',[8.470 8.495],'ylim',[-120 95],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[],'pos',pos);

H(2) = subplot(5,2,4);
plot(time,nSignals{3},'-r'); hold on;
p3 = plot(time,nSignals_comb{6},'-b');
plot(time,nSignals{7},'color',[255,215,0]./256,'linewidth',1.5); hold off;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[]);

H(3) = subplot(5,2,6);
plot(time,nSignals{3},'-r'); hold on;
p4 = plot(time,nSignals_template{6},'-g');
plot(time,nSignals{7},'color',[255,215,0]./256,'linewidth',1.5); hold off;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[]);

H(4) = subplot(5,2,8);
plot(time,nSignals{3},'-r'); hold on;
p5 = plot(time,nSignals_FIR{6},'-c');
plot(time,nSignals{7},'color',[255,215,0]./256,'linewidth',1.5); hold off;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[]);

H(5) = subplot(5,2,10);
plot(time,nSignals{3},'-r'); hold on;
p7 = plot(time,nSignals_Kalman{6},'-k');
plot(time,nSignals{7},'color',[255,215,0]./256,'linewidth',1.5); hold off;
set(gca,'xlim',[xmin xmax],'ylim',[ymin ymax],...
    'xtick',[],'ytick',[]);

pos = get(H(1),'pos');
for i = 2:length(H)
    pos(2) = pos(2)-0.195;
    set(H(i),'pos',pos);
end

%% Add axis ticks and labels