function [y,err] = aFIR_filt(raw_data,stimTime,order)
N = length(raw_data);
b = zeros(order,1);

y = zeros(N,1);
g = zeros(N,1);
err = zeros(N,1);
LearnRate = 0.08;
for i=order+1:N
    for j=1:order;
        g(i) = g(i) + stimTime(i-j+1)*b(j);
    end;
    y(i) = g(i);
    err(i) = -y(i) + raw_data(i);
    for j=1:order;
        b(j) = b(j) + LearnRate*err(i)*stimTime(i-j+1);
    end;
end;
end