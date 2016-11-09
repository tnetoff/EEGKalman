function plotPSD(nSignals,Fs,winL,nOverlap,nfft)
figure; hold on;
if length(nSignals) == 3
    cmap = {'k','b','r'};
    linestyle = {'-','-','-',':'};
    for i = 1:length(nSignals)
        [pxx,f] = pwelch(nSignals{i},winL,nOverlap,nfft,Fs);
        plot(f,10*log10(pxx),'color',cmap{i},'linestyle',linestyle{i},...
            'linewidth',1.5);
    end
    hold off;
    xlabel('Frequency Hz','fontsize',14);
    ylabel('Power, dB','fontsize',14);
else
    cmap = {'k','b','b','r','r'};
    linestyle = {'-','-',':','-',':'};
    for i = 1:length(nSignals)
        [pxx,f] = pwelch(nSignals{i},winL,nOverlap,nfft,Fs);
        plot(f,10*log10(pxx),'color',cmap{i},'linestyle',linestyle{i},...
            'linewidth',1.5);
    end
    hold off;
    xlabel('Frequency Hz','fontsize',14);
    ylabel('Power, dB','fontsize',14);
end

end