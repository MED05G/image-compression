% SVD COMPRESS WITH A GIVEN RANK
%
% Keeps the first k singular triplets of a computed SVD and (optionally)
% quantizes U and V to int8: each column is divided by its own scale
% max|column| / 127 and rounded.
%
% Parameters:
%   U, s, V    SVD factors (X = U * diag(s) * V')
%   k          rank to keep
%   quantize   true = int8 factors, false = double factors
% Returns:
%   C          struct with method, k, quantized, s, U, V (+ su, sv);
%              rows, cols, q and measure are filled in by the caller
%
function C = svd_compress_rank(U, s, V, k, quantize)
    Uk = U(:, 1:k);
    Vk = V(:, 1:k);
    C.method = 'svd';
    C.rows = size(U, 1);
    C.cols = size(V, 1);
    C.k = k;
    C.q = NaN;
    C.measure = 'sum';
    C.quantized = logical(quantize);
    if quantize
        su = max(abs(Uk), [], 1) / 127;  su(su == 0) = 1;
        sv = max(abs(Vk), [], 1) / 127;  sv(sv == 0) = 1;
        C.U = int8(round(Uk ./ su));
        C.V = int8(round(Vk ./ sv));
        C.su = single(su);
        C.sv = single(sv);
        C.s = single(s(1:k));
    else
        C.U = Uk;
        C.V = Vk;
        C.s = s(1:k);
    end
end
