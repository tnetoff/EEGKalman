function [y,err] = aIIR_filt(raw_data,stimTime,order)

N = length(raw_data);
b = zeros(order,1);
a = zeros(order,1);

y = zeros(N,1);
g = zeros(N,1);
err = zeros(N,1);
LearnRate = 0.007;
for i=order+1:N
    for j=1:order;
        g(i) = g(i) + stimTime(i-j+1)*b(j);
    end;
    y(i) = g(i);
    for j=1:order;
        y(i) = y(i) + g(i-j)*a(j);
    end;
    err(i) = -y(i) + raw_data(i);
    for j=1:order;
        a(j) = a(j) + LearnRate*err(i)*g(i-j+1);
        b(j) = b(j) + LearnRate*err(i)*stimTime(i-j+1);
    end;
end;
% figure; 
% H(1) = subplot(2,1,1); plot(raw_data); hold on; plot(err); hold off;
% H(2) = subplot(2,1,2); plot(stimTime);
% linkaxes(H,'x');
end