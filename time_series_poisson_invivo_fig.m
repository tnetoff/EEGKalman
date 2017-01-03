figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
H(1) = subplot(6,2,[1:2:11]); hold on;
plot(r_time,RandomStimData(:,2)+0.0025,'-r'); 
plot(r_time,nSignals_blank{4}+0.0025,'-','color',[160,32,240]./255);
plot(r_time,nSignals_comb{4}+0.0020,'-b');
plot(r_time,nSignals_template{4}+0.0015,'-g');
plot(r_time,nSignals_FIR{4}+0.0010,'-c');
plot(r_time,nSignals_IIR{4}+0.0005,'-m');
plot(r_time,nSignals_Kalman{4},'-k');
% Place legend
leg_hand = legend(H(1),'Raw','Blanking','Comb','Template',...
    'FIR','IIR','Kalman','orientation','horizontal');
set(leg_hand,'box','off','position',[0.05 0.95 0.9 0.041],'fontsize',8);

plot(r_time,RandomStimData(:,2)+0.0025,'-r'); plot(r_time,nSignals_blank{4}+0.0025,'-','color',[160,32,240]./255);
plot(r_time,RandomStimData(:,2)+0.0020,'-r'); plot(r_time,nSignals_comb{4}+0.0020,'-b');
plot(r_time,RandomStimData(:,2)+0.0015,'-r'); plot(r_time,nSignals_template{4}+0.0015,'-g');
plot(r_time,RandomStimData(:,2)+0.0010,'-r'); plot(r_time,nSignals_FIR{4}+0.0010,'-c');
plot(r_time,RandomStimData(:,2)+0.0005,'-r'); plot(r_time,nSignals_IIR{4}+0.0005,'-m');
plot(r_time,RandomStimData(:,2),'-r'); plot(r_time,nSignals_Kalman{4},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
set(gca,'xlim',[10.3 10.8],'ylim',[-2.5E-4 27.5E-4],'xtick',[],'ytick',[],...
    'pos',pos);
r = rectangle('Position',[10.405 -2.5E-4 10.42-10.405 30E-4],'linewidth',2);

H(2) = subplot(6,2,2);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_blank{4},'-','color',[160,32,240]./255); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2)-0.01;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.04;
set(gca,'xlim',[10.405 10.42],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(6,2,4);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_comb{4},'-b'); hold off;
set(gca,'xlim',[10.405 10.42],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(4) = subplot(6,2,6);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_template{4},'-g'); hold off;
set(gca,'xlim',[10.405 10.42],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(5) = subplot(6,2,8);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_FIR{4},'-c'); hold off;
set(gca,'xlim',[10.405 10.42],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(6) = subplot(6,2,10);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_IIR{4},'-m'); hold off
set(gca,'xlim',[10.405 10.42],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(7) = subplot(6,2,12);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_Kalman{4},'-k'); hold off;
set(gca,'xlim',[10.405 10.42],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

pos = get(H(2),'pos');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.145;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.001;
for i = 2:length(H)
    pos(2) = pos(2)-0.155;
    set(H(i),'pos',pos);
end