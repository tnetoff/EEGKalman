function rmse = RMSE(obs,est)
N = length(obs);
rmse = 0;
for i = 1:N
    rmse = rmse + (est(i)-obs(i))^2;
end
rmse = sqrt(rmse/N);
end