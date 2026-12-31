clc;
clear;
close all;

% OFDM Wireless Communication System
% 16-QAM, AWGN and Multipath Channel

rng(1);

%% 1. System Parameters
N = 64;
CP = 16;
M = 16;
k = log2(M);
numSym = 2000;
SNRdB = 0:2:20;

%% 2. Generate Random Input Bits
bits = randi([0 1], N*k, numSym);

%% 3. 16-QAM Modulation
b = reshape(bits, k, []);

I = (2*b(1,:)-1).*(3-2*b(2,:));
Q = (2*b(3,:)-1).*(3-2*b(4,:));

qamSymbols = (I + 1i*Q)/sqrt(10);
X = reshape(qamSymbols, N, numSym);

%% 4. OFDM Transmitter
x = ifft(X, N, 1)*sqrt(N);

% Add Cyclic Prefix
xCP = [x(end-CP+1:end,:); x];

% Parallel-to-Serial Conversion
tx = xCP(:);

signalPower = mean(abs(tx).^2);

%% 5. Multipath Channel
h = [0.9 0.35 0.2];
h = h/norm(h);

% Channel Frequency Response
H = fft(h, N).';

% Multipath Transmission
txMP = filter(h, 1, tx);

%% 6. Initialize BER
BER_AWGN = zeros(size(SNRdB));
BER_MP = zeros(size(SNRdB));

%% 7. Simulation for Different SNR Values
for s = 1:length(SNRdB)

    % Noise variance
    noiseVar = signalPower/10^(SNRdB(s)/10);

    % AWGN Channel
    noise1 = sqrt(noiseVar/2) .* ...
        (randn(size(tx)) + 1i*randn(size(tx)));

    rx1 = tx + noise1;

    % Multipath Channel with AWGN
    noise2 = sqrt(noiseVar/2) .* ...
        (randn(size(txMP)) + 1i*randn(size(txMP)));

    rx2 = txMP + noise2;

    %% 8. AWGN Receiver
    rx1 = reshape(rx1, N+CP, numSym);

    % Remove Cyclic Prefix
    rx1 = rx1(CP+1:end,:);

    % FFT Demodulation
    Y1 = fft(rx1, N, 1)/sqrt(N);

    %% 9. Multipath Receiver
    rx2 = reshape(rx2, N+CP, numSym);

    % Remove Cyclic Prefix
    rx2 = rx2(CP+1:end,:);

    % FFT Demodulation
    Y2 = fft(rx2, N, 1)/sqrt(N);

    %% 10. MMSE Equalization
    Hpower = abs(H).^2;

    W = conj(H)./(Hpower + noiseVar);

    Yeq = Y2 .* W;

    % MMSE output gain per subcarrier
    alpha = Hpower./(Hpower + noiseVar);

    % Adjust decision thresholds for MMSE output
    threshold = repmat(2*alpha, 1, numSym);

    %% 11. Demodulate AWGN Signal
    z1 = Y1(:)*sqrt(10);

    r1 = real(z1);
    q1 = imag(z1);

    b1 = [double(r1 > 0).'; ...
          double(abs(r1) < 2).'; ...
          double(q1 > 0).'; ...
          double(abs(q1) < 2).'];

    bitsAWGN = b1(:);

    %% 12. Demodulate Multipath Signal
    r2 = real(Yeq)*sqrt(10);
    q2 = imag(Yeq)*sqrt(10);

    b1 = double(r2(:) > 0);
    b2 = double(abs(r2(:)) < threshold(:));
    b3 = double(q2(:) > 0);
    b4 = double(abs(q2(:)) < threshold(:));

    bitsMP = reshape([b1.'; b2.'; b3.'; b4.'], [], 1);

    %% 13. Calculate Bit Error Rate
    BER_AWGN(s) = mean(bits(:) ~= bitsAWGN);
    BER_MP(s) = mean(bits(:) ~= bitsMP);

end

%% 14. Display Results
Results = table(SNRdB.', BER_AWGN.', BER_MP.', ...
    'VariableNames', ...
    {'SNR_dB','BER_AWGN','BER_Multipath'});

disp(Results);

%% 15. Plot BER Comparison
figure;

semilogy(SNRdB, max(BER_AWGN,1e-6), ...
    'o-', 'LineWidth', 2, 'MarkerSize', 7);

hold on;

semilogy(SNRdB, max(BER_MP,1e-6), ...
    's-', 'LineWidth', 2, 'MarkerSize', 7);

grid on;

xlabel('SNR (dB)');
ylabel('Bit Error Rate (BER)');

title('OFDM Performance: AWGN vs Multipath');

legend('AWGN','Multipath with MMSE Equalization', ...
    'Location','southwest');

xlim([0 20]);
ylim([1e-6 1]);

hold off;
