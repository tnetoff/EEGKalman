function plotSpectrogram(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure;

% Plot stem plot of stimulus on times
H(1) = subplot(N-1,1,1);
plot(signals{1},signals{2},'-k');
set(gca,'xtick',[],'ytick',[],'xlim',[0 10]);

% Format the position of the axes so that it fills up the entire figure
pos = get(gca,'Pos');
pos(1) = pos(1)+0.005;
pos(3) = pos(3)+0.05;
pos(4) = pos(4)+0.035;
set(gca,'pos',pos);

% colormap gray;

% Plot clean signal
H(2) = subplot(N-1,1,2);
[s,f,t,p_clean] = spectrogram(signals{3},window,noverlap,F,fs);
imagesc(t,f,10*log10(p_clean),[-10 25]);
% pos(2) = pos(2)-0.15;
set(gca,'Ydir','norm','ylim',[0 500],'xlim',[0 10],...
        'xtick',[],'ytick',[]);

% Loop through all filters
for i = 3:N-1
    H(end+1) = subplot(N-1,1,i);
    [s,f,t,p] = spectrogram(signals{i+1},window,noverlap,F,fs);
    imagesc(t,f,10*log10(p)-10*log10(p_clean),[-10 25]);
%     pos(2) = pos(2)-0.15;
    set(gca,'Ydir','norm','ylim',[0 500],'xlim',[0 10],...
        'xtick',[],'ytick',[]);
end

% Move subplots to reduce white space
for i = 2:length(H)
    pos(2) = pos(2)-0.13;
    set(H(i),'pos',pos);
end
% Create colorbar
axes('Position', [0.39 0.055 0.60 0.772],'Visible','off','clim',[-10,25]);
c_hand = colorbar('Fontsize',14,'limits',[-10 25],'ytick',[-10 25],...
    'yticklabel',{'-10','25'},'Box','off');
c_hand.Label.String = 'dB';
c_hand.Label.Rotation = 270;
cpos = c_hand.Label.Position;
cpos(1) = cpos(1)+2;
cpos(2) = cpos(2)+7.5;
c_hand.Label.Position = cpos;
end