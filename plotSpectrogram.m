function plotSpectrogram(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure; hold on;

% Plot of stimulus on times
H(1) = subplot(N-1,1,1);
plot(signals{1},signals{2},'-k');
% set(gca,'xtick',[],'ytick',[],'ylim',[0 1.2],'xlim',[0,20]);
set(gca','xtick',[],'ytick',[],'ylim',[0 1.2],'Box','off');

% Format the position of the axes so that it fills up the entire figure
pos = get(gca,'Pos');
pos(1) = pos(1)-0.08;
% pos(1) = pos(1);
pos(2) = pos(2)+0.02;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.035;

% Plot clean signal
H(1) = subplot(N-1,1,1); hold on;
[s,f,t,p_clean] = spectrogram(signals{3},window,noverlap,F,fs);
imagesc(t,f,10*log10(p_clean),[-60 -10]);
% rectangle('Position',[3,350,0.1,500],'linewidth',1.5);
% text(1.5,400,'500 Hz','fontsize',8,'Rotation',90);
plot([40 40],[0 1000],'--r','linewidth',2);
plot([60 60],[0 1000],'--k','linewidth',2); hold off;
% set(gca,'Ydir','norm','ylim',[0 1000],'xlim',[0,80],'xtick',[],'ytick',[],'fontsize',14,'Position',pos);
set(gca,'Ydir','norm','ylim',[0 1000],'xlim',[0,80],'xtick',[],'ytick',[0 1000],'yticklabelrotation',90,'fontsize',8,'Position',pos);
yHand = ylabel('True');
A = yHand.Position;
A(1) = A(1)+abs(A(1));
yHand.Position = A;

% Plot Unfiltered signal
H(2) = subplot(N-1,1,2); hold on;
[s,f,t,p_raw] = spectrogram(signals{2},window,noverlap,F,fs);
imagesc(t,f,10*log10(p_raw),[-60 -10]);
% rectangle('Position',[3,350,0.1,500],'linewidth',1.5);
% text(1.5,400,'500 Hz','fontsize',8,'Rotation',90);
plot([40 40],[0 1000],'--r','linewidth',2);
plot([60 60],[0 1000],'--k','linewidth',2); hold off;
set(gca,'Ydir','norm','ylim',[0 1000],'xlim',[0,80],'xtick',[],'ytick',[],'fontsize',14);

% Loop through all filters
for i = 3:N-1
    H(end+1) = subplot(N-1,1,i); hold on;
    [s,f,t,p] = spectrogram(signals{i+1},window,noverlap,F,fs);
    imagesc(t,f,10*log10(p),[-60 -10]);
%     rectangle('Position',[3,350,0.1,500],'linewidth',1.5);
%     text(1.5,400,'500 Hz','fontsize',8,'Rotation',90);
    plot([40 40],[0 1000],'--r','linewidth',2);
    plot([60 60],[0 1000],'--k','linewidth',2); hold off;
    set(gca,'Ydir','norm','ylim',[0 1000],'xlim',[0 80],...
        'xtick',[],'ytick',[],'fontsize',14);
end

% Move subplots to reduce white space
for i = 2:length(H)
    pos(2) = pos(2)-0.125;
    set(H(i),'pos',pos);
end

% Create colorbar
axes('Position', [0.375 0.108 0.60 0.8720],'Visible','off','clim',[-60 -10]);
c_hand = colorbar('Fontsize',14,'limits',[-60 -10],'ytick',[-60 -10],...
    'yticklabel',{'-60','-10'},'Box','off');
c_hand.Label.String = 'dB';
c_hand.Label.FontSize = 14;
c_hand.Label.Rotation = 270;
c_hand.Box = 'off';

% Add x label to last subplot
set(get(H(end),'XLabel'),'String','Time, s','fontsize',14);
set(H(end),'xlim',[0 80],'xtick',0:10:80,'XTickLabel',{'0','10','20','30',...
    '40','50','60','70','80'},'ytick',[],'fontsize',14);

% Add filter title to y-axis
y_labels = {'True','Unfiltered','Blanking','Comb','Template','FIR','Kalman'};
for i = 2:N-1
    set(get(H(i),'YLabel'),'String',y_labels{i},'fontsize',10);
end
end