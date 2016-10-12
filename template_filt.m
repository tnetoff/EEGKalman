function filt_data = template_filt(raw_data,stimTime,stimDelay,template)
filt_data = raw_data;
   for i = 1:length(stimTime)
       filt_data(stimTime(i):stimTime(i)+stimDelay-1) = ...
           raw_data(stimTime(i):stimTime(i)+stimDelay-1)-template';
   end
end