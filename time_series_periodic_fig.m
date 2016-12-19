figure; % All filtered signals

% Plot traces so I can make a legend. Then rewrite over it
% H(1) = subplot(5,2,1:2:9); hold on;
% plot(time,nSignals{2}+900,'-r');            % Raw
% plot(time,nSignals_comb{3}+900,'-b');       % Comb
% plot(time,nSignals_template{3}+675,'-g');   % Template
% plot(time,nSignals_IIR{3}+450,'-c');        % IIR
% plot(time,nSignals_FIR{3}+225,'-m');        % FIR
% plot(time,nSignals_Kalman{3},'-k');         % Kalman
H(1) = subplot(5,2,1:2:9); hold on;
plot(time,nSignals{2}+920,'-r');            % Raw
plot(time,nSignals_comb{3}+920,'-b');       % Comb
plot(time,nSignals_template{3}+690,'-g');   % Template
plot(time,nSignals_IIR{3}+460,'-c');        % IIR
plot(time,nSignals_FIR{3}+230,'-m');        % FIR
plot(time,nSignals_Kalman{3},'-k');         % Kalman
% Place legend
leg_hand = legend(H(1),'Raw','Comb','Template','IIR','FIR','Kalman',...
    'orientation','horizontal');
set(leg_hand,'box','off','position',[0 0.95 0.9 0.041]);

% plot(time,nSignals{2}+900,'-r'); plot(time,nSignals_comb{3}+900,'-b');
% plot(time,nSignals{2}+675,'-r'); plot(time,nSignals_template{3}+675,'-g');
% plot(time,nSignals{2}+450,'-r'); plot(time,nSignals_IIR{3}+450,'-c');
% plot(time,nSignals{2}+225,'-r'); plot(time,nSignals_FIR{3}+225,'-m');
% plot(time,nSignals{2},'-r'); plot(time,nSignals_Kalman{3},'-k'); hold off;
plot(time,nSignals{2}+920,'-r'); plot(time,nSignals_comb{3}+920,'-b');
plot(time,nSignals{2}+690,'-r'); plot(time,nSignals_template{3}+690,'-g');
plot(time,nSignals{2}+460,'-r'); plot(time,nSignals_IIR{3}+460,'-c');
plot(time,nSignals{2}+230,'-r'); plot(time,nSignals_FIR{3}+230,'-m');
plot(time,nSignals{2},'-r'); plot(time,nSignals_Kalman{3},'-k'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.08;
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.1;
% set(gca,'xlim',[16.10 16.27],'ylim',[-130 1030],'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[15.55 15.75],'ylim',[-130 1030],'xtick',[],'ytick',[],'pos',pos);
% r = rectangle('Position',[16.205 -130 16.235-16.205 1160],'linewidth',2);
r = rectangle('Position',[15.713 -130 15.728-15.713 1160],'linewidth',2);

H(2) = subplot(5,2,2);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[15.713 15.728],'ylim',[-130 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,4);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_template{3},'-g'); hold off;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[15.713 15.728],'ylim',[-130 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(4) = subplot(5,2,6);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_IIR{3},'-c'); hold off;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[15.713 15.728],'ylim',[-130 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(5) = subplot(5,2,8);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-m'); hold off
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[15.713 15.728],'ylim',[-130 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(6) = subplot(5,2,10);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_Kalman{3},'-k'); hold off;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[15.713 15.728],'ylim',[-130 110],...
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