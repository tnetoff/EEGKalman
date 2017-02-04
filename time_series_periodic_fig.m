figure; % All filtered signals

%% Periodic
xmin = 35.728;
xmax = xmin+0.024;

H(2) = subplot(5,2,1);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); hold off;
pos = get(gca,'pos');
pos(1) = pos(1)-0.07;
pos(2) = pos(2);
pos(3) = pos(3)+0.1;
pos(4) = pos(4)+0.05;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[xmin xmax],'ylim',[-80 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(3) = subplot(5,2,3);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_template{3},'-g'); hold off;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[xmin xmax],'ylim',[-80 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(4) = subplot(5,2,5);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_IIR{3},'-c'); hold off;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[xmin xmax],'ylim',[-80 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(5) = subplot(5,2,7);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-m'); hold off
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[xmin xmax],'ylim',[-80 110],...
    'xtick',[],'ytick',[],'pos',pos);

H(6) = subplot(5,2,9);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_Kalman{3},'-k'); hold off;
% set(gca,'xlim',[16.205 16.2350],'ylim',[-120 110],...
%     'xtick',[],'ytick',[],'pos',pos);
set(gca,'xlim',[xmin xmax],'ylim',[-80 110],...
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

%% Poisson