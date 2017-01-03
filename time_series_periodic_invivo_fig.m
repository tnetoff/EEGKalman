figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
H(1) = subplot(6,2,[1:2:11]); hold on;
plot(p_time,PeriodicStimData(:,2)+0.0030,'-r'); 
plot(p_time,nSignals_blank{2}+0.0030,'-','color',[160,32,240]./255);
plot(p_time,nSignals_comb{2}+0.0024,'-b');
plot(p_time,nSignals_template{2}+0.0018,'-g');
plot(p_time,nSignals_IIR{2}+0.0012,'-c');
plot(p_time,nSignals_FIR{2}+0.0006,'-m');
plot(p_time,nSignals_Kalman{2},'-k');
% Place legend
leg_hand = legend(H(1),'Raw','Blanking','Comb','Template',...
    'FIR','IIR','Kalman','orientation','horizontal');
set(leg_hand,'box','off','position',[0 0.95 0.9 0.041],'fontsize',8);

plot(p_time,PeriodicStimData(:,2)+0.0030,'-r'); plot(p_time,nSignals_blank{2}+0.0030,'-','color',[160,32,240]./255);
plot(p_time,PeriodicStimData(:,2)+0.0024,'-r'); plot(p_time,nSignals_comb{2}+0.0024,'-b');
plot(p_time,PeriodicStimData(:,2)+0.0018,'-r'); plot(p_time,nSignals_template{2}+0.0018,'-g');
plot(p_time,PeriodicStimData(:,2)+0.0012,'-r'); plot(p_time,nSignals_IIR{2}+0.0012,'-c');
plot(p_time,PeriodicStimData(:,2)+0.0006,'-r'); plot(p_time,nSignals_FIR{2}+0.0006,'-m');
plot(p_time,PeriodicStimData(:,2),'-r'); plot(p_time,nSignals_Kalman{2},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
set(gca,'xlim',[16.2 17.7],'ylim',[-4E-4 32.5E-4],'xtick',[],'ytick',[],...
    'pos',pos);
r = rectangle('Position',[16.38 -4E-4 16.55-16.38 36.5E-4],'linewidth',2);

H(2) = subplot(6,2,2);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_blank{2},'-','color',[160,32,240]./255); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2)-0.01;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.04;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(6,2,4);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_comb{2},'-b'); hold off;
pos = get(gca,'pos');
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[],'pos',pos);

H(4) = subplot(6,2,6);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_template{2},'-g'); hold off;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

H(5) = subplot(6,2,8);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_FIR{2},'-c'); hold off;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

H(6) = subplot(6,2,10);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_IIR{2},'-m'); hold off
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

H(7) = subplot(6,2,12);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_Kalman{2},'-k'); hold off;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

pos = get(H(2),'pos');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.145;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.001;
for i = 2:length(H)
    pos(2) = pos(2)-0.155;
    set(H(i),'pos',pos,'ylim',[-0.0004 0.00028]);
end