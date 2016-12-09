figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
H(1) = subplot(5,2,1:2:9); hold on;
plot(time,nSignals{2}+800,'-r');            % Raw
plot(time,nSignals_comb{3}+800,'-b');       % Comb
plot(time,nSignals_template{3}+600,'-g');   % Template
plot(time,nSignals_IIR{3}+400,'-c');        % IIR
plot(time,nSignals_FIR{3}+200,'-m');        % FIR
plot(time,nSignals_Kalman{3},'-k');         % Kalman
% Place legend
leg_hand = legend(H(1),'Raw','Comb','Template','IIR','FIR','Kalman',...
    'orientation','horizontal');
set(leg_hand,'box','off','position',[0 0.95 0.9 0.041]);

plot(time,nSignals{2}+800,'-r'); plot(time,nSignals_comb{3}+800,'-b');
plot(time,nSignals{2}+600,'-r'); plot(time,nSignals_template{3}+600,'-g');
plot(time,nSignals{2}+400,'-r'); plot(time,nSignals_IIR{3}+400,'-c');
plot(time,nSignals{2}+200,'-r'); plot(time,nSignals_FIR{3}+200,'-m');
plot(time,nSignals{2},'-r'); plot(time,nSignals_Kalman{3},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
set(gca,'xlim',[16.10 16.27],'ylim',[-120 900],'xtick',[],'ytick',[],'pos',pos);
r = rectangle('Position',[16.21 -120 16.25-16.21 1020],'linewidth',2);

H(2) = subplot(5,2,2);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
set(gca,'xlim',[16.21 16.25],'ylim',[-120 90],...
    'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,4);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_template{3},'-g'); hold off;
set(gca,'xlim',[16.21 16.25],'ylim',[-120 90],...
    'xtick',[],'ytick',[]);

H(4) = subplot(5,2,6);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_IIR{3},'-c'); hold off;
set(gca,'xlim',[16.21 16.25],'ylim',[-120 90],...
    'xtick',[],'ytick',[]);

H(5) = subplot(5,2,8);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-m'); hold off
set(gca,'xlim',[16.21 16.25],'ylim',[-120 90],...
    'xtick',[],'ytick',[]);

H(6) = subplot(5,2,10);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_Kalman{3},'-k'); hold off;
set(gca,'xlim',[16.21 16.25],'ylim',[-120 90],...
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