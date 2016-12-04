% PSD parameters
Fs = (1/dt)*1000;
winL = 512;
noverlap = 256;
nfft = [];
cmap = {[255,215,0]./256,'r','b','g','c','m','k'};
linestyle = {'-','-','-','-','-','-','-'};
linewidth = {3.5,1.5,1.5,1.5,1.5,1.5,1.5};

% Periodic
nSignals_period = {nSignals{4},nSignals{2},nSignals_comb{3},...
    nSignals_template{3},nSignals_IIR{3},nSignals_FIR{3},...
    nSignals_Kalman{3}};
plotPSD(nSignals_period,Fs,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('Clean','Unfiltered','Comb','Template','IIR','FIR',...
    'Kalman');
set(leg_hand,'box','off','fontsize',8);

% Poisson
nSignals_period = {nSignals{4},nSignals{3},nSignals_comb{5},...
    nSignals_template{5},nSignals_IIR{5},nSignals_FIR{5},...
    nSignals_Kalman{5}};
plotPSD(nSignals_period,Fs,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('Clean','Unfiltered','Comb','Template','IIR',...
    'FIR','Kalman');
set(leg_hand,'box','off','fontsize',8);