figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
H(1) = subplot(5,2,1:2:9); hold on;
plot(time,nSignals{3}+820,'-r'); 
plot(time,nSignals_comb{5}+820,'-b');
plot(time,nSignals_template{5}+615,'-g');
plot(time,nSignals_IIR{5}+410,'-c');
plot(time,nSignals_FIR{5}+205,'-m');
plot(time,nSignals_Kalman{5},'-k');
% Place legend
leg_hand = legend(H(1),'Raw','Comb','Template','IIR','FIR','Kalman',...
    'orientation','horizontal');
set(leg_hand,'box','off','position',[0 0.95 0.9 0.041]);

plot(time,nSignals{3}+820,'-r'); plot(time,nSignals_comb{5}+820,'-b');
plot(time,nSignals{3}+615,'-r'); plot(time,nSignals_template{5}+615,'-g');
plot(time,nSignals{3}+410,'-r'); plot(time,nSignals_IIR{5}+410,'-c');
plot(time,nSignals{3}+205,'-r'); plot(time,nSignals_FIR{5}+205,'-m');
plot(time,nSignals{3},'-r'); plot(time,nSignals_Kalman{5},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
set(gca,'xlim',[8.470 8.510],'ylim',[-120 920],'xtick',[],'ytick',[],...
    'pos',pos);
r = rectangle('Position',[8.470 -120 8.495-8.470 1040],'linewidth',2);

H(2) = subplot(5,2,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_comb{5},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
set(gca,'xlim',[8.470 8.495],'ylim',[-120 95],...
    'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,4);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_template{5},'-g'); hold off;
set(gca,'xlim',[8.470 8.495],'ylim',[-120 95],...
    'xtick',[],'ytick',[]);

H(4) = subplot(5,2,6);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_IIR{5},'-c'); hold off;
set(gca,'xlim',[8.470 8.495],'ylim',[-120 95],...
    'xtick',[],'ytick',[]);

H(5) = subplot(5,2,8);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_FIR{5},'-m'); hold off
set(gca,'xlim',[8.470 8.495],'ylim',[-120 95],...
    'xtick',[],'ytick',[]);

H(6) = subplot(5,2,10);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_Kalman{5},'-k'); hold off;
set(gca,'xlim',[8.470 8.495],'ylim',[-120 95],...
    'xtick',[],'ytick',[]);

pos = get(H(2),'pos');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.145;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.001;
for i = 2:length(H)
    pos(2) = pos(2)-0.183;
    set(H(i),'pos',pos);
end