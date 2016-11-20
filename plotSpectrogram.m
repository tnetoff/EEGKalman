function plotSpectrogram(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure;
h(1) = subplot(N,1,1);
[s,f,t,p_clean] = spectrogram(signals{1},window,noverlap,F,fs);
imagesc(t,f,10*log10(p_clean),[-50 50]);
cHand = colorbar;
cHand.Label.String = 'dB';
   set(gca,'Ydir','norm','ylim',[0 500]);
for i = 2:N
    h(i) = subplot(N,1,i);
    [s,f,t,p] = spectrogram(signals{i},window,noverlap,F,fs);
    imagesc(t,f,10*log10(p)-10*log10(p_clean),[-50 50]);
    cHand = colorbar;
    cHand.Label.String = 'dB';
    if i == N
        xlabel('Time, s','fontsize',14);
    end
    set(gca,'Ydir','norm','ylim',[0 500]);
end
linkaxes(h,'xy');
end