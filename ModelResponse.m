function KH_Models = ModelResponse(SR,fs,data,mu_s,mu_u,AvgResp,MdlOrders)
figure(2);clf;
for order = MdlOrders(1):MdlOrders(end)
    rt_hat = sqrt(data.S);
    Obs_hat = data.U * rt_hat(:,1:order);
    Contr_hat = rt_hat(1:order,:) * data.V';
    
    % Calculate State-space matrices
    sss.C = Obs_hat(1,:);
    sss.B = Contr_hat(:,1);
    sss.A = pinv(Obs_hat) * data.Hs * pinv(Contr_hat);
    sss.D = AvgResp(1);
    
    % Compensate for removing mean during SID
    sss.r = mu_s - (sss.D + sss.C * inv(eye(order)-sss.A) * sss.B) * mu_u;
    
    % Noise estimation for model and data
    fprintf('Eigenvalues of A, Order# %i', order);
    abs(eig(sss.A))'
    sys = ss(sss.A,sss.B,sss.C,sss.D,1);
    impulseResp = impulse(sys);
    plotIR = impulseResp(1:SR/2 - 1);
    figure(2); hold all;
    plot((0:length(plotIR)-1)./fs,plotIR,'--','LineWidth',2);
    hold off;
    KH_Models{order} = sss;
end
figure(2); hold all;
plot((0:length(plotIR)-1)./fs,AvgResp(1:SR/2 - 1),'LineWidth',3);
hold off;
end