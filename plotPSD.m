function plotPSD(nSignals,Fs,winL,nOverlap,nfft,cmap,linestyle,lw)
figure; hold on;
% f_vec = logspace(1,3,1000); % Simulated Data
f_vec = logspace(1,2.7,1000); % IN VIVO Data
for i = 1:length(nSignals)
    [pxx,f] = pwelch(nSignals{i},winL,nOverlap,f_vec,Fs);
    plot(f,10*log10(pxx),linestyle{i},'color',cmap{i},...
        'linewidth',lw{i});
end
hold off;
xlabel('Frequency Hz','fontsize',14);
ylabel('Power, dB','fontsize',14);
end