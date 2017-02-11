function plotSpectrogram(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure; hold on;

% Plot of stimulus on times
H(1) = subplot(N-1,1,1);
plot(signals{1},signals{2},'-k');
% set(gca,'xtick',[],'ytick',[],'ylim',[0 1.2],'xlim',[0,20]);
set(gca','xtick',[],'ytick',[],'ylim',[0 1.2],'Box','off');


% Add Color bars indicating stim amplitude
rectangle('Position',[0 1.1 signals{1}(400000) 0.1],...
    'FaceColor',[50 50 50]./255,'EdgeColor',[50 50 50]./255);
rectangle('Position',...
    [signals{1}(400001) 1.1 signals{1}(600000)-signals{1}(400001) 0.1],...
    'FaceColor',[125 125 125]./255,'EdgeColor',[125 125 125]./255);
rectangle('Position',...
    [signals{1}(600001) 1.1 signals{1}(end)-signals{1}(600001) 0.1],...
    'FaceColor',[200 200 200]./255,'EdgeColor',[200 200 200]./255);

% Format the position of the axes so that it fills up the entire figure
pos = get(gca,'Pos'); pos2 = pos;
pos(1) = pos(1)-0.05; pos2(1) = pos2(1)-0.05;
pos(2) = pos(2)+0.05; pos2(2) = pos(2);
pos(3) = pos(3)+0.1; pos2(3) = pos2(3)+0.1;
pos(4) = pos(4)+0.035; pos2(4) = pos2(4)-0.01;
set(gca,'pos',pos2);

% colormap gray;

% Plot clean signal
H(2) = subplot(N-1,1,2);
[s,f,t,p_clean] = spectrogram(signals{3},window,noverlap,F,fs);
% imagesc(t,f,10*log10(p_clean),[-30 5]);
imagesc(t,f,10*log10(p_clean),[-60 -20]);
set(gca,'Ydir','norm','ylim',[0 1000],'xlim',[0,80],'xtick',[],'ytick',[],'fontsize',14);

% Loop through all filters
for i = 3:N-1
    H(end+1) = subplot(N-1,1,i);
    [s,f,t,p] = spectrogram(signals{i+1},window,noverlap,F,fs);
%     imagesc(t,f,10*log10(p)-10*log10(p_clean),[0 20]);
% imagesc(t,f,10*log10(p),[-20 -10]);
imagesc(t,f,10*log10(p),[-45 -15]);
    set(gca,'Ydir','norm','ylim',[0 1000],'xlim',[0 80],...
        'xtick',[],'ytick',[],'fontsize',14);
end

% Move subplots to reduce white space
for i = 2:length(H)
    pos(2) = pos(2)-0.13;
    set(H(i),'pos',pos);
end
% 
% % Create colorbar
% axes('Position', [0.38 0.1074 0.60 0.772],'Visible','off','clim',[-10,25]);
% c_hand = colorbar('Fontsize',14,'limits',[-10 25],'ytick',[-10 25],...
%     'yticklabel',{'-10','25'},'Box','off');
% c_hand.Label.String = 'dB';
% c_hand.Label.FontSize = 14;
% c_hand.Label.Rotation = 270;
% 
% Add filter title to y-axis
y_labels = {'Clean','Blanking','Comb','Template','FIR','Kalman'};
for i = 2:N-1
    set(get(H(i),'YLabel'),'String',y_labels{i-1},'fontsize',14);
end

% Add x label to last subplot
set(get(H(end),'XLabel'),'String','Time, s','fontsize',14);
set(H(end),'xlim',[0 80],'xtick',0:10:80,'XTickLabel',{'0','10','20','30',...
    '40','50','60','70','80'},'fontsize',14);
end