% PSD parameters
winL = 1024;
noverlap = 512;
nfft = [];
cmap = {'r','b','g','c','m','k'};
linestyle = {'-','-','-','-','-','-'};
linewidth = {1.5,1.5,1.5,1.5,1.5,1.5};

% Periodic
nSignals_period = {PeriodicStimData(:,2),nSignals_comb{2},...
    nSignals_template{2},nSignals_IIR{2},nSignals_FIR{2},...
    nSignals_Kalman{2}};
plotPSD(nSignals_period,fs1,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('Unfiltered','Comb','Template','IIR','FIR',...
    'Kalman');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xscale','log','yscale','log');
title('Periodic');

% Poisson
nSignals_period = {RandomStimData(:,2),nSignals_comb{4},...
    nSignals_template{4},nSignals_IIR{4},nSignals_FIR{4},...
    nSignals_Kalman{4}};
plotPSD(nSignals_period,fs1,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('Clean','Unfiltered','Comb','Template','IIR',...
    'FIR','Kalman');
set(leg_hand,'box','off','fontsize',8);
set(gca,'xscale','log','yscale','log');
title('Poisson');