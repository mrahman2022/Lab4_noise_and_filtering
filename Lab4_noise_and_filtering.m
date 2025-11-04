%% Lab 4: Noise and Filtering (Gaussian and Salt-and-Pepper)
% Model noise, measure MSE & SNR, compare mean/median/Gaussian filters.
close all; clear; clc;

%% Load image (safe fallback)
if exist('peppers.png','file')
    I0 = imread('peppers.png');
else
    I0 = repmat(imread('cameraman.tif'),1,1,3);
end
I = im2double(rgb2gray(I0));  % grayscale in [0,1]

%% 1) Add different noise types
rng(0); % for reproducibility
I_gauss = imnoise(I, 'gaussian', 0, 0.01);        % zero-mean, variance=0.01
I_sp    = imnoise(I, 'salt & pepper', 0.05);      % density=0.05
figure('Name','Noisy Images','NumberTitle','off');
montage({I, I_gauss, I_sp}, 'Size', [1 3]);
title('Original | Gaussian noise (var=0.01) | Salt & Pepper noise (d=0.05)');

%% 2) Compute simple quality metrics (MSE and SNR)
% MSE (use built-in immse) and SNR using signal power / noise power
MSE_gauss = immse(I_gauss, I);
MSE_sp    = immse(I_sp, I);

% define signal power as mean(signal^2) since image in [0,1]
P_sig = mean(I(:).^2);
SNR_gauss = 10*log10(P_sig / MSE_gauss);  % dB
SNR_sp    = 10*log10(P_sig / MSE_sp);     % dB

fprintf('--- Before filtering ---\n');
fprintf('MSE (Gaussian noise) = %.6f | SNR = %.2f dB\n', MSE_gauss, SNR_gauss);
fprintf('MSE (Salt&Pepper)    = %.6f | SNR = %.2f dB\n\n', MSE_sp, SNR_sp);

%% 3) Linear filtering (mean, Gaussian)
h_avg = fspecial('average', 3);                    % 3x3 mean filter
h_gauss_spatial = fspecial('gaussian', [3 3], 0.7);% small gaussian

% Apply filters to Gaussian-noise image
I_gauss_avg = imfilter(I_gauss, h_avg, 'replicate');
I_gauss_gauss = imfilter(I_gauss, h_gauss_spatial, 'replicate');

% Apply filters to Salt&Pepper image
I_sp_avg = imfilter(I_sp, h_avg, 'replicate');
I_sp_gauss = imfilter(I_sp, h_gauss_spatial, 'replicate');

%% 4) Non-linear filtering (median)
I_gauss_med = medfilt2(I_gauss, [3 3]);
I_sp_med    = medfilt2(I_sp, [3 3]);

%% 5) Visual comparison (montage)
figure('Name','Filtering Results (visual)','NumberTitle','off');
montage({
    I_sp, I_sp_avg, I_sp_med, I_sp_gauss, ...
    I_gauss, I_gauss_avg, I_gauss_med, I_gauss_gauss}, 'Size', [2 4]);
title('Row1: S&P original | avg | median | gauss  ---  Row2: Gaussian original | avg | median | gauss');

%% 6) Compare metrics after filtering (MSE, SNR, PSNR)
% Helper function for metrics
compute_metrics = @(X, ref) struct(...
    'MSE', immse(X, ref), ...
    'SNR_dB', 10*log10(mean(ref(:).^2) / immse(X, ref)), ...
    'PSNR_dB', 10*log10(1 / immse(X, ref)) ...
    );

% Metrics for S&P cases
metrics_sp_avg   = compute_metrics(I_sp_avg, I);
metrics_sp_med   = compute_metrics(I_sp_med, I);
metrics_sp_gauss = compute_metrics(I_sp_gauss, I);

% Metrics for Gaussian-noise cases
metrics_g_avg   = compute_metrics(I_gauss_avg, I);
metrics_g_med   = compute_metrics(I_gauss_med, I);
metrics_g_gauss = compute_metrics(I_gauss_gauss, I);

% Print summary table (formatted)
fprintf('--- After filtering (Salt & Pepper) ---\n');
fprintf('Filter\t\tMSE\t\tSNR(dB)\t\tPSNR(dB)\n');
fprintf('Avg(3x3)\t%.6f\t%.2f\t\t%.2f\n', metrics_sp_avg.MSE, metrics_sp_avg.SNR_dB, metrics_sp_avg.PSNR_dB);
fprintf('Median(3x3)\t%.6f\t%.2f\t\t%.2f\n', metrics_sp_med.MSE, metrics_sp_med.SNR_dB, metrics_sp_med.PSNR_dB);
fprintf('Gauss(3x3)\t%.6f\t%.2f\t\t%.2f\n\n', metrics_sp_gauss.MSE, metrics_sp_gauss.SNR_dB, metrics_sp_gauss.PSNR_dB);

fprintf('--- After filtering (Gaussian noise) ---\n');
fprintf('Filter\t\tMSE\t\tSNR(dB)\t\tPSNR(dB)\n');
fprintf('Avg(3x3)\t%.6f\t%.2f\t\t%.2f\n', metrics_g_avg.MSE, metrics_g_avg.SNR_dB, metrics_g_avg.PSNR_dB);
fprintf('Median(3x3)\t%.6f\t%.2f\t\t%.2f\n', metrics_g_med.MSE, metrics_g_med.SNR_dB, metrics_g_med.PSNR_dB);
fprintf('Gauss(3x3)\t%.6f\t%.2f\t\t%.2f\n\n', metrics_g_gauss.MSE, metrics_g_gauss.SNR_dB, metrics_g_gauss.PSNR_dB);

%% 7) Save example figures for GitHub (optional)
% Uncomment to save images automatically into ./figures/
% if ~exist('figures','dir'); mkdir('figures'); end
% imwrite(I, 'figures/original.png');
% imwrite(I_gauss, 'figures/noise_gaussian.png');
% imwrite(I_sp,    'figures/noise_sp.png');
% imwrite(I_sp_avg, 'figures/sp_avg.png');
% imwrite(I_sp_med, 'figures/sp_median.png');
% imwrite(I_gauss_avg, 'figures/gauss_avg.png');
% imwrite(I_gauss_med, 'figures/gauss_median.png');

%% 8) Short reflections (copy into report)
fprintf('--- Reflections ---\n');
fprintf('1) Which noise is best removed by median filter and why?\n');
fprintf('   Salt-and-pepper noise is best removed by the median filter because the median replaces each pixel with the neighborhood median, effectively removing isolated impulsive outliers without blurring edges as much.\n\n');

fprintf('2) Why does linear filtering (mean, Gaussian) blur edges more?\n');
fprintf('   Linear filters perform a weighted average of neighboring pixels which smooths both noise and true high-frequency content (edges), leading to edge blurring. They are optimal for Gaussian-like additive noise in least-squares sense but not for impulse noise.\n\n');

fprintf('3) How could we design adaptive filters to preserve detail?\n');
fprintf('   Adaptive filters (e.g., adaptive median, bilateral filter, non-local means) adjust weights based on local statistics or intensity similarity. Bilateral filtering preserves edges by combining spatial proximity with intensity similarity; adaptive median increases window size only when needed to remove impulses. Non-local means exploits self-similarity to reduce noise while preserving textures.\n');

% End of script
