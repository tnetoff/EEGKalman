figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
H(1) = subplot(5,2,[1:2:9]); hold on;
plot(r_time,RandomStimData(:,2)+0.0020,'-r'); 
plot(r_time,nSignals_comb{4}+0.0020,'-b');
plot(r_time,nSignals_template{4}+0.0015,'-g');
plot(r_time,nSignals_IIR{4}+0.0010,'-c');
plot(r_time,nSignals_FIR{4}+0.0005,'-m');
plot(r_time,nSignals_Kalman{4},'-k');
% Place legend
leg_hand = legend(H(1),'Raw','Comb','Template','IIR','FIR','Kalman',...
    'orientation','horizontal');
set(leg_hand,'box','off','position',[0 0.95 0.9 0.041]);

plot(r_time,RandomStimData(:,2)+0.0020,'-r'); plot(r_time,nSignals_comb{4}+0.0020,'-b');
plot(r_time,RandomStimData(:,2)+0.0015,'-r'); plot(r_time,nSignals_template{4}+0.0015,'-g');
plot(r_time,RandomStimData(:,2)+0.0010,'-r'); plot(r_time,nSignals_IIR{4}+0.0010,'-c');
plot(r_time,RandomStimData(:,2)+0.0005,'-r'); plot(r_time,nSignals_FIR{4}+0.0005,'-m');
plot(r_time,RandomStimData(:,2),'-r'); plot(r_time,nSignals_Kalman{4},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
set(gca,'xlim',[10.3 10.8],'ylim',[-2.5E-4 22.5E-4],'xtick',[],'ytick',[],...
    'pos',pos);
r = rectangle('Position',[10.35 -2.5E-4 10.50-10.35 25E-4],'linewidth',2);

H(2) = subplot(5,2,2);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_comb{4},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
set(gca,'xlim',[10.35 10.50],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,4);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_template{4},'-g'); hold off;
set(gca,'xlim',[10.35 10.50],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(4) = subplot(5,2,6);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_IIR{4},'-c'); hold off;
set(gca,'xlim',[10.35 10.50],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(5) = subplot(5,2,8);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_FIR{4},'-m'); hold off
set(gca,'xlim',[10.35 10.50],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

H(6) = subplot(5,2,10);
plot(r_time,RandomStimData(:,2),'-r'); hold on;
plot(r_time,nSignals_Kalman{4},'-k'); hold off;
set(gca,'xlim',[10.35 10.50],'ylim',[-0.00025, 0.00025],...
    'xtick',[],'ytick',[],'pos',pos);

pos = get(H(2),'pos');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.145;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.001;
for i = 2:length(H)
    pos(2) = pos(2)-0.183;
    set(H(i),'pos',pos);
end