function plotSpectrogram_invivo(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure;

% Plot stem plot of stimulus on times
H(1) = subplot(N-1,1,1);
plot(signals{1},signals{2},'-k');
% set(gca,'xtick',[],'ytick',[],'xlim',[35 45]);
set(gca,'xtick',[],'ytick',[]);

% Format the position of the axes so that it fills up the entire figure
pos = get(gca,'Pos');
pos(1) = pos(1)-0.1;
pos(2) = pos(2)-0.05;
pos(3) = pos(3)+0.10;
pos(4) = pos(4)+0.07;
set(gca,'pos',pos);

% Loop through all filters
for i = 3:N-1
    H(end+1) = subplot(N-1,1,i);
    [s,f,t,p] = spectrogram(signals{i+1},window,noverlap,F,fs);
    imagesc(t,f,10*log10(p),[-200,-100]);
%     pos(2) = pos(2)-0.15;
%     set(gca,'Ydir','norm','ylim',[0 500],'xlim',[35 45],...
%         'xtick',[],'ytick',[]);
    set(gca,'Ydir','norm','ylim',[0 500],'xtick',[],'ytick',[]);

end

% Move subplots to reduce white space
for i = 2:length(H)
    pos(2) = pos(2)-0.18;
    set(H(i),'pos',pos);
end
% Create colorbar
axes('Position', [0.39 0.055 0.60 0.772],'Visible','off','clim',[-200,-100]);
c_hand = colorbar('Fontsize',14,'limits',[-200 -100],'ytick',[-200 -100],...
    'yticklabel',{'0','10'},'Box','off');

c_hand.Label.String = 'dB';
c_hand.Label.Rotation = 270;
% cpos = c_hand.Label.Position;
% cpos(1) = cpos(1);
% cpos(2) = cpos(2);
% c_hand.Label.Position = cpos;
end