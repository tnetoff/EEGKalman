function plotPSD(nSignals,Fs,winL,nOverlap,nfft,cmap,linestyle,lw)
figure; hold on;
for i = 1:length(nSignals)
    [pxx,f] = pwelch(nSignals{i},winL,nOverlap,nfft,Fs);
    plot(f,10*log10(pxx),'color',cmap{i},'linestyle',linestyle{i},...
        'linewidth',lw{i});
end
hold off;
xlabel('Frequency Hz','fontsize',14);
ylabel('Power, dB','fontsize',14);
end