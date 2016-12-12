figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
H(1) = subplot(5,2,[1:2:9]); hold on;
plot(p_time,PeriodicStimData(:,2)+0.0024,'-r'); 
plot(p_time,nSignals_comb{2}+0.0024,'-b');
plot(p_time,nSignals_template{2}+0.0018,'-g');
plot(p_time,nSignals_IIR{2}+0.0012,'-c');
plot(p_time,nSignals_FIR{2}+0.0006,'-m');
plot(p_time,nSignals_Kalman{2},'-k');
% Place legend
leg_hand = legend(H(1),'Raw','Comb','Template','IIR','FIR','Kalman',...
    'orientation','horizontal');
set(leg_hand,'box','off','position',[0 0.95 0.9 0.041]);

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
set(gca,'xlim',[16.2 17.7],'ylim',[-4E-4 26.5E-4],'xtick',[],'ytick',[],...
    'pos',pos);
r = rectangle('Position',[16.38 -4E-4 16.55-16.38 30.5E-4],'linewidth',2);

H(2) = subplot(5,2,2);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_comb{2},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,4);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_template{2},'-g'); hold off;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

H(4) = subplot(5,2,6);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_IIR{2},'-c'); hold off;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

H(5) = subplot(5,2,8);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_FIR{2},'-m'); hold off
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

H(6) = subplot(5,2,10);
plot(p_time,PeriodicStimData(:,2),'-r'); hold on;
plot(p_time,nSignals_Kalman{2},'-k'); hold off;
set(gca,'xlim',[16.38 16.55],'xtick',[],'ytick',[]);

pos = get(H(2),'pos');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.145;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.001;
for i = 2:length(H)
    pos(2) = pos(2)-0.183;
    set(H(i),'pos',pos);
end