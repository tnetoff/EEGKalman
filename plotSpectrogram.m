function plotSpectrogram(signals,window,noverlap,F,fs)
N = length(signals);
H =[];
figure;
for i = 1:N
    h(i) = subplot(N,1,i);
    [s,f,t,p] = spectrogram(signals{i},window,noverlap,F,fs);
    imagesc(t,f,10*log10(p),[-100 20]);
    cHand = colorbar;
    cHand.Label.String = 'dB';
    xlabel('Time'); ylabel('Frequency');
    set(gca,'Ydir','norm','ylim',[0 500]);
end
linkaxes(h,'xy');
end