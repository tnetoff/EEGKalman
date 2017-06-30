load('error_data_complete2');
RMSE_period_const(:,5) = [];
RMSE_period_drift(:,5) = [];
RMSE_poisson_const(:,5) = [];
RMSE_poisson_drift(:,5) = [];
% cmap = {'b','c','r','m'};
cmap = {'k','k','k','k'};
figure; hold on;

spacingVec(1,:) = linspace(0.5,1.5,4);  % Blanking
spacingVec(2,:) = linspace(2.5,3.5,4);  % Comb
spacingVec(3,:) = linspace(4.5,5.5,4);  % Template
spacingVec(4,:) = linspace(6.5,7.5,4);  % FIR
spacingVec(5,:) = linspace(8.5,9.5,4);  % Kalman

%% Re-order the data to match the paper
temp = RMSE_period_const(:,2);
RMSE_period_const(:,2) = RMSE_period_const(:,3);
RMSE_period_const(:,3) = temp;

temp = RMSE_period_drift(:,2);
RMSE_period_drift(:,2) = RMSE_period_drift(:,3);
RMSE_period_drift(:,3) = temp;

temp = RMSE_poisson_const(:,2);
RMSE_poisson_const(:,2) = RMSE_poisson_const(:,3);
RMSE_poisson_const(:,3) = temp;

temp = RMSE_poisson_drift(:,2);
RMSE_poisson_drift(:,2) = RMSE_poisson_drift(:,3);
RMSE_poisson_drift(:,3) = temp;

%% Period Stationary
for i = 1:size(RMSE_period_const,2)
    SEM = std(RMSE_period_const(:,i))/length(RMSE_period_const(:,i));
    CI = SEM*1.96;
    p(1) = plot(spacingVec(i,1),mean(RMSE_period_const(:,i)),'^','color',cmap{1},'linewidth',1.5,'markersize',8);
    errorbar(spacingVec(i,1),mean(RMSE_period_const(:,i)),CI,'color',cmap{1},'linewidth',1.5);
end

%% Period Non-stationary
for i = 1:size(RMSE_period_drift,2)
    SEM = std(RMSE_period_drift(:,i))/length(RMSE_period_drift(:,i));
    CI = SEM*1.96;
    p(2) = plot(spacingVec(i,2),mean(RMSE_period_drift(:,i)),'o','color',cmap{2},'linewidth',1.5,'markersize',8);
    errorbar(spacingVec(i,2),mean(RMSE_period_drift(:,i)),CI,'color',cmap{2},'linewidth',1.5);
end

%% Poisson Stationary
for i = 1:size(RMSE_poisson_const,2)
    SEM = std(RMSE_poisson_const(:,i))/length(RMSE_poisson_const(:,i));
    CI = SEM*1.96;
    p(3) = plot(spacingVec(i,3),mean(RMSE_poisson_const(:,i)),'s','color',cmap{3},'linewidth',1.5,'markersize',8);
    errorbar(spacingVec(i,3),mean(RMSE_poisson_const(:,i)),CI,'color',cmap{3},'linewidth',1.5);
end

%% Poisson Non-stationary
for i = 1:size(RMSE_poisson_drift,2)
    SEM = std(RMSE_poisson_drift(:,i))/length(RMSE_poisson_drift(:,i));
    CI = SEM*1.96;
    p(4) = plot(spacingVec(i,4),mean(RMSE_poisson_drift(:,i)),'d','color',cmap{4},'linewidth',1.5,'markersize',8);
    errorbar(spacingVec(i,4),mean(RMSE_poisson_drift(:,i)),CI,'color',cmap{4},'linewidth',1.5);
end

hold off;
set(gca,'xtick',[1,3,5,7,9],'xticklabel',{'Blanking','Template','Comb','aFAR','KaRA'},...
    'xlim',[0 10],'fontsize',14);
xlabel('Algorithm','fontsize',18); 
ylabel('Reconstruction Error (RMSE)','fontsize',24); 
% title({'RMSE True Signal',''});

leg_hand = legend(p,'Periodic Stationary','Periodic Non-Stationary',...
    'Poisson Stationary','Poisson Non-Stationary');
set(leg_hand,'box','off','fontsize',10,'location','northeast');

grid on

% %% RMSE with measurement noise
% RMSE_period_const_noise(:,5) = [];
% RMSE_period_drift_noise(:,5) = [];
% RMSE_poisson_const_noise(:,5) = [];
% RMSE_poisson_drift_noise(:,5) = [];
% % cmap = {'b','c','r','m'};
% cmap = {'k','k','k','k'};
% figure; hold on;
% 
% spacingVec(1,:) = linspace(0.5,1.5,4);  % Blanking
% spacingVec(2,:) = linspace(2.5,3.5,4);  % Comb
% spacingVec(3,:) = linspace(4.5,5.5,4);  % Template
% spacingVec(4,:) = linspace(6.5,7.5,4);  % FIR
% spacingVec(5,:) = linspace(8.5,9.5,4);  % Kalman
% 
% %% Period Stationary
% for i = 1:size(RMSE_period_const_noise,2)
%     SEM = std(RMSE_period_const_noise(:,i))/length(RMSE_period_const_noise(:,i));
%     CI = SEM*1.96;
%     p(1) = plot(spacingVec(i,1),mean(RMSE_period_const_noise(:,i)),'^','color',cmap{1},'linewidth',1.5,'markersize',8);
%     errorbar(spacingVec(i,1),mean(RMSE_period_const_noise(:,i)),CI,'color',cmap{1},'linewidth',1.5);
% end
% 
% %% Period Non-stationary
% for i = 1:size(RMSE_period_drift_noise,2)
%     SEM = std(RMSE_period_drift_noise(:,i))/length(RMSE_period_drift_noise(:,i));
%     CI = SEM*1.96;
%     p(2) = plot(spacingVec(i,2),mean(RMSE_period_drift_noise(:,i)),'v','color',cmap{2},'linewidth',1.5,'markersize',8);
%     errorbar(spacingVec(i,2),mean(RMSE_period_drift_noise(:,i)),CI,'color',cmap{2},'linewidth',1.5);
% end
% 
% %% Poisson Stationary
% for i = 1:size(RMSE_poisson_const_noise,2)
%     SEM = std(RMSE_poisson_const_noise(:,i))/length(RMSE_poisson_const_noise(:,i));
%     CI = SEM*1.96;
%     p(3) = plot(spacingVec(i,3),mean(RMSE_poisson_const_noise(:,i)),'^','color',cmap{3},'linewidth',1.5,'markersize',8);
%     errorbar(spacingVec(i,3),mean(RMSE_poisson_const_noise(:,i)),CI,'color',cmap{3},'linewidth',1.5);
% end
% 
% %% Poisson Non-stationary
% for i = 1:size(RMSE_poisson_drift_noise,2)
%     SEM = std(RMSE_poisson_drift_noise(:,i))/length(RMSE_poisson_drift_noise(:,i));
%     CI = SEM*1.96;
%     p(4) = plot(spacingVec(i,4),mean(RMSE_poisson_drift_noise(:,i)),'v','color',cmap{4},'linewidth',1.5,'markersize',8);
%     errorbar(spacingVec(i,4),mean(RMSE_poisson_drift_noise(:,i)),CI,'color',cmap{4},'linewidth',1.5);
% end
% 
% hold off;
% set(gca,'xtick',[1,3,5,7,9],'xticklabel',{'Blanking','Comb','Template','aFAR','KARA'},...
%     'xlim',[0 10],'fontsize',14,'ylim',[0 4.5]);
% xlabel('Algorithm','fontsize',18); 
% ylabel('Reconstruction Error (RMSE)','fontsize',24); 
% title({'RMSE Measurement Noise Signal',''});
% 
% leg_hand = legend(p,'Periodic Stationary','Periodic Non-Stationary',...
%     'Poisson Stationary','Poisson Non-Stationary');
% set(leg_hand,'box','off','fontsize',10,'location','northeast');
% 
% grid on;

figure_format;