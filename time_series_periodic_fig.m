figure;
subplot(3,3,[1,2,4,5]); % All filtered signals
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b');
plot(time,nSignals_template{3},'-g');
plot(time,nSignals_IIR{3},'-c');
plot(time,nSignals_FIR{3},'-m');
plot(time,nSignals_Kalman{3},'-k'); hold off;
% title({'Time Series - Comb Filter';'Periodic Input'});
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
leg_hand = legend('Raw Signal','Comb','Template',...
    'IIR','FIR','Kalman');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[16 16.5],'ylim',[-110 140]);

subplot(3,3,3);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_comb{3},'-b'); hold off;
set(gca,'xlim',[16.215 16.285],'xtick',[16.22 16.25 16.28],...
    'xticklabel',{'16.22','16.25','16.28'},'ylim',[-110 110]);

subplot(3,3,6);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_template{3},'-g'); hold off;
set(gca,'xlim',[16.215 16.285],'xtick',[16.22 16.25 16.28],...
    'xticklabel',{'16.22','16.25','16.28'},'ylim',[-110 110]);

subplot(3,3,7);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_IIR{3},'-c'); hold off;
set(gca,'xlim',[16.215 16.285],'xtick',[16.22 16.25 16.28],...
    'xticklabel',{'16.22','16.25','16.28'},'ylim',[-110 110]);

subplot(3,3,8);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_FIR{3},'-m'); hold off
set(gca,'xlim',[16.215 16.285],'xtick',[16.22 16.25 16.28],...
    'xticklabel',{'16.22','16.25','16.28'},'ylim',[-110 110]);

subplot(3,3,9);
plot(time,nSignals{2},'-r'); hold on;
plot(time,nSignals_Kalman{3},'-k'); hold off;
set(gca,'xlim',[16.215 16.285],'xtick',[16.22 16.25 16.28],...
    'xticklabel',{'16.22','16.25','16.28'},'ylim',[-110 110]);