% PSD parameters
Fs = (1/dt)*1000;
winL = 512;
noverlap = 256;
nfft = [];
% cmap = {[255,215,0]./256,'r',[160,32,240]./255,'b','g','c','k'};
cmap = {[0,0,0,0.25],[0,0,0],[0,0,0,0.4],[0,0,0,0.5],[0,0,0,0.6],[0,0,0,0.7],[0,0,0,0.8]};
linestyle = {'-','-','--','-.','--','-.','--'};
% linewidth = {3.5,1.5,1.5,1.5,1.5,1.5,1.5,1,5};
linewidth = {2.5,1.5,1.5,1.5,1.5,1.5,1.5};

% Periodic
nSignals_period = {nSignals{6},nSignals{2},nSignals_blank{3},...
    nSignals_comb{3},nSignals_template{3},nSignals_FIR{3},nSignals_Kalman{3}};
plotPSD(nSignals_period,Fs,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('True','Unfiltered','Blanking','Comb','Template',...
    'aFAR','KARA');
set(leg_hand,'box','off','fontsize',12,'location','southwest');
set(gca,'xscale','log','xlim',[8 1000],'xtick',[9,10:10:90,100:100:1000],...
    'xticklabel',{'','10','','','','','','','','','100','','','','','','','','','1000'},...
    'fontsize',14)

% Poisson
nSignals_poisson = {nSignals{7},nSignals{3},nSignals_blank{6},...
    nSignals_comb{6},nSignals_template{6},nSignals_FIR{6},nSignals_Kalman{6}};
plotPSD(nSignals_poisson,Fs,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('True','Unfiltered','Blanking','Comb','Template',...
    'aFAR','KARA');
set(leg_hand,'box','off','fontsize',12,'location','southwest');
set(gca,'xscale','log','xlim',[8 1000],'xtick',[9,10:10:90,100:100:1000],...
    'xticklabel',{'','10','','','','','','','','','100','','','','','','','','','1000'},...
    'fontsize',14);

% Format figure
figure_format;