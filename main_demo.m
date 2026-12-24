% MAIN DEMO
%
% Runs both compressors on every PNG in images/, prints the result tables,
% and saves the tables (CSV), the figures (PNG) and the compressed files to
% results/.
%
% Usage (from the project folder):
%   >> main_demo                 detailed tables and figures: cameraman.png
%   >> main_demo('text.png')     the same for another image in images/
%
% Parameters:
%   mainName   image for the detailed tables and figures (optional)
%
% Requires: Image Processing Toolbox (psnr, ssim).
%
function main_demo(mainName)
    if nargin < 1, mainName = 'cameraman.png'; end
    targets = [0.6 0.7 0.8 0.9];                   % SVD quality targets

    root = fileparts(mfilename('fullpath'));
    addpath(fullfile(root, 'src'));
    outdir = fullfile(root, 'results');
    if ~exist(outdir, 'dir'), mkdir(outdir); end

    [names, images] = load_images(fullfile(root, 'images'));
    isMain = strcmp(names, mainName);
    if ~any(isMain)
        error('main_demo: %s is not in images/', mainName);
    end
    X = images{isMain};

    % 1. Lossless: Gray code, bit-planes, RLE and Huffman
    table_lossless(names, images, outdir);
    table_planes(X, mainName, outdir);
    table_scan_order(X, mainName, outdir);

    % 2. Lossy: SVD low-rank approximation, JPEG as the baseline
    table_svd(names, images, targets, outdir);
    jpeg = table_jpeg(X, mainName, outdir);

    % 3. Figures
    figure_bitplanes(X, mainName, outdir);
    figure_lossless(X, mainName, outdir);
    figure_svd(X, targets, outdir);
    figure_singular_values(names, images, outdir);
    figure_rate_quality(X, mainName, jpeg, outdir);

    fprintf('\nTables, figures and compressed files are in %s\n', outdir);
end

% --------------------------------------------------------------- tables

% Every image: plain binary planes, Gray-coded planes and PNG. The Gray
% version is written to disk and restored from that file.
function table_lossless(names, images, outdir)
    rows = cell(numel(names), 10);
    for i = 1:numel(names)
        X = images{i};
        n = numel(X);
        [~, nBinary] = compression_ratio(X, lossless_compress(X, false));
        file = compressed_name(outdir, names{i}, '.gbp');
        nGray = save_compressed(file, lossless_compress(X, true));
        Y = lossless_restore(load_compressed(file));
        nPng = imwrite_and_read(X, '.png');
        rows(i, :) = {string(names{i}), string(sprintf('%dx%d', size(X))), ...
            n, nBinary, nGray, n / nBinary, n / nGray, n / nPng, ...
            8 * nGray / n, isequal(X, Y)};
    end
    T = cell2table(rows, 'VariableNames', {'image', 'dims', 'orig_bytes', ...
        'binary_bytes', 'gray_bytes', 'CR_binary', 'CR_gray', 'CR_png', ...
        'bpp_gray', 'exact'});
    save_table(T, 'Lossless: bit-planes with RLE and Huffman', ...
        fullfile(outdir, 'lossless_summary.csv'));
end

% One image, plane by plane: entropy, runs, coded bytes and chosen coder.
function table_planes(X, name, outdir)
    B = lossless_compress(X, false);
    G = lossless_compress(X, true);
    plane = (8:-1:1)';                             % 8 = most significant bit
    T = table(plane, ...
        B.stats.entropy(plane), B.stats.runs(plane), ...
        B.stats.bytes(plane), string(B.stats.coder(plane)), ...
        G.stats.entropy(plane), G.stats.runs(plane), ...
        G.stats.bytes(plane), string(G.stats.coder(plane)), ...
        'VariableNames', {'plane', ...
        'H_binary', 'runs_binary', 'bytes_binary', 'coder_binary', ...
        'H_gray', 'runs_gray', 'bytes_gray', 'coder_gray'});
    save_table(T, ['Per plane, binary vs Gray code: ' name], ...
        fullfile(outdir, 'lossless_planes.csv'));
end

% One image: effect of the scan order on the Gray-coded file size.
function table_scan_order(X, name, outdir)
    scans = {'row', 'col', 'snake'};
    rows = cell(numel(scans), 3);
    for i = 1:numel(scans)
        [ratio, nbytes] = compression_ratio(X, lossless_compress(X, true, scans{i}));
        rows(i, :) = {string(scans{i}), nbytes, ratio};
    end
    T = cell2table(rows, 'VariableNames', {'scan', 'bytes', 'CR'});
    save_table(T, ['Scan order: ' name], ...
        fullfile(outdir, 'lossless_scan_order.csv'));
end

% Every image and quality target: rank, PSNR, SSIM and three compression
% ratios: counting stored values, counting them as 8-byte doubles, and the
% real file with int8 factors.
function table_svd(names, images, targets, outdir)
    rows = cell(numel(names) * numel(targets), 10);
    r = 0;
    for i = 1:numel(names)
        X = images{i};
        [M, N] = size(X);
        for q = targets
            C = svd_compress(X, q);                % int8 factors
            file = compressed_name(outdir, names{i}, sprintf('_%.0f.svdc', 100 * q));
            nFile = save_compressed(file, C);
            nValues = C.k * (M + N + 1);
            Y = svd_restore(load_compressed(file));
            Yd = svd_restore(svd_compress(X, q, false));   % double factors
            r = r + 1;
            rows(r, :) = {string(names{i}), q, C.k, ...
                choose_rank(C.stats.s, q, 'energy'), psnr(Yd, X), ssim(Yd, X), ...
                M * N / nValues, M * N / (8 * nValues), M * N / nFile, psnr(Y, X)};
        end
    end
    T = cell2table(rows, 'VariableNames', {'image', 'quality', 'k', ...
        'k_energy', 'PSNR', 'SSIM', 'CR_values', 'CR_double', ...
        'CR_int8_file', 'PSNR_int8'});
    save_table(T, 'Lossy: SVD low-rank approximation', ...
        fullfile(outdir, 'svd_summary.csv'));
end

% One image saved as JPEG at several quality settings.
function T = table_jpeg(X, name, outdir)
    settings = [10 30 50 75 90];
    rows = cell(numel(settings), 4);
    for i = 1:numel(settings)
        [nbytes, Y] = imwrite_and_read(X, '.jpg', 'Quality', settings(i));
        rows(i, :) = {settings(i), numel(X) / nbytes, psnr(Y, X), ssim(Y, X)};
    end
    T = cell2table(rows, 'VariableNames', {'JPEG_quality', 'CR', 'PSNR', 'SSIM'});
    save_table(T, ['JPEG baseline: ' name], fullfile(outdir, 'jpeg_baseline.csv'));
end

% -------------------------------------------------------------- figures

% Bit-planes of plain binary (top) and Gray-coded intensities (bottom).
function figure_bitplanes(X, name, outdir)
    binary = to_bitplanes(X);
    gray = to_bitplanes(gray_encode(X));
    fig = figure('Position', [50 50 1500 420]);
    for b = 8:-1:1
        subplot(2, 8, 9 - b);
        imshow(binary(:, :, b));
        title(sprintf('binary %d', b));
        subplot(2, 8, 17 - b);
        imshow(gray(:, :, b));
        title(sprintf('Gray %d', b));
    end
    sgtitle(['Bit-planes of ' name ' (8 = most significant)'], 'Interpreter', 'none');
    saveas(fig, fullfile(outdir, 'fig1_bitplanes.png'));
end

% The original next to the image restored from its .gbp file.
function figure_lossless(X, name, outdir)
    Y = lossless_restore(load_compressed(compressed_name(outdir, name, '.gbp')));
    fig = figure('Position', [50 50 900 480]);
    subplot(1, 2, 1);
    imshow(X);
    title('original');
    subplot(1, 2, 2);
    imshow(Y);
    title(sprintf('restored from file, isequal = %d', isequal(X, Y)));
    saveas(fig, fullfile(outdir, 'fig2_lossless_restore.png'));
end

% The original and its SVD approximation at every quality target.
function figure_svd(X, targets, outdir)
    n = numel(targets) + 1;
    fig = figure('Position', [50 50 1500 360]);
    subplot(1, n, 1);
    imshow(X);
    title('original');
    for i = 1:numel(targets)
        C = svd_compress(X, targets(i));
        Y = svd_restore(C);
        subplot(1, n, i + 1);
        imshow(Y);
        title(sprintf('%.0f%%: k = %d, %.1f dB', 100 * targets(i), C.k, psnr(Y, X)));
    end
    saveas(fig, fullfile(outdir, 'fig3_svd_reconstructions.png'));
end

% Singular values of every image: a fast decay means a low rank is enough.
function figure_singular_values(names, images, outdir)
    keep = cellfun(@(X) any(X(:)), images);        % an all-black image has none
    names = names(keep);
    images = images(keep);
    colors = [37 125 224; 244 114 48; 0 184 148; 242 166 0; 238 127 172] / 255;
    fig = figure('Position', [50 50 700 450]);
    axes('YScale', 'log', 'NextPlot', 'add', 'ColorOrder', colors);
    for i = 1:numel(names)
        s = svd(double(images{i}));
        plot(s / s(1), 'LineWidth', 2);
    end
    grid on;
    ylim([1e-5 1]);
    xlabel('index i');
    ylabel('\sigma_i / \sigma_1 (log)');
    title('Singular value decay');
    legend(names, 'Interpreter', 'none');
    saveas(fig, fullfile(outdir, 'fig4_singular_values.png'));
end

% Quality against real file size: SVD with int8 factors and JPEG.
function figure_rate_quality(X, name, jpeg, outdir)
    [U, S, V] = svd(double(X), 'econ');
    s = diag(S);
    ranks = [1:9, 10:10:150];
    ranks = ranks(ranks <= numel(s));
    ratio = zeros(size(ranks));
    quality = zeros(size(ranks));
    for i = 1:numel(ranks)
        C = svd_compress_rank(U, s, V, ranks(i), true);
        ratio(i) = compression_ratio(X, C);
        quality(i) = psnr(svd_restore(C), X);
    end
    fig = figure('Position', [50 50 700 450]);
    semilogx(ratio, quality, '-', 'LineWidth', 2, 'Color', [36 89 214] / 255);
    hold on;
    semilogx(jpeg.CR, jpeg.PSNR, 'o-', 'LineWidth', 2, 'Color', [192 24 106] / 255);
    grid on;
    xlabel('compression ratio (log)');
    ylabel('PSNR (dB)');
    title(['Quality against file size: ' name], 'Interpreter', 'none');
    legend({'SVD, int8 factors', 'JPEG, quality 10 to 90'});
    saveas(fig, fullfile(outdir, 'fig5_rate_quality.png'));
end

% -------------------------------------------------------------- helpers

% Reads every PNG of a folder as an 8-bit grayscale image.
function [names, images] = load_images(folder)
    files = dir(fullfile(folder, '*.png'));
    names = {files.name};
    images = cell(size(names));
    for i = 1:numel(names)
        images{i} = to_gray_uint8(imread(fullfile(folder, names{i})));
    end
end

% results/cameraman.png -> results/cameraman<suffix>
function file = compressed_name(outdir, name, suffix)
    [~, base] = fileparts(name);
    file = fullfile(outdir, [base suffix]);
end

% Saves X with MATLAB's own encoder (PNG or JPEG) in a temporary file.
% Returns the file size in bytes and the image read back.
function [nbytes, Y] = imwrite_and_read(X, extension, varargin)
    file = [tempname extension];
    imwrite(X, file, varargin{:});
    info = dir(file);
    nbytes = info.bytes;
    Y = to_gray_uint8(imread(file));
    delete(file);
end

% Prints a table and saves it as CSV.
function save_table(T, heading, file)
    fprintf('\n=== %s ===\n', heading);
    disp(T);
    writetable(T, file);
end
