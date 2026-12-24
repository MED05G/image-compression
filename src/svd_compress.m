% SVD COMPRESS (low-rank approximation)
%
% Decomposes the image with SVD, X = U*S*V', and keeps the first k
% singular values / vectors so that the quality target q is reached
% (see choose_rank).
%
% Parameters:
%   X          grayscale image (RGB is converted), M x N
%   q          quality target, e.g. 0.9, 0.8, 0.7, 0.6
%   quantize   true (default): store U, V as int8 with a scale per
%              column (like JPEG quantization); false: store doubles
%   measure    'sum' (default) or 'energy', see choose_rank
% Returns:
%   C          struct: method, rows, cols, k, q, measure, quantized,
%              s, U, V (+ su, sv when quantized), stats.s (all singular
%              values, not saved)
%
function C = svd_compress(X, q, quantize, measure)
    if nargin < 3 || isempty(quantize), quantize = true; end
    if nargin < 4 || isempty(measure), measure = 'sum'; end
    X = to_gray_uint8(X);
    [U, S, V] = svd(double(X), 'econ');
    s = diag(S);
    k = choose_rank(s, q, measure);
    C = svd_compress_rank(U, s, V, k, quantize);
    C.rows = size(X, 1);
    C.cols = size(X, 2);
    C.q = q;
    C.measure = measure;
    C.stats.s = s;
end
