close all; clc;
 
% Load simulated poisson and periodic stim
load('Simulation_Data/Data.mat');

% Generate simulated neural signal without any stimulation
rng('default'); % Seed rng
stimArt_none = zeros(N,1);
responseInput_none = zeros(N,1);
[nSignal,sysInput] = WobbleOscillator(N,T,dt,stimArt_none,...
    responseInput_none,sysAmp);

% Generate simulated neural signal using periodic stimulation
rng('default'); % Seed rng
[nSignal_period,sysInput_period] = WobbleOscillator(N,T,dt,stimArt,...
    responseInput,sysAmp);
    
% Generate simulated neural signal using Poisson stimulation
rng('default'); % Seed rng
[nSignal_poisson,sysInput_poisson] = WobbleOscillator(N,T,dt,pStimArt,...
    pResponseInput,sysAmp);

%% Comb filter
% comb_filt_sig = comb_filt(nSignal1,IPI);
% figure(1);
% plot(nSignal1,'-r'); hold on;
% plot(comb_filt_sig,'-b'); hold off;
% leg_hand = legend('Raw Signal','Filtered Signal');
% title('Comb Filter');
% 
% %% Template filter
% StimResp = zeros(length(stimTime),respDelay);
% for i=1:length(stimTime)
%     StimResp(i,:)=nSignal1(stimTime(i):stimTime(i)+respDelay-1);
% end
% template = mean(StimResp,1);
% 
% % Plot template
% figure(2); plot(StimResp'); hold on; 
% plot(template,'linewidth',5); hold off;
% title('Stim Response');
% 
% % Apply template filter
% template_filt_data = template_filt(nSignal1,stimTime,...
%     respDelay,template);
% figure(3);
% H(1) = subplot(2,1,1);
% plot(nSignal1,'-b'); hold on;
% plot(template_filt_data,'-r'); hold off;
% title('Template Filter');
% set(gca,'box','off','tickdir','out');
% 
% H(2)= subplot(2,1,2); 
% plot(stim,'-b'); hold on;
% plot(stimVec,'--r'); hold off;
% title('Stim Input');
% set(gca,'box','off','tickdir','out');
% linkaxes(H,'x');
% 
% StimResp = zeros(length(pStimTime),respDelay);
% for i=1:length(pStimTime)
%     StimResp(i,:)=nSignal2(pStimTime(i):pStimTime(i)+respDelay-1);
% end
% template = mean(StimResp,1);
% 
% % Plot template
% figure(4); plot(StimResp'); hold on; 
% plot(template,'linewidth',5); hold off;
% title('Stim Response');
% 
% % Apply template filter
% template_filt_data = template_filt(nSignal2,pStimTime,...
%     respDelay,template);
% figure(5);
% H(1) = subplot(2,1,1);
% plot(nSignal2,'-b'); hold on;
% plot(template_filt_data,'-r'); hold off;
% title('Template Filter');
% set(gca,'box','off','tickdir','out');
% 
% H(2)= subplot(2,1,2); 
% plot(stim,'-b'); hold on;
% plot(stimVec,'--r'); hold off;
% title('Stim Input');
% set(gca,'box','off','tickdir','out');
% linkaxes(H,'x');
% 
% %% IIR filter
% order_IIR = 20; LR_IIR = 0.0035;
% [stim_est,IIR_filt_sig] = aIIR_filt(nSignal1,stimVec,order_IIR,LR_IIR);
% 
% % Plot periodic results
% figure(6); 
% H(1) = subplot(2,1,1);
% plot(nSignal1,'-b'); hold on;
% plot(IIR_filt_sig,'-r'); hold off; 
% % plot(stim_est,'g'); hold off;
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off');
% title('Adaptive IIR filter');
% set(gca,'box','off','tickdir','out');
% 
% H(2) = subplot(2,1,2); 
% plot(stim,'-b'); hold on; 
% plot(stimVec,'--r'); hold off;
% title('Stim Input');
% set(gca,'box','off','tickdir','out');
% linkaxes(H,'x');
% 
% % Plot poisson results
% [stim_est,IIR_filt_sig] = aIIR_filt(nSignal2,pStimVec,order_IIR,LR_IIR);
% 
% figure(7); 
% H(1) = subplot(2,1,1);
% plot(nSignal2,'-b'); hold on;
% plot(IIR_filt_sig,'-r'); hold off; 
% % plot(stim_est,'g'); hold off;
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off');
% title('Adaptive IIR filter');
% set(gca,'box','off','tickdir','out');
% 
% H(2) = subplot(2,1,2); 
% plot(pStim,'-b'); hold on; 
% plot(pStimVec,'--r'); hold off;
% title('Stim Input');
% set(gca,'box','off','tickdir','out');
% linkaxes(H,'x');
% 
% %% FIR filter
% order_FIR = 30; LR_FIR = 0.09;
% 
% [stim_est,FIR_filt_sig] = aFIR_filt(nSignal1,stimVec,order_FIR,LR_FIR);
% figure(8);
% H(1) = subplot(2,1,1); hold on;
% plot(nSignal1,'-b'); 
% plot(FIR_filt_sig,'r'); hold off;
% % plot(stim_est,'g'); hold off;
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off');
% title('Adaptive FIR filter');
% set(gca,'box','off','tickdir','out');
% 
% H(2) = subplot(2,1,2); 
% plot(stim,'-b'); hold on; 
% plot(stimVec,'--r'); hold off;
% title('Stim Input');
% set(gca,'box','off','tickdir','out');
% linkaxes(H,'x');
% 
% [stim_est,FIR_filt_sig] = aFIR_filt(nSignal2,pStimVec,order_FIR,LR_FIR);
% figure(9);
% H(1) = subplot(2,1,1); hold on;
% plot(nSignal2,'-b'); 
% plot(FIR_filt_sig,'r'); hold off;
% % plot(stim_est,'g'); hold off;
% leg_hand = legend('Raw Signal','Filtered Signal');
% set(leg_hand,'box','off');
% set(gca,'box','off','tickdir','out');
% title('Adaptive FIR filter');
% 
% H(2) = subplot(2,1,2); 
% plot(pStim,'-b'); hold on; 
% plot(pStimVec,'--r'); hold off;
% title('Stim Input');
% set(gca,'box','off','tickdir','out');
% linkaxes(H,'x');
% 
% figure_format;
% figure(1); print -dtiff comb_filt.tiff -r300;
% figure(2); print -dtiff template_periodic_waveform.tiff -r300;
% figure(3); print -dtiff template_periodic_filt.tiff -r300;
% figure(4); print -dtiff template_poisson_waveform.tiff -r300;
% figure(5); print -dtiff template_poisson_filt.tiff -r300;
% figure(6); print -dtiff aIIR_periodic_filt.tiff -r300;
% figure(7); print -dtiff aIIR_poisson_filt.tiff -r300;
% figure(8); print -dtiff aFIR_periodic_filt.tiff -r300;
% figure(9); print -dtiff aFIR_poisson_filt.tiff -r300;