% parameters
window = 512; noverlap = 256; F = 0:500; fs = (1/dt)*1000;
db_scale = [-100 20];
imagesc(t,f,10*log10(p),[-100 20]);
    cHand = colorbar;
    cHand.Label.String = 'dB';
    xlabel('Time'); ylabel('Frequency');
    set(gca,'Ydir','norm','ylim',[0 500]);

% Periodic
figure;


% Comb filter
signals = {nSignals_comb{1},nSignals_comb{3},nSignals_comb{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - Comb filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% Template filter
signals = {nSignals_template{1},nSignals_template{3},nSignals_template{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - Template filter';'No input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% IIR filter
signals = {nSignals_IIR{1},nSignals_IIR{3},nSignals_IIR{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - IIR filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% FIR filter
signals = {nSignals_FIR{1},nSignals_FIR{3},nSignals_FIR{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - FIR filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');

% Kalman filter
signals = {nSignals_Kalman{1},nSignals_Kalman{3},nSignals_Kalman{5}};
plotSpectrogram(signals,window,noverlap,F,fs);
subplot(3,1,1); title({'Spectrogram - Kalman filter';'No Input'});
subplot(3,1,2); title('Periodic Input');
subplot(3,1,3); title('Poisson Input');
