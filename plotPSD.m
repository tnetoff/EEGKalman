function plotPSD(nSignals,Fs,winL,nOverlap,nfft)
figure; hold on;
cmap = {'k','b','r','g','m','c','y'};
for i = 1:length(nSignals)
    [pxx,f] = pwelch(nSignals{i},winL,nOverlap,nfft,Fs);
    plot(f,10*log10(pxx),'color',cmap{i});
end
hold off;
xlabel('Frequency Hz','fontsize',14);
ylabel('Power, dB','fontsize',14);
end