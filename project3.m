% Inputs: Resting.mat, Exercise.mat, BoxBreathing.mat
% Outputs: resting_10s.png, all_conditions_60s.png,
%          ecg_results.mat, heart_rate_summary.csv

%% Loading data ECG Data

clear;
clc;
close all;

[restTime, restECG] = loadECG('Resting.mat');
[exerTime, exerECG] = loadECG('Exercise.mat');
[breathTime, breathECG] = loadECG('BoxBreathing.mat');

% Calculate the sampling rate
fs = 1 / (restTime(2) - restTime(1));

% Calculate the recording durations
restDuration = restTime(end) - restTime(1);
exerDuration = exerTime(end) - exerTime(1);
breathDuration = breathTime(end) - breathTime(1);

fprintf('Sampling rate: %.2f Hz\n', fs);
fprintf('Resting duration: %.2f s\n', restDuration);
fprintf('Exercise duration: %.2f s\n', exerDuration);
fprintf('Box breathing duration: %.2f s\n', breathDuration);


%% Plot the raw signals

figure;
plot(restTime, restECG, 'LineWidth', 2);
title('Resting ECG - 10 Second Window');
xlabel('Time (s)');
ylabel('ECG (mV)');
xlim([0 10]);
ylim([-0.15 0.65]);
set(gca, 'FontSize', 16);
grid on;
saveas(gcf, 'resting_10s.png');

figure;

% For Resting ECG
subplot(3,1,1);
plot(restTime, restECG);
title('Resting ECG');
xlabel('Time (s)');
ylabel('ECG (mV)');
xlim([0 60]);
ylim([-1.5 1]);
grid on;

% For Exercise ECG
subplot(3,1,2);
plot(exerTime, exerECG);
title('Exercise ECG');
xlabel('Time (s)');
ylabel('ECG (mV)');
xlim([0 60]);
ylim([-1.5 1]);
grid on;

% For Box breathing ECG
subplot(3,1,3);
plot(breathTime, breathECG);
title('Box Breathing ECG');
xlabel('Time (s)');
ylabel('ECG (mV)');
xlim([0 60]);
ylim([-1.5 1]);
grid on;

saveas(gcf, 'all_conditions_60s.png');

%% Function tests

if isequal(computeHeartRate([0 0.5 1.5]), [120 60])
    fprintf('computeHeartRate: PASS\n');
else
    fprintf('computeHeartRate: FAIL\n');
end

%% Local functions

function [time, ecg] = loadECG(filename)
    % Loads ECG data from a MAT file.
    % Input: filename - name of the MAT file
    % Outputs:
    %   time - time vector in seconds
    %   ecg - ECG voltage vector in mV

    if ~isfile(filename)
        error('File not found: %s', filename);
    end

    data = load(filename);

    time = data.b1(:,1);
    ecg = data.b1(:,2);
end

function bpm = computeHeartRate(peakTimes)
    % Calculates heart rate from consecutive R peaks.
    % Input: peakTimes - times of R peaks in seconds
    % Output: bpm - heart rate in beats per minute

    RR = diff(peakTimes);
    bpm = 60 ./ RR;
end

