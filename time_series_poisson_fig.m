figure; % All filtered signals
H(1) = subplot(5,2,[1:2:9]); hold on;
plot(time,nSignals{3}+800,'-r'); plot(time,nSignals_comb{5}+800,'-b');
plot(time,nSignals{3}+600,'-r'); plot(time,nSignals_template{5}+600,'-g');
plot(time,nSignals{3}+400,'-r'); plot(time,nSignals_IIR{5}+400,'-c');
plot(time,nSignals{3}+200,'-r'); plot(time,nSignals_FIR{5}+200,'-m');
plot(time,nSignals{3},'-r'); plot(time,nSignals_Kalman{5},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
set(gca,'xlim',[17 17.25],'ylim',[-100 900],'xtick',[],'ytick',[],...
    'pos',pos);
r = rectangle('Position',[17.05 -100 17.10-17.05 1000],'linewidth',2);

H(2) = subplot(5,2,2);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_comb{5},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
set(gca,'xlim',[17.05 17.10],'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,4);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_template{5},'-g'); hold off;
set(gca,'xlim',[17.05 17.10],'xtick',[],'ytick',[]);

H(4) = subplot(5,2,6);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_IIR{5},'-c'); hold off;
set(gca,'xlim',[17.05 17.10],'xtick',[],'ytick',[]);

H(5) = subplot(5,2,8);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_FIR{5},'-m'); hold off
set(gca,'xlim',[17.05 17.10],'xtick',[],'ytick',[]);

H(6) = subplot(5,2,10);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_Kalman{5},'-k'); hold off;
set(gca,'xlim',[17.05 17.10],'xtick',[],'ytick',[]);

pos = get(H(2),'pos');
pos(1) = pos(1)-0.02;
pos(2) = pos(2)+0.145;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.001;
for i = 2:length(H)
    pos(2) = pos(2)-0.183;
    set(H(i),'pos',pos);
end