function plotSpectrogram_invivo(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure;

% Plot stem plot of stimulus on times
H(1) = subplot(N-1,1,1);
plot(signals{1},signals{2},'-k');
set(gca,'xtick',[],'ytick',[],'xlim',[301 302]);
% set(gca,'xtick',[],'ytick',[],'xlim',[300 350]);

% Format the position of the axes so that it fills up the entire figure
pos = get(gca,'Pos');
pos(1) = 0.05;
pos(2) = pos(2)+0.05;
pos(3) = 0.825;
% pos(4) = 0.1478;
% pos(4) = 0.16;
pos(4) = 0.135;
pos2 = [0.05 0.8876 0.825 0.0773];
set(gca,'pos',pos2);

% Loop through all filters
for i = 3:N
    H(end+1) = subplot(N-1,1,i-1);
    [s,f,t,p] = spectrogram(signals{i},window,noverlap,F,fs);
    imagesc(t,f,10*log10(p),[-150 -90]);
%     imagesc(t,f,10*log10(p),[-150 -100]);
%     pos(2) = pos(2)-0.15;
%     set(gca,'Ydir','norm','ylim',[0 500],'xlim',[35 45],...
%         'xtick',[],'ytick',[]);
    set(gca,'Ydir','norm','ylim',[0 500],'xlim',[301,302],'xtick',[],'ytick',[]);
% set(gca,'Ydir','norm','ylim',[0 500],'xlim',[300,350],'xtick',[],'ytick',[]);

end

% Move subplots to reduce white space
for i = 2:length(H)
%     pos(2) = pos(2)-0.156;
pos(2) = pos(2)-0.14;
    set(H(i),'pos',pos);
end

% Create colorbar
% axes('Position', [0.38 0.1074 0.60 0.772],'Visible','off','clim',[-10,25]);
% c_hand = colorbar('Fontsize',14,'limits',[-10 25],'ytick',[-10 25],...
%     'yticklabel',{'-10','25'},'Box','off');
% c_hand.Label.String = 'dB';
% c_hand.Label.FontSize = 14;
% c_hand.Label.Rotation = 270;

% Add filter title to y-axis
y_labels = {'Unfiltered','Blanking','Comb','Template','FIR','Kalman'};
for i = 2:N-1
    set(get(H(i),'YLabel'),'String',y_labels{i-1},'fontsize',14);
end

% Add x label to last subplot
set(get(H(end),'XLabel'),'String','Time, s','fontsize',14);
end