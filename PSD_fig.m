% PSD parameters
Fs = (1/dt)*1000;
winL = 512;
noverlap = 256;
nfft = [];
cmap = {[255,215,0]./256,'r',[160,32,240]./255,'b','g','c','k'};
linestyle = {'-','-','-','-','-','-','-','-'};
linewidth = {3.5,1.5,1.5,1.5,1.5,1.5,1.5,1,5};

% % Periodic
% nSignals_period = {nSignals{4},nSignals{2},nSignals_blank{3},...
%     nSignals_comb{3},nSignals_template{3},nSignals_FIR{3},...
%     nSignals_IIR{3},nSignals_Kalman{3}};
% plotPSD(nSignals_period,Fs,winL,noverlap,nfft,cmap,linestyle,linewidth);
% leg_hand = legend('Clean','Unfiltered','Blanking','Comb','Template',...
%     'FIR','IIR','Kalman');
% set(leg_hand,'box','off','fontsize',8);
% set(gca,'ylim',[-40 -8]);
% % set(gca,'xscale','log','yscale','log','xlim',[8,1000],'ylim',[-40,-2],...
% %     'ytick',[-35,-30,-25,-20,-15,-10,-5,-2],'yticklabel',...
% %     {'-35','-30','-25','-20','-15','-10','-5','-2'},...
% %     'xtick',[10,20,50,100,200,500,1000],'xticklabel',...
% %     {'10','20','50','100','200','500','1000'});

% Poisson
nSignals_poisson = {nSignals{7},nSignals{3},nSignals_blank{6},...
    nSignals_comb{6},nSignals_template{6},nSignals_FIR{6},nSignals_Kalman{6}};
plotPSD(nSignals_poisson,Fs,winL,noverlap,nfft,cmap,linestyle,linewidth);
leg_hand = legend('True','Unfiltered','Blanking','Comb','Template',...
    'FIR','Kalman');
set(leg_hand,'box','off','fontsize',12,'location','southwest');
set(gca,'xscale','log','xlim',[8 1000],'xtick',[9,10:10:90,100:100:1000],...
    'xticklabel',{'','10','','','','','','','','','100','','','','','','','','','1000'},...
    'fontsize',14);

% Format figure
figure_format;