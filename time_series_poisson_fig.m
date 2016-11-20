figure;
subplot(3,3,[1,2,4,5]); % All filtered signals
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_comb{5},'-b');
plot(time,nSignals_template{5},'-g');
plot(time,nSignals_IIR{5},'-c');
plot(time,nSignals_FIR{5},'-m');
plot(time,nSignals_Kalman{5},'-k'); hold off;
ylabel('Output, A.U.','fontsize',14);
xlabel('Time, s','fontsize',14);
leg_hand = legend('Raw Signal','Comb','Template',...
    'IIR','FIR','Kalman');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xlim',[15 16],'ylim',[-110 140]);

subplot(3,3,3);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_comb{5},'-b'); hold off;
set(gca,'xlim',[15.145 15.215],'xtick',[15.15 15.18 15.21],...
    'xticklabel',{'15.15','15.18','15.21'});

subplot(3,3,6);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_template{5},'-g'); hold off;
set(gca,'xlim',[15.145 15.215],'xtick',[15.15 15.18 15.21],...
    'xticklabel',{'15.15','15.18','15.21'});

subplot(3,3,7);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_IIR{5},'-c'); hold off;
set(gca,'xlim',[15.145 15.215],'xtick',[15.15 15.18 15.21],...
    'xticklabel',{'15.15','15.18','15.21'});

subplot(3,3,8);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_FIR{5},'-m'); hold off
set(gca,'xlim',[15.145 15.215],'xtick',[15.15 15.18 15.21],...
    'xticklabel',{'15.15','15.18','15.21'});

subplot(3,3,9);
plot(time,nSignals{3},'-r'); hold on;
plot(time,nSignals_Kalman{5},'-k'); hold off;
set(gca,'xlim',[15.145 15.215],'xtick',[15.15 15.18 15.21],...
    'xticklabel',{'15.15','15.18','15.21'});