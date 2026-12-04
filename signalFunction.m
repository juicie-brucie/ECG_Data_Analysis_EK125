clear; clc; close all

%%Step 1: Load data (temporary)
data = load('Resting.mat');
time    = data.b1(:,1);
restECG = data.b1(:,2);
fs      = 1/(time(2) - time(1));

data = load('Exercise.mat');
exerTime = data.b1(:,1);
exerECG  = data.b1(:,2);

data = load('BoxBreathing.mat');
breathTime = data.b1(:,1);
breathECG  = data.b1(:,2);

%%Step 3 find peaks w/ default
%Resting
idx = time >= 20 & time <= 25;
t = time(idx);
e = restECG(idx);

figure
subplot(2,1,1)
plot(t, e, 'LineWidth', 1.5)
title('Resting ECG (raw)')
xlabel('Time (s)')
ylabel('ECG (mV)')
grid on

subplot(2,1,2)
[pks, locs] = findpeaks(e);
plot(t, e, 'LineWidth', 1.5)
hold on
plot(t(locs), pks, 'ro')
hold off
title('Resting ECG with default findpeaks')
xlabel('Time (s)')
ylabel('ECG (mV)')
grid on
saveas(gcf, 'default_peaks_resting.png')

%Exercise
idxE = exerTime >= 20 & exerTime <= 25;
tE = exerTime(idxE);
eE = exerECG(idxE);

figure
subplot(2,1,1)
plot(tE, eE, 'LineWidth', 1.5)
title('Exercise ECG (raw)')
xlabel('Time (s)')
ylabel('ECG (mV)')
grid on

subplot(2,1,2)
[pksE, locsE] = findpeaks(eE);
plot(tE, eE, 'LineWidth', 1.5)
hold on
plot(tE(locsE), pksE, 'ro')
hold off
title('Exercise ECG with default findpeaks')
xlabel('Time (s)')
ylabel('ECG (mV)')
grid on
saveas(gcf, 'default_peaks_exercise.png')

%%Step 4 - detecting R peaks
minHeight = 0.30;
restLocs = detectRPeaks(restECG, fs, minHeight);
exerLocs = detectRPeaks(exerECG, fs, minHeight);
fprintf('Resting R peaks: %d, Exercise R peaks: %d\n', length(restLocs), length(exerLocs))

%Resting figure, R peaks only
figure
plot(t, e, 'LineWidth', 1.5)
hold on
inWin = restLocs(time(restLocs) >= 20 & time(restLocs) <= 25);
plot(time(inWin), restECG(inWin), 'ro')
hold off
title('Resting ECG with R peaks only')
xlabel('Time (s)')
ylabel('ECG (mV)')
grid on
saveas(gcf, 'rpeaks_resting.png')

%Exercise figure, R peaks only
figure
plot(tE, eE, 'LineWidth', 1.5)
hold on
inWinE = exerLocs(exerTime(exerLocs) >= 20 & exerTime(exerLocs) <= 25);
plot(exerTime(inWinE), exerECG(inWinE), 'ro')
hold off
title('Exercise ECG with R peaks only')
xlabel('Time (s)')
ylabel('ECG (mV)')
grid on
saveas(gcf, 'rpeaks_exercise.png')

breathLocs = detectRPeaks(breathECG, fs, minHeight);

%%Step 5
halfWidth = round(0.4 * fs);                       % samples in 0.4 s
beatTime = linspace(-0.4, 0.4, 2*halfWidth + 1);   % time 0 = R peak

restBeats   = extractBeats(restECG,   restLocs,   halfWidth);
exerBeats   = extractBeats(exerECG,   exerLocs,   halfWidth);
breathBeats = extractBeats(breathECG, breathLocs, halfWidth);

figure
subplot(3,1,1)
plot(beatTime, restBeats', 'Color', [0 0 1 0.1], 'LineWidth', 0.5)
title('Resting: all heartbeats aligned on R peak')
xlabel('Time from R peak (s)')
ylabel('ECG (mV)')
grid on

subplot(3,1,2)
plot(beatTime, exerBeats', 'Color', [0 0 1 0.1], 'LineWidth', 0.5)
title('Exercise: all heartbeats aligned on R peak')
xlabel('Time from R peak (s)')
ylabel('ECG (mV)')
grid on

subplot(3,1,3)
plot(beatTime, breathBeats', 'Color', [0 0 1 0.1], 'LineWidth', 0.5)
title('Box breathing: all heartbeats aligned on R peak')
xlabel('Time from R peak (s)')
ylabel('ECG (mV)')
grid on

saveas(gcf, 'beat_overlay.png')
%% ================= LOCAL FUNCTIONS =================
function locs = detectRPeaks(ecg, fs, minHeight)
% DETECTRPEAKS  Find the indices of the R peaks in an ECG signal.
%   locs = detectRPeaks(ecg, fs, minHeight)
%   ecg       - ECG vector (mV)
%   fs        - sampling rate (samples/s)
%   minHeight - minimum peak height (mV); skips P and T waves
%   locs      - indices of the R peaks in ecg

    minDist = round(0.3 * fs);   
    [~, locs] = findpeaks(ecg, 'MinPeakHeight', minHeight, ...
                               'MinPeakDistance', minDist);
end

function beats = extractBeats(ecg, locs, halfWidth)
% EXTRACTBEATS  shows window of signal around each R peak.
%   beats = extractBeats(ecg, locs, halfWidth)
%   ecg       - ECG vector (mV)
%   locs      - indices of the R peaks
%   halfWidth - number of samples to keep on each side of a peak
%   beats     - matrix with one heartbeat per row

%keep only peaks whose full window fits inside the signal
keep = locs - halfWidth >= 1 & locs + halfWidth <= length(ecg);
locs = locs(keep);

%one row per kept peak, 2*halfWidth+1 columns
beats = zeros(length(locs), 2*halfWidth + 1);

for k = 1:length(locs)
    p = locs(k);
    beats(k, :) = ecg(p - halfWidth : p + halfWidth)';
end
end